# Implementation Plan: Share an article

**Branch**: `001-share-article` | **Date**: 2026-11-27 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-share-article/spec.md`

## Summary

Members share article links (link, title, optional note) and list what the team shared, newest first;
duplicate links are rejected with the existing article. Two HTTP endpoints (`POST /articles`,
`GET /articles`) on the existing Fastify app, an `articles` table in SQLite with a unique normalised URL
for atomic duplicate detection, and member identification by personal keys from a team file (ADR-0004).

## Technical Context

**Language/Version**: TypeScript 5 (strict) on Node.js 22, ES modules

**Primary Dependencies**: Fastify 5 (routes with JSON schemas); no new runtime dependency (`node:sqlite`,
`node:crypto`, `URL`, `Intl.Segmenter` are built in)

**Storage**: SQLite file via `node:sqlite` (path in `DB_FILE`; `:memory:` in tests), behind a repository
module (research R1, R2)

**Testing**: Vitest; HTTP scenarios via `app.inject`; unit tests for URL normalisation and validation

**Target Platform**: Linux container or developer machine (Node 22)

**Project Type**: web service (JSON API)

**Performance Goals**: list of 500 articles returned in under 1 second (SC-004)

**Constraints**: no secrets in the repository; team file and database paths from environment variables

**Scale/Scope**: one team, up to roughly 500 articles, 2 endpoints

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Check | Result |
| --- | --- | --- |
| I. Spec before code | Spec 001 merged (PR #3); its two clarifications are recorded and reviewed in this PR, which changes no code | Pass |
| II. Specs stay alive | No behaviour beyond the spec; deviations will update spec.md | Pass |
| III. Test-first | Every acceptance scenario maps to a test task written before its implementation (tasks.md) | Pass |
| IV. Decisions recorded | Member identity: ADR-0004 (proposed; must be accepted in this PR before implementation); SQLite driver in research R1 | Pass once ADR-0004 is accepted |
| V. Simplicity | One table, one repository module, no ORM, no new runtime dependency | Pass |
| Tech constraints | Fastify routes with JSON schemas; SQLite behind a repository layer; Vitest with inject | Pass |

Post-design re-check (after data-model and contracts): still passes; no complexity to justify.

## Project Structure

### Documentation (this feature)

```text
specs/001-share-article/
├── spec.md
├── plan.md              # this file
├── research.md          # R1-R6 decisions
├── data-model.md        # Member (team file) and Article (table)
├── quickstart.md        # manual and automated validation
├── contracts/
│   └── openapi.yaml     # POST/GET /articles
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks output
```

### Source Code (repository root)

```text
src/
├── app.ts                     # buildApp({ db, team }) registers routes (existing, extended)
├── server.ts                  # reads TEAM_FILE and DB_FILE (existing, extended)
├── config/team.ts             # load and validate the team file; identifyMember(authorization header)
├── articles/
│   ├── normalize-url.ts       # FR-002, FR-006 (research R3)
│   ├── validate.ts            # FR-003: trimming, grapheme lengths, every failing field
│   ├── repository.ts          # node:sqlite: migrate, insert (unique), list ordered
│   └── routes.ts              # POST/GET /articles; body schema checks only `type: object`, validate.ts does the rest (R6)
config/
└── team.example.json          # example team file with a hashed demo key (no real secrets)
tests/
├── health.test.ts             # existing
├── helpers.ts                 # app with in-memory db and demo team, authHeader()
├── unit/team.test.ts
├── unit/repository.test.ts
├── auth.test.ts               # 401 for /articles, /health open
├── unit/normalize-url.test.ts
├── unit/validate.test.ts
├── articles.share.test.ts     # Story 1 and Story 3 scenarios
├── articles.list.test.ts      # Story 2 scenarios, incl. restart with a file database
└── articles.scale.test.ts     # SC-003 and SC-004 with 500 articles
```

**Structure Decision**: single project; feature code grouped in `src/articles/`, cross-cutting identity in
`src/config/team.ts`. Tests: pure functions as unit tests, every acceptance scenario as an `inject` test
named after its spec reference (for example `Story 1 / scenario 3`).

## Complexity Tracking

No violations to justify.
