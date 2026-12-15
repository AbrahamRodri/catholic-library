# iOS: guide for Claude

SwiftUI, iOS 17+. The design system is the local Swift package `Packages/LumenDesign`; the app (`App/CatholicLibrary.xcodeproj`, generated from `App/project.yml` with XcodeGen and checked in) depends on it. What each screen file does is in `ios/README.md`. The package's code is ported from lumenviae-app's `app/DesignSystem/`.

## Rules

1. **No hex at a call site.** Colours come from `AppColors` (theme) or `Vestment` / `Rubric` / `MarianBlue` (fixed things). New hex values go only in `Theme.swift` or `LiturgicalColors.swift`.
2. **No `Font.custom` at a call site.** Use `AppFonts` or `.textStyle(...)`.
3. **One filled gold act per screen** (`GoldCTAButton`, `.solid`). Everything else is `QuietGoldButton`, `BackCapsule`, `CircleGlyphButton` or an outline.
4. **Ruled ledgers, not filled cards.** `LedgerRow` on the bare page.
5. **Every hairline is `AppLine.hairline`.** Never `lineWidth: 0.5`.
6. **Every sheet** uses `.sheetGround()` and `SheetHeader`.
7. **Dark only.** `UIUserInterfaceStyle = Dark`. Text grows to `.xLarge` (`appMaximum`), readers to `.accessibility1` (`readerMaximum`).
8. **Motion uses `Motion.*`.** Honour Reduce Motion.
9. **New controls start from SwiftUIX** (0.3.2, MIT), which `import LumenDesign` brings with it. Use our own component first, plain SwiftUI second, SwiftUIX for behaviour neither has (`CocoaTextField`, `PaginationView`, `TextView`). Wrap it in the package and style it with `AppColors`, `AppFonts` and `AppLine`, never its default look; copy `LumenSearchField.swift`. Where plain SwiftUI on iOS 17 does the job, use that.
10. A view used on two or more screens goes in the package, `public`, with an entry in `Previews.swift`.

## Icons

`AppIcon("name")` from the package's asset catalog. `ph-*` (Phosphor Light) for chrome only. Devotional glyphs (`ch-*`, `lv-*`) come from lumenviae-app's `Assets.xcassets/Icons`; copy one in when a door needs it. Never an SF Symbol for a devotion, SwiftUIX's `SFSymbolName` included.

## Check

The app: from `ios/App`, `xcodegen generate` after adding or moving a file, then `xcodebuild -project CatholicLibrary.xcodeproj -scheme CatholicLibrary -destination 'generic/platform=iOS Simulator' build`.

The package: from `Packages/LumenDesign`: `xcodebuild -scheme LumenDesign -destination 'generic/platform=iOS Simulator' build`, then `swift test`. `swift test` builds for macOS, so it skips iOS-only views such as `LumenSearchField`; the `xcodebuild` line is the one that checks them. Preview `Previews.swift` in all three themes.
