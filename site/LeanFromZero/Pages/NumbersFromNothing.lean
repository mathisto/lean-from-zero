import VersoBlog
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

#doc (Page) "λ0.1 Numbers from nothing" =>

This page defines the natural numbers in Lean and proves a few facts about addition, before τ2.1 introduces the same numbers through Peano's axioms.
Hover over a name to see its type, and click a tactic to see the goal it leaves.

```leanInit nat
```

# The definition
%%%
htmlId := "the-definition"
%%%


```lean nat
inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat
  deriving Repr
```

A `MyNat` is either `zero` or `succ n` for some `MyNat` `n`, and Lean allows no other values.
Induction follows from that: to prove a statement about every `MyNat`, prove it for `zero`, then prove that it carries from any `n` to `succ n`.

# Addition
%%%
htmlId := "addition"
%%%


```lean nat
open MyNat

def add : MyNat → MyNat → MyNat
  | n, zero   => n
  | n, succ m => succ (add n m)

instance : Add MyNat := ⟨add⟩
```

`add` recurses on its second argument.

```lean nat
theorem add_zero (n : MyNat) : n + zero = n := rfl

theorem add_succ (n m : MyNat) : n + succ m = succ (n + m) := rfl
```

`rfl` asks Lean to compute both sides and compare them.
`n + zero` and `n + succ m` each match a case of `add`, so both proofs go through.
With the arguments swapped, `rfl` fails:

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

`n` is a variable, so `zero + n` matches neither case of `add` and Lean cannot compute it.
The statement is still true, and induction on `n` proves it:

```lean nat
theorem zero_add (n : MyNat) : zero + n = n := by
  induction n with
  | zero => rfl
  | succ m ih => rw [add_succ, ih]
```

Lean calls the first kind of equality definitional, because both sides compute to the same term.
The second kind needs a proof and is called propositional.

# Checking the statement
%%%
htmlId := "checking-the-statement"
%%%


Lean has checked the proof, but only a reader can check that the theorem states what we meant.
`#check` prints the statement as Lean understood it:

```lean nat (name := checkIt)
#check @zero_add
```

```leanOutput checkIt
zero_add : ∀ (n : MyNat), zero + n = n
```

`#print axioms` lists what the proof depends on:

```lean nat (name := axiomsIt)
#print axioms zero_add
```

```leanOutput axiomsIt
'zero_add' does not depend on any axioms
```

The proof uses only the definition of `MyNat`.
Tao states Peano's axioms as assumptions in τ2.1; with this definition each of them can be proved.

# Quantifier order
%%%
htmlId := "quantifier-order"
%%%


`A` and `B` use the same symbols in a different order.
Translate each into English before opening the answer.

```lean nat
def A : Prop := ∀ n : MyNat, ∃ m : MyNat, m = succ n
def B : Prop := ∃ m : MyNat, ∀ n : MyNat, m = succ n
```

:::reveal "Show the answer"
`A` says that for every `n` there is an `m` equal to `succ n`.
It is true: for each `n`, take `m` to be `succ n`.

```lean nat
theorem a : A := fun n => ⟨succ n, rfl⟩
```

`B` says that a single `m` equals `succ n` for every `n`.
It is false, because that `m` would equal both `succ zero` and `succ (succ zero)`.
Lean proves the negation:

```lean nat
theorem not_b : ¬ B := by
  intro ⟨m, h⟩
  have h1 := h zero
  have h2 := h (succ zero)
  rw [h1] at h2
  injection h2 with h3
  cases h3
```

When a statement mixes `∀` and `∃`, read their order before anything else.
:::

# Next
%%%
htmlId := "next"
%%%


τ2.1 builds these numbers from Peano's axioms.
Tao's companion has [the Lean for that section](https://teorth.github.io/analysis/Analysis/Section_2_1/), and its page here follows when Matt finishes it.
