#!/bin/bash
# SessionStart hook: プロジェクト環境のセットアップ

set -euo pipefail

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

# Node.js プロジェクト
if [ -f "$PROJECT_DIR/package.json" ]; then
  echo "Installing Node.js dependencies..."
  cd "$PROJECT_DIR"
  npm install --silent
fi

# Python プロジェクト
if [ -f "$PROJECT_DIR/requirements.txt" ]; then
  echo "Installing Python dependencies..."
  pip install -r "$PROJECT_DIR/requirements.txt" -q
elif [ -f "$PROJECT_DIR/pyproject.toml" ]; then
  echo "Installing Python project..."
  pip install -e "$PROJECT_DIR" -q 2>/dev/null || true
fi

# Go プロジェクト
if [ -f "$PROJECT_DIR/go.mod" ]; then
  echo "Downloading Go modules..."
  cd "$PROJECT_DIR" && go mod download
fi

exit 0
