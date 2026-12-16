# Skills

The baseline of skills my agents use. `nixos-configuration` installs everything
in `skills/` for Claude Code, opencode and pi. Directories only group skills, so
names must be unique.

- `skills/vendor/` is copied from the repositories in `registries.json`, each
  under its own license. The `update-skills` skill refreshes it.
- The `skill-placement` skill explains what belongs here and what belongs in an
  individual repository.
