@AGENTS.md

## Claude Code specifics
- Spec Kit commands are installed as skills: `/speckit-specify`, `/speckit-clarify`, `/speckit-plan`,
  `/speckit-tasks`, `/speckit-analyze`, `/speckit-implement`, `/speckit-converge`.
- With the Superpowers plugin installed: use brainstorming before a new spec, test-driven-development
  and subagent-driven-development during implementation, requesting-code-review before opening a PR.
- Ask the `spec-reviewer` subagent to review any new or changed `spec.md` or `plan.md` before humans do.
- Hooks in `.claude/settings.json` block edits to accepted ADRs, the constitution and env files.
  If a hook blocks you, follow its message; do not work around it.
