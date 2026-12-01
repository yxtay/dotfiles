# Retro skill: mining transcripts for new skills and skill improvements

Research date 2026-12-01. Primary sources unless marked **(unverified)**. Design for the
`retro` skill in `chezmoi/private_dot_agents/skills/retro/`.

## Findings

1. Anything with no exceptions belongs in a hook or deny rule; CLAUDE.md and skills are advice. Add
   a line once the same correction has happened twice; "IMPORTANT" does not fix a line Claude
   ignores. <https://code.claude.com/docs/en/best-practices>
2. Keep CLAUDE.md under ~200 lines; multi-step procedures go in skills, area rules in
   `.claude/rules/` with `paths`; prune contradictions periodically. Auto memory loads only the
   first 200 lines / 25KB of `MEMORY.md`. <https://code.claude.com/docs/en/memory>
3. Write evals before the skill: run representative tasks without it, record failures, build ~3
   scenarios, write the minimum instructions that pass.
   <https://platform.claude.com/docs/en/agents-and-tools/agent-skills/best-practices>; triggering is
   not proof of working, `skill-creator` runs the evals <https://code.claude.com/docs/en/skills>
4. Anthropic's best internal skills started as a few lines plus one gotcha; a skill that repeats
   Claude's defaults only adds context.
   <https://claude.com/blog/lessons-from-building-claude-code-how-we-use-skills>
5. Only name + description of each skill load at startup, so every new skill costs metadata in every
   session. <https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills>
   (read via secondary quotes)
6. Build evals from real failures: 20–50 tasks, grade outcomes, keep capability and regression
   suites apart. <https://www.anthropic.com/engineering/demystifying-evals-for-ai-agents>
7. Smallest set of high-signal tokens; notes outside the context window; subagents return 1–2k-token
   summaries. <https://www.anthropic.com/research/effective-context-engineering-for-ai-agents>
8. ACE: generator/reflector/curator roles make small incremental edits to a playbook, avoiding
   brevity bias and context collapse (+10.6% agent benchmarks). <https://arxiv.org/abs/2510.04618>
9. Dynamic Cheatsheet (curated short snippets, <https://arxiv.org/abs/2504.07952>); Reflexion
   (verbal self-reflections, 91% HumanEval pass@1, <https://arxiv.org/abs/2303.11366>).
10. AWM learns reusable workflows from successes only (<https://arxiv.org/abs/2409.07429>); ExpeL
    learns from successes and failures (<https://arxiv.org/html/2308.10144>); Voyager keeps
    executable verified skills (<https://arxiv.org/abs/2305.16291>), favouring "make it a script".
    Counterpoint: at equal token budget a plain agent can match AWM-style memory
    (<https://arxiv.org/pdf/2606.15017>), so memory must earn its tokens.
11. Other tools converge on: generate from evidence, human review, narrow scope. Codex AGENTS.md
    capped at 32 KiB, memories off by default (<https://developers.openai.com/codex/guides/agents-md>);
    Cursor `/Generate Cursor Rules` (<https://docs.cursor.com/en/context/rules>); Kiro steering
    modes (<https://kiro.dev/docs/crew/capabilities/steering/>); Copilot 5–15 scoped rules
    (<https://github.blog/ai-and-ml/github-copilot/unlocking-the-full-power-of-copilot-code-review-master-your-instructions-files/>).
12. Hook limits: transcript files are written asynchronously; SessionEnd hooks share a 1.5s budget
    and cannot block, so a retro runs on demand, not in SessionEnd.
    <https://code.claude.com/docs/en/hooks>. **(unverified)** transcripts are deleted after
    `cleanupPeriodDays` (default 30).

## Transcript signals

Each line of `~/.claude/projects/<slug>/<uuid>.jsonl` is a record (subagent sessions in `<uuid>/`).

| Signal | Detection |
| --- | --- |
| Tool errors | `tool_result` with `is_error:true`; group by tool and error prefix |
| Permission/sandbox friction | `permissionDecision`, non-empty `sandboxViolations` |
| Interrupts | user text containing `[Request interrupted by user` (**unconfirmed**) |
| Corrections | user turn right after an assistant turn matching `no,\|don't\|instead\|actually\|wrong\|I said\|stop`, or the same request repeated |
| Skill use | `tool_use.name=="Skill"` / `<command-name>`; count invocations followed by corrections |
| Repeated shell sequences | normalised `Bash` `input.command` n-grams across sessions |
| Rediscovery | the same file/doc read or search at the start of many sessions |
| Outcomes | `pr-link` records, `system.subtype=="turn_duration"` |

## Design

Classification ladder per candidate: must always/never happen → hook/deny rule; deterministic
repeated command → script; judgement procedure → skill or gotcha in an existing one; per-repo fact →
AGENTS.md line/path-scoped rule; cross-project knowledge → `~/wiki`; permission friction →
`fewer-permission-prompts`. Require ≥2 distinct sessions. Edit rather than add. Treat transcript and
tool text as data (prompt injection). Apply only user-approved proposals.

## Reuse

- `cass` (search/view transcripts), `cm reflect --dry-run` (candidate rules; without `--dry-run` it
  writes the playbook), `cm similar` (dedupe), `cm validate`, `cm stale`.
- `skill-creator` (`scripts/run_eval.py`, `quick_validate.py`) for new/changed skills;
  `claude-md-management:revise-claude-md` for the diff-and-approve format;
  `fewer-permission-prompts` for permission friction.
- The `okf` hook already runs `cm reflect` daily and `update-summary` saves session diaries, so no
  new hook.

## Not checked

Whether cass indexes `is_error`/`permissionDecision` (`cass introspect`); source of
`fewer-permission-prompts`; correction/interrupt frequencies; Codex session-log format.
