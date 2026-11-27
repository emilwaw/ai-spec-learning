# Research: Share an article

## R1. SQLite driver
- **Decision**: Node's built-in `node:sqlite` (`DatabaseSync`).
- **Rationale**: no native build step or extra dependency; synchronous API is simple and fast enough for a
  single-process service; unique constraints give atomic duplicate detection.
- **Alternatives**: `better-sqlite3` (mature, but a native module to compile); an ORM such as Drizzle or
  Prisma (more setup than one table needs). Note: Node 22 prints an "experimental" warning for
  `node:sqlite`; accepted for an example project, revisit before production.

## R2. Atomic duplicate detection (Story 3, scenario 3)
- **Decision**: store a `normalized_url` column with a UNIQUE constraint; on insert, catch the constraint
  error and return the existing row.
- **Rationale**: the database guarantees one entry even for simultaneous shares; no check-then-insert race.
- **Alternatives**: check before insert inside a transaction (still needs the constraint to be safe).

## R3. URL normalisation (FR-006)
- **Decision**: parse with the WHATWG `URL` class, which already lower-cases scheme and host and drops
  default ports; then remove the fragment and a single trailing `/` from a non-root path. Keep path and query
  case; keep `www.`.
- **Rationale**: standard parser, matches FR-006 exactly, and rejects non-absolute input for FR-002.

## R4. Counting characters (FR-003)
- **Decision**: count grapheme clusters with `Intl.Segmenter` after trimming.
- **Rationale**: matches "user-visible characters, an emoji counts as one" from the spec's edge cases.

## R5. Member identity (FR-005)
- **Decision**: see ADR-0004: team file with hashed keys, `Authorization: Bearer <key>`.

## R6. Error format
- **Decision**: JSON errors `{ "error": "<code>", "message": "...", ... }` with codes `validation`
  (400, lists every failing field), `unauthorized` (401), `duplicate` (409, includes the existing article).
- **Rationale**: one shape for clients; 409 is the standard status for a conflicting create.
- **Body validation**: the Fastify route schema enforces only `type: object`; `validate.ts` checks required
  fields, types, unknown fields and limits, and reports every failing field. This keeps Fastify's default
  first-error-only response out of the way so FR-002a, FR-003 and Story 1 scenario 3 hold.
