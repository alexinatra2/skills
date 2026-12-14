---
name: memory-layout
description: Use to identify Rust data layout changes that improve memory use, cache locality, or representation efficiency.
---

# Memory Layout

Search the project for data structures whose layout may cause unnecessary memory use or poor locality.

For each candidate, evaluate:
- struct padding and alignment
- oversized integer or enum representations
- unnecessary indirection
- fragmented allocation
- array-of-structs versus struct-of-arrays layout
- frequently unused fields
- redundant stored state
- opportunities for compact representations
- cache locality of commonly accessed fields

Do not sacrifice correctness or maintainability for insignificant savings. Report only concrete candidates, expected benefit, tradeoffs, and minimal required changes.

When cache locality is the primary hypothesis, use `cache-performance` to quantify working-set size, traffic, and counters before recommending an AoS/SoA or tiling rewrite.
