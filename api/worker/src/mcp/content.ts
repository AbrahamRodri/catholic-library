// Content writes behind the MCP tools. Every write is checked first and recorded in
// change_log with who made it and what it replaced, so it can be undone.
// Texts are stored exactly as given: nothing here trims, rewrites or "cleans" a passage.

import { z } from "zod";

export class ContentError extends Error {}

const slug = z
  .string()
  .regex(/^[a-z0-9]+(?:-[a-z0-9]+)*$/, "use lowercase words joined by hyphens, like baltimore-catechism-1");

export const SourceInput = z.object({
  id: slug.describe("Short id for the edition, like baltimore-1891-gutenberg"),
  edition: z.string().min(1).describe("The printed edition, as its title page names it"),
  translator: z.string().optional(),
  year: z.number().int().min(100).max(1929).optional().describe("Year printed; must be public domain"),
  url: z.string().url().describe("Where this transcription or scan came from"),
  licence: z.string().min(1).describe("For example: Public domain"),
});

export const CreateWorkInput = z.object({
  slug,
  collection: z.string().describe("A collection slug from list_collections"),
  title: z.string().min(1).describe("Plain English title"),
  latin_title: z.string().optional(),
  author: z.string().optional(),
  position: z.number().int().optional().describe("Order on the shelf; defaults to last"),
  source: SourceInput,
});

const PassageInput = z.object({
  number: z.number().int().positive(),
  english: z.string().refine((s) => s.trim().length > 0, "a passage cannot be empty"),
  latin: z.string().optional(),
});

const SectionInput = z.object({
  number: z.number().int().positive(),
  title: z.string().optional(),
  passages: z.array(PassageInput).min(1),
});

export const UploadSectionsInput = z.object({
  work: slug,
  sections: z.array(SectionInput).min(1).max(50),
});

export const UpdatePassageInput = z.object({
  work: slug,
  section: z.number().int().positive(),
  number: z.number().int().positive(),
  english: z.string().refine((s) => s.trim().length > 0, "a passage cannot be empty").optional(),
  latin: z.string().nullable().optional(),
  note: z.string().min(10).describe("Why, and against which printed edition this was checked"),
});

// D1 caps a batch's work; keep one upload well inside the free plan's daily writes too.
const MAX_PASSAGES_PER_UPLOAD = 2000;

function increasing(numbers: number[], what: string) {
  for (let i = 1; i < numbers.length; i++) {
    if (numbers[i] <= numbers[i - 1]) {
      throw new ContentError(`${what} must be in increasing order without repeats (found ${numbers[i - 1]} then ${numbers[i]})`);
    }
  }
}

async function log(db: D1Database, actor: string, action: string, target: string, before: unknown, after: unknown, note?: string) {
  const text = (v: unknown) => (v == null ? null : typeof v === "string" ? v : JSON.stringify(v));
  return db
    .prepare("INSERT INTO change_log (actor, action, target, before, after, note) VALUES (?, ?, ?, ?, ?, ?)")
    .bind(actor, action, target, text(before), text(after), note ?? null);
}

async function bumpVersion(db: D1Database) {
  const version = new Date().toISOString().replace(/[-:]/g, "").replace("T", ".").slice(0, 15);
  return db
    .prepare("INSERT INTO meta (key, value) VALUES ('content_version', ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value")
    .bind(version);
}

export async function listCollections(db: D1Database) {
  const { results } = await db
    .prepare(
      `SELECT c.slug, c.title, c.position,
              (SELECT count(*) FROM works w WHERE w.collection = c.slug) AS works,
              (SELECT count(*) FROM works w WHERE w.collection = c.slug AND w.published = 1) AS published
         FROM collections c ORDER BY c.position`,
    )
    .all();
  return results;
}

export async function listWorks(db: D1Database, collection?: string) {
  const { results } = await db
    .prepare(
      `SELECT w.slug, w.collection, w.title, w.published, w.source, w.updated_at,
              (SELECT count(*) FROM sections s WHERE s.work = w.slug) AS sections
         FROM works w WHERE (?1 IS NULL OR w.collection = ?1)
        ORDER BY w.collection, w.position`,
    )
    .bind(collection ?? null)
    .all();
  return results;
}

