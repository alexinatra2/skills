---
name: repo-mirrors
description: Use when a repository should be mirrored to an external forge, to create or update its .woodservant/mirrors.json declaration.
---

# Repo Mirrors

A repository declares where Forgejo pushes it. A repository you own declares
targets in `.woodservant/mirrors.json` at the repository root. The Forgejo
provisioner reads that file and creates one push mirror per `push` entry.
Credentials are held by infra and never appear here.

## Declaration

`.woodservant/mirrors.json`, version 1:

{
  "version": 1,
  "push": [
    { "forge": "codeberg" },
    { "forge": "github", "sync_on_commit": false }
  ]
}

Per entry:

- `forge` (required): an external forge configured in infra
  (`woodservant.forgejoMirrors.forges`); commonly `codeberg`, `github`, `gitlab`.
- `repo`: remote repository name when it differs from this repository's name.
- `sync_on_commit`: push on every new commit (default `true`).
- `interval`: periodic sync interval (default `8h`).
- `branch_filter`: comma-separated branches to push; empty pushes all.

## Rules

- The remote repository must already exist; mirrors are never auto-created.
- The declaration is add-only: removing an entry does not delete an existing mirror.
- Mirrors force-push and overwrite the remote; never target a repository that
  holds unique commits.
- Never write a token, password, or credential into the file — only the forge name.
- Commit the file on the default branch.

## Collaborative repositories

Do not commit `.woodservant/mirrors.json` to a repository you do not solely own
or whose history is shared. A committed file is pushed to every mirror and
cannot be filtered out afterwards. For these repositories, do not create the
file; stop and ask the human to declare the targets in infra
(`woodservant.forgejoMirrors.repos`) instead.

## Steps

1. If the repository is not solely yours or its history is shared, follow
   "Collaborative repositories" and stop; do not create the file.
2. Determine the forges. Confirm each is configured; if one is missing, stop and
   ask the human to add it to infra.
3. Create or update `.woodservant/mirrors.json` with one `push` entry per forge.
4. Keep `version` at `1` unless infra documents a newer schema.
5. Commit the file (see the `git-commit` skill).
