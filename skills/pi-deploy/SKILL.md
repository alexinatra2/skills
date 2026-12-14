---
name: pi-deploy
description: Deploy pi.nix (pi coding agent) changes to the nixos-configuration host. Use when asked to deploy pi, the pi agent, voice-stt or wrapper flags, or to bump the pi-nix flake input.
---

# Pi Deploy

Chain: `/home/alexander/projects/pi.nix` → `/home/alexander/nixos-configuration` → host atlas.

## How it is wired

- `nixos-configuration` declares `pi-nix.url = "git+file:///home/alexander/projects/pi.nix"`.
- A git+file input sees only **committed** pi.nix state — uncommitted work is
  invisible to the flake, so every deploy starts with a commit there.
- `modules/features/pi/default.nix` consumes `inputs.pi-nix.passthru`
  (`presets`, `mkAgent`, `mkRun`) and decrypts LLAMA_SERVER_API_KEY via sops-nix.
  It needs no changes for pi-side features (presets, `piAgent.flags`, env, files).
- The wrapper flag registry (`piAgent.flags` → `flags.sh`) travels inside the
  built agent store; the host module only wraps the mkRun wrapper.

## Procedure

1. Build in pi.nix first: `nix build .#agent-minimal --no-link` must succeed.
2. Commit in pi.nix (git-commit skill).
3. In nixos-configuration: `nix flake update pi-nix` — bumps the lock to the new rev.
4. Commit the bump: `pi: bump pi-nix (<one line about what moved>)`.
5. Switch the host: `sudo nixos-rebuild switch --flake .#atlas`.
6. Verify:
   - `pi --version` — the bare binary is current
   - `pi --nix-flags` — lists registered wrapper flags (e.g. `--voice`)
   - start pi → `ctrl+o` → loaded resources show new extensions/skills
   - flag smoke test when voice changed: `pi --voice` starts whisper-server on
     127.0.0.1:8178 and stops it on exit (log: agent dir voice-stt-server.log)

## Notes

- Local rebuilds for iteration (no switch): `nix build .#agent-minimal` in pi.nix,
  then `nix run` the preset app; switch only deploys.
- The sops secret path is configured per host via `local.pi.sopsFile`; no touch
  needed for the wrapper (sops-nix decrypts at activation).