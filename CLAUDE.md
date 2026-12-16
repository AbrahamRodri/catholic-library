# Catholic Library: guide for Claude

Catholic Library is a Catholic library app for iPhone and Android, with a hosted API behind both: Scripture (Douay-Rheims and the Latin Vulgate), catechisms, Fathers and Doctors, councils, papal documents, saints' lives, spiritual classics, prayers in Latin and English, and the liturgical calendar. It wears the Lumen Viae look (borrowed from Abraham's Lumen Viae Rosary app); the app itself is a separate product.

iPieta is a reference for *which features* to have, nothing more. Never copy its name, branding, artwork, layouts or text.

## The monorepo

| Folder | Part | Its own guide |
|---|---|---|
| `ios/` | iPhone app (SwiftUI) and `Packages/LumenDesign` | `ios/CLAUDE.md` |
| `android/` | Android app (Compose) and the `:designsystem` module | `android/CLAUDE.md` |
| `api/` | The hosted API (Hono Worker on Cloudflare with D1; Python bulk import) | `api/CLAUDE.md` |
| `design/tokens.json` | The one source of colours, type, spacing, radii for both apps | `docs/design-tokens.md` |
| `design/canvas/` | Source of the design canvas (bare bones, Saved options, fuller vision) and a link to the live one | `design/canvas/README.md` |
| `docs/` | `design-tokens.md`, `screens.md`, `api-playbook.md` (set up and run the API on your machine) | |

Work in one part at a time and read that part's `CLAUDE.md` first. A change that crosses parts (a new field the API serves and both apps show) lands in one commit or in back-to-back commits, API first.

## Specs live in Linear

Every spec is a Linear Document in team Catholic-Library, indexed at [Start here: Catholic Library](https://linear.app/abraham-rodriguez/document/start-here-catholic-library-f6e98bdf9312). When a spec in `docs/` or `api/PLAN.md` changes, update its Linear page too. Linear is on the free tier: one issue per important task; small items go as a checklist inside that issue, not as new issues.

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
6. **Build on the kits, in our look.** New controls start from SwiftUIX (iOS) or Compose Unstyled (Android). See "Component kits" below.
7. **No emoji** anywhere: code, copy, commits, PRs.

## Component kits

| Platform | Kit | Version | Licence | Comes through |
|---|---|---|---|---|
| iOS | [SwiftUIX](https://github.com/SwiftUIX/SwiftUIX) | 0.3.2 | MIT | `import LumenDesign` (re-exported) |
| Android | [Compose Unstyled](https://composeunstyled.com/docs) | 2.11.0 | MIT | `:designsystem` (`api` dependency) |

The kits give behaviour (focus, gestures, accessibility); the Lumen Viae tokens give the look. Never ship a kit component in its default look. Which to reach for, in order:

1. **Our own component**, if the design system has one: `PageHeader`, `LedgerRow`, the gold act and so on. Never rebuild one from a kit part.
2. **The plain platform piece** (a `ScrollView`, a `LazyColumn`, a `Text`) when it needs only our colours and type.
3. **A kit component** for a control with real behaviour that we do not have: a text field, a switch, a menu, a drawer, a pager. Wrap it in the design system, styled with the tokens, and have screens use the wrapper. `LumenSearchField` (iOS) and `SwitchRow` (Android) are the patterns to copy.
4. **Our own from scratch** only when no kit part fits.

Compose Unstyled is the free library. Never add Composables One, the paid one by the same makers.

## Voice

Plain first, beautiful second. A title says what a thing is in everyday English; a Latin name stands small beside it ("Hail Mary" over "Ave Maria"). Done is **Prayed**, keeping is **Save**. No exclamation marks, no urgency, no streak shaming, no estimated reading times.

## Git

Commit straight to `main` while the project is new. Prefix the subject with the part when it is one part: `ios: ...`, `android: ...`, `api: ...`. Plain English, no emoji, ending with the Co-Authored-By line for Claude.
