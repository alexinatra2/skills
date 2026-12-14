---
name: nix-devenv
description: Use when writing or reviewing a devShell, mkShell, shellHook, or direnv setup.
---

# DevShells

## Shape

- `pkgs.mkShell { packages = [ ... ]; }`; `inputsFrom` for derivation
  dependencies.
- `mkShellNoCC` only when no compiler is needed.
- `devShells.<system>.default` is the main shell; named shells for separate
  tasks.
- Pin every tool in `packages`. Do not rely on the host PATH or on
  `nix-shell -p`.
- Include `nixfmt`, `statix`, `deadnix`, and `nixd`; see `nix-tooling`.

## shellHook

- Minimal, idempotent, non-interactive, no network, no banner.
- If it grows past a few lines, put it in `scripts/shell.sh` and use
  `source ${./scripts/shell.sh}`.
- Do not install tools imperatively or mutate `PATH` by hand.
- Avoid `LD_LIBRARY_PATH` and `LOCALE_ARCHIVE` unless the tool requires them;
  prefer wrappers.

## Workflow

- `nix develop` for the default shell; `nix develop .#name` for another.
- `nix develop -c <cmd>` in scripts and CI.
- direnv: `.envrc` is `use flake`; use `nix-direnv` for caching. Commit
  `.envrc` and ignore `.direnv`.
- Do not introduce `devenv` or `flox` unless the repository already uses them.
- `nix-shell` only for a legacy non-flake repository.
