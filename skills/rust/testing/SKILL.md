---
name: testing
description: Use when writing, reviewing, or pruning Rust tests, including deciding what not to test.
---

# Testing

A test earns its place only if it catches a regression someone could plausibly introduce, or documents a decision the code does not make obvious. Coverage is not a goal.

## Do not add

- tests of trivial code: getters, setters, `Deref`, `From` impls, constructors that assign fields, plain enum matching
- tests that restate the implementation or assert a constant against itself
- tests of std, a dependency, or the compiler
- a second test exercising the same path as an existing one
- tests kept "for coverage" that cannot fail
- inventory tests that restate the manifest: every option, file, export, skill or config key listed, module directories discovered — they pass by construction and break on every refactor
- tests that only pin backwards compatibility (serialized formats, public signatures, migration paths) while the repository has no external users
- a test helper module larger than the code it tests

Delete such tests on sight. Test code is code: it is read, maintained, compiled, and run.

## Do add

- one test per branch, error path, and boundary that the types do not already make impossible
- a test for every bug fixed — write it first and keep it
- property tests (`proptest`) for parsers, encoders, and anything with an input space too large to enumerate
- snapshot tests (`insta`) for large rendered output, where the readable diff is the point
- compile-fail tests (`trybuild`) for invariants the type system must reject, including proc-macro errors
- one integration test that calls the public API the way a user does

## Shape

- Unit tests in `#[cfg(test)] mod tests` next to the code; integration tests in `tests/`.
- Assert on behavior and output, not call order or internal state.
- One behavior per test, named after the behavior rather than the function.
- No sleeps, no wall clock, no unseeded randomness, no network, no `HashMap` ordering assumptions.
- Invert dependencies behind traits instead of mocking; a mock is the last resort.
- Share setup through a small helper, not a test framework.

## Check

Run `nextest`. Re-read the diff before finishing: every added test should be one you would keep if you had to maintain it.
