# API: guide for Claude

Planned stack: Elixir, Phoenix, Ash, Postgres, as in Lumen Viae (`AbrahamRodri/lumenviae`). Not scaffolded yet; `README.md` here has the plan and first steps. Ask Abraham before choosing a different stack.

## Rules

1. Read `.claude/skills/api-content/SKILL.md` before modelling or serving content, and `.claude/skills/catholic-texts/SKILL.md` before loading any text.
2. Texts are stored verbatim with their source (edition, translator, year, where the transcription came from). Never generate, paraphrase or "clean up" a text.
3. Tables and columns come from `mix ash.codegen <name>`, never a hand-written migration. Read the generated migration before committing.
4. The apps' API is read-only and versioned (`/v1`). A breaking change is a new version; both apps are updated before the old one is removed.
5. Secrets never in the repo: read them from the environment.
6. No emoji anywhere.
