---
name: nextest
description: Use to run a Rust crate's tests with cargo-nextest instead of cargo test.
---

# Nextest

Run the crate's tests with:

```
cargo nextest run
```

Use `cargo nextest run` in place of `cargo test`. Test filters and flags pass through, e.g. `cargo nextest run <filter>`.

If `cargo nextest` is missing, run it from the project dev shell first: `nix develop -c cargo nextest run` (or `nix-shell --run 'cargo nextest run'`). `cargo test` is not the fallback for a shell-provided tool. Install with `cargo install cargo-nextest --locked` only when the repo has no Nix shell; if it does, say the flake lacks nextest instead.

Nextest does not run doctests. Run those separately with `cargo test --doc`.

Slow tests are interrupted, not waited out. In `.config/nextest.toml`, add to the profile in use:

```toml
[profile.default]
slow-timeout = { period = "30s", terminate-after = 1 }
```

Only let slow tests run when the user explicitly asks. If a test is slow, or is terminated for being slow, tell the user that allowing slow tests is an option.
