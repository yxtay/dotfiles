---
name: finish-task
description: Merge a task's MR, transition its Jira ticket to Done, and clean up the local branch and worktree.
disable-model-invocation: true
argument-hint: "[MR-iid-or-url | TICKET-KEY]"
---

# Finish task

Close out one task after review: merge, ticket, cleanup. `$ARGUMENTS` is an MR iid/URL or a ticket
key; empty means the current branch.

## Steps

1. **Resolve.** Find the MR (`glab mr list --source-branch <branch>`, or the given iid/URL/key) and
   its ticket key (MR description, then branch name). Done when you hold the MR iid, source branch
   and ticket key; if any is missing, ask.
2. **Check.** Done when the MR is mergeable: out of draft (`glab mr update <iid> --ready`),
   pipeline passed, no unresolved threads, up to date with `main` (`glab mr rebase <iid>`, then
   wait for the new pipeline). Report the first failure you cannot fix, before anything merges.
3. **Merge** with `glab mr merge <iid> --squash --remove-source-branch --yes`. Done when
   `glab mr view <iid>` reads `merged`; `--yes` is unreliable, so poll, and fall back to
   `glab api -X PUT projects/:id/merge_requests/<iid>/merge`.
4. **Ticket.** When the merged work departs significantly from the ticket (the plan's Revision
   Log and the MR description show scope, acceptance criteria or approach that changed), update
   the ticket to what was built and comment what changed and why. Then transition it to `Done`
   with `atlassian-cli`. For a subtask whose siblings are all `Done`, transition the parent too;
   otherwise report the parent's remaining children.
5. **Clean up** this task's artifacts once step 3 reads `merged`; other branches stay as they are.
   First confirm nothing is lost: the worktree is clean (`git status --porcelain` is empty) and the
   branch tip equals the MR's head `sha` (`glab mr view <iid> --output json`). Otherwise show what
   would be discarded and ask before deleting.
   - Worktree: when `git worktree list` shows the branch checked out in a worktree, run
     `git worktree remove <path>` from the main checkout, outside the sandbox, before deleting the
     branch.
   - Main checkout: `git checkout main && git pull --ff-only`.
   - `git branch -D <branch>` (a squash merge leaves it looking unmerged), then
     `git fetch --prune`.

## Report

MR state, ticket status, what was removed, siblings and dependents the merge unblocked, anything
left.
