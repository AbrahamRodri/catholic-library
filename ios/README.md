# Catholic Library for iOS

The app is `App/CatholicLibrary.xcodeproj` (SwiftUI, iOS 17, iPhone). Open it in Xcode 16 or later and run the CatholicLibrary scheme. It depends on the local package `Packages/LumenDesign`, which brings [SwiftUIX](https://github.com/SwiftUIX/SwiftUIX) (MIT); Xcode fetches it by itself.

On macOS 27 with Xcode 27, run the app in **Device Hub** (it replaces the Simulator app). A Simulator window opened from an older Xcode, such as 26.2, may ignore mouse clicks even though the app runs.

The project file is generated from `App/project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen) and checked in. After adding, moving or deleting a source file, run `xcodegen generate` in `ios/App` (`brew install xcodegen`) and commit the result.

## What is built (bare bones)

Three tabs and one reader, from the "Bare bones" page of the [reader redesign canvas](https://claude.ai/artifact/3Rf212Rgcavh7TaDGfxp7Y):

| Screen | File | What it does |
|---|---|---|
| Library | `Screens/LibraryView.swift` | The collections, I to VIII |
| A collection | `Screens/CollectionView.swift` | Its books, in order |
| A book | `Screens/BookView.swift` | Contents (a number grid for Bible chapters, a ledger for titled ones); the gold act is Continue or Begin |
| The reader | `Screens/ReaderView.swift` | The text, Aa (text size), bookmark, previous and next chapter; hides the tab bar |
| Search | `Screens/SearchView.swift` | One field across every text; a result opens the reader at that verse |
| Saved | `Screens/SavedView.swift` | Where you left off, and bookmarks |

- `API/LibraryAPI.swift` is the one API client. It reads the live API (`CatholicLibraryAPIBase` in Info.plist) and keeps every opened response in Caches, shown first and refreshed behind, so an opened chapter works offline.
- `Store/ReadingStore.swift` keeps places and bookmarks on the phone (UserDefaults). No account.
- `RootView.swift` holds the three tab stacks and draws the tab bar in the house look.

Left for later: Today and the calendar, highlights and notes, Latin beside the English, own shelves, themes, covers, and going from the last chapter of one book to the next book.
