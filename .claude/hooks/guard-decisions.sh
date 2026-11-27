#!/usr/bin/env bash
# PreToolUse (Edit|Write|MultiEdit): block edits to env files, the constitution and accepted ADRs.
# Exit code 2 blocks the tool call and sends stderr back to Claude.
f=$(jq -r '.tool_input.file_path // empty')
[ -z "$f" ] && exit 0
case "$f" in
  *.env.example) ;;
  *.env|*.env.*)
    echo "Blocked: never write env files. Document variables in .env.example instead." >&2; exit 2 ;;
  */.specify/memory/constitution.md)
    # Editable while still a draft (version line says "(draft)"); locked once ratified.
    if ! grep -q '(draft)' "$f" 2>/dev/null && [ "${ALLOW_CONSTITUTION_EDIT:-}" != "1" ]; then
      echo "Blocked: constitution changes need an ADR and human approval. Draft an ADR with the new-adr skill instead." >&2; exit 2
    fi ;;
  */docs/adr/*.md)
    if [ -f "$f" ] && grep -qiE '^status: *accepted' "$f"; then
      echo "Blocked: $f is accepted and immutable. Write a superseding ADR with the new-adr skill." >&2; exit 2
    fi ;;
esac
exit 0
