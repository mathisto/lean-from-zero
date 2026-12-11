#!/usr/bin/env python3
"""Put our layer on Tao's companion pages.

Copies the literate site that `lake build @Analysis:literateHtml` produced into
_out/tau/, then, in the prose of every page, Tao's and ours:
  - links each mention of a label ("Axiom 2.3", "Proposition 2.1.16") in Tao's
    prose to the declaration it labels, with a hover card showing its statement;
  - links the first mention of each glossary term (glossary.toml) to where the
    site teaches it, with the definition on hover;
  - links each τ mark ("τ2.1") in our prose to our page for the section, or to Tao's if we have none yet;
  - on Tao's pages, adds the τ mark and a credit line to the title and loads our skin.
Tao's own text and code are never edited; everything added is a link, a card
template or a stylesheet. Stdlib only.

Usage: python3 annotate.py [--selftest]
"""
import functools
import html
import re
import shutil
import sys
import tomllib
from pathlib import Path

SITE = Path(__file__).resolve().parent
SRC = SITE / ".lake/packages/Analysis/.lake/build/literate-html"
OUT = SITE / "_out"
DST = OUT / "tau"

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


def tao_blocks(h):
    """Tao's prose: the verso-text divs, never his code boxes."""
    for m in re.finditer(r'<div class="verso-text[^"]*"[^>]*>', h):
        yield m.end(), div_end(h, m.start()) - len("</div>")


def our_blocks(h):
    """Our prose: paragraphs and list items inside the article, never headings or code."""
    a, b = h.find('<article'), h.find('</article>')
    for m in re.finditer(r"<(p|li)\b[^>]*>", h[a:b] if a >= 0 else ""):
        start = a + m.end()
        stop = re.compile(r"</p>" if m.group(1) == "p" else r"</li>|<ul\b|<ol\b|<p\b")
        yield start, stop.search(h, start).start()


def wrap_prose(h, ctx, blocks, used=None):
    """Rewrite the text of each prose block; never inside code or links."""
    used = set() if used is None else used
    out, pos = [], 0
    for start, end in blocks(h):
        if start < pos:
            continue
        out.append(h[pos:start])
        block = h[start:end]
        lm = LABEL.match(re.sub(r"<[^>]+>", "", block).strip())
        own = key(*lm.groups()) if lm else None
        parts = re.split(r"(<[^>]+>)", block)
        skip = 0
        for i, p in enumerate(parts):
            if p.startswith("<"):
                if re.match(r"<(code|a|pre)\b", p):
                    skip += 1
                elif re.match(r"</(code|a|pre)>", p):
                    skip = max(0, skip - 1)
                continue
            if skip or not p:
                continue
            parts[i] = link_text(p, ctx, used, own)
        out.append("".join(parts))
        pos = end
    out.append(h[pos:])
    return "".join(out), used


TAU = re.compile(r"τ(\d+)\.(\d+)")


def link_text(t, ctx, used, own):
    """ctx: labels, gloss, sections (τ pages that exist), to_tau and to_root (link prefixes)."""
    def lab(m):
        k = key(m.group(1), m.group(2))
        if k == own or k not in ctx["labels"]:
            return m.group(0)
        used.add(("ref", k))
        return (f'<a class="tau-ref" href="{ctx["to_tau"]}{ctx["labels"][k][0]["href"]}" '
                f'data-tip="ref-{slug(k)}">{m.group(0)}</a>')

    def sec(m):
        ours = ctx.get("ours", {}).get(f"{m.group(1)}.{m.group(2)}")
        if ours:  # our page for the section, which links on to Tao's
            return m.group(0) if ours == ctx.get("self") else f'<a class="tau-ref" href="{ours}">{m.group(0)}</a>'
        href = f"Analysis/Section_{m.group(1)}_{m.group(2)}/"
        if href not in ctx["sections"]:
            return m.group(0)
        return f'<a class="tau-ref" href="{ctx["to_tau"]}{href}">{m.group(0)}</a>'
    t = TAU.sub(sec, LABEL.sub(lab, t))
    for gk, g in ctx["gloss"].items():
        if ("gloss", gk) in used:
            continue
        for phrase in sorted(g["match"], key=len, reverse=True):
            pm = re.search(rf"(?<![\w-]){re.escape(phrase)}(?![\w-])", t, re.I)
            if pm and "<a " not in t[max(0, pm.start() - 200):pm.start()].split("</a>")[-1]:
                used.add(("gloss", gk))
                a = (f'<a class="gloss" href="{ctx["to_root"]}{g["see"]}" data-tip="gloss-{gk}">'
                     f"{pm.group(0)}</a>")
                t = t[:pm.start()] + a + t[pm.end():]
                break
    return t


