---
name: nix-language
description: Use when writing or reviewing Nix expressions, attrsets, functions, strings, and lib usage.
---

# Nix Language

Use the language's laziness and `lib` instead of hand-rolled recursion. Keep
values in the form nixpkgs already provides.

## Values and functions

- Prefer `let` bindings over `rec`. Use `rec` only for attributes that must
  refer to each other.
- Avoid `with`; `inherit (lib) foo bar;` is clearer, statix-friendly and does
  not shadow names.
- Use an attrset argument for anything with more than two parameters or for a
  module. Use positional arguments only for tiny helpers.
- Use `inherit` for repeated names; do not repeat `foo = foo;`.
- Reach for `lib`: `optionalAttrs`, `optionals`, `optionalString`, `mapAttrs`,
  `genAttrs`, `filterAttrs`, `concatMap`, `flatten`.
- Use `lib.optionals`/`lib.optionalAttrs` instead of `if x then [ y ] else [ ]`.
- `assert` for preconditions; `throw`/`abort` with an actionable message.

## Strings and foreign-language code

- A Nix string is not an editor. Keep shell, Python, Lua, SQL and config files
  as files and pull them in: `text = builtins.readFile ./scripts/foo.sh;` or
  `source ${./scripts/foo.sh}`.
- `writeShellApplication` and `writeScriptBin` take that file content the same
  way, so shellcheck and the LSP still work.
- Use `pkgs.formats.json`/`yaml`/`toml`/`ini` (`.generate`) for structured
  config instead of hand-built multiline strings.
- Inline a string only when it is a line or two and not a language of its own.
- `builtins.readFile` is an eval-time read of a file already in the flake; do
  not use it to reach outside the repository.

## Paths and data

- Use path literals for sources. Use `toString` only where a string is
  required, and `/. + "/child"` to build a path.
- Use `toJSON` for data, not string concatenation. Quote shell values with
  `lib.escapeShellArg`.
- `builtins.readFile` only for static files that are part of the flake.

## Rules

- camelCase identifiers, kebab-case files and directories.
- Comments explain why; do not keep commented-out code.
- Never `builtins.getEnv`, `import <nixpkgs>`, or `builtins.currentSystem`.
- `import` for plain data and functions; `callPackage` when dependencies are
  injected.
- `lib` over `builtins` when both do the job.
