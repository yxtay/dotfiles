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

When two or more steps will be delegated, first spawn one `general-purpose` subagent (it must be
able to save files) to write `<plan path without .md>-notes.md` (same `~/.claude/plans/` directory).
Done when the notes give, for every delegated step, the files it touches, the pattern to follow
and the external docs it needs. Later subagents start from the notes, not from scratch. A resumed
run reuses the notes file when it exists.

Take the non-`[DONE]` steps one at a time, in order:

1. Mark the step and the plan `[IN PROGRESS]`; save the file. A step found `[IN PROGRESS]` on
   resume has partial edits: read `git status` and `git diff` for the subagent's brief.
2. Do the step inline when it is small (at most 3 files, one obvious change) or you already run
   inside a subagent; otherwise delegate it to a fresh `general-purpose` subagent. Either way,
   produce the same report.
   - **Brief:** pointers, not copies: the plan path (the subagent reads the sections above the
     steps and the Revision Log itself), the step number, the notes file, and the earlier
     steps' commits (one per step). Add a digest only of what those do not show. Tell it to send
     its report once, as its final reply, with no wait timers; the caller reads that reply, never
     the subagent's output file (a raw transcript).
   - **Work:** read the notes and the code first and list every place the step must reach
     (callers, tests, fixtures, config, exports); implement it with the `tdd` skill at the
     plan's seams; a shortcut with a known limit gets a `shortcut: <limit>, <when to upgrade>`
     comment; typecheck and run single test files as it goes, leaving the full suite to
     Verify. A `fix` plan starts with a tight loop that goes red on the bug, and its regression
     test sits at the seam that reproduced it. Grep every caller of the function you fix and fix
     the root cause once, in the shared code. The commit message names the confirmed cause. When no
     seam can lock the bug down, report that as a finding: it is the architecture follow-up that
     `improve-codebase-architecture` exists for. Tests stay as written: one that looks wrong goes
     in the report.
   - **Report:** (a) what changed and which tests ran, with the step's `Done when` command and its
     output as evidence; (b) separately, whether anything changed the step's approach, scope or
     location versus the plan; (c) what it skipped or could not check.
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
