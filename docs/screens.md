# Screens

From the design canvas: [Catholic library app: iOS screens](https://claude.ai/artifact/EroqLNWXzpJrMpPn1ZGLBi). iPhone, 390 x 844 points, Candlelit theme.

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
