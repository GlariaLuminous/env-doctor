# Env Var Detection Patterns

Reference for Phase 1 (SCAN). Each entry lists the language, access pattern, and grep expression.

## JavaScript / TypeScript

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| process.env | `process.env.API_KEY` | `process\.env\.\w+` |
| process.env bracket | `process.env["API_KEY"]` or `process.env['API_KEY']` | `process\.env\[["'][A-Z_]\w*["']\]` |
| Destructured | `const { API_KEY } = process.env` | `\{\s*\w+\s*\}\s*=\s*process\.env` |
| Vite import.meta | `import.meta.env.VITE_API_URL` | `import\.meta\.env\.\w+` |
| dotenv + process.env (nest) | `config().parsed.PORT` | `config\(\)\.parsed\.\w+` |
| env wrapper | `env("API_KEY")` or `env('API_KEY')` | `env\(["'][A-Z_]\w*["']\)` |

## Python

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| os.environ | `os.environ["API_KEY"]` | `os\.environ\[["'][A-Z_]\w*["']\]` |
| os.environ.get | `os.environ.get("API_KEY")` | `os\.environ\.get\(["'][A-Z_]\w*["']` |
| os.getenv | `os.getenv("API_KEY")` | `os\.getenv\(["'][A-Z_]\w*["']` |
| python-decouple | `config("API_KEY")` | `config\(["'][A-Z_]\w*["']\)` |
| environs | `env("API_KEY")` or `env.str("API_KEY")` | `env\.\w*\(["'][A-Z_]\w*["']\)` |
| pydantic-settings | `Settings().API_KEY` | `Settings\(\)\.\w+` |

## Go

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| os.Getenv | `os.Getenv("API_KEY")` | `os\.Getenv\(["'][A-Z_]\w*["']` |
| os.LookupEnv | `os.LookupEnv("API_KEY")` | `os\.LookupEnv\(["'][A-Z_]\w*["']` |
| viper | `viper.GetString("api_key")` | `viper\.Get\w+\(["'][a-z_]\w*["']` |
| godotenv | `godotenv.Load()` then `os.Getenv` | combo patterns |

## Rust

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| std::env::var | `std::env::var("API_KEY")` | `(std::)?env::var\(["'][A-Z_]\w*["']` |
| std::env::var_os | `env::var_os("API_KEY")` | `env::var_os\(["'][A-Z_]\w*["']` |
| env! macro | `env!("API_KEY")` | `env!\(["'][A-Z_]\w*["']\)` |
| dotenvy | `dotenvy::var("API_KEY")` | `dotenvy::var\(["'][A-Z_]\w*["']` |
| config crate | `settings.api_key` | `settings\.\w+` |

## Java / Kotlin (JVM)

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| System.getenv | `System.getenv("API_KEY")` | `System\.getenv\(["'][A-Z_]\w*["']` |
| @Value SpEL | `@Value("${api.key}")` | `@Value\("\\$\\{[a-z.]+\}` |
| Spring Environment | `environment.getProperty("api.key")` | `environment\.getProperty\(["'][a-z.]+\w*["']` |
| Dotenv Java | `dotenv.get("API_KEY")` | `dotenv\.get\(["'][A-Z_]\w*["']` |

## C#

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| Environment.GetEnvironmentVariable | `Environment.GetEnvironmentVariable("API_KEY")` | `Environment\.GetEnvironmentVariable\(["'][A-Z_]\w*["']` |
| IConfiguration | `configuration["ApiKey"]` or `config["ApiKey"]` | `(configuration|config)\[["'][A-Za-z]\w*["']` |
| Options pattern | `options.Value.ApiKey` | `options\.\w+\.\w+` |

## PHP (Laravel)

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| env() helper | `env("API_KEY")` | `env\(["'][A-Z_]\w*["']\)` |
| config() helper | `config("services.api_key")` | `config\(["'][a-z.]+\w*["']\)` |
| $_ENV | `$_ENV["API_KEY"]` | `\$_ENV\[["'][A-Z_]\w*["']` |
| $_SERVER | `$_SERVER["API_KEY"]` | `\$_SERVER\[["'][A-Z_]\w*["']` |
| getenv() | `getenv("API_KEY")` | `getenv\(["'][A-Z_]\w*["']\)` |

