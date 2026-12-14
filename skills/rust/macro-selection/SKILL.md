---
name: macro-selection
description: Use when choosing between a function, declarative macro, and procedural macro in Rust.
---

# Macro Selection

Choose the weakest tool that expresses the code. Most macro problems are a function, trait, generic, or `const fn`.

Order to consider:
1. Function, generic, trait, or `const fn` — no macro.
2. `macro_rules!` when the pattern is syntactic and matchable as token trees.
3. A proc macro only when declarative expansion cannot do the job.

Use `macro_rules!` for:
- variadic or repetitive syntax (`vec!`, `format!`, `println!`-style)
- token-tree matching, recursion, `$($x:tt)*`
- avoiding a build-time dependency, when `compile_error!` is an adequate diagnostic

Use a proc macro when you need compile-time Rust logic:
- reading files or env, string processing, generating many items
- parsed type information: `DeriveInput`, fields, attributes, generics

Then pick the kind:
- **derive** — impl a trait for the annotated type; sees only that type.
- **attribute** — transform or wrap the single item it is attached to (`#[route]`, `#[test]`).
- **function-like** — arbitrary tokens to items or expressions (`sql!(...)`, `html!(...)`).

Declarative macros cannot see types or the surrounding item. If you need that, switch to a proc macro instead of building a token-level hack.

Report the choice and why the simpler option is insufficient.
