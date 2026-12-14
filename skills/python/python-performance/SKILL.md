---
name: python-performance
description: Use to identify concrete Python performance opportunities without changing semantics.
---

# Python Performance

Search for concrete bottlenecks or avoidable overhead. Do not optimize
speculatively. Require a measured hotspot or a clear complexity/IO argument.
Preserve semantics and error paths.

## Algorithm and data structures

- `list` versus `set`/`dict` membership.
- `bisect`, `heapq`, `collections.deque`, `Counter`, `defaultdict`.
- Sorting once versus repeatedly.
- Unnecessary nested loops and repeated scans.
- Batching and early exit.
- Caching pure results with a bounded cache.

## Allocations and copies

- Repeated `list()`/`dict()` conversions.
- Slicing, `copy.deepcopy`, `dataclasses.asdict`.
- String concatenation in loops.
- Building a list that is only iterated once.
- Temporary objects in hot loops.

## Repeated work

- Regex compilation.
- Attribute lookups in hot loops.
- Recomputing invariants.
- Repeated I/O and N+1 queries.
- Uncached pure functions.
- Unbounded `functools.cache`; prefer `lru_cache(maxsize=...)`.

## Numeric and array work

- Replace Python loops with NumPy vectorization.
- Use appropriate dtypes and avoid copies.
- Use views, `out=`, and chunking where appropriate.
- Do not use `np.vectorize` as a speedup; it is a convenience wrapper.
- See `python-numerics`.

## I/O

- Batch, stream, and use connection pooling.
- Overlap independent work with threads, async, or processes where
  appropriate.
- Avoid serializing the same data twice.
- Measure the effect of compression and buffering.

## Memory-shaped performance

- `__slots__`, `dataclass(slots=True)`, `array`, `memoryview`, and generators.
- See `python-memory`.

## Micro-optimizations

- Local aliases, comprehensions, `str.join`, `sum`/`any`/`all`,
  `operator.itemgetter`, and `map`.
- Valid only with evidence. Do not trade readability for unmeasured wins.
- Do not assume a construct is faster because it is shorter.

## Do not

- Add a C/Rust extension, cache, or concurrency layer without a measurement
  and an operational plan for invalidation, limits, and failures.
- Disable GC, asserts, or type checks in production without evidence.
- Rewrite in another language before profiling.

## Report

Report only concrete candidates, expected benefit, tradeoffs, and the minimal
required change.
