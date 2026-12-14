---
name: documentation
description: Use when writing or reviewing Rust documentation, rustdoc, or doc tests.
---

# Documentation

Document why the code exists and what callers cannot infer from the signature. Do not restate the signature.

## Placement

- `//!` for crate and module overview; `///` for items.
- First line is one summary sentence; rustdoc uses it in lists.
- `#[doc(hidden)]` for public items that are not API.

## Required sections

- `# Errors` when the function returns `Result`, listing the failure conditions.
- `# Panics` when it can panic, with the condition.
- `# Safety` on every `unsafe fn`, stating what the caller must guarantee.
- `# Examples` for anything non-obvious.

## Doc tests

- Examples are compiled and run, so they cannot rot. Prefer a doc test over prose.
- `cargo nextest` does not run doc tests; run `cargo test --doc` separately.
- Use `no_run` when the example needs a network or filesystem; `ignore` only as a last resort.

## Lints

- Enable `#![warn(missing_docs)]` on public crates.
- Check links and code: `RUSTDOCFLAGS="-D warnings" cargo doc --no-deps`.
- `[`Type`]` resolves inside the crate; use full paths across crates.

## Scope

- Do not document getters and obvious constructors.
- Do document invariants, ordering requirements, units, and ownership.
- Keep the README to install, quick start, and a link to the docs; do not duplicate crate docs.
- Put `#[deprecated(since = "...", note = "use ...")]` on removed items.
