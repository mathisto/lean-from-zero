# Lean From Zero: Math From the Ground Up

The goal: learn mathematics from its foundations using Lean 4, reading every definition and statement formally, building toward real analysis with Terence Tao's *Analysis I* and its official Lean companion. Work in public like Dan Abramov's fork. Over time, build a small Lean tool (`#explain`) that renders statements into traceable English, as both a learning aid and an answer key.

Two skills grow together:

1. **Reading Lean**: given any statement, say exactly what it claims, and spot when it doesn't say what it appears to.
2. **Doing math**: prove things from the ground up, starting from an inductive definition of the natural numbers.

---

## Core principles

**The statement is what humans must check; the kernel checks the proof.** A proof is correct if Lean accepts it. Whether it proves the *right thing* depends entirely on the statement (the part after `theorem name :` and before `:=`). Spec vs implementation: the kernel is a perfect test suite against a spec it can't judge.

**Read before you prove.** For every statement: write an English reading first, then check it against the elaborated form, then prove.

**Lean definitions are engineering decisions.** When a naive definition and Mathlib's differ, ask *why they chose theirs*. That's where the design reasoning lives.

**Rigor is not intuition.** Lean tells you what's true, rarely why it's natural. Keep the book and a pencil alongside.

**Trust base.** Lean's kernel plus three axioms: `propext`, `Quot.sound`, `Classical.choice`. Use `#print axioms foo` to see what any proof depends on. Watch for `sorry`, custom `axiom` declarations, and `native_decide`, all of which widen the trust base.

---

## Folder layout

Two sibling git repos:

```
lean-from-zero/            <- this repo (public)
├── README.md              <- this plan
├── AGENTS.md              <- tenets and workflow
├── journal/               <- dated notes, one file per session
├── readings/              <- English translations of statements, checked
├── site/                  <- the explainer at lean-from-zero.mattkelly.io
└── workspace/             <- your own Lake project (MyNat, experiments, later #explain)

analysis/                  <- fork of teorth/analysis (solutions go here)
```

`analysis/` is a real fork on GitHub (`mathisto/analysis`) with Tao's repo as `upstream` so you can pull his updates.

---

## Phase 0: Setup

1. Install VS Code and the official **Lean 4** extension. Its setup guide installs `elan` (the toolchain manager, rustup/rbenv-shaped). If you prefer the CLI route, follow the install page on lean-lang.org.
2. Fork https://github.com/teorth/analysis on GitHub, then:

   ```bash
   mkdir lean-from-zero && cd lean-from-zero
   git clone git@github.com:<you>/analysis.git
   cd analysis
   git remote add upstream https://github.com/teorth/analysis.git
   ```

3. The Lean project lives in a subdirectory of the repo (check the README; at last look it was `analysis/`). From there:

   ```bash
   lake exe cache get   # pulls prebuilt Mathlib; skips an hour of compiling
   lake build
   ```

   Expect a few GB of disk.
4. Create your scratch project in `workspace/` with Mathlib as a dependency (follow the "create a project depending on Mathlib" instructions in the Mathlib docs), and run `lake exe cache get` there too.
5. Sanity check: open any `.lean` file, type `#check Nat.add_comm`, and confirm the infoview panel shows its type.

**Done when:** the companion builds, and `#check` works in both projects.

---

## Phase 1: Warm-up (browser, can start today)

**Natural Number Game**: https://adam.math.hhu.de (pick the Natural Number Game). Builds addition, multiplication, powers, and order from `zero` and `succ`. Overlaps Tao's Chapter 2 almost exactly, so this is a warm-up, not a detour.

