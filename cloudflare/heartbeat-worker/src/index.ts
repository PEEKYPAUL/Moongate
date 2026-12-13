// Moongate printer heartbeat, on Cloudflare Workers (CF Workers Phase 1).
//
// A line-for-line port of supabase/functions/printer-heartbeat. Same request,
// same canonical payload, same answers, same database write. The only thing
// that moves is WHERE the verification runs: Supabase meters Edge Function
// invocations but not Data API (PostgREST) calls, and heartbeats are ~90 % of
// all invocations. So the Worker verifies the Pi's Ed25519 signature, encrypts
// the tunnel URL with the SAME AES-GCM key the Edge env holds (printer-access
// still decrypts on Supabase), and writes through the record_heartbeat_v2 RPC
// with the service-role key.
//
// The Supabase function stays deployed during the drain: plugins older than
// the one that flips the default URL keep heartbeating there, and the new
// plugin falls back to it if this Worker is unreachable.
//
// Request body (POST, JSON):
//   { "pi_public_key": "<b64 Ed25519 pubkey>", "tunnel_url": "https://...",
//     "timestamp": <unix s>, "signature": "<b64 sig over canonical>" }
// Canonical (UTF-8): "moongate-heartbeat\n" + key + "\n" + url + "\n" + ts
//
// Answers: 204 ok | 400 malformed | 401 bad signature or outside the 60 s
// replay window | 404 {"error":"not_found"} no row | 410
// {"error":"printer_released"} owner released it | 500 internal.
// Every response carries a Date header (Cloudflare adds one), which the plugin
// reads to explain a 401 as Pi clock skew.

export interface Env {
  SUPABASE_URL:              string;   // var, https://<ref>.supabase.co
  SUPABASE_SERVICE_ROLE_KEY: string;   // secret
  MOONGATE_TUNNEL_URL_KEY:   string;   // secret, same 32-byte b64 key as the Edge env
  MOONGATE_MUTED_IPS?:       string;   // var or secret, comma list, "a.b.c." = prefix
}

export const REPLAY_WINDOW_SECONDS = 60;
export const MAX_TUNNEL_URL_LENGTH = 256;
// A real heartbeat is about 500 bytes. Anything bigger is refused before it
// is parsed, so an oversized body costs no CPU time.
export const MAX_BODY_BYTES        = 4096;

// ---- responses (same shapes as supabase/functions/_shared/responses.ts) ----

const CORS = {
  "Access-Control-Allow-Origin":  "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status, headers: { ...CORS, "Content-Type": "application/json" },
  });
}
const empty          = (status: number) => new Response(null, { status, headers: CORS });
const badRequest     = (detail: string) => json({ error: "bad_request", detail }, 400);
const unauthorized   = () => json({ error: "unauthorized" }, 401);
const notFound       = () => json({ error: "not_found" }, 404);
const gone           = (reason: string) => json({ error: reason }, 410);
const notAllowed     = () => json({ error: "method_not_allowed" }, 405);
const internalError  = () => json({ error: "internal_error" }, 500);

// ---- base64 + crypto (WebCrypto, native on Workers) ----

