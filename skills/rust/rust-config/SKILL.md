---
name: rust-config
description: Use when setting up or auditing a Rust crate's Clippy configuration to enforce the project's mandatory lint policy.
---

# Rust Config

Every Rust crate must enforce Clippy at `deny` level. Add both files below, then verify.

`Cargo.toml`:

```toml
[lints.clippy]
pedantic = { level = "deny", priority = -1 }
nursery = { level = "deny", priority = -1 }
unwrap_used = "deny"
expect_used = "deny"
indexing_slicing = "deny"
arithmetic_side_effects = "deny"
unreachable = "deny"
unimplemented = "deny"
unchecked_time_subtraction = "deny"
todo = "deny"
string_slice = "deny"
panic_in_result_fn = "deny"
panic = "deny"
exit = "deny"
as_conversions = "deny"
```

`clippy.toml`:

```toml
allow-unwrap-in-tests = true
allow-expect-in-tests = true
allow-panic-in-tests = true
allow-indexing-slicing-in-tests = true
```

- `priority = -1` keeps the `pedantic` and `nursery` groups below the individually listed lints, so an explicit entry overrides its group.
- Clippy is mandatory and findings are not optional: run `cargo clippy --all-targets --all-features -- -D warnings` and resolve every finding. Use `#[expect(clippy::<lint>, reason = "...")]` for a justified local exception.
- The test-only escapes in `clippy.toml` cover `unwrap`, `expect`, `panic`, and `indexing_slicing` only. `arithmetic_side_effects`, `as_conversions`, `string_slice`, and `unchecked_time_subtraction` still fire in tests.
