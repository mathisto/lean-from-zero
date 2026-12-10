# Design: a programmer's annotated Analysis I

**Status: ACCEPTED** (Matt, 2026-12-09). Decisions: tenets 3 and 7 as proposed (now in `AGENTS.md`); the Lean server is tailnet-only first; the glossary grows from Matt's questions during reading sessions; the name stays Lean From Zero, with "a programmer's annotated Analysis I" as its line. Phase 1 is next.

**TL;DR.** Each τ section page becomes Tao's own companion page for that section, built from our fork of `teorth/analysis` with his full text and Lean, and enriched by us: margin notes beside his text, hover definitions for terms, a hover on every "Axiom 2.2" that shows what Axiom 2.2 says, math set by KaTeX, highlighted and hoverable Lean, a Run button that sends a block to a Lean server on the lab, and small interactive figures that make the reader predict and then see the idea. The prelude (0.0, 0.1, …) stays as hand-written pages. The parts any reader of Tao's site would want go back upstream; our notes stay ours.

## What exists

- **Tao's site** is built by Verso's literate mode: `lake build :literateHtml` turns every `Analysis/Section_*.lean` into a page, with module docstrings as prose, declaration docstrings as text (`docstrings_as_text = true`), static hovers and goal states, KaTeX, search and a copy button. A local build of all sections takes about 4 minutes.
- **It is configurable without forking Verso:** `literate.toml` takes `extra_css`, `extra_js`, theme variables (`theme`, `theme_dark`) and per-module options.
- **Every declaration has a stable anchor** (`#Chapter2___Nat___succ`), and Tao's labels sit in their own paragraph above the declaration they introduce ("Axiom 2.2 (Successor of a natural number is a natural number)").
- **Our site** is a Verso blog with the Deliverator skin, the 0.0 and 0.1 prelude pages, and Tao's companion as a pinned Lake dependency.

## The page

One τ page, top to bottom:

1. Tao's text and Lean exactly as his site renders them, credited, never edited (Apache-2.0; tenet 4 still bars the book's own text).
2. **Margin notes** beside the declarations they discuss: our reading of the statement in English, what surprised Matt, links to the primer. On a phone they become disclosures under the declaration.
3. **Label hovers:** every mention of "Axiom 2.2", "Proposition 2.1.16" or "Exercise 2.2.1" shows that item's label, its statement and a link to it. The index is generated from Tao's own label paragraphs, so it stays correct as his files change.
4. **Glossary hovers:** terms such as *inductive type*, *instance*, *Cauchy sequence* and *junk value* show a short definition in our words with a link to the primer section or τ page that teaches it. The glossary is one data file; each term is defined once.
5. **Interactive figures** (`explorables`) where an idea is better seen than read: a reader commits to a prediction, the figure checks it, then the reader sweeps a parameter to see the whole family. The page reads in full without them.
6. **Run** on each code block: opens the block, with the section's imports, in our Lean server (phase 3), later inline (phase 4).

## Architecture

- **Two generators, one site.** The blog builds the prelude and index; Tao's literate build, from our fork at the pinned commit, builds the τ pages under `/tau/`. Both load the Deliverator CSS through `extra_css` and theme variables, so they read as one site.
- **Our layer is data plus one build step.** `notes/Section_2_1.md` holds notes keyed by declaration name; `glossary.toml` holds terms; `explore/<name>.js` holds figures. A small stdlib-only tool reads the literate output and writes the final pages: it inserts notes as `<aside>` beside the anchored declaration, wraps label mentions and glossary terms in hover targets, and places figures. Notes and hovers are in the HTML, so they work without JavaScript; only the tooltips need it, and Tao's pages already load tippy.
- **The build stays honest (tenet 2):** a note that names a declaration that does not exist fails the build, and a figure that claims a statement links to the declaration that proves it.

## Interactive figures

