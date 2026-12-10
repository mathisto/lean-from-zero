import Mathlib
import Analysis.MeasureTheory.Section_1_1_2
open Set Pointwise

namespace CE
abbrev R : Set ℝ := range ((↑) : ℚ → ℝ)

def P0 : Set (EuclideanSpace' 1) := {x | x 0 ∈ Ico (0:ℝ) (1/2) ∩ R}
def P1 : Set (EuclideanSpace' 1) := {x | x 0 ∈ Ico (0:ℝ) (1/2) \ R}
def P2 : Set (EuclideanSpace' 1) := {x | x 0 ∈ Icc (1/2:ℝ) 1 ∩ R}
def P3 : Set (EuclideanSpace' 1) := {x | x 0 ∈ Icc (1/2:ℝ) 1 \ R}
def Q2 : Set (EuclideanSpace' 1) := {x | x 0 ∈ Icc (0:ℝ) (1/2) ∩ R}
def Q3 : Set (EuclideanSpace' 1) := {x | x 0 ∈ Icc (0:ℝ) (1/2) \ R}
def P : Fin 4 → Set (EuclideanSpace' 1) := fun i => if i = 0 then P0 else if i = 1 then P1 else if i = 2 then P2 else P3
def Q : Fin 4 → Set (EuclideanSpace' 1) := fun i => if i = 0 then P0 else if i = 1 then P1 else if i = 2 then Q2 else Q3

def E : Set (EuclideanSpace' 1) := {x | x 0 ∈ Icc (0:ℝ) 1}
def F : Set (EuclideanSpace' 1) := {x | x 0 ∈ Icc (0:ℝ) (1/2)}

noncomputable def boxE : Box 1 := ⟨fun _ => BoundedInterval.Icc 0 1⟩
noncomputable def boxF : Box 1 := ⟨fun _ => BoundedInterval.Icc 0 (1/2)⟩

lemma boxE_set : boxE.toSet = E := by
  ext x; rw [Box.mem_toSet]; simp [boxE, E, Fin.forall_fin_one, BoundedInterval.toSet]
lemma boxF_set : boxF.toSet = F := by
  ext x; rw [Box.mem_toSet]; simp [boxF, F, Fin.forall_fin_one, BoundedInterval.toSet]

lemma int_empty (T : Set ℝ) (hT : interior T = ∅) :
    interior {x : EuclideanSpace' 1 | x 0 ∈ T} = ∅ := by
  by_contra h
  obtain ⟨x, hx⟩ := Set.nonempty_iff_ne_empty.mpr h
  let g : ℝ → EuclideanSpace' 1 := fun t => WithLp.toLp 2 (fun _ => t)
  have gc : Continuous g := by
    unfold g
    fun_prop
  have hU : IsOpen (g ⁻¹' interior {x : EuclideanSpace' 1 | x 0 ∈ T}) := isOpen_interior.preimage gc
  have hsub : g ⁻¹' interior {x : EuclideanSpace' 1 | x 0 ∈ T} ⊆ T := by
    intro t ht
    have := interior_subset ht
    simpa [g] using this
  have hg : g (x 0) = x := by
    ext i; fin_cases i; simp [g]
  have hmem : x 0 ∈ g ⁻¹' interior {x : EuclideanSpace' 1 | x 0 ∈ T} := by
    exact Set.mem_preimage.mpr (by rw [hg]; exact hx)
  have : x 0 ∈ interior T := interior_maximal hsub hU hmem
  rw [hT] at this
  exact this

lemma int_R (T : Set ℝ) (h : T ⊆ R) : interior T = ∅ := by
  have : interior T ⊆ interior R := interior_mono h
  have h2 : interior R = ∅ := by
    rw [interior_eq_empty_iff_dense_compl]; exact dense_irrational
  rw [h2] at this; exact Set.subset_empty_iff.mp this
lemma int_Rc (T : Set ℝ) (h : T ⊆ Rᶜ) : interior T = ∅ := by
  have : interior T ⊆ interior Rᶜ := interior_mono h
  have h2 : interior Rᶜ = ∅ := by
    rw [interior_eq_empty_iff_dense_compl, compl_compl]; exact Rat.denseRange_cast
  rw [h2] at this; exact Set.subset_empty_iff.mp this

lemma i0 : interior P0 = ∅ := int_empty _ (int_R _ (fun x hx => hx.2))
lemma i1 : interior P1 = ∅ := int_empty _ (int_Rc _ (fun x hx => hx.2))
lemma i2 : interior Q2 = ∅ := int_empty _ (int_R _ (fun x hx => hx.2))
lemma i3 : interior Q3 = ∅ := int_empty _ (int_Rc _ (fun x hx => hx.2))

lemma Qint (i : Fin 4) : interior (Q i) = ∅ := by
  unfold Q
  split_ifs
  exacts [i0, i1, i2, i3]

lemma iso_shift {d:ℕ} (S : Set (EuclideanSpace' d)) (v : EuclideanSpace' d) : Isometric S (S + {v}) := by
  refine ⟨1, one_mem _, v, ?_⟩
  simp

lemma iso_refl {d:ℕ} (S : Set (EuclideanSpace' d)) : Isometric S S := by
  have := iso_shift S 0
  simpa using this

noncomputable def v : EuclideanSpace' 1 := WithLp.toLp 2 (fun _ => (-1/2:ℝ))

lemma Q2_eq : Q2 = P2 + {v} := by
  ext x
  rw [Set.add_singleton, Set.mem_image]
  constructor
  · intro hx
    refine ⟨x - v, ?_, by simp⟩
    obtain ⟨⟨h1, h2⟩, ⟨q, hq⟩⟩ := hx
    simp only [P2, Set.mem_setOf_eq, v, Set.mem_inter_iff, Set.mem_Icc]
    refine ⟨⟨?_, ?_⟩, q + 1/2, ?_⟩ <;> simp [hq] at * <;> linarith
  · rintro ⟨y, ⟨⟨h1, h2⟩, ⟨q, hq⟩⟩, rfl⟩
    simp only [Q2, Set.mem_setOf_eq, v, Set.mem_inter_iff, Set.mem_Icc]
    refine ⟨⟨?_, ?_⟩, q - 1/2, ?_⟩ <;> simp [hq] at * <;> linarith

lemma Q3_eq : Q3 = P3 + {v} := by
  ext x
  rw [Set.add_singleton, Set.mem_image]
  constructor
  · intro hx
    obtain ⟨⟨h1, h2⟩, hr⟩ := hx
    refine ⟨x - v, ⟨⟨?_, ?_⟩, ?_⟩, by simp⟩
    · simp [v] at *; linarith
    · simp [v] at *; linarith
    · rintro ⟨q, hq⟩
      apply hr
      refine ⟨q - 1/2, ?_⟩
      simp [v] at *
      linarith
  · rintro ⟨y, ⟨⟨h1, h2⟩, hr⟩, rfl⟩
    refine ⟨⟨?_, ?_⟩, ?_⟩
    · simp [v] at *; linarith
    · simp [v] at *; linarith
    · rintro ⟨q, hq⟩
      apply hr
      refine ⟨q + 1/2, ?_⟩
      simp [v] at *
      linarith

lemma hPQ (i : Fin 4) : Isometric (P i) (Q i) := by
  unfold P Q
  split_ifs
  · exact iso_refl _
  · exact iso_refl _
  · rw [Q2_eq]; exact iso_shift _ _
  · rw [Q3_eq]; exact iso_shift _ _


lemma P_0 : P 0 = P0 := by simp [P]
lemma P_1 : P 1 = P1 := by simp [P]
lemma P_2 : P 2 = P2 := by simp [P]
lemma P_3 : P 3 = P3 := by simp [P]
lemma Q_0 : Q 0 = P0 := by simp [Q]
lemma Q_1 : Q 1 = P1 := by simp [Q]
lemma Q_2 : Q 2 = Q2 := by simp [Q]
lemma Q_3 : Q 3 = Q3 := by simp [Q]

lemma mem_cases (X : Fin 4 → Set (EuclideanSpace' 1)) (x : EuclideanSpace' 1) :
    (∃ i, x ∈ X i) ↔ x ∈ X 0 ∨ x ∈ X 1 ∨ x ∈ X 2 ∨ x ∈ X 3 := by
  constructor
  · rintro ⟨i, hi⟩
    fin_cases i <;> simp_all
  · rintro (h|h|h|h)
    exacts [⟨0, h⟩, ⟨1, h⟩, ⟨2, h⟩, ⟨3, h⟩]

lemma hPE : E = ⋃ i, P i := by
  ext x
  rw [Set.mem_iUnion, mem_cases, P_0, P_1, P_2, P_3]
  simp only [E, P0, P1, P2, P3, Set.mem_setOf_eq, Set.mem_inter_iff, Set.mem_diff, Set.mem_Icc, Set.mem_Ico]
  constructor
  · rintro ⟨h0, h1⟩
    by_cases hr : x 0 ∈ R <;> by_cases h : x 0 < 1/2
    · exact Or.inl ⟨⟨h0, h⟩, hr⟩
    · exact Or.inr (Or.inr (Or.inl ⟨⟨not_lt.mp h, h1⟩, hr⟩))
    · exact Or.inr (Or.inl ⟨⟨h0, h⟩, hr⟩)
    · exact Or.inr (Or.inr (Or.inr ⟨⟨not_lt.mp h, h1⟩, hr⟩))
  · rintro (h|h|h|h)
    · exact ⟨h.1.1, by linarith [h.1.2]⟩
    · exact ⟨h.1.1, by linarith [h.1.2]⟩
    · exact ⟨by linarith [h.1.1], h.1.2⟩
    · exact ⟨by linarith [h.1.1], h.1.2⟩

lemma hQF : F = ⋃ i, Q i := by
  ext x
  rw [Set.mem_iUnion, mem_cases, Q_0, Q_1, Q_2, Q_3]
  simp only [F, P0, P1, Q2, Q3, Set.mem_setOf_eq, Set.mem_inter_iff, Set.mem_diff, Set.mem_Icc, Set.mem_Ico]
  constructor
  · rintro ⟨h0, h1⟩
    by_cases hr : x 0 ∈ R
    · exact Or.inr (Or.inr (Or.inl ⟨⟨h0, h1⟩, hr⟩))
    · exact Or.inr (Or.inr (Or.inr ⟨⟨h0, h1⟩, hr⟩))
  · rintro (h|h|h|h)
    · exact ⟨h.1.1, by linarith [h.1.2]⟩
    · exact ⟨h.1.1, by linarith [h.1.2]⟩
    · exact h.1
    · exact h.1

lemma d01 : Disjoint P0 P1 := Set.disjoint_left.mpr (fun x h h' => h'.2 h.2)
lemma d23 : Disjoint P2 P3 := Set.disjoint_left.mpr (fun x h h' => h'.2 h.2)
lemma d02 : Disjoint P0 P2 := Set.disjoint_left.mpr (fun x h h' => by have := h.1.2; have := h'.1.1; linarith)
lemma d03 : Disjoint P0 P3 := Set.disjoint_left.mpr (fun x h h' => by have := h.1.2; have := h'.1.1; linarith)
lemma d12 : Disjoint P1 P2 := Set.disjoint_left.mpr (fun x h h' => by have := h.1.2; have := h'.1.1; linarith)
lemma d13 : Disjoint P1 P3 := Set.disjoint_left.mpr (fun x h h' => by have := h.1.2; have := h'.1.1; linarith)

lemma Pdisj : Set.PairwiseDisjoint Set.univ P := by
  intro i _ j _ hne
  fin_cases i <;> fin_cases j <;>
    first
    | exact absurd rfl hne
    | simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, P_0, P_1, P_2, P_3]
      first | exact d01 | exact d01.symm | exact d02 | exact d02.symm | exact d03 | exact d03.symm
            | exact d12 | exact d12.symm | exact d13 | exact d13.symm | exact d23 | exact d23.symm

lemma Qdisj : Set.PairwiseDisjoint Set.univ (fun i => interior (Q i)) := by
  intro i _ j _ _
  simp [Qint]

lemma measE : (IsElementary.box boxE).jordanMeasurable.measure = 1 := by
  rw [JordanMeasurable.mes_of_elementary (IsElementary.box boxE), IsElementary.measure_of_box]
  simp [Box.volume, BoundedInterval.length, boxE, BoundedInterval.a, BoundedInterval.b]

lemma measF : (IsElementary.box boxF).jordanMeasurable.measure = 1/2 := by
  rw [JordanMeasurable.mes_of_elementary (IsElementary.box boxF), IsElementary.measure_of_box]
  simp [Box.volume, BoundedInterval.length, boxF, BoundedInterval.a, BoundedInterval.b]

theorem counterexample : False := by
  have key := JordanMeasurable.measure_of_equidecomposable (d := 1) (n := 4)
    (E := boxE.toSet) (F := boxF.toSet)
    (IsElementary.box boxE).jordanMeasurable (IsElementary.box boxF).jordanMeasurable
    (P := P) (Q := Q) hPQ (by rw [boxE_set]; exact hPE) (by rw [boxF_set]; exact hQF)
    Pdisj Qdisj
  rw [measE, measF] at key
  norm_num at key

end CE

#print axioms CE.counterexample
#print axioms CE.measE
#print axioms CE.measF
#print axioms CE.hPQ
#print axioms CE.Pdisj
#print axioms CE.Qdisj
#print axioms CE.hPE
#print axioms CE.hQF
