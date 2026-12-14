---
name: dependencies
description: Use when adding, auditing, or upgrading Rust dependencies.
---

# Dependencies

A dependency is code you ship, compile, and maintain. Add one only when it saves more than it costs.

## Before adding

- Does std already do it?
- Is it a few lines you can own? Then own them.
- Is a compatible version already in the tree? Reuse it rather than adding a second.

## Cost

- Build time, including for everyone who depends on you.
- Supply chain and audit surface.
- MSRV: a dependency bump can raise it silently.
- Proc-macro and build dependencies are rebuilt or executed for every crate; keep them tiny.

## Features

- Default to `default-features = false` and enable what you use.
- Features are additive and unify across the graph: enabling one anywhere enables it everywhere. Never use a feature to select correctness.
- Do not let a feature change a public type; that leaks into downstream compilation.

## Audit

- `cargo tree -d` for duplicate versions; `cargo tree -i <crate>` for who pulls a crate.
- `cargo deny check` for licenses, advisories, bans, and sources.
- `cargo audit` for advisories; `cargo vet` where the project demands review.
- `cargo outdated` and `cargo update --dry-run` before bumping.

## Policy

- Binary crates commit `Cargo.lock`.
- No git or path dependencies in a published crate.
- Dev-dependencies never reach downstream users; use them freely.
- Name features explicitly; avoid `optional = true` with a wildcard feature.
