---
name: nix-modules
description: "Use when writing or reviewing a NixOS module: options, mkIf/mkMerge, host wiring, systemd units, tmpfiles, and module composition."
---

# NixOS Modules

Home-manager is out of scope for this skill.

## Module shape

- `{ config, lib, pkgs, ... }:`; declare `options` and `config` separately.
- `mkEnableOption`, `mkOption`, `mkPackageOption`, and `types.*`; always a
  `description`; add `example` where it helps.
- `mkIf cfg.enable { ... }` for conditional configuration; `mkMerge` for
  several conditional blocks.
- `mkDefault`/`mkForce` sparingly; `mkBefore`/`mkAfter` only for ordering.
- `imports` for structure. `specialArgs` for values every module needs;
  `_module.args` for per-evaluation values.
- Rename with `mkRenamedOptionModule`/`mkAliasOptionModule`; deprecate before
  deleting.
- `assertions`/`warnings` for invariants.

## Host wiring

- `nixosSystem { system; modules; specialArgs; }`, with
  `nixpkgs.hostPlatform`. Set `system.stateVersion` once and never bump it.
- Prefer `services.*`; use `systemd.services` only when no service exists.
- `systemd.tmpfiles.rules` for state directories; `environment.etc` for config
  files.
- A `script`/`preStart` longer than a couple of lines is a file read with
  `builtins.readFile`, not an inline string.
- `environment.systemPackages`, `users.users`, and `networking.firewall` for
  the obvious cases.
- No secrets in `environment.etc` or `systemPackages`; see `nix-secrets`.
- `nixos-rebuild switch --flake .#host`; use `--build-host`/`--target-host` for
  remote builds.
- Test module behavior with `nixosTest`; see `nix-testing`.

## When an option is justified

An option is a public seam, not a place to park a value.

- Declare one when a second module, a host, or a documented caller sets it, or
  when `mkIf`/`mkMerge` composition needs it.
- One setter and one reader is a `let` binding. An option that nothing reads is
  dead and should be removed.
- Prefer defining state directly (`services.foo.enable = true`,
  `environment.systemPackages = [ ... ]`) over wrapping every value in
  `mkOption`.
- The right amount of modularity varies by project: a flat host config stays
  flat; an exported module gets only the options its consumers actually use.
  Follow the repository's existing level, and do not grow an option tree just
  because one already exists.
- Justify an option in its `description` by who may set it, not by restating
  its type.
