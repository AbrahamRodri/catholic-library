#!/usr/bin/env python3
"""Bare-bones page: a structure outline and the fewest screens. Usage: bare.py <out> <index.json>"""
import json, os, sys

OUT, INDEX = sys.argv[1], sys.argv[2]
P = os.path.join(OUT, "project")
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "build.py")).read()
exec(src.split("FILES = [")[0].replace("OUT = sys.argv[1]", "OUT = sys.argv[1]"))

BT = [("Library", "library", "BareLibrary.dc.html"), ("Search", "search", "BareSearch.dc.html"),
      ("Saved", "bookmark", "BareSaved.dc.html")]


def tabs3(active):
    out = ['<nav aria-label="Tabs" style="position:absolute;left:0;right:0;bottom:0;height:84px;box-sizing:border-box;'
           'padding:10px 8px 0;display:flex;background:#050509;' f'border-top:1px solid {RULE}">']
    for label, icon, href in BT:
        on = label == active
        col = GOLD if on else SEC
        cur = ' aria-current="page"' if on else ''
        out.append(f'<a href="{href}"{cur} style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;'
                   f'min-height:44px;color:{col};font-family:Cinzel,serif;font-size:10px;letter-spacing:1px">'
                   f'{ic(icon, col, 24)}<span>{label}</span></a>')
    return ''.join(out) + '</nav>'


def ledger(href, title, line=None, last=False, lead=None):
    b = '' if last else f'border-bottom:1px solid {RULE};'
    l = f'<span class="i">{line}</span>' if line else ''
    ld = f'<span style="width:30px;font-family:Cinzel,serif;font-size:13px;color:{GOLD}">{lead}</span>' if lead else ''
    return (f'<a href="{href}" class="row" style="min-height:56px;padding:4px 0;box-sizing:border-box;{b}">{ld}'
            f'<span class="col" style="flex:1;gap:1px"><span class="t">{title}</span>{l}</span>{ic("right", SEC, 14)}</a>')


def back(href, label):
    return (f'<div style="margin:0 -12px"><a href="{href}" style="display:inline-flex;align-items:center;gap:2px;'
            f'min-height:44px;padding:0 8px;font-size:16px">{ic("left", SOFT, 18)}{label}</a></div>')


def b_library():
    rows = [("I", "Holy Scripture"), ("II", "The Catechisms"), ("III", "Fathers of the Church"),
            ("IV", "Doctors of the Church"), ("V", "Councils and Popes"), ("VI", "Lives of the Saints"),
            ("VII", "Spiritual Classics"), ("VIII", "Prayers")]
    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:16px">
<header class="col" style="gap:6px"><span class="k">Catholic Library</span>{h1("Library")}</header>
<nav aria-label="Collections" class="col">
{''.join(ledger("BareCollection.dc.html", t, None, i == len(rows) - 1, n) for i, (n, t) in enumerate(rows))}
</nav>
</div>
{tabs3("Library")}'''
    return page("Bare bones: Library", body)


def b_collection():
    rows = [("Confessions", "St. Augustine"), ("Introduction to the Devout Life", "St. Francis de Sales"),
            ("Dark Night of the Soul", "St. John of the Cross"), ("True Devotion to Mary", "St. Louis de Montfort"),
            ("The Interior Castle", "St. Teresa of Avila"), ("The Imitation of Christ", "Thomas à Kempis")]
    body = f'''
<div style="padding:52px 24px 0;display:flex;flex-direction:column;gap:12px">
{back("BareLibrary.dc.html", "Library")}
<header class="col" style="gap:6px"><span class="k">Collection</span>{h1("Spiritual Classics")}</header>
<nav aria-label="Books" class="col">
{''.join(ledger("BareBook.dc.html", t, a, i == len(rows) - 1) for i, (t, a) in enumerate(rows))}
</nav>
</div>
{tabs3("Library")}'''
    return page("Bare bones: a collection", body)


def b_book():
    def chap(n, title, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="BareReader.dc.html" class="row" style="min-height:46px;gap:10px;{b}">'
                f'<span style="width:22px;font-family:Cinzel,serif;font-size:13px;color:{GOLD}">{n}</span>'
                f'<span style="flex:1;font-size:16px;line-height:21px">{title}</span></a>')
    def part(t):
        return f'<h2 class="k" style="margin:0;padding:14px 0 6px;border-bottom:1px solid {HAIR}">{t}</h2>'
    body = f'''
