---
name: feature-development
description: Use when starting, implementing, or handing off non-trivial feature work in a managed Git worktree.
---

# Feature Development

Delegate worktree housekeeping to the `feature_worktree` tool. If it is not
available, use the Git commands given below. This workflow never merges, rebases,
or pushes — the human verifier owns integration.

## Start

1. Inspect repository status and worktrees.
2. Derive the feature name and base; ask only when materially ambiguous.
3. Call `feature_worktree` with `action=start`. Without the tool, run from the
   primary repository:
   `git worktree add -b feature/<slug> ~/worktrees/<repository>/<slug> <base>`
   If the branch exists, attach it by leaving out `-b` and the base:
   `git worktree add ~/worktrees/<repository>/<slug> feature/<slug>`
4. Target all work at that absolute path.

## Implement

Commit as needed. Run focused checks as you go. Conformance is reviewed at the
feature level: if you must diverge from the agreed design or plan, stop and
state the divergence and its reason before continuing. Never merge, rebase onto,
or push a protected branch.

## Handoff

1. Ensure the worktree is clean and every change is committed.
2. Verify the branch integrates cleanly with its base. From the primary
   repository run:
   `git merge-tree --write-tree <base> feature/<slug>`
   Exit 0 means no conflicts; exit 1 means conflicts. On conflicts, resolve them
   on the feature branch (rebase it onto `<base>`; never modify `<base>`), re-run
   focused checks, and repeat until it exits 0.
3. Call `feature_worktree` with `action=handoff`. Without the tool, steps 1 and 2
   are the handoff.
4. Report the branch, base, commit range, the conflict check result, and the
   check results. The human reviews, squashes, and merges — do not merge
   or clean up yourself.
