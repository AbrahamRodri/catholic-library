# Screens

From the design canvas: [Catholic Library: iOS screens](https://claude.ai/artifact/EroqLNWXzpJrMpPn1ZGLBi). iPhone, 390 x 844 points, Candlelit theme.

## Built first: bare bones

The first build follows the "Bare bones" page of the [reader redesign canvas](https://claude.ai/artifact/3Rf212Rgcavh7TaDGfxp7Y), not the five tabs below:

- Three tabs: **Library**, **Search**, **Saved**. Tab bar on `backgroundDeep` with a `rule` hairline on top; the current tab gold, the rest `textSecondary`; labels Cinzel 10.
- Library: `PageHeader` ("CATHOLIC LIBRARY" over "Library"), the collections as `LedgerRow`s led by Roman numerals. An empty shelf reads "Coming later".
- A collection: `BackCapsule("Library")`, kicker "COLLECTION" over its title, its books as `LedgerRow`s (author or Latin title as the line).
- A book: `BackCapsule` naming the collection, the book's title, the gold act CONTINUE (with the place under it) or BEGIN, then CONTENTS: a five-column grid of chapter numbers for untitled chapters (the last-read one on `cardElevated` with a gold edge), else a ledger of titled sections.
- The reader: `BackCapsule` naming the book, Aa and the bookmark as `CircleGlyphButton`s; centred kicker (the book) over "Chapter N" and a short `OrnamentDivider`; `VerseBlock`s; foot of previous and next around "CHAPTER N OF M". No tab bar. Aa is a sheet of five text sizes.
- Search: kicker "EVERY TEXT AT ONCE" over "Search", `LumenSearchField`, results ruled: the reference in Cinzel, the snippet with matched words in `goldLight`. A result opens the reader at that verse.
- Saved: kicker "YOURS" over "Saved"; WHERE YOU LEFT OFF and BOOKMARKS as ledgers.

The sections below are the fuller design, for later.

## Tabs

Today, Library, Bible, Prayers, Calendar. The tab bar sits on `backgroundDeep` under a fading scrim with a `rule` hairline on top; the current tab's glyph and label are gold, the rest `textSecondary`. Labels in Cinzel 10. A pushed reader hides the tab bar and shows its own foot.

## 1. Today

- `PageHeader`: kicker "TUESDAY · 15 DECEMBER", title the liturgical day, then `VestmentLine(.violet, "Feria · violet")`. A `CircleGlyphButton` with the search glass at the top right.
- `QuoteCard` "Verse for today": the one hairline card on the screen.
- "TODAY'S READINGS": `LedgerRow`s with a kicker (Lesson, Gospel), the reference as title, a short italic line.
- "CONTINUE READING": the book's cloth (a small `radius 4` block in its fixed binding colour) beside its title and place.
- The gold act: READ TODAY'S GOSPEL.

## 2. Library

- `PageHeader`: kicker "THE LIBRARY", title "Every book, one shelf".
- A search field: a 44pt capsule with a hairline edge.
- `ChoicePill`: ALL | SAVED | RECENT.
- Eight `LedgerRow`s led by Roman numerals I to VIII: Holy Scripture, The Catechisms, Fathers of the Church, Doctors of the Church, The Councils, Papal Documents, Lives of the Saints, Spiritual Classics.
- No gold act: browsing has no single primary act.

## 3. Scripture reader

- `BackCapsule("Bible")`, then `CircleGlyphButton`s for Aa (text size and language) and Save.
- Centred header: kicker "THE HOLY GOSPEL ACCORDING TO ST. JOHN", title "Chapter 1", italic "Douay-Rheims · Latin Vulgate", then a short `OrnamentDivider(showsCross: false)`.
- `VerseBlock`s, 16pt apart. The Aa sheet chooses English, Latin or both.
- Foot: previous and next chapter arrows around "CHAPTER 1 OF 21", over a scrim. No tab bar.

## 4. Prayer

- `BackCapsule("Prayers")`, Aa, Save (filled bookmark when saved).
- `PageHeader`: kicker "PRAYERS TO OUR LADY", title "Hail Mary", line "Ave Maria · English and Latin, line by line".
- Lines paired: English in the reading face, the Latin beneath in italic `accentSoft`. A bilingual prayer pairs **line for line**.
- The gold act: AMEN, with a trailing check (it marks the prayer as prayed).

## 5. Calendar

- `PageHeader`: kicker "THE CHURCH'S YEAR", title "Calendar".
- `ChoicePill`: TRADITIONAL | MODERN (the 1962 and the current calendar).
- Month row: arrows around "December 2026" in Cinzel SemiBold 17.
- A 7-column grid, cells 44pt tall: the day's number over its vestment dot. The chosen day sits on `cardElevated` with a gold edge.
- Under the grid: the chosen day and the next as `LedgerRow`s led by the date, each with a `VestmentLine`.
