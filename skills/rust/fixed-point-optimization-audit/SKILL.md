---
name: fixed-point-optimization-audit
description: Use to find opportunities to replace floating-point values with integer-backed fixed-point or quantized representations.
---

# Fixed-Point Optimization Audit

Search the project for values currently represented as floating point that have a known finite range and meaningful absolute precision.

For each candidate, evaluate whether replacing it with an integer-backed fixed-point or quantized representation would improve:
- compute cost
- memory use or cache efficiency
- SIMD/vectorization potential
- determinism and reproducibility
- equality, ordering, hashing, or serialization
- numerical accuracy for fixed absolute resolution
- compile-time evaluation, including `const fn`, constants, lookup tables, and const generics

Prefer hybrid designs: keep discrete configuration, topology, thresholds, coordinates, and bounded parameters integer-backed where appropriate, and convert to floating point only where genuinely continuous operations require it.

Do not change semantics or reduce required precision. Report only concrete candidates, expected benefits, tradeoffs, and the minimal required changes.