def slug(s):
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")


def inline(text):
    """Glossary body text: escaped, with `backticks` set as code."""
    t = html.escape(" ".join(text.split()), quote=False)
    return re.sub(r"`([^`]+)`", r"<code>\1</code>", t)


@functools.cache
def dest_name(path):
    """'numbers-from-nothing/#addition' -> 'λ0.1 Numbers from nothing: Addition', read from the built page."""
    page, _, anchor = path.partition("#")
    try:
        h = (OUT / page / "index.html").read_text(encoding="utf-8")
    except OSError:
        return page
    name = html.unescape(re.search(r"<title>(.*?)</title>", h).group(1)).split(" · ")[0]
    name = re.sub(r"^(\d+)\.(\d+)\.\s*", r"τ\1.\2 ", name)
    hm = anchor and re.search(rf'id="{re.escape(anchor)}"[^>]*>(.*?)</h\d>', h)
    return f"{name}: {html.unescape(re.sub(r'<[^>]+>', '', hm.group(1)))}" if hm else name


def card(title, body, verb, href, where):
    return (f'<div class="tip-head"><p class="tip-title">{html.escape(title)}</p></div>'
            f'<div class="tip-body">{body}</div>'
            f'<p class="tip-foot">{verb} <a href="{href}">{html.escape(where)}</a></p>')


def templates(used, ctx):
    """A card for each used key, and for every key the cards themselves mention, so cards nest."""
    queue, done, tpl = sorted(used), set(), []
    while queue:
        kind, k = queue.pop()
        if (kind, k) in done:
            continue
        done.add((kind, k))
        if kind == "ref":
            ds = ctx["labels"][k]
            body = "".join(f'<code class="hl lean block">{d["stmt"]}</code>' for d in ds)
            path = "tau/" + ds[0]["href"]
            tpl.append(f'<template id="tip-ref-{slug(k)}">'
                       f'{card(ds[0]["text"], body, "Declared in", ctx["to_tau"] + ds[0]["href"], dest_name(path))}</template>')
        else:
            g, inner = ctx["gloss"][k], {("gloss", k)}
            body, _ = wrap_prose(inline(g["body"]), ctx, lambda h: [(0, len(h))], inner)
            queue += sorted(inner - done)
            term = g["term"][0].upper() + g["term"][1:]
            tpl.append(f'<template id="tip-gloss-{k}">'
                       f'{card(term, f"<p>{body}</p>", "Taught in", ctx["to_root"] + g["see"], dest_name(g["see"]))}</template>')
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
    sections = {rel.parent.as_posix() + "/" for rel in pages}
    ctx = {"labels": labels, "gloss": gloss, "sections": sections}

    # Tao's pages: base href is /tau/.
    head = ('<link rel="stylesheet" href="../static/deliverator/signal.css"/>'
            '<link rel="stylesheet" href="../static/deliverator/tokens.css"/>'
            '<link rel="stylesheet" href="../static/tau.css"/>'
            '<script src="../static/hovers.js" defer="defer"></script></head>')
    refs = 0
    for rel, h in pages.items():
        tctx = ctx | {"to_tau": "", "to_root": "../"}
        h, used = wrap_prose(h, tctx, tao_blocks)
        refs += sum(1 for u in used if u[0] == "ref")
        h = tau_mark(h, rel)
        h = h.replace("</head>", head, 1)
        h = h.replace("</body>", f'<div hidden="hidden">{templates(used, tctx)}</div></body>', 1)
        (DST / rel).write_text(h, encoding="utf-8")
    print(f"tau: {len(pages)} pages, {len(labels)} labels indexed, {refs} label links")

    # Our pages: base href is the site root.
    ours = [p for p in OUT.rglob("index.html") if not p.relative_to(OUT).parts[0].startswith(("tau", "-", "static"))]
    # τ sections with a page of ours, from the path on the front page: {"2.1": "peano-axioms/"}.
    front = (OUT / "index.html").read_text(encoding="utf-8")
    our_secs = {f"{a}.{b}": href for href, a, b in re.findall(
        r'<li class="stop"><a href="([^"]+)"><span class="mark"><span class="sigil">τ</span>(\d+)\.(\d+)<', front)}
    for p in ours:
        h = p.read_text(encoding="utf-8")
        tctx = ctx | {"to_tau": "tau/", "to_root": "", "ours": our_secs,
                      "self": p.relative_to(OUT).parent.as_posix() + "/"}
        h, used = wrap_prose(h, tctx, our_blocks)
        h = h.replace("</head>", '<script src="static/hovers.js" defer="defer"></script></head>', 1)
        h = h.replace("</body>", f'<div hidden="hidden">{templates(used, tctx)}</div></body>', 1)
        p.write_text(h, encoding="utf-8")
        print(f"{p.relative_to(OUT).parent.as_posix() or '/'}: {', '.join(sorted(k for _, k in used)) or 'no links'}")


