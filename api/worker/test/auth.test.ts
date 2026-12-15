import { exports } from "cloudflare:workers";
import { describe, expect, it } from "vitest";
import { allowedLogins } from "../src/auth";

const fetchWorker = (path: string, init?: RequestInit) =>
  exports.default.fetch(new Request(`https://catholic-library-api.rodriguez-abraham63.workers.dev${path}`, init));

describe("MCP sign-in", () => {
  it("refuses /mcp without a token and points to the sign-in metadata", async () => {
    const res = await fetchWorker("/mcp", { method: "POST", body: "{}" });
    expect(res.status).toBe(401);
    expect(res.headers.get("www-authenticate")).toContain("resource_metadata");
  });

  it("publishes protected-resource and authorization-server metadata", async () => {
    const pr: any = await (await fetchWorker("/.well-known/oauth-protected-resource/mcp")).json();
    expect(pr.resource).toMatch(/\/mcp$/);
    const as: any = await (await fetchWorker("/.well-known/oauth-authorization-server")).json();
    expect(as.authorization_endpoint).toMatch(/\/authorize$/);
    expect(as.registration_endpoint).toMatch(/\/register$/);
  });

  it("still serves the public read API without a token", async () => {
    expect((await fetchWorker("/v1/collections")).status).toBe(200);
  });

  it("reads the allowed logins case-insensitively", () => {
    const env = { ALLOWED_GITHUB_LOGINS: " AbrahamRodri, someone " } as any;
    expect(allowedLogins(env)).toEqual(new Set(["abrahamrodri", "someone"]));
  });
});
