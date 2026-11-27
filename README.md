# ai-spec-learning

A project built with spec-driven development: specs first, reviewed by humans, implemented with AI coding agents.

## Getting started

1. Install [Claude Code](https://code.claude.com) and, inside it, the Superpowers plugin:
   ```text
   /plugin marketplace add obra/superpowers-marketplace
   /plugin install superpowers@superpowers-marketplace
   ```
2. Optional, to refresh or upgrade Spec Kit: `uv tool install specify-cli`.
3. Requires `jq` and `git` (used by the Claude Code hooks).

## How we work

| Step | Command | Gate |
| --- | --- | --- |
| Spec | `/speckit-specify`, `/speckit-clarify` | Spec PR approved |
| Plan | `/speckit-plan`, `/speckit-tasks`, `/speckit-analyze` | Plan PR approved |
| Build | `/speckit-implement` | Code PR approved, CI green |
| Close | `/speckit-converge` | Spec matches the code |

Read `AGENTS.md` for the full rules and `.specify/memory/constitution.md` for the principles.

## Layout

- `specs/NNN-name/` feature specs, plans and tasks
- `docs/product/` vision, glossary · `docs/architecture/` system design · `docs/adr/` decisions
- `.specify/` Spec Kit templates and constitution · `.claude/` agent skills, subagents, hooks
