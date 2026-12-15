"""Checks a parsed Bible must pass before it is written. A failure stops the import."""

from .books import BOOKS
from .usfm import Book


class CheckFailed(Exception):
    pass


def check_bible(books: dict[str, Book]) -> list[str]:
    """Raise CheckFailed on a real problem; return warnings worth reading."""
    problems: list[str] = []
    warnings: list[str] = []
    for meta in BOOKS:
        book = books.get(meta.code)
        if book is None:
            problems.append(f"{meta.title}: missing")
            continue
        numbers = sorted(book.chapters)
        if numbers != list(range(1, meta.chapters + 1)):
            problems.append(
                f"{meta.title}: expected chapters 1-{meta.chapters}, found {len(numbers)}"
            )
        for chapter, verses in book.chapters.items():
            if not verses:
                problems.append(f"{meta.title} {chapter}: no verses")
                continue
            for n, text in verses.items():
                if not text.strip():
                    problems.append(f"{meta.title} {chapter}:{n}: empty")
                if "\\" in text:
                    problems.append(f"{meta.title} {chapter}:{n}: USFM marker left in text")
            expected = list(range(1, max(verses) + 1))
            missing = sorted(set(expected) - set(verses))
            if missing:
                warnings.append(f"{meta.title} {chapter}: no verse {missing}")
    if problems:
        raise CheckFailed("\n".join(problems))
    return warnings
