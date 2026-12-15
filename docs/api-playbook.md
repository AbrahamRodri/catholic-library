# API playbook: set up and run the API on your own machine

For a developer joining Catholic Library. It takes you from a fresh clone to a local API with the Bible loaded, a local MCP server you can sign in to, and (with access) a deploy. Read `api/CLAUDE.md` and `api/PLAN.md` first.

## What lives where

| Part | Folder | What it is |
|---|---|---|
| Worker | `api/worker/` | TypeScript, Hono on Cloudflare Workers. Serves `/v1` (the apps' read API) and `/mcp` (uploading texts), both on D1 |
| Bulk import | `api/ingest/` | Python (uv). Turns eBible.org's Douay-Rheims into SQL for D1 |
| Schema | `api/worker/migrations/` | D1 migrations. Never change a live database by hand |

Production: `https://catholic-library-api.rodriguez-abraham63.workers.dev` on Abraham's Cloudflare account.

## Access you need

| To do this | You need | Who grants it |
|---|---|---|
| Clone, run locally, run tests | Nothing (the repo is public) | |
| Push to `main` | Write access to `AbrahamRodri/catholic-library` | Abraham, as a GitHub collaborator |
| Sign in to the **production** MCP server | Your GitHub login in `ALLOWED_GITHUB_LOGINS` in `api/worker/wrangler.jsonc`, then a deploy | Abraham (or anyone who can deploy) |
| Deploy, run remote migrations, load data into production D1, set secrets | A member role on Abraham's Cloudflare account that can edit Workers, D1 and KV | Abraham, in the Cloudflare dashboard under Manage Account, Members |

Everything in sections 1 to 5 works with no access at all: local D1 and KV are simulated on your machine.

## 1. Tools

- Node 22 or newer, npm
- Python 3.12 or newer and [uv](https://docs.astral.sh/uv/)
- Git
- Optional: [Claude Code](https://claude.com/claude-code) to connect to the local MCP server

## 2. Clone and run the tests

```sh
git clone https://github.com/AbrahamRodri/catholic-library.git
cd catholic-library

cd api/worker
npm ci
npm test            # Vitest inside the Workers runtime, against a local D1
npm run typecheck

cd ../ingest
uv sync
uv run pytest
uv run ruff check .
```

CI runs the same commands on every push that touches `api/`.

## 3. Run the Worker locally with the Bible

```sh
cd api/worker
npm run migrate:local                       # creates the schema in a local D1 (.wrangler/, git-ignored)

cd ../ingest
uv run ingest bible --download --out build/bible.sql   # downloads engDRA_usfm.zip from eBible.org and checks all 73 books

cd ../worker
npx wrangler d1 execute catholic-library --local --file ../ingest/build/bible.sql
npx wrangler dev                            # http://localhost:8787
```

Try it:

```sh
curl localhost:8787/v1/health
curl localhost:8787/v1/collections
curl localhost:8787/v1/works/john/sections/1
curl "localhost:8787/v1/search?q=charity&limit=3"
curl localhost:8787/v1/openapi.json
```

The local database has no daily write limit. Production does (see section 7).

## 4. Sign in to the MCP server locally

The MCP server at `/mcp` only accepts people who sign in with GitHub and whose login is allowed. Locally you use your own GitHub OAuth App, so you never need Abraham's secret.

1. Create a GitHub OAuth App on your own account ([new OAuth App](https://github.com/settings/applications/new)):
   - Name: `Catholic Library (local)`
   - Homepage: `http://localhost:8787`
   - Callback: `http://localhost:8787/callback`
   - Then generate a client secret.
2. In `api/worker`, copy `.dev.vars.example` to `.dev.vars` and fill in your client ID, secret and GitHub login. `.dev.vars` is git-ignored; never commit it, and never put a secret in `wrangler.jsonc`.
3. Restart `npx wrangler dev`.
4. Connect Claude Code to it:
   ```sh
   claude mcp add --transport http catholic-library-local http://localhost:8787/mcp
   ```
   Run `/mcp` in Claude Code and sign in. A browser opens on a consent page, then GitHub.
   (claude.ai custom connectors cannot reach `localhost`; use Claude Code or the [MCP Inspector](https://github.com/modelcontextprotocol/inspector) for local testing.)

## 5. Use the MCP tools

| Tool | Does |
|---|---|
| `list_collections`, `list_works`, `read_section`, `list_changes` | Look before you write |
| `create_work` | A new work with its source (edition, URL, licence, year up to 1929). Hidden until published |
| `upload_sections` | Add or replace sections and passages, verbatim. Up to 50 sections and 2000 passages per call |
| `update_passage` | Correct one passage, with a note naming the printed edition you checked |
| `publish_work`, `unpublish_work` | Show or hide a work in `/v1` |

Every write is checked and recorded in `change_log` with your GitHub login and the text it replaced. Texts must be public domain and copied exactly from the source: read `.claude/skills/catholic-texts/SKILL.md` before loading anything.

## 6. Change the schema or the API

1. Add a new file in `api/worker/migrations/` (`0002_...sql`). Never edit an applied migration.
2. Update `.claude/skills/api-content/SKILL.md` if the `/v1` contract changes. A breaking change is `/v2`.
3. `npm test` and `npm run typecheck` in `api/worker`; `uv run pytest` in `api/ingest` if the schema affects the import.
4. Commit to `main` with an `api: ...` subject.

## 7. Deploy (needs Cloudflare access)

```sh
cd api/worker
npx wrangler login                 # with the account Abraham invited you to
npm run migrate:remote             # only if there is a new migration
npm run deploy
curl https://catholic-library-api.rodriguez-abraham63.workers.dev/v1/health
```

Production facts:

- D1 database `catholic-library`, KV namespace `OAUTH_KV`: their IDs are in `wrangler.jsonc`.
- Secret `GITHUB_CLIENT_SECRET` (the production "Catholic Library" OAuth App, owned by AbrahamRodri) is set with `wrangler secret put` and never stored in the repo. You do not need it for anything above.
- **Daily write limit.** Treat the account as on the Workers free plan (not yet confirmed; check the plan in the Cloudflare dashboard): 100,000 rows written to D1 per day, reset at 00:00 UTC. Each verse costs about three rows (the verse, its search index, the index tree). The full Bible is about 110,000 rows, so a full reload takes two days. Other sites share this account; going over the limit blocks every database on it until the reset. Check before any bulk load.
- To let a new person use the production MCP server, add their GitHub login to `ALLOWED_GITHUB_LOGINS` in `wrangler.jsonc` and deploy.

## Troubleshooting

| Problem | Fix |
|---|---|
| `npm ci` fails on peer dependencies | The repo's `.npmrc` sets `legacy-peer-deps`; run from `api/worker` |
| `/mcp` returns 401 | Expected without a token. Sign in through your MCP client |
| GitHub says the redirect URI is not valid | The OAuth App's callback must be exactly `http://localhost:8787/callback` locally |
| Sign-in ends with `access_denied` | Your GitHub login is not in `ALLOWED_GITHUB_LOGINS` (`.dev.vars` locally) |
| The import stops with "checks failed" | Do not change the checks or the text to pass. Report the source problem |
