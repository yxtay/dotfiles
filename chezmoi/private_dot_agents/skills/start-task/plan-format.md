# Plan format

`execute-plan` parses the `## Step N [STATUS]: Title` headers; keep them exactly.

````markdown
# Plan: <ticket summary> (<KEY>)

**Status: DRAFT**

## Summary

<What and why, one paragraph.>

## Seams

- <Seam, highest first>: <what a test here catches, what it misses>

## Files to Create/Modify

| File | Action | Purpose |
|---|---|---|

## Out of Scope

- <What this plan does not cover>

## Step 1 [PENDING]: <Prefactor, when the change needs one>

<Make the change easy first.>

## Step 2 [PENDING]: <Slice: the behaviour it makes work>

<Failing test, then code, at a named seam.>

## Revision Log

_No revisions yet._

## Verification

<Commands and manual checks that prove it works.>
````

- Steps are vertical slices (tracer bullets): each is one behaviour, test then code at a seam the
  user confirms at approval, with the `tdd` skill. Slices stay vertical; a step never writes all
  the tests first.
- Seams: prefer the highest seam that reproduces the behaviour.
- Docs- or config-only work has no seams: plain step titles.
- Add a `## Design Decisions` table (option, description, chosen/rejected with reason) after Summary
  only when a real choice exists.
- Statuses: `[PENDING]`, `[IN PROGRESS]`, `[DONE]`. Top-level: `DRAFT`, `IN PROGRESS`, `COMPLETE`.
