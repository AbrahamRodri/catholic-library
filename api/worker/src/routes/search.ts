import { createRoute, OpenAPIHono, z } from "@hono/zod-openapi";
import type { AppEnv } from "../env";
import { SearchResultSchema } from "../schemas";

export const search = new OpenAPIHono<AppEnv>();

// Turn what a person typed into a safe FTS5 query: each word becomes a quoted
// prefix term, so "word of god" finds passages holding all three words.
export function toFtsQuery(q: string): string | null {
  const words = q
    .normalize("NFKC")
    .split(/[^\p{L}\p{N}']+/u)
    .map((w) => w.replace(/'/g, ""))
    .filter((w) => w.length > 0)
    .slice(0, 12);
  if (words.length === 0) return null;
  return words.map((w) => `"${w}"*`).join(" ");
}

const route = createRoute({
  method: "get",
  path: "/search",
  tags: ["Search"],
  summary: "Search the text of every published work",
  request: {
    query: z.object({
      q: z.string().min(1).max(200),
      limit: z.coerce.number().int().min(1).max(50).default(20),
      offset: z.coerce.number().int().min(0).max(1000).default(0),
    }),
  },
  responses: {
    200: {
      content: {
        "application/json": {
          schema: z.object({
            query: z.string(),
            results: z.array(SearchResultSchema),
            next_offset: z.number().int().nullable(),
          }),
        },
      },
      description: "Matching passages, best first",
    },
  },
});

search.openapi(route, async (c) => {
  const { q, limit, offset } = c.req.valid("query");
  const fts = toFtsQuery(q);
  if (!fts) return c.json({ query: q, results: [], next_offset: null }, 200);
  const { results } = await c.env.DB.prepare(
    `SELECT w.slug AS work, w.title AS work_title, s.number AS section, p.number AS number,
            p.english AS english,
            snippet(passages_fts, 0, '[', ']', '...', 16) AS snippet
       FROM passages_fts
       JOIN passages p ON p.id = passages_fts.rowid
       JOIN sections s ON s.id = p.section
       JOIN works w ON w.slug = s.work
      WHERE passages_fts MATCH ?1 AND w.published = 1
      ORDER BY bm25(passages_fts), w.position, s.position, p.position
      LIMIT ?2 OFFSET ?3`,
  )
    .bind(fts, limit + 1, offset)
    .all<Omit<z.infer<typeof SearchResultSchema>, "reference">>();
  const more = results.length > limit;
  return c.json(
    {
      query: q,
      results: results.slice(0, limit).map((r) => ({
        ...r,
        reference: `${r.work_title} ${r.section}:${r.number}`,
      })),
      next_offset: more ? offset + limit : null,
    },
    200,
  );
});
