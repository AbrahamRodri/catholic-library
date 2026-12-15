import { env } from "cloudflare:workers";

// A tiny stand-in for the Bible: two chapters of one published book and one hidden draft.
export async function seed() {
  // Start every test from the same rows, whatever the last test wrote.
  await env.DB.batch([
    env.DB.prepare("DELETE FROM passages"),
    env.DB.prepare("DELETE FROM sections"),
    env.DB.prepare("DELETE FROM works"),
    env.DB.prepare("DELETE FROM sources"),
    env.DB.prepare("DELETE FROM change_log"),
  ]);
  await env.DB.batch([
    env.DB.prepare(
      `INSERT INTO sources (id, edition, translator, year, url, licence)
       VALUES ('test-dra', 'Douay-Rheims, Challoner revision', 'Richard Challoner', 1899, 'https://example.org/dra', 'Public domain')`,
    ),
    env.DB.prepare(
      `INSERT INTO works (slug, collection, title, latin_title, author, source, position, published)
       VALUES ('john', 'holy-scripture', 'John', 'Evangelium secundum Ioannem', NULL, 'test-dra', 50, 1),
              ('draft', 'holy-scripture', 'Draft', NULL, NULL, 'test-dra', 99, 0)`,
    ),
    env.DB.prepare(
      `INSERT INTO sections (id, work, number, title, position)
       VALUES (1, 'john', 1, NULL, 1), (2, 'john', 2, NULL, 2), (3, 'draft', 1, NULL, 1)`,
    ),
    env.DB.prepare(
      `INSERT INTO passages (section, number, english, latin, position) VALUES
        (1, 1, 'In the beginning was the Word, and the Word was with God, and the Word was God.', NULL, 1),
        (1, 2, 'The same was in the beginning with God.', NULL, 2),
        (2, 1, 'And the third day, there was a marriage in Cana of Galilee.', NULL, 1),
        (3, 1, 'Hidden words about the Word.', NULL, 1)`,
    ),
    env.DB.prepare("INSERT OR REPLACE INTO meta (key, value) VALUES ('content_version', 'test-1')"),
  ]);
}
