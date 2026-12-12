// POST /functions/v1/enroll-prepare
//
// Called by the Pi when MOONGATE_PAIR is run. Pre-registers a hash of the
// enrollment token (the Pi keeps the raw token secret, only shares it via QR).
//
// No JWT required - the Pi has no user identity yet. From plugin 0.6.33 the
// request is signed with the Pi's Ed25519 device key instead, exactly like the
// heartbeat, so a pairing for a key can only be opened by the Pi that holds it:
//
//   canonical = "moongate-enroll\n<pi_public_key>\n<token_hash>\n<timestamp>"
//
// A signed request that fails the check is always refused. A request with no
// signature (a plugin older than 0.6.33) is accepted until the secret
// MOONGATE_ENROLL_REQUIRE_SIGNATURE is set to "1"; after that it gets a 426
// telling the user to update the plugin. See signature.ts.
//
// Request body:
//   {
//     "pi_public_key": "<base64 Ed25519 pubkey, 32 bytes>",
//     "token_hash":    "<base64 SHA-256 of the raw enrollment token, 32 bytes>",
//     "timestamp":     <unix seconds>,                    // plugin 0.6.33+
//     "signature":     "<base64 Ed25519 signature>"       // plugin 0.6.33+
//   }
//
// Response 200:
//   { "expires_at": "<ISO8601>" }
//
// Errors:
//   400 - malformed body
//   401 - signed, but the signature does not verify or the timestamp is more
//         than 60 s from server time
//   426 - unsigned while signatures are required (update the plugin)
//   500 - internal

import { handleCorsPreflight } from "../_shared/cors.ts";
import {
  jsonResponse, badRequest, unauthorized, upgradeRequired,
  methodNotAllowed, internalError,
} from "../_shared/responses.ts";
import { adminClient } from "../_shared/supabaseClients.ts";
import { base64ToBytes } from "../_shared/cryptoUtils.ts";
import { checkEnrollSignature } from "./signature.ts";

const TTL_SECONDS = 600; // 10 minutes

// Off until the fleet has moved to plugin 0.6.33+ (every unsigned request is
// logged below, so the Logs Explorer shows when that is).
const REQUIRE_SIGNATURE =
  (Deno.env.get("MOONGATE_ENROLL_REQUIRE_SIGNATURE") ?? "") === "1";

Deno.serve(async (req) => {
  const preflight = handleCorsPreflight(req);
  if (preflight) return preflight;
  if (req.method !== "POST") return methodNotAllowed();

  let body: {
    pi_public_key?: unknown;
    token_hash?:    unknown;
    timestamp?:     unknown;
    signature?:     unknown;
  };
  try {
    body = await req.json();
  } catch {
    return badRequest("invalid_json");
  }

  const piPubKey = body.pi_public_key;
  const tokenHash = body.token_hash;
  if (typeof piPubKey !== "string" || typeof tokenHash !== "string") {
    return badRequest("pi_public_key and token_hash required as base64 strings");
  }

  try {
    const pkBytes   = base64ToBytes(piPubKey);
    const hashBytes = base64ToBytes(tokenHash);
    if (pkBytes.length   !== 32) return badRequest("pi_public_key must decode to 32 bytes");
    if (hashBytes.length !== 32) return badRequest("token_hash must decode to 32 bytes");
  } catch {
    return badRequest("invalid base64");
  }

  const verdict = await checkEnrollSignature(
    { piPubKey, tokenHash, timestamp: body.timestamp, signature: body.signature },
    Math.floor(Date.now() / 1000),
  );
  switch (verdict) {
    case "ok":
      break;
    case "unsigned":
      if (REQUIRE_SIGNATURE) {
        return upgradeRequired("update the Moongate plugin, then pair again");
      }
      console.log("enroll-prepare: unsigned request accepted (plugin older than 0.6.33)");
      break;
    case "malformed":
      return badRequest("timestamp (unix seconds) and signature must be sent together");
    default: // "stale" | "bad_signature" - one shape, like the heartbeat
      return unauthorized();
  }

  const db = adminClient();
  const { data, error } = await db.rpc("upsert_enrollment_token", {
    p_pi_public_key:  piPubKey,
    p_token_hash_b64: tokenHash,
    p_ttl_seconds:    TTL_SECONDS,
  });

  if (error) {
    console.error("enroll-prepare rpc error", error);
    return internalError();
  }

  return jsonResponse({ expires_at: data });
});
