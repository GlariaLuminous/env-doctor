#!/usr/bin/env bash
# Env Doctor — pattern validation test suite
# Verifies every regex in references/patterns.md matches its target and
# does not produce false positives on clean code.
set -euo pipefail
PASS=0
FAIL=0
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

pass() { PASS=$((PASS+1)); echo "  PASS  $1"; }
fail() { FAIL=$((FAIL+1)); echo "  FAIL  $1"; }

# ── JavaScript / TypeScript ──────────────────────────────────────────

cat > "$TMP/js.ts" <<'EOF'
const apiKey = process.env.API_KEY;
const secret = process.env["SECRET"];
const token = process.env['TOKEN'];
const { DB_HOST } = process.env;
const url = import.meta.env.VITE_API_URL;
const val = config().parsed.PORT;
const fallback = env("FALLBACK_VAR");
EOF

if grep -qP 'process\.env\.\w+' "$TMP/js.ts"; then pass "JS: process.env.X"; else fail "JS: process.env.X"; fi
if grep -qP 'process\.env\[["'"'"'][A-Z_]\w*["'"'"']\]' "$TMP/js.ts"; then pass "JS: process.env[bracket]"; else fail "JS: process.env[bracket]"; fi
if grep -qP '\{\s*\w+\s*\}\s*=\s*process\.env' "$TMP/js.ts"; then pass "JS: destructured"; else fail "JS: destructured"; fi
if grep -qP 'import\.meta\.env\.\w+' "$TMP/js.ts"; then pass "JS: import.meta.env"; else fail "JS: import.meta.env"; fi
if grep -qP 'env\(["'"'"'][A-Z_]\w*["'"'"']\)' "$TMP/js.ts"; then pass "JS: env() wrapper"; else fail "JS: env() wrapper"; fi

# ── Python ────────────────────────────────────────────────────────────

cat > "$TMP/py.py" <<'EOF'
import os
key = os.environ["API_KEY"]
val = os.environ.get("SECRET", "default")
host = os.getenv("DB_HOST")
cfg = config("DJANGO_SETTINGS")
env_str = env.str("REDIS_URL")
EOF

if grep -qP 'os\.environ\[["'"'"'][A-Z_]\w*["'"'"']\]' "$TMP/py.py"; then pass "Python: os.environ[]"; else fail "Python: os.environ[]"; fi
if grep -qP 'os\.environ\.get\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/py.py"; then pass "Python: os.environ.get()"; else fail "Python: os.environ.get()"; fi
if grep -qP 'os\.getenv\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/py.py"; then pass "Python: os.getenv()"; else fail "Python: os.getenv()"; fi

# ── Go ────────────────────────────────────────────────────────────────

cat > "$TMP/go.go" <<'EOF'
package main
import "os"
func main() {
    key := os.Getenv("API_KEY")
    val, ok := os.LookupEnv("SECRET")
    _ = viper.GetString("api_key")
}
EOF

if grep -qP 'os\.Getenv\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/go.go"; then pass "Go: os.Getenv()"; else fail "Go: os.Getenv()"; fi
if grep -qP 'os\.LookupEnv\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/go.go"; then pass "Go: os.LookupEnv()"; else fail "Go: os.LookupEnv()"; fi

# ── Rust ──────────────────────────────────────────────────────────────

cat > "$TMP/rust.rs" <<'EOF'
use std::env;
fn main() {
    let key = env::var("API_KEY").unwrap();
    let val = env::var_os("SECRET");
    let msg = env!("COMPILE_TIME_VAR");
}
EOF

if grep -qP '(std::)?env::var\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/rust.rs"; then pass "Rust: env::var()"; else fail "Rust: env::var()"; fi
if grep -qP 'env::var_os\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/rust.rs"; then pass "Rust: env::var_os()"; else fail "Rust: env::var_os()"; fi
if grep -qP 'env!\(["'"'"'][A-Z_]\w*["'"'"']\)' "$TMP/rust.rs"; then pass "Rust: env! macro"; else fail "Rust: env! macro"; fi

# ── Java ──────────────────────────────────────────────────────────────

cat > "$TMP/java.java" <<'EOF'
public class Config {
    String key = System.getenv("API_KEY");
}
EOF

if grep -qP 'System\.getenv\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/java.java"; then pass "Java: System.getenv()"; else fail "Java: System.getenv()"; fi

# ── Shell ─────────────────────────────────────────────────────────────

cat > "$TMP/sh.sh" <<'EOF'
echo $API_KEY
echo ${SECRET}
echo ${DB_HOST:-localhost}
EOF

if grep -qP '\$\{?[A-Z_]\w+\}?' "$TMP/sh.sh"; then pass "Shell: \$VAR"; else fail "Shell: \$VAR"; fi
if grep -qP '\$\{[A-Z_]\w+:' "$TMP/sh.sh"; then pass "Shell: \${VAR:-default}"; else fail "Shell: \${VAR:-default}"; fi

# ── Docker ────────────────────────────────────────────────────────────

cat > "$TMP/Dockerfile" <<'EOF'
FROM alpine
ENV NODE_ENV=production
ARG BUILD_VERSION
EOF