<div style="padding:52px 24px 0;display:flex;flex-direction:column;gap:12px">
{back("BareCollection.dc.html", "Spiritual Classics")}
<header class="col" style="gap:6px"><span class="k">Thomas à Kempis</span>{h1("The Imitation of Christ", 24)}</header>
<a href="BareReader.dc.html" style="display:flex;flex-direction:column;align-items:center;justify-content:center;min-height:52px;border-radius:26px;background:linear-gradient(90deg,{GOLD},{GOLDL});color:#0A0A15">
<span style="font-family:Cinzel,serif;font-size:13px;letter-spacing:2.5px;font-weight:600">CONTINUE</span>
<span style="font-size:13px;font-style:italic;line-height:15px">Book I, Chapter 3</span></a>
<nav aria-label="Contents" class="col">
{part("Book I")}
{chap(1, "Of the imitation of Christ")}
{chap(2, "Of having a humble opinion of oneself")}
{chap(3, "Of the doctrine of truth")}
{chap(4, "Of prudence in our actions")}
{chap(5, "Of reading the Holy Scriptures")}
{chap(6, "Of inordinate affections", True)}
{part("Book II")}
{chap(1, "Of interior conversation", True)}
</nav>
</div>
{tabs3("Library")}'''
    return page("Bare bones: a book", body)


def b_reader():
    html = reader_top() + reader_text("read") + reader_foot()
    html = html.replace(f'background:rgba(227,188,91,0.2);border-bottom:1px solid {GOLD}', '')
    html = html.replace('ReaderSettings.dc.html', '#').replace('"Book.dc.html"', '"BareBook.dc.html"')
    return page("Bare bones: the page", html)


def b_search():
    def res(ref, src, text, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="BareReader.dc.html" class="col" style="gap:2px;padding:10px 0;{b}color:{CREAM}">'
                f'<span class="t" style="font-size:15px">{ref}</span><span class="i">{src}</span>'
                f'<span style="font-size:15px;line-height:21px;color:#D9D3C4">{text}</span></a>')
    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:14px">
<header class="col" style="gap:6px"><span class="k">Every text at once</span>{h1("Search")}</header>
<label style="box-sizing:border-box;display:flex;align-items:center;gap:10px;height:44px;padding:0 16px;border-radius:22px;border:1px solid {GOLD};background:rgba(21,21,33,0.7)">
{ic("search", GOLD, 16)}<span style="position:absolute;left:-9999px">Search the library</span>
<input value="humble" style="flex:1;min-width:0;background:none;border:0;outline:none;color:{CREAM};font-family:'EB Garamond',serif;font-size:17px"></label>
<div class="col">
{res("Matthew 11:29", "Holy Scripture", "Take up my yoke upon you, and learn of me, because I am meek, and humble of heart.")}
{res("James 4:6", "Holy Scripture", "God resisteth the proud, and giveth grace to the humble.")}
{res("Of having a humble opinion of oneself", "The Imitation of Christ · Book I, Chapter 2", "Indeed an humble husbandman that serveth God is better than a proud philosopher.")}
{res("Litany of the Sacred Heart", "Prayers", "Jesus, meek and humble of heart, make our hearts like unto Thine.", True)}
</div>
</div>
{tabs3("Search")}'''
    return page("Bare bones: search", body)


def b_saved():
    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:16px">
