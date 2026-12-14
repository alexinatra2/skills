---
name: vocation-worktree
description: Use when starting, running, or verifying work in the vocationALADIN meta-repository, so every ticket lives in one worktree directory that holds all components and runs without extra setup.
---

# vocationALADIN worktree

One ticket = one directory under `~/worktrees/<slug>/` holding every component
(`aladin`, `CARPET`, `CARPET_Backend`, `ALADIN-Services`), each on
`feature/<slug>`. Never work in the primary checkouts when a ticket has a
worktree; never mix two tickets in one tree.

## Start a ticket

```sh
bin/meta-worktree <slug> [repo[=base] ...]
```

- Default repos: `aladin CARPET CARPET_Backend ALADIN-Services`.
- Pass a base when the ticket builds on an unmerged branch:
  `bin/meta-worktree <slug> CARPET=feat/x aladin=feat/x ALADIN-Services=origin/master`.
- The script copies the ignored `.env*` files from the primary checkout into
  the worktree and **hardlinks** `node_modules` from it (a symlink makes Vite
  block `/@fs/` font requests with 403 and the app renders unstyled), so
  `npm run dev` works immediately. It also writes `HANDOFF.md` and, once, a
  ticket-level `.envrc` (`use flake <primary>/devshell`) which it allows with
  `direnv allow` — the dev shell is then active on `cd`, and never asks again
  because the file is not rewritten. Re-running it on an existing ticket
  repairs a missing `.env`, `node_modules` or `.envrc`.
- Overrides: `META_WORKTREE_ROOT` (default `~/worktrees`),
  `META_BRANCH_PREFIX` (default `feature`).

If a repo has no `.env` in the primary checkout, copy
`<repo>/.env.example` yourself and fill it in — a worktree with a missing
`.env` starts and fails on the first request.

## Run it

The devshell finds the ticket root from the working directory, so `cd` into the
tree (or press **Alt+w** to pick one with fzf) and run:

```sh
nix develop ~/vocationALADIN/devshell -c start-all
```

`start-all` starts the infrastructure (`docker compose -f <primary>/aladin/docker-compose.dev.yml up -d`)
and then one **detached tmux session per ticket** (`valadin-<ticket>`) with a
window per component — nothing is spawned into the current terminal, so the
servers survive closing the shell.

```sh
dev-attach   # tmux attach to this ticket's session
dev-stop     # stop the watchers and the session
dev-reload   # rebuild the infrastructure, then restart the session
```

Single server in the foreground: `dev-carpet`, `dev-aladin`,
`dev-carpet-backend`. `VALADIN_ROOT` is only an override; it is set
automatically.

Infrastructure is shared and project-scoped (`name: aladin`), so starting it
twice is harmless; the dev servers are the per-worktree part.

## Switch worktrees

**Alt+w** is the normal "jump to a worktree" widget, made sub-repo aware: it
collects the worktrees of the repository and of the component repositories one
level down, then keeps the ticket directory (the one holding
`aladin`/`CARPET`/…) instead of each component path. The list is the equivalent
of `~/vocationALADIN` per ticket:

```
~/vocationALADIN
~/worktrees/ferment-new-params
~/worktrees/score-item-integration
```

The preview shows each component's branch and dirty count. In a plain
repository it behaves exactly like the stock widget.

Create tickets with `bin/meta-worktree`, not from the widget:

```sh
bin/meta-worktree <slug>                       # all components
bin/meta-worktree <slug> CARPET=feat/x aladin=feat/x
bin/meta-worktree <slug> CARPET               # add a missing component
```

**Alt+g** stays the "any git repo under $HOME" widget.

## See what is running

```sh
bin/worktree-status            # all tickets: containers, listening ports, branch state
bin/worktree-status <slug>     # one ticket

docker compose -f ~/vocationALADIN/aladin/docker-compose.dev.yml ps
docker compose -f ~/vocationALADIN/aladin/docker-compose.dev.yml logs -f fermentationModel
```

Ports: CARPET `:9000`, CARPET_Backend `:3000`, aladin `:8080`,
fermentation `:3334`, sql-assessment `:3333`, MongoDB `:27017`, Redis `:6379`,
Postgres `:5432`.

## Verify

Run the checks of the repository you changed, from the worktree:

```sh
cd ~/worktrees/<slug>/CARPET
npx vue-tsc --noEmit -p tsconfig.vue-tsc.json
npx vitest --run
npx biome check ./src
```

Never run one workspace-wide command that assumes one package manager for all
repositories.

## Hand off

`HANDOFF.md` in the ticket directory is the review document: mail/source, goal,
per-repo status table, what changed per layer, the verify commands with results,
a short demo script, risks, and an optional reply draft (never sent by an
agent). Commit on the feature branches; never merge, rebase, push, or clean up
branches — the human verifier owns integration.
