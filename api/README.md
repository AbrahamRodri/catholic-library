# Catholic Library API

The hosted API both apps read their content from. Not scaffolded yet.

## Stack

Confirmed by Abraham on 15 December 2026 ("start building"): one TypeScript Worker on Cloudflare (Hono, @hono/zod-openapi) serves the read API at `/v1` and, next, an MCP server at `/mcp` for uploading content, both on D1. A Python script (`ingest/`) bulk-imports big sources such as the Bible. R2 holds an offline pack later. Plan and milestones: [PLAN.md](PLAN.md).

## What it must do (any stack)

- **Serve** read-only JSON to the apps, versioned under `/v1` (the contract is in `.claude/skills/api-content/SKILL.md`), and let Claude load and correct texts through the MCP server.
- **Hold the content:** works (a book of Scripture, a catechism, a council's decrees, an encyclical, a saint's life, a classic) divided into sections (chapter, article, canon) and passages (verse, paragraph), each with its English and, where it exists, Latin, and its source edition. Prayers as line-paired English and Latin. The calendar for both rites, computed from Easter where a feast moves.
- **Work offline in the apps:** serve whole works as downloadable bundles so Scripture opens without a connection.
- **Load Scripture first:** Douay-Rheims and the Clementine Vulgate, verse by verse.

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
