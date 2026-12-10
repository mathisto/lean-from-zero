import Analysis.Section_8_2
open Chapter8 Chapter7

-- Lemma 8.2.7's conclusion `¬ AbsConvergent (...)` holds trivially on any finite index set,
-- so it cannot be used to conclude `Infinite A_plus` / `Infinite A_minus` as the
-- Riemann rearrangement proof (hA_plus_inf, hA_minus_inf) needs.
theorem not_absConvergent_of_finite {X : Type} [Finite X] (f : X → ℝ) : ¬ AbsConvergent f := by
  intro h
  obtain ⟨g, hg, _⟩ := h
  have : Finite ℕ := Finite.of_injective g hg.1
  exact not_finite ℕ

example (a : ℕ → ℝ) (hfin : Finite {n | a n ≥ 0}) :
    ¬ AbsConvergent (fun n : {n | a n ≥ 0} ↦ a n) :=
  have := hfin; not_absConvergent_of_finite _

-- The AbsConvergent' version (true for finite sets) is what would force infiniteness:
example (a : ℕ → ℝ) (hfin : Finite {n | a n ≥ 0}) :
    AbsConvergent' (fun n : {n | a n ≥ 0} ↦ a n) :=
  have := hfin; AbsConvergent'.of_finite _
