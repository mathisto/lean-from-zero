import VersoBlog
import Analysis.Section_2_1
import Analysis.Section_5_3
import LeanFromZero.Path
open Verso Genre Blog
open LeanFromZero

def logicSymbols := symbolTable [
  ("P → Q", "if P then Q", "P \\implies Q"),
  ("P ∧ Q", "P and Q", "P \\land Q"),
  ("P ∨ Q", "P or Q", "P \\lor Q"),
  ("¬P", "not P", "\\neg P"),
  ("P ↔ Q", "P if and only if Q", "P \\iff Q"),
  ("∀ n, P n", "for every n, P n", "\\forall n,\\ P(n)"),
  ("∃ n, P n", "there is an n with P n", "\\exists n,\\ P(n)"),
  ("f n", "f applied to n", "f(n)")]

#doc (Page) "λ0.0 Reading Lean" =>

Lean is a programming language in which a proof is also a program.
This page covers the syntax needed to read Tao's Lean companion, in the order it appears there.
Lean checked every block below when the site was built.
Hover over a name to see its type, and click a tactic to see the goal it leaves.
Read it once from top to bottom, then come back to it as a reference.

```leanInit primer
```

# Comments and commands
%%%
htmlId := "comments-and-commands"
%%%

A Lean file is a list of declarations, which add something new, and commands, which ask Lean about what is already there.
The first declaration to know is `def`, which gives a name to a value; below, `answer` names the natural number 42.
Text that Lean skips is a comment.

```lean primer
/-- A docstring documents the declaration below it. -/
def answer : ℕ := 42

-- A line comment.
/- A block comment,
   which can span lines. -/
#check answer       -- asks for the type of an expression
#eval answer + 1    -- runs it
```

Companion files open with a `/-! … -/` block, the docstring for the whole file.
A command starting with `#` asks Lean a question and adds nothing to the file.

# Every term has a type
%%%
htmlId := "every-term-has-a-type"
%%%

Every expression in Lean, called a term, has exactly one type, which says what kind of thing it is.
`#check` shows the type of a term.

```lean primer
#check (3 : ℕ)      -- read "3, as a natural number"
#check (3 : ℤ)      -- the same numeral as an integer
#check ℕ            -- ℕ is a term too, of type Type
#check fun n : ℕ ↦ n + 1
```

Read `x : T` as "x has type T".
A colon inside parentheses picks the type: τ2.1 writes `(0:Nat)` to mean Tao's own zero rather than Lean's.
Type ℕ as `\N`, and `↦` as `\mapsto`; `=>` works in place of `↦`.

# Functions
%%%
htmlId := "functions"
%%%

A function takes arguments and returns a result.
`def` defines a named function by listing its arguments and saying what it returns; `fun` writes a function without a name.

```lean primer
def double (n : ℕ) : ℕ := 2 * n

#eval double 5             -- a space applies a function: `double 5`, not `double(5)`
#eval double (double 5)    -- parentheses only group
#check double

def add3 (a b c : ℕ) : ℕ := a + b + c
#check add3
#check add3 1              -- one argument in, a function of the other two out
#check fun n ↦ add3 1 n 2  -- an anonymous function
```

A definition reads `def name (arguments) : result type := body`.
The type `ℕ → ℕ → ℕ` takes a ℕ, then another ℕ, and returns a ℕ; the arrow groups to the right, so `add3 1` is a function waiting for two more numbers.

# Arguments Lean fills in
%%%
htmlId := "arguments-lean-fills-in"
%%%

Some arguments can be worked out from the others, and Lean lets you leave those out.
Below, `twice` applies a function two times.
It works on numbers, strings or anything else, so it takes the kind of value as an argument too, written `α` (the Greek letter alpha), and Lean fills it in at each use.

```lean primer
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

#eval twice double 3       -- Lean works out that α is ℕ
#check @twice              -- `@` shows every argument

def sumOfThree {α : Type} [Add α] (a b c : α) : α := a + b + c
```

Arguments in curly braces are implicit: Lean infers them from the others, and you never write them when you use the function.
Arguments in square brackets are instances: Lean finds them by searching, here for an addition on `α`.
An underscore `_` asks Lean to fill in a single value.
Companion statements begin with binders like `{n m:Nat}`: read them as "for any n and m".

