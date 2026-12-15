// Sign-in for the MCP server. The Worker is its own OAuth authorization server (for Claude and
// other MCP clients) and hands the person to GitHub to prove who they are. Only GitHub logins
// listed in ALLOWED_GITHUB_LOGINS get a token.

import {
  AuthorizationError,
  authorizationErrorRedirect,
  CimdFetchError,
  type ConsentDescription,
  type OAuthHelpers,
} from "@cloudflare/workers-oauth-provider";
import type { Env } from "./env";

export type AuthProps = { login: string };

const escape = (value: string) => value.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

const page = (title: string, body: string) => `<!doctype html>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title}</title>
<style>
  body { font: 17px/1.5 Georgia, serif; background: #14110f; color: #efe6d8; max-width: 34rem; margin: 4rem auto; padding: 0 1.25rem; }
  h1 { font-weight: normal; font-size: 1.5rem; } strong { color: #d9b45a; }
  button { font: inherit; padding: .6rem 1.2rem; margin-right: .5rem; border-radius: 999px; border: 1px solid #d9b45a; background: none; color: #efe6d8; }
  button[value=approve] { background: #d9b45a; color: #14110f; }
</style>
${body}`;

function consentPage(d: ConsentDescription, handle: string) {
  const name = escape(d.clientName);
  const origin = d.clientDomain
    ? `Published by <strong>${escape(d.clientDomain)}</strong>.`
    : "This app registered itself; its name is not verified.";
  return page(
    `Allow ${name}`,
    `<h1>Allow ${name} to add and correct texts in the Catholic Library?</h1>
<p>${origin} Access will be sent to <strong>${escape(d.redirectHost)}</strong>.</p>
${d.redirectIsLoopback ? "<p><strong>This sends access to an app on your computer.</strong> Continue only if you just started signing in from it.</p>" : ""}
<p>You will sign in with GitHub next. Only the library's editors are let in.</p>
<form method="post">
  <input type="hidden" name="handle" value="${escape(handle)}">
  <button name="decision" value="approve">Continue with GitHub</button>
  <button name="decision" value="deny">Cancel</button>
</form>`,
  );
}

const html = (body: string, status = 200, headers = new Headers()) => {
  headers.set("Content-Type", "text/html; charset=utf-8");
  return new Response(body, { status, headers });
};

async function s256(verifier: string) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(verifier));
  return btoa(String.fromCharCode(...new Uint8Array(digest))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

export function allowedLogins(env: Env): Set<string> {
  return new Set(
    (env.ALLOWED_GITHUB_LOGINS ?? "")
      .split(",")
      .map((s) => s.trim().toLowerCase())
      .filter(Boolean),
  );
}

export async function handleAuth(request: Request, env: Env & { OAUTH_PROVIDER: OAuthHelpers }): Promise<Response | null> {
  const url = new URL(request.url);
  const oauth = env.OAUTH_PROVIDER;
  try {
    if (url.pathname === "/authorize" && request.method === "GET") {
      const authRequest = await oauth.parseAuthRequest(request);
      const details = await oauth.describeConsent(authRequest);
      const consent = await oauth.beginConsent(authRequest);
      return html(consentPage(details, consent.handle), 200, consent.headers);
    }

    if (url.pathname === "/authorize" && request.method === "POST") {
      const form = await request.formData();
      const handle = String(form.get("handle"));
      if (form.get("decision") !== "approve") {
        const denied = await oauth.denyConsent(request, handle);
        return new Response(null, { status: 302, headers: denied.headers });
      }
      const approved = await oauth.approveConsent(request, handle);
      const verifier = crypto.randomUUID() + crypto.randomUUID();
      const { state, headers } = await oauth.beginUpstream(approved.request, { data: { verifier }, headers: approved.headers });
      const github = new URL("https://github.com/login/oauth/authorize");
      github.searchParams.set("client_id", env.GITHUB_CLIENT_ID);
      github.searchParams.set("redirect_uri", new URL("/callback", url).toString());
      github.searchParams.set("scope", "read:user");
      github.searchParams.set("state", state);
      github.searchParams.set("code_challenge", await s256(verifier));
      github.searchParams.set("code_challenge_method", "S256");
      github.searchParams.set("allow_signup", "false");
      headers.set("Location", github.toString());
      return new Response(null, { status: 302, headers });
    }

    if (url.pathname === "/callback" && request.method === "GET") {
      const { request: original, data, headers } = await oauth.finishUpstream<{ verifier: string }>(request);
      const deny = () => {
        headers.set("Location", authorizationErrorRedirect(original, "access_denied"));
        return new Response(null, { status: 302, headers });
      };
      const code = url.searchParams.get("code");
      if (!code || url.searchParams.get("error")) return deny();

      const tokenRes = await fetch("https://github.com/login/oauth/access_token", {
        method: "POST",
        headers: { Accept: "application/json", "Content-Type": "application/json" },
        body: JSON.stringify({
          client_id: env.GITHUB_CLIENT_ID,
          client_secret: env.GITHUB_CLIENT_SECRET,
          code,
          redirect_uri: new URL("/callback", url).toString(),
          code_verifier: data.verifier,
        }),
      });
      const token = (await tokenRes.json()) as { access_token?: string };
      if (!token.access_token) return deny();
      const userRes = await fetch("https://api.github.com/user", {
        headers: { Authorization: `Bearer ${token.access_token}`, "User-Agent": "catholic-library-api", Accept: "application/vnd.github+json" },
      });
      const user = (await userRes.json()) as { login?: string };
      if (!user.login || !allowedLogins(env).has(user.login.toLowerCase())) {
        console.warn("refused sign-in", user.login);
        return deny();
      }
      const { redirectTo } = await oauth.completeAuthorization({
        request: original,
        userId: user.login,
        metadata: { label: user.login },
        scope: original.scope,
        props: { login: user.login } satisfies AuthProps,
      });
      headers.set("Location", redirectTo);
      return new Response(null, { status: 302, headers });
    }
  } catch (error) {
    if (error instanceof AuthorizationError && error.redirectTo) return Response.redirect(error.redirectTo, 302);
    if (error instanceof AuthorizationError || error instanceof CimdFetchError) {
      const message = error instanceof AuthorizationError ? error.description : "This app could not be verified.";
      return html(page("Sign-in problem", `<h1>Sign-in could not continue</h1><p>${escape(message ?? "Please start again.")}</p>`), 400);
    }
    throw error;
  }
  return null;
}
