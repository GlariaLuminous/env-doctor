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

## 30秒体验

把项目克隆下来，让你的 agent 扫描自带的示例项目：

```bash
git clone https://github.com/GlariaLuminous/env-doctor.git
cd env-doctor/example
```
然后对 agent 说：

```
> 帮我检查这个项目的环境变量
```

你马上就能看到完整的诊断报告：

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Env Doctor
  Scanning: example/
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[SCAN] 扫描源码中的环境变量引用...
  JS/TS:  6 references
  Python: 3 references
  Go:     3 references
  Shell:  1 reference

[HARVEST] 读取环境配置文件...
  Found: .env .env.example docker-compose.yml
  .env entries: 5
  .env.example entries: 4

[CROSS-REFERENCE] 交叉比对分类...

  ✅ PORT          → healthy
  ❌ DATABASE_URL  → missing (in code, not in .env.example)
  ⚠️  API_KEY      → undocumented (missing from .env.example)
  ⚠️  NODE_ENV     → undocumented (missing from .env)
  ⚠️  REDIS_URL    → undocumented (missing from .env.example)
  ⚠️  AUTH_TOKEN   → undocumented (missing from .env.example)
  📝 LOG_LEVEL     → has-default (code provides fallback)
  🗑️  SECRET_KEY   → stale (in .env.example, unused)

[REPORT] 诊断报告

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

[REMEDIATE] 生成 .env.example...
  写入 .env.example：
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

## 诊断分类

| 状态 | 含义 |
|------|------|
| 🔴 **硬编码** | 密钥直接写在源码里 — 安全事件 |
| 🔴 **缺失** | 代码里用了，但所有 env 文件里都没有 — 部署必崩 |
| 🟡 **未文档化** | 在用，但没写进 `.env.example` — 新人接手必踩坑 |
| 🟡 **已过期** | `.env.example` 里有，但代码里早就不用了 — 纯属误导 |
| 🔵 **健康** | 配置正确，文档齐全 |
| 🔵 **有默认值** | 代码里有 fallback 值，低优先级 |

## 支持的语言和平台

JavaScript/TypeScript、Python、Go、Rust、Java/Kotlin、C#、PHP/Laravel、Ruby、Elixir、Swift、Shell、PowerShell、Batch、Docker、Makefile、Terraform、Kubernetes、Ansible、npm scripts、CI/CD 配置文件，以及任何 `.env` / `docker-compose.yml` 文件。

## 安装

### OpenCode

```bash
# 全局安装（所有项目可用）
git clone https://github.com/GlariaLuminous/env-doctor.git ~/.config/opencode/skills/env-doctor

# 项目级安装
git clone https://github.com/GlariaLuminous/env-doctor.git .opencode/skills/env-doctor
```

### Claude Code

```bash
git clone https://github.com/GlariaLuminous/env-doctor.git ~/.claude/skills/env-doctor
```

### 验证安装

重启你的 agent，然后试试：

```
> 帮我检查环境变量
> 给我扫描这个项目的 env 配置
> 为什么我的 .env.example 和代码对不上？
```

## 使用场景

### 新项目诊断

对 agent 说：

```
帮我检查这个项目的环境变量配置
```

它会扫描全部源码、读取所有 env 文件，出一份完整报告。

### 排查特定问题

```
生产环境报 DATABASE_URL 错误，帮我查查环境变量
```

### 新人入职前清理

```
审计一下项目的环境配置，生成一份干净的 .env.example
```

## 项目结构

```
env-doctor/
├── SKILL.md                 # 技能定义（agent 加载的核心文件）
├── references/
│   └── patterns.md          # 20+ 语言的环境变量检测模式
├── tests/
│   └── test-patterns.bash   # 30+ 模式验证测试
├── example/                 # 示例项目（内置问题供测试）
├── .github/workflows/
│   └── validate.yml         # CI 流水线
├── AGENTS.md                # OpenCode 项目规则
├── CLAUDE.md                # Agent 根目录指令
├── CHANGELOG.md             # 版本历史
├── CONTRIBUTING.md          # 贡献指南
├── .editorconfig            # 跨编辑器一致性
├── .gitattributes           # 换行符规范
├── LICENSE                  # MIT
├── Makefile                 # install / validate / test / check
├── install.sh               # 一键安装脚本
└── README.md                # 本文件
```

## 开发

```bash
make validate       # 检查 SKILL.md 格式
make test           # 跑模式测试（30+ 用例）
make check          # validate + test 一起跑
make stats          # 查看项目统计
make demo           # 跑演示（在 example/ 上展示完整流程）
```

测试套件用真实代码片段验证每种语言的检测模式。提交 PR 前记得跑一遍。

## 为什么要用 Env Doctor？

因为每个项目都值得有一个命令，能随时回答：

> *"这个项目到底要配哪些环境变量？哪些我已经配好了？"*

不需要装任何依赖，不需要写配置文件。一个 `SKILL.md` 文件，在任何 OpenCode 或 Claude Code 会话里都能直接用。

## 许可证

MIT
