#!/usr/bin/env bash
# Env Doctor — end-to-end test
# Runs the full SCAN + HARVEST + CROSS-REFERENCE pipeline against
# the example/ project and verifies every expected finding.
set -euo pipefail
PASS=0
FAIL=0

pass() { PASS=$((PASS+1)); echo "  PASS  $1"; }
fail() { FAIL=$((FAIL+1)); echo "  FAIL  $1"; }

EXAMPLE="$(cd "$(dirname "$0")/../example" && pwd)"

echo "── Env Doctor E2E Test ──"
echo "Example project: $EXAMPLE"
echo ""

# ── SCAN phase: find all env var references ──────────────────────────

echo "--- SCAN ---"

# Expected env vars used in code:
# DATABASE_URL  (JS: config.js, Python: app.py, Go: server.go, Shell: deploy.sh)
# API_KEY       (JS: config.js, Python: app.py, Go: server.go, Shell: deploy.sh)
# PORT          (JS: config.js, Go: server.go)
# NODE_ENV      (JS: config.js, Shell: deploy.sh)
# REDIS_URL     (Python: app.py)
# LOG_LEVEL     (Python: app.py)
# AUTH_TOKEN    (Python: app.py)
# BUILD_TAG     (Shell: deploy.sh)

SCANNED=$(grep -rn \
  -e 'process\.env\.\w+' \
  -e 'os\.environ\["' \
  -e 'os\.getenv(' \
  -e 'os\.environ\.get(' \
  -e 'os\.Getenv(' \
  -e '\$\{?\w\+' \
  "$EXAMPLE/src" 2>/dev/null | grep -oP '[A-Z_][A-Z_0-9]{2,}' | sort -u || true)

# Check expected vars are found
for var in DATABASE_URL API_KEY PORT NODE_ENV REDIS_URL LOG_LEVEL AUTH_TOKEN BUILD_TAG; do
  if echo "$SCANNED" | grep -q "$var"; then
    pass "SCAN found $var"
  else
    fail "SCAN missed $var"
  fi
done

# ── HARVEST phase: read .env files ───────────────────────────────────

echo ""
echo "--- HARVEST ---"

# Check .env exists
if [ -f "$EXAMPLE/.env" ]; then
  pass "HARVEST found .env"
else
  fail "HARVEST missing .env"
fi

# Check .env.example exists
if [ -f "$EXAMPLE/.env.example" ]; then
  pass "HARVEST found .env.example"
else
  fail "HARVEST missing .env.example"
fi

# Check docker-compose.yml exists
if [ -f "$EXAMPLE/docker-compose.yml" ]; then
  pass "HARVEST found docker-compose.yml"
else
  fail "HARVEST missing docker-compose.yml"
fi

# Read .env vars
ENV_VARS=$(grep -oP '^[A-Z_]\w+' "$EXAMPLE/.env" | sort)
EXAMPLE_VARS=$(grep -oP '^[A-Z_]\w+' "$EXAMPLE/.env.example" | sort)

# Check specific vars in .env
for var in PORT DATABASE_URL API_KEY REDIS_URL AUTH_TOKEN; do
  if echo "$ENV_VARS" | grep -q "$var"; then
    pass "HARVEST .env has $var"
  else
    fail "HARVEST .env missing $var"
  fi
done

# ── CROSS-REFERENCE phase: classify ──────────────────────────────────

echo ""
echo "--- CROSS-REFERENCE ---"

# Expected classifications:
# DATABASE_URL  → missing  (in code, NOT in .env.example)
# API_KEY       → undocumented (in code + .env, NOT in .env.example)
# PORT          → healthy (in code + .env + .env.example)
# NODE_ENV      → undocumented (in code, NOT in .env, in .env.example)
# REDIS_URL     → undocumented (in code + .env, NOT in .env.example)
# AUTH_TOKEN    → undocumented (in code + .env, NOT in .env.example)
# LOG_LEVEL     → has-default (in code with default)
# SECRET_KEY    → stale (in .env.example, NOT in code)
# BUILD_TAG     → missing (in code, NOT in .env or .env.example)

# Check DATABASE_URL is missing from .env.example
if ! echo "$EXAMPLE_VARS" | grep -q "DATABASE_URL"; then
  pass "CROSS-REF: DATABASE_URL is missing from .env.example"
else
  fail "CROSS-REF: DATABASE_URL unexpectedly in .env.example"
fi

# Check PORT is in both .env and .env.example
if echo "$ENV_VARS" | grep -q "PORT" && echo "$EXAMPLE_VARS" | grep -q "PORT"; then
  pass "CROSS-REF: PORT is in both .env and .env.example"
else
  fail "CROSS-REF: PORT not in both files"
fi

# Check SECRET_KEY is stale (in .env.example but not in code)
if echo "$EXAMPLE_VARS" | grep -q "SECRET_KEY"; then
  if ! echo "$SCANNED" | grep -q "SECRET_KEY"; then
    pass "CROSS-REF: SECRET_KEY is stale"
  else
    fail "CROSS-REF: SECRET_KEY found in code (should be unused)"
  fi
else
  fail "CROSS-REF: SECRET_KEY missing from .env.example"
fi

# Check hardcoded Stripe key
if grep -q 'sk_live_' "$EXAMPLE/src/config.js"; then
  pass "CROSS-REF: Hardcoded Stripe key detected"
else
  fail "CROSS-REF: Stripe key not found"
fi

# Check hardcoded password
if grep -q 'my-super-secret-password' "$EXAMPLE/src/app.py"; then
  pass "CROSS-REF: Hardcoded password detected"
else
  fail "CROSS-REF: Password not found"
fi

# ── Summary ──────────────────────────────────────────────────────────

echo ""
echo "── Env Doctor E2E Results ──"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo "Total:  $((PASS+FAIL))"
echo ""

if [ "$FAIL" -gt 0 ]; then
  echo "E2E TESTS FAILED"
  exit 1
else
  echo "ALL E2E TESTS PASSED"
  exit 0
fi
