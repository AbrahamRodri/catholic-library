# API plan

Status: proposed, 15 December 2026. Abraham chose Python and TypeScript; the exact tools below come from the stack research and still need his yes (first task in Linear). Tracked in Linear: project "Catholic Library API", team Catholic-Library.

## Goal

Bare bones first. The apps' first version has three tabs (Library, Search, Saved) and one reader. The API's first version serves exactly that: shelves, books, chapters, verses, and search, for Scripture only. Prayers, the calendar and other texts come after it works end to end.

## Shape

```
api/
  ingest/   Python: fetch sources, parse, check, build content.sqlite
  worker/   TypeScript: the /v1 API on Cloudflare Workers
  data/     corrections and source lists (small, committed); built files are not committed
```

1. **Ingest (Python).** One command fetches each source, parses it, checks it (verse counts per chapter, no empty passages, every work has a source) and writes one SQLite file: `content.sqlite`, with the content model from `.claude/skills/api-content/SKILL.md` and an FTS5 index over titles and passages. The file carries a content version (date plus a counter).
2. **Load.** The same file is loaded into D1 (the API's database) and uploaded to R2 (file storage) as the offline pack.
3. **Serve (TypeScript).** A Hono app on Workers reads D1 and answers the `/v1` routes. It never writes.
4. **Offline.** The apps download the pack from R2 and read it locally (GRDB on iOS, Room on Android), so reading and search work with no connection.

No accounts, no sync, no admin screen. Saved passages live on the device. A wrong text is fixed by a correction in `api/data/`, then a rebuild.

## Tools (proposed)

| Part | Pick | Why |
|---|---|---|
| Ingest | Python 3.12, uv, usfm-grammar (USFM), lxml (HTML/XML), Pydantic (checks), stdlib sqlite3 | eBible ships USFM; one file out is easy to test and ship |
| API | TypeScript, Hono, @hono/zod-openapi | Small, fast on Workers, writes the OpenAPI spec from the route types |
| Database | Cloudflare D1 | SQLite, same schema as the pack; free tier covers this |
| Files | Cloudflare R2 | No egress fees for pack downloads |
| Host | Cloudflare Workers (account under his Cloudflare login) | No server to run |
| CI | GitHub Actions: lint and test both parts; build the pack on demand | |

## Sources, in order

1. Douay-Rheims (Challoner, 1899) from eBible.org `engDRA` USFM. Phase 1.
2. Clementine Vulgate (Latin beside the English). Source to be chosen and its licence checked. Phase 4.
3. Baltimore Catechism and spiritual classics (Imitation of Christ) from Project Gutenberg via Gutendex. Phase 4.
4. Prayers, line-paired English and Latin. Phase 4.
5. Calendar: Liturgical Calendar API (1969 rite) first; 1962 rite later. Phase 5.

Later, only with permission or a clean source: CCEL (Fathers), Haydock, Trent. Never New Advent or machine-translated Migne texts (see `catholic-texts` skill).

## Phases

| # | Milestone | Done when |
|---|---|---|
| 0 | Decide and scaffold | Stack confirmed; `ingest/` and `worker/` build and test in CI; Worker answers `/v1/health` on workers.dev |
| 1 | Scripture in the database | `content.sqlite` holds all 73 books of the Douay-Rheims, checked, with sources and search index |
| 2 | Read API live | Collections, works, sections, passages and search answer from D1 on workers.dev, with an OpenAPI page |
| 3 | Offline pack | Pack in R2 with version and checksum; `/v1/packs` lists it; one app can download and read it |
| 4 | More texts | Vulgate beside the English, Baltimore Catechism, Imitation of Christ, first prayers |
| 5 | Calendar | `/v1/calendar` and `/v1/today` for the modern rite, then the traditional |

Phases 0 to 3 are the bare bones. 4 and 5 wait until an app reads Scripture end to end.

## Contract changes to agree

- **Add `GET /v1/packs`**: a list of packs (`slug`, `version`, `bytes`, `sha256`, `url`). The apps use it to download and update the offline file.
- **Drop or defer `GET /v1/works/:slug/bundle`**: the pack replaces per-work bundles. Proposed: defer, and remove from the contract if no app needs it.
- **Add `GET /v1/health`** for checks (not used by the apps).

## Open questions

1. Confirm the tools above, or change them.
2. Confirm the contract changes.
3. One pack for all content, or one per collection? Proposed: one pack until it passes about 50 MB.
4. Which Clementine Vulgate edition and file to load.
