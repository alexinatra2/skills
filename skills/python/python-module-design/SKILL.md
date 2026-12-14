---
name: python-module-design
description: Use when deciding Python package and module boundaries, layouts, imports, and public exports.
---

# Python Module Design

Start with a module. Introduce a package when several modules share a boundary,
an independent release is needed, or an optional dependency should stay
optional.

## Layouts

- Use a `src/` layout for installable libraries.
- A flat layout is fine for applications and scripts.
- Keep tests in `tests/`, not inside the package, unless they are shipped
  fixtures.
- Keep `pyproject.toml` at the repository root.
- Ship `py.typed` for typed libraries.

## `__init__.py`

- Keep it light: re-export the public API and define `__all__`.
- Avoid heavy imports, I/O, logging setup, or network calls at import time.
- Use lazy imports for optional dependencies and give a clear error when the
  extra is missing.
- Do not make `import pkg` start a server, read config, or mutate global state.

## Imports

- Use absolute imports by default; relative imports inside a package when they
  read better.
- Never wildcard-import.
- Use `TYPE_CHECKING` for type-only imports.
- Keep the import graph acyclic. If a cycle appears, move the shared type or
  protocol down rather than hiding an import inside a function.
- Do not import a module only for its side effects; make the action explicit.

## Boundaries

- Split by responsibility and dependency direction, not line count.
- A module that owns one invariant should stay together.
- Use `__all__` and underscore names to state the public surface.
- Do not expose internal modules in docs or public types.
- Register CLIs and plugins through `pyproject.toml` entry points, not
  import-time side effects.
- Provide `__main__.py` for `python -m pkg`.

## When to split

- Independent release or versioning.
- Optional dependency behind an extra.
- Reuse by another project without the rest of the package.
- Enforced dependency direction between layers.
- A team or deployment boundary.

Costs: more files, more import surface, more packaging metadata, and more
places for circular imports.

## Executable code

- Guard executable module code with `if __name__ == "__main__":`.
- Do not run work on import.
- Keep `__main__.py` a thin wrapper around a `main()` function.

## Namespace packages

- Use them only when distribution requires them.
- Otherwise use regular packages with `__init__.py`; they are easier to
  reason about and package.
