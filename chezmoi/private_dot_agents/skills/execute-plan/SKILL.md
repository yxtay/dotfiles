---
name: execute-plan
description: Execute a plan file from plans/ step by step, verify, then commit, open an MR, review and fix. Use when asked to execute, implement or carry out a plan, or after start-task approves one.
argument-hint: "<plan-path> [TICKET-KEY]"
---

# Execute plan

`$ARGUMENTS`: the plan path (template: `start-task`'s `plan-template.md`) and optionally the
ticket key (else take it from the branch name or plan title).

## 1. Parse

Read the plan: title, Summary, Files table, steps (`## Step N [STATUS]: Title`, each running to the
next `## Step`, `## Revision Log` or `## Verification`), Revision Log, Verification. Steps marked
`[DONE]` are skipped, so an interrupted run resumes where it stopped.

## 2. Execute steps

Take the non-`[DONE]` steps one at a time, in order:

1. Mark the step and the plan `[IN PROGRESS]`; save the file. A step found `[IN PROGRESS]` on
   resume has partial edits: read `git status` and `git diff` for the subagent's brief.
2. Delegate the step to a fresh `general-purpose` subagent (when you run inside a subagent
   yourself, do the step inline with the same report).
   - **Brief:** the Summary, Context the repo doesn't show, Seams, Files table, Design Decisions,
     Out of Scope, Revision Log, the step, and your digest of earlier steps' reports (files touched,
     tests added).
   - **Work:** read the code first; implement the step with the `tdd` skill at the plan's seams;
     typecheck and run single test files as it goes, leaving the full suite to Verify. A `fix` plan
     starts by building a tight failing feedback loop, and its regression test sits at the seam
     that reproduced it. Never edit, delete or skip a test to get it green; a test that looks wrong
     goes in the report.
   - **Report:** (a) what changed and which tests ran, with the step's `Done when` command and its
     output as evidence; (b) separately, whether anything changed the step's approach, scope or
     location versus the plan.
3. Fix any failure the subagent reports as unresolved, yourself or with another subagent.
4. Drift reported in (b): rewrite the affected steps, Files table or Design Decisions to match what
   was built and append a Revision Log entry (what changed, why). No drift: update only the status.
5. Mark the step `[DONE]`; save the file. You are the plan file's only writer. Then commit the
   step's work and the plan, and push (Conventional Commits, `(<KEY>)` in the title; bump versions
   only in the release MR).

## 3. Verify

Done when all of these hold:

- the plan reads as what was built, since it feeds the MR description;
- every acceptance item in the ticket (and its subtasks) maps to something in the diff, judged by a
  read-only reviewer subagent (agents grade their own work too kindly) given only the ticket and
  `git diff origin/main...HEAD`, with the plan's `Covers:` tags as a cross-check; an unmatched item
  is fixed, or the MR description says why it is out of scope;
- no test was weakened: list test files changed or deleted against `origin/main` and grep the diff
  for added `skip`, `only` or `xfail`; each removal or skip is justified in the MR description;
- when runtime behaviour changed, the app was run with the `run` skill and the evidence (command
  and output, or a screenshot) goes in the MR description;
- the diff stays reviewable: over about 400 changed lines, flag it and offer to split the work
  through `jira-plan-breakdown`;
- the plan's Verification section, lint, typecheck and the full test suite pass. Fix failures
  through subagents for at most 3 cycles, then report what still fails.

Then set the plan `COMPLETE`.

## 4. Ship

1. **Commit** and push anything left over from Verify, with the same conventions.
2. **MR.** Use the repo's `.gitlab/merge_request_templates/` template if present, else the
   `pr` skill with the plan path, the ticket key (the subtask, not its parent) and a request to
   skip its template-review pause. Add sample CLI output to the description when CLI behaviour
   changed. Open it ready for review (`glab mr update <iid> --ready` if it opened as a draft).
3. **Pipeline.** Poll the MR's pipeline until it finishes. A failed job: read its log
   (`glab ci trace <job-id>`), fix and push, within the same 3-cycle budget as Verify, before review.
4. **Review** from this branch's directory (worktree or repo): `code-review` at `high`, then
   `security-review`.
5. **Fix** every real finding, or dismiss it with a reason, then commit and push. A fix that
   changes the approach or scope significantly goes into the plan too (steps, Files table, Revision
   Log entry), in the same commit. Post one unthreaded note on the MR
   (`glab mr note <iid> -m ...`) covering the findings left unfixed, dismissals included; a run
   where every finding is fixed ends here.

Report the MR URL, findings fixed and dismissed, and anything left for the user. Merging and
cleanup belong to `finish-task`.
