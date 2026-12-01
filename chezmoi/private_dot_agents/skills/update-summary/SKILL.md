---
name: update-summary
description: Standup digest from cass session index + atuin + GitLab MRs, grouped by repo. Supports date ranges and project filters.
disable-model-invocation: true
argument-hint: "[<date-or-range>] [--project <pattern>]"
---

# Update Summary

## Argument parsing

Parse `$ARGUMENTS` (order-independent):

- **Date / range**:
  - `YYYY-MM-DD` — single date
  - `YYYY-MM-DD:YYYY-MM-DD` — inclusive ISO range
  - `past N days/weeks`, `last week` — relative natural language; resolve against yesterday's date
  - `this sprint` / `past sprint` — 2-week window ending yesterday / ending 14 days ago
  - Default (no date arg): yesterday
  - Reject with an error if end < start or the expression is unrecognisable.
- **Project filter**: `--project <pattern>` or `-p <pattern>` —
  case-insensitive substring matched against `workspace`.

## Steps

Execution order: `[1 ‖ 2] → [3 ‖ 4 ‖ 5 ‖ 6] → 7 → 8`

**Chunking**: if the range spans more than 7 days, split into weekly sub-ranges and run
`[3 ‖ 4 ‖ 5 ‖ 6] → 7` independently for each week, then merge all per-week syntheses before step 8.
For ranges ≤ 7 days, process in a single pass.

1. **Resolve dates** — interpret dates in the local timezone. Get the offset with:

   ```sh
   date +%z   # e.g. +0800
   ```

   Then produce UTC equivalents for midnight-to-midnight of the resolved date(s):
   `start = <start-date>T00:00:00<offset>` converted to UTC
   `end   = <end-date>T23:59:59<offset>` converted to UTC
   Use these UTC values in all subsequent queries.

2. **Refresh cass index**:

   ```sh
   cass index --json --no-progress-events >/dev/null
   ```

   Incremental; run `cass index --full` only if `cass health --json` reports `not_initialized`.
   If cass is missing or the index fails, note "cass unavailable" and continue with steps 4–6.

3. **Load sessions**:

   ```sh
   cass sessions --since "<start-date>" --limit 1000 --json \
     | jq '[.sessions[]
         | select(.path | contains("/subagents/") | not)
         | select(.human_turns > 1)
         | select(.modified >= "<start>" and .modified <= "<end>")
         | {path, workspace, agent, title, modified, message_count}]'
   ```

   `title` is only the first prompt, so read the cass-memory diary to get intent. The
   `cm hook session-end` SessionEnd hook saves one per session to
   `~/.local/share/cass-memory/diary/diary-*.json`. Load them all once, skipping unparseable
   files:

   ```sh
   for f in ~/.local/share/cass-memory/diary/diary-*.json; do
     jq -c . "$f" 2>/dev/null || true
   done | jq -s '[.[] | {sessionPath, timestamp, accomplishments, decisions}]'
   ```

   Match each session by `sessionPath`; use the diary only if its `timestamp` is not older than
   the session's `modified` (both ISO UTC).

   No match (session predates the hook, or was resumed since): run
   `cm diary "<path>" --save --json` (about 15-20 s, one LLM call) and read the same fields.
   Run these in batches of at most 10 in parallel; if more than 40 sessions need a fresh
   diary, generate 40 (highest `message_count` first) and note the rest as skipped. Skip
   sessions with no changes (exploration only). Group by `workspace` during synthesis.

   If `sessions` is empty, note "No cass sessions found for `<range>`" and continue.

4. **Load shell history** (`dangerouslyDisableSandbox: true` — sandbox blocks atuin's sqlite
   permission fix) — run:

   ```sh
   ATUIN_SESSION=$(atuin uuid) atuin search --after "<start>" --before "<end>" \
     --format "{time} {directory} {command}" --limit 5000 2>/dev/null
   ```

   - **Keep**: `git`, `brew`, `gh`, `ssh`, `docker`, `uv`, `npx`, `databricks`, `aws`, `az`,
     `claude`, `pre-commit`, `chezmoi`, and any command with file paths or flags.
   - **Drop**: bare `ls`, `cat`, `cd`, `echo`, `pwd`, `which`, `man`, `history`, `atuin` with no args.
   - **Deduplicate**: collapse repeated identical or near-identical commands; keep only the last
     successful variant when a command was retried.

