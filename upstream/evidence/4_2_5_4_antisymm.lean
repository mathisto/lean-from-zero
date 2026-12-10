import Analysis.Section_4_2
import Analysis.Section_5_4
-- antisymm is Iff.rfl: gt is notation for flipped lt
example (x y : Section_4_2.Rat) : x < y ↔ y > x := Iff.rfl
example (x y : Chapter5.Real) : x < y ↔ y > x := Iff.rfl
#print Section_4_2.Rat.isPos
