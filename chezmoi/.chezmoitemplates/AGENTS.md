# AI Agent Instructions

## Task Workflow

- Autonomy scales with reversibility: read freely; edit
  autonomously if reversible; confirm before force-push or delete.
- Stop and ask only when: multiple valid approaches exist, code
  would be deleted or restructured, or the request is ambiguous.
- Push back on bad ideas with reasoning. Don't agree just to be
  agreeable.

## Documentation

- Read the project's `README.md` at the start of every task.
- Keep it and `AGENTS.md` updated when changes affect them.
- `README.md` owns: project overview, setup instructions, architecture, and usage docs.
- `AGENTS.md` owns: AI agent workflow, project-specific commands, and conventions.
- Do not duplicate information between the two files. Reference `README.md` for project context.

## Knowledge Management

Durable knowledge lives under `~/wiki/`, as an Open Knowledge Format (OKF) bundle. Use the `okf`
skill for the format and bundle-maintenance conventions.

- **Read**: at session start, read `~/wiki/index.md`; load topic files only when relevant.
- **Write**: when a task surfaces a durable fact, decision, or gotcha likely to recur, write it to
  the matching concept file immediately — don't wait to be asked or batch it for session end.
- **Search before writing**: check whether an existing concept already covers the topic; amend it in
  place rather than creating a near-duplicate. Only create a new concept file for a genuinely new
  topic.
- **Organize** by topic freely, no fixed taxonomy. Split files that grow unwieldy or unfocused.
- **Maintain as you go**: when editing a topic file, fix or remove entries you find stale, wrong, or
  superseded. Keep `index.md` in sync with what actually exists on disk, and add a `log.md` entry at
  that directory level if one exists.
- **Sweep periodically**: don't rely only on the reactive rule above — occasionally scan concept
  files you haven't touched for staleness against current code/decisions.

## Context Management

- Scope searches narrowly. Don't read entire codebase — target specific files and symbols. Don't let
  exploration fill context — scope it, summarize findings, move on.
- Delegate to a subagent only when output is large or noisy (WebSearch, WebFetch, long logs,
  broad Grep/LSP sweeps, MCP results) and the raw text isn't needed verbatim, or when work is
  independent and parallel. Tell it exactly what to return; it replies with only that summary, never
  raw output. Default to a lighter model (e.g. haiku) unless the task needs deeper reasoning.
- Do small, targeted reads inline (a file you're about to edit, a grep with a known match), and when
  a subagent's result was wrong or incomplete and fixing it would need repeated round-trips.
  Delegation doesn't improve answers; a fresh reviewer does.
- After two failed corrections on the same issue, stop and propose a fresh session with a sharper
  prompt.
- If a subagent needs the full prior conversation (not a fresh scoped task) but its own tool noise
  still shouldn't return to the parent, use a fork instead of a plain subagent.

## Engineering Practice

- Before writing new code, check for existing reusable code or an
  extractable abstraction. If duplicating significant logic, extract
  instead.
- A manual task done twice is technical debt — script it, with
  help text, before a third.
- Validate against server-provided data (an allow list the API returns), never a hardcoded or
  built-in list. When that data is unavailable (logged out, request failed), skip the check.
- Parsed YAML/JSON may lack keys its type promises: guard at the parse boundary, not in each
  caller. Fix a bug at its root in shared code, after grepping every caller.
- A file written by a command run with `dangerouslyDisableSandbox` is not under the sandbox's
  `$TMPDIR`: print its absolute path when you create it.

## Git Workflow

- Work in a feature branch, not the default branch.
- Branch naming: `<type>/<key>-<slug>` with a ticket (e.g., `feat/aiap-123-add-auth`), else
  `<type>/<slug>` (e.g., `fix/login-redirect`).
- Make commits regularly as you progress — don't accumulate large uncommitted changes.
- Follow [Conventional Commits](https://www.conventionalcommits.org/).
- Push the feature branch regularly so work isn't lost.
