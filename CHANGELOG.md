# Changelog

## 1.0.0 — 2026-07-23

Initial release.

- Five-phase audit: SCAN, HARVEST, CROSS-REFERENCE, REPORT, REMEDIATE
- Language detection for 20+ platforms (JS/TS, Python, Go, Rust, Java, C#, PHP, Ruby, Elixir, Swift, Shell, Docker, Windows, Terraform, K8s, Ansible, npm)
- Six diagnosis categories: hardcoded, missing, undocumented, stale, healthy, has-default
- Hardcoded secret detection with API key / token / password patterns
- `.env.example` generation with grouped comments and placeholder values
- GitHub Actions CI for validation
- Full pattern test suite (30+ tests across all supported languages)
