---
name: start-task
description: Start work on Jira tickets or an idea: branch, plan, approval, then execute-plan.
disable-model-invocation: true
argument-hint: "<TICKET-KEY>... | <idea>"
---

# Work on

Take Jira tickets (any project) or an idea to an approved plan on its own branch, then hand off to
`execute-plan`. `$ARGUMENTS` is ticket keys (`AIAP-2652 JS-5746`) or a free-text idea.

## Steps

1. **Ticket.** Done when you can state each ticket's title, type and description.
   - Keys: fetch with `atlassian-cli` (site `sgtechstack.atlassian.net`). Not found: stop and
     report. Ambiguous reference: ask.
   - Idea: draft the ticket with `write-jira-ticket`, create it with `atlassian-cli` (ask for the
     project and parent epic when the repo gives no hint), then continue with its key.
2. **In Progress.** Transition the ticket with `atlassian-cli`; a failure warns and continues.
3. **Branch.** Done when `<type>/<key-lowercase>-<slug>` is checked out, created by:

   ```sh
   git fetch origin main
   git checkout -b <branch> --no-track origin/main
   ```

   - `<type>` is one of `feat|fix|refactor|chore|perf|security`, the set `pr` maps to changelog
     categories; docs, tooling and config work is `chore`.
   - Read the type from what the ticket does: correcting a failure is `fix`, even on a Story. Use
     the issue type (Bug→`fix`, Story/Task/Epic→`feat`, Sub-task→its parent's type, other→`chore`)
     when the text gives no signal. Ask when the two disagree.
   - `<slug>`: summary lowercased, non-alphanumerics → `-`, collapsed, at most 50 chars cut at a
     hyphen.
   - Branch exists: compare it with `origin/main` (ahead/behind), report, offer to switch to it.
4. **Plan.** Read the repo, then write the plan in the format of [plan-format.md](plan-format.md).
   A vague ticket, or one with several plausible approaches, gets 1–3 questions first (two rounds
   at most; "just plan it" skips them).
5. **Approve.** Print the plan and wait for an explicit yes; revise and re-present until it
   arrives. Then save it to `plans/NNN-<slug>.md` (`<app>/plans/` when the work sits in one app;
   `NNN` is the next number there).
6. **Hand off.** Invoke `execute-plan` with the saved plan path and the ticket key.

## Several tickets

Give each ticket its own worktree (`git worktree add --no-track -b <branch>
.claude/worktrees/<slug> origin/main`, outside the sandbox). Run steps 1–5 per ticket in the main
session so each plan gets your approval, then run step 6 for all tickets in parallel subagents.
