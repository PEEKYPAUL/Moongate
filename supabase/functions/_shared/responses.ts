// Standard response helpers.
//
// 404 / 401 use identical shapes regardless of underlying cause to avoid
// enumeration leaks. Do NOT add detail strings to error responses that
// would let a caller distinguish "doesn't exist" from "not yours" from
// "expired" - that's the whole point.

import { corsHeaders } from "./cors.ts";

const JSON_HEADERS = { ...corsHeaders, "Content-Type": "application/json" };

export function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: JSON_HEADERS });
}

export function emptyResponse(status: number): Response {
  return new Response(null, { status, headers: corsHeaders });
}

export function notFound(): Response {
  return jsonResponse({ error: "not_found" }, 404);
}

export function unauthorized(): Response {
  return jsonResponse({ error: "unauthorized" }, 401);
}

export function forbidden(): Response {
  return jsonResponse({ error: "forbidden" }, 403);
}

// 410 deliberately DOES distinguish "deliberately released" from "never
// existed" - the exception to the header rule above. Its one caller
// (printer-heartbeat) verifies the requester's Ed25519 signature against the
// claimed pi_public_key BEFORE the lookup, so a caller can only ever probe a
// key whose private half it already holds - nothing about other users leaks.
// The explicit answer is what lets plugin 0.6.15 stop heartbeating the moment
// its owner releases it, instead of guessing at 404s for a day.
export function gone(reason: string): Response {
  return jsonResponse({ error: reason }, 410);
}

export function conflict(detail: string): Response {
  return jsonResponse({ error: "conflict", detail }, 409);
}

export function serviceUnavailable(retryAfterSeconds: number): Response {
  return new Response(
    JSON.stringify({ error: "service_unavailable", retry_after: retryAfterSeconds }),
    {
      status: 503,
      headers: { ...JSON_HEADERS, "Retry-After": retryAfterSeconds.toString() },
    },
  );
}

export function tooManyRequests(retryAfterSeconds: number): Response {
  return new Response(
    JSON.stringify({ error: "too_many_requests", retry_after: retryAfterSeconds }),
    {
      status: 429,
      headers: { ...JSON_HEADERS, "Retry-After": retryAfterSeconds.toString() },
    },
  );
}

export function upgradeRequired(detail: string): Response {
  return jsonResponse({ error: "upgrade_required", detail }, 426);
}

export function badRequest(detail = "bad_request"): Response {
  return jsonResponse({ error: "bad_request", detail }, 400);
}

export function methodNotAllowed(): Response {
  return jsonResponse({ error: "method_not_allowed" }, 405);
}

export function internalError(): Response {
  return jsonResponse({ error: "internal_error" }, 500);
}
