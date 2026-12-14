---
name: concurrency
description: Use to audit Rust concurrency for correctness, contention, unnecessary synchronization, and parallelization opportunities.
---

# Concurrency

Search the project for concurrent or potentially parallel workloads.

For each candidate, evaluate:
- unnecessary locking
- excessive lock scope
- contention on shared state
- blocking work in asynchronous contexts
- unnecessary atomic operations
- avoidable shared ownership
- channel misuse
- deadlock potential
- task or thread granularity
- parallelizable independent work
- ordering requirements
- opportunities for message passing or immutable state

Do not introduce concurrency where its overhead or complexity outweighs the benefit. Report only concrete candidates, expected benefit, correctness risks, tradeoffs, and minimal required changes.
