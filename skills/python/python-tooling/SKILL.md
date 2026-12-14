---
name: python-tooling
description: Use when setting up or repairing Python linting, formatting, type checking, test running, and CI.
---

# Python Tooling

Inspect `pyproject.toml`, the lockfile, `requires-python`, and existing tools
first. Do not introduce a second formatter, linter, type checker, or package
manager.

## Package management

- Prefer `uv` when the project uses it: `uv sync --locked`, `uv run`,
  `uv add`, `uv lock`, `uv python pin`.
- Use the project's environment; do not `pip install` globally.
- Use `uvx` or `uv tool run` for one-off tools.
- Follow the project if it uses pip, Poetry, pip-tools, Hatch, or PDM.

## Ruff

- Use Ruff for lint and format unless the project uses another tool.
- Set `target-version` from `requires-python`, `line-length` from the project,
  and `src` for the layout.
- A safe new-project baseline: `select = ["E", "F", "W", "I", "N", "UP", "B",
  "SIM", "PL", "RUF"]`, plus `S` for security-sensitive code.
- Add `ANN`/`D` only when the project wants annotation or docstring linting.
- Ignore rules only with a reason. Prefer `per-file-ignores` for tests (for
  example `S101` for asserts) over global disables.
- Use `# noqa: CODE` with a reason.
- Run `ruff check --fix` and `ruff format`; check with
  `ruff check` and `ruff format --check` in CI.

## Type checking

- Run one type checker in strict mode for new code: `ty`, Pyright, or mypy.
- Do not disable it in CI.
- Use `# type: ignore[code]` with a reason; see `python-typing`.
- Type-check the oldest supported Python version as well as the newest.

## pytest

- Configure in `pyproject.toml`: `testpaths`, markers,
  `filterwarnings = ["error"]`, `--strict-markers`, `--strict-config`.
- Keep the default suite fast; mark slow and integration tests.
- See `python-testing`.

## pre-commit

- Use pre-commit for fast checks: Ruff, trailing whitespace, file endings,
  YAML/TOML syntax.
- Pin hook revisions.
- Run type checks and the full test suite in CI, not on every commit.
- Do not let a hook rewrite unrelated files silently.

## CI

- `uv sync --locked`
- `ruff format --check`
- `ruff check`
- type check
- tests on the supported Python matrix
- build sdist/wheel
- `pip-audit` and `twine check` where applicable

## Nix projects

- Use the dev shell and pinned tools.
- Do not install tooling globally or bypass the lockfile.
- If a tool is missing, try `nix develop -c <cmd>` before declaring it
  unavailable.
- Update the lockfile or hash the flake consumes when dependencies change.

## Do not

- Run Black and `ruff format`, isort and Ruff's `I`, or flake8 and Ruff
  together.
- Disable a rule globally to silence one line.
- Commit generated caches, build artifacts, or virtual environments.
- Add a tool the project does not need just because it is popular.
