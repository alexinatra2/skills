---
name: plan-iteration
description: Use to create, resume, or execute a repository plan with per-step approval.
---

# Plan Iteration

Use `plan_read` to list the repository's plans, then `plan_read({ name })` to load
one, `plan_write` to create or replace it, and `plan_edit` for a targeted change.
Without these tools, read and write the same files directly, so that every agent
sees the same plans: `~/.local/share/opencode/plans/<repository>/<name>.md`, where
`<repository>` is the directory name of the primary worktree.

Plans are stored per repository with a descriptive slug name, so several plans
can coexist; keep one name for the same piece of work across sessions. Record
the goal, numbered steps, status, checks, commits, decisions, and blockers.

## Plan

Present the plan in chat and ask the user to reply `approve`, `stop`, or type
revision feedback directly.

## Execute

1. Load the plan.
2. Start a worktree as described in `feature-development` before the first
   remaining step.
3. Record and use its absolute path for all work.
4. Keep the active session open.

For each step, summarize it and ask the user to choose:

- `Implement this step`
- `Skip this step`
- `Stop execution`

Implement only an approved step. Run focused checks, update the plan, and commit
as needed following the repository's git policy. Apply feedback only to the
current step before continuing.

When all steps and checks complete, follow the handoff in `feature-development`
and report the branch for the human to review and merge. Do not merge, rebase, or
push the base branch yourself.
