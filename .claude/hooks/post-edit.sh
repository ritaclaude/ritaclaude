#!/bin/bash
# PostToolUse hook: ファイル編集後にリンターを実行する

input=$(cat)
FILE_PATH=$(echo "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"

# TypeScript / JavaScript
if echo "$FILE_PATH" | grep -qE '\.(ts|tsx|js|jsx)$'; then
  if [ -f "$PROJECT_DIR/node_modules/.bin/eslint" ]; then
    "$PROJECT_DIR/node_modules/.bin/eslint" --quiet "$FILE_PATH" 2>&1 || true
  fi
  if [ -f "$PROJECT_DIR/node_modules/.bin/tsc" ]; then
    cd "$PROJECT_DIR" && "$PROJECT_DIR/node_modules/.bin/tsc" --noEmit --skipLibCheck 2>&1 | head -20 || true
  fi
fi

# Python
if echo "$FILE_PATH" | grep -qE '\.py$'; then
  if command -v ruff >/dev/null 2>&1; then
    ruff check "$FILE_PATH" 2>&1 || true
  elif command -v flake8 >/dev/null 2>&1; then
    flake8 "$FILE_PATH" 2>&1 || true
  fi
fi

# Go
if echo "$FILE_PATH" | grep -qE '\.go$'; then
  if command -v gofmt >/dev/null 2>&1; then
    gofmt -l "$FILE_PATH" 2>&1 || true
  fi
fi

exit 0