5. **Load GitLab MRs** — skip entire step if `glab` is not installed. Use the pinned
   hostname `sgts.gitlab-dedicated.com`. Run two global queries (no cwd needed):

   ```sh
   # Note: -f flags force POST (404); embed params in URL for GET.
   # MRs authored by me
   HOST=sgts.gitlab-dedicated.com
   glab api --hostname "$HOST" \
     "/merge_requests?scope=created_by_me&state=all&created_after=<start>&created_before=<end>" \
     2>/dev/null \
     | jq '[.[] | {iid, title, source_branch, web_url, state, role: "author",
         project_path: .references.full}]'

   # MRs approved by me
   me_id=$(glab api --hostname "$HOST" /user 2>/dev/null | jq -r '.id')
   q="approved_by_ids[]=$me_id&state=merged&created_after=<start>&created_before=<end>"
   glab api --hostname "$HOST" "/merge_requests?$q" 2>/dev/null \
     | jq '[.[] | {iid, title, source_branch, web_url, state, role: "approved",
         project_path: .references.full}]'
   ```

   Deduplicate by `(host, iid, project_path)`. Use `project_path` to match MRs to session `workspace`s
   during synthesis; unmatched MRs go under `Other`.

6. **Load Jira transitions** — skip entire step if `acli` is not installed or not authenticated.
   List tickets I moved to a new status in the range. JQL reads dates in Jira's timezone, so use
   the local dates here, not the UTC values:

   ```sh
   acli jira workitem search --limit 100 --json \
     --jql 'status CHANGED BY currentUser() DURING ("<start-date> 00:00", "<end-date> 23:59")' \
     --fields "key,summary,status,parent" 2>/dev/null \
     | jq '[.[] | {key, summary: .fields.summary, status: .fields.status.name,
         parent: .fields.parent.key}]'
   ```

   `status` is the ticket's current status, which may be later than the transition in the range.

7. **Synthesize** — sessions are returned in chronological order. Group by `workspace` yourself during
   synthesis; preserve that chronological order within each group. Extract every distinct concrete
   task or change per repo. Shell history fills gaps; session summaries supply intent. MR data from
   step 5 adds concrete merge/review activity; Jira data from step 6 adds ticket titles and
   outcomes. One bullet per logical task, deduplicated across all
   sources.

   **References** — cite the Jira ticket, not the MR/PR number. Take keys matching
   `[A-Z][A-Z0-9]+-[0-9]+` from MR titles, `source_branch`, diary text and commit messages in shell
   history, and attach each to its task as `(KEY)`; a task with several tickets lists them
   comma-separated. Only a task with no Jira key falls back to `!<iid>` (GitLab) or `#<n>` (GitHub).
   Never list both. Do not look up other tickets in Jira; use only keys already in the data,
   including those from step 6. A step 6 ticket that matches no task goes under `Other` as
   `<verb> <summary> (KEY)`, with the verb taken from its status (for example "Close" for Done).

8. **Output** — fenced code block only. One bullet per task ≤12 words.
   Nest sub-tasks one level deep only when genuinely distinct. Skip exploration-only sessions.
   Terminals don't wrap lines inside a code fence, so long lines get clipped. Aim for lines of
   about 90 characters or fewer, indent included (a guideline, not a hard limit). When asked for
   more detail, add sub-bullets rather than lengthening a bullet.
   Put the reference at the end of the bullet, inside the word and line budget.
   Aggregate all tasks across the entire date range — do not split or label by date.
   Apply `--project` filter: drop repos whose path doesn't contain the pattern;
   omit `Other` when filter is active.

````text
```
- `<repo-path>`
  - <task> (<JIRA-KEY>)
    - <sub-task if distinct>
- `<repo-path-2>`
  - <task without a ticket> (!<iid>)
- Other                ← omitted when --project filter active
  - <task not tied to a repo>
```
````
