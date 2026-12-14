---
name: nix-testing
description: Use when adding or reviewing flake checks, evaluation tests, runCommand tests, or NixOS VM tests.
---

# Testing

## The gate

- `checks.<system>` is the gate; `nix flake check --all-systems --keep-going`
  runs it.
- A package's own tests belong in `passthru.tests`; a module's belong in
  `nixosTests`.
- `nix flake check --no-build` isolates evaluation from building.
- Run one check with `nix build .#checks.<system>.<name>`.

## Evaluation tests

- `lib.runTests` for pure functions.
- `assert` through `nix eval` for a single invariant.
- `builtins.tryEval` for an expected evaluation error.
- Do not test trivial option declarations; test defaults, `mkIf`, and
  interactions.

## Build tests

- `runCommand`/`writeText` plus `diff` or `grep` to assert output contents.
- `pkgs.testers.testEqualContents` and `testEqualDerivation` where they fit.

## NixOS VM tests

- `pkgs.nixosTest { name; nodes; testScript; }`.
- Use `machine.succeed`/`machine.fail`, `wait_for_unit`, `wait_for_file`,
  `wait_for_open_port`, and `start_all`.
- Put a long `testScript` in `tests/<name>.py` and
  `testScript = builtins.readFile ./tests/<name>.py;`, so the Python LSP and
  formatter work on it.
- Test the failure path as well as the happy path.

## Discipline

- Test behavior and wiring, not nixpkgs itself.
- Keep tests fast and offline. A test that needs the network is not a check.
- A flaky test is fixed or removed, not retried.
