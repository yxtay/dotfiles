---
name: update-summary
description: Standup digest from cass sessions, atuin, GitLab MRs, GitHub PRs and Jira, grouped by repo. Supports date ranges and project filters.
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
- **Source**: `--hindsight` reads sessions from Hindsight instead of cass and the cass-memory
  diaries (trial; same output).

## Steps

Execution order: `1 → 2 → 3 → 4`

**Chunking**: if the range spans more than 7 days, split into weekly sub-ranges and run
`1 → 2 → 3` independently for each week (weeks in parallel), then merge all per-week syntheses
before step 4. For ranges ≤ 7 days, process in a single pass.

1. **Gather** — one call covers the local-timezone UTC window, the cass index refresh, GitLab MRs
   (authored and approved), GitHub PRs and Jira tickets (transitioned and created):

   ```sh
   scripts/gather.sh <start-date> <end-date>   # relative to this skill's base directory
   ```

   It prints one JSON object:
   - `window.start` / `window.end` — the UTC bounds for step 2.
   - `index_exit` — `0` is a full scan. `9` is a partial scan: completed work is retained and
     sessions load. It persists on old Claude project files that cass flags `source_changed`
     (cause unknown), so treat it as normal. Run `cass index --full` only if `cass health --json`
     reports `not_initialized`; for any other value note "cass unavailable" and run step 2 without
     sessions.
   - `mrs` — deduplicated by `(iid, project_path)`; match `project_path` to session `workspace`s
     during synthesis; unmatched MRs go under `Other`.
   - `prs` — GitHub PRs I authored and updated in the range; match `repo` to `workspace`s the same
     way.
   - `jira` — `status` is the ticket's current status, which may be later than the transition in
     the range. A ticket in both lists keeps both kinds. Jira errors print to stderr; read them,
     since a rejected field or expired login otherwise reads as "no tickets".

   An empty list means the source was missing, logged out or had nothing in the range.

2. **Load sessions and shell history** in one `haiku` subagent per pass, run in the background,
   that returns only per-workspace task bullets. Brief it with the absolute path of this skill's
   `subagent-prompt.md` plus `START_DATE` (the local start date), `START` and `END` from
   `window`. If the subagent cannot be spawned, follow that file inline. With `--hindsight`, use
   `subagent-prompt-hindsight.md` instead and ignore `index_exit`.

3. **Synthesize** — sessions are returned in chronological order. Group by `workspace` yourself
   during synthesis, keeping that order within each group. Extract every distinct concrete task or
   change per repo, one bullet per logical task, deduplicated across all sources:
   - Session summaries supply intent; shell history fills gaps.
   - `mrs` and `prs` add merge/review activity and verified numbers.
   - `jira` adds ticket titles and outcomes.

   **References** — cite the Jira ticket. Take keys matching `[A-Z][A-Z0-9]+-[0-9]+` from MR
   titles, `source_branch`, diary text, commit messages in shell history and `jira`, and end the
   task with `(KEY)`; several tickets are comma-separated. A task with no key ends with `!<iid>`
   (GitLab) or `#<n>` (GitHub). Every key comes from the loaded data; Jira is queried only in
   step 1. A `jira` ticket that matches no task goes under `Other` as `<verb> <summary> (KEY)`:

   | Ticket                        | Verb   |
   |-------------------------------|--------|
   | kind `created`                | File   |
   | status `Done…` or `Won't Do…` | Close  |
   | status `In Progress`          | Start  |
   | any other status              | Update |

4. **Output** — fenced code block only. One bullet per task ≤12 words.
   Nest sub-tasks one level deep only when genuinely distinct. Skip exploration-only sessions.
   Terminals don't wrap lines inside a code fence, so long lines get clipped. Aim for lines of
   about 90 characters or fewer, indent included (a guideline, not a hard limit). When asked for
   more detail, add sub-bullets rather than lengthening a bullet.
   The reference counts toward the 12 words and the line width.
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
