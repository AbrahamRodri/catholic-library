import { exports } from "cloudflare:workers";
import { beforeEach, describe, expect, it } from "vitest";
import { toFtsQuery } from "../src/routes/search";
import { seed } from "./seed";

const get = (path: string) => exports.default.fetch(new Request(`https://api.test${path}`));

beforeEach(seed);

describe("/v1", () => {
  it("answers health with the content version", async () => {
    const res = await get("/v1/health");
    expect(res.status).toBe(200);
    expect(await res.json()).toEqual({ status: "ok", content_version: "test-1" });
  });

  it("lists the eight shelves with published work counts", async () => {
    const body: any = await (await get("/v1/collections")).json();
    expect(body.collections).toHaveLength(8);
    expect(body.collections[0]).toMatchObject({ slug: "holy-scripture", work_count: 1 });
  });

  it("lists published works on a shelf and hides drafts", async () => {
    const body: any = await (await get("/v1/collections/holy-scripture/works")).json();
    expect(body.works.map((w: any) => w.slug)).toEqual(["john"]);
    expect(body.works[0].section_count).toBe(2);
  });

  it("returns 404 for an unknown shelf", async () => {
    expect((await get("/v1/collections/nope/works")).status).toBe(404);
  });

  it("returns a work with its source and sections", async () => {
    const res = await get("/v1/works/john");
    expect(res.headers.get("cache-control")).toContain("max-age");
    const { work }: any = await res.json();
    expect(work.source.edition).toContain("Douay-Rheims");
    expect(work.sections).toEqual([
      { number: 1, title: null, passage_count: 2 },
      { number: 2, title: null, passage_count: 1 },
    ]);
  });

  it("hides an unpublished work", async () => {
    expect((await get("/v1/works/draft")).status).toBe(404);
    expect((await get("/v1/works/draft/sections/1")).status).toBe(404);
  });

  it("returns a chapter with its verses and neighbours", async () => {
    const { section }: any = await (await get("/v1/works/john/sections/1")).json();
    expect(section.passages).toHaveLength(2);
    expect(section.passages[0].english).toMatch(/^In the beginning/);
    expect(section).toMatchObject({ previous: null, next: 2, section_count: 2 });
  });

  it("rejects a bad chapter number and a missing chapter", async () => {
    expect((await get("/v1/works/john/sections/zero")).status).toBe(400);
    expect((await get("/v1/works/john/sections/9")).status).toBe(404);
  });

  it("searches published text only, with a reference", async () => {
    const body: any = await (await get("/v1/search?q=word")).json();
    expect(body.results.length).toBeGreaterThan(0);
    expect(body.results.every((r: any) => r.work === "john")).toBe(true);
    expect(body.results[0].reference).toBe("John 1:1");
  });

  it("pages search results", async () => {
    const body: any = await (await get("/v1/search?q=the&limit=1")).json();
    expect(body.results).toHaveLength(1);
    expect(body.next_offset).toBe(1);
  });

  it("serves the OpenAPI document", async () => {
    const doc: any = await (await get("/v1/openapi.json")).json();
    expect(Object.keys(doc.paths)).toContain("/v1/search");
  });
});

describe("toFtsQuery", () => {
  it("quotes words and drops FTS syntax", () => {
    expect(toFtsQuery('word OR "god" -x')).toBe('"word"* "OR"* "god"* "x"*');
    expect(toFtsQuery("  ** ")).toBeNull();
  });
});