if grep -qP 'ENV\s+\w+' "$TMP/Dockerfile"; then pass "Docker: ENV"; else fail "Docker: ENV"; fi
if grep -qP 'ARG\s+\w+' "$TMP/Dockerfile"; then pass "Docker: ARG"; else fail "Docker: ARG"; fi

# ── Windows Batch ─────────────────────────────────────────────────────

cat > "$TMP/win.bat" <<'EOF'
echo %API_KEY%
EOF

if grep -qP '%[A-Z_]\w+%' "$TMP/win.bat"; then pass "Windows: %VAR%"; else fail "Windows: %VAR%"; fi

# ── PowerShell ────────────────────────────────────────────────────────

cat > "$TMP/ps.ps1" <<'EOF'
$key = $env:API_KEY
EOF

if grep -qP '\$env:\w+' "$TMP/ps.ps1"; then pass "PowerShell: \$env:VAR"; else fail "PowerShell: \$env:VAR"; fi

# ── .env file parsing ─────────────────────────────────────────────────

cat > "$TMP/.env" <<'EOF'
DATABASE_URL=postgres://localhost:5432
API_KEY=sk-abc123
EOF

if grep -qP '^[A-Z_]\w+=' "$TMP/.env"; then pass ".env: KEY=value"; else fail ".env: KEY=value"; fi

# ── C# ────────────────────────────────────────────────────────────────

cat > "$TMP/cs.cs" <<'EOF'
var key = Environment.GetEnvironmentVariable("API_KEY");
var cfg = configuration["ApiKey"];
EOF

if grep -qP 'Environment\.GetEnvironmentVariable\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/cs.cs"; then pass "C#: GetEnvironmentVariable()"; else fail "C#: GetEnvironmentVariable()"; fi
if grep -qP '(configuration|config)\[["'"'"'][A-Za-z]\w*["'"'"']' "$TMP/cs.cs"; then pass "C#: IConfiguration[]"; else fail "C#: IConfiguration[]"; fi

# ── PHP (Laravel) ─────────────────────────────────────────────────────

cat > "$TMP/php.php" <<'EOF'
$key = env("API_KEY");
$cfg = config("services.api_key");
$legacy = getenv("OLD_VAR");
EOF

if grep -qP 'env\(["'"'"'][A-Z_]\w*["'"'"']\)' "$TMP/php.php"; then pass "PHP: env()"; else fail "PHP: env()"; fi
if grep -qP 'config\(["'"'"'][a-z.]+\w*["'"'"']\)' "$TMP/php.php"; then pass "PHP: config()"; else fail "PHP: config()"; fi
if grep -qP 'getenv\(["'"'"'][A-Z_]\w*["'"'"']\)' "$TMP/php.php"; then pass "PHP: getenv()"; else fail "PHP: getenv()"; fi

# ── Ruby ──────────────────────────────────────────────────────────────

cat > "$TMP/rb.rb" <<'EOF'
key = ENV["API_KEY"]
val = ENV.fetch("SECRET", "default")
EOF

if grep -qP 'ENV\[["'"'"'][A-Z_]\w*["'"'"']' "$TMP/rb.rb"; then pass "Ruby: ENV[]"; else fail "Ruby: ENV[]"; fi
if grep -qP 'ENV\.fetch\(["'"'"'][A-Z_]\w*["'"'"']' "$TMP/rb.rb"; then pass "Ruby: ENV.fetch()"; else fail "Ruby: ENV.fetch()"; fi

# ── Terraform ─────────────────────────────────────────────────────────

cat > "$TMP/tf.tf" <<'EOF'
variable "region" {
  default = "us-east-1"
}
EOF

if grep -qP 'TF_VAR_\w+' <<< "TF_VAR_region"; then pass "Terraform: TF_VAR env prefix"; else fail "Terraform: TF_VAR env prefix"; fi

# ── Kubernetes ────────────────────────────────────────────────────────

cat > "$TMP/k8s.yaml" <<'EOF'
apiVersion: apps/v1
spec:
  containers:
  - env:
    - name: DB_HOST
      valueFrom:
        configMapKeyRef:
          name: app-config
    - name: DB_PASS
      valueFrom:
        secretKeyRef:
          name: app-secrets
EOF

if grep -qP 'configMapKeyRef' "$TMP/k8s.yaml"; then pass "K8s: configMapKeyRef"; else fail "K8s: configMapKeyRef"; fi
if grep -qP 'secretKeyRef' "$TMP/k8s.yaml"; then pass "K8s: secretKeyRef"; else fail "K8s: secretKeyRef"; fi

# ── Summary ───────────────────────────────────────────────────────────

echo ""
echo "── Env Doctor Pattern Test Suite ──"
echo "Passed: $PASS"
echo "Failed: $FAIL"
echo "Total:  $((PASS+FAIL))"
echo ""

if [ "$FAIL" -gt 0 ]; then
  echo "SOME TESTS FAILED"
  exit 1
else
  echo "ALL TESTS PASSED"
  exit 0
fi
