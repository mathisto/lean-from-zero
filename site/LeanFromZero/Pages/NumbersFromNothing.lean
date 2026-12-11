import VersoBlog
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

def peanoSymbols := symbolTable [
  ("zero : MyNat", "zero is a natural number", "0 \\in \\mathbb{N}"),
  ("succ : MyNat → MyNat", "the successor of a natural number is a natural number", "n \\in \\mathbb{N} \\implies n{+}{+} \\in \\mathbb{N}")]
def addSymbols := symbolTable [
  ("MyNat → MyNat → MyNat", "takes two natural numbers to one", "+ : \\mathbb{N} \\times \\mathbb{N} \\to \\mathbb{N}"),
  ("| n, zero => n", "n plus zero is n", "n + 0 := n"),
  ("| n, succ m => succ (add n m)", "n plus the successor of m is the successor of n plus m", "n + (m{+}{+}) := (n + m){+}{+}")]
def zeroAddSymbols := symbolTable [
  ("∀ (n : MyNat), zero + n = n", "for every natural number n, zero plus n is n", "\\forall n \\in \\mathbb{N},\\ 0 + n = n"),
  ("(n : MyNat)", "n has type MyNat", "n \\in \\mathbb{N}")]

#doc (Page) "λ0.1 Numbers from nothing" =>

This page defines the natural numbers in Lean and proves a few facts about addition, before τ2.1 introduces the same numbers through Peano's axioms.
Hover over a name to see its type, and click a tactic to see the goal it leaves.

```leanInit nat
```

# The definition
%%%
htmlId := "the-definition"
%%%

Before any arithmetic, you can describe a natural number by how you reach it: start at zero, then step to the next number as many times as you need.
The number right after `n` is called the successor of `n`, so 3 is the successor of the successor of the successor of zero.
A starting point and a step are enough to build every natural number.

Lean already has natural numbers, called `Nat`, so ours are called `MyNat` to keep the two apart.
An `inductive` definition lists every way to build a value of a new type, one line for each:

```lean nat
inductive MyNat where
  | zero : MyNat
  | succ : MyNat → MyNat
  deriving Repr
```

`zero` is the starting point.
`succ` is the step: it takes a `MyNat` `n` and gives back its successor, `succ n`.
The arrow is how Lean writes the type of a function: `MyNat → MyNat` takes a `MyNat` and gives back a `MyNat`.
Lean's own `Nat` and Tao's companion both shorten successor to `succ`, so you will meet the same name in τ2.1.
The last line, `deriving Repr`, has Lean write the code that prints a `MyNat`, so `#eval` can show one.
Here is two, the successor of the successor of zero:

```lean nat (name := two)
#eval MyNat.succ (MyNat.succ MyNat.zero)
```

```leanOutput two
MyNat.succ (MyNat.succ (MyNat.zero))
```

Lean ran that `#eval` when this page was built, and the box is its answer.
The answer looks like the question because two is already as simple as a `MyNat` gets: there is nothing left to compute, so Lean prints it back.
Writing a number as so many successors of zero is called a Peano numeral: two takes two `succ`s, and a thousand takes a thousand.
λ-calculus has a cousin, the Church numeral, which writes two as a function that applies another function twice.
There is no numeral `2` for `MyNat` yet; Lean only knows what this definition tells it.
A `MyNat` is either `zero` or `succ n` for some `MyNat` `n`, and Lean allows no other values.
If you have written a grammar for a parser, the shape is familiar.
In BNF, the notation grammars are written in, the whole definition is one line, `n ::= zero | succ n`: a number is `zero`, or `succ` applied to a number.
Induction follows from that: to prove a statement about every `MyNat`, prove it for `zero`, then prove that it carries from any `n` to `succ n`.

τ2.1 states these two rules as its first axioms, in the notation a mathematics book uses.
A book calls the set of natural numbers $`\mathbb{N}`, reads $`\in` as "is an element of" and $`\implies` as "implies", and writes the successor of $`n` as $`n{+}{+}`, C's increment operator, because $`n + 1` would use addition before the book has defined it.
Tao's companion writes `n++` in its Lean too, so `n++` there means `succ n` here.

:::blob peanoSymbols
:::

# Addition
%%%
htmlId := "addition"
%%%


`open MyNat` lets us write `zero` and `succ` instead of `MyNat.zero` and `MyNat.succ`.
`def` defines a function, here `add`, and after the colon comes its type.
`MyNat → MyNat → MyNat` takes two `MyNat`s and gives back one.
The arrow groups to the right, so the type is `MyNat → (MyNat → MyNat)`: `add` takes one number and returns a function that waits for the other.
Taking arguments one at a time like this is called currying, after the logician Haskell Curry.
Under the type, each line that starts with `|` handles one shape the two inputs can have, the way `inductive` gave one line to each way of building a `MyNat`.

```lean nat
open MyNat

def add : MyNat → MyNat → MyNat
  | n, zero   => n
  | n, succ m => succ (add n m)

instance : Add MyNat := ⟨add⟩
```

`add` recurses on its second argument.
Adding `zero` changes nothing, and adding the successor of `m` gives the successor of adding `m`: n + (m + 1) = (n + m) + 1.
Each step makes the second argument smaller, so the recursion reaches `zero` and stops.
The `instance` line tells Lean that `+` on two `MyNat`s means `add`.
Now `#eval` has work to do. Two plus one runs `add` twice and comes back as three:

```lean nat (name := twoPlusOne)
#eval succ (succ zero) + succ zero
```

```leanOutput twoPlusOne
MyNat.succ (MyNat.succ (MyNat.succ (MyNat.zero)))
```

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

A book defines addition the same way, one equation per case, with $`:=` read "is defined as", the symbol Lean uses.
It gives the type of addition as a pair going in, $`\mathbb{N} \times \mathbb{N}`, where Lean takes the two numbers one at a time.

:::blob addSymbols
:::

Tao's Definition 2.2.1 recurses on the first argument instead, with $`0 + m := m` and $`(n{+}{+}) + m := (n + m){+}{+}`, which swaps which fact is free.
In the book $`0 + m = m` holds by definition, and $`n + 0 = n` is Lemma 2.2.2, proved by induction.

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

A book writes the same statement with $`\forall`, read "for all", and with $`n \in \mathbb{N}` where Lean writes `(n : MyNat)`.
Types and sets differ underneath, but when reading a statement you can treat the two alike.

:::blob zeroAddSymbols
:::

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


Two symbols, called quantifiers, say how many values a statement is about.
`∀` is an upside-down A, read "for all", and `∃` is a backwards E, read "there exists".
Each one names a variable, and the rest of the statement, after the comma, is about that variable.
`Prop` is the type of statements, so `A` and `B` below are statements, each true or false.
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
