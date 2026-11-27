#!/usr/bin/env bash
# PostToolUse (Edit|Write|MultiEdit): format the edited file, if a formatter is configured.
source "$CLAUDE_PROJECT_DIR/.claude/hooks/project-commands.sh"
[ -z "$FORMAT_CMD" ] && exit 0
f=$(jq -r '.tool_input.file_path // empty')
[ -z "$f" ] || [ ! -f "$f" ] && exit 0
$FORMAT_CMD "$f" >/dev/null 2>&1 || true
exit 0
