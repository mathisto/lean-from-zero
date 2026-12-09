import VersoBlog
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

#doc (Page) "∅1 Numbers from nothing" =>

Before Tao's τ2.1, build the natural numbers out of nothing but two rules, and watch induction fall out of the definition instead of being assumed.
Every block below was checked by Lean when this page was built; hover any name to see its type, and click a tactic to see the goal it leaves behind.

```leanInit nat
```

# Two rules

```lean nat
inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat
  deriving Repr
```

Read it out loud first: a `MyNat` is either `zero`, or the successor of some `MyNat` you already have.
Nothing else is a `MyNat`.
That second sentence is the whole of induction: if something holds for `zero`, and holding for `n` carries it to `succ n`, then it holds for every `MyNat`, because there is nowhere else to hide.

# Addition, by recursion

```lean nat
open MyNat

def add : MyNat → MyNat → MyNat
  | n, zero   => n
  | n, succ m => succ (add n m)

instance : Add MyNat := ⟨add⟩
```

`add` looks only at its second argument.
That choice decides which facts about addition come for free.

```lean nat
theorem add_zero (n : MyNat) : n + zero = n := rfl

theorem add_succ (n m : MyNat) : n + succ m = succ (n + m) := rfl
```

Both are `rfl`: Lean unfolds `add` and the two sides become the same term.
Now flip the first one around.

```lean nat +error (name := stuck)
theorem zero_add' (n : MyNat) : zero + n = n := rfl
```

```leanOutput stuck
Type mismatch
  rfl
has type
  ?m.4 = ?m.4
but is expected to have type
  zero + n = n
```

Lean refuses.
With `n` unknown, `add` has no case to take, so `zero + n` cannot compute.
The claim is still true, but it is true for a reason, not by computation, and the reason is induction.

```lean nat
theorem zero_add (n : MyNat) : zero + n = n := by
  induction n with
  | zero => rfl
  | succ m ih => rw [add_succ, ih]
```

That is the difference between _definitional_ equality (the sides compute to the same thing) and _propositional_ equality (there is a proof).

# What did we just prove?

The kernel checked the proof.
Whether it proves the right thing depends on the statement, and only a reader can check that.
Ask Lean what it understood:

```lean nat (name := checkIt)
#check @zero_add
```

```leanOutput checkIt
zero_add : ∀ (n : MyNat), zero + n = n
```

and what the proof rests on:

```lean nat (name := axiomsIt)
#print axioms zero_add
```

```leanOutput axiomsIt
'zero_add' does not depend on any axioms
```

No axioms at all.
Peano's axioms were never assumed here; they are theorems about this definition.

# Read before you prove

Two statements, built from the same symbols.
Say each one in English before you open the answer.
Which one is true?

```lean nat
def A : Prop := ∀ n : MyNat, ∃ m : MyNat, m = succ n
def B : Prop := ∃ m : MyNat, ∀ n : MyNat, m = succ n
```

:::reveal "Show the answer"
`A` says every number has a successor.
True: given `n`, take `m := succ n`.

```lean nat
theorem a : A := fun n => ⟨succ n, rfl⟩
```

`B` says one single number is the successor of every number.
False, and Lean can prove it is false: that one number would have to be both `succ zero` and `succ (succ zero)`.

```lean nat
theorem not_b : ¬ B := by
  intro ⟨m, h⟩
  have h1 := h zero
  have h2 := h (succ zero)
  rw [h1] at h2
  injection h2 with h3
  cases h3
```

Swapping the order of `∀` and `∃` changed the claim completely.
This is the most common way a formal statement says something other than what its author meant.
:::

# Where Tao picks this up

τ2.1 builds the same numbers from Peano's axioms, and Tao's companion defines them [this same way](https://teorth.github.io/analysis/Analysis/Section_2_1/).
That page goes up here once the section is done.
