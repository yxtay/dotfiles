---
name: execute-plan
description: Execute a plan file from plans/ step by step, verify, then commit, open a draft MR, review and fix. Use when asked to execute, implement or carry out a plan, or after work-on approves one.
argument-hint: "<plan-path> [TICKET-KEY]"
---

# Execute plan

`$ARGUMENTS`: the plan path (format: `work-on`'s `plan-format.md`) and, optionally, the ticket key
(else parse it from the branch name or plan title).

## 1. Parse

Read the plan: title, Summary, Files table, steps (`## Step N [STATUS]: Title`, each running to the
next `## Step`, `## Revision Log` or `## Verification`), Revision Log, Verification. Steps marked
`[DONE]` are skipped, which makes an interrupted run resumable.

## 2. Execute steps

Per non-`[DONE]` step, in order, never combined:

1. Mark the step and the plan `[IN PROGRESS]`; save the file.
2. Delegate the step to a fresh `general-purpose` subagent, giving it only the Summary, Files table
   and that step. Ask it to read the code first, implement the step, run the relevant tests until
   green, then report (a) what changed and tests run, and (b) separately, whether anything changed
   the step's approach, scope or location versus the plan.
3. Fix unresolved failures yourself or with another subagent before moving on.
4. If (b) reports drift, rewrite the affected steps, Files table or Design Decisions to match what
   was built and append a Revision Log entry (what changed, why). No drift: change only the status.
5. Mark the step `[DONE]`; save the file. The plan file has one writer: you.

## 3. Verify

Done when the plan is `COMPLETE`, reads as what was built (it feeds the MR description), every
acceptance item in the ticket (and its subtasks) maps to something in the diff, and the plan's
Verification section, lint, typecheck and the full test suite all pass. Fix an unmatched item, or
state in the MR description why it is out of scope. Fix failures through
subagents, re-running, for at most 3 cycles; then report what still fails.

## 4. Ship

1. **Commit** the work and the plan (Conventional Commits, `(<KEY>)` in the title). Leave version
   bumps to the release MR.
2. **Draft MR** — use the repo's `.gitlab/merge_request_templates/` template if present, else the
   `pr` skill, passing the plan path, the ticket key (the subtask, not its parent) and a request to
   skip the template-review pause. Add sample CLI output to the description when CLI behaviour
   changed. Ensure the MR is a draft (`glab mr update <iid> --draft`).
3. **Review** from this branch's directory (worktree or repo): `code-review` at `high`, then
   `security-review`.
4. **Fix** every real finding, or dismiss it with a reason. Commit and push, then post one
   unthreaded note on the MR (`glab mr note <iid> -m ...`) listing findings and changes.

Report: MR URL, findings fixed/dismissed, anything left for the user. Merging and branch cleanup
are out of scope.
