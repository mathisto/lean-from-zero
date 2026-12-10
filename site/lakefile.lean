import Lake
open Lake DSL

package «lean-from-zero-site»

require verso from git "https://github.com/leanprover/verso" @ "v4.36.0"

-- Tao's companion, pinned, so pages can quote and import its real declarations
-- (Mathlib comes with it). Bump together with the fork at ~/projects/analysis.
require Analysis from git "https://github.com/teorth/analysis" @ "554b68e71ada4b4af7d48e860179a67400fc4ec7"

lean_lib LeanFromZero

@[default_target]
lean_exe «build-site» where
  root := `Main
