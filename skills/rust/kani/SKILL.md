---
name: kani
description: "Install and use Kani (model-checking/kani) to model-check Rust with `cargo kani`: proof harnesses, kani::any, unwinding bounds, stubbing, contracts, and CI."
---

# Kani

Kani is a bit-precise model checker for Rust. A proof harness looks like a test, but `kani::any()` stands for every value of a type, so a passing harness proves the property over that input space. It finds panics, arithmetic overflows, assertion failures, and undefined behaviour (especially in `unsafe`) without a separate specification language.

Docs: https://model-checking.github.io/kani/ · Tutorial: https://model-checking.github.io/kani/kani-tutorial.html · Feature support: https://model-checking.github.io/kani/rust-feature-support.html

## Setup

```bash
cargo install --locked kani-verifier
cargo kani setup
```

`setup` downloads the Kani compiler, CBMC, and solvers into `~/.kani/` (`KANI_HOME` overrides). It needs Rust installed through `rustup`, on x86_64 Linux or macOS. On NixOS run `cargo kani setup` inside a dev shell: it patches the downloaded binaries and needs `NIX_CC` and `patchelf`.

Check with `kani --version`. Use the installed release; do not build from source unless asked. In CI use `model-checking/kani-github-action@v<major>.<minor>` on `ubuntu-20.04`.

## Harnesses

Keep harnesses behind `cfg(kani)` so `cargo build` and `cargo test` never need the injected `kani` crate:

```rust
#[cfg(kani)]
mod verification {
    use super::*;

    #[kani::proof]
    fn add_one_no_overflow() {
        let x: u32 = kani::any();
        kani::assume(x < u32::MAX);
        assert_eq!(add_one(x), x + 1);
    }
}
```

- `#[kani::proof]` marks a harness; it must take no parameters.
- `kani::any::<T>()` is a nondeterministic value; `kani::any_where(|v| ...)` and `kani::assume(cond)` narrow it. Over-constraining weakens the proof, so check coverage.
- `#[derive(kani::Arbitrary)]` on a struct or enum makes it usable with `kani::any()`; bound collections with `let v: Vec<u8> = kani::bounded_any::<_, 4>();`.
- `assert!`, `kani::assert(cond, "msg")`, and `kani::cover!(cond)` state properties. Kani also fails on any reachable panic, overflow, or UB check.
- `#[kani::should_panic]` for negative harnesses; `#[kani::stub(original, replacement)]` swaps a function during verification; `#[kani::solver(kissat)]` picks a solver.
- Add the lint so `cfg(kani)` does not warn:

```toml
[lints.rust]
unexpected_cfgs = { level = "warn", check-cfg = ['cfg(kani)'] }
```

## Running

- `cargo kani` — every harness in the package.
- `cargo kani --harness name` — one harness (`--exact` for the full path).
- `cargo kani --tests` — include harnesses inside `#[cfg(test)]` modules.
- `cargo kani --default-unwind 11` — global loop bound; `#[kani::unwind(11)]` sets it per harness.
- `kani file.rs` — single file, same flags.
- `--output-format terse`, `--sarif report.sarif`, `--fail-fast`, `--workspace`.
- `--concrete-playback=print` — print a unit test with a concrete failing input.
- `--coverage -Z source-coverage` — line coverage for a harness.

Defaults for a package go in `Cargo.toml`:

```toml
[package.metadata.kani.flags]
default-unwind = "4"
```

## Unwinding

Kani cannot verify unbounded loops. Every loop needs a bound: `#[kani::unwind(N)]` or `--default-unwind N`, with `N` one more than the maximum iteration count (break and continue can need more). Too low gives `unwinding assertion loop` plus `undetermined` checks, which is not a pass. Raise it until the unwinding assertion passes, then read the real failures. For loops that cannot be bounded, use loop contracts (`-Z loop-contracts`) or restructure the code.

A passing harness proves the property only up to that bound. State the bound when reporting a result.

## Contracts and stubbing

For expensive callees, give them a contract and replace calls with it:

```rust
#[kani::requires(x != 0)]
#[kani::ensures(|r| *r > 0)]
fn f(x: u32) -> u32 { /* ... */ }

#[kani::proof_for_contract(f)]
fn check_f() {
    f(kani::any());
}
```

Run with `-Z function-contracts`. Then `#[kani::stub_verified(f)]` on a caller harness uses the verified contract instead of the body. `cargo kani autoharness` generates harnesses for eligible functions.

## Workflow

1. Start where the tests are: pure functions with untrusted input, `unsafe` blocks, small call graphs, no I/O or global state.
2. Write the harness with as few `kani::assume` constraints as possible, call the function, assert the property.
3. Run `cargo kani --harness name`. On failure, read the failing check or use `--concrete-playback=print` to get a concrete input.
4. Treat `undetermined` and unwinding-assertion failures as failures, not passes.
5. When slow: shrink inputs and collections, split the input space, stub expensive callees, or try another solver.
6. Report the harness, the unwind bound, and the assumptions. A Kani pass is a bounded proof, not a proof for all sizes.

Limits: no I/O modelling, unbounded loops and data structures need bounds, async and concurrency support is experimental, and some std or FFI code needs stubs or overrides. See the feature-support page.
