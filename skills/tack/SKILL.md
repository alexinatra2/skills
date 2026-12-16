---
name: tack
description: Use when a Nix repository pins flake inputs with tack (a .tack directory), or when asked to inspect, update, add, freeze, or migrate flake inputs in one.
---

# tack

tack replaces `flake.nix` inputs and `flake.lock` with `.tack/pins.toml`
(declared) + `.tack/pins.lock.json` (locked). The flake reads
`import ./.tack`; eval and builds need no `tack` binary, only updates do.

If `tack_read`/`tack_write` are available, use them. Otherwise run `tack`
directly in the repository root.

## Flow

1. `look` (`-v` for the commit list) to see drift.
2. Pick one pin; `update <pin>`. Not the whole set unless asked.
3. Build the affected output. Then commit `.tack/pins.toml` +
   `.tack/pins.lock.json` together with the `git-commit` skill.
4. Wrong result: `undo` (last tack edit), then git history.

## Commands

| command | does |
|---|---|
| `init [--convert]` | scaffold `.tack`; `--convert` migrates an existing flake's inputs |
| `add <name> <url>` | add a pin (github:/gitlab:/git+ssh/tarball/`path:`) |
| `rm <name>` | remove a pin |
| `look [-v] [names]` | show upstream drift, writes nothing |
| `update [names] [--accept]` | fetch and rewrite the lock; `--accept` relocks `fixed` pins |
| `undo` / `redo` | revert / reapply the last tack edit |
| `freeze` / `unfreeze <names>` | hold pins at their locked rev |
| `tree [names]` | locked inputs and their follows |
| `verify` | check locked commits against declared signers |
| `dedup` | report duplicate sources and how to collapse them |
| `alias <name> <template>` | define a shorturl (`gh = "github:{path}"`) |
| `patch` / `materialize` | manage and rebuild patched pins |
| `signer` | manage trusted signing keys |

`update`, `look` and `tree` accept `--exclude a,b`.

## pins.toml facts

- Default type is `flake`; `type = "fetch"` is a raw tree (`flake = false`);
  `type = "fixed"` is one hashed download and needs `--accept` to relock.
- `follows` points a pin's own input at another pin (`"other/input"` walks);
  `[all_follow] nixpkgs = "nixpkgs"` applies one rule everywhere;
  `[omit_inputs]` drops inputs entirely.
- `path:` is fingerprinted, not hashed; prefer `git+file://` when possible.
- `?rev=<full hash>` is a deliberate pin; `update` will not move it.
- `look` only sees committed upstream changes, not a dirty worktree.

## Rules

- Never hand-edit the flake `inputs` block, `pins.lock.json`, or `flake.lock`
  (the last should not exist in a converted repo).
- Do not run `nix flake update` here; it is not the update path.
- Conversion is a reviewed change: run `init --convert` on a clean tree, diff
  the flake, and require identical derivation paths before committing.
- Docs: <https://docs.manic.systems/tack/> and
  <https://docs.manic.systems/tack/pins-toml.html>.
