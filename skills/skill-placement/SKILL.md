---
name: skill-placement
description: Use when deciding where a skill belongs, whether global, in one repository, or copied from upstream, and when a repository needs to differ from a global skill.
---

# Skill Placement

The skills repository is the detailed baseline that every agent gets in every
directory. A repository adds only what is true for that repository alone.

## Decide

Take the first answer that fits.

1. **Is it a fact or a rule that always applies in one repository?** Write it in
   that repository's `AGENTS.md`. A skill is for a procedure or a body of
   knowledge needed only sometimes.
2. **Would it be wrong or meaningless outside one repository?** It names that
   repository's services, paths, domain rules, or release steps. Define it in
   that repository.
3. **Does a maintained, licensed upstream skill cover it?** Copy it with
   `update-skills`.
4. **Otherwise it is global.** Write it in the skills repository, under the
   group it belongs to.

When unsure between global and repository, choose global. A language, tool, or
framework skill is global even if one repository uses it today, because the next
one will need the same knowledge.

Global has a cost: every description is loaded in every session. Pay it for
skills that can apply elsewhere. Keep descriptions to the cases that should
trigger them.

## Keep the baseline general

If only part of a skill is specific to a repository, split it. The general part
stays global, and the repository skill names it and adds the difference:

> Follow `rust-config`. In this repository, also deny `missing_docs`.

Never copy a global skill into a repository to change a few lines. The copy
stops receiving improvements. If two repositories need the same difference, it
belongs in the baseline.

## Names

Repository skills start with the repository name or its usual short form, as in
`woodservant-deployment`, or name something only that repository has.

A repository skill must not reuse a global name, because agents resolve the
clash differently: Claude Code prefers the global skill, pi prefers the
repository's, and opencode prefers the explicitly configured global path. With a
distinct name, both load and the repository skill says how they combine.

A repository shared with people who do not have this baseline may commit copies of
global skills under their original names. Leave those copies in place.

## Location in a repository

Commit the skill in `.agents/skills/<name>/SKILL.md`, which opencode and pi
read. Claude Code reads only `.claude/skills`, so commit a relative link too:

```
mkdir -p .claude/skills
ln -s ../../.agents/skills/<name> .claude/skills/<name>
```

Both are committed so that worktrees, other people, and CI get them.

For a skill about one directory of a large repository, use the same layout
inside that directory. Claude Code loads it once it touches a file there. Opencode
and pi find it only when started there or below.

## Moving a skill

- **Repository to global:** when a second repository needs it. Remove what is
  specific, rename it, and delete the original.
- **Global to repository:** when it names one repository throughout. Commit it
  there before deleting it here, so it is never missing.
- **Upstream to own:** when `replace` entries no longer cover the changes you
  need. Move it out of `vendor/`, remove it from `registries.json`, and keep the
  license.

Report a misplaced skill and propose the move. Do not move it as a side effect
of other work.
