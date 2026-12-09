import Lake
open Lake DSL

package «lean-from-zero-site»

require verso from git "https://github.com/leanprover/verso" @ "v4.36.0"

lean_lib LeanFromZero

@[default_target]
lean_exe «build-site» where
  root := `Main
