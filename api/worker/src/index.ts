import { OAuthProvider, type OAuthHelpers } from "@cloudflare/workers-oauth-provider";
import { OpenAPIHono } from "@hono/zod-openapi";
import { cors } from "hono/cors";
import { type AuthProps, handleAuth } from "./auth";
import type { AppEnv, Env } from "./env";
import { handleMcp } from "./mcp/server";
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

// The read API is public and read-only, so any web page (such as a web build of an app) may call it.
v1.use("*", cors({ origin: "*", allowMethods: ["GET", "HEAD", "OPTIONS"] }));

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

// The read API for the apps and the sign-in pages; everything that is not /mcp.
export const api = app;

const defaultHandler: ExportedHandler<Env & { OAUTH_PROVIDER: OAuthHelpers }> = {
  async fetch(request, env, ctx) {
    const auth = await handleAuth(request, env);
    if (auth) return auth;
    return app.fetch(request, env, ctx);
  },
};

// /mcp needs a token from the sign-in above; ctx.props carries the GitHub login.
const mcpHandler = {
  fetch(request: Request, env: Env, ctx: ExecutionContext & { props: AuthProps }) {
    return handleMcp(request, env.DB, ctx.props.login);
  },
};

function buildProvider(publicUrl: string) {
  const resource = new URL("/mcp", publicUrl).toString();
  return new OAuthProvider<Env>({
    resourceMetadata: {
      resource,
      authorization_servers: [new URL(publicUrl).origin],
      resource_name: "Catholic Library",
    },
    requiredScopes: ["library:write"],
    apiRoute: "/mcp",
    apiHandler: mcpHandler as unknown as ExportedHandler<Env> & Required<Pick<ExportedHandler<Env>, "fetch">>,
    defaultHandler: defaultHandler as unknown as ExportedHandler<Env>,
    authorizeEndpoint: "/authorize",
    tokenEndpoint: "/token",
    clientRegistrationEndpoint: "/register",
    scopesSupported: ["library:write"],
    clientIdMetadataDocumentEnabled: true,
  });
}

// One provider per public address: PUBLIC_URL is the workers.dev address in production
// and http://localhost:8787 in local development (set in .dev.vars).
const providers = new Map<string, ReturnType<typeof buildProvider>>();

export default {
  fetch(request: Request, env: Env, ctx: ExecutionContext) {
    let provider = providers.get(env.PUBLIC_URL);
    if (!provider) {
      provider = buildProvider(env.PUBLIC_URL);
      providers.set(env.PUBLIC_URL, provider);
    }
    return provider.fetch(request, env, ctx);
  },
} satisfies ExportedHandler<Env>;
