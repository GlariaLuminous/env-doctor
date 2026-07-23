---
name: env-doctor
description: Diagnose and fix environment variable issues in any project. Scans source code for every env var reference, cross-references against .env and .env.example, detects missing values, stale entries, undocumented variables, and hardcoded secrets. Use when the user reports "it works on my machine", a missing env var error at startup, deployment failures due to configuration, or asks to audit, document, or clean up their environment configuration.
---

# Env Doctor

## Overview

Environment variable drift is the most common cause of "works on my machine" bugs. An env var gets added to code, documented nowhere; another gets renamed in `.env` but not in `.env.example`; a third was hardcoded during debugging and left in. Each is invisible to the type system and silent until runtime.

This skill runs a five-phase **audit** — SCAN, HARVEST, CROSS-REFERENCE, REPORT, REMEDIATE — that surfaces every env var problem in the project in one pass.

## Phases

### Phase 1: SCAN — Discover every env var reference

Search the entire project for all environment variable access patterns. Use `grep` with the patterns in `references/patterns.md` to find every reference.

For each match, record:
- **Variable name** (normalized — strip quotes, brackets, default values)
- **File path** and **line number**
- **Access pattern** (e.g. `process.env.X`, `os.Getenv("X")`)
- **Default value** if the code provides one
- **Context** (1–2 lines around the reference to understand how it's used)

Use `grep -rn` with a batch of patterns to minimize passes. Combine multiple patterns into one command where the regex engine supports alternation.

**Exclude** `node_modules/`, `.git/`, `dist/`, `build/`, `vendor/`, `__pycache__/`, `.next/`, `target/`, and any other generated directories.

**Completion criterion**: every non-excluded source file in the project has been searched, and every env var reference is recorded in a structured list with variable name, file, line, pattern, default, and context.

### Phase 2: HARVEST — Read existing `.env` files

Read every environment file found in the project root:
- `.env` — actual values used in development
- `.env.example` / `.env.sample` — documented variables
- `.env.local` / `.env.development` / `.env.production` — environment-specific overrides
- `docker-compose.yml` — `environment:` blocks
- `.env.*` any other dot-env files

For each file, record every key-value pair. Note which file it came from and whether the value is populated or left as a blank template.

**Do not expose actual secret values in the report.** Replace values that look like secrets (tokens, keys, passwords) with `[REDACTED]` — but note that a value exists.

**Completion criterion**: every dot-env file and docker-compose environment block in the project has been read and its variables recorded.

### Phase 3: CROSS-REFERENCE — Classify every variable

Merge the SCAN and HARVEST results. For each unique variable name across all sources, classify it into exactly one category:

| Category | Label | Condition |
|----------|-------|-----------|
| ✅ Healthy | `healthy` | Referenced in code AND present in both `.env` and `.env.example` |
| ⚠️ Undocumented | `undocumented` | Referenced in code AND present in `.env` but NOT in `.env.example` |
| ❌ Missing | `missing` | Referenced in code but NOT present in either `.env` or `.env.example` |
| 🗑️ Stale | `stale` | Listed in `.env.example` but NOT referenced anywhere in code |
| 🔒 Hardcoded | `hardcoded` | Secret-like string literal in code that should be an env var |
| 📝 Has Default | `has-default` | Code provides a fallback; low priority but worth documenting |

**Hardcoded detection**: look for string literals near a variable assignment or config read that look like API keys, tokens, passwords, connection strings, or URLs containing credentials. Flag these regardless of env var status — they are the most dangerous class.

**Completion criterion**: every variable from every source appears in exactly one category, with no omissions and no duplicates.

### Phase 4: REPORT — Generate the diagnosis

Present the findings in this order (most critical first):

**🔴 Critical (must fix)**
- `hardcoded` — each occurrence with file and line. These are security incidents.
- `missing` — each variable with every file and line where it's used. Deployment will fail.

**🟡 Warning (should fix)**
- `undocumented` — each variable with its current file sources. Onboarding will break.
- `stale` — each variable. Confuses future maintainers.

**🔵 Info (good to know)**
- `healthy` — counts only, no detail needed.
- `has-default` — each variable with its default value. Document these defaults.

For each reported variable, show:
```
VAR_NAME
  Status: ❌ missing
  Used in:
    src/config/database.ts:12    — process.env.DB_URL
    src/db/connection.ts:45      — env("DB_URL", "postgres://localhost:5432")
  Default: postgres://localhost:5432
  Suggested .env.example entry: DB_URL=postgres://user:pass@host:5432/db
```

End the report with a summary:
```
── Env Doctor Summary ──
🔴 Critical: 2 hardcoded, 3 missing
🟡 Warning:  5 undocumented, 1 stale
🔵 Info:     12 healthy, 4 with defaults
```

**Completion criterion**: the report is complete, every classified variable is displayed under its category, and the summary totals match the counts.

### Phase 5: REMEDIATE — Fix the issues (with user approval)

Offer to fix each category. **Never modify files without user confirmation.**

1. **Generate `.env.example`** — write or overwrite `.env.example` with every documented variable, a realistic placeholder value, and a comment describing what it controls. Group by module if the project is large.

2. **Remove stale entries** — delete variables from `.env.example` that are never referenced in code.

3. **Add missing entries** — add any missing variables to `.env` with a sensible default or a placeholder, and to `.env.example` with a descriptive comment.

4. **Flag hardcoded secrets** — do NOT auto-replace. For each one, print the exact remediation: replace the literal with `process.env.VAR_NAME` (or the language equivalent) and add the entry to `.env`. Let the user decide the variable name and approve each change.

Write the new `.env.example` with this format:
```
# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=myapp_dev
DB_USER=postgres
# Leave blank — the system will prompt for it on first run
DB_PASS=

# Authentication
JWT_SECRET=
# Generate with: node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
JWT_EXPIRES_IN=7d

# Feature Flags
ENABLE_BETA_FEATURES=false
```

**Completion criterion**: every fix the user approved has been applied, the `.env.example` is complete with comments, and the user has been informed of any hardcoded secrets they need to manually remediate.

## Verification

After completing the audit:
- [ ] Every env var reference in the codebase was found (SCAN)
- [ ] Every `.env` file was read (HARVEST)
- [ ] Every variable has exactly one classification (CROSS-REFERENCE)
- [ ] The report was presented with critical items first (REPORT)
- [ ] User approved all changes before any file was modified (REMEDIATE)
- [ ] `.env.example` is complete with comments and placeholder values
- [ ] Hardcoded secrets were flagged and left for user to decide