# Namespaces and dot notation
%%%
htmlId := "namespaces-and-dot-notation"
%%%

Names are grouped into namespaces, the way files are grouped into folders, so two libraries can each define a `Nat` without a clash.
`namespace` and `end` put definitions inside one, and `open` lets you leave its prefix off.

```lean primer
namespace Demo
def shout (s : String) : String := s ++ "!"
end Demo

#eval Demo.shout "hi"
open Demo in
#eval shout "hi"

#eval (5 : ℕ).succ         -- the same as Nat.succ 5
```

Each companion chapter works inside a namespace such as `Chapter2`, so there `Nat` means `Chapter2.Nat`, Tao's own natural numbers.
The prefix `_root_` reaches past the namespace: `_root_.Nat` is Lean's built-in type, also written ℕ.
`x.f` looks for `f` in the namespace of the type of `x`, which is why `(5 : ℕ).succ` finds `Nat.succ`.

# New types
%%%
htmlId := "new-types"
%%%

Besides functions, you can define new types.
Two shapes are common: an `inductive` type, whose values come in a fixed list of forms, and a `structure`, a record with named fields.

```lean primer
inductive Color where
  | red
  | green
deriving Repr

def isRed (c : Color) : Bool :=
  match c with
  | .red => true
  | _ => false

structure Point where
  x : ℤ
  y : ℤ
deriving Repr

def origin : Point := ⟨0, 0⟩   -- fields in order
#eval origin.x
```

An `inductive` type lists every way to build a value, and Lean admits no other values.
τ2.1 builds its natural numbers this way, from `zero` and `succ`.
A `match` takes a value apart case by case, and `_` matches anything.
A `structure` is a record with named fields.
The angle brackets `⟨…⟩` (type `\<` and `\>`) build whichever structure the expected type asks for; in a proof the same brackets take one apart.

# Instances and notation
%%%
htmlId := "instances-and-notation"
%%%

Lean knows what `+` means for numbers, but not for a type you have just defined.
An `instance` tells it.

```lean primer
instance : Add Point where
  add p q := ⟨p.x + q.x, p.y + q.y⟩

#eval origin + Point.mk 1 2
```

Operators and numerals belong to classes such as `Add`, `Zero` and `OfNat`, and an `instance` says what they mean for one type.
τ2.1 gives its numbers a zero with an instance and writes the successor of `n` as `n++` with a `postfix` notation.

# Statements are types
%%%
htmlId := "statements-are-types"
%%%

The step from programming to proving is small, because a statement is itself a type and a proof is a value of that type.
A `theorem` states something and gives its proof, the way a `def` names a type and gives a value.

```lean primer
#check 2 + 2 = 4
theorem two_add_two : 2 + 2 = 4 := rfl
#check two_add_two
```

A statement such as `2 + 2 = 4` is a type whose type is `Prop`, and a proof of the statement is a term of that type.
So `theorem name : statement := proof` has the shape of `def name : type := value`, and checking a proof is checking a type.
Mathlib's `lemma` means the same as `theorem`, and `example` is a theorem without a name; the companion's exercises are mostly examples.
`rfl` proves an equation whose two sides compute to the same value.

# Reading the symbols
%%%
htmlId := "reading-the-symbols"
%%%

Mathematical statements are built from a few logical words: if-then, and, or, not, if and only if, for every, and there exists.
Each has a Lean symbol; the comments give its reading and how to type it.
The `section` and `variable` lines set up a few names for the examples to talk about, and are explained after the block.

```lean primer
section
variable (P Q : Prop) (f : ℕ → ℕ)

#check P → Q             -- if P then Q              \to
#check P ∧ Q             -- P and Q                  \and
#check P ∨ Q             -- P or Q                   \or
#check ¬P                -- not P                    \not
#check P ↔ Q             -- P if and only if Q       \iff
#check ∀ n, f n ≠ 0      -- for every n, f n ≠ 0     \forall  \ne
#check ∃ n, f n = 0      -- some n has f n = 0       \exists
#check ∀ n, f n ≤ f (n + 1)
end
```

