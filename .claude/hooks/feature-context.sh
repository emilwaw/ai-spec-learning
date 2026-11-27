#!/usr/bin/env bash
# SessionStart: print the branch, active feature and open questions. Stdout is added to Claude's context.
cd "$CLAUDE_PROJECT_DIR" || exit 0
echo "Branch: $(git branch --show-current 2>/dev/null)"
feat=$(jq -r '.feature_directory // empty' .specify/feature.json 2>/dev/null)
if [ -z "$feat" ]; then
  echo "Active feature: none. Start one with /speckit-specify."
  exit 0
fi
echo "Active feature: $feat"
if [ -f "$feat/tasks.md" ]; then
  echo "Tasks: $(grep -c '^- \[ \]' "$feat/tasks.md") open, $(grep -ci '^- \[x\]' "$feat/tasks.md") done"
fi
if [ -f "$feat/spec.md" ] && grep -q 'NEEDS CLARIFICATION' "$feat/spec.md"; then
  echo "Open clarifications in spec.md (run /speckit-clarify):"
  grep -n 'NEEDS CLARIFICATION' "$feat/spec.md" | head -5
fi
exit 0
