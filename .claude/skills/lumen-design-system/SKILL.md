---
name: lumen-design-system
description: Apply or check the Lumen Viae look (colours, Cinzel and EB Garamond, gold act, ledgers, sheets, motion) in this app. Use before styling any SwiftUI view, when reviewing a UI change, or when asked whether something "looks right" or "matches Lumen Viae".
---

# Lumen Viae design system

The look in one line: a dark chapel lit by one candle. Night grounds, cream type, gold used sparingly.

## Where the truth is

1. `design/tokens.json`: every token, three themes.
2. `Packages/LumenDesign/Sources/LumenDesign/`: the same tokens in Swift, plus the components.
3. `docs/design-tokens.md`: the tables and rules.
4. Upstream: lumenviae-app's `docs/ai/design-system.md` (GitHub `AbrahamRodri/lumenviae-app`) for the full reasoning behind each rule.

## Styling a view

1. Ground: `.pageGround()` on a page; `.sheetGround()` on a sheet's content.
2. Colours: `AppColors.*` only. A colour that belongs to a thing (vestment, rubric) comes from `LiturgicalColors.swift`. Never a hex at the call site.
3. Type: `.textStyle(.kicker | .title | .headline | .reading | .body | .italicLine | .caption)` or `AppFonts.*`. Never `Font.custom`.
4. Structure: `PageHeader` at the top; `LedgerRow`s on the bare page; `ChoicePill` for 2 to 3 options; `OrnamentDivider` to set off a title.
5. Acts: exactly one `GoldCTAButton` (solid) per screen, or none. Secondary acts are `QuietGoldButton`; navigation is `BackCapsule`; single glyphs are `CircleGlyphButton`.
6. Lines: `AppLine.hairline` in `AppColors.hairline` (card edge) or `AppColors.rule` (between rows).
7. Motion: `Motion.*` and the three press styles. Words that change use `.contentTransition(.opacity)`.

## Review checklist

Answer each with yes or no, and fix every no:

- [ ] No hex literal or `Color(red:...)` outside `Theme.swift` and `LiturgicalColors.swift`
- [ ] No `Font.custom` or `.font(.system...)` outside `Typography.swift`
- [ ] At most one solid gold button on the screen
- [ ] No filled card where a ledger would do
- [ ] Every tap target 44pt or more; nothing under 13pt except the 10pt kicker
- [ ] At most four type sizes on the screen
- [ ] Sheets use `.sheetGround()` and `SheetHeader`; header acts are words (DONE), not an x
- [ ] Works in all three themes (switch `ThemeManager.shared.current` in a preview)
- [ ] Works at `.xLarge` text without a title breaking mid-word
- [ ] VoiceOver: decorative glyphs hidden, icon-only buttons labelled, headers marked
- [ ] No emoji, no exclamation marks, no SF Symbol standing for a devotion

## Adding a token

Add it to `design/tokens.json`, then `Theme.swift` (all three palettes) or `LiturgicalColors.swift`, then the table in `docs/design-tokens.md`, in one commit. Check contrast: text pairs need 4.5:1 on `background` and `card` in every theme.