The right-hand column is what to type in the editor; Lean replaces it with the symbol.
`variable` names things for the rest of the `section`, so the lines inside can mention `P`, `Q` and `f`.
A quantifier reaches as far right as it can: `∀ n, P → Q` means `∀ n, (P → Q)`.
`¬P` is defined as `P → False`.
The order of quantifiers is the first thing to check in a statement; λ0.1 has an exercise on it.

Mathematics books use nearly the same symbols.
Two differ: a book writes if-then as a double arrow, $`\implies`, and applies a function with parentheses, $`f(n)`, where Lean leaves a space.

:::blob logicSymbols
:::

# Hypotheses are arguments
%%%
htmlId := "hypotheses-are-arguments"
%%%

A theorem with a condition, such as "if n ≠ 0 then 0 < n", takes the condition as one of its arguments.

```lean primer
theorem pos_of_ne_zero' (n : ℕ) (h : n ≠ 0) : 0 < n := Nat.pos_of_ne_zero h

#check pos_of_ne_zero' 3 (by decide)
```

Everything before the last colon is an argument, and an argument whose type is a statement is a hypothesis.
Read this theorem as "for every natural number n, if n ≠ 0 then 0 < n".
To use it, pass a number and a proof that the number is not zero: here `by decide` proves `3 ≠ 0` by computation.
Hypothesis names start with `h` by convention.

# Tactic proofs
%%%
htmlId := "tactic-proofs"
%%%

Writing a whole proof as one term gets hard quickly.
`by` lets you build it step by step instead, with tactics: each tactic is an instruction that changes the goal, which is what remains to be proved, until nothing remains.

```lean primer
theorem and_swap' (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro h                -- assume P ∧ Q and call it h
  obtain ⟨hp, hq⟩ := h   -- take h apart into its two halves
  constructor            -- the goal Q ∧ P becomes two goals
  · exact hq             -- `·` (type \.) works on the first goal
  . exact hp             -- the companion writes the bullet as `.`
```

Click a tactic on this page to see the goal after it.
The rest of this section shows the tactics the companion uses most, one example each.

```lean primer
example (a b : ℕ) (h : a = b) : a + 1 = b + 1 := by
  rw [h]                 -- replace a with b in the goal; `rw [← h]` goes the other way

example (a b : ℕ) (h : a = b) (h' : a + 1 = 5) : b + 1 = 5 := by
  rw [h] at h'           -- rewrite inside a hypothesis instead
  exact h'

example (P Q R : Prop) (hpq : P → Q) (hqr : Q → R) : P → R := by
  intro hp
  apply hqr              -- R follows from Q, so the goal becomes Q
  exact hpq hp

example (a b : ℝ) (h₁ : a ≤ b) (h₂ : 0 ≤ a) : 0 ≤ b := by
  have h₃ : 0 ≤ b := le_trans h₂ h₁   -- prove a step and name it
  exact h₃

example : ∃ n : ℕ, n * n = 9 := by
  use 3                  -- supply the witness; Lean checks the rest

example (n : ℕ) : n + 0 = n := by
  simp                   -- rewrite with every lemma tagged @[simp]

example (n : ℕ) (h : n + 2 = 5) : n = 3 := by
  omega                  -- linear arithmetic over ℕ and ℤ

example (x y : ℝ) (h : x < y) (hy : y < 2) : x < 2 := by
  linarith               -- linear arithmetic over ordered fields such as ℝ

example (P : Prop) (h : ¬¬P) : P := by
  by_contra hn           -- assume ¬P as hn; the goal becomes False
  exact h hn

example (n : ℕ) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [← Nat.add_assoc, ih]   -- ih is the induction hypothesis

example (a b c : ℕ) (h₁ : a = b) (h₂ : b = c) : a = c :=
  calc a = b := h₁
    _ = c := h₂          -- a chain of steps, each with its own proof
```

τ2.1 also uses `change`, which restates the goal in a form Lean accepts as equal, and `contrapose!`, which proves the contrapositive.
A proof that is not finished yet is `sorry`:

```lean primer
theorem later : 1 + 1 = 2 := by
  sorry
```

Lean accepts `sorry` with a warning, and the theorem is then assumed rather than proved.
Every exercise in the companion starts as a `sorry`, and the work is replacing each one with a proof.