export async function readSection(db: D1Database, work: string, number: number) {
  const section = await db
    .prepare("SELECT id, number, title FROM sections WHERE work = ? AND number = ?")
    .bind(work, number)
    .first<{ id: number; number: number; title: string | null }>();
  if (!section) throw new ContentError(`${work} has no section ${number}`);
  const { results } = await db
    .prepare("SELECT number, english, latin FROM passages WHERE section = ? ORDER BY position")
    .bind(section.id)
    .all();
  return { work, number: section.number, title: section.title, passages: results };
}

export async function createWork(db: D1Database, actor: string, input: z.infer<typeof CreateWorkInput>) {
  const collection = await db.prepare("SELECT slug FROM collections WHERE slug = ?").bind(input.collection).first();
  if (!collection) throw new ContentError(`no collection "${input.collection}"; see list_collections`);
  const exists = await db.prepare("SELECT slug FROM works WHERE slug = ?").bind(input.slug).first();
  if (exists) throw new ContentError(`a work "${input.slug}" already exists`);
  const s = input.source;
  const position =
    input.position ??
    ((await db.prepare("SELECT coalesce(max(position), 0) + 1 AS p FROM works WHERE collection = ?").bind(input.collection).first<{ p: number }>())?.p ?? 1);
  await db.batch([
    db
      .prepare(
        `INSERT INTO sources (id, edition, translator, year, url, licence) VALUES (?, ?, ?, ?, ?, ?)
         ON CONFLICT(id) DO UPDATE SET edition = excluded.edition, translator = excluded.translator,
           year = excluded.year, url = excluded.url, licence = excluded.licence`,
      )
      .bind(s.id, s.edition, s.translator ?? null, s.year ?? null, s.url, s.licence),
    db
      .prepare(
        `INSERT INTO works (slug, collection, title, latin_title, author, source, position, published)
         VALUES (?, ?, ?, ?, ?, ?, ?, 0)`,
      )
      .bind(input.slug, input.collection, input.title, input.latin_title ?? null, input.author ?? null, s.id, position),
    await log(db, actor, "create_work", input.slug, null, input),
  ]);
  return { slug: input.slug, published: false, next: "Upload its text with upload_sections, then publish_work." };
}

export async function uploadSections(db: D1Database, actor: string, input: z.infer<typeof UploadSectionsInput>) {
  const work = await db.prepare("SELECT slug FROM works WHERE slug = ?").bind(input.work).first();
  if (!work) throw new ContentError(`no work "${input.work}"; create it first with create_work`);
  increasing(input.sections.map((s) => s.number), "section numbers");
  let total = 0;
  for (const s of input.sections) {
    increasing(s.passages.map((p) => p.number), `passage numbers in section ${s.number}`);
    total += s.passages.length;
  }
  if (total > MAX_PASSAGES_PER_UPLOAD) {
    throw new ContentError(`${total} passages in one upload; send at most ${MAX_PASSAGES_PER_UPLOAD} at a time`);
  }
  const numbers = input.sections.map((s) => s.number);
  const nums = JSON.stringify(numbers);
  // The text being replaced goes into the change log whole, so a re-upload can be undone.
  const { results: old } = await db
    .prepare(
      `SELECT s.number AS section, s.title, p.number, p.english, p.latin
         FROM sections s LEFT JOIN passages p ON p.section = s.id
        WHERE s.work = ? AND s.number IN (SELECT value FROM json_each(?))
        ORDER BY s.position, p.position`,
    )
    .bind(input.work, nums)
    .all<{ section: number; title: string | null; number: number | null; english: string | null; latin: string | null }>();
  const replaced = [...new Set(old.map((r) => r.section))];
  const rows = input.sections.flatMap((s) =>
    s.passages.map((p, i) => ({ s: s.number, n: p.number, e: p.english, l: p.latin ?? null, p: i + 1 })),
  );
  const payload = JSON.stringify(rows);
  const before = JSON.stringify(old);
  // D1 keeps a value under 2 MB; stay well inside it for the text and for the log entry.
  if (payload.length > 1_500_000 || before.length > 1_500_000) {
    throw new ContentError("this upload is too large for one call; send fewer sections at a time");
  }
  // A fixed handful of statements whatever the size, so an upload stays inside D1's
  // per-request query limit on the free plan.
  await db.batch([
    db
      .prepare("DELETE FROM passages WHERE section IN (SELECT id FROM sections WHERE work = ? AND number IN (SELECT value FROM json_each(?)))")
      .bind(input.work, nums),
    db.prepare("DELETE FROM sections WHERE work = ? AND number IN (SELECT value FROM json_each(?))").bind(input.work, nums),
    db
      .prepare(
        `INSERT INTO sections (work, number, title, position)
         SELECT ?1, j.value ->> 'number', j.value ->> 'title', j.value ->> 'number' FROM json_each(?2) j`,
      )
      .bind(input.work, JSON.stringify(input.sections.map((s) => ({ number: s.number, title: s.title ?? null })))),
    db
      .prepare(
        `INSERT INTO passages (section, number, english, latin, position)
         SELECT (SELECT id FROM sections WHERE work = ?1 AND number = j.value ->> 's'),
                j.value ->> 'n', j.value ->> 'e', j.value ->> 'l', j.value ->> 'p'
           FROM json_each(?2) j`,
      )
      .bind(input.work, payload),
    db.prepare("UPDATE works SET updated_at = strftime('%Y-%m-%dT%H:%M:%SZ', 'now') WHERE slug = ?").bind(input.work),
    await log(db, actor, "upload_sections", input.work, old.length ? old : null, { sections: numbers, passages: total }),
    await bumpVersion(db),
  ]);
  return { work: input.work, sections: numbers.length, passages: total, replaced };
}

