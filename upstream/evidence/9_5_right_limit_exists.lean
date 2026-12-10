import Analysis.Section_9_5
open Chapter9

-- RightLimitExists is vacuously true when x₀ is not adherent to X ∩ (x₀,∞).
example (f : ℝ → ℝ) (L : ℝ) :
    (nhdsWithin (0:ℝ) (Set.Iic 0 ∩ .Ioi 0)).Tendsto f (nhds L) := by
  have : (Set.Iic (0:ℝ) ∩ .Ioi 0) = ∅ := by
    ext x; simp
  rw [this]; simp

example (f : ℝ → ℝ) : RightLimitExists (Set.Iic 0) f 0 := by
  refine ⟨0, ?_⟩
  have : (Set.Iic (0:ℝ) ∩ .Ioi 0) = ∅ := by
    ext x; simp
  rw [this]; simp

-- Same for X = ∅: every real L is "the" limit, so right_limit is `Classical.choose` of a
-- trivially true statement, not the docstring's junk value 0. Both L=0 and L=1 satisfy:
example (f : ℝ → ℝ) (x₀ : ℝ) : RightLimitExists ∅ f x₀ ∧
    (∀ L, (nhdsWithin x₀ (∅ ∩ .Ioi x₀)).Tendsto f (nhds L)) := by
  simp [RightLimitExists]

-- Consequence: HasJumpDiscontinuity / HasRemovableDiscontinuity at a point that is an endpoint
-- (X = Iic 0, f = 0, x₀ = 0) depend on an arbitrary choice for the missing side.
-- left side is genuinely 0:
example : LeftLimitExists (Set.Iic 0) (fun _ => (0:ℝ)) 0 := ⟨0, tendsto_const_nhds⟩
-- and `right_limit` is characterized only by the vacuous predicate, so that
-- `HasJumpDiscontinuity (Iic 0) (fun _ => 0) 0` is neither provable nor refutable.
-- What we CAN prove: the right limit "exists" and any value works.
example : RightLimitExists (Set.Iic 0) (fun _ => (0:ℝ)) 0 ∧
   ∀ L : ℝ, (nhdsWithin (0:ℝ) (Set.Iic 0 ∩ .Ioi 0)).Tendsto (fun _ => (0:ℝ)) (nhds L) := by
  have : (Set.Iic (0:ℝ) ∩ .Ioi 0) = ∅ := by
    ext x; simp
  refine ⟨⟨0, ?_⟩, fun L => ?_⟩ <;> rw [this] <;> simp

-- Dependence on the arbitrary choice: for X = Iic 0, f ≡ 0 at x₀ = 0 the left limit is genuinely 0,
-- and the right "limit" is Classical.choose of a vacuous statement, so
-- `HasJumpDiscontinuity` holds iff that arbitrary value is ≠ 0.
example : HasJumpDiscontinuity (Set.Iic 0) (fun _ => (0:ℝ)) 0 ↔
    right_limit (Set.Iic 0) (fun _ => (0:ℝ)) 0 ≠ 0 := by
  have hI : (Set.Iic (0:ℝ) ∩ .Ioi 0) = ∅ := by ext x; simp
  have hR : RightLimitExists (Set.Iic 0) (fun _ => (0:ℝ)) 0 := ⟨0, by rw [hI]; simp⟩
  have hL : LeftLimitExists (Set.Iic 0) (fun _ => (0:ℝ)) 0 := ⟨0, tendsto_const_nhds⟩
  have had : AdherentPt 0 (Set.Iic (0:ℝ) ∩ .Iio 0) := by
    rw [← closure_def']
    have : (Set.Iic (0:ℝ) ∩ .Iio 0) = .Iio 0 := by ext x; simp
    rw [this, closure_Iio]; simp
  have hl : left_limit (Set.Iic 0) (fun _ => (0:ℝ)) 0 = 0 :=
    (left_limit.eq had tendsto_const_nhds).2
  simp [HasJumpDiscontinuity, hR, hL, hl, eq_comm]
