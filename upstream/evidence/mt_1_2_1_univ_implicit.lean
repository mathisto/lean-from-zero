import Analysis.MeasureTheory.Section_1_2_1
-- the hypothesis `hd : 0 < d` is an implicit binder, so it cannot be supplied positionally
example : Lebesgue_outer_measure (Set.univ : Set (EuclideanSpace' 1)) = ⊤ :=
  Lebesgue_outer_measure.univ
example : Lebesgue_outer_measure (Set.univ : Set (EuclideanSpace' 1)) = ⊤ :=
  Lebesgue_outer_measure.univ Nat.one_pos
#check @Lebesgue_outer_measure.univ
