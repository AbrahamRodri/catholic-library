import { env } from "cloudflare:workers";
import { beforeEach, describe, expect, it } from "vitest";
import { handleMcp } from "../src/mcp/server";
import { seed } from "./seed";

beforeEach(seed);

let id = 0;
async function call(name: string, args: Record<string, unknown> = {}) {
  const res = await handleMcp(
    new Request("https://api.test/mcp", {
      method: "POST",
      headers: { "content-type": "application/json", accept: "application/json, text/event-stream" },
      body: JSON.stringify({ jsonrpc: "2.0", id: ++id, method: "tools/call", params: { name, arguments: args } }),
    }),
    env.DB,
    "tester",
  );
  const body: any = await res.json();
  const result = body.result;
  const text = result.content[0].text as string;
  return { error: !!result.isError, text, data: result.isError ? null : JSON.parse(text) };
}

const catechism = {
  slug: "test-catechism",
  collection: "catechisms",
  title: "A Test Catechism",
  source: { id: "test-source", edition: "Test edition", year: 1891, url: "https://example.org/c", licence: "Public domain" },
};

describe("MCP tools", () => {
  it("lists tools", async () => {
    const res = await handleMcp(
      new Request("https://api.test/mcp", {
        method: "POST",
        headers: { "content-type": "application/json", accept: "application/json, text/event-stream" },
        body: JSON.stringify({ jsonrpc: "2.0", id: 1, method: "tools/list" }),
      }),
      env.DB,
      "tester",
    );
    const body: any = await res.json();
    expect(body.result.tools.map((t: any) => t.name)).toEqual(
      expect.arrayContaining(["create_work", "upload_sections", "update_passage", "publish_work", "read_section"]),
    );
  });

  it("creates, uploads, publishes, and the work appears in /v1", async () => {
    expect((await call("create_work", catechism)).data.published).toBe(false);
    const up = await call("upload_sections", {
      work: "test-catechism",
      sections: [
        { number: 1, title: "Lesson First", passages: [{ number: 1, english: "Q. Who made the world? A. God made the world." }] },
        { number: 2, passages: [{ number: 1, english: "Second lesson." }, { number: 2, english: "More." }] },
      ],
    });
    expect(up.data).toMatchObject({ sections: 2, passages: 3, replaced: [] });

    const hidden = await env.DB.prepare("SELECT published FROM works WHERE slug = 'test-catechism'").first<any>();
    expect(hidden.published).toBe(0);
    await call("publish_work", { work: "test-catechism" });
    const live = await env.DB.prepare("SELECT published FROM works WHERE slug = 'test-catechism'").first<any>();
    expect(live.published).toBe(1);

    const read = await call("read_section", { work: "test-catechism", number: 1 });
    expect(read.data.passages[0].english).toBe("Q. Who made the world? A. God made the world.");
    const changes = await call("list_changes", {});
    expect(changes.data.map((c: any) => c.action)).toEqual(["publish_work", "upload_sections", "create_work"]);
    expect(changes.data[0].actor).toBe("tester");
  });

  it("replaces a section whole on re-upload", async () => {
    await call("create_work", catechism);
    await call("upload_sections", { work: "test-catechism", sections: [{ number: 1, passages: [{ number: 1, english: "a" }, { number: 2, english: "b" }] }] });
    const again = await call("upload_sections", { work: "test-catechism", sections: [{ number: 1, passages: [{ number: 1, english: "c" }] }] });
    expect(again.data.replaced).toEqual([1]);
    const log = await env.DB.prepare("SELECT before FROM change_log WHERE action = 'upload_sections' ORDER BY id DESC").first<any>();
    expect(JSON.parse(log.before).map((r: any) => r.english)).toEqual(["a", "b"]);
    expect((await call("read_section", { work: "test-catechism", number: 1 })).data.passages).toEqual([{ number: 1, english: "c", latin: null }]);
  });

  it("uploads a large work in a handful of queries", async () => {
    await call("create_work", catechism);
    const sections = Array.from({ length: 40 }, (_, i) => ({
      number: i + 1,
      passages: Array.from({ length: 50 }, (_, j) => ({ number: j + 1, english: `Section ${i + 1}, passage ${j + 1}.` })),
    }));
    const up = await call("upload_sections", { work: "test-catechism", sections });
    expect(up.data).toMatchObject({ sections: 40, passages: 2000 });
    const n = await env.DB.prepare("SELECT count(*) AS n FROM passages p JOIN sections s ON s.id = p.section WHERE s.work = 'test-catechism'").first<any>();
    expect(n.n).toBe(2000);
    const last = await call("read_section", { work: "test-catechism", number: 40 });
    expect(last.data.passages[49]).toEqual({ number: 50, english: "Section 40, passage 50.", latin: null });
  });

  it("refuses bad input with a plain message", async () => {
    expect((await call("create_work", { ...catechism, collection: "nope" })).text).toMatch(/no collection/);
    expect((await call("create_work", { ...catechism, source: { ...catechism.source, year: 1990 } })).error).toBe(true);
    await call("create_work", catechism);
    expect((await call("create_work", catechism)).text).toMatch(/already exists/);
    expect((await call("publish_work", { work: "test-catechism" })).text).toMatch(/no text yet/);
    const empty = await call("upload_sections", { work: "test-catechism", sections: [{ number: 1, passages: [{ number: 1, english: "  " }] }] });
    expect(empty.error).toBe(true);
    const order = await call("upload_sections", {
      work: "test-catechism",
      sections: [{ number: 1, passages: [{ number: 2, english: "x" }, { number: 1, english: "y" }] }],
    });
    expect(order.text).toMatch(/increasing order/);
  });

  it("corrects a passage with a note and keeps the old text in the log", async () => {
    const fix = await call("update_passage", {
      work: "john",
      section: 1,
      number: 2,
      english: "The same was in the beginning with God. (checked)",
      note: "Checked against the 1899 Murphy printing, page 1",
    });
    expect(fix.data.before.english).toBe("The same was in the beginning with God.");
    const log = await env.DB.prepare("SELECT before, note FROM change_log WHERE action = 'update_passage'").first<any>();
    expect(JSON.parse(log.before).english).toBe("The same was in the beginning with God.");
    const hits = await env.DB.prepare("SELECT count(*) AS n FROM passages_fts WHERE passages_fts MATCH 'checked'").first<any>();
    expect(hits.n).toBe(1);
  });
});
