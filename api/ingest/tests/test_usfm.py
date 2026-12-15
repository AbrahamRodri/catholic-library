from pathlib import Path

from ingest.usfm import parse

FIXTURE = Path(__file__).parent / "fixtures" / "JHN.usfm"


def test_parses_chapters_and_verses():
    book = parse(FIXTURE.read_text())
    assert book.code == "JHN"
    assert sorted(book.chapters) == [1, 2]
    assert sorted(book.chapters[1]) == [1, 2, 3, 4]


def test_drops_notes_and_headings_keeps_words():
    v = parse(FIXTURE.read_text()).chapters
    assert v[1][1] == "In the beginning was the Word, and the Word was with God."
    assert v[2][1] == "And the third day there was a marriage."
    assert "heading" not in " ".join(v[1].values())


def test_unwraps_character_markers():
    v = parse(FIXTURE.read_text()).chapters
    assert v[1][2] == "The Lord was here in the beginning."


def test_poetry_lines_join_into_one_verse():
    v = parse(FIXTURE.read_text()).chapters
    assert v[1][3] == "A line of poetry that runs on."


def test_bridged_verse_kept_under_first_number():
    assert parse(FIXTURE.read_text()).chapters[1][4] == "A bridged verse."
