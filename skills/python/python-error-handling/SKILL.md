---
name: python-error-handling
description: Use to audit Python error handling for correctness, context, propagation, and recoverability.
---

# Python Error Handling

Search for bare `except:`, `except Exception`, swallowed exceptions, `pass`,
`return None` on failure, log-and-continue, `raise` without `from`, and cleanup
that only happens on the happy path.

## Catch scope

- Catch the narrowest exception that can occur.
- Catch `Exception` only at a top-level boundary that reports and exits.
- Never catch `BaseException` except to re-raise; it includes
  `KeyboardInterrupt` and `SystemExit`.
- Do not use exceptions for normal control flow when a simple check is
  clearer, and do not use a check when EAFP is simpler.

## Propagation

- Preserve context: `raise NewError(...) from exc`.
- Use bare `raise` to re-raise; `raise exc` loses the original traceback.
- Do not log and re-raise at every layer. Log once at the boundary.
- Do not wrap an exception if the caller needs the original type; add context
  at the boundary instead.

## Custom exceptions

- Design a small hierarchy per library or application.
- Subclass `Exception`, carry useful attributes, and document the failure
  contract.
- Do not create an exception for every message.
- Do not expose implementation exceptions that callers cannot handle.
- Keep the hierarchy stable; changing a base class is an API change.

## Cleanup

- Use `try/except/else/finally` deliberately: `else` for code that runs only
  on success, `finally` for cleanup.
- Prefer `with` and `contextlib` helpers to manual `finally`.
- Use `contextlib.suppress` only for expected errors; it hides everything
  else.
- Do not leave files, sockets, locks, or tasks open on the error path.

## Exception groups

- Use `ExceptionGroup` and `except*` (3.11+) for multiple independent
  failures.
- `asyncio.TaskGroup` raises an exception group; handle it at the boundary.
- Do not flatten a group and lose which operation failed.

## Logging

- Log once at the boundary with `logger.exception` or
  `logger.error(..., exc_info=True)`.
- Include context: operation, identifiers, and retry state. Do not log
  secrets.
- Set `stacklevel` for warnings so the caller's line is reported.
- Do not use `print` for diagnostics in libraries.

## Retries

- Retry only transient, idempotent failures.
- Bound attempts, use backoff with jitter, and set a timeout.
- Do not retry validation, auth, or not-found errors.
- Make the retry policy explicit and test it.

## Warnings and asserts

- Use `warnings.warn` for deprecations and recoverable API misuse.
- `assert` is not validation; it disappears under `-O`. Use explicit checks
  and raise.
- Do not use warnings for errors the caller must handle.

## CLIs

- Catch at the entry point, print a useful message to stderr, and return a
  nonzero exit code.
- Do not call `sys.exit` from library code.
- Distinguish usage errors, expected failures, and unexpected crashes.
