# Catholic Library API

The hosted API both apps read their content from. Not scaffolded yet.

## Stack

Confirmed by Abraham on 15 December 2026 ("start building"): one TypeScript Worker on Cloudflare (Hono, @hono/zod-openapi) serves the read API at `/v1` and, next, an MCP server at `/mcp` for uploading content, both on D1. A Python script (`ingest/`) bulk-imports big sources such as the Bible. R2 holds an offline pack later. Plan and milestones: [PLAN.md](PLAN.md).

## What it must do (any stack)

- **Serve** read-only JSON to the apps, versioned under `/v1` (the contract is in `.claude/skills/api-content/SKILL.md`), and let Claude load and correct texts through the MCP server.
- **Hold the content:** works (a book of Scripture, a catechism, a council's decrees, an encyclical, a saint's life, a classic) divided into sections (chapter, article, canon) and passages (verse, paragraph), each with its English and, where it exists, Latin, and its source edition. Prayers as line-paired English and Latin. The calendar for both rites, computed from Easter where a feast moves.
- **Work offline in the apps:** serve whole works as downloadable bundles so Scripture opens without a connection.
- **Load Scripture first:** Douay-Rheims and the Clementine Vulgate, verse by verse.

Setting up on your own machine: [docs/api-playbook.md](../docs/api-playbook.md).

## Layout

| Folder | What |
|---|---|
| `worker/` | The Worker: `src/` routes, `migrations/` D1 schema, `test/` (Vitest in the Workers runtime) |
| `ingest/` | Python bulk import (uv): USFM parser, checks, SQL writer |

## Run it

```sh
# Worker
cd api/worker
npm ci
npm test                   # runs in the Workers runtime against a local D1
npm run migrate:local && npx wrangler dev

# Bible import
cd api/ingest
uv sync
uv run pytest
uv run ingest bible --download --out build/bible.sql
cd ../worker && npx wrangler d1 execute catholic-library --local --file ../ingest/build/bible.sql
```

## Deploy (first time)

```sh
cd api/worker
npx wrangler d1 create catholic-library   # put the database_id in wrangler.jsonc
npm run migrate:remote
npx wrangler d1 execute catholic-library --remote --file ../ingest/build/bible.sql
npm run deploy
```

## Routes (`/v1`)

`/health`, `/collections`, `/collections/:slug/works`, `/works/:slug`, `/works/:slug/sections/:number`, `/search?q=&limit=&offset=`, `/openapi.json`. Only published works are served.

## MCP server (`/mcp`)

Claude adds and corrects texts through the MCP server on the same Worker. Tools: `list_collections`, `list_works`, `read_section`, `list_changes`, `create_work`, `upload_sections`, `update_passage`, `publish_work`, `unpublish_work`. Every write is checked and recorded in `change_log` with the signed-in GitHub login. New works stay hidden until published.

Sign-in is OAuth on the Worker (`@cloudflare/workers-oauth-provider`) with GitHub as the identity step. Only logins in `ALLOWED_GITHUB_LOGINS` (wrangler.jsonc) get a token.

One-time setup:

1. Create a GitHub OAuth App (github.com, Settings, Developer settings, OAuth Apps). Homepage `https://catholic-library-api.rodriguez-abraham63.workers.dev`, callback `https://catholic-library-api.rodriguez-abraham63.workers.dev/callback`.
2. `npx wrangler kv namespace create OAUTH_KV` and put its id in wrangler.jsonc.
3. Put the app's client ID in `GITHUB_CLIENT_ID` in wrangler.jsonc (done: the "Catholic Library" app), and run `npx wrangler secret put GITHUB_CLIENT_SECRET`.
4. `npm run deploy`, then add `https://catholic-library-api.rodriguez-abraham63.workers.dev/mcp` as a custom connector in Claude.
