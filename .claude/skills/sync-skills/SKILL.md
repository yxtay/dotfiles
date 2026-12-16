---
name: sync-skills
description: Sync live skill edits and new skills from ~/.claude/skills and ~/.agents/skills back into the dotfiles chezmoi source.
disable-model-invocation: true
---

# Sync skills

Live skills drift from the chezmoi source: they get edited in place, and new ones appear. Pull the
drift into `chezmoi/` so `chezmoi apply` reproduces the live set. Live is the newer side.

## Steps

1. **Survey.** Run chezmoi sandboxed; a `chezmoistate.boltdb: operation not permitted` error means
   `~/.config/chezmoi` is missing from the sandbox write allowlist.
   - Modified: `chezmoi status ~/.claude/skills ~/.agents/skills`, then their changes in one call:
     `chezmoi diff --reverse --use-builtin-diff --pager cat --color=false <live file>...` (`+` is
     live; the config's `delta` pager garbles plain diffs, and a directory argument prints nothing).
   - Untracked: `chezmoi unmanaged --path-style=absolute ~/.claude/skills ~/.agents/skills`.

   Done when you hold both lists and have read every modified file's diff.
2. **Classify** every path as sync, skip or ask. Unmanaged output is mostly noise:
   - **Skip** symlinks (`skills add` installs the Matt Pocock skills as symlinks into
     `~/.agents/skills`; see `run_onchange_after_agent_plugins.sh.tmpl`) and `.claude` dirs.
   - **Skip** a modified path whose `chezmoi status` shows `M` in the second column only
     (first column blank): live is untouched since the last apply, so the source is ahead (an
     unapplied pull). `MM` means live was edited: sync it.
   - **Sync** a live-only file in a skill dir, and a new skill dir the user wrote. Source lives in
     `chezmoi/private_dot_claude/skills/` for `~/.claude/skills` and in
     `chezmoi/private_dot_agents/skills/` for `~/.agents/skills`.
   - **Ask** about a real dir of unclear origin (tool-installed, such as `find-docs` or
     `harness-*`), and new files in `~/.agents/skills/{databricks,glab,okf}` (likely upstream).
   - A live-only file whose purpose a source file already covers is a **rename** or a **stale
     leftover**: the name the live `SKILL.md` references is the keeper. Rename the source to it
     (`git mv`) or skip the leftover, and offer to delete it live.

   Done when no path is unclassified and every ask is answered.
3. **Import** with `bash <this skill's folder>/chezmoi-token.sh` (`-h` says why a plain `chezmoi`
   will not do): `re-add <live file>...` for modified files, `add <live file>...` for new ones.
   Go file by file, since a directory import drags in `.claude` state; chezmoi picks the `dot_`,
   `executable_` and `literal_` names. Done when `git status` lists every path you added.
4. **Check** `git diff` for shipping: revert any hunk carrying a secret, an absolute home path or
   scratch debugging, restore any removed hunk live never edited (a pull the live copy predates),
   and ask when a hunk might be intentionally live-only. Done when `git diff` holds only changes
   the user would ship.
5. **Document.** Add each newly synced skill to the README's `Current skills` list and drop each
   removed one. Done when every skill dir this sync added or removed is reflected.
6. **Commit** the sync (`feat(skills): sync live skills ...`) on a feature branch. Done when
   `git diff origin/main...HEAD` is the sync and nothing else.
7. **Review writing** against that commit, in a fresh `general-purpose` Agent that invokes
   `writing-for-agents` before it reads `git diff origin/main...HEAD`. It returns one verdict per
   hunk: `none`, or the lever (duplication, no-op, criterion, negation, pointer, sprawl,
   co-location) with a one-line fix. Fix findings in the source as a second commit
   (`refactor(skills): ...`). Done when every hunk has a verdict and each finding is fixed or
   dismissed with a reason.
8. **Close.** Hand off to `ship`. The fixes and the pre-commit hooks may change imported files;
   apply those paths afterwards, files only (`chezmoi-token.sh apply --exclude=scripts <path>...`,
   so no `brew install` runs) so live takes the changed source. Done when `chezmoi status` over
   the skill paths prints only the paths classified skip or ask.
