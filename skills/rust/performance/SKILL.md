---
name: performance
description: Use to identify concrete Rust performance optimization opportunities without changing semantics.
---

# Performance

Search the project for concrete performance bottlenecks or avoidable overhead.

For each candidate, evaluate:
- unnecessary allocation or cloning
- heap allocation with a bounded stack or inline alternative
- repeated computation
- inefficient iteration
- `Vec::remove` in a hot path where order does not matter (`swap_remove`)
- avoidable dynamic dispatch
- excessive synchronization
- unnecessary abstraction overhead
- cache-unfriendly access patterns
- avoidable conversions
- hot-path branching
- opportunities for batching or vectorization

Do not optimize speculatively. Report only concrete candidates, expected benefit, tradeoffs, and minimal required changes.

For cache, TLB, or DRAM questions, invoke `cache-performance` and validate candidates with measured counters. For runtime variance and baseline comparisons, invoke `benchmarking`. For a full stack/heap allocation audit, invoke `allocation-audit`.
