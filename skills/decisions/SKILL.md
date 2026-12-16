---
name: decisions
description: Use to record a project decision in the repository decision log with user approval, or to recall what was already decided.
---

# Decisions

Record choices that are durable and non-obvious: a fork with real
alternatives, or a constraint future work must respect. Skip routine edits and
anything the code or commit history already makes obvious.

## Offer

Print the exact entry you intend to add in chat, then call `decision_add` with
`title`, `statement` and optional `rationale`. Never edit `DECISIONS.md` by
hand, and never invent metadata — date, branch, commit and worktree are
captured by the tool.

## Approve

`decision_add` is gated by the permission prompt (action `decision_add`). That
prompt is the approval; the user sees the arguments. A deny is feedback: revise
the entry and call again. Do not record a decision the user has not approved.

## Mirror

Once approved, mirror the entry with `openviking_remember` under the same
approval (subject `decision: <title>`, repository scope). The local
`DECISIONS.md` is the offline source of truth: if OpenViking is unreachable,
the decision still stands.

## Read

Consult `decision_read` before stating what was decided or before reversing a
prior decision. Use `openviking_search` for semantic recall across
repositories.