def selftest():
    box = ('<div class="code-box"><code><span class="k">theorem</span> '
           '<span id="X" data-verso-hover="3">f</span> <span class="p">:=</span> by</code></div>')
    assert statement_html(box) == '<span class="k">theorem</span> <span>f</span> <span class="p"></span>', statement_html(box)
    page = ('<div class="verso-text mod-doc"><p>Axiom 2.3 (zero).</p></div>' + box +
            '<div class="verso-text mod-doc"><p>By Axiom 2.3 and <code>Axiom 2.3</code>, an inductive type.</p></div>')
    idx = index_labels({Path("Analysis/S/index.html"): page})
    assert list(idx) == ["Axiom 2.3"] and idx["Axiom 2.3"][0]["href"] == "Analysis/S/#X", idx
    g = {"inductive-type": {"term": "inductive type", "match": ["inductive type"], "body": "b", "see": "x/"}}
    ctx = {"labels": idx, "gloss": g, "sections": {"Analysis/Section_2_1/"}, "to_tau": "", "to_root": "../"}
    out, used = wrap_prose(page, ctx, tao_blocks)
    assert out.count('class="tau-ref"') == 1, out        # own label and code are left alone
    assert "<code>Axiom 2.3</code>" in out
    assert out.count('class="gloss"') == 1 and ("gloss", "inductive-type") in used
    ours = ('<h2>τ2.1</h2><article><p>Before τ2.1 and τ9.9, an inductive type and an '
            'inductive type.</p><pre>τ2.1</pre><ul><li>By Axiom 2.3<ul><li>x</li></ul></li></ul></article>')
    out, used = wrap_prose(ours, ctx | {"to_tau": "tau/", "to_root": ""}, our_blocks)
    assert out.count('href="tau/Analysis/Section_2_1/"') == 1, out  # not the heading, not code; τ9.9 has no page
    assert out.count('class="gloss"') == 1 and 'href="x/"' in out   # first mention only
    assert 'href="tau/Analysis/S/#X"' in out                        # a label cited in our list
    mine = ctx | {"to_tau": "tau/", "to_root": "", "ours": {"2.1": "peano-axioms/"}}
    out, _ = wrap_prose("<article><p>See τ2.1.</p></article>", mine | {"self": "x/"}, our_blocks)
    assert 'href="peano-axioms/"' in out, out                       # our page for the section wins
    out, _ = wrap_prose("<article><p>See τ2.1.</p></article>", mine | {"self": "peano-axioms/"}, our_blocks)
    assert "<a " not in out, out                                    # no link to the page itself
    g["proof"] = {"term": "proof", "match": ["proof"], "body": "A `term` whose type is an inductive type.", "see": "y/"}
    tpl = templates({("gloss", "proof")}, ctx)
    assert "<code>term</code>" in tpl and 'data-tip="gloss-inductive-type"' in tpl, tpl  # code, and a nested term
    assert 'id="tip-gloss-inductive-type"' in tpl and tpl.count('class="gloss"') == 1, tpl  # its card exists; no self-link
    print("selftest ok")


if __name__ == "__main__":
    selftest() if "--selftest" in sys.argv else main()
