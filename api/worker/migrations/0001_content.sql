-- Catholic Library content model (see .claude/skills/api-content/SKILL.md).
-- Texts are stored verbatim with their source.

CREATE TABLE collections (
  slug     TEXT PRIMARY KEY,
  title    TEXT NOT NULL,
  line     TEXT NOT NULL DEFAULT '',
  position INTEGER NOT NULL
);

CREATE TABLE sources (
  id         TEXT PRIMARY KEY,
  edition    TEXT NOT NULL,
  translator TEXT,
  year       INTEGER,
  url        TEXT NOT NULL,
  licence    TEXT NOT NULL
);

CREATE TABLE works (
  slug        TEXT PRIMARY KEY,
  collection  TEXT NOT NULL REFERENCES collections(slug),
  title       TEXT NOT NULL,
  latin_title TEXT,
  author      TEXT,
  source      TEXT NOT NULL REFERENCES sources(id),
  position    INTEGER NOT NULL,
  published   INTEGER NOT NULL DEFAULT 0,
  updated_at  TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now'))
);
CREATE INDEX works_collection ON works(collection, position);

CREATE TABLE sections (
  id       INTEGER PRIMARY KEY,
  work     TEXT NOT NULL REFERENCES works(slug) ON DELETE CASCADE,
  number   INTEGER NOT NULL,
  title    TEXT,
  position INTEGER NOT NULL,
  UNIQUE (work, number)
);

CREATE TABLE passages (
  id       INTEGER PRIMARY KEY,
  section  INTEGER NOT NULL REFERENCES sections(id) ON DELETE CASCADE,
  number   INTEGER NOT NULL,
  english  TEXT NOT NULL CHECK (length(english) > 0),
  latin    TEXT,
  position INTEGER NOT NULL,
  UNIQUE (section, number)
);

-- Full-text search over passages, kept in step by triggers.
CREATE VIRTUAL TABLE passages_fts USING fts5(
  english, latin, content='passages', content_rowid='id', tokenize='unicode61 remove_diacritics 2'
);
CREATE TRIGGER passages_ai AFTER INSERT ON passages BEGIN
  INSERT INTO passages_fts(rowid, english, latin) VALUES (new.id, new.english, new.latin);
END;
CREATE TRIGGER passages_ad AFTER DELETE ON passages BEGIN
  INSERT INTO passages_fts(passages_fts, rowid, english, latin) VALUES ('delete', old.id, old.english, old.latin);
END;
CREATE TRIGGER passages_au AFTER UPDATE ON passages BEGIN
  INSERT INTO passages_fts(passages_fts, rowid, english, latin) VALUES ('delete', old.id, old.english, old.latin);
  INSERT INTO passages_fts(rowid, english, latin) VALUES (new.id, new.english, new.latin);
END;

-- Every write through the MCP or a bulk import, so a change can be undone.
CREATE TABLE change_log (
  id     INTEGER PRIMARY KEY,
  at     TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ', 'now')),
  actor  TEXT NOT NULL,
  action TEXT NOT NULL,
  target TEXT NOT NULL,
  before TEXT,
  after  TEXT,
  note   TEXT
);

CREATE TABLE meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

-- The eight shelves of the Library tab (docs/screens.md).
INSERT INTO collections (slug, title, line, position) VALUES
  ('holy-scripture',     'Holy Scripture',         'Douay-Rheims and the Latin Vulgate', 1),
  ('catechisms',         'The Catechisms',         '', 2),
  ('fathers',            'Fathers of the Church',  '', 3),
  ('doctors',            'Doctors of the Church',  '', 4),
  ('councils',           'The Councils',           '', 5),
  ('papal-documents',    'Papal Documents',        '', 6),
  ('lives-of-the-saints','Lives of the Saints',    '', 7),
  ('spiritual-classics', 'Spiritual Classics',     '', 8);
