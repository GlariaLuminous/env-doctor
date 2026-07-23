# Env Doctor — CLAUDE.md

This repository is an OpenCode/Claude Code skill. It contains no runnable application code.

## Important

- **SKILL.md** is the primary artifact. Do not modify it without understanding the five-phase audit structure.
- **references/patterns.md** defines all language detection patterns. Add new patterns here.
- The skill is model-invoked — its `description` field triggers automatic loading in agent sessions.
- Never expose actual secret values in output. Always redact with `[REDACTED]`.
- Never modify `.env` or `.env.example` without user confirmation.
