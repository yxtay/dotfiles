# Sessions and shell history brief

You get `START_DATE` (local `YYYY-MM-DD`), `START` and `END` (UTC ISO, the window). Summarise my
work in that window from coding-agent sessions and shell history. Return only per-workspace task
bullets: intent from the session diaries, plus the shell commands that matter. No raw output.

The cass index may have just ended with a partial-scan warning (exit 9); sessions still load.

## Sessions

1. List the sessions:

   ```sh
   cass sessions --since "<START_DATE>" --limit 1000 --json \
     | jq '[.sessions[]
         | .modified //= .ended_at
         | select(.path | contains("/subagents/") | not)
         | select(.human_turns > 1)
         | select(.modified >= "<START>" and .modified <= "<END>")
         | {path, workspace, agent, title, modified, message_count}]'
   ```

   `.modified //= .ended_at` is for opencode sessions, whose `modified` is null.

   If empty, report "No cass sessions found" and continue.

2. `title` is only the first prompt, so read the cass-memory diaries for intent. Load them all
   once, skipping unparseable files:

   ```sh
   for f in ~/.local/share/cass-memory/diary/diary-*.json; do
     jq -c . "$f" 2>/dev/null || true
   done | jq -s '[.[] | {sessionPath, timestamp, accomplishments, decisions}]'
   ```

   Match each session by `sessionPath`; use the diary only if its `timestamp` is not older than
   the session's `modified` (both ISO UTC).

3. No match (session predates the hook, or was resumed since): run
   `cm diary "<path>" --save --json` (about 15-20 s, one LLM call) and read the same fields.
   Run these in batches of at most 10 in parallel; if more than 40 sessions need a fresh diary,
   generate 40 (highest `message_count` first) and note the rest as skipped.

4. Skip sessions with no changes (exploration only).

## Shell history

```sh
ATUIN_SESSION=$(atuin uuid) atuin search --after "<START>" --before "<END>" \
  --format "{time} {directory} {command}" --limit 5000 2>/dev/null
```

- **Keep**: `git`, `brew`, `gh`, `ssh`, `docker`, `uv`, `npx`, `databricks`, `aws`, `az`,
  `claude`, `pre-commit`, `chezmoi`, and any command with file paths or flags.
- **Drop**: bare `ls`, `cat`, `cd`, `echo`, `pwd`, `which`, `man`, `history`, `atuin` with no args.
- **Deduplicate**: collapse repeated identical or near-identical commands; keep only the last
  successful variant when a command was retried.

## Report

- Group by workspace, in chronological order; one bullet per distinct task, at most 12 words.
- Keep only items whose timestamp falls inside `START`..`END`; list items you cannot date under
  a final `Undated` heading.
- Take each workspace from the cwd in the shell history; a cass `workspace` label can name a
  different repo than the session ran in.
- Note any Jira keys (`[A-Z][A-Z0-9]+-[0-9]+`) and MR or PR numbers seen in commands, branch
  names, commit messages or diaries.
- End with one line on anything skipped or unavailable.
