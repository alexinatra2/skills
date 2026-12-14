---
name: nix-secrets
description: Use when wiring secrets into a NixOS host with sops-nix or agenix, or when auditing secret handling in a Nix configuration.
---

# Secrets

## Choice

- Use sops-nix on a NixOS host, or agenix if the repository already uses it.
  Never both.
- App-level `{file:...}`/`{env:...}` references and secretspec stay with the
  application's own skill; this skill covers NixOS wiring.

## Storage and wiring

- A secret never enters the store: `sops.secrets.<name> = { sopsFile; key; };`
  resolves to `/run/secrets/<name>`.
- Reference `config.sops.secrets.<name>.path`; never read the value at
  evaluation time.
- `.sops.yaml` creation rules by path; age recipients; the YubiKey plugin when
  the host uses one.
- `sops.age.sshKeyPaths` and `sops.age.plugins`; `age-plugin-yubikey` must be
  available at activation time.
- `sops.templates` for files that need interpolation; `placeholder` for
  eval-time values; `neededForUsers` when activation needs the secret.
- Set `sops.secrets.<name>.mode`/`owner`/`group`/`restartUnits` deliberately.

## Never

- No `builtins.readFile` of a secret.
- No `toString` of a secret into a derivation.
- No secrets in `environment.etc`, `environment.systemPackages`, or a flake
  input.
- `systemd.tmpfiles.rules` with mode `0400` for secret state, not a world-
  readable path.

## Operations

- CI decrypts only in the deploy job, with an age key from CI secrets; never
  commit the key.
- Rotate with `sops updatekeys` and `sops rotate`; rekey after a recipient
  change.
- Validate locally with `sops -d` and `nixos-rebuild dry-activate` before
  switching.
