# What a plan/spec for an AI coding agent should contain

Research date 2026-12-01. Primary sources only (vendor docs, first-party repos, vendor engineering
posts). Keys in brackets resolve to URLs in "Sources". Claims marked **(unverified)** could not be
traced to a primary source. Quotes are as returned by page fetches; none were read from raw HTML.

## 1. Recurring plan elements across sources

| Element | Sources | Notes |
| --- | --- | --- |
| Purpose / summary (what and why, observable outcome) | O1 "Purpose / Big Picture"; S2 user stories + "Why this priority"; K2 requirements; A1 "say what 'fixed' looks like" | Every source opens with outcome, not implementation |
| Verification the agent can run (pass/fail command, expected output) | A1 "Give Claude a check to run"; A3 "ground truth from the environment"; O1 "Validation and Acceptance"; S2 "Independent Test"; S4 per-story checkpoint; C1 verifiable goals | Strongest consensus element |
| Test-first / failing test before code | A1 (specific prompt: "write a failing test that reproduces it"); C1 TDD 5-step; S1 Article III; O1 "tests fail before, pass after" | Matches the user's TDD slices |
| Small, independently verifiable steps | O1 milestones "independently verifiable"; S4 per-story phases + `[P]`; K2 "discrete, trackable tasks"; A4 "one feature at a time" | Vertical slices already match |
| Progress/status persisted in the file | O1 "Progress" (timestamped checkboxes); A4 `claude-progress.txt` + feature-list `passes` field; K1 task status updates live | User's `[STATUS]` headers match |
| Decisions and rationale | O1 "Decision Log" (Decision/Rationale/Date); S3 "Complexity Tracking"; K2 design.md | User's Design Decisions (optional) + Revision Log |
| Surprises / discoveries with evidence | O1 "Surprises & Discoveries" (Observation + Evidence) | Only OpenAI separates this |
| Living document, revise on drift | O1 "Every ExecPlan is a living document"; K3 "Sync Files"; C1 "go back to the plan"; A2 structured note-taking | Matches Revision Log + execute-plan drift rule |
| Context the code cannot show (decisions, env, gotchas) | A1 "Tell Claude what it can't see"; O1 "Context and Orientation" | Anthropic: only what is not findable; OpenAI: assume a novice reader |
| File paths / pattern to follow | A1 ("follow the pattern in HotDogWidget.php"); C2 plan = "file paths and code references"; S4 "exact file paths"; C1 "pointers to canonical examples" | |
| Scope limits / non-goals / constraints | A1 interview prompt ("what's out of scope"), "no new libraries"; S1 "no implementation details" in spec; S3 Technical Context constraints | |
| Unresolved questions marked, not guessed | S1/S2/S3 `[NEEDS CLARIFICATION: ...]`; G1 "stop and wait for your confirmation"; C2 clarifying questions; A1 "Interview me" | Resolve before approval |
| Interfaces / contracts for new surfaces | O1 "Interfaces and Dependencies" (names + signatures); S1 `contracts/`, contract tests first; K2 design.md "data models and interfaces" | Signatures, not bodies |
| Idempotence / recovery for risky steps | O1 "Idempotence and Recovery" | OpenAI only |
| Behaviour that must not change | K3 bugfix spec "WHEN ... SHALL CONTINUE TO ..." | Kiro only |
| Principles/constitution (project-wide rules) | S1 constitution; A1/O2/O3 CLAUDE.md/AGENTS.md; C1 rules | Lives in AGENTS.md for the user, not in each plan |
| Requirement-to-task traceability | S4 `[Story]` label; K2 EARS "traceable through implementation" (no explicit mapping documented) | |
| Parallelism markers | S4 `[P]`; K1 dependency "waves" | Only useful if the executor parallelises |
| Plan stored as editable file, reviewed before build | A5 plan mode; C2; G1 (Research, Clarify, Draft, Approve); K2 confirm each phase | Matches start-task approval |

Structure variants (not elements): Spec Kit splits spec / plan / tasks into three files [S1]; Kiro
splits requirements / design / tasks [K1]; OpenAI uses one file [O1]; Gemini defines no template
[G1]; Cursor's docs page was not retrievable (redirect, see Sources). Aider was not covered.

## 2. What the evidence says helps vs hurts

