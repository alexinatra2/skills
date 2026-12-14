---
name: okf
description: Use when creating, reading, or validating an Open Knowledge Format bundle to share knowledge with other people or their agents.
---

# Open Knowledge Format

OKF is a directory of markdown files with YAML frontmatter. Use it when a project
needs knowledge that other people, and their agents, read and review in git. It is
not for agent instructions; harness files stay separate.

## Conformance

1. Every `.md` except `index.md` and `log.md` has parseable YAML frontmatter.
2. Every frontmatter block has a non-empty `type`.
3. `index.md` and `log.md` follow their defined structure.

## Structure

```
bundle/
├── index.md      frontmatter: title, version, entries
├── log.md        frontmatter: type: Log; dated entries, newest first
└── topic.md      frontmatter: type, title, description
```

```markdown
---
type: Concept
title: Deploy chain
description: Push, bump the flake input, rebuild the host.
---

The site builds from [woodgrain](https://git.woodservant.com/alexander/woodgrain).
```

`type` is open vocabulary. Use `Concept`, `HowTo`, `Reference`, `Decision`, `Metric`.

## Write

- One subject per file, named for the subject.
- Link to the canonical file or repository instead of copying its content.
- Use relative links between entries.
- Add the file to `index.md` and record the change in `log.md`.
- Put decisions in `decisions/NNNN-<slug>.md` with `type: Decision`, the date, and
  what was rejected.

## Validate

```sh
scripts/validate.sh <bundle>
```
