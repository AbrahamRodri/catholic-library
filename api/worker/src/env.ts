export type Env = {
  DB: D1Database;
  OAUTH_KV: KVNamespace;
  GITHUB_CLIENT_ID: string;
  GITHUB_CLIENT_SECRET: string;
  /** The Worker's public address, e.g. https://...workers.dev or http://localhost:8787. */
  PUBLIC_URL: string;
  /** Comma-separated GitHub logins allowed to use the MCP server. */
  ALLOWED_GITHUB_LOGINS: string;
};

export type AppEnv = { Bindings: Env };
