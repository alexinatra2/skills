---
name: crate-design
description: Use when deciding whether Rust code warrants a new crate or a module within an existing crate.
---

# Crate Design

Decide between a module in the current crate and a workspace or published crate. Start from the smallest unit that works.

Keep it a module when:
- the code shares the crate's dependencies, versioning, and internals
- no independent release, feature flag, or compile boundary is needed
- `mod` split plus visibility already expresses the boundary

Introduce a new crate only for a reason something else forces:
- independent publishing and semver
- reuse without rebuild: a rarely changing dependency crate is compiled once
- optional dependencies behind features, so downstream crates do not pay for them
- a build dependency, `#![no_std]` core, or `proc-macro = true` crate type, which cannot live in the current crate
- enforcing a dependency direction: a lower-level crate cannot depend on a higher-level one

Costs to weigh: another `Cargo.toml` and version bump, a public semver commitment, cross-crate inlining friction, and workspace-wide refactors.

Report the boundary chosen, why a module is insufficient, and the layout.
