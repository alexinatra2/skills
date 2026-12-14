---
name: error-handling
description: Use to audit Rust error handling for correctness, clarity, propagation, and recoverability.
---

# Error Handling

Search the project for error handling that may hide failures, lose context, panic unnecessarily, or expose weak error boundaries.

For each candidate, evaluate:
- inappropriate `unwrap` or `expect`
- discarded errors
- overly broad error types
- missing context during propagation
- panic versus recoverable error behavior
- error conversion boundaries
- library versus application error responsibilities
- retryable versus terminal failures
- user-facing versus internal error information

Where a project hand-rolls errors, weigh the two standard crates before recommending custom code:
- `thiserror` for libraries: derives typed error enums with little boilerplate; costs a dependency and proc-macro build time, and does not format a final report.
- `color-eyre` for application binaries: readable colored reports with backtraces; costs an opinionated global report type, a heavier tree, and is a poor fit for libraries or `no_std`.

Prefer whichever crate the project already uses; do not add a dependency for a handful of errors. Do not introduce unnecessary error abstractions. Report only concrete candidates, expected improvement, tradeoffs, and minimal required changes.
