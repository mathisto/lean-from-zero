import Analysis.Misc.Probability
open ProbabilityTheory FinitelyAdditive

/-- `ExampleProb` is uninhabited: `E \ G ≤ Gᶜ` forces `ℙ (E \ G) ≤ ℙ Gᶜ`, i.e. 0.4 ≤ 0.3. -/
theorem exampleProb_false {A : Type*} [BooleanAlgebra A] (ℙ : FinitelyAdditive A) (Ω : ExampleProb ℙ) : False := by
  have h1 := ℙ.mono (E := Ω.E \ Ω.G) (F := Ω.Gᶜ) (by rw [sdiff_eq]; exact inf_le_right)
  rw [Ω.prob_EG, Ω.prob_G] at h1
  norm_num at h1

#print axioms exampleProb_false
