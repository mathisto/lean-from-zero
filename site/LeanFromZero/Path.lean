import VersoBlog
open Verso Genre Blog
open Verso.Output Html

namespace LeanFromZero

/-- A stop on the path. `slug` is set only once the page exists (tenet 3). -/
structure Stop where
  mark : String
  title : String
  slug : Option String := none

structure Leg where
  name : String
  stops : List Stop

/-- Tao's section titles follow the companion's `literate.toml`. -/
def path : List Leg := [
  ⟨"Prelude", [⟨"∅1", "Numbers from nothing", some "numbers-from-nothing"⟩]⟩,
  ⟨"Chapter 2 · The natural numbers", [
    ⟨"τ2.1", "The Peano axioms", none⟩, ⟨"τ2.2", "Addition", none⟩,
    ⟨"τ2.3", "Multiplication", none⟩]⟩,
  ⟨"Chapter 3 · Set theory", [
    ⟨"τ3.1", "Fundamentals", none⟩, ⟨"τ3.2", "Russell's paradox", none⟩,
    ⟨"τ3.3", "Functions", none⟩, ⟨"τ3.4", "Images and inverse images", none⟩,
    ⟨"τ3.5", "Cartesian products", none⟩, ⟨"τ3.6", "Cardinality of sets", none⟩]⟩,
  ⟨"Chapter 4 · Integers and rationals", [
    ⟨"τ4.1", "The integers", none⟩, ⟨"τ4.2", "The rationals", none⟩,
    ⟨"τ4.3", "Absolute value and exponentiation", none⟩,
    ⟨"τ4.4", "Gaps in the rational numbers", none⟩]⟩,
  ⟨"Chapter 5 · The real numbers", [
    ⟨"τ5.1", "Cauchy sequences", none⟩, ⟨"τ5.2", "Equivalent Cauchy sequences", none⟩,
    ⟨"τ5.3", "The construction of the real numbers", none⟩, ⟨"τ5.4", "Ordering the reals", none⟩,
    ⟨"τ5.5", "The least upper bound property", none⟩,
    ⟨"τ5.6", "Real exponentiation, part I", none⟩]⟩
]

/-- "τ2.1" renders as a sigil plus a number, the way legal code sets §. -/
def markHtml (mark : String) : Html :=
  match mark.toList with
  | c :: rest => html%{<span class="mark"><span class="sigil">{toString c}</span>{String.join (rest.map toString)}</span>}
  | [] => .empty

/-- Splits a page title like "τ2.1 The Peano axioms" into its mark and its name. -/
def splitMark (title : String) : Option String × String :=
  match title.splitOn " " with
  | m :: rest@(_ :: _) =>
    if m.startsWith "τ" || m.startsWith "∅" then (some m, " ".intercalate rest) else (none, title)
  | _ => (none, title)

def stopHtml (s : Stop) : Html :=
  match s.slug with
  | some slug => html%{<li class="stop"><a href={slug ++ "/"}>{markHtml s.mark}<span class="name">{s.title}</span></a></li>}
  | none => html%{<li class="stop todo">{markHtml s.mark}<span class="name">{s.title}</span><span class="state">{"not started"}</span></li>}

def legHtml (leg : Leg) : Html :=
  let stops := Html.seq (leg.stops.toArray.map stopHtml)
  html%{<section class="leg"><h2>{leg.name}</h2><ol class="stops">{stops}</ol></section>}

def pathIndex : Html := .seq (path.toArray.map legHtml)

/-- A native disclosure: the reader commits to an answer before opening it. -/
block_component +directive reveal (label : String) where
  toHtml _id _ _ goB contents := do
    pure html%{<details class="reveal"><summary>{label}</summary><div class="answer">{← contents.mapM goB}</div></details>}

end LeanFromZero
