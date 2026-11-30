---
name: deliver
description: Deliver Jira tickets or an idea end-to-end — plan, implement, draft MR, code and security review, fixes.
disable-model-invocation: true
argument-hint: "<TICKET-KEY>... | <idea>"
---

# Deliver

Take one or more Jira tickets, or an idea, to a reviewed draft MR. Stops before merge; merging and
branch cleanup are a separate workflow.

Delegate to existing skills at each step instead of restating them: `atlassian-cli` (all Jira
reads/writes), `write-jira-ticket`, `tdd`, `pr`, `code-review`, `security-review`.

## Input

`$ARGUMENTS` is ticket keys (e.g. `AIAP-2652 AIAP-2653`) or a free-text idea.

- **Ticket keys**: fetch each with `atlassian-cli` (site `sgtechstack.atlassian.net`) and state its
  title before starting. Ambiguous reference: ask.
- **Idea**: draft the ticket with `write-jira-ticket`, create it with `atlassian-cli` (ask for the
  project and parent epic if the repo gives no hint), then continue with its key.

Two or more tickets: give each its own worktree and run steps 1–5 per ticket in parallel, one
subagent each, working inside its worktree. Create worktrees outside the sandbox:

```sh
git fetch origin main
git worktree add --no-track -b <branch> .claude/worktrees/<slug> origin/main
```

One ticket: `git checkout -b <branch> --no-track origin/main` in the current checkout.

Branch: `<type>/<key-lowercase>-<slug>`, type ∈ `feat|fix|refactor|chore|perf|security`, derived from
what the ticket does, issue type only as fallback (same rules as `work-on` Phase 3).

## Steps

1. **Start** — transition each ticket to `In Progress` (`atlassian-cli`); create its branch/worktree.
2. **Plan** — if the ticket already gives enough implementation detail, skip. Otherwise read the repo,
   draft a short plan (files to change, approach, tests), and post it as a comment on the ticket.
   Continue without waiting for approval; the user can interrupt.
3. **Implement** — use `tdd` where possible, at pre-agreed seams. Typecheck and run single test files
   regularly; run lint and the full test suite once at the end. Done when lint, typecheck and tests
   all pass. Commit with Conventional Commits, `(<KEY>)` in the title. Leave version bumps to the
   release MR.
4. **Draft MR** — use the repo's `.gitlab/merge_request_templates/` template if present, else the
   `pr` skill's. The description links the specific ticket (the subtask, not its parent) and shows
   sample CLI output when CLI behavior changed. Create it as a draft, no template-review pause
   (`glab mr update <iid> --draft` if `pr` does not set it).
5. **Review** — from the worktree/repo directory: run `code-review` at `high`, then `security-review`.
6. **Fix** — fix every real finding; each is fixed or dismissed with a reason. Commit, push, and post
   one unthreaded note on the MR (`glab mr note <iid> -m ...`) listing findings and what changed.

## Report

One line per ticket: key, MR URL, findings fixed/dismissed, anything left for the user.
