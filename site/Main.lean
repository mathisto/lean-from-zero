import VersoBlog
import LeanFromZero
open Verso Genre Blog Site Syntax
open Verso.Output Html Template Theme
open LeanFromZero

def siteName := "Lean From Zero"

def stylesheets : Html := .seq <| #["deliverator/signal.css", "deliverator/tokens.css", "deliverator/controls.css",
  "deliverator/pages.css", "deliverator/composition.css", "lean.css", "style.css"].map fun f =>
  html%{<link rel="stylesheet" href={"static/" ++ f}/>}

def primary : Template := do
  let title ← param (α := String) "title"
  let front := title == siteName
  let tabTitle := if front then siteName else s!"{title} · {siteName}"
  let home : Html := if front then .empty else html%{<a class="home" href=".">{siteName}</a>}
  return html%{
    <html lang="en">
      <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <meta name="color-scheme" content="dark"/>
        <meta name="theme-color" content="#171922"/>
        <meta name="robots" content="noindex"/>
        <title>{tabTitle}</title>
        {← builtinHeader}
        <link rel="preload" href="static/fonts/iosevkaetoile.woff2" as="font" type="font/woff2" crossorigin="anonymous"/>
        <link rel="preload" href="static/fonts/iosevkaaile.woff2" as="font" type="font/woff2" crossorigin="anonymous"/>
        {stylesheets}
        <link rel="icon" href="static/favicon.svg" type="image/svg+xml"/>
      </head>
      <body class="dv-page">
        <a class="skip" href="#main">{"Skip to content"}</a>
        <header class="site-bar">
          {home}
          <a href="https://mattkelly.io">{"mattkelly.io"}</a>
        </header>
        <main id="main">{← param "content"}</main>
        <footer class="site-foot">
          <p>{"Terence Tao, "}<cite>{"Analysis I"}</cite>{". Lean from its "}<a href="https://github.com/teorth/analysis">{"companion"}</a>{" is Apache-2.0."}</p>
          <p><a href="https://github.com/mathisto/lean-from-zero">{"Source on GitHub"}</a></p>
        </footer>
      </body>
    </html>
  }

def page : Template := do
  let (mark, name) := splitMark (← param (α := String) "title")
  let (markPart, next) := match mark with
    | some m => (markHtml m, nextHtml m)
    | none => (.empty, .empty)
  return html%{
    <article class="dv-article">
      <header class="dv-article-head">{markPart}<h1>{name}</h1></header>
      {← param "content"}
      {next}
    </article>
  }

def theme : Theme := { Theme.default with primaryTemplate := primary, pageTemplate := page }

def lfz : Site := site LeanFromZero.Pages.Front /
  static "static" ← "static"
  "reading-lean" LeanFromZero.Pages.ReadingLean
  "numbers-from-nothing" LeanFromZero.Pages.NumbersFromNothing
  "peano-axioms" LeanFromZero.Pages.PeanoAxioms

def main := blogMain theme lfz
