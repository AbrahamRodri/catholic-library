---
name: api-content
description: The Catholic Library content model and API contract shared by api/, ios/ and android/. Use when modelling or loading content in the API, adding an endpoint, or making either app fetch, cache or show a work, passage, prayer or calendar day.
---

# Content and the API

The API (`api/`: a Hono Worker on Cloudflare with D1, plus a Python bulk import) holds every text. The apps never ship texts in code: they fetch from the API and cache what has been opened.

## The model

| Resource | What it is | Key fields |
|---|---|---|
| `Collection` | A shelf in the Library tab (I to VIII in `docs/screens.md`) | `slug`, `title`, `line`, `position` |
| `Work` | A book of Scripture, a catechism, a council's decrees, an encyclical, a saint's life, a classic | `slug`, `collection`, `title`, `latin_title`, `author`, `source` |
| `Section` | A chapter, article, canon or part of a work | `work`, `number`, `title`, `position` |
| `Passage` | A verse or paragraph | `section`, `number`, `english`, `latin` (nullable), `position` |
| `Prayer` | A prayer, line-paired | `slug`, `title`, `latin_title`, `lines: [{english, latin}]`, `topic`, `source` |
| `CalendarDay` | A day in one rite | `date`, `rite` (`traditional` or `modern`), `title`, `rank`, `vestment`, `readings: [passage refs]` |
| `Source` | Where a text came from | `edition`, `translator`, `year`, `url`, `licence` |

- `vestment` is one of `white, red, green, violet, rose, black`, matching `Vestment` (iOS) and the calendar dots.
- References are Douay-Rheims style: `{work: "john", section: 1, from: 1, to: 5}`, shown as "John 1:1-5".
- Moveable feasts are computed from Easter for each rite, not stored per year by hand.

## The contract (`/v1`, read-only, JSON)

- `GET /v1/collections`, `GET /v1/collections/:slug/works`
- `GET /v1/works/:slug` (with sections), `GET /v1/works/:slug/sections/:number` (with passages)
- `GET /v1/works/:slug/sections/:number` also returns `section_count`, `previous` and `next` for the reader's foot
- `GET /v1/health`: status and `content_version`
- Offline: deferred. The app caches what it opened; a downloadable pack (`GET /v1/packs`) comes later. `/v1/works/:slug/bundle` is dropped.
- `GET /v1/prayers`, `GET /v1/prayers/:slug`
- `GET /v1/calendar/:rite/:yyyy-mm` and `GET /v1/today?rite=traditional&tz=America/Chicago`
- `GET /v1/search?q=&limit=&offset=` across passages, with a `reference` like "John 1:1" and `next_offset`

Field names are snake_case in JSON. A breaking change is `/v2`; both apps move before `/v1` goes.

## In the apps

- One API client per app (`ios/` a Swift package target or app module; `android/` a `:data` module), with the cache beside it. Screens read from the cache and refresh behind it, so a reader opens instantly and works offline.
- Show the source on a work's About page, never under the text.
- If the API is unreachable and nothing is cached, say so plainly ("This book needs a connection the first time"), with no error codes.
