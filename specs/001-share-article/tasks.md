# Tasks: Share an article

**Input**: Design documents from `/specs/001-share-article/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/openapi.yaml, quickstart.md

**Tests**: Required. The constitution (Principle III) makes tests mandatory and test-first: write each test
task, see it fail, then implement. Test names start with the spec reference, e.g. `Story 1 / scenario 3`.

**Format**: `- [ ] [ID] [P?] [Story] Description`. [P] = can run in parallel (different files, no unfinished
dependency). [US1]-[US3] map to the user stories in spec.md.

## Phase 1: Setup

- [ ] T001 Add `config/team.example.json` with one demo member (`demo`, "Demo Member", SHA-256 of `demo-key`) and document `TEAM_FILE` and `DB_FILE` in `.env.example`
- [ ] T002 [P] Add a shared test helper `tests/helpers.ts` that builds the app with an in-memory database and a demo team, and returns an `authHeader(key)` function

## Phase 2: Foundational (blocks all stories)

- [ ] T003 [P] Write failing unit tests for the team loader in `tests/unit/team.test.ts`: valid file loads; missing fields, duplicate ids or a non-hex `keySha256` fail with a clear error; `identifyMember` returns the member for a valid bearer key and `null` for missing, malformed or unknown keys
- [ ] T004 [P] Write failing unit tests for the repository in `tests/unit/repository.test.ts` (in-memory database): insert returns the created article; inserting a second article with the same normalised URL returns `{ duplicate }` with the first article and leaves one row (covers the race for Story 3 scenario 3, since the unique constraint decides); `list()` orders by `shared_at` then `id`, newest first
- [ ] T005 [P] Write a failing HTTP test in `tests/auth.test.ts`: `GET /articles` and `POST /articles` without a key or with an unknown key reply 401 with `error: "unauthorized"` and a `message`; `/health` still replies 200 without a key
- [ ] T006 Implement `loadTeam(path)` and `identifyMember(authorizationHeader, team)` in `src/config/team.ts` per ADR-0004 and data-model.md `Member.id`, `Member.name`, `Member.keySha256`; compare hashes with `crypto.timingSafeEqual`
- [ ] T007 Implement `src/articles/repository.ts`: `openDb(file)` running the `articles` migration with data-model.md `Article.id`, `Article.url`, `Article.normalized_url` (UNIQUE), `Article.title`, `Article.note`, `Article.shared_by`, `Article.shared_at`; `insert()` returning `{ created }` or `{ duplicate: existingArticle }` by catching the unique-constraint error (research R2); `list()` ordered `shared_at DESC, id DESC`
- [ ] T008 Extend `buildApp({ db, team })` in `src/app.ts` with an `onRequest` hook for `/articles` routes that calls `identifyMember` and replies 401 `{ error: "unauthorized", message: "A valid member key is required" }` when it returns `null`; keep `/health` open
- [ ] T009 Extend `src/server.ts` to read `TEAM_FILE` (required, exit with a clear message if missing) and `DB_FILE` (default `./readlist.db`)

**Checkpoint**: T003-T005 pass.

## Phase 3: User Story 1 - Share an article link (P1) MVP

**Goal**: a member shares a link with title and optional note; it is saved with sharer and time.
**Independent test**: `POST /articles` returns 201 with the saved article; invalid input returns 400 listing every failing field.

- [ ] T010 [P] [US1] Write failing unit tests for URL handling in `tests/unit/normalize-url.test.ts`: accepts absolute http/https, rejects `hello` and `ftp://x` (FR-002); normalisation rules from FR-006 (case of scheme and host, default ports, a single trailing slash, fragment, path and query case kept, `www.` kept)
- [ ] T011 [P] [US1] Write failing unit tests for validation in `tests/unit/validate.test.ts`: trimming; blank title is missing; blank note becomes null; limits measured in grapheme clusters (an emoji counts as one); wrong types and unknown fields rejected by name (FR-002a); every failing field reported together (FR-003)
- [ ] T012 [P] [US1] Write failing HTTP tests in `tests/articles.share.test.ts` for Story 1 scenarios 1 to 7; scenario 7 covers sharing and listing, each without a key and with an unknown key: 401, nothing saved, no articles shown
- [ ] T013 [US1] Implement `normalizeUrl()` and `isHttpUrl()` in `src/articles/normalize-url.ts` per research R3, producing data-model.md `Article.normalized_url`
- [ ] T014 [US1] Implement `validateNewArticle()` in `src/articles/validate.ts` per research R4 and R6, enforcing data-model.md `Article.url`, `Article.title` and `Article.note`, plus FR-002a, returning every failing field
- [ ] T015 [US1] Implement `POST /articles` in `src/articles/routes.ts` with a body schema of `type: object` only (research R6): validate, set data-model.md `Article.shared_by` from the identified member and `Article.shared_at` to the current UTC time, insert, reply 201 with the `Article` shape from `contracts/openapi.yaml` (`sharedBy.name` = "Former member" if the id is no longer in the team file); map validation failures to 400; register the routes in `src/app.ts`

