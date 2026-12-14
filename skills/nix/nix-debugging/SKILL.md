---
name: nix-debugging
description: Use when diagnosing a Nix evaluation error, infinite recursion, missing attribute, build failure, or hash mismatch.
---

# Debugging

## Evaluate before building

- `nix eval .#path --json` and `nix flake check --no-build` first.
- Add `--show-trace`; read the trace bottom-up, the last frame is usually the
  cause.
- `nix-instantiate --eval --strict ./file.nix` for a pure file.

## Common evaluation errors

- Infinite recursion: trace the forced attribute. Usual causes are a `rec`
  self-reference, `final` vs `prev` in an overlay, an option default reading
  `config`, and an `mkIf` cycle.
- Missing attribute: check `optionalAttrs`/`//` precedence with
  `lib.attrByPath` or `builtins.hasAttr`.
- Type error: the `mkOption` message names the option; compare `default` with
  `example`.
- "value is a string while a set was expected": a path or derivation coerced
  where an attrset was required; use `builtins.typeOf`.

## Tracing

- `builtins.trace`, `lib.traceVal`, `lib.traceValSeq`; remove them after use.
- `nix repl`: `:lf .`, `:p expr`, `:b drv`, `:t expr`.
- `NIX_DEBUG=1`, `--debug`, `-vvv` for the evaluator.

## Build failures

- `nix build --no-link` then `nix log <drv>`.
- `nix shell <drv>` or `nix develop` to reproduce the environment.
- `nix derivation show <drv>` for the exact inputs and environment.
- Closure questions: `nix why-depends`, `nix path-info -rsh`,
  `nix store diff-closures`.

## Hashes and impurities

- Hash mismatch: set `lib.fakeHash`, build, copy the reported `got:` hash in
  SRI form.
- `--impure` only to diagnose `builtins.currentSystem`/`getEnv`; never commit
  it.
- A passing `nix eval` with a failing build is a build-input problem, not an
  evaluation problem.
