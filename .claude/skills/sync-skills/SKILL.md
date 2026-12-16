---
name: sync-skills
description: Sync live edits to chezmoi-managed skills in ~/.claude/skills and ~/.agents/skills back into the dotfiles chezmoi source.
disable-model-invocation: true
---

# Sync skills

Managed live skills get edited in place. Pull those edits into `chezmoi/` so `chezmoi apply`
reproduces the live set. Live is the newer side. Unmanaged skills (new dirs, tool-installed dirs,
symlinks, live-only files) are out of scope: `chezmoi status` never lists them.

## Steps

1. **Survey.** Run chezmoi sandboxed; a `chezmoistate.boltdb: operation not permitted` error means
   `~/.config/chezmoi` is missing from the sandbox write allowlist.
   `chezmoi status ~/.claude/skills ~/.agents/skills`, then the changes in one call:
   `chezmoi diff --reverse --use-builtin-diff --pager cat --color=false <live file>...` (`+` is
   live; the config's `delta` pager garbles plain diffs, and a directory argument prints nothing).
   Done when you have read every listed file's diff.
2. **Classify** each path as sync or skip. `MM` means live was edited: sync it. Skip a path with
   `M` in the second column only (first column blank): live is untouched since the last apply, so
   the source is ahead (an unapplied pull). Done when every path is classified.
3. **Import** with `bash <this skill's folder>/chezmoi-token.sh` (`-h` says why a plain `chezmoi`
   will not do): `re-add <live file>...`, file by file. Done when `git status` lists every path
   you synced.
4. **Check** `git diff` for shipping: revert any hunk carrying a secret, an absolute home path or
   scratch debugging, restore any removed hunk live never edited (a pull the live copy predates),
   and ask when a hunk might be intentionally live-only. Done when `git diff` holds only changes
   the user would ship.
5. **Commit** the sync (`feat(skills): sync live skills ...`) on a feature branch. Done when
   `git diff origin/main...HEAD` is the sync and nothing else.
6. **Review writing** against that commit, in a fresh `general-purpose` Agent that invokes
   `writing-for-agents` before it reads `git diff origin/main...HEAD`. It returns one verdict per
   hunk: `none`, or the lever (duplication, no-op, criterion, negation, pointer, sprawl,
   co-location) with a one-line fix. Fix findings in the source as a second commit
   (`refactor(skills): ...`). Done when every hunk has a verdict and each finding is fixed or
   dismissed with a reason.
7. **Close.** Hand off to `ship`. The fixes and the pre-commit hooks may change imported files;
   apply those paths afterwards, files only (`chezmoi-token.sh apply --exclude=scripts <path>...`,
   so no `brew install` runs) so live takes the changed source. Done when `chezmoi status` over
   the skill paths prints only the paths classified skip.
