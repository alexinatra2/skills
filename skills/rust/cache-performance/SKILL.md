---
name: cache-performance
description: Investigate Rust renderer cache efficiency and memory hierarchy costs with perf, Cachegrind, reproducible workloads, cache topology, locality experiments, and CPU/GPU-aware profiling.
---

# Cache Performance

Use for cache locality, L1/L2/L3 behavior, TLB misses, memory bandwidth, cache lines, throughput, tile sizing, and cache-aware renderer optimization. Apply with `benchmarking`, `memory-layout`, `performance`, or `concurrency` when appropriate.

## Rules

1. Determine whether the hot path runs on CPU, GPU, or both; never equate CPU `perf` with GPU cache analysis. For GPU use API timestamp queries plus vendor GPU profilers/counters; report tool availability rather than fabricating measurements.
2. Examine actual code, host CPU/cache hierarchy, Nix dev shell, input dimensions, data layout and render phases before choosing experiments. Do not presume site search, tiling, or SIMD are relevant without inspecting the code.
3. Preserve mathematical semantics, deterministic output, and metric-generalized candidate correctness. Never replace complete neighbor search with heuristic pruning for arbitrary metrics without conservative bounds and differential tests.
4. Benchmark baseline before modifying implementation, change one variable at a time, rerun correctness tests and compare performance. Include null/negative results.
5. Never treat a cache miss as equivalent to a DRAM access or compare miss rates across events with different denominators. Cachegrind is a simulation, not the real machine's cache hierarchy; perf counters and their supported names differ by microarchitecture.

## 1. Environment and topology

Run inside `nix develop`. Inspect `uname -m`, `lscpu`, `lscpu -C`, and `/sys/devices/system/cpu/cpu0/cache/index*/{level,type,size,coherency_line_size,shared_cpu_list}` if present. Check NUMA and SMT where relevant. Determine CPU model, physical-core count, L1d/L2/LLC sizes, associativity if available, line size, and shared-cache scope. Note that theoretical capacity is not fully usable. Capture `rustc -vV`, relevant Cargo profiles and RUSTFLAGS.

Use pinned system tools from the Nix flake/devShell where practical: `perf` (on NixOS often `linuxPackages.perf`, matching the running kernel when available), `valgrind`, `cargo-flamegraph`, `heaptrack`, `cargo-asm`, LLVM `llvm-mca` / `llvm-objdump`, and optionally `hyperfine`. `criterion` and `iai-callgrind` are Cargo dev dependencies, not assumed globally installed. `iai-callgrind` needs a version-compatible runner. Check actual flake conventions and locked dependencies before editing. Do not install tools globally or alter privileged settings without explicit authorization.

Check permissions with `perf stat -e cycles -- true`; inspect `cat /proc/sys/kernel/perf_event_paranoid` if denied. Report limitations, provide safe project-specific alternatives, and do not silently run privileged commands.

## 2. Establish a benchmark

Prefer a dedicated `--release` or named optimized profiling-profile binary with debug symbols, independent of display, encoding, filesystem I/O, networking, and initialization. Use a seeded 1920x1080 scene as a default **when the project workload warrants it**, while adding smaller/larger resolutions and varied site counts / metric families. Isolate warm steady-state animation vs cold rebuilds, constant vs changing topology, and single-threaded vs parallel execution. Render enough frames for stable measurement; `black_box` or consume output to prevent dead-code elimination. Benchmark reused buffers separately from allocations.

Quantify exact bytes: 1920*1080 = 2,073,600 pixels; RGBA8 output = 7.91 MiB; f32 scalar full-frame buffer = 7.91 MiB; RGBA32F = 31.64 MiB. Record peak live working set and per-pass reads/writes; avoid assuming the complete scene must fit in cache. Estimate tile cost as `tile_width * tile_height * live_bytes_per_pixel + local_site_bytes + auxiliary_bytes`; treat this as a lower bound, not guaranteed residency. Include 64-byte cache-line considerations only after checking host line size.

Recommended sweeps: 256², 512², 720p, 1080p, 1440p, 4K; 16–4096 sites; tile edges 8/16/32/64/128 when the renderer is tileable; metric variants; 1 to physical-core-count threads; AoS, SoA, hybrid, if those layouts actually exist or are worth prototyping.