**Starter file** (paste into https://live.lean-lang.org):

```lean
inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat
  deriving Repr

namespace MyNat

-- Addition, defined by recursion on the second argument
def add : MyNat → MyNat → MyNat
  | n, zero   => n
  | n, succ m => succ (add n m)

instance : Add MyNat := ⟨add⟩

-- "For any n, n + 0 = n"   (true by computation)
theorem add_zero (n : MyNat) : n + zero = n := rfl

-- "For any n, m: n + succ m = succ (n + m)"   (true by computation)
theorem add_succ (n m : MyNat) : n + succ m = succ (n + m) := rfl

-- "For any n, 0 + n = n"   (needs induction: rfl fails)
theorem zero_add (n : MyNat) : zero + n = n := by
  induction n with
  | zero => rfl
  | succ m ih => rw [add_succ, ih]

end MyNat
```

Why `rfl` works for `add_zero` but not `zero_add`: `add` recurses on its second argument, so `n + zero` computes and `zero + n` is stuck when `n` is a variable. Definitional vs propositional equality, in one example.

Peano's axioms are not assumed here. They're theorems that fall out of the inductive definition. The recursor that Lean generates for `MyNat` *is* induction.

**First reading exercise.** Translate both to English. Which is true?

```lean
theorem a : ∀ n : MyNat, ∃ m : MyNat, m = MyNat.succ n
theorem b : ∃ m : MyNat, ∀ n : MyNat, m = MyNat.succ n
```

<details>
<summary>Answer</summary>

`a`: every number has a successor. True (take `m := succ n`).
`b`: there is a single number that is the successor of every number. False.
Same symbols, swapped quantifier order, completely different claim. This is the classic misformalization trap.
</details>

**Done when:** you've finished the Addition and Multiplication worlds of NNG and can explain every line of the starter file.

---

## Phase 2: Tao's Analysis I companion

Repo: https://github.com/teorth/analysis
Each section has a Verso page (text + interactive Lean), generated docs, and the Lean source. The book is the primary text; the Lean is the annotated companion.

Design note: Tao uses textbook definitions at first, then transitions to Mathlib's standard definitions from Chapter 3 onward. That transition is itself a lesson: watch how a from-scratch definition gets swapped for the library one and what changes.

Rough arc:

| Chapter | Content | What you're really learning |
|---|---|---|
| 2 | Natural numbers (Peano axioms, addition, multiplication) | Inductive types, recursion = induction |
| 3 | Set theory (sets, functions, images, cardinality) | How Lean models sets vs types |
| 4 | Integers and rationals | Building numbers as quotients (equivalence classes) |
| 5 | The real numbers | Cauchy sequences; why reals are hard |
| 6+ | Limits, series, continuity, derivatives, integrals | Mathlib idioms, filters, real analysis |

**Per-section workflow:**

1. Read the section in the book.
2. For each Lean statement, before proving: write your English reading in `readings/`.
3. Check your reading against the elaborated form (see "Reading tools" below). Note any surprises.
4. Fill the `sorry`s. Commit per exercise or per section, with messages that say what you proved.
5. Journal entry: what clicked, what didn't, which definitions surprised you and why.

**Pace:** Tao spends five chapters getting to the reals. The companion is enormous (on the order of 2000 sorries). This is a long project; a section per week is a fine cadence.

---

## Reading tools (built into Lean, use from day one)

```lean
set_option pp.explicit true      -- show implicit arguments
set_option pp.coercions true     -- show casts like ↑n
set_option pp.all true           -- show everything (ugly, honest)

#check foo          -- the statement (type) of foo
#print foo          -- the full definition
#print axioms foo   -- which axioms the proof depends on
```

Hovering over anything in VS Code shows its type and docs. The infoview's goal panel is where you actually learn to read: click through proofs line by line and watch the goal change.

---

## The Curry-Howard cheat sheet

Logic and programming are the same thing viewed twice.

| Logic | Lean / programming |
|---|---|
| P → Q | a function from proofs of P to proofs of Q |
| P ∧ Q | a pair (struct with two fields) |
| P ∨ Q | a tagged union (enum with two variants) |
| ¬P | a function `P → False` |
| ∀ x, P x | a function taking any x and returning a proof for that x |
| ∃ x, P x | a pair: a witness x plus a proof about it |
| induction | structural recursion |
| a = b | `Eq a b`, an inductive type whose only constructor is `Eq.refl a : a = a` |

---

## Statement-reading checklist

When reading any statement, check:

- **Quantifier order.** `∀ ∃` vs `∃ ∀`.
- **Vacuous hypotheses.** Contradictory assumptions make anything provable (`theorem x (h : 1 = 2) : P` means nothing).
- **Implicit and instance binders.** `{α : Type*} [Field α]` means "for any field α." Read the binders, not just the body.
- **Coercions.** `↑n` might mean "n viewed as a real." Whether a cast happens changes the claim.
- **Junk values.** In Lean, `5 - 7 = 0` on `Nat`, and `1 / 0 = 0`. A statement can be true for silly reasons.
- **Definitions behind names.** `RiemannHypothesis` is just a name. What does it unfold to? Use `#print`.
- **Weakened claims.** "For some" where the source says "for all," a narrower domain, a dropped hypothesis that was actually needed elsewhere.

---

## Phase 3: The `#explain` tool (start after Chapter 2 or so)

A Lean-side metaprogram that renders a statement into English with every clause traceable to a rule. Deterministic, so it serves as an answer key for checking your readings.

**Design decision: the LLM stays out of the Lean tool.** Lean produces the deterministic rendering; grading your reading against it happens elsewhere (chat, or a separate script later). The answer key stays mechanically trustworthy; the fuzzy part stays clearly labeled as fuzzy.

**Build order:**

1. **Connectives and quantifiers.** `#explain foo` looks up the constant (`getConstInfo`), opens binders (`forallTelescope`), pattern-matches the body (`And`, `Or`, `Not`, `Iff`, `Eq`, `Exists`, implications), prints English via `logInfo` with each clause tagged by the rule that produced it. Write a custom `Expr` walker rather than hooking Lean's delaborator: more code, but every output line traces to a rule you wrote.
2. **Binders and typeclasses.** Implicit arguments, instance binders (`[Field α]` → "for any field α"), visible coercions.
3. **Rule registry.** An `@[english]` attribute so adding a concept means adding a rule, not editing the walker.
4. **Definition unfolding.** Recursively render every non-core definition the statement depends on, depth-limited. This is the phase that actually catches misformalizations.

Prior art to study: Kyle Miller and Patrick Massot's "Informal Lean" prototype (Lean module in, interactive HTML out, extension-based concept rules, principle: output may be clunky but never wrong). Kyle Miller's ICERM 2025 talk slides: https://kmill.github.io/informalization/icerm_talk.pdf

Learning resource for this phase: the "Metaprogramming in Lean 4" book (search for it on the Lean community site).

---

## Resources

**Primary**
- Tao's Lean companion: https://github.com/teorth/analysis
- Tao's announcement post: search "A Lean companion to Analysis I" on Terence Tao's blog (May 31, 2025)
- *Analysis I*, Terence Tao (the book itself)

**Learning Lean**
- Natural Number Game: https://adam.math.hhu.de
- Lean playground: https://live.lean-lang.org
- *Mathematics in Lean*: https://leanprover-community.github.io/mathematics_in_lean
- *Theorem Proving in Lean 4*: on lean-lang.org
- *The Mechanics of Proof* (Heather Macbeth): https://hrmacbeth.github.io/math2001

**Community**
- Lean Zulip: https://leanprover.zulipchat.com (there's an "Analysis I" stream; Tao participates)
- Dan Abramov's solutions fork: https://github.com/gaearon/analysis-solutions

**Background reading (the motives thread)**
- Yuri Manin, *Forgotten Motives: the Varieties of Scientific Experience*: https://arxiv.org/abs/1402.2155
- Grothendieck, "Standard Conjectures on Algebraic Cycles" (1969), PDF linked from https://ncatlab.org/nlab/show/standard+conjectures
- James Milne, survey on the Riemann hypothesis over finite fields: https://arxiv.org/abs/1509.00797

---

## Templates

**Reading entry** (`readings/<section>.md`):

```markdown
### Analysis.Section_2_2.<name>

**Lean:**
    <statement>

**My reading (before checking):**

**After pp.explicit / #print:**

**Diff / surprises:**
```

**Journal entry** (`journal/YYYY-MM-DD.md`):

```markdown
## What I worked on
## What clicked
## What didn't
## Definitions that surprised me (and why Lean/Mathlib chose them)
## Questions to bring to Zulip / Claude
```

---

## Milestones

- [ ] Phase 0: companion builds locally, `#check` works
- [ ] NNG: Addition World
- [ ] NNG: Multiplication World
- [ ] Starter file understood line by line; quantifier exercise done
- [ ] Analysis I Chapter 2 complete (fork pushed, readings logged)
- [ ] `#explain` v1: connectives and quantifiers
- [ ] Analysis I Chapter 3 complete
- [ ] `#explain` v2: binders, typeclasses, coercions
- [ ] Analysis I Chapter 4 complete (integers and rationals as quotients)
- [ ] `#explain` v3: rule registry + definition unfolding
- [ ] Analysis I Chapter 5: the reals
- [ ] First blog post on the experience
