---
name: audit
description: Use when asked to audit or review specific code, a file, module, or change. Apply the general and language-specific skills below. For a whole-repo quality report use `ponytail-audit`; for a change-quality review use `ponytail-review`.
---

# Audit

Scope is the code named by the task. Identify its language, then use every
applicable skill.

## General skills

Apply to any language:

- `magic-values`: Remove magic constants and sentinel values, or replace them
  with native language features.
- `function-design`: Keep function signatures honest, bodies at one level of
  abstraction, and state and randomness passed in.
- `safety-critical`: Bound the work, assert the invariants, and decide what
  happens when this fails with no operator.

## Language skills

Use the language's skill set, then the sub-skills it names that fit the task.

- Rust: `rust`. Sub-skills: `api-design`, `async`, `benchmarking`, `concurrency`,
  `const-evaluation`, `crate-design`, `dependencies`, `documentation`,
  `error-handling`, `fixed-point-optimization-audit`, `macro-selection`,
  `memory-layout`, `nextest`, `performance`, `proc-macro-design`, `rust-config`,
  `testing`, `trait-design`, `type-state`, `unsafe-audit`.
- Nix: `nix`. Sub-skills: `nix-debugging`, `nix-devenv`, `nix-flakes`,
  `nix-language`, `nix-modules`, `nix-overlays`, `nix-packaging`,
  `nix-secrets`, `nix-testing`, `nix-tooling`.

If the language has no skill set, audit with normal repository context and
established project conventions.
