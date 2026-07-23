#!/usr/bin/env bash
set -euo pipefail

INSTALL_DIR="${1:-$HOME/.config/opencode/skills/env-doctor}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing env-doctor to $INSTALL_DIR"
mkdir -p "$(dirname "$INSTALL_DIR")"
cp -r "$SCRIPT_DIR" "$INSTALL_DIR"
echo "Done. Restart OpenCode to use env-doctor."
