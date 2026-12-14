---
name: nix-overlays
description: Use when writing or reviewing an overlay, a package override, or an overlay composition.
---

# Overlays

An overlay is a function of the final package set and the previous one. Keep it
small, scoped, and free of cycles.

## Shape

- `final: prev:`; read the base package from `prev`.
- Use `final` only when the override must see other overlays' results.
- One overlay per concern. Compose with `lib.composeManyExtensions` or a list;
  do not merge unrelated changes into one function.
- Namespace private packages; do not shadow unrelated attributes.
- Never `import <nixpkgs>` inside an overlay, and never capture an outer `pkgs`.

## Cycles and scope

- Infinite recursion means `final.foo` reached itself: use `prev.foo`.
- `overrideAttrs` for a local tweak; an overlay for a global replacement.
- `pkgs.extend` for a local scope; `nixpkgs.overlays` for a host-wide change.
- Overlay order matters. Append unless there is a reason to prepend, and say
  why.
- `allowUnfreePredicate` belongs in the consumer's nixpkgs config, not in the
  overlay.

## Verify

- Evaluate the overlay against the pinned nixpkgs, not the host's.
- A `checks` entry that builds the affected package is better than a manual
  `--impure` command.
- `nix eval` the attribute first, then build the package. Follow
  `nix-debugging` when the trace points at a cycle.
