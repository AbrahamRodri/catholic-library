# Design tokens

The tokens are in `design/tokens.json` (the same file as the Lumen Viae design system) in Swift in `ios/Packages/LumenDesign` and in Kotlin in `android/designsystem`. They come from the Lumen Viae apps (iOS `DesignSystem/Theme.swift`, `FixedColors.swift`, `Typography.swift`; Android `ui/theme`). Change the JSON, the Swift and the Kotlin together.

Names below are the iOS ones (`AppColors.gold`); Android's are the same in `LvColors` (`LvColors.Gold`) and `LvType`.

## Colour

Three themes, all dark. New installs open on **Candlelit**. Read every colour through `AppColors`.

| Token (`AppColors.`) | Candlelit | Marian Blue | Midnight | Use |
|---|---|---|---|---|
| `background` | `#0A0A15` | `#0D1730` | `#131324` | Every page's ground |
| `backgroundDeep` | `#050509` | `#070E1F` | `#0B0B16` | Gradient ends, sheet ground, tab bar |
| `cardBackground` | `#151521` | `#17284E` | `#1F1F38` | A filled card, rarely |
| `cardElevated` | `#1E1E2E` | `#1E3260` | `#29294A` | Chosen segment of a choice pill |
| `quoteBackground` | `#17172A` | `#14213F` | `#232340` | Quote card's glow |
| `gold` | `#E3BC5B` | `#D9B84A` | `#D4AF37` | The one accent: kickers, carets, the gold act |
| `goldLight` | `#F3D89A` | `#E9CC6E` | `#E8C547` | Lit row, bright end of the gold act |
| `cream` | `#F6F1E4` | `#F4EFE2` | `#F5F0E1` | All reading text |
| `textSecondary` | `#8B8BA5` | `#93A5C8` | `#9C9CB5` | The italic line under a title, captions |
| `accentSoft` | `#C9B98F` | `#8FA9D8` | `#ABABD6` | Latin beside English, references, links |
| `hairline` | gold at 0.3 | | | A card's edge |
| `rule` | gold at 0.16 | | | Between ledger rows |

`appGradient` runs `backgroundDeep` to `background` to `backgroundDeep`, top to bottom. `goldCTAGradient` runs `gold` to `goldLight`, left to right.

### Fixed colours (same in every theme)

| Name | Hex | Use |
|---|---|---|
| `Vestment.white` | `#EDE7D6` | Calendar dot |
| `Vestment.red` | `#A0473F` | Calendar dot |
| `Vestment.green` | `#4E6B4A` | Calendar dot |
| `Vestment.violet` | `#6B5480` | Calendar dot |
| `Vestment.rose` | `#C98A97` | Calendar dot (Gaudete, Laetare) |
| `Vestment.black` | `#54545F` | Calendar dot |
| `Rubric.red` | `#A0473F` | The marks V/R and the cross only |
| `Rubric.text` | `#D07A6E` | A rubric as words: "[Let us pray.]" |
| `MarianBlue.color` | `#2E3D66` | Our Lady's cloth and tiles |

A vestment colour is only ever a small dot, never a field.

## Type

| Style | Face | Size / leading | Notes |
|---|---|---|---|
| `titleLarge` | Cinzel Regular | 34 / 40 | Tracking 0.5 |
| `title` | Cinzel Regular | 24 / 30 (26 on a page header) | Tracking 0.5 |
| `headline` | Cinzel SemiBold | 19 / 24 | A row's name is 16 |
| `kicker` | Cinzel | 10 / 14 | Uppercase, tracking 2.5, gold |
| `reading` | EB Garamond Regular | 18 / 28 | Scripture, prayers, books (17 in the Scripture reader) |
| `body` | EB Garamond Medium | 16 / 25 | |
| `italicLine` | EB Garamond Medium Italic | 15 / 22 | The one line under a title |
| `caption` | EB Garamond Medium | 13 / 18 | Smallest text allowed |

- Text grows with the phone's Larger Text up to `.xLarge` (`DynamicTypeSize.appMaximum`); readers may go to `.accessibility1` (`readerMaximum`).
- Long reading takes its spacing from `ReadingTypography` (line spacing is 0.55 of the size).
- Latin beside English: `readingItalicFont(size - 2)` in `accentSoft`.

## Spacing and shape

| Token | Value | Use |
|---|---|---|
| `space-1` | 4 | A glyph beside its word |
| `space-2` | 8 | Inside a row |
| `space-3` | 12 | Between halves |
| `space-4` | 16 | Card padding; gaps between page blocks |
| `space-5` | 20 | Between sections |
| `space-6` | 24 | **Page gutter on iPhone** (the canvas uses 24) |
| `space-8` | 40 | Between shelves |
| `radius-sm` | 8 | A thumbnail |
| `radius-card` | 16 | Hairline cards |
| `radius-pill` | 22 | Capsules, 44pt tall |

Page anatomy: 24pt gutters, content starting under the safe area, blocks 16 to 18pt apart, the gold act last before the tab bar.

## Motion

`Motion.panel` (spring 0.42 / 0.86), `settle` (0.32 / 0.8), `crossfade` (ease 0.28s), `chrome` (0.35s), `choice` (0.25s), `words` (0.3s), `pageFadeOut` / `pageFadeIn` with a 150ms gap. Presses: `SacredCardButtonStyle` (rows), `GoldCTAButtonStyle` (gold), `QuietGlyphButtonStyle` (bare glyphs).

Rules from Lumen Viae: words that change crossfade in place (`.contentTransition(.opacity)`); two views that replace each other share a `ZStack` slot and crossfade; never fade a view that holds its own `NavigationStack`; honour Reduce Motion.
