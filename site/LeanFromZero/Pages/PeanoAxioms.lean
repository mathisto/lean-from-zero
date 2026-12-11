import VersoBlog
import Analysis.Section_2_1
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

def ax1Symbols := symbolTable [("0 : Nat", "0 has type Nat", "0 \\in \\mathbb{N}"),
  ("x := e", "x is defined as e", "x := e")]
def ax3Symbols := symbolTable [("n++ ≠ 0", "the successor of n is not zero", "n{+}{+} \\neq 0"),
  ("∀ (n : Nat), n++ ≠ 0", "no natural number has zero as its successor", "\\forall n \\in \\mathbb{N},\\ n{+}{+} \\neq 0")]
def ax4Symbols := symbolTable [("n ≠ m → n++ ≠ m++", "if n and m differ, so do their successors", "n \\neq m \\implies n{+}{+} \\neq m{+}{+}"),
  ("n++ = m++ → n = m", "if the successors are equal, so are n and m", "n{+}{+} = m{+}{+} \\implies n = m")]
def ax2Symbols := symbolTable [("n++ : Nat", "the successor of n has type Nat", "n{+}{+} \\in \\mathbb{N}"),
  ("Nat → Nat", "a function from Nat to Nat", "\\mathbb{N} \\to \\mathbb{N}")]

#doc (Page) "τ2.1 The Peano axioms" =>

λ0.1 built the natural numbers from a starting point and a step.
τ2.1 builds them the way a mathematics book does.
It states five rules, called axioms, that every natural number obeys, then derives everything else from them.
Tao's companion defines its own `Nat` the same way λ0.1 defined `MyNat`, so each axiom becomes a statement Lean can check.

Matt is reading τ2.1 now, and this page grows as he does: each axiom will get his reading in plain English, before Lean's statement and its proof.
Tao's text for the section is on [his companion page](tau/Analysis/Section_2_1/), in full and unedited.

```leanInit peano
```

# The five axioms
%%%
htmlId := "the-five-axioms"
%%%

Here are the five axioms as the companion states them, in the order the section introduces them, each checked by Lean.

## Axiom 2.1
%%%
htmlId := "axiom-2-1"
%%%

Zero is a natural number.
In the companion, an `instance` tells Lean that the numeral `0`, written for Tao's `Nat`, means its `zero` constructor; without it, `0` would only mean Lean's own zero.
Then `#check` asks Lean for the type of `0`, and Lean answers `0 : Chapter2.Nat`.
The colon reads "has type", and "0 has type `Nat`" is how Lean says what a book writes as 0 ∈ ℕ, "0 is an element of ℕ".
A type plays the part in Lean that a set plays in the book.
Don't confuse the colon with `:=`, which reads "is defined as" and appears in the `instance` line.

:::blob ax1Symbols
:::

```lean peano (name := ax1)
#check (0 : Chapter2.Nat)
```

```leanOutput ax1
0 : Chapter2.Nat
```

## Axiom 2.2
%%%
htmlId := "axiom-2-2"
%%%

If `n` is a natural number, so is its successor.
The companion gives the successor a book's name, `n++`, as another way to write `succ n`.
The successor is then a function from natural numbers to natural numbers, with type `Nat → Nat`: give it a natural number and it gives one back.

:::blob ax2Symbols
:::

```lean peano (name := ax2)
#check fun n : Chapter2.Nat ↦ n++
```

```leanOutput ax2
fun n => n++ : Chapter2.Nat → Chapter2.Nat
```

## Axiom 2.3
%%%
htmlId := "axiom-2-3"
%%%

Zero is not the successor of any natural number: counting up never brings you back to zero.
To get zero by adding one you would have to start from −1, and there is no −1 among the natural numbers.
The companion states the axiom as a `theorem`, a named statement with its proof, and `≠` reads "is not equal to".

Without this axiom the numbers could wrap around like a clock: 0, 1, 2, 3, and then back to 0.
That system obeys Axioms 2.1 and 2.2, since it starts at zero and every number has a successor, so the book needs Axiom 2.3 to rule it out.
In Lean it needs no assumption: `zero` and `succ` are different constructors of an `inductive` type, and Lean knows that values built with different constructors are never equal.
The proof says exactly that, with `injection`.

:::blob ax3Symbols
:::

```lean peano (name := ax3)
#check @Chapter2.Nat.succ_ne
```

```leanOutput ax3
Chapter2.Nat.succ_ne : ∀ (n : Chapter2.Nat), n++ ≠ 0
```

## Axiom 2.4
%%%
htmlId := "axiom-2-4"
%%%

Different natural numbers have different successors: if `n` and `m` are not equal, neither are `n++` and `m++`.
The arrow between the two halves reads "implies", the if-then of λ0.0, so the statement is "for all `n` and `m`, if `n ≠ m` then `n++ ≠ m++`".

Axiom 2.3 stops counting from wrapping back to zero, and this one stops it from getting stuck.
A system 0, 1, 2, 3, 4, 4, 4, …, where the successor of 4 is 4 again, obeys the first three axioms, since no successor is zero.
But there 3 and 4 differ and share the successor 4, which Axiom 2.4 rules out.

The companion states the same fact a second way, as `Nat.succ_cancel`: if `n++ = m++`, then `n = m`.
The two say the same thing turned around, as "if it rains, the street is wet" says the same as "if the street is dry, it didn't rain".
Lean proves both from the constructors again: `succ n` and `succ m` are equal only when `n` and `m` are equal.
A function that never sends two different inputs to the same output is called injective, and the successor is one.

:::blob ax4Symbols
:::

```lean peano (name := ax4)
#check @Chapter2.Nat.succ_ne_succ
```

```leanOutput ax4
Chapter2.Nat.succ_ne_succ : ∀ (n m : Chapter2.Nat), n ≠ m → n++ ≠ m++
```

## Axiom 2.5
%%%
htmlId := "axiom-2-5"
%%%

```lean peano (name := ax5)
#check @Chapter2.Nat.induction
```

```leanOutput ax5
Chapter2.Nat.induction : ∀ (P : Chapter2.Nat → Prop),
  P 0 → (∀ (n : Chapter2.Nat), P n → P (n++)) → ∀ (n : Chapter2.Nat), P n
```
