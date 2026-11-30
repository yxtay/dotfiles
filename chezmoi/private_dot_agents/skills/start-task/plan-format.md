# Plan format

`execute-plan` parses the `## Step N [STATUS]: Title` headers; keep them exactly.

````markdown
# Plan: <ticket summary> (<KEY>)

**Status: DRAFT**

## Summary

<What and why, one paragraph.>

## Files to Create/Modify

| File | Action | Purpose |
|---|---|---|

## Out of Scope

- <What this plan does not cover>

## Step 1 [PENDING]: RED — failing tests

<Tests to add and the behaviour each pins.>

## Step 2 [PENDING]: GREEN — make them pass

<The production change.>

## Revision Log

_No revisions yet._

## Verification

<Commands and manual checks that prove it works.>
````

- Code changes: test-first steps as above (use the `tdd` skill); iterate RED→GREEN per subsystem.
- Docs- or config-only: plain step titles, no RED/GREEN.
- Add a `## Design Decisions` table (option, description, chosen/rejected with reason) after Summary
  only when a real choice exists.
- Statuses: `[PENDING]`, `[IN PROGRESS]`, `[DONE]`. Top-level: `DRAFT`, `IN PROGRESS`, `COMPLETE`.
