---
name: benchmarking
description: Use to benchmark and profile Rust code with Criterion.rs and report potential bottlenecks plus a brief performance evaluation.
---

# Benchmarking

Measure before optimizing. Benchmark with Criterion.rs and profile to locate hotspots.

## Set up

Work inside the project's Nix dev shell (`nix develop`); it provides the Rust toolchain and profiling tools. Get Criterion and the profiler from the flake, not from the network.

- Add the `criterion` crate to `[dev-dependencies]` (e.g. `cargo add --dev criterion`, which resolves the latest release) and declare the benchmark target with the harness disabled:

  ```toml
  [[bench]]
  name = "my_benchmark"
  harness = false
  ```

- Add `cargo-flamegraph` (and `perf`) to the dev shell's packages if not already present.
- The new dev-dependency changes `Cargo.lock`; update whatever the flake consumes (the `cargoHash`/`vendorHash`, or `cargoLock.lockFile`) so `nix build` still evaluates.

Do not `cargo install` tooling — it bypasses the pinned environment.

Wrap the measured code in `black_box` and define the harness:

```rust
use criterion::{criterion_group, criterion_main, Criterion};
use std::hint::black_box;

fn bench(c: &mut Criterion) {
    c.bench_function("my_benchmark", |b| b.iter(|| black_box(work())));
}

criterion_group!(benches, bench);
criterion_main!(benches);
```

## Run

```
nix develop
cargo bench
cargo bench -- <filter>           # subset by benchmark ID
cargo bench -- --save-baseline before
cargo bench -- --baseline before  # compare against the saved run
```

## Profile

Use a standalone, deterministic render-benchmark executable for hardware-counter studies. Criterion harness overhead and sampling loops can distort hardware counter interpretation. For cache hierarchy diagnosis, delegate to `cache-performance`.

For CPU hotspot sampling, run without analysis so the profiler sees only the work under test:

```
cargo bench -- --profile-time 10 -- <filter>
cargo flamegraph --bench my_benchmark
```

`cargo-flamegraph` needs `perf` and a permissive `perf_event_paranoid`; if it is unavailable, wrap the `--profile-time` run in `perf record`.

## Report

Deliver both:

- **Brief performance evaluation** — what was measured, latency or throughput, run-to-run variance, and whether the numbers are trustworthy.
- **Potential bottlenecks** — each measured or profiled hotspot with its evidence, expected benefit, and the minimal change.

Do not optimize speculatively; report only candidates backed by benchmark or profiler data.

## Reproducible simulated-cost benchmarks

Where the target platform supports Valgrind, consider `iai-callgrind` for instruction-level regression comparisons and optional Cachegrind/DHAT/Massif tools. Pin a compatible `iai-callgrind` library and runner version via the project environment. Simulated counts are not hardware cache miss counts and cannot replace wall-clock or `perf` measurements. Never assert CPU cache performance from simulation alone.
