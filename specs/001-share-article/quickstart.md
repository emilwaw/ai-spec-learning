# Quickstart: validate "Share an article"

## Setup
1. `npm ci`
2. Create a team file outside the repo, e.g. `~/readlist-team.json`, based on `config/team.example.json`.
   Hash a key with: `printf 'my-secret' | shasum -a 256`
3. `TEAM_FILE=~/readlist-team.json DB_FILE=./readlist.db npm run dev`

## Scenarios (see contracts/openapi.yaml)
| Spec ref | Request | Expected |
| --- | --- | --- |
| Story 1 / 1 | `POST /articles` with key, `{"url":"https://example.com/post","title":"Post","note":"Good"}` | 201, article with `sharedBy` = you |
| Story 1 / 3 | `POST /articles` with `{}` | 400, `fields` lists `url` and `title` |
| Story 1 / 7 | any request without `Authorization` | 401 |
| Story 3 / 1-2 | share `https://Example.com/post/` again | 409, `existing` is the first article |
| Story 2 / 1 | `GET /articles` | 200, newest first |
| Story 2 / 3 | restart the server, `GET /articles` | same list |

Example: `curl -s -H "Authorization: Bearer my-secret" localhost:3000/articles`

## Automated
`npm test` runs every scenario above through `app.inject` with an in-memory database.
