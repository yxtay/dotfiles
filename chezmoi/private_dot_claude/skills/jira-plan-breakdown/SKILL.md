---
name: jira-plan-breakdown
description: Break a plan, spec or conversation into Jira tickets (parent, subtasks, blocking links) and publish them.
disable-model-invocation: true
model: opus
argument-hint: "[plan-path | TICKET-KEY | spec] [--epic EPIC-KEY]"
---

# Jira plan breakdown

Turn a plan into Jira tickets: slice it, get the user's approval, publish with parent links and
blocking edges. Jira site `sgtechstack.atlassian.net`; all Jira writes go through `atlassian-cli`.

`$ARGUMENTS`: a plan/spec path, a Jira key, or nothing (use the conversation); `--epic` names the
epic to file under (ask for project and epic when neither it nor the source gives one).

## Steps

1. **Source.** Read the plan, spec or ticket (fetch keys with `atlassian-cli`). Done when you can
   state the goal in one sentence.
   - A vague source goes through the `grilling` skill until the goal and scope are clear.
   - Work too big for one session: tell the user to run `/wayfinder` first, then stop.
2. **Draft** as tracer bullets: follow steps 1–4 of `~/.agents/skills/to-tickets/SKILL.md` (slices,
   blocking edges, quiz the user until they approve). Read the file; `to-tickets` is user-invoked, so
   invoking it fails. Structure each ticket as `write-jira-ticket` does, and write every subtask to
   pass the cold-read test of step 5:
   - It carries its own context, what to build, constraining decisions and acceptance criteria.
   - Shared background lives in the parent, and the subtask says when to read it.
   - It names behaviour and acceptance criteria, leaving out file paths and code snippets, which
     go stale; it states what is out of scope when an adjacent feature tempts.
   - Siblings are described in plain words, with real keys once they exist; a blocking edge states
     what the blocker delivers, not only its key.
   - A wide refactor (one mechanical change breaking many call sites) goes as expand, then migrate
     batches, then a contract ticket blocked by every batch. When a batch cannot stay green alone,
     the batches share one integration branch and block a final integrate-and-verify ticket.
3. **Shape.** Pick the parent by source:
   - Plan or spec without a ticket: one parent `Task` under the epic, slices as its `Sub-task`s.
   - Existing Task/Story: slices as its `Sub-task`s; the ticket itself stays unchanged.
   - Existing Epic: slices as `Story`s under it.
4. **Publish** in dependency order (blockers first), one explicit command per ticket. Check the
   project's issue-type names first (the sub-task type varies, e.g. `Sub-task` or `Subtask`). A
   failed or interrupted publish resumes: list the parent's children and create only the missing
   tickets.

   ```sh
   bash <atlassian-cli skill dir>/scripts/jira-write-description.sh create \
     --project <P> --type <Type> --summary "<title>" --md <file.md> --parent <KEY> \
     --label ready-for-agent
   ```

   `--label ready-for-agent` goes on leaf tickets (subtasks, or stories under an epic); a grouping
   parent Task takes none.

   The helper ships with `atlassian-cli` and converts Markdown→ADF for the description. Then one
   command per blocking edge (loops and `--from-csv` fail):

   ```sh
   acli jira workitem link create --out <BLOCKER> --in <BLOCKED> --type Blocks --yes
   ```

   Priority is settable only via `--from-json`; set it when the source states one.
5. **Audit.** Done when:
   - each subtask passes the cold-read test: read alone, with at most its parent, you can start
     work; the missing context goes in when you cannot. Judge it with fresh `general-purpose`
     subagents, one per subtask in parallel (an author reads its own tickets too kindly), each given
     only that subtask's text and its parent's, and returning what it could not start without;
   - every leaf ticket this run created carries `ready-for-agent`, and no grouping parent does;
   - descriptions cite real keys instead of draft numbers (fix with `jira-write-description.sh
     edit`);
   - links match the prose, and every blocker is real (a docs ticket usually blocks on nothing).

## Report

Table: key, title, blocked by, URL; plus the parent and epic.
