---
name: nix-flake
description: "Use when working in a repository that has flake.nix, or when adding project apps/checks: standard outputs, nix flake check, nix run .#<app> -- args, and pure evaluation."
---

# Nix flake projects

## One check

`nix flake check --no-write-lock-file` is the single verification command. Put
every check in `checks.<system>.*`; a check is a derivation that fails when the
test fails. Run it instead of ad-hoc `cargo test`, `pnpm test`, `pytest`, etc.
when the repo has a flake. CI runs the same command.

## Project tasks

Runnable project tasks are apps, not shell scripts:

```nix
apps.<system>.<task> = { type = "app"; program = "..."; };
```

Run them with `nix run .#<task> -- <args>`. Discover with `nix flake show`.
Examples: `nix run .#vm`, `nix run .#deploy`, `nix run .#host-local`.

## Layout

```text
flake.nix                 # wiring only: inputs, systems, output assembly
nix/
  apps/default.nix        # auto-discover apps/*/default.nix
  apps/<task>/default.nix # { type = "app"; program = "..."; }
  checks/default.nix      # auto-discover checks/*/default.nix
  checks/<name>/default.nix # { value = <derivation>; }
  packages/default.nix    # callPackage each package
  modules/                # NixOS modules, when the project has hosts
  devshell.nix            # devShells.<system>.default
lib/                      # reusable helpers
```

Infra repos use this shape instead:

```text
flake.nix
hosts/<name>/{default.nix,prod.nix,local.nix}
modules/
pkgs/
lib/
```

## `flake.nix`

Use `flake-utils.lib.eachSystem systems` when `flake-utils` is already an
input; otherwise use `nixpkgs.lib.genAttrs systems`. `systems` is explicit;
never `builtins.currentSystem`.

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (system:
      let pkgs = nixpkgs.legacyPackages.${system}; in {
        apps = import ./nix/apps { inherit pkgs; };
        checks = import ./nix/checks { inherit pkgs; };
        packages = import ./nix/packages { inherit pkgs; };
        devShells.default = import ./nix/devshell.nix { inherit pkgs; };
      });
}
```

## Auto-discovery

```nix
# nix/checks/default.nix
{ pkgs, ... }:
let
  names = builtins.attrNames
    (pkgs.lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.)));
in builtins.listToAttrs (map (name: {
  inherit name;
  value = (import ./${name} { inherit pkgs; }).value;
}) names)
```

```nix
# nix/checks/unit/default.nix
{ pkgs, ... }:
{
  value = pkgs.runCommand "check-unit" { } ''
    # run the test suite; fail the build on error
    touch $out
  '';
}
```

```nix
# nix/apps/default.nix
{ pkgs, ... }:
let
  names = builtins.attrNames
    (pkgs.lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.)));
in builtins.listToAttrs (map (name: {
  inherit name;
  value = import ./${name} { inherit pkgs; };
}) names)
```

```nix
# nix/apps/deploy/default.nix
{ pkgs, ... }:
let
  deploy = pkgs.writeShellApplication {
    name = "deploy";
    text = "exec ...";
  };
in {
  type = "app";
  program = pkgs.lib.getExe deploy;
}
```

`packages` and `devShells` stay explicit (`pkgs.callPackage`,
`pkgs.mkShell`); they do not need auto-discovery.

## Rules

- `nix run .#<app> -- <args>`; `--` separates app args.
- `nix flake check --no-write-lock-file`; update the lock explicitly with
  `nix flake lock` when inputs change.
- Never `--impure`; fix the expression (explicit systems, inputs, args).
- New file in a git flake: `git add -N <path>` before checking.
- Apps run from the flake root; relative paths resolve there.
