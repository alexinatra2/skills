---
name: safety-critical
description: Use when code must not fail at runtime — data-destroying paths, irreversible operations, long-running services, recovery logic, or any request for failure-mode review. Applies JPL's Power of 10 as a checklist, translated per language.
---

# Safety-critical code

JPL's Power of 10 (Holzmann, 2006) is a review checklist for code that cannot be
debugged in the field. The rules were written for C: keep the intent, drop the C.

## Ask first

- **What happens when this panics, throws, or runs out of memory here?** If the
  answer is "corrupt", "half-written", or "retry forever", it is in scope.
- **Who is watching?** No operator and no second attempt means every assumption
  is checked in code, not in a runbook.

## Rules that transfer

- **Bounded work.** Every loop, recursion, retry, and queue drain has a bound
  visible at the call site. Unbounded retry with backoff is a hang with extra
  steps.
- **Bound the input before the loop.** Length, count, and depth are validated at
  the trust boundary, not inside the worker that is now stuck.
- **No allocation on the recovery path.** Error handling must not need memory it
  may not get: preallocate, use fixed-size log sinks, no formatting in a catch
  path. See `rust/allocation-audit`.
- **Small functions, smallest scope.** A body that fits on a screen and a value
  declared where it is used are both easier to bound. See `function-design`.
- **Assert invariants; do not test them.** `debug_assert!`, `assert!`,
  contracts, and type invariants encode what the code assumes. Tests check
  behavior; assertions catch the assumption nobody wrote down.
- **Every fallible call is handled or explicitly ignored.** No `unwrap` on I/O,
  FFI, or user input; no bare `catch {}`; no discarded `Result`.
- **Warnings are errors in CI**, so today's clean build is still clean
  tomorrow. See `rust/rust-config`.

## Where the C rules become something else

- **No goto, no recursion** → recursion is fine; recursion depth from untrusted
  input is not. Bound it or make the stack explicit.
- **No allocation after init** → no allocation while holding a lock, none in a
  signal handler, and do not render a full error page when memory is gone.
- **Two assertions per function** → one real invariant beats two decorative
  asserts; never add noise to satisfy a count.
- **One level of indirection** → applies to `unsafe` and FFI only: one live
  `&mut` across an opaque call, no aliasing across threads. See
  `rust/unsafe-audit`.
- **No clever preprocessor** → macros are the preprocessor. Nothing that hides
  control flow, retries, or locking. See `rust/macro-selection`.
- **Fixed loop bounds** → `for` over a collection is already bounded; the `while`
  whose condition an external actor controls is the one to fix.

## Per language

- **Rust:** `#[must_use]` on anything fallible, no panics in `Drop`, bounded
  channels, a timeout on every await, `debug_assert!` for invariants. See
  `rust/error-handling`, `rust/concurrency`, `rust/testing`, `rust/unsafe-audit`.
- **Nix:** evaluation is total, so the failure mode is a silently wrong config,
  not a crash. Use `assert`, `lib.assertMsg`, pinned inputs, and never swallow
  errors with `builtins.tryEval`. See `nix`.
- **TypeScript / Vue:** unhandled promise rejections, an error boundary per
  route, exhaustive switches on state unions, no `any` at a trust boundary, and
  no hydration on top of a failed render. See `vue`.

## Flag these

- A retry, loop, or recursion with no visible bound.
- A panic, `unwrap`, `expect`, non-exhaustive match, or ignored result on a
  request, recovery, or shutdown path.
- Error handling that allocates, logs without bound, or writes partial state.
- An invariant that lives only in a comment, a runbook, or a reviewer's head.
- A catch-all that turns a specific failure into "something went wrong".
- Recovery code no test ever exercises.

## Leave alone

- Prototypes, one-off scripts, and throwaway analysis: the checklist costs more
  than the failure.
- Test code: panics and unbounded loops are the point there.
- Failures whose blast radius is one request and one log line.
