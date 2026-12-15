# Catholic Library: guide for Claude

Catholic Library is an app for iPhone (SwiftUI, iOS 17+) in the Lumen Viae look (the look is borrowed from Abraham's Lumen Viae Rosary app; the app itself is Catholic Library, a separate product). Scripture (Douay-Rheims and the Latin Vulgate), catechisms, Fathers and Doctors, councils, papal documents, saints' lives, spiritual classics, prayers in Latin and English, and the liturgical calendar.

iPieta is a reference for *which features* to have, nothing more. Never copy its name, branding, artwork, layouts or text.

## Read before you change anything

| File | Read it when you |
|---|---|
| `docs/design-tokens.md` | Touch any colour, font, size, spacing, radius or motion |
| `docs/screens.md` | Build or change one of the five screens |
| `.claude/skills/new-screen/SKILL.md` | Add a screen, a sheet or a component |
| `.claude/skills/lumen-design-system/SKILL.md` | Style anything, or review a UI change |
| `.claude/skills/catholic-texts/SKILL.md` | Add or edit Scripture, a prayer, a catechism, a calendar entry or any copy |

## Layout of the repo

- `Packages/LumenDesign/` is the design system (Swift package). The app imports it.
- `design/tokens.json` is the source of truth for tokens. `Theme.swift` and `Typography.swift` mirror it; change all three together.
- `App/` will hold the Xcode app, `CatholicLibrary.xcodeproj` (not created yet; see README).
- The package keeps the name `LumenDesign` because it names the look, not the app.

## Hard rules

1. **No hex at a call site.** Colours come from `AppColors` (theme) or `Vestment` / `Rubric` / `MarianBlue` (fixed things). New hex values go only in `Theme.swift` or `LiturgicalColors.swift`.
2. **No `Font.custom` at a call site.** Use `AppFonts` or `.textStyle(...)`. Cinzel for titles and tracked capitals, EB Garamond for everything read.
3. **One filled gold act per screen** (`GoldCTAButton`, `.solid`). Everything else is `QuietGoldButton`, `BackCapsule`, `CircleGlyphButton` or an outline.
4. **Ruled ledgers, not filled cards.** Use `LedgerRow` on the bare page. A hairline card (`radius 16`, gold at 0.3) only where `docs/screens.md` says so.
5. **Every hairline is `AppLine.hairline`.** Never `lineWidth: 0.5`.
6. **Every sheet** uses `.sheetGround()` and `SheetHeader`, and its content carries `.dynamicTypeSize(...DynamicTypeSize.appMaximum)` (already inside `sheetGround`).
7. **Dark only.** Three themes (Candlelit default, Marian Blue, Midnight), no light theme. `UIUserInterfaceStyle = Dark`.
8. **Touch targets 44pt or more.** Text at least 13pt except the 10pt Cinzel kicker. At most four type sizes on a screen.
9. **Motion uses `Motion.*`.** Springs damp at 0.74 or more; only a celebration bounces. Honour Reduce Motion.
10. **Texts are verbatim and public domain.** Never invent, paraphrase or modernise Scripture, a prayer or a saint's writing. Douay-Rheims numbering ("Psalm 33" is the Hebrew 34).
11. **No emoji** anywhere: code, copy, commits, PRs.

## Voice

Plain first, beautiful second. A title says what a thing is in everyday English; a Latin name stands small beside it ("Hail Mary" over "Ave Maria"). Done is **Prayed**, keeping is **Save**. No exclamation marks, no urgency, no streak shaming ("0 days", "missed"), no estimated reading times.

## Icons

`AppIcon("name")` from the package's asset catalog. `ph-*` (Phosphor Light) for chrome only. Devotional glyphs (`ch-*`, `lv-*`) come from lumenviae-app's `Assets.xcassets/Icons`; copy one in when a door needs it. One glyph per door, everywhere. Never an SF Symbol for a devotion, and never a sparkle, sun, moon, rating star, medal, avatar or chat bubble.

## Git

Commit straight to `main` while the project is new. Messages in plain English, no emoji, ending with the Co-Authored-By line for Claude.
