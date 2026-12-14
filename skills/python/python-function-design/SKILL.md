---
name: python-function-design
description: Use when writing or reviewing Python functions to keep signatures honest, defaults safe, and dependencies explicit.
---

# Python Function Design

The language-agnostic `function-design` rules apply. This covers what Python
adds to them.

## Flag these

- A boolean parameter that selects between two behaviors.
- More than about three positional parameters; name a dataclass instead.
- A mutable default argument.
- `*args`/`**kwargs` that hide the real contract.
- A fallible body returning `None` or a sentinel instead of raising.
- An out-parameter (`list`, `dict`, `set`) that exists only to return data.
- Hidden I/O, clock, RNG, environment, filesystem, or network access in a
  function whose name promises none.
- `global`/`nonlocal`, shadowed builtins, and lambdas assigned to a name.
- A bare `except` or `assert` used for input validation.

## Prefer these

- Keyword-only arguments for options (`def f(x, *, verbose=False)`).
- `None` plus a local default for optional mutable state.
- A dataclass when many parameters travel together.
- `Iterable`, `Mapping`, `PathLike`, and callables rather than concrete types.
- `functools.partial` or `operator` instead of a trivial wrapper lambda.
- Returning a value rather than mutating an argument.
- Generators for streaming; concrete collections only when needed.

## Pure core, impure shell

- Pass in the clock, RNG, environment, and clients; return data, not side
  effects.
- Keep the core easy to test without monkeypatching.
- Keep the impure boundary thin and explicit.
- Do not hide a network call inside a function named like a formatter.

## Structure

- One level of abstraction per function.
- Extract a named helper when it names an idea; do not extract one-line
  forwarders.
- A function that only forwards to another is not a function; call the target.
- Keep error handling and validation at the layer that owns them.

## Async

- `async def` only when the function actually awaits.
- Do not call blocking code from an async function; use `asyncio.to_thread`
  or a process pool.
- Preserve cancellation; do not swallow `CancelledError`.

## Leave alone

- Trivial getters and setters.
- Short bodies with one clear step.
- A name, a seam, or a test the call site needs.
