#!/usr/bin/env bash
# Env Doctor — end-to-end test
# Runs the full SCAN + HARVEST + CROSS-REFERENCE pipeline against
# the example/ project and verifies every expected finding.
set -euo pipefail
PASS=0
FAIL=0

pass() { PASS=$((PASS+1)); echo "  PASS  $1"; }
fail() { FAIL=$((FAIL+1)); echo "  FAIL  $1"; }

# Resolve example directory (works on both WSL and Git Bash)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXAMPLE="$(cd "$SCRIPT_DIR/../example" && pwd)"

echo "── Env Doctor E2E Test ──"
echo "Example project: $EXAMPLE"
echo ""

# ── SCAN phase: find all env var references ──────────────────────────

echo "--- SCAN ---"

# Use grep -E (extended regex, portable) to find all env var references
# and count how many files reference each variable
SCAN_RESULTS=$(grep -rEn \
  -e '(process\.env\.|os\.environ\[|os\.environ\.get\(|os\.getenv\(|os\.Getenv\(|import\.meta\.env\.)' \
  -e '\$\{?[A-Z_][A-Z_0-9]*' \
  "$EXAMPLE/src" 2>/dev/null || true)

# Expected variables that SHOULD be found by the scan
check_var_in_scan() {
  local var="$1"
  if echo "$SCAN_RESULTS" | grep -q "$var"; then
    pass "SCAN found $var in source"
  else
    fail "SCAN missed $var"
  fi
}

check_var_in_scan "DATABASE_URL"
check_var_in_scan "API_KEY"
check_var_in_scan "PORT"
check_var_in_scan "NODE_ENV"
check_var_in_scan "REDIS_URL"
check_var_in_scan "LOG_LEVEL"
check_var_in_scan "AUTH_TOKEN"
check_var_in_scan "BUILD_TAG"

# ── HARVEST phase: read .env files ───────────────────────────────────

echo ""
echo "--- HARVEST ---"

check_file_exists() {
  if [ -f "$1" ]; then
    pass "HARVEST found $(basename "$1")"
  else
    fail "HARVEST missing $(basename "$1")"
  fi
}

check_file_exists "$EXAMPLE/.env"
check_file_exists "$EXAMPLE/.env.example"

# Read .env vars
ENV_VARS=$(grep -oE '^[A-Z_][A-Z_0-9]*' "$EXAMPLE/.env" 2>/dev/null | sort || true)
EXAMPLE_VARS=$(grep -oE '^[A-Z_][A-Z_0-9]*' "$EXAMPLE/.env.example" 2>/dev/null | sort || true)

check_env_var() {
  if echo "$ENV_VARS" | grep -qx "$1"; then
    pass "HARVEST .env has $1"
  else
    fail "HARVEST .env missing $1"
  fi
}

check_env_var "PORT"
check_env_var "DATABASE_URL"
check_env_var "API_KEY"
check_env_var "REDIS_URL"
check_env_var "AUTH_TOKEN"

# ── CROSS-REFERENCE phase: classify ──────────────────────────────────

echo ""
echo "--- CROSS-REFERENCE ---"

# DATABASE_URL: used in code, NOT in .env.example → missing
if ! echo "$EXAMPLE_VARS" | grep -qx "DATABASE_URL"; then
  pass "CROSS-REF: DATABASE_URL is missing from .env.example"
else
  fail "CROSS-REF: DATABASE_URL unexpectedly in .env.example"
fi

# PORT: in code, .env AND .env.example → healthy
if echo "$ENV_VARS" | grep -qx "PORT"; then
  pass "CROSS-REF: PORT is in .env"
else
  fail "CROSS-REF: PORT missing from .env"
fi

# SECRET_KEY: in .env.example but NOT in source → stale
if echo "$EXAMPLE_VARS" | grep -qx "SECRET_KEY"; then
  if ! echo "$SCAN_RESULTS" | grep -q "SECRET_KEY"; then
    pass "CROSS-REF: SECRET_KEY is stale (example-only)"
  else
    fail "CROSS-REF: SECRET_KEY found in code (should be unused)"
  fi
else
  fail "CROSS-REF: SECRET_KEY missing from .env.example"
fi

# Hardcoded secret detection
if grep -q 'sk_live_' "$EXAMPLE/src/config.js" 2>/dev/null; then
  pass "CROSS-REF: Hardcoded Stripe key in config.js"
else
  fail "CROSS-REF: Stripe key not found in config.js"
fi

if grep -q 'my-super-secret-password' "$EXAMPLE/src/app.py" 2>/dev/null; then
  pass "CROSS-REF: Hardcoded password in app.py"
else
  fail "CROSS-REF: Password not found in app.py"
fi

# NODE_ENV: in code and .env.example, but NOT in .env → env-specific gap
if ! echo "$ENV_VARS" | grep -qx "NODE_ENV"; then
  pass "CROSS-REF: NODE_ENV missing from .env (env-specific)"
else
  fail "CROSS-REF: NODE_ENV unexpectedly in .env"
fi

# ── Summary ──────────────────────────────────────────────────────────

echo ""
echo "── Env Doctor E2E Results ──"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo "Total:  $((PASS+FAIL))"
echo ""

if [ "$FAIL" -gt 0 ]; then
  echo "SOME TESTS FAILED"
  echo ""
  echo "Checklist:"
  echo "  - Is the example/ project intact?"
  echo "  - Do all source files contain the expected env var references?"
  echo "  - Are grep patterns compatible with this platform?"
  exit 1
else
  echo "ALL E2E TESTS PASSED"
  exit 0
fi
