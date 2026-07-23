<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="">
    <img alt="Env Doctor" src="" width="600">
  </picture>
</p>

<h1 align="center">Env Doctor 🩺</h1>

<p align="center">
  <em>One command to diagnose every environment variable problem in your project.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/license-MIT-green?style=flat-square" alt="MIT License">
  <img src="https://img.shields.io/badge/OpenCode-Skill-purple?style=flat-square" alt="OpenCode Skill">
  <img src="https://img.shields.io/badge/Claude%20Code-Skill-blue?style=flat-square" alt="Claude Code Skill">
  <img src="https://img.shields.io/badge/languages-20%2B-orange?style=flat-square" alt="20+ Languages">
  <img src="https://img.shields.io/badge/tests-30%2B-passing-green?style=flat-square" alt="30+ Tests">
  <img src="https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square" alt="PRs Welcome">
</p>

---

## The Problem

Every project has env var drift. A variable gets added to code, documented nowhere. Another gets renamed in `.env` but not in `.env.example`. A third was hardcoded during debugging and left in. Each is invisible to the type system and silent until runtime.

> *"It works on my machine"* → deploy fails → 30 minutes debugging → *"oh, we forgot to set `DATABASE_URL`."*

**Env Doctor** finds all of these in one pass.

## Try It Now (30 seconds)

Clone the repo and point your agent at the built-in example project:

```bash
git clone https://github.com/YOUR_USER/env-doctor.git
cd env-doctor/example
```
Then ask your agent:

```
> Run env doctor on this project
```

You'll see a complete diagnosis of the example project:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Env Doctor
  Scanning: example/
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[SCAN] Searching source files for env var references...
  JS/TS:  6 references
  Python: 3 references
  Go:     3 references
  Shell:  1 reference

[HARVEST] Reading environment files...
  Found: .env .env.example docker-compose.yml
  .env entries: 5
  .env.example entries: 4

[CROSS-REFERENCE] Classifying variables...

  ✅ PORT          → healthy
  ❌ DATABASE_URL  → missing (in code, not in .env.example)
  ⚠️  API_KEY      → undocumented (missing from .env.example)
  ⚠️  NODE_ENV     → undocumented (missing from .env)
  ⚠️  REDIS_URL    → undocumented (missing from .env.example)
  ⚠️  AUTH_TOKEN   → undocumented (missing from .env.example)
  📝 LOG_LEVEL     → has-default (code provides fallback)
  🗑️  SECRET_KEY   → stale (in .env.example, unused)

[REPORT] Diagnosis summary

  ── Env Doctor Summary ──
  🔴 Critical: 2 hardcoded, 1 missing
  🟡 Warning:  4 undocumented, 1 stale
  🔵 Info:     1 healthy, 1 with defaults

  🔒 HARDCODED SECRETS
    src/config.js:9    sk_live_XXXXXXXXXXXXXX
    src/app.py:7       my-super-secret-password-123

  ❌ MISSING VARIABLES
    DATABASE_URL
      src/config.js:4    process.env.DATABASE_URL
      src/app.py:4       os.environ["DATABASE_URL"]
      src/server.go:12   os.Getenv("DATABASE_URL")
      src/deploy.sh:4    $DATABASE_URL

[REMEDIATE] Generating .env.example...
  Writing .env.example with:
    # Database
    DATABASE_URL=postgres://user:pass@host:5432/db
    REDIS_URL=redis://localhost:6379
    # Authentication
    API_KEY=
    AUTH_TOKEN=
    # Runtime
    PORT=3000
    NODE_ENV=development
    LOG_LEVEL=info
```

## How It Works

Env Doctor runs a five-phase **audit**:

| Phase | What it does |
|-------|-------------|
| **SCAN** | Greps every file for env var references across 14+ languages |
| **HARVEST** | Reads `.env`, `.env.example`, `docker-compose.yml`, and more |
| **CROSS-REFERENCE** | Classifies every variable into exactly one category |
| **REPORT** | Prints a color-coded diagnosis with file locations and remediation |
| **REMEDIATE** | Generates `.env.example`, removes stale entries, adds missing ones |

## Diagnosis Categories

| Status | Meaning |
|--------|---------|
| 🔴 **Hardcoded** | Secret-like string literal in source code — security incident |
| 🔴 **Missing** | Referenced in code but absent from all env files — will crash |
| 🟡 **Undocumented** | In use but missing from `.env.example` — onboarding trap |
| 🟡 **Stale** | Listed in `.env.example` but never referenced — dead weight |
| 🔵 **Healthy** | Properly configured and documented |
| 🔵 **Has Default** | Code provides fallback — low priority |

## Supported Languages & Platforms

JavaScript/TypeScript, Python, Go, Rust, Java/Kotlin, C#, PHP/Laravel, Ruby, Elixir, Swift, Shell, PowerShell, Batch, Docker, Makefile, Terraform, Kubernetes, Ansible, npm scripts, CI/CD configs, and any `.env` / `docker-compose.yml` file.

## Installation

### OpenCode

```bash
# Global install (available in all projects)
git clone https://github.com/YOUR_USER/env-doctor.git ~/.config/opencode/skills/env-doctor

# Project-local install
git clone https://github.com/YOUR_USER/env-doctor.git .opencode/skills/env-doctor
```

### Claude Code

```bash
git clone https://github.com/YOUR_USER/env-doctor.git ~/.claude/skills/env-doctor
```

### Verify Installation

Restart your agent and try:

```
> Check my environment variables
> Run env doctor on this project
> Why does my .env.example not match what the code needs?
```

## Usage Examples

### Diagnose a new project

Prompt your agent:

```
Run env doctor on this project
```

It will scan the entire codebase, read all env files, and produce a full report.

### Fix a specific issue

```
I have a DATABASE_URL error in production. Check my env vars.
```

### Clean up before onboarding

```
Audit my environment configuration and generate a proper .env.example
```

## Project Structure

```
env-doctor/
├── SKILL.md                 # Skill definition (what the agent loads)
├── references/
│   └── patterns.md          # 20+ language env var detection patterns
├── tests/
│   └── test-patterns.bash   # 30+ pattern validation tests
├── .github/workflows/
│   └── validate.yml         # CI pipeline (frontmatter + file checks)
├── AGENTS.md                # Project rules for OpenCode
├── CLAUDE.md                # Root-level agent instructions
├── CHANGELOG.md             # Version history
├── CONTRIBUTING.md          # Contribution guide
├── .editorconfig            # Cross-editor consistency
├── .gitattributes           # Line ending normalization
├── LICENSE                  # MIT
├── Makefile                 # install / validate / test / check
├── install.sh               # One-command installer
└── README.md                # This file
```

## Development

```bash
make validate       # Check SKILL.md frontmatter
make test           # Run pattern test suite (30+ tests)
make check          # validate + test
make stats          # Show project statistics
```

The test suite verifies every language detection pattern against real code snippets. Run it before submitting PRs.

## Why Env Doctor?

Because every project deserves a single command that answers:

> *"What env vars do I need to set — and which ones are already managed?"*

No config files. No dependencies. One SKILL.md file that works in any OpenCode or Claude Code session.

## License

MIT
