# AGENTS.md

## Project
Readlist (example project for practising spec-driven development): a small web API that lets a team
share links to articles and track who has read them.
Stack: TypeScript on Node 22, Fastify 5, Vitest, SQLite (see the constitution and ADR-0003).

## Commands
- Install: `npm ci`
- Test: `npm test` (single file: `npx vitest run tests/health.test.ts`)
- Lint and types: `npm run lint` (Prettier check + `tsc --noEmit`)
- Run locally: `npm run dev`, then `curl localhost:3000/health`

Code lives in `src/` (`app.ts` builds the Fastify app, `server.ts` starts it); tests in `tests/`.
If you change these commands, also update `.claude/hooks/project-commands.sh`.

## How we work (spec-driven)
1. No code without a spec. New feature: `/speckit-specify`, then `/speckit-clarify`.
2. The spec PR is reviewed and merged before `/speckit-plan`.
3. The plan (with `/speckit-tasks` and `/speckit-analyze`) is reviewed before `/speckit-implement`.
4. Implement task by task, tests first. Tick tasks in `tasks.md` as you go.
5. If behaviour changes, update `spec.md` in the same PR. Run `/speckit-converge` before closing a feature.
6. A decision that is costly to reverse gets an ADR in `docs/adr/` (use the `new-adr` skill).
7. Size the process to the change: see "Process sizing" in the constitution.

## Where things live
- Principles: `.specify/memory/constitution.md`
- Feature specs, plans, tasks: `specs/NNN-name/`
- Product vision and glossary: `docs/product/`
- Architecture overview: `docs/architecture/overview.md`
- Decisions: `docs/adr/` (template: `0000-template.md`)

## Conventions
- Conventional Commits: `feat:`, `fix:`, `docs:`, `test:`, `refactor:`, `chore:`.
- PR titles for artifacts: `spec(NNN): ...`, `plan(NNN): ...`, `adr(NNNN): ...`.
- One feature branch per spec: `NNN-short-name` (created by `/speckit-specify`).
- Small PRs: one task group per PR where possible. Label agent-authored PRs `agent-authored`.

## Never
- Never edit an ADR whose status is accepted; write a superseding one.
- Never change `.specify/memory/constitution.md` without an ADR.
- Never commit secrets or `.env` files (use `.env.example`).
- Never skip, disable or delete a test to get CI green.
