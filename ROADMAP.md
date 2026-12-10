# Roadmap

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

## Next: the annotated guide

τ pages become Tao's companion pages enriched with our margin notes, label and glossary hovers, Run buttons on a lab Lean server, and interactive figures. Design and phases: `design/2026-12-09-annotated-guide.md`, accepted 2026-12-09; phase 1 (τ2.1 pilot) is next.

## Then: koans

The repo becomes something anyone can clone or use as a GitHub template to walk the path themselves, like Ruby Koans: one folder per Tao chapter, one file per τ section, exercises left as `sorry`. A runner in the terminal builds in path order and stops at the first unsolved koan ("meditate on τ2.2 `add_assoc`"). Matt submits his own solutions through the same path.

To decide before τ2.1: how the template ships blanks while Matt's copy holds his solutions.

## Later

- Prelude pages, then one page per τ section as Matt finishes it
- `#explain` (see README, Phase 3)
- Homepage card on mattkelly.io (not yet)
