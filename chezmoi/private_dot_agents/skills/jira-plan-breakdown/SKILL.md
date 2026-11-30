---
name: jira-plan-breakdown
description: Break a plan, spec or conversation into Jira tickets (parent + subtasks, blocking links) and publish them.
disable-model-invocation: true
argument-hint: "[plan-path | TICKET-KEY | spec] [--epic EPIC-KEY]"
---

# Jira plan breakdown

Turn a plan into Jira tickets: slice it, get your approval, publish with parent links and blocking
edges. Jira site `sgtechstack.atlassian.net`; all Jira writes go through `atlassian-cli`.

`$ARGUMENTS`: a plan/spec path, a Jira key, or nothing (use the conversation); `--epic` names the
epic to file under (ask for project and epic when neither it nor the source gives one).

## Steps

1. **Source** — read the plan, spec or ticket (fetch keys with `atlassian-cli`). Done when you can
   state the goal in one sentence.
2. **Draft** — follow steps 1–4 of `~/.agents/skills/to-tickets/SKILL.md` (tracer-bullet slices,
   blocking edges, quiz you until approved); it is user-invoked, so read the file rather than
   invoking it. Draft with `write-jira-ticket`'s structure. Each subtask is self-contained: an
   engineer or agent can do it from that ticket alone, with the context, what to build, the
   decisions that constrain it and acceptance criteria written into the ticket. Reading the parent
   is allowed only for shared background, and the subtask names that dependency. Sibling tickets
   are never required reading (no "see above", no draft numbering); a blocking edge states what
   the blocker delivers, not just its key.
3. **Shape** — pick the parent by source:
   - Plan or spec, no ticket → one parent `Task` under the epic, slices as `Sub-task`s of it.
   - Existing Task/Story → slices as `Sub-task`s of it; do not edit it otherwise.
   - Existing Epic → slices as `Story`s under it.
4. **Publish** in dependency order (blockers first), one explicit command per ticket:

   ```sh
   bash <atlassian-cli skill dir>/scripts/jira-write-description.sh create \
     --project <P> --type <Type> --summary "<title>" --md <file.md> --parent <KEY> \
     --label ready-for-agent
   ```

   (The helper ships with the `atlassian-cli` skill and converts Markdown→ADF; never pass raw
   `--description`.) Then one command per blocking edge, no loops and no `--from-csv` (both fail):

   ```sh
   acli jira workitem link --out <BLOCKER> --in <BLOCKED> --type Blocks
   ```

   Priority is only settable via `--from-json`; set it when the source states one.
5. **Audit** — done when:
   - each subtask passes the cold-read test: read alone, with at most its parent, you can start
     work; if not, add the missing context;
   - every ticket carries `ready-for-agent`;
   - descriptions cite real keys, not draft numbers (fix with `jira-write-description.sh edit`);
   - links match the prose, with no speculative blockers (a docs ticket usually blocks on nothing).

## Report

Table: key, title, blocked by, URL; plus the parent and epic.
