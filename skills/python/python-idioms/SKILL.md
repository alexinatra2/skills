---
name: python-idioms
description: Use when writing or reviewing Python for idiomatic style, language semantics, and avoidable pitfalls.
---

# Python Idioms

Follow the existing formatter, style, and minimum Python version. Do not
reformat or modernize unrelated code. This is the default skill for ordinary
Python work; use `python-performance`, `python-typing`, `python-error-handling`,
and the design skills when the task is specifically about them.

## Truthiness and None

- Use `is None` and `is not None`, not `== None`.
- Use `is` only for singletons and sentinels. Do not use it for numbers,
  strings, or value equality; interning is not a contract.
- Empty containers are falsy. Do not conflate `None` with "empty" when the
  distinction matters; test `is None` explicitly.

## Iteration

- Iterate with `enumerate`, `zip`, `reversed`, `sorted(key=...)`, `any`/`all`,
  and `itertools`; avoid index loops.
- Use `zip(..., strict=True)` when the lengths must match.
- Do not mutate a container while iterating over it; iterate over a copy or
  build a new one.
- Prefer `dict.items()`/`values()` and `set` membership to manual key scans.

## Comprehensions and generators

- Use comprehensions for simple transforms and filters, and generator
  expressions for streaming.
- Do not nest more than two levels, hide side effects, or build a list that is
  only iterated once.
- Use `sum`, `any`, `all`, `min`, `max`, and `join` rather than manual
  accumulators.

## Mutability and defaults

- No mutable default arguments. Use `None` plus a local default, or
  `field(default_factory=...)` in dataclasses.
- Copy at API boundaries when the caller should not share mutable state.
- Prefer tuples, frozen dataclasses, and read-only views for values that
  should not change.

## Context managers

- Use `with` for files, locks, connections, and temporary state.
- Use `contextlib.suppress` only for expected errors; it hides everything
  else.
- Do not rely on `__del__` for cleanup.

## EAFP and LBYL

- Prefer EAFP (`try`/`except`) for expected failures such as missing files,
  missing keys, or conversion errors.
- Use LBYL for cheap, clear checks where an exception would be noise.
- Use `dict.get`, `setdefault`, `defaultdict`, and `Counter` instead of manual
  key plumbing.
- Handle the specific exception; do not catch broad errors to make a path
  "work".

## Functions and names

- Avoid shadowing builtins and module names.
- Use `global` and `nonlocal` only when the alternative is worse.
- Bind loop variables deliberately in closures; late binding is a common bug.
- Use `functools.partial` or `operator` instead of a trivial wrapper lambda.

## Strings and bytes

- Use f-strings for formatting and `str.join` for concatenation in loops.
- Keep encoding explicit at text/bytes boundaries; see `python-io`.
- Do not compare bytes and text without an explicit decode/encode step.

## Classes and data types

- Prefer plain functions and dataclasses to classes with ceremony.
- When defining value objects, keep `__eq__`, `__hash__`, and `__repr__`
  consistent.
- Redact secrets in `__repr__`.
- Use `@property` for computed attributes, not for hidden I/O.
- Use `super()` rather than calling the base class by name.

## Modules

- Put CLI code under `if __name__ == "__main__":`.
- Keep imports free of side effects. Do not read env, open files, configure
  logging, or make network calls at import time.
- Use `pathlib` rather than string path manipulation.
- See `python-module-design` for package and import boundaries.

## Time and numbers

- Use timezone-aware datetimes: `datetime.now(timezone.utc)`, `zoneinfo`.
- Use `time.monotonic` for durations, not wall-clock time.
- Use `Decimal` or integer minor units for money; never compare floats with
  `==`. Use `math.isclose` for tolerances.
- Use `secrets` for security-sensitive randomness, `random.Random` for
  simulations.
- Remember that `bool` is a subclass of `int`; do not use it as a number.

## Small syntax choices

- Use `match` only when it makes dispatch clearer than `if`/`elif`.
- Use `:=` only when it removes real duplication.
- Use `assert` for internal invariants only, never input validation;
  `python -O` removes asserts.
- Use `warnings.warn` for deprecations and recoverable API misuse; see
  `python-error-handling`.
