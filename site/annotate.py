#!/usr/bin/env python3
"""Put our layer on Tao's companion pages.

Copies the literate site that `lake build @Analysis:literateHtml` produced into
_out/tau/, then, on every page:
  - links each mention of a label ("Axiom 2.3", "Proposition 2.1.16") in Tao's
    prose to the declaration it labels, with a hover card showing its statement;
  - links the first mention of each glossary term (glossary.toml) to where the
    site teaches it, with the definition on hover;
  - adds the τ mark to section titles and loads our skin (tau.css, tau.js).
Tao's own text and code are never edited; everything added is a link, a card
template or a stylesheet. Stdlib only.

Usage: python3 annotate.py [--selftest]
"""
import html
import re
import shutil
import sys
import tomllib
from pathlib import Path

SITE = Path(__file__).resolve().parent
SRC = SITE / ".lake/packages/Analysis/.lake/build/literate-html"
DST = SITE / "_out/tau"

KINDS = r"Axiom|Assumption|Definition|Proposition|Lemma|Theorem|Corollary|Exercise|Example|Remark"
LABEL = re.compile(rf"\b({KINDS})\s+(\d+(?:\.\d+)+)")


def key(kind, num):
    return f"{kind} {num}"


def div_end(h, start):
    """Index just past the </div> that closes the <div ...> starting at `start`."""
    depth, i = 0, start
    for m in re.finditer(r"<div\b|</div>", h[start:]):
        depth += 1 if m.group() == "<div" else -1
        if depth == 0:
            return start + m.end()
    raise ValueError("unbalanced div")


def statement_html(code_box):
    """The declaration's highlighted code up to its first `:=`, tags closed,
    with ids and hover references removed (they belong to the source page)."""
    start = code_box.find(">", code_box.find("<code")) + 1
    cut = code_box.find(">:=<", start)
    body = code_box[start: cut + 1] if cut >= 0 else code_box[start:]
    body = re.sub(r'\s(id|data-verso-hover|for)="[^"]*"', "", body)
    body = re.sub(r"<input[^>]*>", "", body)
    stack = []
    for m in re.finditer(r"<(/?)([a-z0-9]+)[^>]*?(/?)>", body):
        closing, tag, selfclose = m.groups()
        if selfclose or tag in ("br", "input", "img"):
            continue
        if closing:
            if stack and stack[-1] == tag:
                stack.pop()
        else:
            stack.append(tag)
    return body + "".join(f"</{t}>" for t in reversed(stack))


def index_labels(pages):
    """label key -> list of {href, text, stmt} across the whole site."""
    idx = {}
    for rel, h in pages.items():
        for m in re.finditer(r'<div class="verso-text mod-doc"[^>]*>', h):
            end = div_end(h, m.start())
            para = h[m.end():end]
            text = re.sub(r"<[^>]+>", "", para).strip()
            lm = LABEL.match(text)
            nxt = h[end:end + 40]
            if not lm or not nxt.startswith('<div class="code-box">'):
                continue
            box_end = div_end(h, end)
            box = h[end:box_end]
            idm = re.search(r'id="([^"]+)"', box)
            if not idm:
                continue
            idx.setdefault(key(*lm.groups()), []).append({
                "href": f"{rel.parent.as_posix()}/#{idm.group(1)}",
                "text": html.unescape(text.split("\n")[0]),
                "stmt": statement_html(box),
            })
    return idx


def wrap_prose(h, labels, gloss, page_key_self):
    """Rewrite text inside Tao's prose blocks only; never inside code or links."""
    used = set()
    out, pos = [], 0
    for m in re.finditer(r'<div class="verso-text[^"]*"[^>]*>', h):
        if m.start() < pos:
            continue
        end = div_end(h, m.start())
        out.append(h[pos:m.end()])
        block = h[m.end():end]
        own = None
        t0 = re.sub(r"<[^>]+>", "", block).strip()
        lm = LABEL.match(t0)
        if lm:
            own = key(*lm.groups())
        parts = re.split(r"(<[^>]+>)", block)
        skip = 0
        for i, p in enumerate(parts):
            if p.startswith("<"):
                if re.match(r"<(code|a)\b", p):
                    skip += 1
                elif re.match(r"</(code|a)>", p):
                    skip = max(0, skip - 1)
                continue
            if skip or not p:
                continue
            parts[i] = link_text(p, labels, gloss, used, own)
        out.append("".join(parts))
        pos = end
    out.append(h[pos:])
    return "".join(out), used


