"""A small USFM reader for eBible.org Bible files.

It keeps only what the reader shows: the book code, chapter numbers and verse text. Footnotes,
cross references, headings and introductions are dropped. Character markers such as \\nd or
\\w are unwrapped so their words stay, verbatim.
"""

import re
from dataclasses import dataclass, field

# Notes that are not part of the text: footnotes, endnotes, cross references.
_NOTE = re.compile(r"\\(f|fe|x|ef|ex)\s.*?\\\1\*", re.DOTALL)
# \w word|lemma="..." strong="..."\w*  ->  word
_WORD_ATTRS = re.compile(r"\|[^\\]*?(?=\\\+?\w+\*)")
# Closing character markers: \nd*, \+w*, \add*
_CLOSE = re.compile(r"\\\+?[a-z]+[0-9]*\*")
# Opening character markers inside a line: \nd , \+w , \add
_OPEN = re.compile(r"\\\+?[a-z]+[0-9]*\s?")
# Paragraph-level markers whose line content is not verse text.
_SKIP_LINE = {
    "id",
    "ide",
    "h",
    "toc1",
    "toc2",
    "toc3",
    "toca1",
    "toca2",
    "toca3",
    "mt",
    "mt1",
    "mt2",
    "mt3",
    "mt4",
    "mte",
    "mte1",
    "mte2",
    "ms",
    "ms1",
    "ms2",
    "ms3",
    "mr",
    "s",
    "s1",
    "s2",
    "s3",
    "s4",
    "sr",
    "r",
    "d",
    "sp",
    "cl",
    "cd",
    "rem",
    "sts",
    "restore",
    "is",
    "is1",
    "is2",
    "ip",
    "ipi",
    "im",
    "imi",
    "ipq",
    "imq",
    "ipr",
    "iq",
    "iq1",
    "iq2",
    "ib",
    "ili",
    "ili1",
    "ili2",
    "iot",
    "io",
    "io1",
    "io2",
    "ior",
    "iex",
    "ie",
    "imt",
    "imt1",
    "imt2",
    "imte",
    "usfm",
    "periph",
}
_MARKER = re.compile(r"^\\([a-z]+[0-9]*)\b\s?(.*)$", re.DOTALL)


@dataclass
class Book:
    code: str
    chapters: dict[int, dict[int, str]] = field(default_factory=dict)


def clean(text: str) -> str:
    """Unwrap character markers and normalise spaces. Never changes the words themselves."""
    text = _WORD_ATTRS.sub("", text)
    text = _CLOSE.sub("", text)
    text = _OPEN.sub("", text)
    text = text.replace("\u00a0", " ")
    return re.sub(r"\s+", " ", text).strip()


def parse(source: str) -> Book:
    """Parse one USFM book into chapters of verses."""
    source = _NOTE.sub("", source)
    # Put every paragraph marker on its own line, so \p \v 1 ... splits cleanly.
    source = re.sub(
        r"\s*\\(?=(?:c|v|p|m|q[0-9]?|li[0-9]?|pi[0-9]?|nb|b|pc|qc|qr|d|s[0-9]?)\b)",
        "\n\\\\",
        source,
    )
    code = ""
    book: Book | None = None
    chapter = 0
    verse = 0
    for raw in source.splitlines():
        line = raw.strip()
        if not line:
            continue
        m = _MARKER.match(line)
        if not m:
            if book and chapter and verse:
                _append(book, chapter, verse, line)
            continue
        marker, rest = m.group(1), m.group(2)
        if marker == "id":
            code = rest.split()[0].upper()
            book = Book(code=code)
        elif marker == "c":
            chapter = int(rest.split()[0])
            verse = 0
            assert book is not None, "\\c before \\id"
            book.chapters.setdefault(chapter, {})
        elif marker == "v":
            number, _, text = rest.partition(" ")
            # A bridged verse "4-5" is stored under its first number.
            verse = int(re.match(r"\d+", number).group(0))  # type: ignore[union-attr]
            assert book is not None and chapter, f"verse before chapter in {code}"
            _append(book, chapter, verse, text)
        elif marker in _SKIP_LINE:
            continue
        else:
            # Poetry and paragraph markers (\q1, \p, \m ...) carry on the current verse.
            if book and chapter and verse:
                _append(book, chapter, verse, rest)
    if book is None:
        raise ValueError("no \\id line")
    for verses in book.chapters.values():
        for n, text in verses.items():
            verses[n] = clean(text)
    return book


def _append(book: Book, chapter: int, verse: int, text: str) -> None:
    verses = book.chapters[chapter]
    verses[verse] = f"{verses.get(verse, '')} {text}"
