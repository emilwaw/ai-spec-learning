---
status: proposed
date: 2026-11-27
deciders: EM
---
# ADR-0003: Use TypeScript, Fastify, Vitest and SQLite for the example project

## Context and problem statement
The repository needs a concrete stack so agents and hooks can build, test and format code. The product
("Readlist", see docs/product/vision.md) is an example chosen to practise spec-driven development, so the
stack should be small, fast to set up and well known to coding agents.

## Decision drivers
- Fast feedback: tests in well under a second, no external services to run locally.
- Strong typing so agents get compiler feedback.
- Mainstream tools that coding agents know well.

## Considered options
1. TypeScript on Node 22 + Fastify + Vitest + SQLite
2. Python + FastAPI + pytest + SQLite
3. TypeScript + Express + Jest + Postgres

## Decision outcome
Chosen: option 1. Fastify gives JSON-schema validation per route and `inject()` for HTTP tests without
opening ports; Vitest is fast with native ES modules; SQLite needs no server. Option 2 is equally valid if
the team prefers Python. Option 3 adds a database server and slower tests for no gain at this size.

### Consequences
- Good: `npm ci && npm test` is the whole setup; CI and the Stop hook run the same command.
- Bad: SQLite limits concurrent writes; a move to Postgres would need a new ADR (the repository layer keeps
  that change local).

## Confirmation
CI runs `npm run lint` and `npm test` on every PR. Revisit before the first real deployment.
