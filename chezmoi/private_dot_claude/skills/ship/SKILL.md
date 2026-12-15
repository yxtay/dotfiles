---
name: ship
description: Verify finished work on a branch, then commit, open an MR, watch the pipeline, review and fix. Use when a branch's work is done.
argument-hint: "[<plan-path>] [TICKET-KEY...]"
---

# Ship

Take finished work on the current branch to a reviewed, green MR. `$ARGUMENTS`: the plan path and
the ticket keys, both optional (the keys fall back to the branch name or plan title).

**Host.** Commands below are GitLab's; when `git remote get-url origin` names `github.com`, use
the `gh` equivalents in [git-hosts.md](git-hosts.md).

## 1. Verify

Done when all of these hold:

- when a plan exists, it reads as what was built, since it feeds the MR description;
- `assess-task`, run with the plan path and the ticket keys, reports no `partial` or `missing` item
  and no unjustified weakened test: fix each, or the MR description says why it is out of scope or
  justified; note `git rev-parse HEAD` as the **assessed sha** when it returns;
- when runtime behaviour changed, the app was run with the `run` skill and the evidence (command
  and output, or a screenshot) goes in the MR description;
- the plan's Verification section (if any), lint, typecheck and the full test suite pass. Run them
  in a subagent that returns only pass or fail and each failure's first error. Fix failures with
  the `diagnosing-bugs` skill for at most 3 cycles (subagents for non-trivial ones), then report
  what still fails.

Then set the plan `COMPLETE` when there is one.

## 2. Ship

1. **Commit** and push anything uncommitted (Conventional Commits, `(<KEY>[, <KEY>...])` in the title
   when there are keys; bump versions only in the release MR).
2. **Sync with main.** Done when `git fetch origin main` then
   `git merge-base --is-ancestor origin/main HEAD` holds and Verify's lint and tests pass. When
   behind, rebase onto `origin/main` (merge when the branch is shared or its history is reviewed),
   then push (`--force-with-lease` after a rebase). A branch based on a parent branch: when the
   parent has merged, `git rebase --onto origin/main <parent-branch>`; when not, stop and ask.
3. **MR.** Use the repo's `.gitlab/merge_request_templates/` template if present, else the
   `pr` skill with the plan path (if any), the ticket keys (each subtask, not its parent) and a
   request to skip its template-review pause. Add sample CLI output to the description when CLI
   behaviour changed. Open it ready for review (`glab mr update <iid> --ready` if it opened as a
   draft). Done when each ticket key has the MR URL as a comment:
   `acli jira workitem comment create --key <KEY> --body <url>` (the Jira MCP gateway can be
   unauthenticated in a session, so `acli` is the path; on failure retry once, then tell the user).
4. **Pipeline.** Wait for the MR's pipeline: in the main session with one background `until` loop;
   as a subagent, in the foreground with short repeated `glab ci status` checks, since nothing
   wakes a subagent when a background loop ends. Return only on a final status. A failed job: have a
   `haiku` subagent read its log (`glab ci trace <job-id>`) and return the failing step and the
   error excerpt; then diagnose (`diagnosing-bugs`), fix and push, within Verify's 3-cycle budget,
   before review.
5. **Review** from this branch's directory (worktree or repo), each in its own `general-purpose`
   Agent with `model: "opus"` (the per-call override), returning findings only. Every prompt names
   that directory as the tree to read and the diff to review (`git diff origin/main...HEAD` run
   there): review skills otherwise default to the main checkout, which is on `main` when the work
   sits in a worktree. First `simplify`, briefed with the acceptance items (tickets, plan or goal):
   text an item requires stays, even a repeat. It also returns the list of edits it made (it edits
   the tree, so the reviews read the simplified code). Then, in parallel, one Agent each for
   `code-review` at `high <MR iid>` (the MR target pins it to this diff), `security-review` and
   `ponytail:ponytail-review`. Done when all four have returned findings or `none`, and each
   names files from `git diff --name-only origin/main...HEAD`: a review that read another tree is
   void; rerun it with the tree named.
6. **Fix** every real finding, or dismiss it with a reason. When `simplify` edited files, rerun
   Verify's lint and tests and revert any edit that breaks them. Then commit and push. A fix that
   changes the approach or scope significantly goes into the plan too (steps, Revision Log
   entry and ticket comment, as `run-plan` does). Post one unthreaded note on the MR
   (`glab mr note <iid> -m ...`) covering the findings left unfixed, dismissals included, the
   `assess-task` verdicts and the **assessed sha**, never the current head (`finish-task`'s Assess
   step decides whether they still hold) and the commits since the assessed sha that were review
   fixes. A run where every finding is fixed ends here.

Report the MR URL, findings fixed and dismissed, and anything left for the user. Merging and
cleanup belong to `finish-task`.
