# Plan template

`run-plan` parses the `## Step N [STATUS]: Title` headers; keep them exactly. Only the Summary and
the steps are required.

````markdown
# Plan: <ticket summary or goal> (<KEY>[, <KEY>...])

**Status: DRAFT**

## Summary

<What and why, one paragraph. A `fix` plan adds "Behaviour to keep: ..." naming what must not change.>

## Step 1 [PENDING]: <Prefactor, when the change needs one>

<Make the change easy first.>

Done when: `<command>` → <expected result>.

## Step 2 [PENDING]: <Slice: the behaviour it makes work>

Covers: AC1. Follow the pattern in `<file>`.

<Failing test, then code, at a named seam.>

Done when: `<command>` → <expected result>.
````

## Optional sections

Add each only when the condition after its name holds, in this order, between Summary and the
steps (Revision Log and Verification go after them):

- `## Context the repo doesn't show`: a decision, environment detail or gotcha the code cannot
  reveal. Each claim about another system cites its source (handler `file:line`, ticket comment,
  doc) or reads "unverified"; an uncited claim is a guess the implementer will act on.
- `## Seams`: code work with tests. List `- <seam, highest first>: <what a test here catches, what
  it misses>`, preferring the highest seam that reproduces the behaviour; docs- or config-only work
  has none.
- `## Trust boundary`: the change acts with credentials or merge rights on input someone else
  controls (an MR branch, a ticket, a user's repo). List who controls the input, what the action
  trusts about it (a green pipeline, a label, a file name) and the check that replaces that trust.
- `## Out of Scope`: a boundary or constraint is not obvious from the Summary.
- `## Key files`: a file or pattern to follow, one bullet each with its purpose; not an exhaustive
  list. Required when several units run in parallel, since `start-task` serialises plans whose Key
  files overlap.
- `## Open Questions`: the plan cannot settle something alone; the section is gone before approval.
- `## Design Decisions`: a real choice exists. A table of option, description, chosen/rejected with
  reason.
- `## Revision Log`: drift happens; `run-plan` creates it on the first entry.
- `## Verification`: whole-change checks go beyond the steps' `Done when`: commands and manual
  checks.

## Writing the steps

- Steps are vertical slices (tracer bullets): each is one behaviour, test then code at a seam the
  user confirms at approval, with the `tdd` skill. Each step pairs its test with its code.
- `Done when:` is a command and the result that shows the step works; the step's report quotes that
  output as evidence. `Covers: AC<n>` names the ticket acceptance criteria (numbered in order;
  `<KEY> AC<n>` when the plan has several tickets) the step delivers; every criterion is covered by
  some step.
- A term the plan settles, or a hard-to-reverse decision, is written down in the step that
  introduces it, with the `domain-modeling` skill's formats for `GLOSSARY.md` and ADRs.
- Point at code, not into it: name the file whose pattern to follow, and give a signature only for a
  new public interface. Snippets go stale.
- A risky step (migration, deletion, external call) adds one line on how to rerun or roll it back.
- Statuses: `[PENDING]`, `[IN PROGRESS]`, `[DONE]`. Top-level: `DRAFT`, `IN PROGRESS`, `COMPLETE`.
