# Catholic Library design canvas

Source of the design canvas for the Catholic Library app, in the Lumen Viae look
(Candlelit theme, Cinzel and EB Garamond).

Live canvas: [Catholic Library: reader redesign](https://claude.ai/artifact/3Rf212Rgcavh7TaDGfxp7Y).
The live canvas is private to its owner; ask him to share it if the link does not open.

## Pages

| Page | Artboards | What it is |
| --- | --- | --- |
| Bare bones | `Structure`, `BareLibrary`, `BareCollection`, `BareBook`, `BareReader`, `BareSearch`, `BareSaved` | The structure of the first build: three tabs (Library, Search, Saved) and one reader. |
| Saved options | `SavedA`, `SavedB`, `SavedC` | Three layouts for the Saved tab: by date, grouped by book, with the marked words. |
| Fuller vision | `Main` (Today), `Library`, `Shelf`, `Book`, `Search`, `Reader`, `ReaderSelect`, `ReaderSettings`, `Notebook` | Richer screens with patterns from reader apps, for later. |

## Files

- `project/canvas.json` is the index: pages, artboard positions and notes.
- `project/*.dc.html` is one file per artboard (390 x 844 iPhone frames). Each is
  self-contained HTML with inline styles; open the live canvas to see them rendered.
- `project/ds/lumen-viae/tokens.json` is the Lumen Viae design tokens the canvas uses.
- `generator/` holds the Python scripts that wrote the artboards (`build.py` for the
  fuller vision, `bare.py` for the bare bones, `saved.py` for the Saved options).
  They record how the screens were assembled; the `.dc.html` files are the truth.

## Rules the screens follow

- One filled gold act per screen; everything else is outlined or gold text.
- Ruled ledgers on the bare page, not filled cards.
- Progress is a place ("Chapter 3 of 25"), never a percentage or minutes left.
- The quoted passages are samples and must be checked against the source texts.
