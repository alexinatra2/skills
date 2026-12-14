---
name: zero-cost-abstraction
description: Use when choosing between a hand-rolled form and an expressive abstraction in Rust.
---

# Zero-Cost Abstraction

Rust compiles generics, iterators, and newtypes to the same code as their manual
form (monomorphization, no vtable, no allocation), so expressiveness is usually
free. `performance` asks whether an abstraction costs you; this asks whether you
are hand-rolling a worse API to chase a cost that does not exist.

## Default to expressive

- Iterator chains over manual index loops; `Option`/`Result` combinators over `if let`/`match` ladders.
- Generics or `impl Trait` over `dyn` or copy-pasted concrete versions.
- A newtype over a raw primitive (see `api-design`); `Cow`, `NonZero`, `Wrapping` over hand-rolled sentinels.
- A well-named function over an inlined block, even if called once, when it names an idea.

## Reuse the type that already says it

Reach for the std type that encodes the intent before inventing an encoding
(see `magic-values`): `Range` over `(start, end)`, `Ordering` over `i8`,
`Duration` over a millis `u64`, `PhantomData` for variance and ownership.

## Where it does not hold

`dyn` indirection, `Box`, `clone()`, `collect()`, and container, hashing, or IO
choices are real costs. When the expressive version does pay, take it only with a
measurement in hand (`benchmarking`) rather than a guess, and note the fallback
at the site with `shortcut:`. Otherwise prefer the version that reads better.
