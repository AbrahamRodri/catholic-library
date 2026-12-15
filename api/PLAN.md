# API plan

Status: confirmed, 15 December 2026 (Abraham: "start building"). Tracked in Linear: project "Catholic Library API", team Catholic-Library.

## The one goal

Abraham, 15 December 2026: "we need to get the API in a state to where we can easily grab content, and it needs to be hosted somewhere, and with an MCP be able to upload that, and then have the bare bones app where there's simple access to the Bible and to read it nicely ... For books, other books too."

So, in order:

1. **Hosted.** The API runs on the internet and serves the Bible.
2. **Easy to load.** Content goes in through an MCP server, so Claude can upload a book, fix a passage or add a new work from a chat.
3. **Bible reader.** The bare-bones app (three tabs: Library, Search, Saved; one reader) reads the Bible from the API. App work is tracked with the app.
4. **Other books.** Then catechisms, classics and prayers, loaded through the same MCP.

## Shape

```
api/
  ingest/   Python: bulk import of big sources (the whole Bible), writes into the database
  worker/   TypeScript: the /v1 read API and the /mcp upload server, one Worker
  data/     source lists and expected verse counts (small, committed)
```

1. **Database.** Cloudflare D1 (SQLite) holds every text. It is the one source of truth.
2. **Read API.** A Hono app on Cloudflare Workers answers the `/v1` routes for the apps. Read-only.
3. **MCP server.** The same Worker serves `/mcp`, a remote MCP server Claude can connect to. Its tools write to D1 (below). Only Abraham can sign in.
4. **Bulk import (Python).** For a large source like the Douay-Rheims USFM, a Python script parses and checks it and writes it to D1 in one go. Small works go through the MCP.
5. **Offline (later).** The bare-bones app reads online and caches what it opened. A downloadable SQLite pack in R2 comes after the reader works.

No user accounts and no sync. Saved passages live on the device.

## MCP tools (first set)

| Tool | Does |
|---|---|
| `list_collections`, `list_works`, `read_section` | See what is loaded |
| `create_work` | Add a work with its source (edition, translator, year, URL, licence) |
| `upload_sections` | Add or replace a work's sections and passages, verbatim, checked before saving |
| `update_passage` | Fix one passage, with a note on why and against which printed edition |
| `publish_work` / `unpublish_work` | Show or hide a work in the apps |

Every write is checked (no empty passages, a source on every work, numbering in order) and recorded with who and when, so a mistake can be undone. A work stays hidden until published.

Sign-in: OAuth on the Worker (Cloudflare's workers-oauth-provider) with GitHub login, allowing only `AbrahamRodri`. That lets claude.ai and Claude Code both connect.

## Tools

| Part | Pick | Why |
|---|---|---|
| Bulk import | Python 3.12, uv, a small USFM reader (no dependencies), stdlib sqlite3 in tests | eBible's USFM is regular; fewer moving parts |
| API and MCP | TypeScript, Hono, @hono/zod-openapi, the MCP TypeScript SDK on Workers | One small Worker for both |
| Database | Cloudflare D1 | SQLite; free tier covers this |
| Files (later) | Cloudflare R2 | Offline packs, no egress fees |
| Host | Cloudflare Workers (account under his Cloudflare login) | No server to run |
| CI | GitHub Actions: lint and test both parts; deploy the Worker from main | |

## Sources, in order

1. Douay-Rheims (Challoner, 1899) from eBible.org `engDRA` USFM. Bulk import.
2. Baltimore Catechism and Imitation of Christ from Project Gutenberg via Gutendex. Through the MCP.
3. Prayers, line-paired English and Latin. Through the MCP.
4. Clementine Vulgate (Latin beside the English). Source and licence to be checked.
5. Calendar: Liturgical Calendar API (1969 rite) first; 1962 rite later.

Later, only with permission or a clean source: CCEL (Fathers), Haydock, Trent. Never New Advent or machine-translated Migne texts (see `catholic-texts` skill).

## Milestones

| # | Milestone | Done when |
|---|---|---|
| 0 | Decide and scaffold | Stack confirmed; `ingest/` and `worker/` build and test in CI; Worker answers `/v1/health` on workers.dev |
| 1 | Bible hosted | All 73 books of the Douay-Rheims in D1, checked; browse and search routes live on workers.dev with an OpenAPI page |
| 2 | MCP upload | Claude connects to `/mcp`, signs in as Abraham, and can add a work, upload its text, fix a passage and publish it |
| 3 | Bible reader works | One app reads and searches the Bible from the hosted API (app work tracked with the app) |
| 4 | Other books | Baltimore Catechism, Imitation of Christ and first prayers loaded through the MCP |
| 5 | Offline pack | SQLite pack in R2; `/v1/packs` lists it; the app reads with no connection |
| 6 | Calendar | `/v1/calendar` and `/v1/today`, modern rite then traditional |
| 7 | Ask a question (distant, not being built) | A person asks a theological question in the app and gets a short answer that cites the passages it rests on, each opening the reader at that place |

## Later: ask a question (milestone 7)

Abraham, 15 December 2026: "added to the plan, but it's distant. We're not building for that yet." Nothing below is built until he says so, and it must not change the work above.

- **Find.** When a work is uploaded or changed, each section (or a run of passages) is embedded into Cloudflare Vectorize, keyed by its D1 work, section and passage ids. D1 stays the one source of truth; Vectorize only points back into it.
- **Ask.** `POST /v1/ask` on the same Worker takes a question, finds the closest passages, and has Claude answer using only those passages.
- **Cite.** The answer returns citations (`{work, section, from, to}`, shown as "John 1:1-5"). The app shows each as a link that opens the reader at that place.
- **Open points for then:** the cost of model calls per question (likely behind the tip jar or a subscription); limits per device; how answers stay faithful to the texts and say "the library does not say" when nothing fits; the house voice rule against mentioning AI in the app's copy needs Abraham's call for this feature.

## Contract changes to agree

- **Add `GET /v1/health`** for checks.
- **Add `GET /v1/packs`** in milestone 5, for the offline download.
- **Defer `GET /v1/works/:slug/bundle`**: the app caches what it opened, and the pack replaces it later.

## Open questions

1. Confirm the tools above, or change them.
2. Confirm the contract changes.
3. Which Clementine Vulgate edition and file to load.
