---
name: python-documentation
description: Use when writing or reviewing Python docstrings, API docs, and doctests.
---

# Python Documentation

Document why the code exists and what callers cannot infer from the signature.
Do not restate names or types already in annotations.

## What to document

- Module and package purpose.
- Public classes, functions, and methods.
- Invariants, units, ordering, ownership, mutation, thread safety, blocking
  behavior, and side effects.
- Every exception a public function intentionally raises.
- Deprecations and migrations.

Do not document trivial getters or constructors that only assign fields.

## Style

- Match the project's docstring style: Google, NumPy, or reST.
- Start with a one-sentence summary, then details.
- Document parameters, returns, yields, raises, attributes, and examples as
  the style requires.
- Keep type information in annotations, not in docstring prose.
- Use `Annotated` for metadata that belongs in the type.

## Doctests

- Use doctests for small, deterministic examples.
- Run them in CI (`pytest --doctest-modules` or `python -m doctest`).
- Skip examples that need network or filesystem writes, or turn them into real
  tests.
- Keep output stable; avoid dict ordering, timestamps, and addresses.
- Use `# doctest: +SKIP` only as a last resort.

## Generated docs

- Sphinx: use autodoc/autosummary and napoleon for Google/NumPy docstrings;
  build with `sphinx-build -W`.
- MkDocs: use mkdocstrings; build with `mkdocs build --strict`.
- Fix broken cross-references and warnings.
- Do not duplicate the README in the API docs.

## README and changelog

- Keep the README to install, quick start, and a link to the docs.
- Keep a changelog for user-visible changes.
- Record breaking changes and migration steps.
- Use semantic versioning for libraries.

## Deprecation

- Add a docstring note and a `warnings.warn` deprecation.
- Use `typing.deprecated` where available.
- State the replacement and the removal window.
- Keep the old path working for the announced period.
