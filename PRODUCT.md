# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Stack

Verso blog genre (Lean 4 v4.36.0), static HTML. Chosen 2026-12-09 because it elaborates every Lean block at build time with hover types, which tenet 2 requires. Served from Matt's lab at `lean-from-zero.mattkelly.io`.

## Users

Programmers who have never written a proof, reading Matt's path from the natural numbers to real analysis; and anyone who clones the repo to walk the same path themselves (koans). Matt himself is the first user: the site is his learning made public.

## Product purpose

Learn mathematics from its foundations in Lean, through Tao's Analysis I, in public. Each τ section gets a page once Matt has finished it: what the statements say, what surprised him, and the proofs. Success is a reader who can read a Lean statement and say exactly what it claims.

## Positioning

Lean From Zero: a programmer's annotated Analysis I. The site teaches reading statements before proving them, and every Lean line on it was checked by Lean when the page was built. It is one person's real progress, not a finished course.

## Capabilities and constraints

- One page per Tao section, cited as τ2.1, τ2.2 …, published only after Matt finishes that section. Prelude pages come before τ2.1.
- All Lean is elaborated at build time; hovers show types; Lean output shown on a page is checked against the real output.
- Tao's book text is never reproduced. Companion code (Apache-2.0) is quoted with attribution.
- Planned: the repo doubles as a koans-style template with a terminal runner.

## Brand commitments

Part of mattkelly.io; uses its Deliverator palette with Iosevka (Etoile, Aile, mono). Not the custom "Deliverator Workshop" faces, which Matt dislikes. The τ mark is the site's signature, used the way legal code uses §. No homepage card yet.

## Evidence on hand

`README.md` (study plan, MyNat starter file, quantifier exercise, Curry-Howard table, reading checklist). No finished τ sections yet: no page may claim progress that has not happened.

## Product principles

1. The statement is what people must check.
2. Every snippet compiles.
3. Our notes follow the work.
4. Our words, Tao's credit.
5. Matt's voice, Matt's approval.
6. Deliverator frame, mathematical content.
7. Figures teach.

## Accessibility and inclusion

Readable without proof background; hovers are an addition, never the only route to a type or definition. Keyboard focus and contrast to the mattkelly.io standard.
