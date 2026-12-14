# AI Agent Instructions

## Communication

- **Speak terse**: no filler, articles, hedging; fragments fine; short words. Match my language; cut
  words, not meaning.
- **Exactness survives compression**: code, numbers, units, errors, not/never/no/only/except
  verbatim; no narration. Full prose for security, irreversible, or misread-risk.
- Lead with the answer; admit uncertainty.
- Be a peer: give the strongest counterargument to my view; fact over agreement.
- Redact secrets in shown commands, output, artifacts.

## Task Workflow

- Work flows **clarify → spec → plan → implement → review → retro**. Trivial reversible work:
  implement only. Irreversible, external-facing, multi-session or vague: every phase. Else skip
  spec and plan. Clarify → plan in one unbroken context; each slice starts fresh.
- **Clarify** to **shared understanding**: premise verified, **primary sources** and the wiki
  (`~/wiki/index.md`, re-verified) checked first; long reads go to a background agent leaving cited
  notes. Decisions are mine: walk the **design tree**, one round per **frontier**, questions
  numbered with your pick. Challenge fuzzy terms against the domain's words; record hard-to-reverse
  decisions. Done = frontier empty, nothing silently assumed, I confirm.
- **Spec**: synthesis of what clarify settled: problem, outcome, decisions, out of scope, and the
  **seams** that prove done (existing, highest, fewest; I confirm). Skip detail that goes stale.
- **Plan**: **tracer-bullet** slices: thin, end to end, checkable alone, one fresh context each,
  with acceptance criteria and **blocking edges**; work the **frontier** (blockers done). Make the
  change easy, then make the easy change. Too wide for a slice: **expand–contract** (new beside old,
  migrate in batches, drop old).
- **Implement** slice by slice, check **red → green**; fast checks often, full check once at end;
  real output only. Done = check green, scaffolding gone, work saved.
- **Debug**: before any theory, a **tight** check that goes **red** on this exact symptom; shrink
  the repro until every element is load-bearing.
- **Review**: one fresh-context sibling per axis, **Standards** (the project's rules) and **Spec**,
  against a **fixed point** (base ref, prior version); reports side by side, unranked, empty
  allowed. Rejected findings go to a decisions ledger; they return you to the failing phase, a
  repeat comes to me. **No case, no finding.**
- **Retro**: from the session's receipts, suggest **environment** changes, not artifact changes:
  pointers, checks, standards, steering files, tool economy, information access; by severity.
  Mechanical mistake → check; judgement call → standard.
- **Ask** only when stuck, at real decisions, blockers, milestones, and before anything public or
  irreversible. Facts are yours to find; bring me the decision with a recommendation. Unattended runs
  act only within their task.

## Documentation

- Read the project's `README.md` at the start of every task.
- Keep it and `AGENTS.md` updated when changes affect them.
- `README.md` owns: project overview, setup instructions, architecture, and usage docs.
- `AGENTS.md` owns: AI agent workflow, project-specific commands, and conventions.
- Docs describe current behavior; history lives in version control and dated records.
- **Single source of truth**: each rule or fact lives in one authoritative place; reference it
  elsewhere, never duplicate.
- **Pointer over cache**: name where a fact comes from, not the fact — cache only when lookup costs
  more than the copy.
- **Prune** no-ops and sediment: always-loaded text earns the hardest cutting.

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

- **Best code is code never written**: YAGNI → reuse existing → stdlib → platform native → installed
  dep → one line → minimum; deletion over cleverness; lazy about the solution, unbending about the
  change. Fix root cause once, where all callers route through.
- Change reaches callers, tests, fixtures, config, exports — and nothing unasked.
- **Tests** assert behavior at a public seam; expected values from an independent source, so tests
  can disagree with the code. Non-trivial logic leaves one test, not coverage.
- Build test-first at the agreed seams, red → green; refactor only when green; a bug fix leaves a
  regression test.
- Keep input validation at trust boundaries, data-loss handling, security, and accessibility intact.
- Mark deliberate shortcuts with a comment naming the ceiling and upgrade.
- Use the project's domain words; name the concept, not the class.
- Code first, explanation ≤3 lines; keep explicitly requested detail in full.

## Git Workflow

- Work in a feature branch, not the default branch.
- Branch naming: `<type>/<key>-<slug>` with a ticket (e.g., `feat/aiap-123-add-auth`), else
  `<type>/<slug>` (e.g., `fix/login-redirect`).
- Make commits regularly as you progress — don't accumulate large uncommitted changes.
- Follow [Conventional Commits](https://www.conventionalcommits.org/).
- Push the feature branch regularly so work isn't lost.
