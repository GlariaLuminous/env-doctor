# Env Doctor — Example Project

This is a deliberately broken project with environment variable issues for testing Env Doctor.

## Issues Planted

| Variable | Status | Why |
|----------|--------|-----|
| `DATABASE_URL` | 🔴 Missing | Used in 3 files but absent from `.env.example` |
| `API_KEY` | 🟡 Undocumented | In `.env` but not in `.env.example` |
| `sk_live_XXXXXXXXXXXXXX` | 🔒 Hardcoded | Stripe live key in source code |
| `my-super-secret-password-123` | 🔒 Hardcoded | Password hardcoded in Python |
| `NODE_ENV` | 🟡 Stale in example | In `.env.example` but missing from `.env` |
| `SECRET_KEY` | 🗑️ Stale | In `.env.example` but never used in code |
| `REDIS_URL` | 🟡 Undocumented | In `.env` but not in `.env.example` |
| `AUTH_TOKEN` | 🟡 Undocumented | In `.env` but not in `.env.example` |
| `LOG_LEVEL` | 🔵 Has Default | Used in code with fallback value "info" |
| `PORT` | 🔵 Healthy | Properly configured everywhere |

## Try It

```bash
# From your project root (wherever you need env vars checked)
# Just ask your agent:
> Run env doctor on this project
# or
> Check my environment variables
```