export function base64ToBytes(b64: string): Uint8Array {
  const bin = atob(b64);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

export function bytesToBase64(bytes: Uint8Array): string {
  let s = "";
  for (let i = 0; i < bytes.length; i++) s += String.fromCharCode(bytes[i]);
  return btoa(s);
}

export async function verifyEd25519(
  publicKeyB64: string, signatureB64: string, message: Uint8Array,
): Promise<boolean> {
  try {
    const pk  = base64ToBytes(publicKeyB64);
    const sig = base64ToBytes(signatureB64);
    if (pk.length !== 32 || sig.length !== 64) return false;
    const key = await crypto.subtle.importKey("raw", pk, "Ed25519", false, ["verify"]);
    return await crypto.subtle.verify("Ed25519", key, sig, message);
  } catch {
    return false;
  }
}

// One import per isolate; keyed on the secret so a rotated key is picked up.
let cachedKey: { raw: string; key: CryptoKey } | null = null;

async function tunnelKey(env: Env): Promise<CryptoKey> {
  const raw = env.MOONGATE_TUNNEL_URL_KEY;
  if (!raw) throw new Error("MOONGATE_TUNNEL_URL_KEY not set");
  if (cachedKey && cachedKey.raw === raw) return cachedKey.key;
  const bytes = base64ToBytes(raw);
  if (bytes.length !== 32) {
    throw new Error(`MOONGATE_TUNNEL_URL_KEY must decode to 32 bytes; got ${bytes.length}`);
  }
  const key = await crypto.subtle.importKey("raw", bytes, "AES-GCM", false, ["encrypt", "decrypt"]);
  cachedKey = { raw, key };
  return key;
}

export async function encryptTunnelUrl(
  env: Env, url: string,
): Promise<{ ciphertextB64: string; nonceB64: string }> {
  const key   = await tunnelKey(env);
  const nonce = crypto.getRandomValues(new Uint8Array(12));
  const ct    = await crypto.subtle.encrypt(
    { name: "AES-GCM", iv: nonce }, key, new TextEncoder().encode(url),
  );
  return { ciphertextB64: bytesToBase64(new Uint8Array(ct)), nonceB64: bytesToBase64(nonce) };
}

// ---- muted IPs (see the Edge function's MOONGATE_MUTED_IPS comment) ----

export function isMuted(list: string | undefined, ip: string): boolean {
  if (!ip) return false;
  const entries = (list ?? "").split(",").map((s) => s.trim()).filter((s) => s.length > 0);
  return entries.some((e) => (e.endsWith(".") ? ip.startsWith(e) : ip === e));
}

// ---- the database write: record_heartbeat_v2 over PostgREST ----

export async function recordHeartbeat(
  env: Env, piPubKey: string, ciphertextB64: string, nonceB64: string,
  fetchImpl: typeof fetch = fetch,
): Promise<string> {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) throw new Error("SUPABASE_SERVICE_ROLE_KEY not set");
  const headers: Record<string, string> = { apikey: key, "Content-Type": "application/json" };
  // A legacy service_role key is a JWT and goes in Authorization too. The new
  // sb_secret_ keys are not JWTs and the gateway rejects them as a Bearer.
  if (key.split(".").length === 3) headers.Authorization = `Bearer ${key}`;

  const res = await fetchImpl(
    `${env.SUPABASE_URL.replace(/\/+$/, "")}/rest/v1/rpc/record_heartbeat_v2`,
    {
      method: "POST", headers,
      body: JSON.stringify({
        p_pi_public_key:        piPubKey,
        p_tunnel_url_enc_b64:   ciphertextB64,
        p_tunnel_url_nonce_b64: nonceB64,
      }),
    },
  );
  if (!res.ok) {
    throw new Error(`record_heartbeat_v2 HTTP ${res.status}: ${(await res.text()).slice(0, 200)}`);
  }
  const outcome = await res.json();
  if (typeof outcome !== "string") throw new Error("record_heartbeat_v2 returned a non-string");
  return outcome;
}

// ---- the handler ----

export async function handleHeartbeat(
  req: Request, env: Env, fetchImpl: typeof fetch = fetch,
  nowSeconds: () => number = () => Math.floor(Date.now() / 1000),
): Promise<Response> {
  if (req.method === "OPTIONS") return empty(204);
  if (req.method !== "POST") return notAllowed();

  if (Number(req.headers.get("content-length") ?? "0") > MAX_BODY_BYTES) {
    return badRequest("body too large");
  }
  let body: { pi_public_key?: unknown; tunnel_url?: unknown; timestamp?: unknown; signature?: unknown };
  try {
    const raw = await req.text();
    if (raw.length > MAX_BODY_BYTES) return badRequest("body too large");
    body = JSON.parse(raw);
  } catch {
    return badRequest("invalid_json");
  }
  if (body === null || typeof body !== "object") return badRequest("invalid_json");

  const { pi_public_key: piPubKey, tunnel_url: tunnelUrl, timestamp, signature } = body;

  if (typeof piPubKey !== "string") return badRequest("pi_public_key required");
  if (typeof tunnelUrl !== "string" || tunnelUrl.length === 0 || tunnelUrl.length > MAX_TUNNEL_URL_LENGTH) {
    return badRequest(`tunnel_url required (1-${MAX_TUNNEL_URL_LENGTH} chars)`);
  }
  if (typeof timestamp !== "number" || !Number.isFinite(timestamp)) {
    return badRequest("timestamp required (unix seconds)");
  }
  if (typeof signature !== "string") return badRequest("signature required");

  try {
    if (base64ToBytes(piPubKey).length !== 32) return badRequest("pi_public_key must decode to 32 bytes");
  } catch {
    return badRequest("invalid pi_public_key base64");
  }

  if (Math.abs(nowSeconds() - timestamp) > REPLAY_WINDOW_SECONDS) return unauthorized();

  const canonical = `moongate-heartbeat\n${piPubKey}\n${tunnelUrl}\n${timestamp}`;
  if (!(await verifyEd25519(piPubKey, signature, new TextEncoder().encode(canonical)))) {
    return unauthorized();
  }

  let outcome: string;
  try {
    const enc = await encryptTunnelUrl(env, tunnelUrl);
    outcome = await recordHeartbeat(env, piPubKey, enc.ciphertextB64, enc.nonceB64, fetchImpl);
  } catch (e) {
    console.error("heartbeat write failed", e);
    return internalError();
  }

  if (outcome === "ok") return empty(204);

  // Rowless. A muted spinner gets a calming 204 before anything else.
  const callerIp = req.headers.get("cf-connecting-ip") ?? "";
  if (isMuted(env.MOONGATE_MUTED_IPS, callerIp)) return empty(204);

  if (outcome === "revoked") return gone("printer_released");
  if (outcome === "not_found") return notFound();
  console.error("record_heartbeat_v2 unexpected outcome", outcome);
  return internalError();
}

export default {
  fetch(req: Request, env: Env): Promise<Response> {
    return handleHeartbeat(req, env);
  },
};
