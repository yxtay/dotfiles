# Plan template

`execute-plan` parses the `## Step N [STATUS]: Title` headers; keep them exactly.

````markdown
# Plan: <ticket summary> (<KEY>)

**Status: DRAFT**

## Summary

<What and why, one paragraph. A `fix` plan adds "Behaviour to keep: ..." naming what must not change.>

## Context the repo doesn't show

- <Decision, environment detail or gotcha the code cannot reveal; omit anything findable by reading>

## Seams

- <Seam, highest first>: <what a test here catches, what it misses>

## Files to Create/Modify

| File | Action | Purpose |
|---|---|---|

## Out of Scope

- <What this plan does not cover, and constraints to respect>

## Open Questions

None.

## Step 1 [PENDING]: <Prefactor, when the change needs one>

<Make the change easy first.>

Done when: `<command>` → <expected result>.

## Step 2 [PENDING]: <Slice: the behaviour it makes work>

Covers: AC1. Follow the pattern in `<file>`.

<Failing test, then code, at a named seam.>

Done when: `<command>` → <expected result>.

## Revision Log

_No revisions yet._

## Verification

<Commands and manual checks that prove it works.>
````

- Steps are vertical slices (tracer bullets): each is one behaviour, test then code at a seam the
  user confirms at approval, with the `tdd` skill. Each step pairs its test with its code.
- `Done when:` is a command and the result that shows the step works; the subagent reports that
  output as evidence. `Covers: AC<n>` names the ticket acceptance criteria (numbered in order) the
  step delivers; every criterion is covered by some step.
- Point at code, not into it: name the file whose pattern to follow, and give a signature only for a
  new public interface. Snippets go stale.
- `Open Questions` lists what the plan cannot settle alone. It reads `None.` before approval, since
  `start-task` does not take approval while a question is open.
- A risky step (migration, deletion, external call) adds one line on how to rerun or roll it back.
- Seams: prefer the highest seam that reproduces the behaviour.
- Docs- or config-only work has no seams: plain step titles.
- Add a `## Design Decisions` table (option, description, chosen/rejected with reason) after Summary
  only when a real choice exists.
- Statuses: `[PENDING]`, `[IN PROGRESS]`, `[DONE]`. Top-level: `DRAFT`, `IN PROGRESS`, `COMPLETE`.
