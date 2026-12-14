---
name: function-design
description: Use when writing or reviewing functions to keep signatures honest, bodies at one level of abstraction, and state and randomness passed in.
---

# Function design

A function is a promise: its name and signature say what it needs and what it
does, and its body keeps that promise. Every rule below serves that.

## Design rules

- **The signature is the contract.** It names what goes in and what comes out,
  including I/O, allocation, randomness, and configuration. A body that hides
  any of those is dishonest, however short it is.
- **One level of abstraction.** Every line of the body sits at the same level; a
  line that summarizes other lines is a function that has not been named yet.
- **Comment becomes a name.** A comment saying what the next block does is that
  block's function name. Keep comments for why.
- **Pass state and randomness in.** Take a seed, clock, RNG, client, or buffer as
  an argument rather than reaching for a global. Keep the impure shell at the
  edge and the core pure.
- **Make invalid states unrepresentable.** Move invariants into types, newtypes,
  and enums instead of re-validating them in every caller.
- **Reuse is the weakest reason to extract.** Extract for a name, a seam, or a
  test; DRY alone is not worth a function.

## Flag these

- A signature that lies: no return value for fallible work, a name that says
  `get` when it writes, hidden locking or allocation.
- A body holding several steps that each need their own sentence of explanation.
- Globals read inside: clock, RNG, environment, logger, connection.
- A comment that paraphrases the next few lines.
- The same validation repeated at every call site.
- A one-line helper used once, or a chain the reader must hop through to see one
  operation.

## Leave alone

- Short bodies with one clear step.
- Bricks that carry a name, a seam, or a test the call site needs.
- Comments that explain why, or point at a non-obvious constraint.
- Side effects that are visible in the signature and are the function's purpose.
