---
name: type-state
description: Use to redesign Rust APIs so invalid states and invalid state transitions are unrepresentable at compile time.
---

# Type State

Search the project for APIs where runtime checks, booleans, options, enums, or comments are used to enforce object state or operation order.

For each candidate, evaluate whether type-state can encode:
- valid lifecycle states
- permitted state transitions
- construction phases
- initialization completeness
- ownership or capability requirements
- mutually exclusive modes
- operations only valid in specific states

Prefer distinct state types, generic state parameters, private fields, and consuming transitions where they make invalid states unconstructible.

Do not introduce type-state where it makes ordinary use substantially more complex without removing meaningful runtime invariants. Report only concrete candidates, invalid states prevented, API impact, tradeoffs, and minimal required changes.
