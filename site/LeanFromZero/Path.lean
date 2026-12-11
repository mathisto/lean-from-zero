import VersoBlog
open Verso Genre Blog
open Verso.Output Html

namespace LeanFromZero

/-- A stop on the path. `slug` names our own page; a τ stop without one links to Tao's companion page. -/
structure Stop where
  mark : String
  title : String
  slug : Option String := none

structure Leg where
  name : String
  stops : List Stop

/-- Tao's section titles follow the companion's `literate.toml`. -/
def path : List Leg := [
  ⟨"Prelude", [⟨"λ0.0", "Reading Lean", some "reading-lean"⟩,
    ⟨"λ0.1", "Numbers from nothing", some "numbers-from-nothing"⟩]⟩,
  ⟨"Chapter 2: The natural numbers", [
    ⟨"τ2.1", "The Peano axioms", some "peano-axioms"⟩, ⟨"τ2.2", "Addition", none⟩,
    ⟨"τ2.3", "Multiplication", none⟩]⟩,
  ⟨"Chapter 3: Set theory", [
    ⟨"τ3.1", "Fundamentals", none⟩, ⟨"τ3.2", "Russell's paradox", none⟩,
    ⟨"τ3.3", "Functions", none⟩, ⟨"τ3.4", "Images and inverse images", none⟩,
    ⟨"τ3.5", "Cartesian products", none⟩, ⟨"τ3.6", "Cardinality of sets", none⟩]⟩,
  ⟨"Chapter 4: Integers and rationals", [
    ⟨"τ4.1", "The integers", none⟩, ⟨"τ4.2", "The rationals", none⟩,
    ⟨"τ4.3", "Absolute value and exponentiation", none⟩,
    ⟨"τ4.4", "Gaps in the rational numbers", none⟩]⟩,
  ⟨"Chapter 5: The real numbers", [
    ⟨"τ5.1", "Cauchy sequences", none⟩, ⟨"τ5.2", "Equivalent Cauchy sequences", none⟩,
    ⟨"τ5.3", "The construction of the real numbers", none⟩, ⟨"τ5.4", "Ordering the reals", none⟩,
    ⟨"τ5.5", "The least upper bound property", none⟩,
    ⟨"τ5.6", "Real exponentiation, part I", none⟩]⟩
]

/-- "τ2.1" renders as a sigil plus a number, the way legal code sets §.
τ marks Tao's sections; λ marks our Lean prelude. -/
def markHtml (mark : String) : Html :=
  match mark.toList with
  | c :: rest => if c == 'τ' || c == 'λ' then
      html%{<span class="mark"><span class="sigil">{c.toString}</span>{String.join (rest.map toString)}</span>}
    else html%{<span class="mark">{mark}</span>}
  | [] => .empty

/-- Splits a page title like "τ2.1 The Peano axioms" into its mark and its name. -/
def splitMark (title : String) : Option String × String :=
  match title.splitOn " " with
  | m :: rest@(_ :: _) =>
    if m.startsWith "τ" || m.startsWith "λ" then (some m, " ".intercalate rest) else (none, title)
  | _ => (none, title)

/-- Where a τ section lives: Tao's companion page, which our notes annotate. -/
def tauHref (mark : String) : String :=
  "tau/Analysis/Section_" ++ ((mark.toList.drop 1).map fun c => if c == '.' then '_' else c).asString ++ "/"

def stopHtml (s : Stop) : Html :=
  match s.slug with
  | some slug => html%{<li class="stop"><a href={slug ++ "/"}>{markHtml s.mark}<span class="name">{s.title}</span></a></li>}
  | none => html%{<li class="stop companion"><a href={tauHref s.mark}>{markHtml s.mark}<span class="name">{s.title}</span></a></li>}

/-- The stop after the page marked `mark`, in reading order. -/
def nextStop (mark : String) : Option Stop :=
  match (path.flatMap (·.stops)).dropWhile (·.mark != mark) with
  | _ :: s :: _ => some s
  | _ => none

/-- The foot of every marked page: the next stop on the path, ours when we have it. -/
def nextHtml (mark : String) : Html :=
  match nextStop mark with
  | some s => html%{<nav class="next" aria-labelledby="next-label"><h2 id="next-label">{"Next"}</h2><ol class="stops">{stopHtml s}</ol></nav>}
  | none => .empty

def legHtml (leg : Leg) : Html :=
  let stops := Html.seq (leg.stops.toArray.map stopHtml)
  html%{<section class="leg"><h2>{leg.name}</h2><ol class="stops">{stops}</ol></section>}

def pathIndex : Html := .seq (path.toArray.map legHtml)

/-- The library's chevron (Phosphor caret-down), as used by `dv-project-peek`. -/
def chevron : Html :=
  html%{<svg aria-hidden="true" focusable="false" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 256 256" fill="currentColor"><path d="M213.66,101.66l-80,80a8,8,0,0,1-11.32,0l-80-80A8,8,0,0,1,53.66,90.34L128,164.69l74.34-74.35a8,8,0,0,1,11.32,11.32Z"/></svg>}

/-- An exercise answer behind the library's native disclosure; the reader opens it after answering. -/
block_component +directive reveal (label : String) where
  toHtml _id _ _ goB contents := do
    pure html%{<details class="dv-project-peek"><summary>{chevron}{label}</summary><div class="peek-body">{← contents.mapM goB}</div></details>}

/-- A bridge from Lean to mathematics: the same idea in the notation a book uses, with each symbol read aloud. -/
block_component +directive bridge (title : String) where
  toHtml _id _ _ goB contents := do
    pure html%{<aside class="bridge"><h3>{title}</h3>{← contents.mapM goB}</aside>}

/-- A symbol table: each row is Lean, how to read it aloud, and the book's notation (TeX, set by KaTeX). -/
def symbolTable (rows : List (String × String × String)) : Html :=
  let row := fun (r : String × String × String) =>
    html%{<tr><td><code>{r.1}</code></td><td>{r.2.1}</td><td><code class="math inline">{r.2.2}</code></td></tr>}
  html%{<table class="symbols"><thead><tr><th scope="col">{"Lean"}</th><th scope="col">{"Read aloud"}</th><th scope="col">{"In a book"}</th></tr></thead><tbody>{Html.seq (rows.toArray.map row)}</tbody></table>}

end LeanFromZero
