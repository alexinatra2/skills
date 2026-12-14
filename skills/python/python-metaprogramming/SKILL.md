---
name: python-metaprogramming
description: Use when writing or reviewing decorators, context managers, descriptors, and other Python metaprogramming.
---

# Python Metaprogramming

Prefer a plain function, class, dataclass, or composition. Use
metaprogramming when it removes real duplication or enforces an invariant, not
for cleverness. Security-sensitive dynamic code is covered by
`python-security`.

## Decorators

- Preserve metadata with `functools.wraps`.
- Type decorators with `ParamSpec`; keep the wrapped signature visible.
- Support `@decorator` and `@decorator(...)` deliberately, not accidentally.
- Do not hide I/O, retries, or control flow that the call site must see.
- Do not swallow exceptions or change return types silently.
- Prefer `functools.lru_cache`, `singledispatch`, and `contextmanager` over
  custom machinery when they fit.

## Context managers

- Implement `__enter__`/`__exit__` or `contextlib.contextmanager`.
- Return `False`/`None` to propagate exceptions; return `True` only when the
  manager truly handles them.
- Use `ExitStack`/`AsyncExitStack` for dynamic cleanup.
- Use `asynccontextmanager` for async resources.
- Keep cleanup in `finally`; do not rely on `__del__`.

## Descriptors

- Use `__get__`/`__set__`/`__set_name__` for reusable attribute behavior.
- Prefer `functools.cached_property` for simple caching.
- Document data versus non-data descriptor semantics.
- Avoid descriptor magic that makes attribute access surprising.

## Metaclasses

- Try `__init_subclass__` or a class decorator first.
- Use a metaclass only for class-creation invariants, registration, or an ABC
  contract.
- Keep `__prepare__` and namespace handling simple.
- Do not replace the metaclass of a third-party base class.

## Dynamic attributes

- Prefer explicit fields.
- Use `__getattr__` (not `__getattribute__`) for missing attributes.
- Guard against recursion when delegating.
- Avoid surprising `setattr` behavior.
- Use `types.SimpleNamespace` for ad-hoc records, not a custom proxy.

## Dynamic imports

- Use `importlib.import_module` and entry points.
- Avoid `__import__` and import-time side effects.
- Keep plugin registries explicit.
- Validate plugin names and paths; do not import arbitrary user input.

## Monkeypatching

- Monkeypatching is for tests (`monkeypatch`), not production.
- Do not patch third-party internals unless the seam is owned.
- Restore everything after the test.

## Testing and types

- Test the behavior, not the machinery.
- Type-check decorated functions; keep signatures visible.
- Add a compile-time or runtime check for class-creation invariants.
- Document the contract a decorator or descriptor expects.
