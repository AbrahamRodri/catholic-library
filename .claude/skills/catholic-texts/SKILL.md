---
name: catholic-texts
description: Rules for any Scripture, prayer, catechism, Church document, saint's life or liturgical calendar text in this app, and for the app's copy voice. Use when adding or editing any text content, seeding data, writing UI copy, or naming a feast, reading or vestment colour.
---

# Catholic texts and voice

## Where texts live

Every text is stored once, in the API (`api/`), and the apps read it from there (see the `api-content` skill). Never paste a text into Swift or Kotlin. UI copy (titles, kickers, buttons) lives in each app's string catalog.

## The texts are verbatim

- Every text is public domain and copied exactly from its source. Never invent, paraphrase, modernise, shorten silently or "smooth" a text. If a passage is cut, mark the cut.
- If you cannot verify a text word for word against a source, leave a `TODO(source)` placeholder and say so. Do not write it from memory.
- Record the source of each text in its data (edition, translator, year, URL of the scan or transcription).

## Sources

| Content | Edition |
|---|---|
| Scripture, English | Douay-Rheims, Challoner revision (1749-52) |
| Scripture, Latin | Clementine Vulgate (1592) |
| Catechisms | Council of Trent (McHugh and Callan translation is 1923; check its status before use), Baltimore Catechism (1891), St. Pius X (1908) |
| Fathers | Schaff's Nicene and Post-Nicene Fathers, Ante-Nicene Fathers |
| Saints' lives | Butler's Lives of the Saints (public-domain editions only) |
| Prayers | The traditional Latin, and English as printed in public-domain prayer books |

Check public-domain status for anything printed after 1929 before adding it.

## Numbering and names

- Use Douay-Rheims book names and numbering: Psalm 33 is the Hebrew Psalm 34; 1 Kings is 1 Samuel; Apocalypse, not Revelation, in the Douay text (show the common name small beside it if helpful).
- A reference is written "John 1:5".
- A bilingual prayer pairs English and Latin **line for line**, blank lines included. Never invent a Latin text that does not exist.
- Prayers are set as a prayer book prints them: V and R marks and the cross in `Rubric.red`, a rubric's words in `Rubric.text` italic inside brackets.

## The calendar

- Two calendars: Traditional (1962) and Modern (1969). Never mix their feasts in one view; each entry says which calendar it belongs to.
- Vestment colours: white, red, green, violet, rose, black (`Vestment`). Shown only as a small dot.
- Compute moveable feasts from Easter; do not hard-code a year's dates in views.

## Voice for UI copy

- Plain first, beautiful second. Say what a thing is in everyday English; a Latin or Church name stands small beside it ("Hail Mary" over "Ave Maria"; "Hours of Prayer" over "The Divine Office").
- Done is **Prayed**. Keeping is **Save**. What a person writes is a **reflection**.
- No exclamation marks, no urgency, no marketing gloss, no emoji, no mention of AI.
- Never shame: no "0 days", "missed", "not started", percentages or estimated reading times. A count is "12 days in a row" or "Read today to begin".
- Kickers are short and say where or when ("TODAY'S READINGS", "TUESDAY · 15 DECEMBER").

## Never

- Copy iPieta's (or any other app's) text, layouts, names or artwork.
- Use a stock photo, a living person's face or a generated image as sacred art. Paintings are public-domain old masters, credited on a Sources and Credits page.
