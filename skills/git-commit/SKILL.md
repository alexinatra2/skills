---
name: git-commit
description: Use when committing Git changes in this environment.
---

# Git Commit

- Create as many commits as needed; do not ask for per-commit approval.
- Never merge, rebase onto, or push a protected branch (main/master/release).
- Inspect repository root, status, diff, stats, and recent style before
  staging. Exclude generated, vendored, unrelated, or secret data.
- The human verifier squashes, merges, and cleans up.
