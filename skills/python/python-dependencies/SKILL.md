---
name: python-dependencies
description: Use when adding, auditing, or upgrading Python dependencies and packaging.
---

# Python Dependencies

A dependency is code you ship. Add one only when the standard library or a few
owned lines do not solve the problem, and when the project does not already
carry a compatible version.

## Before adding

- Does the standard library already do it?
- Is it a few lines you can own? Then own them.
- Is a compatible version already in the tree? Reuse it.
- Is it maintained, licensed acceptably, and supported on every target Python
  version?
- Does it ship wheels for the target platforms, or will users need a compiler?
- How large is its transitive tree?

## Packaging

- Declare metadata in `pyproject.toml` (PEP 621): `[project]`,
  `requires-python`, runtime `dependencies`, optional extras, dependency
  groups, entry points, package data, and `py.typed`.
- Use one build backend. Do not commit generated build artifacts.
- Use a `src/` layout for libraries; see `python-module-design`.
- Keep package metadata and the actual import package consistent.

## Lockfiles and constraints

- Commit the lockfile for applications.
- Commit a lockfile for reproducible library development too, but do not pin
  runtime dependencies to exact versions in library metadata.
- Use lower bounds and compatible-release ranges. Add upper bounds only for
  known incompatibilities.
- Do not use wildcard requirements or unreviewed git/path dependencies in
  published packages.

## Environments

- Create and use the project environment (`uv sync`, `uv run`, or the
  project's equivalent).
- Do not install into the system interpreter.
- Keep the lockfile and `requires-python` in sync with CI.

## Audit

- `pip-audit` (or the project's scanner) for advisories.
- Ruff `S` rules and `bandit` where appropriate.
- `pipdeptree` or `uv tree` for duplicates and who pulls a dependency.
- Check licenses if the project distributes binaries.
- Review dependency updates; a lockfile bump is a code change.

## Upgrades

- Upgrade one dependency at a time.
- Read the changelog and migration notes.
- Run the full test suite and type checker.
- Test the lowest and highest supported versions where the project promises a
  range.
- Watch for transitive upgrades and changed default behavior.

## Optional dependencies

- Use extras and lazy imports for optional features.
- Do not make a core import depend on an optional package.
- Give a clear error when the extra is missing.
- Keep the extra name and import name easy to discover.

## Vendoring

- Vendor only as a last resort.
- Record the license, upstream commit, and update plan.
- Do not silently fork a dependency without tests.
