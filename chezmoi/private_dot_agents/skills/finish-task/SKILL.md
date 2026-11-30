---
name: finish-task
description: Merge a task's MR, transition its Jira ticket to Done, and clean up local branch and worktree.
disable-model-invocation: true
argument-hint: "[MR-iid-or-url | TICKET-KEY]"
---

# Finish task

Close out one task after review: merge, ticket, cleanup. `$ARGUMENTS` is an MR iid/URL or a ticket
key; empty means the current branch.

## Steps

1. **Resolve** the MR (`glab mr list --source-branch <branch>`, or the given iid/URL/key) and its
   ticket key (MR description, then branch name). Done when you have the MR iid, source branch and
   ticket key; none found: stop and ask.
2. **Check** the MR is mergeable: not a draft (`glab mr update <iid> --ready`), pipeline passed, no
   unresolved threads, up to date with `main` (`glab mr rebase <iid>`, then wait for the new
   pipeline). Anything failing that you cannot fix: stop and report it, merge nothing.
3. **Merge** with `glab mr merge <iid> --squash --remove-source-branch --yes`. `--yes` is
   unreliable: poll `glab mr view <iid>` until `state` is `merged`; if it is not, fall back to
   `glab api -X PUT projects/:id/merge_requests/<iid>/merge`. Done when the state reads `merged`.
4. **Ticket** — transition to `Done` with `atlassian-cli` (the status is `Done`, not Closed or
   Won't Do). If the ticket is a subtask and every sibling is now `Done`, transition the parent
   too; otherwise report the parent's remaining children.
5. **Clean up** — only after step 3 reads `merged`, and only this task's artifacts, not other
   branches:
   - Worktree (branch lives under `.claude/worktrees/`): `git worktree remove <path>`, outside the
     sandbox, from the main checkout.
   - Main checkout: `git checkout main && git pull --ff-only`.
   - `git branch -D <branch>` (a squash merge leaves the branch looking unmerged) and
     `git fetch --prune`.

## Report

MR state, ticket status, what was removed, anything left.
