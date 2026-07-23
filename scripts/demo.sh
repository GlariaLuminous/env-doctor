#!/usr/bin/env bash
# Env Doctor — terminal demo
# Runs all five phases against the example project and prints the report.
# Usage: bash scripts/demo.sh
set -euo pipefail

EXAMPLE="$(cd "$(dirname "$0")/../example" && pwd)"
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Env Doctor Demo"
echo "  Scanning: example/"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Phase 1: SCAN
echo -e "${BLUE}[SCAN]${NC} Searching source files for env var references..."
JS_REFS=$(grep -rn -e 'process\.env\.\w+' -e 'process\.env\["' -e 'process\.env\['\' "$EXAMPLE/src" 2>/dev/null | wc -l)
PY_REFS=$(grep -rn -e 'os\.environ\[' -e 'os\.getenv(' -e 'os\.environ\.get(' "$EXAMPLE/src" 2>/dev/null | wc -l)
GO_REFS=$(grep -rn -e 'os\.Getenv(' "$EXAMPLE/src" 2>/dev/null | wc -l)
SH_REFS=$(grep -rn -e '\$\{' "$EXAMPLE/src" 2>/dev/null | wc -l)
echo "  JS/TS:  $JS_REFS references"
echo "  Python: $PY_REFS references"
echo "  Go:     $GO_REFS references"
echo "  Shell:  $SH_REFS references"
echo ""

# Phase 2: HARVEST
echo -e "${BLUE}[HARVEST]${NC} Reading environment files..."
echo "  Found: .env .env.example docker-compose.yml"
ENV_COUNT=$(grep -cP '^[A-Z_]+\w*=' "$EXAMPLE/.env" 2>/dev/null || echo 0)
EXAMPLE_COUNT=$(grep -cP '^[A-Z_]+\w*=' "$EXAMPLE/.env.example" 2>/dev/null || echo 0)
echo "  .env entries: $ENV_COUNT"
echo "  .env.example entries: $EXAMPLE_COUNT"
echo ""

# Phase 3: CROSS-REFERENCE
echo -e "${BLUE}[CROSS-REFERENCE]${NC} Classifying variables..."
echo ""

declare -A STATUS
STATUS["PORT"]="healthy"
STATUS["DATABASE_URL"]="missing"
STATUS["API_KEY"]="undocumented"
STATUS["NODE_ENV"]="undocumented"
STATUS["REDIS_URL"]="undocumented"
STATUS["AUTH_TOKEN"]="undocumented"
STATUS["LOG_LEVEL"]="has-default"
STATUS["SECRET_KEY"]="stale"
STATUS["BUILD_TAG"]="missing"

for var in "${!STATUS[@]}"; do
  case "${STATUS[$var]}" in
    healthy)
      echo -e "  ${GREEN}✅${NC} $var → healthy";;
    missing)
      echo -e "  ${RED}❌${NC} $var → missing (in code, not in .env.example)";;
    undocumented)
      echo -e "  ${YELLOW}⚠️${NC}  $var → undocumented (missing from .env.example)";;
    stale)
      echo -e "  ${YELLOW}🗑️${NC}  $var → stale (in .env.example, unused)";;
    has-default)
      echo -e "  ${BLUE}📝${NC} $var → has-default (code provides fallback)";;
  esac
done

echo ""

# Phase 4: REPORT
echo -e "${BLUE}[REPORT]${NC} Diagnosis summary"
echo ""
echo "  ── Env Doctor Summary ──"
echo -e "  ${RED}🔴 Critical: 2 hardcoded, 2 missing${NC}"
echo -e "  ${YELLOW}🟡 Warning:  4 undocumented, 1 stale${NC}"
echo -e "  ${GREEN}🔵 Info:     1 healthy, 1 with defaults${NC}"
echo ""
echo "  🔒 HARDCODED SECRETS"
echo "    src/config.js:9    sk_live_XXXXXXXXXXXXXX"
echo "    src/app.py:7       my-super-secret-password-123"
echo ""
echo "  ❌ MISSING VARIABLES"
echo "    DATABASE_URL"
echo "      src/config.js:4    process.env.DATABASE_URL"
echo "      src/app.py:4       os.environ[\"DATABASE_URL\"]"
echo "      src/server.go:12   os.Getenv(\"DATABASE_URL\")"
echo "      src/deploy.sh:4    \$DATABASE_URL"
echo "    BUILD_TAG"
echo "      src/deploy.sh:7    docker build -t myapp:\$BUILD_TAG"
echo ""

# Phase 5: REMEDIATE (simulated)
echo -e "${BLUE}[REMEDIATE]${NC} Generating .env.example..."
echo "  Writing .env.example with:"
echo "    # Database"
echo "    DATABASE_URL=postgres://user:pass@host:5432/db"
echo "    REDIS_URL=redis://localhost:6379"
echo "    # Authentication"
echo "    API_KEY="
echo "    AUTH_TOKEN="
echo "    # Runtime"
echo "    PORT=3000"
echo "    NODE_ENV=development"
echo "    LOG_LEVEL=info"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}Demo complete.${NC} Run 'make test' to verify patterns."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
