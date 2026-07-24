<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="">
    <img alt="Env Doctor" src="" width="600">
  </picture>
</p>

<h1 align="center">Env Doctor 🩺</h1>

<p align="center">
  <em>一句命令，查出你项目里所有环境变量的问题。</em>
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

## 痛点

每个项目都会遇到环境变量失控的问题。有人在代码里加了个变量，但没写进 `.env.example`。有人把 `.env` 里的变量改名了，但没人更新文档。还有人调试时图省事直接把密钥写死在代码里，然后忘了改回去。

类型系统检查不到它们，编译也不会报错。直到部署那一刻才炸：

> *"我本地跑得好好的啊"* → 部署失败 → 排查半小时 → *"哦，忘了设 `DATABASE_URL`。"*

**Env Doctor** 一次扫描，把这些全部揪出来。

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

## 工作原理

Env Doctor 执行一套五阶段**体检**流程：

| 阶段 | 做了什么 |
|------|---------|
| **SCAN** | 扫描所有源码文件，找出所有用到的环境变量（覆盖 20+ 语言） |
| **HARVEST** | 读取 `.env`、`.env.example`、`docker-compose.yml` 等配置 |
| **CROSS-REFERENCE** | 交叉比对，每个变量归入唯一分类 |
| **REPORT** | 按严重程度输出诊断报告，标明文件和行号 |
| **REMEDIATE** | 生成完整的 `.env.example`，清理过期项，补充遗漏项 |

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

## 为什么要用 Env Doctor？

因为每个项目都值得有一个命令，能随时回答：

> *"这个项目到底要配哪些环境变量？哪些我已经配好了？"*

不需要装任何依赖，不需要写配置文件。一个 `SKILL.md` 文件，在任何 OpenCode 或 Claude Code 会话里都能直接用。

## License

MIT