**Checkpoint**: T010-T012 pass; quickstart rows Story 1 / 1, 3, 7 work manually.

## Phase 4: User Story 2 - See what the team has shared (P2)

**Goal**: members list all shared articles, newest first.
**Independent test**: with three shared articles, `GET /articles` returns them newest first with all fields.

- [ ] T016 [P] [US2] Write failing HTTP tests in `tests/articles.list.test.ts` for Story 2 scenarios 1 to 4 (scenario 1 also proves SC-002: an article shared by one member is listed for another); scenario 3 builds the app twice on the same temporary database file to simulate a restart; scenario 4 inserts two articles with the same `shared_at`
- [ ] T017 [US2] Implement `GET /articles` in `src/articles/routes.ts` returning `{ articles: Article[] }` from `repository.list()`, with the response schema from `contracts/openapi.yaml`

**Checkpoint**: T016 passes; quickstart rows Story 2 / 1 and 3 work manually.

## Phase 5: User Story 3 - Avoid sharing the same article twice (P3)

**Goal**: sharing a link that matches an existing one is rejected and shows the existing article.
**Independent test**: share a link twice; the second share returns 409 with the first article, and the list holds one entry.

- [ ] T018 [P] [US3] Add failing HTTP tests to `tests/articles.share.test.ts` for Story 3 scenarios 1, 2 and 4, and scenario 3 via two `app.inject` calls with `Promise.all` (the true race is covered by T004)
- [ ] T019 [US3] Handle `{ duplicate }` from `repository.insert()` in `POST /articles` in `src/articles/routes.ts`: reply 409 `{ error: "duplicate", message, existing }` per research R6

**Checkpoint**: all tests pass; quickstart row Story 3 / 1-2 works manually.

## Phase 6: Polish and cross-cutting

- [ ] T020 [P] Add `tests/articles.scale.test.ts`: insert 500 distinct articles plus 50 re-shares of existing links; assert the list holds exactly 500 entries with no repeated link (SC-003) and that `GET /articles` completes in under 1 second (SC-004; budget from `PERF_BUDGET_MS`, default 1000, which CI may raise if runners are slow)
- [ ] T021 [P] Update `docs/architecture/overview.md` with the components (routes, repository, team file) and links to ADR-0003 and ADR-0004; update the `npm run dev` line in `AGENTS.md` with `TEAM_FILE`/`DB_FILE` (test and format commands are unchanged, so `.claude/hooks/project-commands.sh` stays as is)
- [ ] T022 Run `quickstart.md` manually, then `/speckit-converge` to confirm spec, plan and code agree

## Dependencies and order

- Setup (T001-T002) → Foundational (T003-T009) → US1 (T010-T015) → US2 (T016-T017) and US3 (T018-T019) → Polish (T020-T022).
- US2 needs data to list but not US1's code paths beyond the repository; in practice do US1 first (it creates the data).
- US3 depends on US1's `POST /articles` route.
- Within each story: tests first and failing, then implementation in the order listed.

## Parallel opportunities

- Foundational: tests T003, T004 and T005 together; then T006 and T007 together; T008 and T009 last.
- US1: T010, T011 and T012 together; then T013 and T014 together; T015 last.
- After US1: US2 (T016-T017) and US3 (T018-T019) can proceed in parallel by different people or subagents.

## Implementation strategy

1. MVP = Phases 1-3 (share an article). Open a PR after Phase 3: `feat(001): share an article (T001-T015)`.
2. Second PR: Phases 4-5 (`feat(001): list and duplicate detection (T016-T019)`).
3. Third PR: Phase 6 polish and `/speckit-converge`.
