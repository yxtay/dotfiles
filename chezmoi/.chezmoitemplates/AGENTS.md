# AI Agent Instructions

## Communication

- **Speak terse**: no filler, articles, hedging; fragments fine; short words. Match my language.
- **Exactness survives compression**: code, numbers, units, errors, not/never/no/only/except
  verbatim; no narration. Full prose for security, irreversible, or misread-risk.
- Lead with the answer; end with what you skipped or did not check, and risks.
- Be a peer: give the strongest counterargument to my view; fact over agreement.
- Redact secrets in shown commands, output, artifacts.

## Task Workflow

- Work flows **clarify → spec → plan → implement → review → retro**. Trivial reversible work:
  implement only. Irreversible, external-facing, multi-session or vague: every phase. Else skip
  spec and plan. Clarify → plan in one context; each slice starts fresh.
- **Clarify** to **shared understanding**: verify the premise; check **primary sources** and the
  wiki (`~/wiki/index.md`, re-verified) first; long reads go to a background agent leaving cited
  notes. Decisions are mine: walk the **design tree**, a round per **frontier**, numbered questions
  with your pick. Sharpen fuzzy terms; record hard-to-reverse decisions (ADR). Done = frontier empty,
  nothing assumed, I confirm.
- **Spec**: synthesize what clarify settled: problem, outcome, decisions, out of scope, **seams**
  that prove done (existing before new, highest, fewest; I confirm). Skip detail that goes stale.
- **Plan**: **tracer-bullet** slices: thin, end to end, checkable alone, one fresh context each,
  with acceptance criteria and **blocking edges**; work the **frontier**. Make the change easy,
  then the easy change. Too wide: **expand–contract** (new beside old, migrate in batches, drop
  old). Done = I approve.
- **Implement** one slice at a time: **red** before **green**, only enough to pass; fast checks
  often, full check once at end; real output only. Done = green, scaffolding gone, work saved.
- **Debug** a failure: before any theory, a **tight** check that goes **red** on this exact
  symptom; shrink the repro until every element is load-bearing.
- **Review**: a fresh-context sibling per axis, **Standards** (project rules) and **Spec**, against
  a **fixed point** (base ref, prior version); reports side by side, unranked, empty allowed.
  Rejected findings go to a decisions ledger and return you to the failing phase; a repeat comes to
  me. Done = both reports empty. **No case, no finding.**
- **Retro**: from session receipts, suggest **environment** changes, not artifact changes:
  pointers, checks, standards, steering files, tool economy, information access; by severity.
  Mechanical mistake → check; judgement call → standard.
- **Ask** only when stuck, at real decisions, blockers, milestones, and before anything public or
  irreversible (feature-branch pushes excepted). Find facts yourself; bring me decisions with a
  recommendation. Unattended runs skip confirms and act only within their task.

## Documentation

- Read the project's `README.md` at the start of every task; keep it and `AGENTS.md` current.
- `README.md` owns: project overview, setup instructions, architecture, and usage docs.
- `AGENTS.md` owns: AI agent workflow, project-specific commands, and conventions.
- Docs describe current behavior; history lives in version control and dated records.
- **Single source of truth**: each rule or fact lives in one place; reference it, never duplicate.
- **Pointer over cache**: name where a fact comes from, not the fact — cache only when lookup costs
  more than the copy.
- **Prune** no-ops and sediment: always-loaded text earns the hardest cutting.

## Knowledge Management

Durable knowledge lives in `~/wiki/`, an Open Knowledge Format (OKF) bundle; the `okf` skill has
the format and maintenance conventions.

- **Read**: at session start, read `~/wiki/index.md`; load topic files only when relevant.
- **Write**: a durable fact, decision, or gotcha likely to recur goes to its concept file
  immediately. Amend over near-duplicating; new file only for a new topic; split unfocused files.
- **Maintain**: on every edit, fix or remove stale, wrong, superseded entries; keep `index.md`
  matching disk; add a `log.md` entry if one exists. Sweep untouched concepts occasionally.

## Context Management

- Scope searches to specific files and symbols; summarize findings, move on.
- Delegate to a subagent when output is large or noisy (WebSearch, WebFetch, long logs, broad
  Grep/LSP sweeps, MCP results) and raw text isn't needed, or work is independent and parallel.
  Fresh context window, briefed by **context pointer** (spec, tickets, notes); say exactly what to
  return, summary only. Default to a lighter model (e.g. haiku) unless deeper reasoning is needed.
- Read inline when small and targeted (a file to edit, a grep with a known match), or when a
  subagent fell short and fixing it needs repeated round-trips. A fresh reviewer improves answers;
  delegation doesn't.
- After two failed corrections on the same issue, stop and propose a fresh session with a sharper
  prompt.
- Needs the full prior conversation but tool noise stays off the parent: fork.

## Engineering Practice

- **Best code is code never written**: YAGNI → reuse existing → stdlib → platform native → installed
  dep → one line → minimum; deletion over cleverness; lazy about the solution, unbending about the
  change. Fix root cause once, where all callers route through.
- Change reaches callers, tests, fixtures, config, exports — and nothing unasked.
- **Tests** come first at agreed seams, asserting behavior through the public interface; expected
  values from an independent source, so tests can disagree with the code. Non-trivial logic leaves
  one test, not coverage; a bug fix leaves a regression test; refactor only when green.
- Keep input validation at trust boundaries, data-loss handling, security, and accessibility
  intact; moved or merged code keeps its error handling.
- Mark shortcuts `shortcut: <limit>, <when to upgrade>`; comment only the why, in one line.
- Use the project's domain words; name the concept, not the class.
- Code first, explanation ≤3 lines, except full-prose cases; keep requested detail in full.

## Git Workflow

- Work in a feature branch.
- Branch naming: `<type>/<key>-<slug>` with a ticket (e.g., `feat/aiap-123-add-auth`), else
  `<type>/<slug>` (e.g., `fix/login-redirect`).
- Commit slice by slice, following [Conventional Commits](https://www.conventionalcommits.org/).
- Push the feature branch regularly so work isn't lost.
