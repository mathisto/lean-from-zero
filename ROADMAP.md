# Roadmap

## Direction (Matt, 2026-12-10)

The site is becoming our own journey of building numbers from nothing, learning mathematics, its notation and Lean at the same time; Tao's companion is the road we walk, credited, rather than the thing we reproduce. The three threads help each other: Lean makes the notation checkable, the notation makes the Lean readable, and both carry the math.
- [x] Matt's raw dictation is kept in `transcripts/YYYY-MM-DD.md` (gitignored: never published, tenet 5), the source for journal entries and page drafts
- [ ] Where transcripts live durably: they exist only on this Mac today; a private remote (not marge, which Eli can read) would keep them across machines
- [x] Our τ2.1 page (`/peano-axioms/`), 2026-12-11: intro, a link to Tao's text, and the five axioms as the companion states them; Matt's readings fill it as he reads. Every marked page now ends with a Next link along the path, and τ marks in our prose go to our page for the section when there is one
- [x] τ2.1 Axioms 2.1 and 2.2: readings drafted from Matt's, with symbol tables (drafts for approval)
- [ ] τ2.1: Matt reads each axiom aloud; his readings lead each axiom (tenet 1), then the statement, then the proof
- [ ] When Matt is ready, fold this direction into `AGENTS.md` (the intro and tenets 3 and 4) and the front-page intro

## Now: template and first example page

- [x] Repo, tenets (`AGENTS.md`), public on GitHub
- [x] elan; fork `mathisto/analysis` cloned beside this repo
- [x] Companion builds (`lake exe cache get && lake build` in `../analysis`, 2026-12-09)
- [x] Site in `site/`: Verso blog genre (what `lean-lang.org` uses), Deliverator palette, Iosevka, τ section marks
- [x] First example page: 0.1 Numbers from nothing (draft copy, awaiting Matt's approval)
- [x] 0.0 Reading Lean, a syntax primer built from what the companion's Chapter 2 uses (draft copy, awaiting Matt's approval). The prelude is numbered 0.0, 0.1, … with no sigil; τ stays Tao's.
- [x] The site requires the companion at a pinned commit (Mathlib comes with it), so pages can import and quote Tao's real declarations
- [ ] Matt judges the feel
- [ ] Upstream contributions to `teorth/analysis`: **parked** 2026-12-09 in `upstream/2026-12-09-companion-review.md`; Matt picks what to send when he returns to it
- [ ] Deploy `lean-from-zero.mattkelly.io`, after Matt approves the page (tenet 5); drop `noindex` at launch; the rust-ownership way (`homelab` 2026-11-18-rust-ownership-site.md`)

## Now: introduce before naming

Done as drafts for Matt's approval: λ0.1 introduces the successor before `succ` and explains each name at first use; every λ0.0 section now opens with a lead that introduces its idea and keywords before the code. λ0.0 also now writes τ2.1 and λ0.1 instead of "Section 2.1" and "0.1".

## Now: the bridge to mathematics (Matt, 2026-12-10)

Lean is the reader's way into mathematical notation, not a shield from it. A `bridge` block ("In a book") sets the same idea in the book's notation with KaTeX and reads each symbol aloud.
- [x] Prototype on λ0.1: Peano's first two axioms (ℕ, ∈, ⟹, n++), addition as a definition (:=, and why Tao's recursion on the first argument swaps which fact is free), and `zero_add` as ∀n ∈ ℕ (types against sets). Drafts for Matt.
- [ ] Matt picks the form: inline block (prototype), margin notes at wide screens, or plain paragraphs.
- [x] Symbol tables (Lean | read aloud | in a book), from a table in chat Matt loved (2026-12-11): `symbolTable` in `Path.lean`, first used on τ2.1 Axioms 2.1 and 2.2. Candidate to replace the bridge blocks; Matt to say
- [ ] Then: bridges through λ0.0 (∀, ∃, ¬, ∧, →, ↦, ⊢); a symbol line on glossary cards; a symbol table on the glossary page.

## Ideas, in order (proposed 2026-12-10)

1. A glossary page, `/glossary/`, listing every entry; cards link to it, and Matt reviews entries there.
2. A successor-builder figure on λ0.1: predict how many `succ` make 3, then build it and watch the term grow beside its numeral.
3. Richer cards. Done 2026-12-10: a title row, code set as code, a footer naming where the link goes, cards that nest (a term inside a card opens its own card beside it), pin and close buttons, and Escape closing from the top card down. Lean's own code hovers now set docstrings in the reading face with code chips.
   Left: when Escape or × closes a card that has focus, focus should return to the term that opened it (today it falls to the page). Hold-to-open on a real phone is untested (it was tested only by focus in a 390 px browser).
4. Run buttons on the lab Lean server (lovelace, tailnet-only).

## Next: the annotated guide

τ pages become Tao's companion pages enriched with our margin notes, label and glossary hovers, Run buttons on a lab Lean server, and interactive figures. Design and phases: `design/2026-12-09-annotated-guide.md`, accepted 2026-12-09.

Phase 1, in progress:
- [x] Tao's companion pages built from the pinned dependency into `_out/tau/`, in the Deliverator frame (`static/tau.css`), with the τ mark and a credit line.
- [x] Label links with hover statements (`annotate.py`): 581 labels indexed, 35 citations linked. τ2.1 cites none, because each of its labels heads its own declaration; the first link is in τ2.2.
- [x] Glossary links, first mention per page (τ2.1: "inductive types").
- [x] τ stops in the path link to Tao's pages (quieter until our notes land); τ2.1 in our prose links to its section; glossary hovers on our pages too.
- [ ] Front-page intro: its "a page when Matt finishes it" line contradicts tenet 3 (copy for Matt's approval).
- [ ] Margin notes keyed by declaration (`notes/Section_2_1.md`), once Matt has worked τ2.1; a note naming a missing declaration fails the build.
- [ ] Verso's own hover cards for Lean code still use Tao's layout widths: check them against the reading measure on τ2.1 at 390.

## Then: koans

The repo becomes something anyone can clone or use as a GitHub template to walk the path themselves, like Ruby Koans: one folder per Tao chapter, one file per τ section, exercises left as `sorry`. A runner in the terminal builds in path order and stops at the first unsolved koan ("meditate on τ2.2 `add_assoc`"). Matt submits his own solutions through the same path.

To decide before τ2.1: how the template ships blanks while Matt's copy holds his solutions.

## Later

- Prelude pages, then one page per τ section as Matt finishes it
- `#explain` (see README, Phase 3)
- Homepage card on mattkelly.io (not yet)
