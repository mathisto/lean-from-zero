import Analysis.Section_9_9
-- siblings are in the root `Chapter6.Sequence` namespace:
#check @Chapter6.Sequence.equiv_iff
#check @Chapter6.Sequence.equiv_iff_rat
-- but equiv_const ended up under Chapter9 (declared after `namespace Chapter9`):
#check @Chapter9.Chapter6.Sequence.equiv_const
open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  logInfo m!"{env.contains `Chapter6.Sequence.equiv_const} {env.contains `Chapter9.Chapter6.Sequence.equiv_const}"
