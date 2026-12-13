// Run: npm test (Node 22.6+, no other deps). The handler takes the database
// fetch as a parameter, so these run with no network and no Supabase.

import { test } from "node:test";
import assert from "node:assert/strict";
import {
  handleHeartbeat, isMuted, bytesToBase64, base64ToBytes, MAX_BODY_BYTES, type Env,
} from "../src/index.ts";

const NOW = 1_800_000_000;
const TUNNEL_KEY = bytesToBase64(new Uint8Array(32).fill(7));

function env(extra: Partial<Env> = {}): Env {
  return {
    SUPABASE_URL:              "https://example.supabase.co/",
    SUPABASE_SERVICE_ROLE_KEY: "aaa.bbb.ccc",
    MOONGATE_TUNNEL_URL_KEY:   TUNNEL_KEY,
    ...extra,
  };
}

async function piKeys() {
  const kp = await crypto.subtle.generateKey("Ed25519", true, ["sign", "verify"]) as CryptoKeyPair;
  const raw = new Uint8Array(await crypto.subtle.exportKey("raw", kp.publicKey));
  return { priv: kp.privateKey, pubB64: bytesToBase64(raw) };
}

async function signedBody(
  priv: CryptoKey, pubB64: string, tunnel = "https://abc.trycloudflare.com", ts = NOW,
) {
  const canonical = `moongate-heartbeat\n${pubB64}\n${tunnel}\n${ts}`;
  const sig = new Uint8Array(await crypto.subtle.sign("Ed25519", priv, new TextEncoder().encode(canonical)));
  return { pi_public_key: pubB64, tunnel_url: tunnel, timestamp: ts, signature: bytesToBase64(sig) };
}

function post(body: unknown, ip = "", raw?: string): Request {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (ip) headers["cf-connecting-ip"] = ip;
  return new Request("https://hb.example/", { method: "POST", headers, body: raw ?? JSON.stringify(body) });
}

type Call = { url: string; init: RequestInit };

function rpcAnswer(outcome: unknown, status = 200) {
  const calls: Call[] = [];
  const fetchImpl = (async (url: string, init: RequestInit) => {
    calls.push({ url, init });
    return new Response(JSON.stringify(outcome), { status });
  }) as unknown as typeof fetch;
  return { calls, fetchImpl };
}

const clock = () => NOW;

test("valid heartbeat writes through the RPC and answers 204", async () => {
  const { priv, pubB64 } = await piKeys();
  const { calls, fetchImpl } = rpcAnswer("ok");
  const res = await handleHeartbeat(post(await signedBody(priv, pubB64)), env(), fetchImpl, clock);
  assert.equal(res.status, 204);
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url, "https://example.supabase.co/rest/v1/rpc/record_heartbeat_v2");
  const h = calls[0].init.headers as Record<string, string>;
  assert.equal(h.apikey, "aaa.bbb.ccc");
  assert.equal(h.Authorization, "Bearer aaa.bbb.ccc");
  const sent = JSON.parse(calls[0].init.body as string);
  assert.equal(sent.p_pi_public_key, pubB64);
  assert.equal(base64ToBytes(sent.p_tunnel_url_nonce_b64).length, 12);
});

test("the stored ciphertext decrypts to the tunnel URL with the shared key", async () => {
  const { priv, pubB64 } = await piKeys();
  const { calls, fetchImpl } = rpcAnswer("ok");
  await handleHeartbeat(post(await signedBody(priv, pubB64, "https://xyz.trycloudflare.com")), env(), fetchImpl, clock);
  const sent = JSON.parse(calls[0].init.body as string);
  const key = await crypto.subtle.importKey("raw", base64ToBytes(TUNNEL_KEY), "AES-GCM", false, ["decrypt"]);
  const pt = await crypto.subtle.decrypt(
    { name: "AES-GCM", iv: base64ToBytes(sent.p_tunnel_url_nonce_b64) }, key,
    base64ToBytes(sent.p_tunnel_url_enc_b64),
  );
  assert.equal(new TextDecoder().decode(pt), "https://xyz.trycloudflare.com");
});

test("an sb_secret_ key goes in apikey only, never as a Bearer", async () => {
  const { priv, pubB64 } = await piKeys();
  const { calls, fetchImpl } = rpcAnswer("ok");
  await handleHeartbeat(post(await signedBody(priv, pubB64)),
    env({ SUPABASE_SERVICE_ROLE_KEY: "sb_secret_xyz" }), fetchImpl, clock);
  const h = calls[0].init.headers as Record<string, string>;
  assert.equal(h.apikey, "sb_secret_xyz");
  assert.equal(h.Authorization, undefined);
});

test("not_found answers 404 with the server's marker body", async () => {
  const { priv, pubB64 } = await piKeys();
  const res = await handleHeartbeat(post(await signedBody(priv, pubB64)), env(), rpcAnswer("not_found").fetchImpl, clock);
  assert.equal(res.status, 404);
  assert.deepEqual(await res.json(), { error: "not_found" });
});

