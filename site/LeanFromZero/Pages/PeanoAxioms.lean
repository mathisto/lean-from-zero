import VersoBlog
import Analysis.Section_2_1
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

def ax1Symbols := symbolTable [("0 : Nat", "0 has type Nat", "0 \\in \\mathbb{N}"),
  ("x := e", "x is defined as e", "x := e")]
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
