# Data model: Share an article

## Member (from the team file, not stored in the database)

| Field | Type | Rules |
| --- | --- | --- |
| id | string | unique in the file, e.g. `ana` |
| name | string | display name, non-empty |
| keySha256 | hex string | SHA-256 of the member's secret key |

Team file (path in `TEAM_FILE`, example at `config/team.example.json`):
`{ "members": [ { "id": "ana", "name": "Ana", "keySha256": "<64 hex chars>" } ] }`

## Article (table `articles`)

| Column | Type | Rules (spec ref) |
| --- | --- | --- |
| id | integer, primary key, autoincrement | also the tie-break for equal `shared_at` (FR-008) |
| url | text, not null | trimmed, absolute http/https, max 2,000 characters (FR-002, FR-003) |
| normalized_url | text, not null, UNIQUE | per research R3 (FR-006) |
| title | text, not null | trimmed, 1 to 200 characters (FR-003) |
| note | text, null | trimmed, max 1,000 characters; blank becomes null (FR-003) |
| shared_by | text, not null | member id (FR-004) |
| shared_at | text, not null | ISO-8601 UTC timestamp set by the server (FR-004) |

List order: `ORDER BY shared_at DESC, id DESC` (FR-008).
No state transitions: articles are immutable in this feature (editing and deleting are out of scope).
