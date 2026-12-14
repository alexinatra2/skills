---
name: python-concurrency
description: Use to audit Python concurrency for correctness, contention, GIL effects, and parallelization opportunities.
---

# Python Concurrency

`python-async` covers asyncio specifically; this covers threads, processes,
shared state, and the GIL.

## Search targets

- Threads, thread pools, process pools, locks, queues, and shared mutable
  globals.
- `concurrent.futures`, `threading`, `multiprocessing`, and worker libraries.
- Async code mixed with blocking calls.

## Choose the model

- I/O-bound with a few tasks: threads.
- Many I/O-bound tasks: asyncio.
- CPU-bound Python: processes (`ProcessPoolExecutor`, `multiprocessing`) or
  native code that releases the GIL.
- CPU-bound array/numeric work: vectorized native libraries before process
  pools.
- Free-threaded CPython only if the project supports it and its extensions
  are compatible.

Do not add concurrency when its overhead and complexity outweigh the benefit.

## GIL and free-threading

- The GIL does not make compound operations atomic. `x += 1`, check-then-act,
  and multi-step invariants need a lock.
- Individual `list.append` and dict operations are not a portable
  synchronization contract.
- Free-threaded CPython (3.13+ builds, officially supported from 3.14) still
  requires locks for shared mutable state.
- Measure free-threaded performance and verify extension compatibility before
  adopting it.

## Evaluate

- Races, lost updates, check-then-act, and unsynchronized lazy initialization.
- Lock scope and order; deadlocks, livelocks, starvation.
- Queue bounds and backpressure.
- Worker crashes, cancellation, and exception propagation.
- Shared mutable globals, caches, and registries.
- Task granularity and batch size.
- Parallelizable independent work.
- `contextvars` propagation and thread-local state.

## Threads

- Keep critical sections small.
- Prefer immutable data, message passing, or per-worker state to shared
  memory.
- Use `queue.Queue`, `threading.Event`, `Condition`, and `Semaphore`
  deliberately, not sleeps.
- Daemon threads are killed abruptly; join with timeouts.
- A worker exception does not reach the caller unless you propagate it.
- Do not share a mutable cursor, file handle, or client across threads
  without a contract.

## Processes

- Guard the entry point with `if __name__ == "__main__":`.
- Use the `spawn` start method on macOS/Windows; know the project's default.
- Ensure arguments and results are picklable.
- Account for startup cost and copy-on-write behavior.
- Use `shared_memory` or a manager only when sharing is necessary.
- Propagate worker exceptions; a crashed worker can hang the pool.

## Report

Report only concrete candidates, expected benefit, correctness risks,
tradeoffs, and the minimal required change.
