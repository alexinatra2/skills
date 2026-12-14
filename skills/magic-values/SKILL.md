---
name: magic-values
description: Use when writing or reviewing code to remove magic constants and sentinel values by naming them or replacing them with native language features.
---

# Magic values

A magic value is a bare literal whose meaning only exists in the reader's head:
`86400`, `"N/A"`, `3`. A sentinel is a value that means "special": `-1` for
"none", `""` for "unset", `MAX_INT` for "no timeout", `0` for "unlimited".

## Order of preference

1. **Remove the need.** Use the language's own feature:
   - absence: `Option`, `Maybe`, `Nullable`, `nil`, `null`, `undefined`
   - success or failure: `Result`, `Either`, exceptions, a status return
   - a fixed set of states: enum, tag union, sealed type, sum type
   - "no limit", "no timeout": omit the argument, take a duration, or use the
     type's unbounded or zero value
   - count or length: `len`, `size`, `isEmpty`, an iterator, never `-1`
2. **Derive it.** Compute from the source of truth: `arr.length`, `s.len()`,
   `f64::EPSILON`, a path separator, `Duration::MAX`.
3. **Name it.** Keep the literal, but as one named constant in one place:
   `const SECONDS_PER_DAY: u32 = 86_400;`.
4. **Name the sentinel.** If a sentinel survives, make it a named constant or an
   enum variant, used by both producer and consumer so they cannot drift.

## Flag these

- The same literal repeated with the same meaning.
- A literal whose meaning is unclear at the use site, like `if code == 3`.
- `-1`, `0`, `""`, `null` overloaded to mean "none" or "error".
- Boolean arguments such as `render(true)` where a named option or enum reads
  better.
- Units and formats: `1_000` versus `1024`, milliseconds versus seconds,
  `"yyyy-MM-dd"`.
- Limits and defaults duplicated across the codebase.

## Leave alone

- Self-evident values: loop counters, `i + 1`, `x / 2`, `0`, `1`, empty
  string, empty collection, `true`, `false`.
- Values the platform already names. Use the std or native constant rather than
  a new one.
- A literal used once where a name would only restate it.

## Placement

Put the name as close to its use as fits: local, then module, then global.
Prefer a type that makes the sentinel impossible over a constant that documents
it.
