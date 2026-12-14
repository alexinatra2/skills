---
name: nix-packaging
description: Use when writing or reviewing a Nix derivation, callPackage package, fetcher, install phase, wrapper, or package metadata.
---

# Packaging

## Shape

- `callPackage ./pkg.nix { }`; dependencies are function arguments, not
  `pkgs.foo` inside the package.
- Use `stdenv.mkDerivation` with `pname`, `version`, `src`, an SRI `hash`,
  `nativeBuildInputs`, `buildInputs`, and `meta`.
- Local repositories keep `packages/<name>.nix` and `callPackage`. The
  `pkgs/by-name` layout is for nixpkgs contributions.
- Set `strictDeps = true`. Keep `doCheck` on unless tests need the network.

## Sources and hashes

- Use `fetchFromGitHub`, `fetchurl`, or `fetchgit`; never
  `builtins.fetchTarball` inside a build.
- Start with `lib.fakeHash`, build, then copy the reported hash in SRI form.
  `nix hash file`/`nix hash path` when a fetcher is not involved.
- `fetchpatch` for upstream patches; `substituteInPlace --replace-fail` for a
  precise source edit.

## Build and install

- `installPhase` with `install -Dm755` / `-Dm644` into `$out/bin`, `$out/share`,
  or `$out/lib`.
- `dontBuild`/`dontInstall` for data-only derivations; `postInstall` for extras.
- No network in the build, no absolute host paths, no writing outside `$out`.

## Scripts and wrappers

- `writeShellApplication` for scripts (shellcheck plus `runtimeInputs`), with
  `text = builtins.readFile ./scripts/foo.sh`.
- `runCommand`/`writeText` for generated files; `symlinkJoin` to combine
  outputs.
- `makeWrapper`/`wrapProgram` for runtime paths; `autoPatchelfHook` for
  prebuilt binaries.
- Keep foreign-language sources in files; see `nix-language`.

## Overrides and metadata

- `overrideAttrs`/`override` for a local change; an overlay for a global one
  (see `nix-overlays`).
- `meta`: description, homepage, license, maintainers, mainProgram, platforms.
  Use `lib.licenses` and `lib.platforms` exactly.
- `passthru.tests` and `passthru.updateScript` when they exist.
- No `nix-env`; no installing into a profile as part of a build.
- When the build fails, follow `nix-debugging` before editing the derivation.
