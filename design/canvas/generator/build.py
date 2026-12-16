#!/usr/bin/env python3
"""Assembles the canvas artboards for the reader redesign into <out>/project/."""
import json, os, sys

OUT = sys.argv[1]
P = os.path.join(OUT, "project")
os.makedirs(P, exist_ok=True)

GOLD, GOLDL, CREAM, SEC, SOFT = "#E3BC5B", "#F3D89A", "#F6F1E4", "#8B8BA5", "#C9B98F"
HAIR, RULE = "rgba(227,188,91,0.3)", "rgba(227,188,91,0.16)"

PATHS = {
    "search": '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/>',
    "right": '<path d="m9 5 7 7-7 7"/>',
    "left": '<path d="m15 5-7 7 7 7"/>',
    "down": '<path d="m5 9 7 7 7-7"/>',
    "bookmark": '<path d="M7 4h10v16l-5-3.5L7 20Z"/>',
    "download": '<path d="M12 4v11m0 0-4-4m4 4 4-4M5 19h14"/>',
    "sort": '<path d="M4 7h16M7 12h10M10 17h4"/>',
    "grid": '<rect x="4" y="4" width="6.5" height="6.5" rx="1"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1"/>',
    "calendar": '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8.5 3v4M15.5 3v4"/>',
    "contents": '<path d="M5 6h1.5M10 6h9M5 12h1.5M10 12h9M5 18h1.5M10 18h9"/>',
    "share": '<path d="M12 15V4m0 0L8.5 7.5M12 4l3.5 3.5M6 11v8h12v-8"/>',
    "note": '<path d="m5 19 1-4L16 5l3 3L9 18Z"/><path d="m14 7 3 3"/>',
    "highlight": '<path d="m9 14 7.5-9 3 2.5-7.5 9z"/><path d="m9 14-2 4.5 5-2M4 20h16"/>',
    "copy": '<rect x="8" y="8" width="11" height="12" rx="1.5"/><path d="M5 16V5.5A1.5 1.5 0 0 1 6.5 4H15"/>',
    "check": '<path d="m5 12.5 4.5 4.5L19 7"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "close": '<path d="m6 6 12 12M18 6 6 18"/>',
    "today": '<path d="M12 3c-1.6 2-2.4 3.4-2.4 4.6a2.4 2.4 0 0 0 4.8 0C14.4 6.4 13.6 5 12 3Z"/><path d="M9.5 11h5v10h-5z"/><path d="M7 21h10"/>',
    "library": '<path d="M4 4h4v16H4zM10 4h4v16h-4z"/><path d="m14 5 3.6-1 3 15.4-3.6 1z"/>',
    "prayers": '<path d="M5 4h10a3 3 0 0 1 3 3v14H8a3 3 0 0 1-3-3Z"/><path d="M11.5 8v6M9.2 10.2h4.6"/>',
    "notebook": '<path d="M7 3h11v18H7a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1Z"/><path d="M4 7.5h3.5M4 12h3.5M4 16.5h3.5M11 8h4M11 12h4"/>',
}


def ic(name, color=SEC, size=20):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{color}" '
            f'stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{PATHS[name]}</svg>')


def cover(w, h, bg, mark, size=None, title=None):
    """A cloth-bound book drawn in type: a ground, an inner gold rule, a monogram."""
    size = size or max(13, int(w * 0.34))
    inner = (f'<span style="font-family:Cinzel,serif;font-size:{size}px;line-height:1;color:{GOLD}">{mark}</span>')
    if title:
        inner += (f'<span style="width:18px;height:1px;background:{HAIR}"></span>'
                  f'<span style="font-family:Cinzel,serif;font-size:10px;line-height:14px;letter-spacing:1.5px;'
                  f'font-weight:600;color:{GOLDL};text-align:center;text-transform:uppercase">{title}</span>')
    return (f'<div aria-hidden="true" style="flex:none;width:{w}px;height:{h}px;box-sizing:border-box;border-radius:4px;'
            f'background:{bg};padding:3px;box-shadow:0 6px 14px rgba(0,0,0,0.5)">'
            f'<div style="width:100%;height:100%;box-sizing:border-box;border:1px solid {HAIR};border-radius:2px;'
            f'display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;padding:4px">{inner}</div></div>')


def thread(pct, width="100%"):
    return (f'<div aria-hidden="true" style="width:{width};height:2px;border-radius:1px;background:{RULE}">'
            f'<div style="width:{pct}%;height:2px;border-radius:1px;background:{GOLD}"></div></div>')


TABS = [("Today", "today", "Main.dc.html"), ("Library", "library", "Library.dc.html"),
        ("Search", "search", "Search.dc.html"), ("Prayers", "prayers", "#"),
        ("Notebook", "notebook", "Notebook.dc.html")]


