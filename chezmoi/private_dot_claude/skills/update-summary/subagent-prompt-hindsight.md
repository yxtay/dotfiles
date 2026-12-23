# Sessions and shell history brief (Hindsight source)

Same job as `subagent-prompt.md`, with the sessions read from Hindsight instead of cass and the
cass-memory diaries. You get `START_DATE`, `START` and `END` as there. Follow that file's
**Shell history** and **Report** sections unchanged; only **Sessions** below differs. Read the
`subagent-prompt.md` next to this file for them.

## Sessions

Hindsight extracts facts from each session once, when it is retained. Each fact carries the
session's `document_id`, its project and repo, and the time it was said.

1. Find the daemon and check it is up:

   ```sh
   API="http://127.0.0.1:$(jq -r '.apiPort // 9077' ~/.hindsight/coding-agent.json)"
   curl -sf -m 10 "$API/health" >/dev/null || echo "hindsight unavailable"
   ```

   If it prints `hindsight unavailable`, say so in the closing line and continue with shell
   history only. Do not start the daemon.

2. Fetch the window's session facts, 200 at a time, until `offset` reaches `total`:

   ```sh
   curl -s -m 30 -G "$API/v1/default/banks/shared/memories/list" \
     --data-urlencode time_field=mentioned_at \
     --data-urlencode "start_date=<START>" --data-urlencode "end_date=<END>" \
     --data-urlencode tags=source:chat \
     --data-urlencode limit=200 --data-urlencode offset=<N> \
     | jq '{total, items: [.items[]
         | {document_id, repo: .metadata.repo, type: .fact_type, at: .mentioned_at, text,
            project: (.tags | map(select(startswith("project:"))) | first)}]}'
   ```

   `time_field=mentioned_at` filters on when it was said, not on when the session was imported.

3. Clean and group:
   - Drop facts whose repo is `unknown` or whose project is `project:llm-subprocess-cwd`.
   - Strip every `REF-ID: chat:<id>` string and trailing `| Where: ... | Involving: ...` metadata.
   - Keep facts that state a change made, a decision or a result; drop background descriptions
     of how something already works.
   - Group by `repo`, then by `document_id`, in chronological order. Skip a session whose
     facts show only exploration and no change.
   - Use `repo` (`owner/name`) as the workspace label; it matches the GitLab `project_path` and
     the GitHub `repo` that step 3 matches against. `observation` facts (consolidated across
     sessions) have a null `repo`: label them with their `project` tag instead, and merge them
     into that repo's group when a fact there has the same project.

4. Treat "Assistant said ..." facts as the agent's claim; keep one only if the same session has
   a shell command or a commit that agrees, or the fact names an MR or PR.
