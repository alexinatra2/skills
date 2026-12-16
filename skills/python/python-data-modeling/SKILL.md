---
name: python-data-modeling
description: "Use when choosing or reviewing Python data types: dataclasses, attrs, pydantic, enums, NamedTuple, validation, and serialization."
---

# Python Data Modeling

Choose runtime data shapes deliberately. `python-typing` covers static
annotations; `python-api-design` covers public interfaces.

## Choose the simplest type

- Tuple or `NamedTuple` for immutable records with no behavior.
- `dataclass` for records with behavior, defaults, or invariants.
- `Enum` for closed sets of values.
- Plain class when the object owns a lifecycle or non-trivial invariants.
- pydantic at trust boundaries (API, config, environment), not as the internal
  domain model.

## Dataclasses

- Use `@dataclass(frozen=True, slots=True, kw_only=True)` as a safe default
  for value objects.
- Use `field(default_factory=...)`, never a mutable default.
- Use `__post_init__` for cheap invariant checks, not for I/O or validation
  that belongs at the boundary.
- Define `eq`, `order`, and `hash` deliberately. Do not make a mutable object
  hashable.
- Do not use `dataclasses.asdict` on data that contains secrets or
  non-serializable objects; it deep-copies. Write an explicit serializer.
- Inheritance between dataclasses with defaults is fragile; prefer composition
  or `kw_only=True`.

## attrs

- Use attrs only if the project already uses it. Do not mix attrs and
  dataclasses for the same layer.
- Use `@define` and validators/converters where they clarify invariants.
- Keep attrs classes out of code that assumes dataclass APIs.

## pydantic

- Use pydantic at boundaries: API payloads, configuration, environment,
  message queues.
- Prefer v2 APIs, strict mode, and explicit validators.
- Account for its runtime and serialization cost; do not use it for hot
  internal loops.
- Do not use pydantic models as ORM entities or as a substitute for a domain
  model with behavior.

## Enums and literals

- Use `Enum`, `StrEnum` (3.11+), `IntEnum`, or `Flag` for closed sets.
- Avoid bare string constants that travel across modules.
- Use `Literal` for small local unions where an enum would be overkill.
- Use `@enum.unique` when duplicate values would be a bug.

## Validation

- Validate at boundaries; keep internal constructors cheap.
- Fail with a specific exception, not `assert`.
- Normalize before validating when the format allows it.
- Do not validate the same invariant at every layer; own it once.

## Immutability and identity

- Use frozen dataclasses, tuples, and read-only mappings for values that
  should not change.
- Define `__eq__` and `__hash__` together.
- Do not key a dict by mutable state.
- Distinguish identity (`is`) from value equality (`==`).

## Serialization

- Use an explicit schema: JSON, dataclass fields, or pydantic.
- Do not pickle domain objects across process or trust boundaries; see
  `python-security`.
- Serialize datetimes as ISO 8601 with timezone. Serialize decimals as strings
  when precision matters.
- Version persisted formats and test round-trips.

## Slots and memory

- Use `slots=True`, `NamedTuple`, or `__slots__` only when memory or attribute
  safety is measured or required.
- Slots remove `__dict__` and can break weak references, dynamic attributes,
  and some serializers.
- See `python-memory` for a measured decision.

## Debuggability

- Keep `__repr__` useful and redacted; do not dump large payloads or secrets.
- Include identifying fields, not the entire graph.
- Avoid recursive representations that overflow on cycles.
