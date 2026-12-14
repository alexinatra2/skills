---
name: python-testing
description: Use when writing, reviewing, or pruning Python tests, including deciding what not to test.
---

# Python Testing

A test earns its place only if it catches a regression someone could plausibly
introduce, or documents a decision the code does not make obvious. Coverage is
not a goal. This mirrors the Rust `testing` skill.

## Do not add

- Tests of trivial code: getters, setters, constructors that assign fields,
  plain enum matching.
- Tests of the standard library, a dependency, or the interpreter.
- A second test exercising the same path as an existing one.
- Tests kept "for coverage" that cannot fail.
- Inventory tests that restate the manifest: every option, export, or config
  key listed — they pass by construction and break on every refactor.
- Snapshot-only tests for functional behavior.
- Tests that only pin internal call order or private state.

Delete such tests on sight. Test code is code: it is read, maintained, and run.

## Do add

- One test per branch, error path, and boundary that the types do not already
  make impossible.
- A test for every bug fixed — write it first and keep it.
- Property tests (`hypothesis`) for parsers, encoders, round-trips, and input
  spaces too large to enumerate.
- One integration test that calls the public API the way a user does.
- A CLI test through the real entry point when the CLI is the product.
- Async and concurrency tests with deterministic fakes, not sleeps.

## pytest

- Use plain `assert`; pytest rewrites it for useful output.
- Use `pytest.raises(..., match=...)` for expected errors.
- Use `pytest.mark.parametrize` for cases; name the behavior, not the function.
- Use fixtures for setup and `yield` fixtures for cleanup.
- Use `tmp_path`, `monkeypatch`, `capsys`, and `caplog` before custom helpers.
- Keep `conftest.py` small; avoid `autouse` unless the setup is universal.
- Keep tests independent and parallel-safe. Do not depend on execution order.
- Use `unittest` only for legacy code or stdlib compatibility.

## Mocking

- Fake at boundaries: HTTP, clock, RNG, filesystem, subprocess.
- Inject dependencies instead of patching internals.
- Do not mock what you do not own; wrap it in an adapter you own.
- Use `monkeypatch` for environment variables and module attributes.
- Use `autospec`/`create_autospec` when a mock is unavoidable.
- Assert behavior and output, not call order.

## Determinism

- No sleeps, wall clock, unseeded randomness, real network, or `dict` ordering
  assumptions.
- Inject `datetime`; use `random.Random(seed)` and
  `numpy.random.default_rng(seed)`.
- Fix timezones to UTC in tests.
- Freeze time only when injection is impractical.
- Reset global caches, registries, and logging handlers between tests.

## Coverage

- Use branch coverage if the project has a gate.
- Do not chase 100%; exclude `TYPE_CHECKING`, `__main__`, and
  `NotImplemented` branches.
- Treat an uncovered error path as a question, not automatically a failure.

## Hypothesis

- Use strategies for real input shapes, not just random strings.
- Add `@example` cases for known regressions.
- Use `assume` sparingly; it can hide invalid generators.
- Keep stateful tests deterministic and bounded.

## CI

- Run on every supported Python version.
- Fail on warnings (`filterwarnings = error`).
- Mark slow/integration tests and keep the default suite fast.
- Run `pytest -q` with `--strict-markers` and `--strict-config`.
