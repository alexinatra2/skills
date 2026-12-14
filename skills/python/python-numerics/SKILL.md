---
name: python-numerics
description: Use when Python code handles floats, decimals, fixed-point, NumPy arrays, or numerical reproducibility.
---

# Python Numerics

## Representation

- `int`: arbitrary precision.
- `float`: IEEE-754 binary64.
- `Decimal`: exact decimal, money, explicit rounding.
- `Fraction`: exact rational arithmetic.
- Integer fixed-point with an explicit scale.
- NumPy dtypes: `float32`/`float64`, `int32`/`int64`, overflow behavior.

Choose deliberately; do not let a default decide for you.

## Correctness

- Do not compare floats with `==`. Use `math.isclose`/`numpy.isclose` with
  justified tolerances.
- Understand NaN and infinity behavior.
- Use `math.fsum` when summation accuracy matters.
- Avoid catastrophic cancellation and unstable formulas.
- Reorder operations or use a stable algorithm for extreme inputs.
- Watch integer division (`//`), modulo with negatives, and overflow in NumPy.

## Money

- Use `Decimal` or integer minor units, never float.
- Define rounding and currency policy.
- Serialize decimals as strings.
- Test boundary cases and negative amounts.

## Randomness

- Use a local `random.Random(seed)` or `numpy.random.default_rng(seed)`, not
  the global generator.
- Use `secrets` for security, not reproducibility.
- Record seeds and library versions.
- Do not rely on global seeding across threads or libraries.

## NumPy

- Vectorize instead of Python loops.
- Understand broadcasting, views versus copies, dtypes, `axis`, and memory
  order.
- Use `out=` to avoid temporaries and `np.errstate` deliberately.
- Do not use `np.vectorize` for speed; it is a convenience wrapper.
- Be explicit about `float64` versus Python `float` and scalar overhead.

## pandas

- Set dtypes deliberately.
- Prefer vectorized operations over `iterrows`.
- Handle nullable dtypes and NaN explicitly.
- Be explicit about copy-on-write and timezone-aware datetimes.

## Fixed-point

- Define scale, rounding, overflow behavior, and serialization.
- Test against the floating-point or reference implementation.
- Verify determinism across platforms.

## Reproducibility

- Record Python, NumPy, BLAS/threading, and platform versions.
- Seed everything that affects the result.
- Control thread counts when parallel reductions affect output.

## Performance

- Measure before rewriting numeric code.
- Prefer clear vectorized code over clever micro-optimizations.
- See `python-performance` and `python-profiling`.
