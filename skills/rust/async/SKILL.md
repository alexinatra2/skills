---
name: async
description: "Use when writing or reviewing Rust async code: runtime, cancellation, timeouts, backpressure, and task lifecycle."
---

# Async

`concurrency` covers locking and parallelism; this covers the async execution model.

## Runtime

- One runtime per process. Default to `tokio`; never start a second runtime inside one.
- `#[tokio::main]` at the binary boundary. Libraries expose `async fn` and never start a runtime.
- Never block the executor: `std::thread::sleep`, sync IO, blocking HTTP clients, and CPU work go in `spawn_blocking` or `rayon`.

## Cancellation

Every `.await` is a drop point. A future cancelled by `select!`, a timeout, or a dropped `JoinHandle` stops where it was.

- Make operations cancel-safe: mutate shared state only where a partial result is valid, or do the work on a task that owns the state.
- `select!` polls branches in random order unless marked `biased;`. Loop when a branch must win.
- Do not assume a dropped future rolled anything back.

## Time and failure

- Wrap every external call in `tokio::time::timeout`. Never wait unbounded.
- `JoinHandle` yields `Result`; a panicking task does not kill the process, so propagate or log it.
- Bound retries and add jitter; a retry loop without backoff amplifies outages.

## Structure

- Prefer `JoinSet` and scoped ownership to detached `spawn`. Shutdown then means drop and await.
- `spawn` requires `Send + 'static`. Never hold a non-`Send` guard across `.await` — a `std::sync::MutexGuard` included.
- Apply backpressure with bounded channels, a `Semaphore`, or an explicit queue; never spawn one task per request without a limit.
- `Drop` cannot `.await`. Provide `shutdown().await` and a drain phase.

## Traits

- `async fn` in traits is stable but not dyn-compatible. Use it with static dispatch; add `async-trait` only where `dyn` is required.
- Async recursion needs boxing (`Box::pin`).
