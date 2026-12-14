---
name: python-memory
description: Use to audit Python memory use, object overhead, leaks, and streaming alternatives.
---

# Python Memory

Search for large containers, per-object overhead, unbounded caches, global
registries, copies, and data read entirely into memory.

## Measure

- Distinguish shallow (`sys.getsizeof`) from deep (`pympler.asizeof`,
  `tracemalloc`) sizes.
- Measure process RSS as well as Python allocations.
- Use `tracemalloc` snapshots, `memray`, `objgraph`, and `gc` diagnostics
  before changing representation.
- Verify the fix with a measurement.

## Object overhead

- `__slots__`, `dataclass(slots=True)`, `NamedTuple`.
- `array.array`, `bytes`/`bytearray`/`memoryview`, and NumPy dtypes.
- Weigh flexibility, weak-reference support, and dynamic attributes.
- Small objects dominate: a dict per record is expensive.

## Copies

- Slicing, `list()`/`dict()` conversions, `copy.deepcopy`,
  `dataclasses.asdict`.
- DataFrame/NumPy views versus copies.
- String concatenation and repeated JSON round-trips.
- Know when a library returns a view.

## Streaming

- Replace large temporary lists with generators/iterators.
- Process files, JSON, and query results in chunks.
- Use streaming parsers when a whole document does not fit.
- Keep chunk sizes measurable.

## Caches and leaks

- Bound caches: `functools.lru_cache(maxsize=...)`, explicit eviction, or
  `weakref.WeakValueDictionary`.
- `functools.cache` is unbounded.
- An `lru_cache` on a method retains `self`.
- Look for global caches, listeners, closures, reference cycles, `__del__`,
  exception tracebacks, thread locals, unclosed files/sockets, pending tasks,
  and logging handlers.
- Use `weakref` for observers and caches that should not own their keys.

## Tradeoffs

- Do not trade a large readability or API cost for an unmeasured saving.
- Do not disable the GC without evidence and a rollback plan.
- Compression saves memory but costs CPU; measure both.

## Report

Report the current footprint/site, the alternative, expected effect,
tradeoffs, and the measurement.
