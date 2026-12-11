# Lean From Zero

Matt is learning mathematics from its foundations in Lean 4, working through Terence Tao's Analysis I and its Lean companion, in public. This repo holds his study notes and the explainer site at `lean-from-zero.mattkelly.io`. The study plan is `README.md`. His proofs live in a separate fork, `~/projects/analysis` (`mathisto/analysis`, with `upstream` set to `teorth/analysis`).

## Tenets

1. **The statement is what people must check.** The kernel checks proofs; only a reader can check that a statement says the right thing. Every page leads with reading: an English reading first, then the elaborated form, then the proof.
2. **Every snippet compiles.** All Lean on the site is checked by Lean at build time. No hand-typed Lean in prose. `sorry`, custom `axiom` and `native_decide` are flagged wherever they appear.
3. **Our notes follow the work.** Tao's companion text appears for every τ section, credited and unedited. Our notes, readings and figures for a section appear only after Matt has worked through it. Pages report real status; no invented progress, quotes or experiences.
4. **Our words, Tao's credit.** Never reproduce the book's text: explain in our own words and cite it. The companion's text and code (Apache-2.0) are shown with attribution and never edited.
5. **Matt's voice, Matt's approval.** Matt thinks out loud; drafts are written from that and he approves them before they ship. Never publish dictation verbatim.
6. **Deliverator frame, mathematical content.** The Deliverator palette and Iosevka (Etoile for headings, Aile for body, Iosevka for code). Not the custom "Deliverator Workshop" faces. Every template change passes the `ui-ux` gate: uxlint, `impeccable detect` on the served page, and a 390/1280 render.
7. **Figures teach.** An interactive figure ships only if it makes the reader predict or act on the idea, and the page reads in full without it. It works by keyboard and single tap, states its result in text, and holds still under reduced motion.

## Introduce before naming

Every idea gets a plain-English introduction before code names it, and every name in a code block (a type, a constructor, a keyword such as `inductive` or `deriving`) is explained at its first use. Abbreviations follow the full word: "successor" first, then "Lean shortens it to `succ`". Keep the names Lean and Tao's companion use, so the reader meets them once (Matt, 2026-12-10).

## τ notation

A section of Tao's Analysis I is cited as **τ2.1**, the way legal code uses §. In titles the τ mark is set large in the heading face. Write it as `τ2.1` in source and prose; never "Section 2.1" or "Tao 2.1".

Our Lean prelude is marked **λ**: λ0.0 is Reading Lean, λ0.1 is Numbers from nothing. τ is for Tao, λ for Lean (it is the lambda of λ-calculus, which Lean still accepts for `fun`).

## Workflow per τ section

1. Matt reads the section and talks through it; readings go in `readings/`, the session in `journal/YYYY-MM-DD.md` (templates in `README.md`).
2. He fills the `sorry`s in the fork, one commit per exercise saying what was proved.
3. When the section is done, draft its notes and figures from his readings and surprises; he approves; they ship.

The glossary (`site/glossary.toml`) grows from Matt's questions: when he asks what a term means, answer, then add or extend its entry in our words, citing where it is taught. He reviews new entries in a batch before each deploy.

## Site

Build with `cd site && lake exe cache get && lake build && lake exe build-site --output _out && lake build @Analysis:literateHtml && python3 annotate.py` (the cache step once per Mathlib bump; the literate step takes about 10 minutes cold, then is cached). The last two steps render Tao's companion pages to `_out/tau/` and add our layer to every page, his and ours: τ marks link to our page for that section, or to Tao's when we have none yet, cited labels link to their declaration with the statement on hover, and the first mention of each glossary term (`site/glossary.toml`) links to where we teach it, with its definition on hover. On his pages it also adds the τ mark and the credit line; it never edits his words or code. Write τ2.1 in prose and it becomes a link: no manual links to sections. Edits to `site/static/` need `build-site` again before `annotate.py`, which copies nothing from `static/`. The site requires Tao's companion at a pinned commit in `site/lakefile.lean`, so a page can `import Analysis.Section_2_1` and show his declarations; bump the pin together with the fork. A failing Lean block or a `leanOutput` that differs from Lean's real output fails the build. Page titles carry their mark: `#doc (Page) "τ2.1 The Peano axioms"`, or `"λ0.0 Reading Lean"` for the prelude (λ marks our Lean prelude, τ marks Tao's sections); the template sets the mark large. Pages live in `site/LeanFromZero/Pages/`; add each to `path` in `site/LeanFromZero/Path.lean` and to `Main.lean`. The template ends every marked page with a Next link to the following stop in `path`, so pages carry no hand-written Next section.

## Git

- `main` always builds. Commit straight to it; branch only for work that spans sessions.
- Commit at each verified step with a message that says what changed and why. Push in the same breath. No attribution footers.
- Track work in `ROADMAP.md`, not GitHub Issues. Decide in conversation, then just make the change.
