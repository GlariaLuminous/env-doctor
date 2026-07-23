# Env Doctor 🩺

> An OpenCode/Claude Code skill that finds every environment variable problem in your project — missing vars, undocumented config, stale entries, and hardcoded secrets.

## The Problem

Every project has env var drift. A variable gets added to code, documented nowhere. Another gets renamed in `.env` but not in `.env.example`. A third was hardcoded during debugging and left in. Each is invisible to the type system and silent until runtime.

The result: *"It works on my machine"* → deploy fails → 30 minutes debugging → "oh, we forgot to set `DATABASE_URL`."

## What It Does

| Phase | What |
|-------|------|
| **SCAN** | Greps every file in your project for env var references across 14+ languages |
| **HARVEST** | Reads `.env`, `.env.example`, `docker-compose.yml`, and more |
| **CROSS-REFERENCE** | Classifies every variable into exactly one category |
| **REPORT** | Prints a color-coded diagnosis with file locations and remediation |
| **REMEDIATE** | Generates `.env.example`, removes stale entries, adds missing ones |

## Diagnosis Categories

| Status | Meaning |
|--------|---------|
| 🔴 Critical | Hardcoded secret in source code — security incident |
| 🔴 Missing | Referenced in code but absent from all env files — will crash |
| 🟡 Undocumented | In use but missing from `.env.example` — onboarding trap |
| 🟡 Stale | Listed in `.env.example` but never referenced — dead weight |
| 🔵 Healthy | Properly configured and documented |
| 🔵 Has Default | Code provides fallback — low priority |

## Supported Languages & Frameworks

JavaScript/TypeScript, Python, Go, Rust, Java/Kotlin, C#, PHP/Laravel, Ruby, Elixir, Swift, Shell, Docker, Makefile, CI/CD configs.

## Quick Start

```bash
# Clone into your skills directory
git clone https://github.com/YOUR_USER/env-doctor.git ~/.config/opencode/skills/env-doctor

# Or project-local
git clone https://github.com/YOUR_USER/env-doctor.git .opencode/skills/env-doctor
```

Then in any OpenCode session:

```
> Check my environment variables
> Run env doctor on this project
> Why does my .env.example not match what the code needs?
```

## Example Output

```
── Env Doctor Summary ──
🔴 Critical: 2 hardcoded, 3 missing
🟡 Warning:  5 undocumented, 1 stale
🔵 Info:     12 healthy, 4 with defaults

DATABASE_URL
  Status: ❌ missing
  Used in:
    src/config/database.ts:12    — process.env.DATABASE_URL
    src/db/connection.ts:45      — env("DATABASE_URL", "postgres://localhost:5432")
  Suggested: DATABASE_URL=postgres://user:pass@host:5432/db

JWT_SECRET
  Status: 🔒 hardcoded
  File: src/auth/index.ts:23
  Value: "super-secret-key-123"  ← should be in env var
  Suggested: move to JWT_SECRET
```

## Why This Exists

Because every project deserves a single command that answers: *"what env vars do I need to set?"*
