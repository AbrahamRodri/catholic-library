---
name: lumen-design-system
description: Apply or check the Lumen Viae look (colours, Cinzel and EB Garamond, gold act, ledgers, sheets, motion) in the iOS or Android app. Use before styling any SwiftUI view or Compose composable, when reviewing a UI change, or when asked whether something "looks right" or "matches Lumen Viae".
---

# Lumen Viae design system

The look in one line: a dark chapel lit by one candle. Night grounds, cream type, gold used sparingly.

## Where the truth is

1. `design/tokens.json`: every token, three themes.
2. iOS: `ios/Packages/LumenDesign/Sources/LumenDesign/` (tokens in Swift, plus the components). Android: `android/designsystem/src/main/java/org/catholiclibrary/designsystem/` (`LvColors`, `LvType`, `Motion`, `LumenTheme`).
3. `docs/design-tokens.md`: the tables and rules.
4. Upstream: lumenviae-app's `docs/ai/design-system.md` and lumenviae-android's `ui/theme` (GitHub `AbrahamRodri/lumenviae-app`) for the full reasoning behind each rule.

## The kits underneath

SwiftUIX (iOS) and Compose Unstyled (Android) are the base to build new controls on. They supply behaviour, never the look: every colour, font, line and motion still comes from the tokens. Reach for our own component first, the plain platform piece second, a kit part third; the full rule is in the root `CLAUDE.md`, "Component kits". Patterns to copy: `LumenSearchField.swift` and `SwitchRow.kt`.

## Styling a view (iOS)

1. Ground: `.pageGround()` on a page; `.sheetGround()` on a sheet's content.
2. Colours: `AppColors.*` only. A colour that belongs to a thing (vestment, rubric) comes from `LiturgicalColors.swift`. Never a hex at the call site.
3. Type: `.textStyle(.kicker | .title | .headline | .reading | .body | .italicLine | .caption)` or `AppFonts.*`. Never `Font.custom`.
4. Structure: `PageHeader` at the top; `LedgerRow`s on the bare page; `ChoicePill` for 2 to 3 options; `OrnamentDivider` to set off a title.
5. Acts: exactly one `GoldCTAButton` (solid) per screen, or none. Secondary acts are `QuietGoldButton`; navigation is `BackCapsule`; single glyphs are `CircleGlyphButton`.
6. Lines: `AppLine.hairline` in `AppColors.hairline` (card edge) or `AppColors.rule` (between rows).
7. Search: `LumenSearchField`. Any other SwiftUIX piece is wrapped and styled the same way; one that takes a UIKit font uses `AppFonts.bodyUIFont` with a `@ScaledMetric` size.
8. Motion: `Motion.*` and the three press styles. Words that change use `.contentTransition(.opacity)`.

## Styling a composable (Android)

1. Wrap in `LumenTheme { }`; draw the page on `LvColors.AppGradient`.
2. Colours from `LvColors`, type from `LvType` (`kicker`, `title(26, 0.5f)`, `headline(16)`, `body()`, `reading(18)`, `italic(15)`).
3. The one gold act on `LvColors.GoldCta` with `LvType.button()` words in `LvColors.Background`.
4. Rows ruled with `LvColors.Gold.copy(alpha = 0.15f)`; card edges `LvColors.GoldBorder`, 16dp corners.
5. On or off settings are `SwitchRow`. Any other Compose Unstyled part is wrapped in `:designsystem` and given `LvColors`, `LvType` and a 48dp target.
6. Motion from `Motion`; skip drift when `LocalReduceMotion.current` is true.
7. Compare with the iOS build of the same screen: they should read as one app.

## Review checklist (both platforms)

Answer each with yes or no, and fix every no:

- [ ] No hex literal or `Color(red:...)` outside `Theme.swift` and `LiturgicalColors.swift`
- [ ] No `Font.custom` or `.font(.system...)` outside `Typography.swift`
- [ ] No kit component in its default look, and none used straight from a screen without a design-system wrapper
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

Add it to `design/tokens.json`, then iOS `Theme.swift` (all three palettes) or `LiturgicalColors.swift`, then Android `Color.kt`, then the table in `docs/design-tokens.md`, in one commit. Check contrast: text pairs need 4.5:1 on `background` and `card` in every theme.
