# Project Rules

## Env Doctor — Environment Variable Diagnostic Skill

This repository is an OpenCode / Claude Code skill for diagnosing and fixing environment variable issues in any project.

## Conventions

- **SKILL.md** is the primary skill definition. All instructions the agent needs to run the audit live here.
- **references/** contains disclosed reference files loaded on demand by the agent during SCAN phase.
- Never expose actual secret values in output. Always redact with `[REDACTED]`.
- Never modify `.env` or `.env.example` without user confirmation.
- Keep the SKILL.md description concise — it sits in every agent's context window.
