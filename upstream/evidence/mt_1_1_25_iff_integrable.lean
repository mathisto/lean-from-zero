import Mathlib
import Analysis.MeasureTheory.Section_1_1_3
open BoundedInterval

/-- `Icc 1 0` is the empty closed interval; `iff_integrable` would force `RiemannIntegrableOn 0 (Icc 1 0)`,
but `RiemannIntegrableOn` requires `I.toSet.Nonempty`. -/
example : False := by
  have hI : (Icc 1 0 : BoundedInterval) = Icc (Icc 1 0).a (Icc 1 0).b := rfl
  have key := JordanMeasurable.iff_integrable (I := Icc 1 0) hI (f := fun _ => (0:ℝ)) ⟨0, fun x _ => by simp⟩
  have hempty : ∀ S : Set (EuclideanSpace' 2), (∀ p ∈ S, p 0 ∈ (Icc 1 0 : BoundedInterval).toSet) → S = ∅ := by
    intro S hS
    ext p
    simp only [Set.mem_empty_iff_false, iff_false]
    intro hp
    have := hS p hp
    simp [BoundedInterval.toSet] at this
  have e1 := hempty { p:EuclideanSpace' 2 | p 0 ∈ (Icc 1 0 : BoundedInterval).toSet ∧ 0 ≤ p 1 ∧ p 1 ≤ (fun _ => (0:ℝ)) (p 0) } (fun p hp => hp.1)
  have e2 := hempty { p:EuclideanSpace' 2 | p 0 ∈ (Icc 1 0 : BoundedInterval).toSet ∧ (fun _ => (0:ℝ)) (p 0) ≤ p 1 ∧ p 1 ≤ 0 } (fun p hp => hp.1)
  have hJ : JordanMeasurable (∅ : Set (EuclideanSpace' 2)) := JordanMeasurable.empty 2
  have rhs := key.mpr (by beta_reduce at e1 e2; rw [e1]; exact ⟨hJ, hJ⟩)
  obtain ⟨_, hne, _⟩ := rhs
  obtain ⟨x, hx⟩ := hne
  simp [BoundedInterval.toSet] at hx

#print axioms JordanMeasurable.empty