Caveat: the primary sources give guidance and rationale, not controlled experiments on plan
design. The only first-party measurement found concerns context files (AGENTS.md), not plans.
Plan-length, snippet and over-specification effects are therefore **(unverified)** as measured
effects; below are the owner's stated positions.

### Helps (stated by the owning vendor)

- Pass/fail verification the agent can run, with evidence (command + output) requested: "Give Claude
  something it can run that comes back pass or fail" [A1]. Without it "'looks done' is all it has".
- Naming the file, the symptom and what "fixed" looks like; stating preference between two valid
  approaches; hand over files instead of describing them [A1].
- Planning before coding: "The most impactful change you can make is planning before coding" [C1]
  (the study Cursor cites for this was not followed up: **unverified** beyond Cursor's claim).
- Interview, write `SPEC.md`, then build in a fresh session with a written definition of done [A1].
- Reviewing the diff against the spec with "skip style", because "a reviewer that's asked to find
  problems will always find something" and extra abstraction follows [A1].
- Persisted state for long runs: feature list with `passes`, progress file, one feature at a time,
  `init.sh`; fixes "declares victory on the entire project too early" [A4].
- Tests written first, committed, then implementation "without modifying them" [C1]; "unacceptable
  to remove or edit tests" [A4].
- Revert and refine the plan instead of patching a bad run: "go back to the plan" [C1].
- Marking ambiguity instead of guessing [S1].
- Real end-to-end checks: Claude verified better once "explicitly prompted to use browser automation
  tools" [A4]; `/verify` "catches the kind of problem that tests and typechecks miss" [A1].

### Hurts

- Over-specification: "hardcoding complex, brittle logic in their prompts" and "a laundry list of
  edge cases"; prefer "diverse, canonical examples" and the "smallest set of high-signal tokens"
  [A2]. The opposite failure (vague guidance) also hurts [A2].
- Writing what the code already shows: "Describe your architecture and file layout" is listed under
  advice to stop following [A1]; test is "could it find this by reading the code? would it go look?".
- Long instruction files lose lines; emphasis (IMPORTANT) makes models over-apply [A1].
- "Keep going / don't be lazy" instructions cause over-work [A1].
- HOW in a spec, and code in a plan: Spec Kit keeps the plan "high-level and readable" and moves
  code samples and algorithms to `implementation-details/` [S1].
- Stale content: Cursor says "Reference files instead of copying their contents" to prevent going
  stale [C1]; `/doctor prompt-audit` flags files that "no longer exist" [A1].
- Repeated corrections: after two failed ones, `/clear` and rewrite the prompt [A1].
- Context files: LLM-generated files lowered success about 3% and raised cost over 20%;
  developer-written ones gained about 4% (neither significant in later versions); recommends
  minimal files covering only what the README lacks [R1]. Read via search abstract, paper not
  fetched. Analogy to plans is **unverified**.
- Plan length: no primary source gives a measured effect **(unverified)**. Only the principle in [A2].
- Code snippets in plans: no controlled evidence **(unverified)**. Positions: OpenAI allows short
  indented transcripts/diffs under "Artifacts and Notes" and prescribes signatures [O1]; Spec Kit
  moves them out [S1]; Cursor lists "code references" (pointers) [C2].

## 3. Gap analysis vs `start-task/plan-template.md`

Already aligned: Summary (purpose), Out of Scope, TDD vertical slices with failing test first,
status headers (cf. Progress / `passes`), Revision Log (living document), plan-level Verification,
approval gate before saving (cf. plan mode), optional Design Decisions (only when a real choice
exists, in line with [A2] minimalism). execute-plan already rewrites steps on drift and verifies
acceptance against the ticket, which covers "stale plans" better than any template here.

Suggested additions (all small; each one line or one column):

1. **Per-step "Done when" (command + expected result).** Step bodies currently say "failing test,
   then code" but state no observable pass/fail. [A1] check to run; [O1] expected transcripts;
   [S2] Independent Test; [S4] checkpoints. Highest value.
2. **Open Questions block, empty at approval** (`[NEEDS CLARIFICATION: ...]` style). start-task says
   "ask only about a decision it leaves open"; this makes it visible in the plan. [S1], [G1], [C2].
3. **Covers: AC1, AC3 on each step** (ticket acceptance items). Gives execute-plan Verify a
   plan-side mapping instead of reconstructing from the diff. [S4] `[Story]`; [K2] traceability.
4. **Add "Constraints" to Out of Scope** (no new dependencies, compatibility, perf bound).
   [A1] "no new libraries"; [S3] Technical Context.
5. **Files table: add a "Follow pattern in" column or note** pointing at an existing canonical file.
   [A1], [C1]. Prefer pointers over pasted code.
6. **For new public interfaces only: names and signatures in the Files "Purpose" cell.** No
   bodies. [O1] Interfaces and Dependencies; [S1] contracts first. Keeps code out of the plan [S1].
7. **"Context the repo doesn't show"** (one bullet list inside Summary: env vars, meeting
   decisions, traps). Only items that fail the [A1] two-question test. Note the source conflict:
   OpenAI wants a self-contained plan for a novice [O1]; Anthropic wants only the non-findable [A1].
   The executor here reads the repo, so follow Anthropic.
8. **`fix` plans: "Behaviour to keep" bullet under Seams** ("WHEN x, keeps doing y"). [K3].
9. **Risky steps (migrations, destructive ops): one line "re-run safe? rollback".** [O1].
   Skip for ordinary steps.
10. **Verification: require evidence** (command and output) in the report, not "tests pass". [A1].
    This is an execute-plan wording change, not a plan-template change.

Suggested removals / non-additions:

- Do not add parallel `[P]` markers: execute-plan runs steps sequentially [S4, K1 only pay off with
  a parallel executor].
- Do not add a constitution or principles section; AGENTS.md already owns it [O2, S1].
- Do not add Risks, Timeline, Progress timestamps, or a separate Surprises section: Revision Log
  covers drift; OpenAI's Surprises/Evidence could be one optional field in a Revision Log entry
  ("evidence: ...") if discoveries get lost **(judgement, not a source requirement)**.
- Consider trimming the Files table to files whose location is non-obvious or new. Claude finds
  existing files itself [A1], and the table goes stale on drift, but Cursor and Spec Kit keep paths
  [C2, S4]. Weak recommendation; keep if execute-plan briefs rely on it.
- "Seams" has no counterpart in these sources **(unverified as a cross-source element)**; closest is
  Spec Kit's test order contract, integration, e2e, unit and "real databases over mocks" [S1].
  Keep; it comes from the user's own `codebase-design`/`tdd` skills.
- Add to execute-plan brief, not the plan: "do not edit or delete existing tests to make them pass"
  [A4], and request evidence [A1].

## Sources (fetched 2026-12-01)

- A1 <https://code.claude.com/docs/en/best-practices> (the old
  anthropic.com/engineering/claude-code-best-practices URL redirects here; the earlier
  explore-plan-code wording is no longer on the page, so it is not cited)
