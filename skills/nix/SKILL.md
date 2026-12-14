---
name: nix
description: Use for Nix flakes, packaging, NixOS modules, devShells, checks, and Nix language work. Delegate to the relevant nix-* sub-skill.
---

# Nix

Target the repository's pinned nixpkgs and existing structure. The baseline
below is the default; a repository that already does otherwise keeps its
conventions, and a channel migration is never a side effect of another task.

- Plain flakes with explicit systems. No flake-utils or flake-parts.
- One primary nixpkgs; every other input follows it.
- Unstable by default: `nixos-unstable` for hosts, `nixpkgs-unstable` for
  projects. Stable for long-lived or shared servers, appliances, CI runners,
  hand-off artifacts, and consumers pinned to stable. Libraries and modules
  take `pkgs`/`lib` from the caller instead of pinning.
- Long strings live in files: import shell, Python, Lua and config with
  `builtins.readFile` or `pkgs.formats.*`, so the language server and formatter
  still see them.
- nixfmt-rfc-style, statix, deadnix, and `nix flake check` are mandatory.
- An option is a seam, not a variable: one setter and one reader is a `let`.

Use the most specific applicable sub-skill.

## Sub-skills

- `nix-flakes`: Create and review flakes: inputs, follows, outputs, lockfile, channel choice, and repo layout.
- `nix-language`: Write Nix attrsets, functions, strings, and `lib` usage; keep foreign-language code in files.
- `nix-packaging`: Write derivations, `callPackage` packages, fetchers, install phases, wrappers, and `meta`.
- `nix-overlays`: Write overlays and overrides with `final`/`prev`, composition, and no infinite recursion.
- `nix-modules`: Write NixOS modules: options, `mkIf`/`mkMerge`, hosts, systemd, tmpfiles.
- `nix-devenv`: Write `mkShell` devShells, `shellHook`s, and direnv wiring.
- `nix-testing`: Add flake checks, eval tests, `runCommand` tests, and NixOS VM tests.
- `nix-tooling`: Set up nixfmt-rfc-style, statix, deadnix, pre-commit, CI, and the editor.
- `nix-debugging`: Diagnose infinite recursion, evaluation and build failures, and hash mismatches.
- `nix-secrets`: Wire sops-nix or agenix into a NixOS host without putting secrets in the store.

For `.tack` input pinning use the `tack` skill. For local Nginx domains use
`local-dev-domains`. For a review request use `audit`.

If no sub-skill applies, handle the Nix task directly using normal repository
context and established project conventions.
