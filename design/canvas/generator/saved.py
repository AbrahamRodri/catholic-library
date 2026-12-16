#!/usr/bin/env python3
"""Three options for the Saved page. Usage: saved.py <out> <index.json>"""
import json, os, sys

OUT, INDEX = sys.argv[1], sys.argv[2]
here = os.path.dirname(os.path.abspath(__file__))
exec(open(os.path.join(here, "build.py")).read().split("FILES = [")[0])
exec(open(os.path.join(here, "bare.py")).read().split("src = open(")[1].split("\n", 2)[2].split("NEW = [")[0])
P = os.path.join(OUT, "project")
R = "BareReader.dc.html"


def head(kicker):
    return (f'<header style="display:flex;justify-content:space-between;align-items:flex-end">'
            f'<div class="col" style="gap:6px"><span class="k">{kicker}</span>{h1("Saved")}</div>'
            f'<button style="min-height:44px;font-size:16px;color:{SOFT}">Edit</button></header>')


def sec(title):
    return f'<h2 class="k" style="margin:0;padding:14px 0 6px;border-bottom:1px solid {HAIR}">{title}</h2>'


def opt_a():
    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:14px">
{head("Newest first")}
<a href="{R}" style="display:flex;align-items:center;gap:14px;padding:14px 16px;border:1px solid {HAIR};border-radius:16px;color:{CREAM}">
<span class="col" style="flex:1;gap:1px"><span class="k" style="font-size:9px">Where you left off</span><span class="t">The Imitation of Christ</span><span class="i">Book I, Chapter 3</span></span>
<span style="height:36px;padding:0 16px;border-radius:18px;display:flex;align-items:center;background:linear-gradient(90deg,{GOLD},{GOLDL});color:#0A0A15;font-family:Cinzel,serif;font-size:10px;font-weight:600;letter-spacing:2px">CONTINUE</span></a>
<nav aria-label="Bookmarks" class="col" style="margin-top:-8px">
{sec("Today")}
{ledger(R, "Of reading the Holy Scriptures", "The Imitation of Christ · Book I, Chapter 5", True)}
{sec("This week")}
{ledger(R, "Psalm 118", "Holy Scripture")}
{ledger(R, "Litany of the Sacred Heart", "Prayers", True)}
{sec("Earlier")}
{ledger(R, "Matthew 11", "Holy Scripture")}
{ledger(R, "Confessions, Book I", "St. Augustine", True)}
</nav>
</div>
{tabs3("Saved")}'''
    return page("Saved, option A: one list by date", body)


def opt_b():
    def place(title, here_=False, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        tail = f'<span class="k" style="font-size:9px">Left off here</span>' if here_ else ic("right", SEC, 14)
        col = GOLDL if here_ else CREAM
        return (f'<a href="{R}" class="row" style="min-height:48px;{b}color:{col}">'
                f'<span style="width:16px;display:flex">{ic("bookmark", GOLD, 14)}</span>'
                f'<span style="flex:1;font-size:17px;line-height:22px">{title}</span>{tail}</a>')

    def group(title, line):
        return (f'<div style="display:flex;justify-content:space-between;align-items:baseline;padding:16px 0 6px;border-bottom:1px solid {HAIR}">'
                f'<h2 class="t" style="margin:0">{title}</h2><span class="i">{line}</span></div>')
    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:6px">
{head("By book")}
<nav aria-label="Bookmarks" class="col">
{group("The Imitation of Christ", "Thomas à Kempis")}
{place("Book I, Chapter 3", True)}
{place("Book I, Chapter 5", False, True)}
{group("Holy Scripture", "Douay-Rheims")}
{place("Psalm 118")}
{place("Matthew 11")}
{place("Matthew 21", True, True)}
{group("Confessions", "St. Augustine")}
{place("Book I", False, True)}
{group("Prayers", "")}
{place("Litany of the Sacred Heart", False, True)}
</nav>
</div>
{tabs3("Saved")}'''
    return page("Saved, option B: grouped by book", body)


def opt_c():
    def entry(text, src, last=False):
        b = '' if last else f'border-bottom:1px solid {RULE};'
        return (f'<a href="{R}" class="col" style="gap:5px;padding:13px 0;{b}color:{CREAM}">'
                f'<span style="font-size:17px;line-height:24px">{text}</span>'
                f'<span class="i">{src}</span></a>')
    body = f'''
<div style="padding:56px 24px 0;display:flex;flex-direction:column;gap:14px">
{head("The words you marked")}
{chips(["All", "Scripture", "Books", "Prayers"], "Show")}
<a href="{R}" class="row" style="min-height:48px;border-top:1px solid {HAIR};border-bottom:1px solid {HAIR};margin-bottom:-14px">
<span style="flex:1;font-size:16px"><span class="k" style="margin-right:10px">Continue</span>The Imitation of Christ, I · 3</span>{ic("right", GOLD, 14)}</a>
<nav aria-label="Bookmarks" class="col">
{entry("If thou wilt receive profit, read with humility, simplicity, and faith.", "The Imitation of Christ · Book I, Chapter 5")}
{entry("Thy word is a lamp to my feet, and a light to my paths.", "Psalm 118:105")}
{entry("Jesus, meek and humble of heart, make our hearts like unto Thine.", "Litany of the Sacred Heart")}
{entry("Take up my yoke upon you, and learn of me, because I am meek, and humble of heart.", "Matthew 11:29")}
{entry("Thou hast made us for Thyself, and our heart is restless, until it repose in Thee.", "Confessions · Book I", True)}
</nav>
</div>
{tabs3("Saved")}'''
    return page("Saved, option C: with the words", body)


NEW = [("SavedA.dc.html", "A · One list by date", opt_a), ("SavedB.dc.html", "B · Grouped by book", opt_b),
       ("SavedC.dc.html", "C · With the words", opt_c)]
idx = json.load(open(INDEX))
for i, (name, title, fn) in enumerate(NEW):
    open(os.path.join(P, name), "w").write(fn())
    idx["boards"][name] = {"x": i * 470, "y": 0, "w": 390, "h": 844, "title": title, "page": "saved", "radius": 44, "is_interactive": True}
    if name not in idx["order"]:
        idx["order"].append(name)
if not any(p["id"] == "saved" for p in idx["pages"]):
    idx["pages"].append({"id": "saved", "name": "Saved options"})
idx["launch"] = {"view": "canvas", "page": "saved"}
idx["notes"]["savedtitle"] = {"x": 0, "y": -300, "text": "Saved: three ways to lay it out", "kind": "title1", "maxW": 1330, "page": "saved"}
if "noteOrder" in idx and "savedtitle" not in idx["noteOrder"]:
    idx["noteOrder"].append("savedtitle")
json.dump(idx, open(os.path.join(P, "canvas.json"), "w"), indent=1)
print("ok")