- A2 <https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents>
- A3 <https://www.anthropic.com/engineering/building-effective-agents>
- A4 <https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents>
- A5 <https://code.claude.com/docs/en/common-workflows> ("Plan before editing")
- O1 <https://developers.openai.com/cookbook/articles/codex_exec_plans> (PLANS.md / ExecPlan spec)
- O2 <https://agents.md>
- O3 <https://learn.chatgpt.com/docs/agent-configuration/agents-md> (Codex AGENTS.md guide;
  no plan guidance, 32 KiB default cap)
- S1 <https://github.com/github/spec-kit/blob/main/spec-driven.md>
- S2 <https://raw.githubusercontent.com/github/spec-kit/main/templates/spec-template.md>
- S3 <https://raw.githubusercontent.com/github/spec-kit/main/templates/plan-template.md>
- S4 <https://raw.githubusercontent.com/github/spec-kit/main/templates/tasks-template.md>
- K1 <https://kiro.dev/docs/specs/> (does not mention EARS)
- K2 <https://kiro.dev/docs/specs/feature-specs/requirements-first/> (EARS, design.md, tasks.md)
- K3 <https://kiro.dev/docs/specs/best-practices/> (bugfix "SHALL CONTINUE TO", Sync Files)
- C1 <https://cursor.com/blog/agent-best-practices>
- C2 <https://cursor.com/blog/plan-mode>
- G1 <https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/plan-mode.md>
- R1 <https://arxiv.org/abs/2602.11988> (research paper, first-party; figures from the
  search abstract, not fetched)

Not followed: cursor.com/docs/agent/plan-mode 308-redirects to docs.grok.com, an unexpected domain,
so Cursor plan-mode docs are cited only via the blog. Not covered: Aider. Spec Kit's "unit tests for
English" wording is not on the page checked; only "unit tests for the specification" is.
