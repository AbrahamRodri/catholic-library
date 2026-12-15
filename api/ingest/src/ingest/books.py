"""The 73 books of the Douay-Rheims, in canonical order, with Douay names and numbering.

Each entry: USFM code, slug, Douay-Rheims title, Latin title, expected chapter count.
"""

from typing import NamedTuple


class Book(NamedTuple):
    code: str
    slug: str
    title: str
    latin_title: str
    chapters: int


BOOKS: list[Book] = [
    Book("GEN", "genesis", "Genesis", "Liber Genesis", 50),
    Book("EXO", "exodus", "Exodus", "Liber Exodus", 40),
    Book("LEV", "leviticus", "Leviticus", "Liber Leviticus", 27),
    Book("NUM", "numbers", "Numbers", "Liber Numeri", 36),
    Book("DEU", "deuteronomy", "Deuteronomy", "Liber Deuteronomii", 34),
    Book("JOS", "josue", "Josue", "Liber Iosue", 24),
    Book("JDG", "judges", "Judges", "Liber Iudicum", 21),
    Book("RUT", "ruth", "Ruth", "Liber Ruth", 4),
    Book("1SA", "1-kings", "1 Kings", "Liber I Regum", 31),
    Book("2SA", "2-kings", "2 Kings", "Liber II Regum", 24),
    Book("1KI", "3-kings", "3 Kings", "Liber III Regum", 22),
    Book("2KI", "4-kings", "4 Kings", "Liber IV Regum", 25),
    Book("1CH", "1-paralipomenon", "1 Paralipomenon", "Liber I Paralipomenon", 29),
    Book("2CH", "2-paralipomenon", "2 Paralipomenon", "Liber II Paralipomenon", 36),
    Book("EZR", "1-esdras", "1 Esdras", "Liber Esdrae", 10),
    Book("NEH", "2-esdras", "2 Esdras", "Liber Nehemiae", 13),
    Book("TOB", "tobias", "Tobias", "Liber Tobiae", 14),
    Book("JDT", "judith", "Judith", "Liber Iudith", 16),
    Book("EST", "esther", "Esther", "Liber Esther", 16),
    Book("JOB", "job", "Job", "Liber Iob", 42),
    Book("PSA", "psalms", "Psalms", "Liber Psalmorum", 150),
    Book("PRO", "proverbs", "Proverbs", "Liber Proverbiorum", 31),
    Book("ECC", "ecclesiastes", "Ecclesiastes", "Liber Ecclesiastes", 12),
    Book("SNG", "canticle-of-canticles", "Canticle of Canticles", "Canticum Canticorum", 8),
    Book("WIS", "wisdom", "Wisdom", "Liber Sapientiae", 19),
    Book("SIR", "ecclesiasticus", "Ecclesiasticus", "Liber Ecclesiasticus", 51),
    Book("ISA", "isaias", "Isaias", "Prophetia Isaiae", 66),
    Book("JER", "jeremias", "Jeremias", "Prophetia Ieremiae", 52),
    Book("LAM", "lamentations", "Lamentations", "Lamentationes", 5),
    Book("BAR", "baruch", "Baruch", "Prophetia Baruch", 6),
    Book("EZK", "ezechiel", "Ezechiel", "Prophetia Ezechielis", 48),
    Book("DAN", "daniel", "Daniel", "Prophetia Danielis", 14),
    Book("HOS", "osee", "Osee", "Prophetia Osee", 14),
    Book("JOL", "joel", "Joel", "Prophetia Ioel", 3),
    Book("AMO", "amos", "Amos", "Prophetia Amos", 9),
    Book("OBA", "abdias", "Abdias", "Prophetia Abdiae", 1),
    Book("JON", "jonas", "Jonas", "Prophetia Ionae", 4),
    Book("MIC", "micheas", "Micheas", "Prophetia Michaeae", 7),
    Book("NAM", "nahum", "Nahum", "Prophetia Nahum", 3),
    Book("HAB", "habacuc", "Habacuc", "Prophetia Habacuc", 3),
    Book("ZEP", "sophonias", "Sophonias", "Prophetia Sophoniae", 3),
    Book("HAG", "aggeus", "Aggeus", "Prophetia Aggaei", 2),
    Book("ZEC", "zacharias", "Zacharias", "Prophetia Zachariae", 14),
    Book("MAL", "malachias", "Malachias", "Prophetia Malachiae", 4),
    Book("1MA", "1-machabees", "1 Machabees", "Liber I Machabaeorum", 16),
    Book("2MA", "2-machabees", "2 Machabees", "Liber II Machabaeorum", 15),
    Book("MAT", "matthew", "Matthew", "Evangelium secundum Matthaeum", 28),
    Book("MRK", "mark", "Mark", "Evangelium secundum Marcum", 16),
    Book("LUK", "luke", "Luke", "Evangelium secundum Lucam", 24),
    Book("JHN", "john", "John", "Evangelium secundum Ioannem", 21),
    Book("ACT", "acts", "Acts", "Actus Apostolorum", 28),
    Book("ROM", "romans", "Romans", "Epistula ad Romanos", 16),
    Book("1CO", "1-corinthians", "1 Corinthians", "Epistula I ad Corinthios", 16),
    Book("2CO", "2-corinthians", "2 Corinthians", "Epistula II ad Corinthios", 13),
    Book("GAL", "galatians", "Galatians", "Epistula ad Galatas", 6),
    Book("EPH", "ephesians", "Ephesians", "Epistula ad Ephesios", 6),
    Book("PHP", "philippians", "Philippians", "Epistula ad Philippenses", 4),
    Book("COL", "colossians", "Colossians", "Epistula ad Colossenses", 4),
    Book("1TH", "1-thessalonians", "1 Thessalonians", "Epistula I ad Thessalonicenses", 5),
    Book("2TH", "2-thessalonians", "2 Thessalonians", "Epistula II ad Thessalonicenses", 3),
    Book("1TI", "1-timothy", "1 Timothy", "Epistula I ad Timotheum", 6),
    Book("2TI", "2-timothy", "2 Timothy", "Epistula II ad Timotheum", 4),
    Book("TIT", "titus", "Titus", "Epistula ad Titum", 3),
    Book("PHM", "philemon", "Philemon", "Epistula ad Philemonem", 1),
    Book("HEB", "hebrews", "Hebrews", "Epistula ad Hebraeos", 13),
    Book("JAS", "james", "James", "Epistula Iacobi", 5),
    Book("1PE", "1-peter", "1 Peter", "Epistula I Petri", 5),
    Book("2PE", "2-peter", "2 Peter", "Epistula II Petri", 3),
    Book("1JN", "1-john", "1 John", "Epistula I Ioannis", 5),
    Book("2JN", "2-john", "2 John", "Epistula II Ioannis", 1),
    Book("3JN", "3-john", "3 John", "Epistula III Ioannis", 1),
    Book("JUD", "jude", "Jude", "Epistula Iudae", 1),
    Book("REV", "apocalypse", "Apocalypse", "Apocalypsis Ioannis", 22),
]

# Codes some USFM editions use for the Greek forms of Esther and Daniel.
ALIASES = {"ESG": "EST", "DAG": "DAN"}

BY_CODE = {b.code: b for b in BOOKS}
