---
name: review-architecture
description: Review a codebase, document its architecture in the README (or a linked ARCHITECTURE.md), and propose ranked improvements that cut tech debt. Use for an architecture or tech-debt review of a repo or module.
disable-model-invocation: true
model: opus
argument-hint: "[module-or-directory]"
---

# Review architecture

Review a repo or module, document how it is built, and propose the improvements worth making.
`$ARGUMENTS` is the area to review; empty means the whole repo. Steps 1–4 only read and talk, so
they run in plan mode; steps 5–6 write.

## Steps

1. **Scope.** Read `README.md`, `AGENTS.md`, and `GLOSSARY.md` and ADRs when present. Done when you
   can state the scope and what the README already says about the architecture.
2. **Review** with two subagents in parallel (`model: "opus"`), each returning findings only:
   - **Architecture.** Read `~/.agents/skills/improve-codebase-architecture/SKILL.md` (it is
     user-invoked, so invoking it fails) and follow its step 1 and the card fields of its step 2,
     using the `codebase-design` vocabulary. Return the candidates as plain text, not HTML, and
     stop before its grilling loop.
   - **Debt.** Run `ponytail:ponytail-audit` on the same scope.
3. **Document.** Done when each component, boundary and data flow you describe exists in the code
   (checked by search), and nothing the doc describes has gone. Write what the code cannot show:
   the modules and their seams, how data and control move between them, and the reason for each
   structural choice.
   - Put it in the README's Architecture section, amended in place with stale entries fixed.
   - When the architecture would run past about 80 lines, put it in `ARCHITECTURE.md` at the repo
     root and leave the README a short summary and a link.
   - Use the repo's `GLOSSARY.md` terms. Name directories and modules, never line numbers; leave
     commands and config to the environment, and agent workflow to `AGENTS.md`.
4. **Present.** Merge both reports into one ranked table: finding, source, strength (`Strong`,
   `Worth exploring`, `Speculative`), size (S/M/L), and the debt it removes. Bugs and security
   holes go in a separate list. Done when you have the user's pick, defer or drop for each row.
   - A dropped candidate with a load-bearing reason: offer an ADR, per the `domain-modeling`
     skill, so later reviews do not re-suggest it.
5. **Shape.** A picked candidate whose interface or seam is not yet clear goes through step 3 of
   the `improve-codebase-architecture` file, a grilling loop with the user, before ticketing.
6. **Hand off.** Docs changes go on a `chore/<slug>` branch off the latest `main`: commit them,
   then invoke `ship`. Picked improvements go to `jira-plan-breakdown` with this report as the
   source, or to `start-task` when the user wants one now.
