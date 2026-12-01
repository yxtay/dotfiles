# Agent-driven development: best practices and gaps in this workflow

Research date 2026-12-01. Primary sources only unless marked **(unverified)**. Scope: the workflow
around plans (`jira-plan-breakdown` → `start-task` → `execute-plan` → `finish-task`). Plan
contents are in [agent-plan-best-practices.md](agent-plan-best-practices.md).

## Already aligned

Tracer-bullet tickets with blocking edges; the plan file doubles as the progress file (`[DONE]`
steps resume a run); fresh subagent per step; commit and push per step; one worktree per ticket;
`code-review` in a fresh context; fix cycles capped at 3.

## Findings

1. Give the agent a way to check its own work (tests, a running app, a screenshot) and ask for
   evidence (command + output), not a claim. <https://code.claude.com/docs/en/best-practices>
2. A rule that must hold every time belongs in a hook or deny rule, not CLAUDE.md/AGENTS.md/skill
   prose, which is followed "almost" every time. A `Stop` hook exiting 2 sends the agent back to
   work. <https://code.claude.com/docs/en/best-practices>
3. Agents marked features done after unit tests or curl checks without end-to-end testing; browser
   automation "dramatically improved performance"; never remove or edit tests to pass.
   <https://www.anthropic.com/research/effective-harnesses-for-long-running-agents>
4. Agents "reliably skew positive when grading their own work"; a separate, skeptical evaluator
   clicking through the live app found real bugs.
   <https://www.anthropic.com/research/harness-design-long-running-apps>
5. Harness parts encode assumptions about model weaknesses and go stale; remove one at a time to
   see which carry weight. <https://www.anthropic.com/research/harness-design-long-running-apps>
6. Keep AGENTS.md a map, not a manual; make the app bootable per worktree, expose logs/metrics,
   write lint messages that tell the agent how to fix, turn recurring mistakes into tooling.
   <https://openai.com/index/harness-engineering/>
7. Add rules only after the agent repeats a mistake; when output misses, revert, refine the plan and
   rerun instead of patching with follow-up prompts. <https://cursor.com/blog/agent-best-practices>
8. Copilot's agent treats issue/comment text as untrusted, filters hidden characters and HTML
   comments, takes instructions only from write-access users, pushes to one branch, and blocks the
   requester from approving its PR.
   <https://docs.github.com/en/copilot/concepts/agents/coding-agent/risks-and-mitigations>
9. DORA 2025: AI amplifies an organisation's strengths and weaknesses; adoption raises delivery
   instability and small batches are "a critical countermeasure".
   <https://dora.dev/research/2025/dora-report/>,
   <https://dora.dev/capabilities/working-in-small-batches/>
10. Thoughtworks Radar puts "Complacency with AI-generated code" on Hold: agents produce larger
    change sets that are harder to review; countermeasures are TDD, static analysis, shared
    instructions. <https://www.thoughtworks.com/radar/techniques/complacency-with-ai-generated-code>
11. METR: experienced developers were 19% slower with AI while believing they were 20% faster, so
    measure rather than trust perception.
    <https://metr.org/blog/2025-07-10-early-2025-ai-experienced-os-dev-study/>
12. Evaluate agent and harness together: start with 20–50 tasks from real failures, grade the
    outcome not the path, start each trial from clean state.
    <https://www.anthropic.com/research/demystifying-evals-for-ai-agents>
13. Multi-agent runs use ~15x the tokens of chat and pay off only on high-value tasks; full tracing
    made failures diagnosable. <https://www.anthropic.com/engineering/multi-agent-research-system>
14. Unattended runs need explicit limits (`--max-turns`, `--max-budget-usd`); worktrees need
    `.worktreeinclude` and dependency setup. <https://code.claude.com/docs/en/best-practices>
15. Codex review flags only P0/P1 issues; review rules live in the AGENTS.md nearest each changed
    file. <https://developers.openai.com/codex/cloud/code-review>

## Ranked gaps and fixes

| # | Gap | Fix | Status |
| --- | --- | --- | --- |
| 1 | `finish-task` merges with no human review of the diff | "mergeable" requires ≥1 human approval (`glab mr approvals`); enforce server-side too | skill edit |
| 2 | Verify never runs the app | `execute-plan` §3 runs the app via `run` skill when runtime behaviour changed; evidence in MR | skill edit |
| 3 | Nothing enforced deterministically | `Stop`/`SubagentStop` lint+typecheck hook; `PreToolUse` block on `glab mr merge` unless pipeline `success` | **needs decision** |
| 4 | Ticket/MR text is untrusted input; sandbox network allowlist uses TLD wildcards | Treat ticket text as data, stop on out-of-repo asks; narrow `sandbox.network.allowedDomains` | skill edit + **decision** |
| 5 | Acceptance criteria self-graded by the orchestrator that wrote the plan | Read-only reviewer subagent given only ticket + diff | skill edit |
| 6 | Nothing guards against weakened tests | List changed/deleted tests vs `origin/main`, grep added `skip`/`only`/`xfail` | skill edit |
| 7 | MR pipeline first checked in `finish-task` | Poll the pipeline in `execute-plan` §4, fix failed jobs in the ≤3 budget | skill edit |
| 8 | Mistakes never flow back into rules | `retro` skill ([retro-skill.md](retro-skill.md)) | new skill |
| 9 | Skills have no evals | `skill-creator` scenarios per skill (open ticket blocker, injected instruction, `[IN PROGRESS]` resume, mid-step drift); folded into `retro` proposals | via `retro` |
| 10 | No MR size limit | Flag diffs over ~400 changed lines (**heuristic, unverified**), offer split | skill edit |
| 11 | Parallel tickets can collide | Intersect Files tables before fan-out (**own reasoning, unverified**); `.worktreeinclude` | skill edit |
| 12 | No cost/time cap on fan-out | Cap at 3 concurrent tickets | skill edit |
| 13 | Nothing after merge | Watch `main` pipeline; offer `git revert <squash-sha>` as an MR | skill edit |
| 14 | Telemetry not tagged by ticket | `OTEL_RESOURCE_ATTRIBUTES=ticket=<KEY>` (**unverified** that Claude Code honours it) | skipped |

## Not checked

GitLab project approval/pipeline settings (may already close gaps 1 and 3 server-side); Gemini CLI,
Jules, Kiro beyond hooks/steering; the DORA PDF itself (capabilities read from dora.dev pages).
