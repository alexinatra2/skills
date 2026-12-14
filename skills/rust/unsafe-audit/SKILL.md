---
name: unsafe-audit
description: Use to audit Rust unsafe code for soundness, invariants, and opportunities to reduce or eliminate unsafe usage.
---

# Unsafe Audit

Search the project for all uses of `unsafe` and APIs whose correctness depends on unsafe invariants.

For each candidate, evaluate:
- required safety invariants
- whether those invariants are documented
- aliasing and lifetime assumptions
- pointer validity
- initialization requirements
- thread-safety assumptions
- FFI boundaries
- layout assumptions
- unchecked indexing or conversion
- whether a safe abstraction can contain or replace the unsafe code

Do not change behavior solely to remove `unsafe`. Report concrete risks, required invariants, safer alternatives, and minimal required changes.
