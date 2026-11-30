---
name: work-on
description: Start work on Jira tickets or an idea — branch, plan, approval, then execute-plan.
disable-model-invocation: true
argument-hint: "<TICKET-KEY>... | <idea>"
---

# Work on

Take Jira tickets (any project) or an idea from start to an approved plan, then hand off to
`execute-plan`.

`$ARGUMENTS` is ticket keys (e.g. `AIAP-2652 JS-5746`) or a free-text idea.

## Steps

1. **Ticket** — done when you can state each ticket's title, type and description.
   - Keys: fetch with the `atlassian-cli` skill (site `sgtechstack.atlassian.net`). Not found: stop
     and report. Ambiguous reference: ask.
   - Idea: draft the ticket with `write-jira-ticket`, create it with `atlassian-cli` (ask for the
     project and parent epic when the repo gives no hint), then continue with its key.
2. **Transition** the ticket to `In Progress` (`atlassian-cli`). A failure warns and continues.
3. **Branch** — `<type>/<key-lowercase>-<slug>`, created by:

   ```sh
   git fetch origin main
   git checkout -b <branch> --no-track origin/main
   ```

   - `<type>` ∈ `feat|fix|refactor|chore|perf|security` (the `pr` skill maps these to changelog
     categories). Docs, tooling and config work is `chore`.
   - Pick the type from what the ticket does: a failure being corrected is `fix`, even on a Story.
     Fall back to the issue type (Bug→`fix`, Story/Task/Epic→`feat`, Sub-task→its parent's type,
     other→`chore`) only when the text gives no signal. Ask only when the two disagree.
   - `<slug>`: summary lowercased, non-alphanumerics → `-`, collapsed, at most 50 chars cut at a
     hyphen.
   - Branch exists: compare it with `origin/main` (ahead/behind), report, offer to switch to it.
   - Several tickets: one worktree each (`git worktree add --no-track -b <branch>
     .claude/worktrees/<slug> origin/main`, outside the sandbox); run steps 4–5 per ticket in the
     main session, then run step 6 once for all tickets in parallel.
4. **Plan** — read the repo, then write the plan using [plan-format.md](plan-format.md). When the
   ticket is vague or has several plausible approaches, ask 1–3 questions first (two rounds at most;
   "just plan it" skips them).
5. **Approve** — print the plan and wait for an explicit yes. Revise and re-present until approved.
   Then save it to `plans/NNN-<slug>.md` (app-local `<app>/plans/` when the work sits in one app;
   `NNN` is the next number in that directory).
6. **Hand off** — invoke `execute-plan` with the saved plan path and the ticket key.
