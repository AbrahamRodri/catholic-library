---
name: new-screen
description: Build a new SwiftUI screen, sheet or component for this app in the house pattern. Use whenever asked to add, build or lay out a page, tab, reader, sheet or reusable view.
---

# Building a screen

## Before writing code

1. Read `docs/screens.md`. If the screen is there, build exactly that; if not, check the design canvas linked there and say which existing screen it is closest to.
2. Read `.claude/skills/lumen-design-system/SKILL.md`.
3. If the screen shows any Scripture, prayer or Church text, read `.claude/skills/catholic-texts/SKILL.md` too.

## The page pattern

```swift
import SwiftUI
import LumenDesign

struct LibraryView: View {
    @State private var filter: LibraryFilter = .all

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PageHeader(kicker: "The library", title: "Every book, one shelf")
                LibrarySearchField()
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

## The sheet pattern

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

A view used on two or more screens belongs in `Packages/LumenDesign` as `public`, with a doc comment saying where it is used, and an entry in the `Previews.swift` gallery. A view used once stays in the app.

## Done means

- Builds, and the preview renders in all three themes.
- The checklist in the design-system skill passes.
- `docs/screens.md` is updated in the same commit if the screen's structure changed.
