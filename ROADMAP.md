# Roadmap

## Now: template and first example page

- [x] Repo, tenets (`AGENTS.md`), public on GitHub
- [x] elan; fork `mathisto/analysis` cloned beside this repo
- [ ] Companion builds (`lake exe cache get && lake build` in `../analysis`)
- [ ] Site in `site/`: Verso blog genre (what lean-lang.org uses), Deliverator palette, Iosevka, τ section marks
- [ ] First example page: the prelude, natural numbers from nothing (MyNat)
- [ ] Matt judges the feel
- [ ] Deploy lean-from-zero.mattkelly.io the rust-ownership way (homelab `2026-11-18-rust-ownership-site.md`)

## Next: koans

The repo becomes something anyone can clone or use as a GitHub template to walk the path themselves, like Ruby Koans: one folder per Tao chapter, one file per τ section, exercises left as `sorry`. A runner in the terminal builds in path order and stops at the first unsolved koan ("meditate on τ2.2 `add_assoc`"). Matt submits his own solutions through the same path.

To decide before τ2.1: how the template ships blanks while Matt's copy holds his solutions.

## Later

- Prelude pages, then one page per τ section as Matt finishes it
- `#explain` (see README, Phase 3)
- Homepage card on mattkelly.io (not yet)
