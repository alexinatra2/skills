---
name: nix-tooling
description: Use when setting up or auditing Nix formatting, linting, pre-commit, CI, or editor support.
---

# Tooling

## Mandatory

All four pass before commit:

- `nixfmt-rfc-style` (or `pkgs.nixfmt` when the alias is gone) as the only
  formatter.
- `statix check`.
- `deadnix --fail`.
- `nix flake check`.

## Flake wiring

- `formatter.<system> = pkgs.nixfmt-rfc-style;` so `nix fmt` is the single
  entry point.
- Never add alejandra or nixpkgs-fmt alongside nixfmt in the same repository.
- Put `nixfmt`, `statix`, `deadnix`, and `nixd` in the devShell.

## Fixing findings

- `statix fix` and `deadnix --edit` are reviewed changes, not blind commits.
- Suppress a rule only with a reason: `# noqa: <rule>` or a scoped config.
- Lint findings are not optional; resolve them or document the exception.

## CI

- `nix flake check --all-systems --keep-going` is the gate.
- Cache with Cachix or attic; do not rebuild the world every run.
- CI uses the same pinned nixpkgs as the repository, not the runner's.

## Pre-commit and editor

- `pre-commit-hooks.nix` with nixfmt, statix, and deadnix is a convenience;
  `checks` remain authoritative.
- `nixd` when the repository has modules (option completion); `nil` otherwise.
  Either way it comes from the devShell.

## nixpkgs work

- `nixpkgs-review` and `nixpkgs-hammering` for nixpkgs pull requests.
- `nix-instantiate --parse` for syntax; `nix eval --raw` for a value.
- `shellcheck` runs automatically inside `writeShellApplication`.
