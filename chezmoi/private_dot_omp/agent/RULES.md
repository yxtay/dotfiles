# Rules

Project `AGENTS.md` and `README.md` apply to delegated work too: read them before you act,
even when they were not loaded into your context automatically.

- Work in a feature branch. Commit per slice with Conventional Commits and push the branch
  regularly.
- Never echo secrets in commands, output, or artifacts; redact them.
- Ask before anything public or irreversible. Unattended runs act only within their task.
- Change callers, tests, fixtures, config, and exports together. A bug fix leaves a regression
  test. Keep input validation, data-loss handling, security, and accessibility intact.