The research behind this is in the 2026-12-09 session; the evidence is modest but consistent. Interactives help when they make the reader predict or act (Crouch et al. 2004: predicting a demonstration beat watching it, and watching alone did nothing), when the motion carries the idea rather than decorating it (Höffler & Leutner 2007, d ≈ 0.4 for representational animation), and when the representations are linked: the number line, the quantifiers and the Lean statement change together (Ainsworth's DeFT). Readers ignore interactives that are not central to the point (Distill, Hohman et al. 2020).

- **Format:** a Verso `block_component +directive explorable` in the prelude pages and the same markup inserted by the build step on τ pages: a `<figure>` whose caption is the fallback text.
- **Technology:** hand-written SVG and plain JS, one file of a few KB per figure, native `<input type="range">` and buttons; no D3, JSXGraph, Desmos or GeoGebra (size, licenses, keys).
- **Accessibility:** everything works by keyboard and by single tap (dragging is optional, WCAG 2.5.7); a live text readout states the result; motion stops under `prefers-reduced-motion`; color is never the only signal; it lays out at 320 px.
- **First figures:** τ2.1, fake number systems beside the Peano axiom each one breaks (a cycle back to 0 breaks Axiom 2.3, two numbers with one successor break 2.4, a second chain breaks 2.5). τ5.1, a Cauchy explorer: pick N for a given ε, see the first pair of terms that breaks it, then sweep ε. Nothing comparable exists for Cauchy sequences, sup or Peano counter-models.

## Live Lean

Lean cannot run in a browser: the WebAssembly build is gone and not on the FRO roadmap, and Mathlib is about 5 GB. So live evaluation needs a server.

- **Engine:** self-hosted lean4web (what live.lean-lang.org runs), with the companion as a project pinned to our commit. Each session is a `lake serve` in bubblewrap with the project read-only and no network.
- **Caps lean4web lacks:** a memory cap per session (cgroup `MemoryMax`), a short CPU and wall-clock limit, a global cap on sessions, refusal when host memory is high and an idle kill (both as lean4game does), all in an unprivileged LXC holding nothing private, behind Cloudflare with rate limits. Estimated 1–3 GB and one core per active reader (unmeasured).
- **Run links:** `#project=Analysis&codez=…`, encoded the way Verso's tutorial genre already does.
- **Inline later:** an embedded editor or a warm REPL pool (Kimina-style) for true run-this-block output, only once the links show readers use it.

## Upstream

- **To Verso's literate mode:** label hovers (index Tao-style label paragraphs, link every mention). This helps every literate site, Tao's included, and is a natural Verso feature rather than a script in one repo.
- **To Tao:** run links once a public server exists (his `literate.toml` can point at it), the glossary if he wants it, and the parked review (`upstream/2026-12-09-companion-review.md`).
- **Ours only:** margin notes, figures, the Deliverator skin.

## Phases

1. **τ2.1 pilot:** build Tao's literate site from the fork with the Deliverator skin under `/tau/`, the build step with label hovers and the glossary, no notes yet. Gate: ui-ux, impeccable, the 390/1280 render, and Matt's eye.
2. **First figure:** the Peano fake-systems figure on τ2.1, then critique before a second.
3. **Lean server on the lab**, tailnet-only, Run links on τ pages; homelab doc with caps and undo.
4. **Public**, after Matt approves; then inline runs if the links get used.
5. **Upstream:** label hovers proposed to Verso; Run links offered to Tao.

Notes for τ2.1 arrive when Matt has read it (tenet 3, rewritten below).

## Decisions for Matt

1. **Tenet 3** becomes "Our notes follow the work": Tao's companion text appears for every section, credited; our notes, readings and figures for a section appear once Matt has worked through it. **Tenet 7 (new):** "Figures teach": a figure ships only if it makes the reader predict or act on the idea, and the page reads in full without it.
2. **Lean server exposure:** tailnet-only first, public later (recommended), or public from the start.
3. **Glossary voice:** definitions are drafted from Matt's readings and the primer, and he approves them in batches like any other copy (tenet 5).
4. **Name:** keep "Lean From Zero" with "a programmer's annotated Analysis I" as its line, or rename.
