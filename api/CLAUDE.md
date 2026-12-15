# API: guide for Claude

Python and TypeScript; the proposed stack and phases are in `PLAN.md`, still to be confirmed (see `README.md`). Not scaffolded yet: do not pick frameworks or scaffold until the decision is written in `README.md`.

## Rules (any stack)

1. Read `.claude/skills/api-content/SKILL.md` before modelling or serving content, and `.claude/skills/catholic-texts/SKILL.md` before loading any text.
2. Texts are stored verbatim with their source (edition, translator, year, where the transcription came from). Never generate, paraphrase or "clean up" a text.
3. Schema changes go through migrations, never by hand on a live database. Read each migration before committing.
4. The apps' API is read-only and versioned (`/v1`). A breaking change is a new version; both apps are updated before the old one is removed.
5. Secrets never in the repo: read them from the environment.
6. No emoji anywhere.