def tabbar(active):
    out = ['<nav aria-label="Tabs" style="position:absolute;left:0;right:0;bottom:0;height:84px;box-sizing:border-box;'
           'padding:10px 8px 0;display:flex;background:linear-gradient(180deg,rgba(5,5,9,0.9) 0%,#050509 40%);'
           f'border-top:1px solid {RULE}">']
    for label, icon, href in TABS:
        on = label == active
        col = GOLD if on else SEC
        cur = ' aria-current="page"' if on else ''
        out.append(f'<a href="{href}"{cur} style="flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;'
                   f'min-height:44px;color:{col};font-family:Cinzel,serif;font-size:10px;letter-spacing:1px">'
                   f'{ic(icon, col, 24)}<span>{label}</span></a>')
    out.append('</nav>')
    return ''.join(out)


def page(title, body, script_state=""):
    return f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Cinzel:wght@400;600&amp;family=EB+Garamond:ital,wght@0,400;0,500;0,600;1,400;1,500&amp;display=swap">
<style>
body{{margin:0;background:#050509}}
a{{color:#C9B98F;text-decoration:none}}a:hover{{color:#F3D89A}}
button{{font:inherit;color:inherit;background:none;border:0;padding:0;cursor:pointer}}
.k{{font-family:Cinzel,serif;font-size:10px;line-height:14px;font-weight:600;letter-spacing:2.5px;text-transform:uppercase;color:#E3BC5B}}
.t{{font-family:Cinzel,serif;font-weight:600;font-size:16px;line-height:21px;color:#F6F1E4}}
.i{{font-style:italic;font-size:14px;line-height:19px;color:#8B8BA5}}
.row{{display:flex;align-items:center;gap:14px;color:#F6F1E4}}
.col{{display:flex;flex-direction:column}}
.rd{{margin:0;font-size:18px;line-height:28px}}
</style>
</helmet>
<div style="width:390px;height:844px;box-sizing:border-box;position:relative;overflow:hidden;background:linear-gradient(180deg,#050509 0%,#0A0A15 45%,#050509 100%);color:#F6F1E4;font-family:'EB Garamond',serif;font-weight:500">
{body}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":390,"height":844}}}}'>
class Component extends DCLogic {{
renderVals() {{ return {{}}; }}
}}
</script>
</body>
</html>
'''


def h1(text, size=26):
    return (f'<h1 style="margin:0;font-family:Cinzel,serif;font-weight:400;font-size:{size}px;line-height:{size+6}px;'
            f'letter-spacing:0.5px">{text}</h1>')


def round_btn(label, icon, href=None, color=GOLD):
    style = (f'width:44px;height:44px;flex:none;display:flex;align-items:center;justify-content:center;'
             f'border-radius:22px;border:1px solid {HAIR}')
    if href:
        return f'<a href="{href}" aria-label="{label}" style="{style}">{ic(icon, color, 18)}</a>'
    return f'<button aria-label="{label}" style="{style}">{ic(icon, color, 18)}</button>'


def plain_btn(label, icon, href=None, color=SEC, size=20):
    style = 'width:44px;height:44px;flex:none;display:flex;align-items:center;justify-content:center'
    if href:
        return f'<a href="{href}" aria-label="{label}" style="{style}">{ic(icon, color, size)}</a>'
    return f'<button aria-label="{label}" style="{style}">{ic(icon, color, size)}</button>'


def chips(items, label):
    out = [f'<div role="group" aria-label="{label}" style="display:flex;gap:8px;margin:0 -24px;padding:0 24px;overflow:hidden">']
    for i, name in enumerate(items):
        if i == 0:
            out.append(f'<button aria-pressed="true" style="flex:none;height:36px;padding:0 16px;border-radius:18px;'
                       f'background:#1E1E2E;border:1px solid {HAIR};color:{GOLDL};font-size:15px">{name}</button>')
        else:
            out.append(f'<button aria-pressed="false" style="flex:none;height:36px;padding:0 16px;border-radius:18px;'
                       f'border:1px solid {RULE};color:{SOFT};font-size:15px">{name}</button>')
    out.append('</div>')
    return ''.join(out)


def segmented(items, label, on=0):
    out = [f'<div role="group" aria-label="{label}" style="display:flex;padding:3px;border-radius:22px;border:1px solid {HAIR}">']
    for i, name in enumerate(items):
        if i == on:
            out.append(f'<button aria-pressed="true" style="flex:1;height:36px;border-radius:18px;background:#1E1E2E;'
                       f'color:{GOLDL};font-family:Cinzel,serif;font-size:11px;letter-spacing:1.5px">{name}</button>')
        else:
            out.append(f'<button aria-pressed="false" style="flex:1;height:36px;border-radius:18px;color:{SEC};'
                       f'font-family:Cinzel,serif;font-size:11px;letter-spacing:1.5px">{name}</button>')
    out.append('</div>')
    return ''.join(out)


OX, FOREST, NAVY, BROWN, PLUM, SLATE = "#4A1F1F", "#1F3A2E", "#1E2A4A", "#44301E", "#3A2340", "#2A2F3A"

# ---------------------------------------------------------------- Today
def today():
    def cont(href, bg, mark, kind, title, place, pct, act=False):
        pill = ''
        if act:
            pill = (f'<span style="align-self:flex-start;height:30px;padding:0 14px;border-radius:15px;display:flex;align-items:center;'
                    f'background:linear-gradient(90deg,{GOLD},{GOLDL});color:#0A0A15;font-family:Cinzel,serif;font-size:10px;'
                    f'font-weight:600;letter-spacing:2px">CONTINUE</span>')
        return (f'<a href="{href}" style="flex:none;width:262px;box-sizing:border-box;padding:14px;display:flex;gap:14px;'
                f'border:1px solid {HAIR};border-radius:16px;background:rgba(21,21,33,0.7);color:{CREAM}">'
                f'{cover(70, 100, bg, mark)}'
                f'<div class="col" style="flex:1;min-width:0;gap:4px;justify-content:space-between">'
                f'<div class="col" style="gap:3px"><span class="k" style="font-size:9px">{kind}</span>'
                f'<span class="t" style="font-size:15px;line-height:19px">{title}</span>'
                f'<span class="i">{place}</span></div>'
                f'<div class="col" style="gap:8px">{thread(pct)}{pill}</div></div></a>')

    def row(href, kind, title, line, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="{href}" class="row" style="min-height:58px;padding:6px 0;box-sizing:border-box;{b}">'
                f'<div class="col" style="flex:1;gap:1px"><span class="k" style="font-size:9px">{kind}</span>'
                f'<span class="t">{title}</span><span class="i">{line}</span></div>{ic("right", SEC, 14)}</a>')

    def later(href, bg, mark, title, line, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="{href}" class="row" style="min-height:60px;padding:6px 0;box-sizing:border-box;{b}">'
                f'{cover(32, 44, bg, mark, 13)}'
                f'<div class="col" style="flex:1;gap:1px"><span class="t" style="font-size:15px">{title}</span>'
                f'<span class="i">{line}</span></div>{ic("bookmark", GOLD, 16)}</a>')

    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:18px">
<header style="display:flex;justify-content:space-between;align-items:flex-start">
<div class="col" style="gap:6px">
<span class="k">Tuesday · 15 December</span>
{h1("Third Week of Advent")}
<span style="display:flex;align-items:center;gap:8px;font-style:italic;font-size:15px;color:#8B8BA5"><span style="width:8px;height:8px;border-radius:4px;background:#6B5480"></span>Feria · violet</span>
</div>
{round_btn("Open the liturgical calendar", "calendar")}
</header>

<section class="col" style="gap:10px">
<h2 class="k" style="margin:0">Continue</h2>
<div style="display:flex;gap:12px;margin:0 -24px;padding:0 24px;overflow:hidden">
{cont("Reader.dc.html", BROWN, "I", "Spiritual classic", "The Imitation of Christ", "Book I · Chapter 3", 12, True)}
{cont("Book.dc.html", NAVY, "S", "Doctor of the Church", "Summa Theologica", "Part I · Question 2", 4)}
</div>
</section>

<section class="col">
<h2 class="k" style="margin:0 0 2px">For today</h2>
{row("Reader.dc.html", "Gospel", "Matthew 21", "The two sons sent into the vineyard")}
{row("Reader.dc.html", "Lesson", "Zephaniah 3", "The city that would not hear")}
{row("Reader.dc.html", "A sermon for the season", "On the Advent of the Lord", "St. Bernard of Clairvaux", True)}
</section>

<section class="col">
<div style="display:flex;justify-content:space-between;align-items:center;min-height:24px"><h2 class="k" style="margin:0">Saved for later</h2><a href="Notebook.dc.html" style="font-size:14px;font-style:italic">See all</a></div>
{later("Book.dc.html", OX, "R", "Rerum Novarum", "Leo XIII · Encyclical")}
{later("Book.dc.html", FOREST, "C", "Homilies on Matthew", "St. John Chrysostom · Sermons", True)}
</section>
</div>
{tabbar("Today")}'''
    return page("Today", body)


# ---------------------------------------------------------------- Library
def library():
    def coll(num, title, line, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="Shelf.dc.html" class="row" style="min-height:56px;padding:4px 0;box-sizing:border-box;{b}">'
                f'<span style="width:30px;font-family:Cinzel,serif;font-size:13px;color:{GOLD};text-align:center">{num}</span>'
                f'<span class="col" style="flex:1;gap:1px"><span class="t">{title}</span><span class="i">{line}</span></span>'
                f'{ic("right", SEC, 14)}</a>')

    def recent(bg, mark, title, pct=None):
        t = thread(pct) if pct else '<div style="height:2px"></div>'
        return (f'<a href="Book.dc.html" aria-label="{title}" class="col" style="flex:none;width:84px;gap:8px">'
                f'{cover(84, 118, bg, mark, 22)}{t}</a>')

    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:14px">
<header style="display:flex;justify-content:space-between;align-items:flex-end">
<div class="col" style="gap:6px"><span class="k">Catholic Library</span>{h1("Library")}</div>
{round_btn("Books on this device", "download")}
</header>
<a href="Search.dc.html" style="display:flex;align-items:center;gap:10px;height:44px;padding:0 16px;border-radius:22px;border:1px solid {HAIR};background:rgba(21,21,33,0.7);color:{SEC};font-size:16px">
{ic("search", SEC, 16)}<span>Search a word, a verse, a saint</span></a>
{chips(["All", "Scripture", "Books", "Sermons", "Letters", "Prayers"], "Kind of writing")}

<section class="col" style="gap:10px">
<div style="display:flex;justify-content:space-between;align-items:center"><h2 class="k" style="margin:0">Lately opened</h2><a href="Notebook.dc.html" style="font-size:14px;font-style:italic">Your shelves</a></div>
<div style="display:flex;gap:12px;margin:0 -24px;padding:0 24px;overflow:hidden">
{recent(BROWN, "I", "The Imitation of Christ", 12)}
{recent(NAVY, "S", "Summa Theologica", 4)}
{recent(PLUM, "D", "Douay-Rheims Bible", 38)}
{recent(OX, "C", "Confessions of St. Augustine")}
{recent(FOREST, "T", "True Devotion to Mary")}
</div>
</section>

<section class="col" style="gap:6px">
{segmented(["SUBJECT", "AUTHOR", "CENTURY", "SEASON"], "Browse by")}
<nav aria-label="Collections" class="col">
{coll("I", "Holy Scripture", "Douay-Rheims beside the Latin Vulgate")}
{coll("II", "Fathers of the Church", "Augustine, Chrysostom, Jerome")}
{coll("III", "Doctors of the Church", "Aquinas, Bernard, Teresa of Avila")}
{coll("IV", "Councils and Popes", "Decrees, encyclicals and letters")}
{coll("V", "Spiritual Classics", "The Imitation, True Devotion and more", True)}
</nav>
</section>
</div>
{tabbar("Library")}'''
    return page("Library", body)


# ---------------------------------------------------------------- Shelf
def shelf():
    def book(bg, mark, title, author, shape, pct=None, saved=False, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        tail = ic("bookmark", GOLD, 16) if saved else ic("right", SEC, 14)
        t = f'<div style="margin-top:5px">{thread(pct, "120px")}</div>' if pct else ''
        return (f'<a href="Book.dc.html" class="row" style="min-height:70px;padding:7px 0;box-sizing:border-box;{b}">'
                f'{cover(38, 54, bg, mark, 14)}'
                f'<div class="col" style="flex:1;gap:1px"><span class="t">{title}</span>'
                f'<span class="i">{author} · {shape}</span>{t}</div>{tail}</a>')

    body = f'''
<div style="padding:52px 24px 0;display:flex;flex-direction:column;gap:12px">
<div style="display:flex;justify-content:space-between;align-items:center;margin:0 -12px">
<a href="Library.dc.html" style="display:flex;align-items:center;gap:2px;min-height:44px;padding:0 8px;font-size:16px">{ic("left", SOFT, 18)}Library</a>
<div style="display:flex">{plain_btn("Search this shelf", "search", "Search.dc.html", SOFT)}{plain_btn("Show as covers", "grid", None, SOFT)}</div>
</div>
<header class="col" style="gap:6px">
<span class="k">Collection V</span>
{h1("Spiritual Classics")}
<span class="i" style="font-size:15px">Books of counsel on prayer and the inner life</span>
</header>
{chips(["All", "Begun", "Saved", "On this device"], "Show")}
<div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid {HAIR};min-height:44px">
<span class="k">By author, A to Z</span>
<button aria-label="Change the order" style="display:flex;align-items:center;gap:6px;min-height:44px;color:{SOFT};font-size:15px">{ic("sort", SOFT, 18)}Order</button>
</div>
<div class="col" style="margin-top:-12px">
{book(OX, "C", "Confessions", "St. Augustine", "Thirteen books")}
{book(SLATE, "D", "Introduction to the Devout Life", "St. Francis de Sales", "Five parts", None, True)}
{book(NAVY, "N", "Dark Night of the Soul", "St. John of the Cross", "Two books")}
{book(FOREST, "T", "True Devotion to Mary", "St. Louis de Montfort", "A treatise")}
{book(PLUM, "C", "The Interior Castle", "St. Teresa of Avila", "Seven mansions")}
{book(BROWN, "I", "The Imitation of Christ", "Thomas à Kempis", "Four books", 12, False, True)}
</div>
</div>
{tabbar("Library")}'''
    return page("A shelf: Spiritual Classics", body)


# ---------------------------------------------------------------- Book
def book():
    def chap(n, title, state=None, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        col = GOLDL if state == "here" else CREAM
        tail = ''
        if state == "read":
            tail = f'<span role="img" aria-label="Read">{ic("check", SOFT, 14)}</span>'
        if state == "here":
            tail = f'<span class="k" style="font-size:9px">You are here</span>'
        return (f'<a href="Reader.dc.html" class="row" style="min-height:44px;gap:10px;padding:0 0 0 30px;{b}color:{col}">'
                f'<span style="width:22px;font-family:Cinzel,serif;font-size:13px;color:{GOLD}">{n}</span>'
                f'<span style="flex:1;font-size:16px;line-height:21px">{title}</span>{tail}</a>')

    def part(num, title, open_=False, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        exp = "true" if open_ else "false"
        return (f'<button aria-expanded="{exp}" class="row" style="width:100%;min-height:48px;text-align:left;{b}">'
                f'<span style="width:16px;display:flex">{ic("down" if open_ else "right", GOLD, 14)}</span>'
                f'<span class="col" style="flex:1"><span class="k" style="font-size:9px">Book {num}</span>'
                f'<span class="t" style="font-size:15px;line-height:20px">{title}</span></span></button>')

    body = f'''
<div style="padding:52px 24px 0;display:flex;flex-direction:column;gap:12px">
<div style="display:flex;justify-content:space-between;align-items:center;margin:0 -12px">
<a href="Shelf.dc.html" style="display:flex;align-items:center;gap:2px;min-height:44px;padding:0 8px;font-size:16px">{ic("left", SOFT, 18)}Spiritual Classics</a>
<div style="display:flex">{plain_btn("Save to a shelf", "bookmark", None, SOFT)}{plain_btn("Keep on this device", "download", None, SOFT)}{plain_btn("Share", "share", None, SOFT)}</div>
</div>
<header style="display:flex;gap:16px;align-items:center">
{cover(86, 122, BROWN, "I", 24, "Imitation of Christ")}
<div class="col" style="flex:1;gap:5px">
<span class="k">Spiritual classic</span>
{h1("The Imitation of Christ", 21)}
<span class="i" style="font-size:15px">Thomas à Kempis · De Imitatione Christi</span>
<span style="font-size:14px;line-height:19px;color:{SOFT}">English with the Latin beside it</span>
</div>
</header>
<a href="Reader.dc.html" style="display:flex;flex-direction:column;align-items:center;justify-content:center;min-height:52px;border-radius:26px;background:linear-gradient(90deg,{GOLD},{GOLDL});color:#0A0A15;box-shadow:0 0 18px rgba(227,188,91,0.3)">
<span style="font-family:Cinzel,serif;font-size:13px;letter-spacing:2.5px;font-weight:600">CONTINUE</span>
<span style="font-size:13px;font-style:italic;line-height:15px">Book I, Chapter 3</span></a>
{segmented(["CONTENTS", "HIGHLIGHTS", "ABOUT"], "Show")}
<nav aria-label="Contents" class="col" style="margin-top:-6px">
{part("I", "Useful admonitions for a spiritual life", True)}
{chap(1, "Of the imitation of Christ", "read")}
{chap(2, "Of having a humble opinion of oneself", "read")}
{chap(3, "Of the doctrine of truth", "here")}
{chap(4, "Of prudence in our actions")}
{part("II", "Admonitions concerning interior things")}
{part("III", "Of internal consolation")}
{part("IV", "Of the Blessed Sacrament", False, True)}
</nav>
</div>
{tabbar("Library")}'''
    return page("A book and its contents", body)


# ---------------------------------------------------------------- Search
def search():
    hit = lambda w: f'<mark style="background:rgba(227,188,91,0.22);color:{GOLDL};border-radius:2px;padding:0 1px">{w}</mark>'

    def group(title):
        return (f'<div style="display:flex;justify-content:space-between;align-items:center;min-height:30px;'
                f'border-bottom:1px solid {HAIR}"><h2 class="k" style="margin:0">{title}</h2>'
                f'<a href="#" style="font-size:14px;font-style:italic">See all</a></div>')

    def res(ref, text, src=None, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        s = f'<span class="i">{src}</span>' if src else ''
        return (f'<a href="Reader.dc.html" class="col" style="gap:2px;padding:9px 0;{b}color:{CREAM}">'
                f'<span class="t" style="font-size:15px">{ref}</span>{s}'
                f'<span style="font-size:15px;line-height:21px;color:#D9D3C4">{text}</span></a>')

    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:12px">
<h1 style="position:absolute;left:-9999px">Search the library</h1>
<div style="display:flex;align-items:center;gap:12px">
<label style="flex:1;min-width:0;box-sizing:border-box;display:flex;align-items:center;gap:10px;height:44px;padding:0 6px 0 16px;border-radius:22px;border:1px solid {GOLD};background:rgba(21,21,33,0.7)">
{ic("search", GOLD, 16)}<span style="position:absolute;left:-9999px">Search the library</span>
<input value="humble" style="flex:1;min-width:0;background:none;border:0;outline:none;color:{CREAM};font-family:'EB Garamond',serif;font-size:17px">
<button aria-label="Clear" style="width:28px;height:44px;display:flex;align-items:center;justify-content:center">{ic("close", SEC, 14)}</button></label>
<a href="Library.dc.html" style="flex:none;min-height:44px;display:flex;align-items:center;font-size:16px">Cancel</a>
</div>
{chips(["Everything", "Scripture", "Books", "Prayers", "Your notes"], "Search in")}

<section class="col">
{group("Holy Scripture")}
{res("Matthew 11:29", f"Take up my yoke upon you, and learn of me, because I am meek, and {hit('humble')} of heart.")}
{res("James 4:6", f"God resisteth the proud, and giveth grace to the {hit('humble')}.", None, True)}
</section>

<section class="col">
{group("Books")}
{res("Of having a humble opinion of oneself", f"Indeed an {hit('humble')} husbandman that serveth God is better than a proud philosopher.", "The Imitation of Christ · Book I, Chapter 2")}
{res("Of humility", f"Every one that exalteth himself shall be {hit('humble')}d, and he that humbleth himself shall be exalted.", "The Rule of St. Benedict · Chapter 7", True)}
</section>

<section class="col">
{group("Prayers")}
{res("Litany of the Sacred Heart", f"Jesus, meek and {hit('humble')} of heart, make our hearts like unto Thine.", "Litanies", True)}
</section>
</div>
{tabbar("Search")}'''
    return page("Search across the library", body)


# ---------------------------------------------------------------- Reader (three states)
def reader_text(mode):
    sel = lambda s: s
    hl = (f'<span style="background:rgba(227,188,91,0.2);border-bottom:1px solid {GOLD}">He to whom the Eternal Word speaketh is '
          f'delivered from a multitude of opinions.</span>')
    folly = "It is a great folly for us to neglect things profitable and necessary,"
    if mode == "select":
        folly = (f'<span style="background:rgba(143,169,216,0.38);border-left:2px solid #8FA9D8;border-right:2px solid #8FA9D8">{folly}</span>')
    return f'''
<article class="col" style="gap:14px;padding:0 24px">
<header class="col" style="gap:6px;align-items:center;text-align:center;padding:10px 0 6px">
<span class="k">Book I · Chapter III</span>
{h1("Of the doctrine of truth", 22)}
</header>
<p class="rd"><span aria-hidden="true" style="float:left;font-family:Cinzel,serif;font-size:58px;line-height:50px;padding:4px 4px 0 0;color:{GOLD}">H</span><span style="position:absolute;left:-9999px">H</span>appy is he whom truth teacheth by itself, not by figures and words that pass, but as it is in itself. Our opinion and our sense often deceive us, and discover but little.</p>
<p class="rd">What signifies making a great dispute about hidden and obscure things which we shall not be reproved in the judgment for having been ignorant of? {folly} and willingly to busy ourselves about those which are curious and hurtful. We have eyes and see not.</p>
<p class="rd">And what need we concern ourselves about questions of philosophy? {hl} From one Word are all things, and all things speak this one; and this is the Beginning which also speaks to us.</p>
<p class="rd">Without Him no man understandeth or judgeth rightly.</p>
</article>'''


def reader_top():
    return f'''
<div style="padding:52px 12px 0;display:flex;justify-content:space-between;align-items:center">
{plain_btn("Back to the book", "left", "Book.dc.html", SOFT)}
<span class="k" style="color:{SOFT}">The Imitation of Christ</span>
<div style="display:flex">
<a href="ReaderSettings.dc.html" aria-label="Text and page" style="width:44px;height:44px;display:flex;align-items:center;justify-content:center;font-family:Cinzel,serif;font-size:15px;color:{SOFT}">Aa</a>
{plain_btn("Bookmark this page", "bookmark", None, SOFT)}
</div>
</div>'''


def reader_foot():
    return f'''
<div style="position:absolute;left:0;right:0;bottom:0;height:96px;box-sizing:border-box;padding:22px 12px 0;background:linear-gradient(180deg,rgba(5,5,9,0) 0%,#050509 34%)">
<div style="padding:0 12px">{thread(12)}</div>
<div style="display:flex;justify-content:space-between;align-items:center">
{plain_btn("Chapter before", "left", None, SOFT, 16)}
<a href="Book.dc.html" style="display:flex;align-items:center;gap:8px;min-height:44px">{ic("contents", SOFT, 16)}<span class="k" style="color:{SOFT}">Chapter 3 of 25</span></a>
{plain_btn("Chapter after", "right", None, SOFT, 16)}
</div>
</div>'''


def reader():
    return page("Reading a chapter", reader_top() + reader_text("read") + reader_foot())


def reader_select():
    def act(label, icon):
        return (f'<button style="flex:1;min-height:56px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:4px;'
                f'color:{CREAM};font-size:13px">{ic(icon, GOLD, 18)}{label}</button>')
    bar = f'''
<div role="toolbar" aria-label="For the chosen words" style="position:absolute;left:24px;right:24px;top:300px;display:flex;border-radius:16px;border:1px solid {HAIR};background:#1E1E2E;box-shadow:0 12px 30px rgba(0,0,0,0.6)">
{act("Highlight", "highlight")}{act("Note", "note")}{act("Copy", "copy")}{act("Share", "share")}{act("Latin", "contents")}
</div>'''
    return page("Choosing words to keep", reader_top() + reader_text("select") + bar + reader_foot())


def reader_settings():
    def line(label, control, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<div style="display:flex;align-items:center;justify-content:space-between;gap:16px;min-height:60px;{b}">'
                f'<span style="font-size:17px">{label}</span>{control}</div>')

    def seg(items, on, label):
        out = [f'<div role="group" aria-label="{label}" style="display:flex;padding:3px;border-radius:22px;border:1px solid {HAIR}">']
        for i, name in enumerate(items):
            st = f'background:#1E1E2E;color:{GOLDL}' if i == on else f'color:{SEC}'
            out.append(f'<button aria-pressed="{"true" if i == on else "false"}" style="height:38px;padding:0 14px;border-radius:19px;{st};font-size:15px">{name}</button>')
        out.append('</div>')
        return ''.join(out)

    def sw(bg, name, on=False):
        ring = f'border:2px solid {GOLD}' if on else f'border:1px solid {HAIR}'
        return (f'<button aria-pressed="{"true" if on else "false"}" aria-label="{name}" style="width:44px;height:44px;display:flex;align-items:center;justify-content:center">'
                f'<span style="width:30px;height:30px;box-sizing:border-box;border-radius:15px;background:{bg};{ring}"></span></button>')

    size = (f'<div style="display:flex;align-items:center;gap:12px;flex:1;max-width:220px">'
            f'<span aria-hidden="true" style="font-size:14px;color:{SOFT}">A</span>'
            f'<div style="flex:1;position:relative;height:44px;display:flex;align-items:center">'
            f'<div style="width:100%;height:2px;background:{RULE}"><div style="width:45%;height:2px;background:{GOLD}"></div></div>'
            f'<span style="position:absolute;left:45%;margin-left:-11px;width:22px;height:22px;border-radius:11px;background:{CREAM};box-shadow:0 2px 6px rgba(0,0,0,0.6)"></span>'
            f'<input type="range" aria-label="Text size" min="1" max="7" value="4" style="position:absolute;inset:0;width:100%;opacity:0;margin:0"></div>'
            f'<span aria-hidden="true" style="font-size:24px;color:{SOFT}">A</span></div>')
    themes = f'<div style="display:flex;gap:2px;margin-right:-7px">{sw("#0A0A15", "Candlelit", True)}{sw("#17284E", "Marian Blue")}{sw("#29294A", "Midnight")}</div>'
    switch = (f'<button role="switch" aria-checked="false" aria-label="Latin beside the English" style="width:52px;height:44px;display:flex;align-items:center">'
              f'<span style="width:52px;height:30px;box-sizing:border-box;border-radius:15px;background:#151521;border:1px solid {HAIR};display:flex;align-items:center;justify-content:flex-start;padding:0 3px">'
              f'<span style="width:22px;height:22px;border-radius:11px;background:{SEC}"></span></span></button>')
    sheet = f'''
<div aria-hidden="true" style="position:absolute;inset:0;background:rgba(5,5,9,0.62)"></div>
<section aria-label="Text and page" style="position:absolute;left:0;right:0;bottom:0;box-sizing:border-box;padding:10px 24px 30px;border-radius:24px 24px 0 0;background:#050509;border-top:1px solid {HAIR};display:flex;flex-direction:column">
<span aria-hidden="true" style="align-self:center;width:36px;height:4px;border-radius:2px;background:{HAIR}"></span>
<div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0 6px">
<div class="col" style="gap:4px"><span class="k">Reading</span><h2 style="margin:0;font-family:Cinzel,serif;font-weight:400;font-size:22px;line-height:28px">Text and page</h2></div>
<a href="Reader.dc.html" aria-label="Close" style="width:44px;height:44px;margin-right:-12px;display:flex;align-items:center;justify-content:center">{ic("close", SOFT, 18)}</a>
</div>
{line("Size", size)}
{line("Lines", seg(["Close", "Even", "Open"], 1, "Line spacing"))}
{line("Page", seg(["Scroll", "Turn pages"], 0, "Page movement"))}
{line("Theme", themes)}
{line("Latin beside the English", switch, True)}
</section>'''
    return page("Text and page settings", reader_top() + reader_text("read") + reader_foot() + sheet)


# ---------------------------------------------------------------- Notebook
def notebook():
    def kept(text, src, date, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="Reader.dc.html" class="col" style="gap:4px;padding:12px 0;color:{CREAM}">'
                f'<span style="font-size:16px;line-height:22px">{text}</span>'
                f'<span class="i">{src} · {date}</span></a>'
                + ('' if last else f'<div style="height:1px;background:{RULE}"></div>'))

    def shelf_row(title, line, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="Shelf.dc.html" class="row" style="min-height:52px;padding:3px 0;box-sizing:border-box;{b}">'
                f'<span style="width:22px;display:flex;justify-content:center">{ic("bookmark", GOLD, 16)}</span>'
                f'<span class="col" style="flex:1;gap:1px"><span class="t" style="font-size:15px">{title}</span><span class="i">{line}</span></span>'
                f'{ic("right", SEC, 14)}</a>')

    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:14px">
<header style="display:flex;justify-content:space-between;align-items:flex-end">
<div class="col" style="gap:6px"><span class="k">What you have kept</span>{h1("Notebook")}</div>
{round_btn("Search your notebook", "search", "Search.dc.html")}
</header>
{segmented(["HIGHLIGHTS", "NOTES", "BOOKMARKS"], "Show")}

<figure style="margin:0;padding:20px;border:1px solid {HAIR};border-radius:16px;background:radial-gradient(120% 90% at 50% 0%,rgba(227,188,91,0.10) 0%,rgba(23,23,42,0.6) 55%,rgba(10,10,21,0) 100%);display:flex;flex-direction:column;gap:10px;align-items:center;text-align:center">
<span class="k">One to return to</span>
<blockquote style="margin:0;font-style:italic;font-size:18px;line-height:26px">If thou wilt receive profit, read with humility, simplicity, and faith, and seek not at any time the fame of being learned.</blockquote>
<figcaption style="font-size:14px;color:{SOFT}">The Imitation of Christ · Book I, Chapter 5</figcaption>
</figure>

<section class="col">
<div style="display:flex;justify-content:space-between;align-items:center;min-height:24px"><h2 class="k" style="margin:0">Lately kept</h2><a href="#" style="font-size:14px;font-style:italic">By book</a></div>
{kept("Thou hast made us for Thyself, and our heart is restless, until it repose in Thee.", "Confessions · Book I", "12 December")}
{kept("Thy word is a lamp to my feet, and a light to my paths.", "Psalm 118:105", "9 December", True)}
</section>

<section class="col">
<div style="display:flex;justify-content:space-between;align-items:center;min-height:30px"><h2 class="k" style="margin:0">Your shelves</h2>
<button style="display:flex;align-items:center;gap:6px;min-height:44px;color:{SOFT};font-size:15px">{ic("plus", SOFT, 16)}New shelf</button></div>
{shelf_row("Saved for later", "Rerum Novarum, Homilies on Matthew")}
{shelf_row("Advent reading", "Sermons of St. Bernard, Isaias", True)}
</section>
</div>
{tabbar("Notebook")}'''
    return page("Notebook: highlights and shelves", body)


FILES = [
    ("Main.dc.html", "Today", today),
    ("Library.dc.html", "Library", library),
    ("Shelf.dc.html", "A shelf", shelf),
    ("Book.dc.html", "A book and its contents", book),
    ("Search.dc.html", "Search across the library", search),
    ("Reader.dc.html", "Reading", reader),
    ("ReaderSelect.dc.html", "Choosing words to keep", reader_select),
    ("ReaderSettings.dc.html", "Text and page", reader_settings),
    ("Notebook.dc.html", "Notebook", notebook),
]

boards, order = {}, []
for i, (name, title, fn) in enumerate(FILES):
    with open(os.path.join(P, name), "w") as f:
        f.write(fn())
    rowi, coli = (0, i) if i < 5 else (1, i - 5)
    boards[name] = {"x": coli * 470, "y": rowi * 1264, "w": 390, "h": 844, "title": title, "radius": 44, "is_interactive": True}
    order.append(name)

index = {
    "v": 3, "createdOnFiles": {"v": 1, "at": "2026-12-15T22:40:00Z"},
    "title": "Catholic Library: reader redesign",
    "launch": {"view": "canvas"}, "pages": [], "boards": boards, "order": order,
    "notes": {
        "find": {"x": 0, "y": -300, "text": "Find: today, the library, a shelf, a book, search", "kind": "title1", "maxW": 2270},
        "read": {"x": 0, "y": 964, "text": "Read and keep: the page, choosing words, settings, notebook", "kind": "title1", "maxW": 1800},
        "assume": {"x": 1880, "y": 1264, "w": 390, "fill": "gray",
                   "text": "Working assumptions. Candlelit theme, Cinzel and EB Garamond, one filled gold act per screen, ruled ledgers. "
                           "Five tabs: Today, Library, Search, Prayers, Notebook. Scripture sits in the Library and the calendar opens from Today. "
                           "Progress is a gold thread and a place (Chapter 3 of 25), never a percentage or minutes left, to keep the Lumen Viae rule. "
                           "Covers are drawn in type until real ones exist. Sample passages need checking against the source texts."},
    },
    "designSystems": [{"title": "Lumen Viae", "namespace": "lumen-viae", "artifact": "87b64ee0-9a6a-4987-ad4b-6a3994c50404",
                       "version": None, "copiedAt": "2026-12-15T22:40:00Z"}],
}
with open(os.path.join(P, "canvas.json"), "w") as f:
    json.dump(index, f, indent=1)
print("ok", len(FILES))
