import VersoBlog
import Analysis.Section_2_1
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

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
