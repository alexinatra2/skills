---
name: const-evaluation
description: Use to identify Rust computations and invariants that can be moved from runtime into compile-time evaluation.
---

# Const Evaluation

Search the project for values and computations that are deterministic, input-independent at runtime, and suitable for compile-time evaluation.

For each candidate, evaluate:
- `const` values
- `const fn`
- compile-time lookup tables
- precomputed masks or coefficients
- const generics
- type-level bounds or dimensions
- compile-time validation of invariants
- repeated runtime initialization that can be eliminated

Do not force compile-time evaluation where it significantly increases complexity or compile times. Report only concrete candidates, expected benefit, tradeoffs, and minimal required changes.
