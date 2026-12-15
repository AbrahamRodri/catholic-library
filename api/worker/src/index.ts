import { OpenAPIHono } from "@hono/zod-openapi";
import type { AppEnv } from "./env";
import { content } from "./routes/content";
import { search } from "./routes/search";

const app = new OpenAPIHono<AppEnv>({
  defaultHook: (result, c) => {
    if (!result.success) {
      return c.json({ error: "bad_request", message: result.error.issues[0]?.message ?? "Bad request" }, 400);
    }
  },
});

const v1 = new OpenAPIHono<AppEnv>();

v1.get("/health", async (c) => {
  const row = await c.env.DB.prepare("SELECT value FROM meta WHERE key = 'content_version'").first<{
    value: string;
  }>();
  return c.json({ status: "ok", content_version: row?.value ?? null });
});

// Content changes rarely; let phones and the edge keep it a few minutes.
v1.use("*", async (c, next) => {
  await next();
  if (c.res.status === 200 && !c.req.path.endsWith("/health")) {
    c.res.headers.set("Cache-Control", "public, max-age=300");
  }
});

v1.route("/", content);
v1.route("/", search);

app.route("/v1", v1);

app.doc31("/v1/openapi.json", {
  openapi: "3.1.0",
  info: {
    title: "Catholic Library API",
    version: "1",
    description: "Read-only content for the Catholic Library apps. Every text is public domain and verbatim.",
  },
});


app.get("/", (c) => c.redirect("/v1/openapi.json"));

app.notFound((c) => c.json({ error: "not_found", message: "No such route" }, 404));
app.onError((err, c) => {
  console.error(err);
  return c.json({ error: "server_error", message: "Something went wrong" }, 500);
});

export default app;
