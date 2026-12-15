# Catholic Library API

The hosted API both apps read their content from. Not scaffolded yet.

## Plan

- **Stack:** Elixir, Phoenix and Ash on Postgres, the same as Lumen Viae (`AbrahamRodri/lumenviae`), so the two projects share habits, deploys and tooling. Read Lumen Viae's `docs/ARCHITECTURE.md` and `docs/USAGE_RULES.md` before scaffolding.
- **API:** read-only JSON for the apps (AshJsonApi, versioned under `/v1`), plus an admin for loading and correcting texts.
- **Content** (see `.claude/skills/api-content/SKILL.md`): works (a book of Scripture, a catechism, a council's decrees, an encyclical, a saint's life, a classic) divided into sections (chapter, article, canon) and passages (verse, paragraph), each with its English and, where it exists, Latin, and its source edition. Prayers as line-paired English and Latin. The calendar for both rites, computed from Easter where a feast moves.
- **Offline:** the apps cache what they have opened; the API serves whole works as downloadable bundles so Scripture works without a connection.

## First steps

1. `mix phx.new api --no-html --no-assets --binary-id` here, then add Ash, AshPostgres, AshJsonApi.
2. Model `Work`, `Section`, `Passage`, `Prayer`, `CalendarDay` as Ash resources.
3. Load Scripture first: Douay-Rheims and the Clementine Vulgate, verse by verse.
