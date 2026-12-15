export type Env = {
  DB: D1Database;
  OAUTH_KV: KVNamespace;
  GITHUB_CLIENT_ID: string;
  GITHUB_CLIENT_SECRET: string;
  /** Comma-separated GitHub logins allowed to use the MCP server. */
  ALLOWED_GITHUB_LOGINS: string;
};

export type AppEnv = { Bindings: Env };
