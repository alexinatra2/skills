---
name: rust-function-design
description: Use when writing or reviewing Rust functions to keep signatures honest and use Rust's own expressive structures.
---

# Rust Function Design

`function-design` covers the language-agnostic rules (signature is the contract, one level of abstraction, pass state and randomness in); this covers what Rust adds to them.

## Flag these

- A `bool` parameter: `fn new(flag: bool)` is two functions wearing one name. Take a two-variant enum.
- A fallible body returning `()` or a sentinel (`-1`, empty `Vec`). Return `Result` or `Option`, and mark the value `#[must_use]`.
- An out-param (`&mut Vec<T>`, `&mut String`) that exists only to return data. Return it.
- `unwrap`/`expect` on input the caller can get wrong: propagate, or make the type carry the invariant.
- A hidden `clone()`, allocation, lock, or `.await` inside a body whose signature promises none.
- `String`/`&Vec<T>`/`&PathBuf` where `&str`/`&[T]`/`&Path`/`impl AsRef<T>` would accept more callers.
- More than about three positional arguments; name a struct instead.
- A getter that contradicts the naming conventions: `as_` is cheap and borrowed, `to_` is expensive or owned, `into_` consumes `self`, `is_`/`has_` returns `bool`.

## Rust-specific rules

- The receiver tells the story: `&self` reads, `&mut self` mutates, `self` consumes. Pick the weakest that works.
- Return `impl Iterator<Item = T>` instead of collecting; the caller decides what to do with the sequence.
- `impl Trait` in argument position is a generic parameter; in return position it is opaque and unnameable. Name the concrete type when callers must store it.
- Inject the impure shell: clock (`Instant`), RNG (`impl Rng`), env, IO. Keep the core pure, the edges thin.
- A function that only forwards to another is not a function; the call site can call the target.

## Leave alone

- Getters, builders, operator impls, and `Deref`/`From`/`Into` shims.
- Short bodies with one clear step.
- A name, a seam, or a test the call site needs.