## 3. Real hardware counters (CPU)

Discover supported events with `perf list` (optionally `perf list --details`). Begin with low-multiplexing, repeatable measurements:

```sh
perf stat -r 10 -e cycles,instructions,cache-references,cache-misses -- ./target/profiling/render-bench
perf stat -d -- ./target/profiling/render-bench
perf stat -d -d -- ./target/profiling/render-bench
```

Substitute the repository's actual benchmark path. For L1d, L2, LLC, DTLB, stalled cycles, and memory bandwidth, select *available host-specific events* from `perf list`; no unconditional vendor-specific event lists. Some generic names are not implemented or have CPU-specific semantics. Split experiments into small counter groups to avoid excessive multiplexing; check `time enabled/running`, supported event scaling, taskset/core migration and background load.

Normalize with known pixel and frame counts: ns/frame, cycles/pixel, instructions/pixel, measured miss events/pixel, cache-level miss ratios with correctly matched requests, and bytes/pixel where trustworthy. Always include elapsed time/throughput: a high miss rate is not a proof of a bottleneck. Consider top-down metrics when supported; identify memory-bound vs compute-bound behavior and avoid presuming L1 misses imply DRAM latency.

To locate misses, use `perf record -g -- <command>`, `perf report`, `perf annotate`; where supported use `perf mem record -- <command>` / `perf mem report` or AMD IBS/Intel PEBS-compatible precise event sampling. Confirm sampling support and attribution quality before claiming load latencies or source-line causes.

## 4. Simulated instruction/cache analysis

`valgrind --tool=cachegrind --cachegrind-out-file=cachegrind.out.<run> <command>`; inspect `cg_annotate cachegrind.out.<run>` and compare with `cg_diff` where available. `valgrind --tool=callgrind` can help with call-path instruction counts, and DHAT/Massif or `heaptrack` with heap footprints. Cachegrind cache-level model / cache configuration is **not** a hardware measurement; its model and limited multicore fidelity may make it unsuitable for concurrent cache contention. CPU instruction emulation can lack support for newer SIMD features—verify availability.

For automated instruction regressions, consider `iai-callgrind`; optional Valgrind Cachegrind/DHAT/Massif configurations need explicit setup. Pin the runner to the compatible crate version. Compare simulated instruction counts independently from wall-clock benchmarks.

## 5. Diagnose and experiment

- **Streaming vs reuse**: compare direct final-pixel writes to tiled fused stages; do not add tiles when simple contiguous streaming wins.
- **Access locality**: inspect site arrays, hot/cold splitting, AoS vs SoA, branch divergence, SIMD packing, false sharing, pointer chasing, cache-line utilization, and redundant full-frame intermediates.
- **Cache reuse**: compare site data reused across pixels/tiles vs pixel-major visitation. Model tile live bytes + active sites + outputs vs actual L1d/L2 capacity; measure a full sweep rather than assigning an arbitrary optimum.
- **Spatial pruning**: verify lower bounds for every metric and animation state. Avoid Euclidean-only assumptions for generalized anisotropic metrics. Differential-test against exact reference on adversarial/random scenes.
- **Multicore scaling**: disjoint contiguous output slices, worker placement, load balance, shared LLC capacity, bandwidth saturation, and NUMA effects; compare 1,2,4,... threads.
- **SIMD / fixed-point**: confirm generated assembly via `cargo-asm`/`llvm-objdump` and analyze throughput with `llvm-mca` when supported. Validate output precision, integer overflow and topology consistency.

Choose hypothesis -> minimal change -> correctness tests -> repeat baseline and candidate in controlled conditions -> counter comparison. Avoid spurious causality from source-level changes alone.

## 6. Report

Deliver a table per workload: CPU/compiler/build flags, resolution, sites/metrics, frame count, threads, mean/median and variance of frame time, ns/pixel, instructions/pixel, cycles/pixel, supported L1/L2/LLC/TLB events and their definitions, measured bytes/pixel if available, and notes on profiler overhead/counter confidence. Report one concrete finding per candidate: measured evidence, mechanism, tradeoff, correctness risk, next experiment, expected vs actual effect. Explicitly label simulation vs hardware. If running tools is impossible, provide exact commands and an evidence-collection plan—not fabricated results.
