import Analysis.Section_7_1
open Finset

-- Upstream statement (Fin m): a i ∈ {0..m-1}. Cannot even state the book's case a i = m.
-- Witness that the upstream type excludes the book's boundary case: for m = 1, n = 1 the
-- book allows a₁ = 1 (= m), but Fin 1 only has 0.
example : ¬ ∃ a : Fin 1 → Fin 1, (a 0 : ℕ) = 1 := by
  rintro ⟨a, h⟩; have := (a 0).isLt; omega

-- The book's (a_i ≤ m) version, with Fin (m+1), is true and provable:
theorem fixed {n m : ℕ} (a : Fin n → Fin (m+1)) :
    ∑ i, (a i : ℕ) = ∑ j : Fin m, {i : Fin n | (j:ℕ) < a i}.toFinset.card := by
  simp only [Set.toFinset_setOf, Finset.card_filter]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => ?_
  have h := (a i).isLt
  rw [Fin.sum_univ_eq_sum_range (fun j => if j < (a i : ℕ) then 1 else 0) m]
  rw [Finset.sum_boole]
  simp
  have : (Finset.range m).filter (· < (a i : ℕ)) = Finset.range (a i : ℕ) := by
    ext x; simp; omega
  rw [this]; simp
