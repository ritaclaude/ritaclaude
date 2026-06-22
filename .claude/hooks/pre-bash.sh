#!/bin/bash
# PreToolUse hook: 危険な Bash コマンドをブロックする

input=$(cat)
COMMAND=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

if [ -z "$COMMAND" ]; then
  exit 0
fi

# ルートディレクトリへの rm -rf をブロック
if echo "$COMMAND" | grep -qE 'rm\s+-[a-z]*r[a-z]*f[a-z]*\s+/' || \
   echo "$COMMAND" | grep -qE 'rm\s+-[a-z]*f[a-z]*r[a-z]*\s+/'; then
  jq -n '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: "rm -rf with absolute path is blocked by project policy. Use relative paths within the project directory."
    }
  }'
  exit 0
fi

# ホームディレクトリへの rm -rf をブロック
if echo "$COMMAND" | grep -qE 'rm\s+-[rf]+\s+~'; then
  jq -n '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: "rm -rf targeting home directory (~) is blocked by project policy."
    }
  }'
  exit 0
fi

# git push --force を警告（main/master ブランチ）
if echo "$COMMAND" | grep -qE 'git\s+push.*--force' && \
   echo "$COMMAND" | grep -qE 'main|master'; then
  jq -n '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "ask",
      permissionDecisionReason: "Force push to main/master branch requires explicit confirmation."
    }
  }'
  exit 0
fi

exit 0