<header class="col" style="gap:6px"><span class="k">Yours</span>{h1("Saved")}</header>
<section class="col">
<h2 class="k" style="margin:0;padding-bottom:6px;border-bottom:1px solid {HAIR}">Where you left off</h2>
{ledger("BareReader.dc.html", "The Imitation of Christ", "Book I, Chapter 3")}
{ledger("BareReader.dc.html", "Gospel of St. Matthew", "Chapter 21", True)}
</section>
<section class="col">
<h2 class="k" style="margin:0;padding-bottom:6px;border-bottom:1px solid {HAIR}">Bookmarks</h2>
{ledger("BareReader.dc.html", "Psalm 118", "Holy Scripture")}
{ledger("BareReader.dc.html", "Of reading the Holy Scriptures", "The Imitation of Christ · Book I, Chapter 5")}
{ledger("BareReader.dc.html", "Litany of the Sacred Heart", "Prayers", True)}
</section>
</div>
{tabs3("Saved")}'''
    return page("Bare bones: saved", body)


def structure():
    def sec(title):
        return f'<h2 class="k" style="margin:0;padding-bottom:8px;border-bottom:1px solid {HAIR}">{title}</h2>'
    def item(lead, title, line, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<div style="display:flex;gap:14px;padding:10px 0;{b}">'
                f'<span style="width:26px;flex:none;font-family:Cinzel,serif;font-size:13px;line-height:21px;color:{GOLD}">{lead}</span>'
                f'<div class="col" style="flex:1;gap:2px"><span class="t">{title}</span>'
                f'<span style="font-size:15px;line-height:21px;color:{SOFT}">{line}</span></div></div>')
    body = f'''
<div style="padding:48px 40px;display:flex;flex-direction:column;gap:22px">
<header class="col" style="gap:6px"><span class="k">Catholic Library · bare bones</span>{h1("The structure", 28)}</header>
<section class="col">{sec("Three tabs")}
{item("1", "Library", "Collections, then a collection's books, then a book's contents, then the page.")}
{item("2", "Search", "One field across every text. A result opens the page at that place.")}
{item("3", "Saved", "Where you left off and your bookmarks. Each opens the page.", True)}
</section>
<section class="col">{sec("One reader")}
{item("", "The page", "Every text opens in the same reader: the words, text size, a bookmark, the chapter before and after.", True)}
</section>
<section class="col">{sec("What every text is")}
{item("", "Collection, author, title, parts", "Scripture, a catechism, a sermon and a prayer all share this one shape, so one list, one contents screen and one reader serve them all.", True)}
</section>
<section class="col">{sec("Left for later")}
{item("", "Not in the first build", "Today and the calendar. Highlights and notes. Latin beside the English. Your own shelves. Themes. Covers.", True)}
</section>
</div>'''
    html = page("The structure of the app", body)
    return html.replace("width:390px;height:844px", "width:560px;height:844px").replace('"width":390', '"width":560')


NEW = [("Structure.dc.html", "The structure", structure, 560), ("BareLibrary.dc.html", "Library", b_library, 390),
       ("BareCollection.dc.html", "A collection", b_collection, 390), ("BareBook.dc.html", "A book", b_book, 390),
       ("BareReader.dc.html", "The page", b_reader, 390), ("BareSearch.dc.html", "Search", b_search, 390),
       ("BareSaved.dc.html", "Saved", b_saved, 390)]

idx = json.load(open(INDEX))
x = 0
for name, title, fn, w in NEW:
    open(os.path.join(P, name), "w").write(fn())
    e = {"x": x, "y": 0, "w": w, "h": 844, "title": title, "page": "bare"}
    if w == 390:
        e.update({"radius": 44, "is_interactive": True})
    idx["boards"][name] = e
    if name not in idx["order"]:
        idx["order"].append(name)
    x += w + 80
idx["pages"] = [{"id": "vision", "name": "Fuller vision"}, {"id": "bare", "name": "Bare bones"}]
idx["launch"] = {"view": "canvas", "page": "bare"}
idx["notes"]["bare"] = {"x": 0, "y": -300, "text": "Bare bones: three tabs, one reader", "kind": "title1", "maxW": x - 80, "page": "bare"}
if "noteOrder" in idx and "bare" not in idx["noteOrder"]:
    idx["noteOrder"].append("bare")
json.dump(idx, open(os.path.join(P, "canvas.json"), "w"), indent=1)
print("ok", x)
