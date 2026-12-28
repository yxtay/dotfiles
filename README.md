# dotfiles

Personal macOS and Linux shell setup managed with [chezmoi](https://chezmoi.io/) and
[Homebrew](https://brew.sh/).

## What's in this repo

- `chezmoi/`: templated dotfiles for shell and tool config (zsh, git, bat, etc.)
- `bin/`: convenience maintenance scripts (`update-all.zsh`, `cleanup-all.zsh`)

## Apply directly from repo

Install chezmoi and apply dotfiles in one step, no clone needed:

```bash
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- init --apply yxtay
```

The following commands require cloning the repo first.

## Bootstrap

Run:

```bash
./install.sh
```

This script installs `chezmoi` if missing, then initializes and applies this repo as the source.

## Apply dotfiles

```bash
chezmoi apply
```

This installs all Homebrew packages and applies config files.

## Development workflow

```bash
# Install pre-commit hooks
pre-commit install
```

## Maintenance scripts

```bash
# Refresh dotfiles (requires `gh auth login`)
./bin/update-all.zsh

# Clean caches and old artifacts
./bin/cleanup-all.zsh
```

## Agent memory (Hindsight)

[Hindsight](https://hindsight.ai/oss/sdks/integrations/coding-agents) gives coding agents long-term
memory per git project in every repo. `chezmoi apply` installs the hooks for every detected agent
and `~/.hindsight/coding-agent.json` (`serverMode: daemon`) through `install all --server daemon`.
The same script creates the `coding-agent` profile (models, trace detail). The first hook starts a
local daemon (the plugin runs `uvx hindsight-embed@latest`, which ignores the installed tool;
embedded Postgres, port 9077) that calls the LLM through the gateway with `ANTHROPIC_API_KEY`.
`hindsight-embed` is also a `uv tool` on `PATH`; manage the daemon with
`hindsight-embed -p coding-agent daemon status|stop`. The `hindsight` CLI (`~/.local/bin`) is a
chezmoi external tracking the latest release, so `chezmoi apply` refreshes it weekly;
`uv tool upgrade --all` does not touch it.

`~/.hindsight/coding-agent.json` is merged from `chezmoi/.chezmoitemplates/hindsight.json`:
one static bank (`coding`) for every repo, with memories tagged and recalled by `project:{gitProject}`
and a reranker score floor.

## Agent skills

Personal agent skills deployed by `chezmoi apply`. Agent-agnostic skills (`databricks`, `glab`, `okf`)
live in `~/.agents/skills/` and are symlinked into `~/.claude/skills/`; Claude Code–only skills live
in `~/.claude/skills/` directly.

The workflow skills (`start-task`, `run-plan`, `ship`, `finish-task`, `jira-plan-breakdown`,
`assess-task`, `review-mr`) are Claude Code–oriented (worktrees under `.claude/worktrees/`, built-in
`code-review` and `security-review`) and depend on skills this repo does not install:
`atlassian-cli`, `write-jira-ticket`, `pr`, `post-inline-mr-comment` and `address-pr-comments` from
the `js-skills` Claude Code plugin (installed separately), and `tdd`, `to-tickets`, `grilling` and
`wayfinder` from `~/.agents/skills/`.

Authors and reviewers share `assess-task`: author `start-task → run-plan → ship`, reviewer
`review-mr`, author `address-pr-comments`, then `finish-task`.

Current skills:

- `databricks` — Databricks jobs, clusters, pipelines, bundles, SQL warehouses, DBFS/volumes,
  and workspace objects
- `run-plan` — run an approved plan step by step, committing each, then hand off to `ship`
- `ship` — verify finished work, open an MR, watch the pipeline, review and fix; also usable alone
  after a small inline change
- `assess-task` — read-only judge of a diff against its tickets, plan or goal: per-item verdicts,
  weakened tests; shared by `ship`, `finish-task` and `review-mr`
- `review-mr` — review someone else's MR: assess, code/security review, draft findings, then post
  them as inline comments after approval
- `finish-task` — merge a task's MR, transition its Jira ticket to Done, clean up local branch/worktree
- `glab` — GitLab merge requests, issues, CI/CD pipelines, pipeline jobs, and repositories
- `graphify-hooks` — hooks-only skill-dir plugin: `graphify hook-guard` nudges Claude Code toward
  the graphify knowledge graph on Bash/Grep/Read/Glob calls (and after compaction); inert in repos
  without `graphify-out/`. The CLI and skill come from the agent plugins script
- `jira-plan-breakdown` — break a plan/spec into Jira tickets (parent, subtasks, blocking links),
  reusing `to-tickets` slicing
- `okf` — OKF skill + wiki maintenance hook that distils cass-memory session diaries into the
  `~/wiki` OKF bundle and runs `cm reflect` daily (14-day window) to update the cass-memory playbook
- `mine-sessions` — mine recent Claude transcripts (`cass`, `cm reflect --dry-run` and a bundled
  miner script) for repeated failures and corrections, then propose new skills, hooks or skill
  edits with evidence
- `start-task` — start Jira tickets or an idea: branch, plan, approval, then hand off to `run-plan`
  (a small task skips the ticket and saved plan, works inline, then goes straight to `ship`)
- `update-summary` — standup digest from cass session index, cass-memory diaries, atuin and GitLab
  MRs, grouped by repo; supports date ranges and project filters. Ships as a skill-dir plugin whose
  `SessionEnd` hooks run `cm hook session-end` to save the diaries it reads and `cass index` (in the
  background) to keep the session index fresh

`continue` (Claude Code–only) — `/continue` loads the
last few entries of the previous session's transcript (the project session last updated before the
current one started) and pulls more context only where needed.

`/sync-skills` is a repo-only skill (`.claude/skills/sync-skills/`, not deployed by chezmoi): it
imports live edits to chezmoi-managed skills in `~/.claude/skills` and `~/.agents/skills` back into
`chezmoi/`; unmanaged skills are ignored.

## License

MIT
