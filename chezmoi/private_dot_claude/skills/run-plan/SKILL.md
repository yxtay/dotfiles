---
name: run-plan
description: Execute an approved plan from its saved plan file step by step, committing each, then ship it. Use after start-task approves a plan, or when asked to execute one.
argument-hint: "<plan-path> [TICKET-KEY...]"
---

# Run plan

`$ARGUMENTS`: the plan path (template: `start-task`'s `plan-template.md`) and optionally the
ticket keys (else take them from the branch name or plan title).

## 1. Parse

Read the plan: title, Summary, steps (`## Step N [STATUS]: Title`, each running to the next
`## Step`, `## Revision Log` or `## Verification`) and whichever optional sections it has (Key
files, Seams, Design Decisions, Revision Log, Verification). Steps marked `[DONE]` are skipped, so
an interrupted run resumes where it stopped.

## 2. Execute steps

Take the non-`[DONE]` steps one at a time, in order:

1. Mark the step and the plan `[IN PROGRESS]`; save the file. A step found `[IN PROGRESS]` on
   resume has partial edits: read `git status` and `git diff` for the subagent's brief.
2. Do the step inline when it is small (at most 3 files, one obvious change) or you already run
   inside a subagent; otherwise delegate it to a fresh `general-purpose` subagent. Either way,
   produce the same report.
   - **Brief:** the plan's sections above the steps, its Revision Log, the step, and your digest
     of earlier steps' reports (files touched, tests added).
   - **Work:** read the code first; implement the step with the `tdd` skill at the plan's seams;
     typecheck and run single test files as it goes, leaving the full suite to Verify. A `fix` plan
     starts with a tight loop that goes red on the bug, and its regression test sits at the seam
     that reproduced it. Tests stay as written: one that looks wrong goes in the report.
   - **Report:** (a) what changed and which tests ran, with the step's `Done when` command and its
     output as evidence; (b) separately, whether anything changed the step's approach, scope or
     location versus the plan.
3. Fix any failure the subagent reports as unresolved with the `diagnosing-bugs` skill, yourself or
   in another subagent.
4. Drift reported in (b): rewrite the affected steps, Key files or Design Decisions to match what
   was built and append a Revision Log entry (what changed, why; the first entry creates the
   section), then comment that entry on each ticket, as `start-task` step 5 does for the plan. No
   drift: update only the status.
5. Mark the step `[DONE]`; save the file. You are the plan file's only writer. Then commit the
   step's work and push (Conventional Commits, `(<KEY>[, <KEY>...])` in the title when there are
   keys; bump versions only in the release MR).

## 3. Ship

Invoke `ship` with the plan path and the ticket keys. It verifies the whole diff against the ticket
and the plan's `Done when` lines, opens the MR, watches the pipeline, reviews and fixes.