def link_text(t, labels, gloss, used, own):
    def lab(m):
        k = key(m.group(1), m.group(2))
        if k == own or k not in labels:
            return m.group(0)
        used.add(("ref", k))
        return (f'<a class="tau-ref" href="{labels[k][0]["href"]}" '
                f'data-tip="ref-{slug(k)}">{m.group(0)}</a>')
    t = LABEL.sub(lab, t)
    for gk, g in gloss.items():
        if ("gloss", gk) in used:
            continue
        for phrase in sorted(g["match"], key=len, reverse=True):
            pm = re.search(rf"(?<![\w-]){re.escape(phrase)}(?![\w-])", t, re.I)
            if pm and "<a " not in t[max(0, pm.start() - 200):pm.start()].split("</a>")[-1]:
                used.add(("gloss", gk))
                a = (f'<a class="gloss" href="../{g["see"]}" data-tip="gloss-{gk}">'
                     f"{pm.group(0)}</a>")
                t = t[:pm.start()] + a + t[pm.end():]
                break
    return t


def slug(s):
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")


def templates(used, labels, gloss):
    tpl = []
    for kind, k in sorted(used):
        if kind == "ref":
            items = "".join(
                f'<p class="tip-label">{html.escape(d["text"])}</p>'
                f'<code class="hl lean block">{d["stmt"]}</code>' for d in labels[k])
            tpl.append(f'<template id="tip-ref-{slug(k)}">{items}</template>')
        else:
            g = gloss[k]
            tpl.append(f'<template id="tip-gloss-{k}"><p class="tip-label">{html.escape(g["term"])}</p>'
                       f'<p>{html.escape(" ".join(g["body"].split()))}</p></template>')
    return "".join(tpl)


CREDIT = ('<p class="tau-credit">Text and Lean code from Terence Tao\'s '
          '<a href="https://github.com/teorth/analysis">Lean companion to Analysis I</a>, '
          'Apache-2.0, shown unedited. Dotted links and hover cards are '
          '<a href="../">Lean From Zero</a>\'s.</p>')


def tau_mark(h, rel):
    m = re.match(r"Analysis/Section_(\d+)_(\d+)/", rel.as_posix())
    if not m:
        return h
    mark = f'<span class="mark"><span class="sigil">τ</span>{m.group(1)}.{m.group(2)}</span>'
    h = re.sub(r"(<h1\b[^>]*>)", mark + r"\1", h, count=1)
    return re.sub(r"(</h1>)", r"\1" + CREDIT, h, count=1)


def main():
    if not SRC.exists():
        sys.exit(f"missing {SRC}: run `lake build @Analysis:literateHtml` first")
    gloss = tomllib.loads((SITE / "glossary.toml").read_text())
    if DST.exists():
        shutil.rmtree(DST)
    shutil.copytree(SRC, DST)
    pages = {p.relative_to(DST): p.read_text(encoding="utf-8")
             for p in DST.rglob("index.html") if "search" not in p.parts}
    labels = index_labels(pages)
    head = ('<link rel="stylesheet" href="../static/deliverator/signal.css"/>'
            '<link rel="stylesheet" href="../static/deliverator/tokens.css"/>'
            '<link rel="stylesheet" href="../static/tau.css"/>'
            '<script src="../static/tau.js" defer="defer"></script></head>')
    refs = 0
    for rel, h in pages.items():
        h, used = wrap_prose(h, labels, gloss, None)
        refs += sum(1 for u in used if u[0] == "ref")
        h = tau_mark(h, rel)
        h = h.replace("</head>", head, 1)
        h = h.replace("</body>", f'<div hidden="hidden">{templates(used, labels, gloss)}</div></body>', 1)
        (DST / rel).write_text(h, encoding="utf-8")
    print(f"tau: {len(pages)} pages, {len(labels)} labels indexed, {refs} label links")


def selftest():
    box = ('<div class="code-box"><code><span class="k">theorem</span> '
           '<span id="X" data-verso-hover="3">f</span> <span class="p">:=</span> by</code></div>')
    assert statement_html(box) == '<span class="k">theorem</span> <span>f</span> <span class="p"></span>', statement_html(box)
    page = ('<div class="verso-text mod-doc"><p>Axiom 2.3 (zero).</p></div>' + box +
            '<div class="verso-text mod-doc"><p>By Axiom 2.3 and <code>Axiom 2.3</code>, an inductive type.</p></div>')
    idx = index_labels({Path("Analysis/S/index.html"): page})
    assert list(idx) == ["Axiom 2.3"] and idx["Axiom 2.3"][0]["href"] == "Analysis/S/#X", idx
    g = {"inductive-type": {"term": "inductive type", "match": ["inductive type"], "body": "b", "see": "x/"}}
    out, used = wrap_prose(page, idx, g, None)
    assert out.count('class="tau-ref"') == 1, out        # own label and code are left alone
    assert "<code>Axiom 2.3</code>" in out
    assert out.count('class="gloss"') == 1 and ("gloss", "inductive-type") in used
    print("selftest ok")


if __name__ == "__main__":
    selftest() if "--selftest" in sys.argv else main()
