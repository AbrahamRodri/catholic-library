---
name: new-screen
description: Build a new screen, sheet or component for the iOS (SwiftUI) or Android (Compose) app in the house pattern. Use whenever asked to add, build or lay out a page, tab, reader, sheet or reusable view on either platform.
---

# Building a screen

## Before writing code

1. Read `docs/screens.md`. If the screen is there, build exactly that; if not, check the design canvas linked there and say which existing screen it is closest to.
2. Read `.claude/skills/lumen-design-system/SKILL.md`.
3. If the screen shows any Scripture, prayer or Church text, read `.claude/skills/catholic-texts/SKILL.md` too.

Screens are described once in `docs/screens.md` and built on both platforms. Build the one you were asked for; if the other platform lacks it, say so rather than building both unasked.

## iOS: the page pattern

```swift
import SwiftUI
import LumenDesign

struct LibraryView: View {
    @State private var filter: LibraryFilter = .all
    @State private var search = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(kicker: "The library", title: "Every book, one shelf")
                LumenSearchField("Search the library", text: $search)
                ChoicePill(LibraryFilter.allCases, selection: $filter) { $0.title }
                VStack(spacing: 0) {
                    ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                        NavigationLink(value: section) {
                            LedgerRow(
                                lead: section.numeral,
                                title: section.title,
                                line: section.line,
                                showsRule: index < sections.count - 1
                            )
                        }
                        .buttonStyle(SacredCardButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .pageGround()
        .toolbar(.hidden, for: .navigationBar)
    }
}
```

- Gutters 24, blocks 16 to 18 apart.
- Pushed pages hide the system navigation bar and put a `BackCapsule` top left naming where it goes.
- A reader (Scripture, a book, a prayer) hides the tab bar and may follow text size to `DynamicTypeSize.readerMaximum`.
- The gold act, if any, is the last block before the tab bar or the foot.

## iOS: the sheet pattern

```swift
.sheet(isPresented: $showsTextOptions) {
    VStack(spacing: 0) {
        SheetHeader(kicker: "Reading", title: "Text") {
            SheetHeaderAction("Done") { showsTextOptions = false }
        }
        SheetSectionLabel("Language")
        ForEach(ReaderLanguage.allCases) { language in
            Button { reader.language = language } label: {
                SheetRow(language.title, detail: language.line,
                         accessory: reader.language == language ? .check : .none,
                         isLit: reader.language == language)
            }
            .buttonStyle(SacredCardButtonStyle())
        }
        Spacer(minLength: 0)
    }
    .sheetGround()
    .presentationDetents([.medium])
}
```

## Components

iOS: a view used on two or more screens belongs in `ios/Packages/LumenDesign` as `public`, with a doc comment saying where it is used, and an entry in the `Previews.swift` gallery. A view used once stays in the app. Android: the same rule with the `:designsystem` module.

Before writing a control, go down this list and stop at the first that fits:

1. Our own component in `LumenDesign` or `:designsystem`.
2. The plain SwiftUI or Compose Foundation piece, with our colours and type.
3. A kit part: SwiftUIX on iOS, Compose Unstyled on Android. It always gets a wrapper in the design system, styled with the tokens, even if one screen uses it. Copy `LumenSearchField.swift` or `SwitchRow.kt`.
4. Something new from scratch.

## Android: the page pattern

```kotlin
@Composable
fun LibraryScreen(sections: List<LibrarySection>, onOpen: (LibrarySection) -> Unit) {
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(LvColors.AppGradient),
        contentPadding = WindowInsets.safeDrawing.asPaddingValues(),
    ) {
        item {
            Column(Modifier.padding(horizontal = 24.dp, vertical = 16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("THE LIBRARY", style = LvType.kicker, color = LvColors.Gold)
                Text("Every book, one shelf", style = LvType.title(26, 0.5f), color = LvColors.Cream)
            }
        }
        itemsIndexed(sections) { index, section ->
            LedgerRow(section.title, onClick = { onOpen(section) }, lead = section.numeral, line = section.line, showsRule = index < sections.lastIndex)
        }
    }
}
```

- Gutters 24dp, rows at least 48dp, ruled with gold at 0.15.
- Sheets are Compose Unstyled's Drawer (not its deprecated `UnstyledModalBottomSheet`, nor Material's), wrapped in `:designsystem`, on `LvColors.BackgroundDeep` with the same kicker-over-title header and ruled rows as iOS.
- The back affordance is the system back plus a `BackCapsule`-style capsule at the top left, as on iOS.

## Done means

- Builds (the `xcodebuild` line in `ios/CLAUDE.md` / `./gradlew :app:assembleDebug`), and the preview renders in all three themes.
- The checklist in the design-system skill passes.
- `docs/screens.md` is updated in the same commit if the screen's structure changed.
