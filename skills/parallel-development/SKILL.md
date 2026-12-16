---
name: parallel-development
description: Use when a session has multiple independent issues to split into parallel feature worktrees, each delegated to its own subagent.
---

# Parallel Development

One worktree and one subagent per independent work package. Never merge, rebase,
push, or sign; the human verifier owns integration. Each subagent follows the
`feature-development` skill inside its worktree.

## Determine

Inventory every issue in the session. Split into work packages where each:

- has one goal and a focused check,
- edits disjoint files, and
- can be verified without the other packages.

Merge packages that share files or depend on each other, or run them one after
another. Keep the width at two to four; more is review debt.

Print one table row per package (slug, goal, files, check), then ask the
user to confirm. Free text is revision feedback. Start no work before approval.

## Start

For each approved package call `feature_worktree` with `action=start`,
`feature=<slug>`, `base=<base>`. Without that tool, use the Git commands in
`feature-development`. Use the same base for every package and an empty or clean
primary worktree. Record each absolute path. If a start fails, report why and
stop.

## Delegate

Spawn one general-purpose subagent per package, in the background and with no
shared session. Each prompt carries:

- the absolute worktree path as the only working directory,
- goal, scope, files to avoid, and the required check,
- unsigned commits only (`git commit --no-gpg-sign`),
- no merge, rebase onto, or push of the base branch,
- stop and report on divergence; do not redefine the package.

Do not edit the worktrees yourself while subagents run.

## Handoff

For each finished package:

1. Confirm its worktree is clean and its commits are on `feature/<slug>`.
2. From the primary repository run
   `git merge-tree --write-tree <base> feature/<slug>`.
   On conflicts, send the package back to its subagent to rebase onto `<base>`
   (never modify `<base>`), then re-run the check.
3. Call `feature_worktree` with `action=handoff`, if available.
4. Report per package: branch, base, commit range, conflict check, and check
   results.

Do not merge, push, or remove worktrees.