# Declarations in the companion
%%%
htmlId := "declarations-in-the-companion"
%%%

Three more kinds of declaration appear throughout the companion.

```lean primer
abbrev Pair := ℕ × ℕ

@[simp] theorem double_eq (n : ℕ) : double n = 2 * n := rfl

noncomputable def pick (s : Set ℕ) (h : s.Nonempty) : ℕ := h.some
```

An `abbrev` is a definition that Lean unfolds whenever it needs to, so `Pair` and `ℕ × ℕ` are interchangeable.
`@[simp]` adds a theorem to the lemmas `simp` rewrites with.
`noncomputable` marks a definition that Lean accepts but cannot run: `pick` names an element of a nonempty set without saying how to find it.

# Junk values
%%%
htmlId := "junk-values"
%%%

The book leaves some operations undefined for some inputs, such as division by zero.
Lean has no undefined values, so here is what it does instead:

```lean primer (name := junkDiv)
#eval (1 : ℚ) / 0
```

```leanOutput junkDiv
0
```

```lean primer (name := junkSub)
#eval (5 : ℕ) - 7
```

```leanOutput junkSub
0
```

A Lean function must return a value for every input of its type, including inputs where the mathematics leaves it undefined.
Division by zero returns 0, and subtraction on ℕ stops at 0.
These values are filler, sometimes called junk: no useful theorem is about them, because the theorems that matter carry a hypothesis that rules them out.

```lean primer (name := divSelf)
#check @div_self
```

```leanOutput divSelf
@div_self : ∀ {G₀ : Type u_1} [inst : GroupWithZero G₀] {a : G₀}, a ≠ 0 → a / a = 1
```

Read it as "for any nonzero `a`, `a / a = 1`".
The condition that the book puts in the definition, "division is defined when the divisor is not zero", sits in the theorem instead.
Lean prefers this to the alternative, a division that demands a proof of `b ≠ 0` at every use: rewriting `b` into an equal term would then mean carrying that proof along, and simple algebra turns into bookkeeping.

The companion does the same in τ5.3.
A real number there is the formal limit `LIM a` of a Cauchy sequence of rationals: a sequence whose terms eventually stay within any tolerance of each other, such as 1, 1.4, 1.41, 1.414, ….
The sequence 0, 1, 0, 1, … is not Cauchy, and the book never writes its limit.
The companion's `LIM` accepts every sequence and returns 0 for one that is not Cauchy, so each theorem about `LIM a` assumes that `a` is Cauchy:

```lean primer (name := limDef)
#check @Chapter5.LIM_def
```

```leanOutput limDef
@Chapter5.LIM_def : ∀ {a : ℕ → ℚ} (ha : (↑a).IsCauchy), Chapter5.LIM a = ⟦Chapter5.CauchySequence.mk' ha⟧
```

Junk values matter when reading a statement.
Lean checks a statement that is true only because of a junk value as readily as any other.
When a statement divides, subtracts on ℕ or takes a `LIM`, look for the hypothesis that rules out the junk case.
Kevin Buzzard's [FAQ on division by zero](https://xenaproject.wordpress.com/2020/07/05/division-by-zero-in-type-theory-a-faq/) covers the design in more depth.

# A statement from τ2.1
%%%
htmlId := "a-statement-from-2-1"
%%%


With this, a statement from the companion can be read in full.
Here is Tao's Proposition 2.1.16, on recursive definitions:

```lean primer (name := eqRecurse)
#check @Chapter2.Nat.eq_recurse
```

```leanOutput eqRecurse
Chapter2.Nat.eq_recurse : ∀ (f : Chapter2.Nat → Chapter2.Nat → Chapter2.Nat) (c : Chapter2.Nat)
  (a : Chapter2.Nat → Chapter2.Nat),
  (a 0 = c ∧ ∀ (n : Chapter2.Nat), a (n++) = f n (a n)) ↔ a = Chapter2.Nat.recurse f c
```

Take a function `f` of two numbers, a starting value `c`, and a sequence `a`.
Then `a` starts at `c` and steps by `f`, meaning `a 0 = c` and `a (n++) = f n (a n)` for every `n`, exactly when `a` is the sequence `recurse f c` that τ2.1 defines.
So the recursive definition describes one sequence and only one.
