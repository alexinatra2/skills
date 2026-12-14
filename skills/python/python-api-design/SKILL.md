---
name: python-api-design
description: Use to audit Python APIs for clarity, misuse resistance, compatibility, and maintainable boundaries.
---

# Python API Design

Search for public APIs that permit invalid states, ambiguous calls, hidden
I/O, mutable inputs, global state, or breaking changes.

## Signatures

- Make options keyword-only (`*`); avoid boolean flags and more than about
  three positional parameters.
- Use an enum, a small dataclass, or separate functions instead of a boolean
  that selects modes.
- Give defaults that are safe and documented. Never use a mutable default.
- Accept abstractions: `Iterable`, `Iterator`, `Mapping`, `Sequence`,
  `os.PathLike`/`str | Path`, and callables, rather than concrete containers.

## Return contracts

- Return a value rather than mutating an out-parameter.
- Do not use `None` for both success and absence; use `Optional`, a sentinel
  object, or raise.
- Return iterators/generators for streaming; return concrete collections only
  when the caller needs them.
- Keep return types stable across minor versions.

## Mutation and side effects

- Do not mutate caller-owned data unless the API name and docs say so.
- Document side effects: files, network, environment, global state, logging.
- Do not hide a blocking call inside an async API.
- Document thread safety and reentrancy.

## Dependency seams

- Use `Protocol` for dependency seams and testing.
- Use an ABC only when shared implementation or `isinstance` registration is
  needed.
- Accept an injected client, clock, RNG, filesystem, or environment when the
  caller should control it.
- Do not create a global singleton as the only way to configure a dependency.

## Resources

- Return context managers for resources.
- Close what you open, even on error.
- Do not make callers remember a separate `close()` when `with` can enforce
  it.

## Exceptions

- Treat exceptions as part of the API: document them and keep the hierarchy
  stable.
- Wrap third-party failures at the boundary with `raise ... from exc`.
- Do not expose implementation exceptions that callers cannot reasonably
  handle.
- See `python-error-handling`.

## Deprecation and compatibility

- Deprecate with `warnings.warn(..., DeprecationWarning, stacklevel=2)` or
  `typing.deprecated` (3.13+).
- Update the changelog and keep the old path working for the announced window.
- Use semantic versioning for libraries.
- Keep `__all__` and private names honest.
- Do not expose internal types in public signatures.
- Add new required parameters only in a major release; otherwise use a keyword
  parameter with a default.

## Review checklist

- The public surface is explicit (`__all__`, private names).
- Invalid states are hard to construct.
- Options are keyword-only and typed.
- Return values and exceptions are documented.
- No hidden I/O or global state.
- Deprecations have a replacement and a removal window.
