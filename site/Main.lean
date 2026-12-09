import VersoBlog
import LeanFromZero
open Verso Genre Blog Site Syntax
open Verso.Output Html Template Theme
open LeanFromZero

def siteName := "Lean From Zero"

def primary : Template := do
  let title ← param (α := String) "title"
  let tabTitle := if title == siteName then siteName else s!"{title} · {siteName}"
  return html%{
    <html lang="en">
      <head>
        <meta charset="utf-8"/>
        <meta name="viewport" content="width=device-width, initial-scale=1"/>
        <meta name="color-scheme" content="dark"/>
        <meta name="robots" content="noindex"/>
        <title>{tabTitle}</title>
        {← builtinHeader}
        <link rel="preload" href="static/fonts/iosevkaetoile.woff2" as="font" type="font/woff2" crossorigin="anonymous"/>
        <link rel="preload" href="static/fonts/iosevkaaile.woff2" as="font" type="font/woff2" crossorigin="anonymous"/>
        <link rel="stylesheet" href="static/style.css"/>
        <link rel="icon" href="static/favicon.svg" type="image/svg+xml"/>
      </head>
      <body>
        <a class="skip" href="#main">{"Skip to content"}</a>
        <header class="site">
          <a class="home" href=".">{siteName}</a>
          <a class="parent" href="https://mattkelly.io">{"mattkelly.io"}</a>
        </header>
        <main id="main">{← param "content"}</main>
        <footer class="site">
          <p>{"Lean checked every proof on this site when it was built. The book is Terence Tao's "}<cite>{"Analysis I"}</cite>{"; quoted Lean from its "}<a href="https://github.com/teorth/analysis">{"companion"}</a>{" is Apache-2.0."}</p>
          <p><a href="https://github.com/mathisto/lean-from-zero">{"Source"}</a></p>
        </footer>
      </body>
    </html>
  }

def page : Template := do
  let (mark, name) := splitMark (← param (α := String) "title")
  let markPart := match mark with
    | some m => markHtml m
    | none => .empty
  return html%{
    <article>
      <header class="title">{markPart}<h1>{name}</h1></header>
      {← param "content"}
    </article>
  }

def theme : Theme := { Theme.default with primaryTemplate := primary, pageTemplate := page }

def lfz : Site := site LeanFromZero.Front /
  static "static" ← "static"
  "numbers-from-nothing" LeanFromZero.NumbersFromNothing

def main := blogMain theme lfz
