# Catholic Library: guide for Claude

Catholic Library is a Catholic library app for iPhone and Android, with a hosted API behind both: Scripture (Douay-Rheims and the Latin Vulgate), catechisms, Fathers and Doctors, councils, papal documents, saints' lives, spiritual classics, prayers in Latin and English, and the liturgical calendar. It wears the Lumen Viae look (borrowed from Abraham's Lumen Viae Rosary app); the app itself is a separate product.

iPieta is a reference for *which features* to have, nothing more. Never copy its name, branding, artwork, layouts or text.

## The monorepo

| Folder | Part | Its own guide |
|---|---|---|
| `ios/` | iPhone app (SwiftUI) and `Packages/LumenDesign` | `ios/CLAUDE.md` |
| `android/` | Android app (Compose) and the `:designsystem` module | `android/CLAUDE.md` |
| `api/` | The hosted API (Python and TypeScript; exact stack to be decided) | `api/CLAUDE.md` |
| `design/tokens.json` | The one source of colours, type, spacing, radii for both apps | `docs/design-tokens.md` |
| `docs/` | `design-tokens.md`, `screens.md` | |

Work in one part at a time and read that part's `CLAUDE.md` first. A change that crosses parts (a new field the API serves and both apps show) lands in one commit or in back-to-back commits, API first.

## Read before you change anything

| File | Read it when you |
|---|---|
| `docs/design-tokens.md` | Touch any colour, font, size, spacing, radius or motion |
| `docs/screens.md` | Build or change one of the five screens (same on both platforms) |
| `.claude/skills/new-screen/SKILL.md` | Add a screen, a sheet or a component, iOS or Android |
| `.claude/skills/lumen-design-system/SKILL.md` | Style anything, or review a UI change |
| `.claude/skills/catholic-texts/SKILL.md` | Add or edit Scripture, a prayer, a catechism, a calendar entry or any copy |
| `.claude/skills/api-content/SKILL.md` | Touch the API, the content model, or how an app fetches content |

## Rules for every part

1. **One look, two platforms.** `design/tokens.json` is the truth. iOS mirrors it in `ios/Packages/LumenDesign` (`Theme.swift`, `Typography.swift`, `LiturgicalColors.swift`); Android in `android/designsystem` (`Color.kt`, `Type.kt`). A token change touches the JSON and both platforms in one commit.
2. **The same screens on both.** `docs/screens.md` describes each screen once; both apps build it. Platform conventions (back gesture, system sheets) may differ; colours, type, copy and structure do not.
3. **No hex and no raw font outside the design system** on either platform.
4. **One filled gold act per screen.** Ruled ledgers, not filled cards. Touch targets 44pt / 48dp. Text 13 or more except the 10 Cinzel kicker. Dark only: three themes (Candlelit default, Marian Blue, Midnight).
5. **Texts are verbatim and public domain**, stored once in the API, never retyped in an app. Douay-Rheims numbering ("Psalm 33" is the Hebrew 34).
6. **No emoji** anywhere: code, copy, commits, PRs.

## Voice

Plain first, beautiful second. A title says what a thing is in everyday English; a Latin name stands small beside it ("Hail Mary" over "Ave Maria"). Done is **Prayed**, keeping is **Save**. No exclamation marks, no urgency, no streak shaming, no estimated reading times.

## Git

Commit straight to `main` while the project is new. Prefix the subject with the part when it is one part: `ios: ...`, `android: ...`, `api: ...`. Plain English, no emoji, ending with the Co-Authored-By line for Claude.
