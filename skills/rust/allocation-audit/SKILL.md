---
name: allocation-audit
description: Use to audit Rust stack and heap allocation, propose stack or inline alternatives, and weigh their tradeoffs.
---

# Allocation Audit

Search the project for heap allocations and for values whose size is bounded at runtime.

For each candidate, evaluate:
- allocation sites: `Box`, `Vec`, `String`, `Rc`/`Arc`, `HashMap`, `collect`, `to_owned`, `clone`, boxed trait objects, boxed futures
- whether the value is fixed-size, bounded, or unbounded; local or escaping; hot or cold
- allocation count versus total bytes, and repeated small allocations versus one larger buffer
- stack or inline alternatives: `[T; N]`, `ArrayVec`, `SmallVec`, `Cow`, `&str`/`&[T]`, inline struct fields, `Vec::with_capacity`
- values passed by value that are large enough for the move or stack frame to dominate
- initialization, zeroing, alignment, and cache locality of each representation
- API and lifetime cost: borrowing versus ownership, `Clone`, `Send`/`Sync`, generics and monomorphization
- failure modes: stack overflow from recursion or large frames, `SmallVec` spill, capacity growth, stack probes

Report for each candidate:
- the current allocation and its site
- a concrete stack or inline alternative
- the expected effect on allocation count, bytes, copies, and locality
- the tradeoffs: stack size, code size, API churn, capacity limits, spill behavior
- a measurement, or why measuring is impractical

Do not move a large value to the stack by default: per-thread stack space is limited and large moves can cost more than the allocation. Do not add `unsafe` inline storage unless the code already accepts that risk and the gain is measured. Keep semantics, error paths, and ownership unchanged.

Use `benchmarking` and a counting allocator, `heaptrack`, or `dhat` when allocation cost is the hypothesis. Use `memory-layout` for padding and field-order questions.
