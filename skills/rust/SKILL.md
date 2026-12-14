---
name: rust
description: Use for Rust-specific analysis, implementation, optimization, and design guidance. Delegate specialized tasks to the relevant Rust sub-skill.
---

# Rust

Use the most specific applicable sub-skill.

## Sub-skills

- `fixed-point-optimization-audit`: Search for opportunities to replace floating-point values with integer-backed fixed-point or quantized representations.
- `performance`: Identify concrete Rust performance optimization opportunities without changing semantics.
- `cache-performance`: Diagnose CPU cache, TLB, memory bandwidth, and working-set bottlenecks with hardware counters and cache simulation; distinguish CPU from GPU rendering.
- `benchmarking`: Benchmark Rust code with Criterion.rs and optional iai-callgrind; report reproducible performance comparisons.
- `memory-layout`: Identify Rust data layout changes that improve memory use, cache locality, or representation efficiency.
- `allocation-audit`: Audit stack and heap allocation, propose stack or inline alternatives, and weigh the tradeoffs.
- `const-evaluation`: Identify Rust computations and invariants that can be moved from runtime into compile-time evaluation.
- `unsafe-audit`: Audit Rust unsafe code for soundness, invariants, and opportunities to reduce or eliminate unsafe usage.
- `error-handling`: Audit Rust error handling for correctness, clarity, propagation, and recoverability.
- `api-design`: Audit Rust APIs for type safety, misuse resistance, clarity, and maintainability.
- `concurrency`: Audit Rust concurrency for correctness, contention, unnecessary synchronization, and parallelization opportunities.
- `type-state`: Redesign Rust APIs so invalid states and invalid state transitions are unrepresentable at compile time.
- `rust-config`: Enforce the mandatory Clippy lint policy via `Cargo.toml` and `clippy.toml`.
- `nextest`: Run Rust tests with `cargo nextest run`.
- `crate-design`: Decide whether code warrants a new crate or a module within an existing crate.
- `proc-macro-design`: Implement Rust procedural macros by parsing into a typed syntax tree and emitting with `ToTokens`.
- `macro-selection`: Choose between a function, `macro_rules!`, and a procedural macro.
- `testing`: Write warranted tests and prune trivial ones.
- `async`: Write or review async code: runtime, cancellation, timeouts, backpressure, task lifecycle.
- `trait-design`: Design traits, generics, and dyn dispatch.
- `rust-function-design`: Keep Rust function signatures honest and use Rust's own structures.
- `zero-cost-abstraction`: Prefer the expressive abstraction or an existing std type when it costs nothing.
- `dependencies`: Add, audit, and upgrade crates.
- `documentation`: Write rustdoc and doc tests.
- `verus`: Install Verus, wire a crate for `cargo verus`, and write or debug specifications and proofs.
- `kani`: Model-check Rust with `cargo kani` proof harnesses, unwind bounds, stubs, and contracts.

If no sub-skill applies, handle the Rust task directly using normal repository context and established project conventions.
