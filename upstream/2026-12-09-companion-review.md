# Review of Tao's companion, 2026-12-09

**Status: PARKED** (Matt, 2026-12-09). Set aside for later; nothing sent upstream. To pick it up: check the items still apply to upstream `main` (the line numbers are against `554b68e`), then follow "How to send it" at the end. The MeasureTheory/Misc findings are section 8.

**TL;DR.** A read of `teorth/analysis` at `554b68e` (Lean v4.36.0) for anything worth sending upstream. In the Analysis I sections no exercise is false as formalized (issue #517 caught those, and they are fixed). The MeasureTheory and Misc folders do have false statements: two exercises and an uninhabitable example class (section 8). In the Analysis I sections what is left is four statements that say less than the book, two declarations stranded in the wrong namespace, a set of wrong cross-references, docstrings that contradict their statements, names that contradict their statements, and typos. Nothing has been sent; Matt picks what goes, and in what form.

**Method.** The build log (500 warnings, tallied below), `codespell`, and six parallel reviews by chapter: 2–3, 4–5, 6–7, 8–9, 10–11 plus appendices, and MeasureTheory/Misc. Each review had to back a claim about a statement with a Lean file that proves the counterexample against the real repo; the main session re-ran those files (all check, none uses `sorry`). They are in `evidence/`; check one with `lake env lean <file>` from `../analysis`. Book numbering could only be judged against neighboring declarations, since we have no copy of the text here; items that depend on the book are marked **unverified**. No open issue or PR covered any item (searched by declaration name).

## 1. Statements that say less than the book (verified in Lean)

| Where | What is wrong | Fix |
|---|---|---|
| `Section_9_5.lean:22,27` `RightLimitExists`, `LeftLimitExists` | No adherence condition. When `x₀` is not adherent to `X ∩ (x₀,∞)` the filter is `⊥`, so the limit "exists" with every `L`, and `right_limit` is an arbitrary choice instead of the docstring's junk value 0. For `X = Iic 0`, `f ≡ 0`, `x₀ = 0`, `HasJumpDiscontinuity` is equivalent to that arbitrary value being nonzero: neither provable nor refutable. The book's Definition 9.5.1 requires adherence. | Add `AdherentPt x₀ (X ∩ .Ioi x₀) ∧` (and the left analogue). `right_limit.eq` already carries the hypothesis. |
| `Section_8_2.lean:456` `divergent_parts_of_divergent` (Lemma 8.2.7) | The conclusion uses `AbsConvergent`, which is false on every finite index set, so the lemma also holds when the positive or negative part is finite. The Riemann rearrangement proof (lines 475–476) needs both parts infinite, which in the book comes from this lemma. | State it with `AbsConvergent'`. |
| `Section_7_1.lean:322` `Finset.sum_finite_col_row_counts` (Exercise 7.1.7) | `a : Fin n → Fin m` caps each `aᵢ` at `m-1`; the book allows `aᵢ = m`, and the docstring's "0-indexed shift" moves `j`, not the range of `aᵢ`. | `a : Fin n → Fin (m+1)`; the review has a full proof of the corrected statement. |
| `Section_4_2.lean:295` `Rat.antisymm`, `Section_5_4.lean:175` `Real.antisymm` | `x < y ↔ y > x` is `Iff.rfl`, since `>` is notation for flipped `<`; the exercise is empty. The book's version has content because it defines `>` through positivity. | Restate as `x < y ↔ (y - x).isPos`, or drop. |

Weaker, **unverified**: `Section_6_7.lean:148` `Real.ratPow_nonneg` (Prop 6.7.3(a)) says `≥ 0` where its Chapter 5 twin `Real.ratPow_pos` (Lemma 5.6.9(a)) says `> 0`, and the rest of 6.7.3 mirrors 5.6.9; `Section_5_3.lean:320` `¬ BoundedAwayZero (fun n ↦ 1 - 10^(-(n:ℤ)))` holds only because the term at `n = 0` is 0.

## 2. Declarations in the wrong namespace (verified)

- `Section_9_9.lean:117` `Chapter6.Sequence.equiv_const` is declared after `namespace Chapter9`, so its real name is `Chapter9.Chapter6.Sequence.equiv_const`; its siblings at lines 95 and 100 are in `Chapter6.Sequence`.
- `Section_6_1.lean:603,621` `Chapter5.Sequence.IsCauchy_iff` and `equiv_rat` sit inside `namespace Chapter6`, so dot notation (`a.IsCauchy_iff`) cannot find them.

## 3. Reading the companion (verified)

- `Section_7_2.lean:35` `Series.instCoe` is a structure literal with no `@[coe]` function, so every goal in 7.2–7.5 prints as `{ m := 0, seq := fun n => if n ≥ 0 then … }.converges` instead of `(↑a).converges`. Chapter 6 does this right with `@[coe] Sequence.ofNatFun`. For a reader learning from the goal view, this is the most visible problem in the repo.
- `Section_7_3.lean:27` `Series.partial_of_nonneg` is an `abbrev` holding a `sorry`, with no docstring or exercise label, and three later proofs depend on it.
- Redundant exercises: `Rat.instCommRing` (`Section_4_2.lean:195`) and `Real.instCommRing` (`Section_5_3.lean:292`) restate `mul_assoc := by sorry`, already an exercise in the `CommMonoid` instance; `Real.instField` (`Section_5_3.lean:443`) leaves `inv_zero` as `sorry` though `Real.inv_zero` is proved at line 419. Both files compile with the lines removed.

## 4. Cross-references that point to the wrong item

- `Section_3_1.lean`: "Axiom 3.8" is used for infinity and, in `Section_3_2.lean:35`, for universal specification; the docstrings call singleton and pair "Axiom 3.3(a)/(b)" and union "3.4", while the class comments (lines 88–91) say 3.4 and 3.5.
- `Section_11_4.lean:147` `IntegrableOn.min` says "Theorem 11.4.5"; it is the min half of Theorem 11.4.3 (11.4.5 is the product theorem).
- `Section_11_1.lean:443` `BoundedInterval.le_max` says "Lemma 11.1.8" after Definition 11.1.16; almost certainly 11.1.18.
- `Section_11_2.lean:86` repeats "Definition 11.2.5 (Piecewise constant functions I)"; the second is "II".
- `Section_6_3.lean:120` `lim_of_exp` says "Proposition 6.3.1", which is the number of Definition 6.3.1 in the same file; it follows Proposition 6.3.8 and Example 6.3.9.
- `Section_5_6.lean:103` `Real.root` says "Definition 5.6.2", also used at line 70.
- **Unverified:** `Section_3_1.lean:510–520` Proposition 3.1.27 labels (f)/(g); Exercise 3.1.2 covers three of its six inequalities (none involving {{∅}}); `Section_3_5.lean:168` points to "Exercise 3.5.10" for what the file labels Example 3.5.10; `Section_8_5.lean:121` cites Exercise 8.1.2 in Section 8.5.

## 5. Docstrings and names that contradict the statement

- `Section_3_1.lean:429,438` the parentheticals of `specification_axiom` ("membership") and `specification_axiom''` ("subset") are swapped.
- `Section_7_5.lean:24` `Series.root_test_pos` still says "a technical condition is needed to ensure the limsup is finite"; the hypothesis was removed in 273a566.
- `Section_10_5.lean:38` `Filter.Tendsto.of_div'` takes its hypothesis on `Icc a b` and concludes on `Ioc a b` (equivalent, but not the book's form).
- Names: `Int.sq_nonneg_of_pos` takes `0 ≤ n`; `EReal.neg_of_lt` takes `≤`; `Series.sum_of_nonneg_lt` concludes `≤`; `convergent_iff_subseq` states `TendsTo`; `Sequence.IsCauchy.convergent` goes from `Convergent` to `IsCauchy`; `ContinuousAt.iff_eq_left_right_limit` states `ContinuousWithinAt`; `StrictMono.iff`/`StrictAntitone.iff` state the `On` forms; `BoundedInterval.max_le_iff` is one direction, with implicit hypotheses a caller cannot pass; `PiecewiseConstantOn.RS_of_extend` takes an `α` it never uses.

## 6. Typos (all in comments or docstrings)

| File | Line | Fix |
|---|---|---|
| Section_2_1 | 17 | "`Chapter2.Nat`,abbreviated": add a space |
| Section_2_2 | 272, 276 | "a ̸= b" has a stray combining slash (U+0338) |
| Section_2_epilogue | 18 | "In second half" → "In the second half" |
| Section_3_1 | 8, 79 | "Zermelo-Frankel" → "Zermelo-Fraenkel" |
| Section_3_1 | 25 | "and their attendant axioms" → "its" |
| Section_3_1 | 75 | "multiple universe" → "universes" |
| Section_3_1 | 819 | "acquiant" → "acquaint" |
| Section_3_3 | 391–392 | "same type of `f`" → "same type as `f`" |
| Section_3_5 | 66 | "a object" → "an object" |
| Section_3_5 | 262 | "set up some an analogue" → "set up an analogue" |
| Section_3_epilogue | 56 | "`ZF.omega`" → "`ZFSet.omega`" |
| Section_4_1 | 21 | "ring operations and order these integers" → "on these integers" |
| Section_5_1 | 183 | "Example 5.1.5:The": add a space |
| Section_5_2 | 15 | "Notion of an ε-close" → "Notions of ε-close" |
| Section_5_2 | 35 | raw `$ε$` prints literally in Verso |
| Section_5_epilogue | 149, 153 | "Convertion" → "Conversion" |
| Section_6_1 | 75, 102, 106 | variable names in docstrings copied from Chapter 5 (`n₁`, `s`) |
| Section_7_5 | 14 | stray "/" after "ratio tests" |
| Section_8_3 | 18–19 | module doc copied from 8.2 promises summation API that 8.3 lacks |
| Section_9_3 | 31 | "the books uses" → "the book uses" |
| Section_9_3 | 43, 48 | "accomodate" → "accommodate" |
| Section_10_1 | 18–19 | "in such cases" twice in one sentence |
| Section_11_8 | 29 | stray `x` in "a function `x` `f`" |
| Appendix_B_1 | 6, 8 | "Am implementation" → "An"; "represenated" → "represented" |
| Appendix_B_2 | 9 | "integer part of the natural numbers": probably "real numbers" |

Leftover debug `#check`s: `Section_4_4.lean:61,62,70`, `Section_5_epilogue.lean:197–199`.

## 7. Build warnings

500 warnings at `554b68e`, nearly all from the v4.36.0 bump: `Mathlib.Tactic.Peel.peel` deprecated (38), `[Hypotheses]` instance without free variables (33), `push Not` made no progress (31), `ENNReal.summable` and friends deprecated (26), unused simp arguments and unused tactics (24), and one "consider adding `module`" warning per file. The maintainers bump the toolchain themselves (#736, #738), so a cleanup PR should be offered, not sent cold.

## 8. MeasureTheory and Misc

False as stated (verified in Lean; files in `evidence/`, prefixed `mt_` and `misc_`). The first two counterexamples use companion exercises that are true but still `sorry`; the third uses only Lean's standard axioms.

| Where | What is wrong | Fix |
|---|---|---|
| `MeasureTheory/Section_1_1_2.lean:1251` `JordanMeasurable.measure_of_equidecomposable` (Exercise 1.1.17) | The pieces need not be Jordan measurable, and "disjoint interiors" is vacuous for pieces with empty interior. Split [0,1] into rationals and irrationals in [0,½) and [½,1], translate the upper two by −½: the hypotheses hold, but the measures are 1 and ½. | Add `(hP : ∀ i, JordanMeasurable (P i)) (hQ : ∀ i, JordanMeasurable (Q i))`. |
| `MeasureTheory/Section_1_1_3.lean:1117` `JordanMeasurable.iff_integrable` (Exercise 1.1.25) | False for an empty interval: with `I = Icc 1 0`, `f = 0`, the left side fails (`RiemannIntegrableOn` needs a nonempty interval) and the right side holds. Its siblings carry `hnonempty`. | Add `(hnonempty : I.toSet.Nonempty)`. |
| `Misc/Probability.lean:74` `FinitelyAdditive.ExampleProb` | Asks for ℙ(E \ G) = 0.4 and ℙ(Gᶜ) = 0.3, but E \ G ⊆ Gᶜ, so no instance exists and `ExampleProb.map` is vacuous. | Change one constant, e.g. ℙ(Gᶜ) = 0.7, and recheck the others. |
| `Misc/SI.lean:187–207` | Wrong dimensions: inductance (gives s⁻³ A⁻³; a henry is kg m² s⁻² A⁻²), magnetic flux density (length 1; a tesla has length 0), Boltzmann's `k` (energy **plus** temperature; J/K is minus), Avogadro's `N_A` (amount; 1/mol is −1), `ε₀` and `μ₀` (missing the per-metre). No file uses them yet. | `voltage_unit + time_unit - current_unit`; `- (2 • length_unit)`; `energy_unit - temperature_unit`; `Scalar (-amount_unit)`; subtract `length_unit` from `ε₀` and `μ₀`. |

Other MeasureTheory items:

- `Section_1_2_1.lean:4184` `Lebesgue_outer_measure.univ` takes `{hd : 0 < d}` as an implicit argument that can be neither inferred nor passed, so the lemma cannot be used (verified). Fix: `(hd : 0 < d)`.
- `Misc/equational.lean` is imported by nothing and never built, the same shape as PR #737. It compiles on its own.
- `Section_1_1_2.lean:902` `measure_of_translate` says "translation invariance" but proves only `≤`.
- `Section_1_2_0.lean:1487` the docstring says the outer measure of the rationals "is zero rather than infinite (I think)", while the statement says `2*R`.
- `MeasureTheory/README.md:18` links `Section_1_2.lean`/`.html`; the file is `Section_1_2_0`.
- `Section_1_3_3.lean:11–17` `∀ x, g x ≤ f x ∧ R = hg.integ` puts the second conjunct inside the `∀` (harmless here, but not what it means).
- Duplicates: `exercise_1_2_1_union` and the example near line 415 of `Section_1_2_0`; `Bornology.IsBounded.inElementary` and `IsElementary.contains_bounded`; `LebesgueMeasurable.empty` and `empty'`; Lemma 1.2.13 items ordered (iv), (vi), (v).
- Already noted in the source, not new: `instDistribMulAction` in `Section_1_4_3` leaves an unprovable `smul_add`.
- Typos in `Misc/UnitsSystem.lean`: "free module inan group" (line 12), "Existing units implications" → "implementations" (line 17).

## How to send it

Upstream's `CONTRIBUTING.md` asks for feedback and forbids golfing; #517 shows the house format for statement problems (permalink, counterexample, suggested fix, one item per heading). A sensible split, smallest first:

1. One PR: typos (section 6). No statements change.
2. One PR: cross-references and docstrings (sections 4 and 5, verified items only), plus the two namespace fixes and `@[coe]` for series.
3. One issue in the #517 format: section 1, with the Lean counterexamples attached, since changing an exercise statement is Tao's call.
