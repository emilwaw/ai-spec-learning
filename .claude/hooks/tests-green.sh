#!/usr/bin/env bash
# Stop: refuse to finish while tests fail. Checks stop_hook_active so it cannot loop forever.
input=$(cat)
[ "$(echo "$input" | jq -r '.stop_hook_active // false')" = "true" ] && exit 0
source "$CLAUDE_PROJECT_DIR/.claude/hooks/project-commands.sh"
[ -z "$TEST_CMD" ] && exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0
if ! out=$($TEST_CMD 2>&1); then
  echo "Tests are failing. Fix them before finishing:" >&2
  echo "$out" | tail -30 >&2
  exit 2
fi
exit 0
