# Readlist Constitution

<!-- DRAFT. Example project "Readlist" chosen to practise the workflow; replace freely.
     Refine later with /speckit-constitution; every change after ratification needs an ADR. -->

## Core Principles

### I. Spec before code (NON-NEGOTIABLE)
No production code without a merged `spec.md` in `specs/NNN-name/`. Specs describe WHAT and WHY
(user stories, acceptance criteria); they never name technologies. Small fixes and chores are exempt
(see "Process sizing").

### II. Specs stay alive (spec-anchored)
When behaviour changes, the matching `spec.md` changes in the same pull request. Run
`/speckit-converge` before a feature is closed. A spec that disagrees with the code is a bug.

### III. Test-first
Every acceptance criterion maps to at least one automated test. Tests are written and seen failing
before the implementation. No test is skipped, disabled or deleted to make CI green.

### IV. Decisions are recorded
A decision that is costly to reverse or spans more than one feature gets an ADR in `docs/adr/`
(MADR format). Accepted ADRs are never edited; they are superseded by a new ADR.

### V. Simplicity and small steps
Prefer the simplest design that meets the spec. Pull requests stay small (one task group, roughly
under 400 changed lines of code). Added complexity must be justified in `plan.md`.

## Technology and constraints

<!-- Example values chosen to demonstrate the workflow; see ADR-0003. Change them freely while this is a draft. -->
- Language and runtime: TypeScript (strict) on Node.js 22, ES modules
- Web framework: Fastify 5; every route has a JSON schema for input and output
- Storage: SQLite for v0.x through a thin repository layer, so it can be swapped later
- Tests: Vitest; HTTP behaviour tested through `app.inject` without opening ports
- Formatting and types: Prettier and `tsc --noEmit`; `npm run lint` runs both
- Hosting and deployment: a single container; target platform decided by an ADR before first deploy
- Commands: `npm test`, `npm run lint`, `npm run dev` (kept in sync with AGENTS.md and `.claude/hooks/project-commands.sh`)
- Security: no secrets in the repository; configuration through environment variables,
  documented in `.env.example`.

## Development workflow and quality gates

1. Gate 1, spec: `/speckit-specify` then `/speckit-clarify`; the spec PR is approved by a human.
2. Gate 2, plan: `/speckit-plan`, ADRs for big decisions, `/speckit-tasks`, `/speckit-analyze`;
   the plan PR is approved by a human.
3. Gate 3, code: `/speckit-implement` task by task; CI green and a human approval on every code PR.
4. Agent-authored work is labelled `agent-authored`. The person who ran the agent is accountable.

### Process sizing
- Typo, small bug, config: normal PR, no spec.
- Feature under a day: short `spec.md` + `tasks.md`, no `plan.md` needed.
- Larger or architectural feature: the full pipeline with all three gates.

Generated documents are concise: a spec fits on about two pages and does not restate the template.

## Governance

This constitution overrides other practices. Amendments need an ADR, a PR approved by the tech lead,
and a version bump below (MAJOR: principle removed or redefined; MINOR: principle added; PATCH: wording).
`AGENTS.md` holds day-to-day guidance for coding agents and must not contradict this file.

**Version**: 0.1.0 (draft) | **Ratified**: TODO | **Last Amended**: 2026-11-27
