---
name: ship
description: Verify finished work on a branch, then commit, open an MR, watch the pipeline, review and fix. Use when a branch's work is done.
argument-hint: "[<plan-path>] [TICKET-KEY...]"
---

# Ship

Take finished work on the current branch to a reviewed, green MR. `$ARGUMENTS`: the plan path and
the ticket keys, both optional (the keys fall back to the branch name or plan title).

**Acceptance source**, in order: the tickets and their subtasks; else the plan's `Done when` lines and
`Verification`; else the goal the user stated in this conversation. Name it in one line before
starting.

## 1. Verify

Done when all of these hold:

- when a plan exists, it reads as what was built, since it feeds the MR description;
- every acceptance item maps to something in the diff, judged by a read-only reviewer subagent
  given only the acceptance source and `git diff origin/main...HEAD` (an author grades its own work
  too kindly) and run with `model: "opus"`, with the plan's `Covers:` tags as a cross-check; an
  unmatched item is fixed, or the MR description says why it is out of scope;
- no test was weakened: list test files changed or deleted against `origin/main` and grep the diff
  for added `skip`, `only` or `xfail`; each removal or skip is justified in the MR description;
- when runtime behaviour changed, the app was run with the `run` skill and the evidence (command
  and output, or a screenshot) goes in the MR description;
- the diff stays reviewable: over about 400 changed lines, flag it and offer to split the work
  (through `jira-plan-breakdown` when tickets are in use);
- the plan's Verification section (if any), lint, typecheck and the full test suite pass. Run them
  in a subagent that returns only pass or fail and each failure's first error. Fix failures for at
  most 3 cycles (subagents for non-trivial ones), then report what still fails.

Then set the plan `COMPLETE` when there is one.

## 2. Ship

1. **Commit** and push anything uncommitted (Conventional Commits, `(<KEY>[, <KEY>...])` in the title
   when there are keys; bump versions only in the release MR).
2. **MR.** Use the repo's `.gitlab/merge_request_templates/` template if present, else the
   `pr` skill with the plan path (if any), the ticket keys (each subtask, not its parent) and a
   request to skip its template-review pause. Add sample CLI output to the description when CLI
   behaviour changed. Open it ready for review (`glab mr update <iid> --ready` if it opened as a
   draft).
3. **Pipeline.** Wait for the MR's pipeline with one background `until` loop, not repeated polls.
   A failed job: have a `haiku` subagent read its log (`glab ci trace <job-id>`) and return the
   failing step, the error excerpt and the likely cause; then fix and push, within Verify's
   3-cycle budget, before review.
4. **Review** from this branch's directory (worktree or repo). Spawn one `general-purpose` Agent
   with `model: "opus"` (the per-call override; nested reviewers inherit it) to run `code-review` at
   `high`, then `security-review`, and return the findings only.
5. **Fix** every real finding, or dismiss it with a reason, then commit and push. A fix that
   changes the approach or scope significantly goes into the plan too (steps, Revision Log
   entry), in the same commit. Post one unthreaded note on the MR
   (`glab mr note <iid> -m ...`) covering the findings left unfixed, dismissals included; a run
   where every finding is fixed ends here.

Report the MR URL, findings fixed and dismissed, and anything left for the user. Merging and
cleanup belong to `finish-task`.