test("revoked answers 410 printer_released", async () => {
  const { priv, pubB64 } = await piKeys();
  const res = await handleHeartbeat(post(await signedBody(priv, pubB64)), env(), rpcAnswer("revoked").fetchImpl, clock);
  assert.equal(res.status, 410);
  assert.deepEqual(await res.json(), { error: "printer_released" });
});

test("a muted IP gets 204 on a rowless answer, exact and prefix", async () => {
  const { priv, pubB64 } = await piKeys();
  const e = env({ MOONGATE_MUTED_IPS: "10.0.0.9, 87.122.16." });
  for (const ip of ["10.0.0.9", "87.122.16.205"]) {
    const res = await handleHeartbeat(post(await signedBody(priv, pubB64), ip), e, rpcAnswer("not_found").fetchImpl, clock);
    assert.equal(res.status, 204, ip);
  }
  const other = await handleHeartbeat(post(await signedBody(priv, pubB64), "10.0.0.99"), e, rpcAnswer("not_found").fetchImpl, clock);
  assert.equal(other.status, 404);
});

test("isMuted never matches an empty caller IP", () => {
  assert.equal(isMuted("1.2.3.", ""), false);
  assert.equal(isMuted(undefined, "1.2.3.4"), false);
});

test("a tampered signature is 401 and never reaches the database", async () => {
  const { priv, pubB64 } = await piKeys();
  const body = await signedBody(priv, pubB64);
  body.tunnel_url = "https://evil.trycloudflare.com";
  const { calls, fetchImpl } = rpcAnswer("ok");
  const res = await handleHeartbeat(post(body), env(), fetchImpl, clock);
  assert.equal(res.status, 401);
  assert.equal(calls.length, 0);
});

test("a timestamp outside the 60 s window is 401", async () => {
  const { priv, pubB64 } = await piKeys();
  const { calls, fetchImpl } = rpcAnswer("ok");
  const stale = await handleHeartbeat(post(await signedBody(priv, pubB64, undefined, NOW - 61)), env(), fetchImpl, clock);
  assert.equal(stale.status, 401);
  const edge = await handleHeartbeat(post(await signedBody(priv, pubB64, undefined, NOW + 60)), env(), fetchImpl, clock);
  assert.equal(edge.status, 204);
  assert.equal(calls.length, 1);
});

test("malformed requests are 400, other methods 405, preflight 204", async () => {
  const { fetchImpl } = rpcAnswer("ok");
  assert.equal((await handleHeartbeat(post(null, "", "{not json"), env(), fetchImpl, clock)).status, 400);
  assert.equal((await handleHeartbeat(post(null), env(), fetchImpl, clock)).status, 400);
  assert.equal((await handleHeartbeat(post({ pi_public_key: "AAAA", tunnel_url: "https://a", timestamp: NOW, signature: "x" }), env(), fetchImpl, clock)).status, 400);
  assert.equal((await handleHeartbeat(post({ pi_public_key: bytesToBase64(new Uint8Array(32)), tunnel_url: "x".repeat(257), timestamp: NOW, signature: "x" }), env(), fetchImpl, clock)).status, 400);
  assert.equal((await handleHeartbeat(new Request("https://hb.example/"), env(), fetchImpl, clock)).status, 405);
  assert.equal((await handleHeartbeat(new Request("https://hb.example/", { method: "OPTIONS" }), env(), fetchImpl, clock)).status, 204);
});

test("an oversized body is 400 before it is parsed or reaches the database", async () => {
  const { calls, fetchImpl } = rpcAnswer("ok");
  const { priv, pubB64 } = await piKeys();
  const good = await signedBody(priv, pubB64);
  // Valid and signed, but padded past the cap.
  const padded = JSON.stringify({ ...good, pad: "x".repeat(MAX_BODY_BYTES) });
  const res = await handleHeartbeat(post(null, "", padded), env(), fetchImpl, clock);
  assert.equal(res.status, 400);
  assert.deepEqual(await res.json(), { error: "bad_request", detail: "body too large" });
  // A declared length over the cap is refused without reading the body.
  const declared = new Request("https://hb.example/", {
    method: "POST", body: JSON.stringify(good),
    headers: { "Content-Type": "application/json", "content-length": String(MAX_BODY_BYTES + 1) },
  });
  assert.equal((await handleHeartbeat(declared, env(), fetchImpl, clock)).status, 400);
  assert.equal(calls.length, 0);
  // The same heartbeat without the padding still lands.
  assert.equal((await handleHeartbeat(post(good), env(), fetchImpl, clock)).status, 204);
});

test("a database failure is 500, not a false 404", async () => {
  const { priv, pubB64 } = await piKeys();
  const res = await handleHeartbeat(post(await signedBody(priv, pubB64)), env(), rpcAnswer({ message: "boom" }, 500).fetchImpl, clock);
  assert.equal(res.status, 500);
});

test("a missing tunnel key is 500", async () => {
  const { priv, pubB64 } = await piKeys();
  const res = await handleHeartbeat(post(await signedBody(priv, pubB64)),
    env({ MOONGATE_TUNNEL_URL_KEY: "" }), rpcAnswer("ok").fetchImpl, clock);
  assert.equal(res.status, 500);
});
