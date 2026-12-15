"""ingest: bulk-import the Douay-Rheims into the Catholic Library database.

  uv run ingest bible --zip engDRA_usfm.zip --out build/bible.sql
  uv run ingest bible --download --out build/bible.sql

Then load it:  npx wrangler d1 execute catholic-library --remote --file build/bible.sql
"""

import argparse
import io
import sys
import urllib.request
import zipfile
from pathlib import Path

from .books import ALIASES, BY_CODE
from .checks import CheckFailed, check_bible
from .sql import bible_sql, default_version
from .usfm import Book, parse

EBIBLE_ZIP = "https://ebible.org/Scriptures/engDRA_usfm.zip"


def read_zip(data: bytes) -> dict[str, Book]:
    books: dict[str, Book] = {}
    skipped: list[str] = []
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        for name in sorted(z.namelist()):
            if not name.lower().endswith((".usfm", ".sfm")):
                continue
            book = parse(z.read(name).decode("utf-8-sig"))
            code = ALIASES.get(book.code, book.code)
            if code not in BY_CODE:
                skipped.append(book.code)
                continue
            book.code = code
            books[code] = book
    if skipped:
        print(f"skipped (not among the 73 books): {', '.join(skipped)}", file=sys.stderr)
    return books


def cmd_bible(args: argparse.Namespace) -> int:
    if args.download:
        req = urllib.request.Request(EBIBLE_ZIP, headers={"User-Agent": "catholic-library-ingest"})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
    else:
        data = Path(args.zip).read_bytes()
    books = read_zip(data)
    try:
        warnings = check_bible(books)
    except CheckFailed as e:
        print(f"checks failed, nothing written:\n{e}", file=sys.stderr)
        return 1
    for w in warnings:
        print(f"warning: {w}", file=sys.stderr)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    version = args.version or default_version()
    with out.open("w", encoding="utf-8") as f:
        for statement in bible_sql(books, version):
            f.write(statement + "\n")
    verses = sum(len(v) for b in books.values() for v in b.chapters.values())
    print(f"wrote {out}: {len(books)} books, {verses} verses, content version {version}")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="ingest", description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    sub = parser.add_subparsers(dest="command", required=True)
    bible = sub.add_parser("bible", help="Douay-Rheims from eBible.org USFM")
    src = bible.add_mutually_exclusive_group(required=True)
    src.add_argument("--zip", help="path to engDRA_usfm.zip")
    src.add_argument("--download", action="store_true", help=f"download {EBIBLE_ZIP}")
    bible.add_argument("--out", default="build/bible.sql")
    bible.add_argument("--version", help="content version (default: UTC timestamp)")
    bible.set_defaults(func=cmd_bible)
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
