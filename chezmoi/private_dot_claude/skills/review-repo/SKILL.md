---
name: review-repo
description: Review a codebase, document its architecture in the README (or a linked ARCHITECTURE.md) and propose ranked improvements that cut tech debt.
disable-model-invocation: true
model: opus
argument-hint: "[module-or-directory]"
---

# Review repo

Review a repo or module, document how it is built, and propose the improvements worth making.
`$ARGUMENTS` is the area to review; empty means the whole repo.

## Steps

1. **Scope.** Read `README.md`, `AGENTS.md`, and `GLOSSARY.md` and ADRs when present. Done when you
   can state the scope and what the README already says about the architecture.
2. **Review** with two subagents in parallel (`model: "opus"`), each returning findings only:
   - **Architecture.** Read `~/.agents/skills/improve-codebase-architecture/SKILL.md` (it is
     user-invoked, so invoking it fails) and follow its Explore section and the card fields of its
     Present section, using the `codebase-design` vocabulary. Return the candidates as plain text,
     not HTML, and stop before its Grilling loop.
   - **Debt.** Run `ponytail:ponytail-audit` and `ponytail:ponytail-debt` on the same scope.

   Done when both reports are in.
3. **Document** on a `chore/architecture-review` branch off the latest `origin/main` (fetch
   first). Done when each component, boundary and data flow you describe exists in the code
   (checked by search), and nothing the doc describes has gone. Write what the code cannot show:
   the modules and their seams, how data and control move between them, and the reason for each
   structural choice.
   - Put it in the README's Architecture section, amended in place with stale entries fixed.
   - When the architecture would run past about 80 lines, put it in `ARCHITECTURE.md` at the repo
     root and leave the README a short summary and a link.
   - Use the repo's `GLOSSARY.md` terms. Name directories and modules (line numbers go stale);
     leave commands and config to the environment, and agent workflow to `AGENTS.md`.
4. **Present.** Merge both reports into one numbered, ranked table: finding, source, the concrete
   case that shows it (code called unused is grepped across the whole tree first), strength
   (`Strong`, `Worth exploring`, `Speculative`), size (S/M/L), and the debt it removes. Bugs and
   security holes go in a separate list. End with what was not read or run. Done when you have
   the user's pick, defer or drop for each row, by number.
   - A dropped candidate with a load-bearing reason: offer an ADR, per the `domain-modeling`
     skill, so later reviews do not re-suggest it.
5. **Shape.** A picked candidate whose interface or seam is not yet clear goes through the
   Grilling loop section of the `improve-codebase-architecture` file, with the user, before
   ticketing.
6. **Hand off.** Commit the docs, then invoke `ship`. Picked improvements go to
   `jira-plan-breakdown` with this report as the source, or to `start-task` when the user wants
   one now.
