import { createRoute, OpenAPIHono, z } from "@hono/zod-openapi";
import type { AppEnv } from "../env";
import {
  CollectionSchema,
  ErrorSchema,
  SectionSchema,
  WorkSchema,
  WorkSummarySchema,
} from "../schemas";

export const content = new OpenAPIHono<AppEnv>();

const notFound = (what: string) => ({ error: "not_found", message: `${what} not found` });

const json = <T extends z.ZodType>(schema: T, description: string) => ({
  content: { "application/json": { schema } },
  description,
});

const listCollections = createRoute({
  method: "get",
  path: "/collections",
  tags: ["Library"],
  summary: "The shelves of the Library, in order",
  responses: {
    200: json(z.object({ collections: z.array(CollectionSchema) }), "The collections"),
  },
});

content.openapi(listCollections, async (c) => {
  const { results } = await c.env.DB.prepare(
    `SELECT c.slug, c.title, c.line, c.position,
            (SELECT count(*) FROM works w WHERE w.collection = c.slug AND w.published = 1) AS work_count
       FROM collections c ORDER BY c.position`,
  ).all<z.infer<typeof CollectionSchema>>();
  return c.json({ collections: results }, 200);
});

const listWorks = createRoute({
  method: "get",
  path: "/collections/{slug}/works",
  tags: ["Library"],
  summary: "The published works on one shelf",
  request: { params: z.object({ slug: z.string() }) },
  responses: {
    200: json(
      z.object({ collection: CollectionSchema.omit({ work_count: true }), works: z.array(WorkSummarySchema) }),
      "The works",
    ),
    404: json(ErrorSchema, "No such collection"),
  },
});

content.openapi(listWorks, async (c) => {
  const { slug } = c.req.valid("param");
  const collection = await c.env.DB.prepare(
    "SELECT slug, title, line, position FROM collections WHERE slug = ?",
  )
    .bind(slug)
    .first<{ slug: string; title: string; line: string; position: number }>();
  if (!collection) return c.json(notFound("Collection"), 404);
  const { results } = await c.env.DB.prepare(
    `SELECT w.slug, w.title, w.latin_title, w.author, w.position,
            (SELECT count(*) FROM sections s WHERE s.work = w.slug) AS section_count
       FROM works w WHERE w.collection = ? AND w.published = 1 ORDER BY w.position`,
  )
    .bind(slug)
    .all<z.infer<typeof WorkSummarySchema>>();
  return c.json({ collection, works: results }, 200);
});

type WorkRow = {
  slug: string;
  collection: string;
  title: string;
  latin_title: string | null;
  author: string | null;
  updated_at: string;
  edition: string;
  translator: string | null;
  year: number | null;
  url: string;
  licence: string;
};

const getWork = createRoute({
  method: "get",
  path: "/works/{slug}",
  tags: ["Reader"],
  summary: "A work with its source and its sections",
  request: { params: z.object({ slug: z.string() }) },
  responses: {
    200: json(z.object({ work: WorkSchema }), "The work"),
    404: json(ErrorSchema, "No such published work"),
  },
});

content.openapi(getWork, async (c) => {
  const { slug } = c.req.valid("param");
  const row = await c.env.DB.prepare(
    `SELECT w.slug, w.collection, w.title, w.latin_title, w.author, w.updated_at,
            s.edition, s.translator, s.year, s.url, s.licence
       FROM works w JOIN sources s ON s.id = w.source
      WHERE w.slug = ? AND w.published = 1`,
  )
    .bind(slug)
    .first<WorkRow>();
  if (!row) return c.json(notFound("Work"), 404);
  const { results: sections } = await c.env.DB.prepare(
    `SELECT s.number, s.title, (SELECT count(*) FROM passages p WHERE p.section = s.id) AS passage_count
       FROM sections s WHERE s.work = ? ORDER BY s.position`,
  )
    .bind(slug)
    .all<{ number: number; title: string | null; passage_count: number }>();
  const { edition, translator, year, url, licence, ...work } = row;
  return c.json(
    { work: { ...work, source: { edition, translator, year, url, licence }, sections } },
    200,
  );
});

const getSection = createRoute({
  method: "get",
  path: "/works/{slug}/sections/{number}",
  tags: ["Reader"],
  summary: "One section (a chapter) with its passages (verses)",
  request: {
    params: z.object({ slug: z.string(), number: z.coerce.number().int().positive() }),
  },
  responses: {
    200: json(z.object({ section: SectionSchema }), "The section"),
    404: json(ErrorSchema, "No such section"),
  },
});

content.openapi(getSection, async (c) => {
  const { slug, number } = c.req.valid("param");
  const work = await c.env.DB.prepare(
    "SELECT slug, title FROM works WHERE slug = ? AND published = 1",
  )
    .bind(slug)
    .first<{ slug: string; title: string }>();
  if (!work) return c.json(notFound("Work"), 404);
  const { results: all } = await c.env.DB.prepare(
    "SELECT id, number, title FROM sections WHERE work = ? ORDER BY position",
  )
    .bind(slug)
    .all<{ id: number; number: number; title: string | null }>();
  const index = all.findIndex((s) => s.number === number);
  if (index < 0) return c.json(notFound("Section"), 404);
  const section = all[index];
  const { results: passages } = await c.env.DB.prepare(
    "SELECT number, english, latin FROM passages WHERE section = ? ORDER BY position",
  )
    .bind(section.id)
    .all<{ number: number; english: string; latin: string | null }>();
  return c.json(
    {
      section: {
        work,
        number: section.number,
        title: section.title,
        section_count: all.length,
        previous: index > 0 ? all[index - 1].number : null,
        next: index < all.length - 1 ? all[index + 1].number : null,
        passages,
      },
    },
    200,
  );
});
