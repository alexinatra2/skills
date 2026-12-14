---
name: python
description: Use for Python analysis, implementation, review, debugging, and design guidance. Delegate specialized tasks to the relevant Python sub-skill.
---

# Python

Target the project's `requires-python` and existing tooling. Do not use syntax
or stdlib APIs newer than the project supports, and do not replace its
framework, formatter, linter, type checker, or test runner as a side effect.
For new code, prefer the standard library, explicit types at trust boundaries,
and the style the surrounding modules already use.

Use the most specific applicable sub-skill.

## Sub-skills

- `python-idioms`: Write and review idiomatic Python: truthiness, iteration, comprehensions, context managers, mutability, and standard-library use.
- `python-typing`: Annotate Python and configure static type checking with ty, Pyright, or mypy.
- `python-data-modeling`: Choose dataclasses, attrs, pydantic, enums, NamedTuple, validation, and serialization.
- `python-api-design`: Design public APIs, signatures, deprecation, and compatibility.
- `python-function-design`: Keep function signatures honest, defaults safe, and dependencies explicit.
- `python-module-design`: Decide package and module boundaries, layouts, imports, and exports.
- `python-error-handling`: Handle exceptions, chaining, custom hierarchies, retries, and cleanup.
- `python-testing`: Write warranted pytest and Hypothesis tests, and prune the rest.
- `python-tooling`: Set up uv, Ruff, type checking, pytest, pre-commit, and CI.
- `python-dependencies`: Add, audit, and upgrade Python dependencies and package metadata.
- `python-documentation`: Write docstrings, API docs, doctests, and migration notes.
- `python-concurrency`: Audit threads, processes, the GIL, shared state, and parallel work.
- `python-async`: Write asyncio tasks, cancellation, timeouts, backpressure, and lifecycle.
- `python-performance`: Identify concrete performance opportunities without changing semantics.
- `python-profiling`: Measure and profile Python with cProfile, py-spy, pyperf, and memory tools.
- `python-memory`: Audit object overhead, copies, caches, leaks, and streaming alternatives.
- `python-security`: Audit deserialization, injection, paths, secrets, and dependency risk.
- `python-metaprogramming`: Write decorators, context managers, descriptors, and metaclasses carefully.
- `python-native-code`: Review ctypes, cffi, C extensions, buffer protocol, and FFI boundaries.
- `python-numerics`: Handle floats, Decimal, fixed-point, NumPy, and numerical reproducibility.
- `python-io`: Read files, handle encodings, run subprocesses, and perform network I/O.

If no sub-skill applies, handle the Python task directly using normal repository
context and established project conventions.
