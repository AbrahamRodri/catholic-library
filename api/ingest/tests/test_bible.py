import io
import sqlite3
import zipfile
from pathlib import Path

import pytest

from ingest.books import BOOKS
from ingest.checks import CheckFailed, check_bible
from ingest.cli import read_zip
from ingest.sql import bible_sql

MIGRATIONS = Path(__file__).parents[2] / "worker" / "migrations"


def fake_zip(drop: str | None = None, short: str | None = None) -> bytes:
    """A zip shaped like eBible's: every book, every chapter, two verses each."""
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as z:
        for b in BOOKS:
            if b.code == drop:
                continue
            chapters = b.chapters - 1 if b.code == short else b.chapters
            body = [f"\\id {b.code} test", f"\\h {b.title}"]
            for c in range(1, chapters + 1):
                body += [f"\\c {c}", "\\p", f"\\v 1 {b.title} {c} one.", f"\\v 2 It's {c} two."]
            z.writestr(f"{b.code}.usfm", "\n".join(body))
        z.writestr("FRT.usfm", "\\id FRT front matter\n\\p Preface")
    return buf.getvalue()


def test_reads_all_73_books_and_skips_others():
    books = read_zip(fake_zip())
    assert len(books) == 73
    assert check_bible(books) == []


def test_missing_book_fails():
    with pytest.raises(CheckFailed, match="Tobias: missing"):
        check_bible(read_zip(fake_zip(drop="TOB")))


def test_wrong_chapter_count_fails():
    with pytest.raises(CheckFailed, match="Psalms: expected chapters 1-150"):
        check_bible(read_zip(fake_zip(short="PSA")))


def test_sql_loads_into_the_d1_schema():
    db = sqlite3.connect(":memory:")
    for migration in sorted(MIGRATIONS.glob("*.sql")):
        db.executescript(migration.read_text())
    books = read_zip(fake_zip())
    db.executescript("\n".join(bible_sql(books, "test-1")))
    # Running it twice replaces, never duplicates.
    db.executescript("\n".join(bible_sql(books, "test-2")))
    assert db.execute("SELECT count(*) FROM works WHERE published = 1").fetchone()[0] == 73
    assert db.execute("SELECT count(*) FROM sections").fetchone()[0] == 1334
    assert db.execute("SELECT count(*) FROM passages").fetchone()[0] == 2 * 1334
    version = db.execute("SELECT value FROM meta WHERE key='content_version'").fetchone()[0]
    assert version == "test-2"
    psalm = db.execute(
        "SELECT p.english FROM passages p JOIN sections s ON s.id = p.section "
        "WHERE s.work = 'psalms' AND s.number = 33 AND p.number = 2"
    ).fetchone()[0]
    assert psalm == "It's 33 two."
    hits = db.execute(
        "SELECT count(*) FROM passages_fts WHERE passages_fts MATCH 'apocalypse'"
    ).fetchone()[0]
    assert hits == 22
