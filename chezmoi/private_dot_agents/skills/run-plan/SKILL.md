---
name: run-plan
description: Execute an approved plan from plans/ step by step, committing each, then hand off to ship for verify, MR, review and fix. Use after start-task approves a plan, or when asked to execute one.
argument-hint: "<plan-path> [TICKET-KEY]"
---

# Run plan

`$ARGUMENTS`: the plan path (template: `start-task`'s `plan-template.md`) and optionally the
ticket key (else take it from the branch name or plan title; none is fine).

## 1. Parse

Read the plan: title, Summary, Files table, steps (`## Step N [STATUS]: Title`, each running to the
next `## Step`, `## Revision Log` or `## Verification`), Revision Log, Verification. Steps marked
`[DONE]` are skipped, so an interrupted run resumes where it stopped.

## 2. Execute steps

Take the non-`[DONE]` steps one at a time, in order:

1. Mark the step and the plan `[IN PROGRESS]`; save the file. A step found `[IN PROGRESS]` on
   resume has partial edits: read `git status` and `git diff` for the subagent's brief.
2. Do the step inline when it touches at most 2 files and nothing in it runs in parallel (or when
   you run inside a subagent yourself); otherwise delegate it to a fresh `general-purpose` subagent.
   Either way, produce the same report.
   - **Brief:** the Summary, Context the repo doesn't show, Seams, Files table, Design Decisions,
     Out of Scope, Revision Log, the step, and your digest of earlier steps' reports (files touched,
     tests added).
   - **Work:** read the code first; implement the step with the `tdd` skill at the plan's seams;
     typecheck and run single test files as it goes, leaving the full suite to Verify. A `fix` plan
     starts with a tight loop that goes red on the bug, and its regression test sits at the seam
     that reproduced it. Tests stay as written: one that looks wrong goes in the report.
   - **Report:** (a) what changed and which tests ran, with the step's `Done when` command and its
     output as evidence; (b) separately, whether anything changed the step's approach, scope or
     location versus the plan.
3. Fix any failure the subagent reports as unresolved, yourself or with another subagent.
4. Drift reported in (b): rewrite the affected steps, Files table or Design Decisions to match what
   was built and append a Revision Log entry (what changed, why). No drift: update only the status.
5. Mark the step `[DONE]`; save the file. You are the plan file's only writer. Then commit the
   step's work and the plan, and push (Conventional Commits, `(<KEY>)` in the title when there is a
   key; bump versions only in the release MR).

## 3. Ship

Invoke `ship` with the plan path and the ticket key. It verifies the whole diff against the ticket
(or the plan's `Done when` lines), opens the MR, watches the pipeline, reviews and fixes.
