---
name: python-profiling
description: Use to measure and profile Python code with cProfile, py-spy, pyperf, and memory profilers; report bottlenecks.
---

# Python Profiling

Measure before optimizing. Choose the tool by question: function-level CPU,
line-level CPU, running-process sampling, native frames, memory, or
microbenchmark variance.

## CPU profiling

- `cProfile`/`pstats` for function-level CPU:
  `python -m cProfile -o out.prof script.py`, then `pstats` or `snakeviz`.
- Account for profiler overhead; do not trust it for sub-microsecond work.
- `py-spy record/top/dump` for a running process without code changes;
  `--native` includes C frames.
- `scalene` for CPU/GPU/memory and line-level attribution.
- `line_profiler` for selected hot lines.
- `perf` for native/C extension hotspots.

## Microbenchmarks

- `timeit` for small snippets: `autorange`, repeat, and report variance.
- `pyperf` for calibrated benchmarks.
- `hyperfine` for CLI end-to-end timing.
- Never trust a single `time.time()` run.
- Warm up, run multiple times, and consume results so the work is not
  optimized away.

## Memory

- `tracemalloc` for Python allocations and snapshots.
- `memray` for Python and native allocations, flame graphs, and live memory.
- `objgraph` for reference graphs.
- `sys.getsizeof` is shallow; `pympler.asizeof` is deep.
- `psutil`/`resource` for process RSS.
- See `python-memory`.

## Threads and async

- `yappi` or `py-spy` for threads.
- asyncio debug mode and `viztracer` for task timing.
- Do not profile with the debugger or verbose logging enabled unless that is
  the workload.

## Benchmark design

- Use a representative workload and input sizes.
- Isolate I/O and external services.
- Pin CPU where possible.
- Record Python build, platform, package versions, and relevant environment.
- Do not disable GC, asserts, or type checks unless production does.
- Report median and variance, not only the best run.
- Label simulated or sampled data.

## Report

Deliver both:

- A brief performance evaluation: what was measured, latency or throughput,
  run-to-run variance, and whether the numbers are trustworthy.
- Each bottleneck with evidence, expected benefit, and the minimal change.

Do not optimize speculatively; report only candidates backed by benchmark or
profiler data.
