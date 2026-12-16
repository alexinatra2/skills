---
name: nix-flakes
description: "Use when creating, reviewing, or changing a Nix flake: inputs, follows, outputs, lockfile, channel choice, and repository layout."
---

# Flakes

## Layout

- `flake.nix`, `flake.lock`, `nixos/`, `packages/`, `lib/`, `checks/`,
  `scripts/`, `tests/`; kebab-case files and directories.
- Foreign-language code lives in `scripts/` and `tests/` as real files, never
  in a Nix string.
- A `default.nix` exists only as the import entry of a directory.

## Inputs

- One primary nixpkgs; every other input carries
  `nixpkgs.follows = "nixpkgs"`. Document any exception.
- Use `github:owner/repo` short URLs. Use `git+file://` for local inputs;
  never commit a `path:` input.
- Commit `flake.lock`. In a repository with `.tack`, the `tack` skill owns the
  inputs and lock; do not hand-edit them.
- Update one input at a time, then run `nix flake check`. Do not run a full
  `nix flake update` as a drive-by.

## Outputs

- `outputs = { self, nixpkgs, ... }@inputs:`; pass inputs to helpers rather
  than closing over them in several places.
- Set `system` explicitly. For several systems use `lib.genAttrs` over an
  explicit list, not `eachSystem`.
- Provide `packages.<system>.default`, `devShells.<system>.default`,
  `checks.<system>`, and `formatter.<system>`. Add `nixosModules.default` when
  the flake exports a host module.
- `packages` are buildable, `apps` are runnable, `checks` are run by
  `nix flake check`.
- Use `self` only for `outPath`/metadata. Fetch the repository's own source
  with `./.`.

## Channel choice

Unstable is the default. Choose stable when the thing must not move:

| Use case | Channel | Why |
|---|---|---|
| Host you actively work on | `nixos-unstable` | newer software and hardware; you rebuild often |
| Long-lived or shared server, appliance, CI runner | `nixos-YY.MM` | tested as a set, low churn, security backports |
| Artifact handed to someone else or archived | stable | the recipient should not chase a moving target |
| Standalone project flake | `nixpkgs-unstable` | the lockfile contains the blast radius |
| Library or module consumed by others | no pin | the consumer chooses the channel |
| Must run alongside a host | the host's channel | one nixpkgs, no version skew |

- NixOS names: `nixos-unstable`, `nixos-YY.MM` (newest stable). Plain
  packages: `nixpkgs-unstable`, `nixpkgs-YY.MM-darwin`.
- Resolve `YY.MM`, do not guess: list release branches with `git ls-remote
  --heads https://github.com/NixOS/nixpkgs 'refs/heads/nixos-*'`, drop
  `nixos-unstable`, take the highest. If the host or repository already pins a
  stable branch, match it. If offline or unsure, ask.
- One package needing the other channel is a second pinned input plus a narrow
  overlay, documented. Never swap the global nixpkgs.
- Do not migrate an existing pin as a side effect; note the mismatch and leave
  the choice to the owner.

## Rules

- No `builtins.currentSystem`, `builtins.getEnv`, `import <nixpkgs>`, or
  `--impure` in committed commands.
- `allowUnfreePredicate` per package, not global `allowUnfree`. Keep
  `nixpkgs.config` in the leaf consumer, not in a library flake.
- `nixConfig` carries substituters and public keys only, never secrets.
- A flake description is one line and names what the flake produces.
- `nix flake check --all-systems` passes before merge; `nix flake show` must
  not fail.