## Shell / Makefile / Docker

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| $VAR (shell) | `$API_KEY` | `\$\{?[A-Z_]\w+\}?` |
| ${VAR:-default} | `${API_KEY:-default}` | `\$\{[A-Z_]\w+:` |
| ENV VAR (Dockerfile) | `ENV API_KEY=value` | `ENV\s+\w+` |
| ARG (Dockerfile build) | `ARG API_KEY` | `ARG\s+\w+` |
| env_file (docker-compose) | `env_file: .env` | `env_file:` |

## Ruby

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| ENV[] | `ENV["API_KEY"]` | `ENV\[["'][A-Z_]\w*["']` |
| ENV.fetch | `ENV.fetch("API_KEY")` | `ENV\.fetch\(["'][A-Z_]\w*["']` |
| dotenv-rails | via `ENV[]` after load | same as above |

## Elixir

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| System.get_env | `System.get_env("API_KEY")` | `System\.get_env\(["'][A-Z_]\w*["']` |
| Application.get_env | `Application.get_env(:app, :key)` | `Application\.get_env\(` |

## Swift

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| ProcessInfo.processInfo.environment | `ProcessInfo.processInfo.environment["API_KEY"]` | `ProcessInfo\.processInfo\.environment\["` |

## Windows (Batch / PowerShell)

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| %VAR% (cmd) | `%API_KEY%` | `%[A-Z_]\w+%` |
| $env:VAR (PowerShell) | `$env:API_KEY` | `\$env:\w+` |
| [Environment]::GetEnvironmentVariable | `[Environment]::GetEnvironmentVariable("API_KEY")` | `GetEnvironmentVariable\(["'][A-Z_]\w*["']` |

## Terraform / OpenTofu

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| TF_VAR_ env prefix | `TF_VAR_region` | `TF_VAR_\w+` |
| var. reference | `var.region` | `var\.\w+` |
| sensitive variable | `sensitive = true` | — |

## Ansible

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| lookup('env',..) | `lookup('env', 'VAR')` | `lookup\(['\"]env['\"],\s*['\"]\w+['\"]` |
| ansible_env | `ansible_env.VAR` | `ansible_env\.\w+` |
| env_var lookup | `"{{ lookup('env', 'HOME') }}"` | `lookup\(['\"]env['\"]` |

## Kubernetes

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| env from configMapKeyRef | `valueFrom.configMapKeyRef.name` | `configMapKeyRef` |
| env from secretKeyRef | `valueFrom.secretKeyRef.name` | `secretKeyRef` |
| env fieldRef | `fieldRef.fieldPath` | `fieldRef` |
| ConfigMap data | `data:\s*\n\s+VAR:` | `data:\s*$` (multi-line context) |

## npm / package.json scripts

| Pattern | Example | grep expression |
|---------|---------|-----------------|
| env in script | `"start": "NODE_ENV=production node app.js"` | `[A-Z_]\w+=` inside `"scripts": {` block |

## Cross-platform patterns (check all files)

- `.env` file with key=value lines: `^[A-Z_]\w+=`
- YAML/JSON config files referencing env vars: `\$\{[A-Z_]\w+\}`
- CI config files (`.github/workflows/*.yml`, `.gitlab-ci.yml`, `Jenkinsfile`): `env:\s*\w+` or `secrets.\w+`
- `.env` committed to git: check tracked files for a file named exactly `.env` (without `.example` or `.local`)
- Variable name convention check: uppercase with underscores for runtime env vars, lowercase for build-time / compile-time vars

## Scoring rules

When scanning, weight findings by severity:

- **Code reference** (process.env, os.getenv, etc.): high — runtime will fail
- **Shell/Dockerfile reference** (\$VAR): medium — build-time or deploy-time
- **CI/CD secret reference** (secrets.X): medium — deployment gating
- **Hardcoded string literal that looks like a secret**: critical — security issue