export async function updatePassage(db: D1Database, actor: string, input: z.infer<typeof UpdatePassageInput>) {
  if (input.english === undefined && input.latin === undefined) throw new ContentError("give english, latin or both");
  const row = await db
    .prepare(
      `SELECT p.id, p.english, p.latin FROM passages p JOIN sections s ON s.id = p.section
        WHERE s.work = ? AND s.number = ? AND p.number = ?`,
    )
    .bind(input.work, input.section, input.number)
    .first<{ id: number; english: string; latin: string | null }>();
  if (!row) throw new ContentError(`${input.work} ${input.section}:${input.number} not found`);
  const after = { english: input.english ?? row.english, latin: input.latin === undefined ? row.latin : input.latin };
  await db.batch([
    db.prepare("UPDATE passages SET english = ?, latin = ? WHERE id = ?").bind(after.english, after.latin, row.id),
    db.prepare("UPDATE works SET updated_at = strftime('%Y-%m-%dT%H:%M:%SZ', 'now') WHERE slug = ?").bind(input.work),
    await log(db, actor, "update_passage", `${input.work} ${input.section}:${input.number}`, { english: row.english, latin: row.latin }, after, input.note),
    await bumpVersion(db),
  ]);
  return { reference: `${input.work} ${input.section}:${input.number}`, before: { english: row.english, latin: row.latin }, after };
}

export async function setPublished(db: D1Database, actor: string, work: string, published: boolean) {
  const row = await db
    .prepare("SELECT published, (SELECT count(*) FROM sections WHERE work = ?1) AS sections FROM works WHERE slug = ?1")
    .bind(work)
    .first<{ published: number; sections: number }>();
  if (!row) throw new ContentError(`no work "${work}"`);
  if (published && row.sections === 0) throw new ContentError(`${work} has no text yet; upload_sections first`);
  await db.batch([
    db.prepare("UPDATE works SET published = ?, updated_at = strftime('%Y-%m-%dT%H:%M:%SZ', 'now') WHERE slug = ?").bind(published ? 1 : 0, work),
    await log(db, actor, published ? "publish_work" : "unpublish_work", work, { published: !!row.published }, { published }),
    await bumpVersion(db),
  ]);
  return { work, published };
}

export async function listChanges(db: D1Database, limit = 20) {
  const { results } = await db
    .prepare("SELECT id, at, actor, action, target, note FROM change_log ORDER BY id DESC LIMIT ?")
    .bind(limit)
    .all();
  return results;
}
