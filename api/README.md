# Catholic Library API

The hosted API both apps read their content from. Not scaffolded yet.

## Stack

Python and TypeScript (Abraham, 15 December 2026). The exact frameworks, database and host are **to be decided**: the choice is being researched and will be written here when it is made. Do not scaffold until then.

## What it must do (any stack)

- **Serve** read-only JSON to the apps, versioned under `/v1` (the contract is in `.claude/skills/api-content/SKILL.md`), and give an admin a way to load and correct texts.
- **Hold the content:** works (a book of Scripture, a catechism, a council's decrees, an encyclical, a saint's life, a classic) divided into sections (chapter, article, canon) and passages (verse, paragraph), each with its English and, where it exists, Latin, and its source edition. Prayers as line-paired English and Latin. The calendar for both rites, computed from Easter where a feast moves.
- **Work offline in the apps:** serve whole works as downloadable bundles so Scripture opens without a connection.
- **Load Scripture first:** Douay-Rheims and the Clementine Vulgate, verse by verse.
