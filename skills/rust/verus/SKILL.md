---
name: verus
description: "Install and use Verus (verus-lang/verus) to formally verify Rust with `cargo verus`: project wiring, specs, proofs, vstd, and verification debugging."
---

# Verus

Verus statically verifies that Rust code meets its specifications, with SMT solvers instead of runtime checks. Verified code sits in a `verus! { ... }` block; plain `cargo build` erases the ghost code and still compiles the crate.

Docs: https://verus-lang.github.io/verus/guide/ · vstd API: https://verus-lang.github.io/verus/verusdoc/vstd/ · Playground: https://play.verus-lang.org/

## Setup

1. Download and unzip the release for the platform from https://github.com/verus-lang/verus/releases/latest. The directory contains `verus`, `cargo-verus`, and `vstd/`.
2. Run `./verus`. It prints the exact `rustup install <toolchain>` command if the pinned toolchain is missing; install it and rerun until `./verus` stops complaining.
3. Put that directory on `PATH`. Check with `verus --version` and `cargo verus --help`.

Use the release binaries; do not build Verus from source unless asked. `vargo` is retired. For an editor, use the `verus-analyzer` VS Code extension and disable `rust-analyzer` in that workspace.

## Project setup

New project: `cargo verus new --bin app` (or `--lib`).

Existing crate:

- `cargo add vstd`
- `use vstd::prelude::*;` in `lib.rs` / `main.rs`
- opt in through its `Cargo.toml`:

```toml
[package.metadata.verus]
verify = true
```

- for a workspace, put the lint at the root instead and have each member inherit it:

```toml
# root Cargo.toml
[workspace.lints.rust]
unexpected_cfgs = { level = "warn", check-cfg = ['cfg(verus_only)'] }

# member Cargo.toml
[lints.rust]
workspace = true
```

Normal `cargo build` and `cargo test` still work on the same code.

## Commands

- `cargo verus verify` — verify every opted-in crate and its dependencies; builds no binary.
- `cargo verus verify -p crate` — one crate plus its dependencies.
- `cargo verus focus` — root crates only, skipping verified dependencies (separate target dir).
- `cargo verus build [--release]` — verify, then compile the artifacts.
- `verus file.rs` — verify a single file.

Arguments before `--` go to `cargo`; arguments after `--` go to every `verus` invocation:

```bash
cargo verus verify -p app -- --rlimit 60 --expand-errors
```

Per-crate verus flags (`--verify-function`, `--verify-module`) need `--fwd-verus-args-to roots` so they do not hit dependency crates.

Debugging and performance flags: `--expand-errors`, `--verify-root --verify-function NAME`, `--verify-module NAME`, `--time`, `--time-expanded`, `--profile-all`, `--log-all` (writes `.verus-log/`), `--no-cheating` (rejects `assume`, `admit`, `external_body`, `assume_specification`).

Format with `verusfmt` when it is installed; `rustfmt` does not understand spec syntax.

## Writing Verus

Three modes: `spec fn` (ghost, specifications only), `proof fn` (ghost lemma), `fn` (executable, the default).

```rust
use vstd::prelude::*;

verus! {

spec fn min(x: int, y: int) -> int {
    if x <= y { x } else { y }
}

proof fn min_le_left(x: int, y: int)
    ensures min(x, y) <= x,
{}

fn add_one(x: u32) -> (r: u32)
    requires x < u32::MAX,
    ensures r == x + 1,
{
    x + 1
}

} // verus!
```

- `requires` / `ensures` are comma-separated lists, not `&&`. `-> (r: T)` names the result for `ensures`; `old(e)` is the value at entry.
- `assert(P);` asks the solver to prove `P` at that point. `assert(P) by { ... }` isolates the proof of `P`; `assert forall|x: int| P(x) by { ... }` proves a quantifier. `proof { ... }` holds ghost statements in exec code.
- Loops take `while cond invariant ..., decreases ...`. A loop verifies separately and does not inherit the function's `requires`, so repeat needed facts in the invariant. Recursive `spec` and `proof` functions need `decreases`.
- In specs, prefer `int` / `nat` and `vstd` collections (`Seq`, `Set`, `Map`) and use `@` views (`vec@: Seq<T>`) rather than reasoning about heap objects.
- Verified code reaches unverified code through `#[verifier::external_body]` or an `assume_specification`. Both are trusted, so call them out.

Do not close a goal with `assume(...)`, `admit()`, or a new `external_body`. If a goal will not close, report the goal and the lemma that is missing.

## Workflow

1. Run the verifier and read the first error; it names the function and the obligation.
2. Iterate on one function: `cargo verus verify -p app --fwd-verus-args-to roots -- --verify-function name --expand-errors`.
3. Fix the proof, not the specification or executable code. Add a helper `proof fn` lemma when an `assert` needs facts the solver cannot find.
4. On a timeout, inspect quantifier triggers and split the proof with `assert(...) by`; do not just raise `--rlimit`.
5. Before reporting success, re-run the full `cargo verus verify` and `--no-cheating` unless the project has deliberate trusted boundaries.

Rust subset: no `async`/`await`, no function pointers, partial const generics and indexing. See https://verus-lang.github.io/verus/guide/features.html.
