---
name: python-typing
description: Use when writing, reviewing, or configuring Python type annotations and static type checking.
---

# Python Typing

Annotate public APIs, module boundaries, and non-obvious internals. Do not
annotate obvious locals. `python-data-modeling` covers runtime validation;
annotations are not validation.

## Checker choice

- Use one checker per project: `ty` (fast, modern, 1.0+), Pyright (strict,
  VS Code), or mypy (plugins, legacy). Follow the project's choice; do not add
  a second.
- Enable a strict profile for new code: Pyright `strict`, mypy `strict`, or
  ty's strict mode. Add per-module relaxations only with a reason.
- Run the checker in CI on the oldest supported Python version as well as the
  newest.
- Configuration belongs in `pyproject.toml` or the checker's own file; see
  `python-tooling`.

## Types

- Use built-in generics (`list[str]`, `dict[str, int]`) and `X | None` when
  the minimum Python allows it. Use `Optional`/`Union` only for older targets.
- Use `NewType` for domain identifiers, `Enum`/`Literal` for closed sets,
  `TypedDict` for external dict shapes, and `Protocol` for structural seams.
- Use `Annotated` for metadata, `Final` for constants, and `ClassVar` for
  class-level state.
- Prefer `dataclass` or `NamedTuple` over untyped tuples.
- Use `TypeAlias` or the `type` statement (3.12+) for reusable aliases.
- Use `Final` and `Literal` rather than bare constants when the checker can
  enforce them.

## Generics

- Use `TypeVar`, `ParamSpec`, and `TypeVarTuple` only when a real generic
  relationship exists.
- Add variance and bounds deliberately. Do not over-generalize a function that
  only ever sees one concrete type.
- Prefer `Sequence`, `Iterable`, `Mapping`, and `Callable` in parameters over
  concrete containers.
- Use `@overload` only when the return type genuinely depends on the input
  type or value. Keep the overload set small and ordered from specific to
  general.

## Narrowing

- Narrow with `isinstance`, `TypeGuard`/`TypeIs`, `assert_never`, and
  exhaustive `match`.
- Use `cast` only after a runtime check. A cast that silences the checker
  without a check is a bug.
- Isolate `Any` at trust boundaries. Do not let it spread through the core.
- Use `reveal_type` (or the checker's equivalent) to debug inference instead
  of guessing.

## Runtime versus static

- Annotations are not validation. Validate JSON, environment, CLI, and network
  input at runtime with `pydantic`, dataclasses, or explicit checks.
- Beware `from __future__ import annotations`: it changes runtime annotation
  availability and `get_type_hints` behavior. Use it only when needed.
- `get_type_hints` can fail on locally defined names or forward references;
  import the types it needs.
- Do not use annotations for security decisions or dispatch unless the runtime
  value is actually checked.

## Stubs and packaging

- Ship `py.typed` for typed libraries.
- Use `.pyi` stubs for untyped dependencies and `types-*` packages where
  available.
- Keep stubs consistent with the runtime API; test imports and basic calls.
- Use `TypedDict` for `**kwargs` shapes when a function accepts a known set of
  keys.

## Suppressions

- Suppress with a code and a reason: `# type: ignore[code]` or the checker's
  equivalent.
- Never blanket-ignore a module.
- Prefer fixing the type or narrowing the API over suppressing the error.
- Review suppressions when upgrading the checker; they hide new errors.

## Review checklist

- Public functions and methods have parameter and return annotations.
- No unparameterized `list`, `dict`, `set`, or `tuple` in public types.
- `Any` is confined to boundaries and documented.
- Runtime input is validated, not just annotated.
- One checker passes in CI.
