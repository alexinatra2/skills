---
name: api-design
description: Use to audit Rust APIs for type safety, misuse resistance, clarity, and maintainability.
---

# API Design

Search the project for APIs whose types or interfaces permit invalid states, ambiguous usage, or unnecessary coupling.

For each candidate, evaluate:
- primitive obsession
- invalid states representable by public types
- missing newtypes or enums
- unclear ownership semantics
- unnecessary mutability
- overly broad visibility
- builder versus constructor semantics
- excessive generic complexity
- trait boundaries
- unnecessary exposure of implementation details
- opportunities to enforce invariants through the type system

## Newtypes

When the fix is a newtype, also decide its representation:

- Add `#[repr(transparent)]` when the value must be ABI- and layout-identical to its inner type: FFI, `bytemuck`/`transmute` casts, slice reinterpretation, or keeping a niche so `Option<Newtype>` stays the size of `Option<Inner>`.
- It is the only guarantee that layout and ABI match the single non-zero-sized field. Without it the layout is unspecified even when it happens to agree.
- Skip it when the newtype never crosses an ABI or cast boundary.

## Deref

`Deref` is a smart-pointer trait, not a delegation or inheritance tool. Ask in
order; stop at the first **no**:

1. Is this a smart pointer — does it *manage* the inner value (own, refcount, lock, laziness), rather than merely contain it?
2. Does it wrap exactly one value that callers should use directly, so `.` and `*` reaching it is the natural reading?
3. Does the whole API benefit — deref coercion at call sites, so `&MyStr` is accepted where `&str` is wanted — not just one convenience method?

All yes: implement `Deref`. Add `DerefMut` only when mutation-through is part
of the type's meaning; it lets safe code swap out a value that upholds an
invariant.

Any no: use the honest alternative instead — `From`/`TryFrom` to construct,
`AsRef`/`Borrow` to view, a trait or plain delegation to share behaviour. Never
`Deref` a newtype that carries meaning (unit, ID, validated value); the meaning
*is* the non-interchangeability. Never `Deref` to fake inheritance by reusing
the inner type's methods.

Cost: coercion is invisible at the call site and overloads `.` and `*`, and
every `Deref` is a semver-visible implicit conversion.

Do not redesign stable APIs without a concrete benefit. Report only concrete candidates, expected improvement, tradeoffs, and minimal required changes.
