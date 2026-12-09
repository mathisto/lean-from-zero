# Lean From Zero

Matt is learning mathematics from its foundations in Lean 4, working through Terence Tao's *Analysis I* and its Lean companion, in public. This repo holds his study notes and the explainer site at **lean-from-zero.mattkelly.io**. The study plan is `README.md`. His proofs live in a separate fork, `~/projects/analysis` (`mathisto/analysis`, with `upstream` set to `teorth/analysis`).

## Tenets

1. **The statement is what people must check.** The kernel checks proofs; only a reader can check that a statement says the right thing. Every page leads with reading: an English reading first, then the elaborated form, then the proof.
2. **Every snippet compiles.** All Lean on the site is checked by Lean at build time. No hand-typed Lean in prose. `sorry`, custom `axiom` and `native_decide` are flagged wherever they appear.
3. **A page follows the work.** A τ-section page is published only after Matt has finished that section. Pages report real status; no invented progress, quotes or experiences.
4. **Our words, Tao's credit.** Never reproduce the book's text: explain in our own words and cite it. Code quoted from the companion keeps its Apache-2.0 attribution.
5. **Matt's voice, Matt's approval.** Matt thinks out loud; drafts are written from that and he approves them before they ship. Never publish dictation verbatim.
6. **Deliverator frame, mathematical content.** The Deliverator palette and Iosevka (Etoile for headings, Aile for body, Iosevka for code). Not the custom "Deliverator Workshop" faces. Run the impeccable critique, audit and polish on every template change.

## τ notation

A section of Tao's *Analysis I* is cited as **τ2.1**, the way legal code uses §. In titles the τ mark is set large in the heading face. Write it as `τ2.1` in source and prose; never "Section 2.1" or "Tao 2.1".

## Workflow per τ section

1. Matt reads the section and talks through it; readings go in `readings/`, the session in `journal/YYYY-MM-DD.md` (templates in `README.md`).
2. He fills the `sorry`s in the fork, one commit per exercise saying what was proved.
3. When the section is done, draft its page from his readings and surprises; he approves; it ships.

## Site

Build with `cd site && lake build && lake exe build-site --output _out`. A failing Lean block or a `leanOutput` that differs from Lean's real output fails the build. Page titles carry their mark: `#doc (Page) "τ2.1 The Peano axioms"`; the template sets the mark large. Add a page to `path` in `site/LeanFromZero/Path.lean` and to `Main.lean`.

## Git

- `main` is always deployable. Work on a branch per piece of work (`tau2.1-peano`, `site/template`), merged through a PR once CI passes.
- Commit at each verified step with a message that says what changed and why. Push in the same breath. No attribution footers.
- Track work in `ROADMAP.md`, not GitHub Issues. Decide in conversation, then just make the change.
