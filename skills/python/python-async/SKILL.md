---
name: python-async
description: "Use when writing or reviewing asyncio code: tasks, cancellation, timeouts, backpressure, and lifecycle."
---

# Python Async

`python-concurrency` covers threads, processes, and shared state; this covers
the asyncio execution model.

## Runtime

- One event loop per thread. Use `asyncio.run()` at the application boundary.
- Libraries expose `async def` and never call `asyncio.run()`.
- Use `asyncio.Runner` when one process needs repeated runs.
- Use `get_running_loop()` rather than the deprecated `get_event_loop()`.

## Structured concurrency

- Prefer `asyncio.TaskGroup` (3.11+) to bare `create_task`/`gather` for new
  code.
- `TaskGroup` cancels siblings on failure and raises an `ExceptionGroup`;
  handle the group at the boundary.
- Retain and await every task. `create_task` without a reference can be
  garbage-collected.
- `gather(return_exceptions=True)` needs explicit result handling.
- Do not detach tasks without an owner and a shutdown path.

## Cancellation

- Cancellation is cooperative. `CancelledError` inherits `BaseException`.
- Do not swallow `CancelledError`. Clean up in `finally`.
- Use `asyncio.shield` only for critical cleanup, and know that it does not
  stop the outer cancellation.
- Use `Task.cancelling`/`uncancel` deliberately for cleanup code.
- Do not assume a cancelled coroutine rolled anything back.

## Timeouts

- Bound every external call with `asyncio.timeout()` (3.11+) or
  `wait_for`.
- Distinguish a timeout from caller cancellation.
- Nested timeouts are fine; the innermost deadline wins.
- Do not wait unbounded on a queue, lock, or network call.

## Blocking work

- Never run blocking I/O, `time.sleep`, CPU work, or a blocking client in the
  loop.
- Use `asyncio.to_thread`/`run_in_executor` for blocking I/O.
- Use a process pool for CPU-bound work.
- Ensure a library has an async API before calling it from the loop.

## Backpressure

- Use bounded `asyncio.Queue(maxsize=...)`, semaphores, and connection limits.
- Do not create one task per request or item without a limit.
- Use producer/consumer with `Queue.join`/`task_done` when the queue owns
  completion.
- Apply timeouts to queue waits.

## Lifecycle

- Use `async with`, `async for`, `contextlib.asynccontextmanager`, and
  `AsyncExitStack`.
- Close clients, sessions, and async generators.
- Do not rely on `__del__`.
- Drain or cancel tasks on shutdown; `TaskGroup` makes this explicit.

## Synchronization

- Use `asyncio.Lock`, `Event`, `Condition`, and `Semaphore`, not threading
  primitives, inside the loop.
- `contextvars` propagate into tasks.
- Cross-thread calls go through `run_coroutine_threadsafe`.

## Debugging

- `PYTHONASYNCIODEBUG=1`, `loop.set_debug`, and slow-callback warnings.
- Inspect `asyncio.all_tasks()` when tasks leak.
- Log task exceptions; an unobserved task exception can vanish.
