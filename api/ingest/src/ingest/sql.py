"""Write a parsed Bible as SQL for `wrangler d1 execute --file`.

The file replaces the Douay-Rheims works in one go: delete the old rows, insert the new ones,
record the import in the change log and bump the content version.
"""

import json
from collections.abc import Iterable
from datetime import UTC, datetime

from .books import BOOKS
from .usfm import Book

SOURCE_ID = "dra-1899-ebible"
SOURCE = {
    "id": SOURCE_ID,
    "edition": "Douay-Rheims Bible, Challoner revision (1899 American edition)",
    "translator": "Gregory Martin et al.; revised by Richard Challoner",
    "year": 1899,
    "url": "https://ebible.org/Scriptures/details.php?id=engDRA",
    "licence": "Public domain",
}
COLLECTION = "holy-scripture"


def q(value: object) -> str:
    """Quote a value as an SQL literal."""
    if value is None:
        return "NULL"
    if isinstance(value, int):
        return str(value)
    return "'" + str(value).replace("'", "''") + "'"


def bible_sql(books: dict[str, Book], version: str, actor: str = "ingest") -> Iterable[str]:
    s = SOURCE
    yield (
        "INSERT INTO sources (id, edition, translator, year, url, licence) VALUES "
        f"({q(s['id'])}, {q(s['edition'])}, {q(s['translator'])}, {q(s['year'])}, "
        f"{q(s['url'])}, {q(s['licence'])}) ON CONFLICT(id) DO UPDATE SET "
        "edition=excluded.edition, translator=excluded.translator, year=excluded.year, "
        "url=excluded.url, licence=excluded.licence;"
    )
    counts = {"books": 0, "chapters": 0, "verses": 0}
    for position, meta in enumerate(BOOKS, start=1):
        book = books[meta.code]
        slug = q(meta.slug)
        yield (
            f"DELETE FROM passages WHERE section IN (SELECT id FROM sections WHERE work = {slug});"
        )
        yield f"DELETE FROM sections WHERE work = {slug};"
        yield (
            "INSERT INTO works (slug, collection, title, latin_title, author, source, position, "
            f"published, updated_at) VALUES ({slug}, {q(COLLECTION)}, {q(meta.title)}, "
            f"{q(meta.latin_title)}, NULL, {q(SOURCE_ID)}, {position}, 1, "
            "strftime('%Y-%m-%dT%H:%M:%SZ', 'now')) ON CONFLICT(slug) DO UPDATE SET "
            "collection=excluded.collection, title=excluded.title, "
            "latin_title=excluded.latin_title, source=excluded.source, "
            "position=excluded.position, published=1, updated_at=excluded.updated_at;"
        )
        counts["books"] += 1
        for chapter in sorted(book.chapters):
            yield (
                "INSERT INTO sections (work, number, title, position) VALUES "
                f"({slug}, {chapter}, NULL, {chapter});"
            )
            counts["chapters"] += 1
            section = f"(SELECT id FROM sections WHERE work = {slug} AND number = {chapter})"
            verses = book.chapters[chapter]
            rows = [
                f"({section}, {n}, {q(verses[n])}, NULL, {i})"
                for i, n in enumerate(sorted(verses), start=1)
            ]
            counts["verses"] += len(rows)
            yield (
                "INSERT INTO passages (section, number, english, latin, position) VALUES "
                + ", ".join(rows)
                + ";"
            )
    yield (
        "INSERT INTO change_log (actor, action, target, after, note) VALUES "
        f"({q(actor)}, 'bulk_import', {q(COLLECTION)}, {q(json.dumps(counts))}, "
        f"{q('Douay-Rheims from ' + SOURCE['url'])});"
    )
    yield (
        "INSERT INTO meta (key, value) VALUES ('content_version', "
        f"{q(version)}) ON CONFLICT(key) DO UPDATE SET value = excluded.value;"
    )


def default_version() -> str:
    return datetime.now(UTC).strftime("%Y%m%d.%H%M%S")
