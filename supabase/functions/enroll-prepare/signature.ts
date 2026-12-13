// The signature check for /enroll-prepare, kept out of index.ts so it has no
// Deno-only imports and runs under plain Node too:
//
//   node --experimental-strip-types --test supabase/tests/enroll_signature.test.ts

import { verifyEd25519 } from "../_shared/cryptoUtils.ts";

export const REPLAY_WINDOW_SECONDS = 60;

export type EnrollSignatureVerdict =
  | "ok"             // signed, inside the window, verifies against the key
  | "unsigned"       // neither field sent (a plugin older than 0.6.33)
  | "malformed"      // one field missing, or of the wrong type
  | "stale"          // timestamp outside the replay window
  | "bad_signature";

/** The exact bytes the Pi signs. Must match klipper-plugin/moongate_standalone.py. */
export function enrollCanonical(
  piPubKey: string,
  tokenHash: string,
  timestamp: number,
): string {
  return `moongate-enroll\n${piPubKey}\n${tokenHash}\n${timestamp}`;
}

export async function checkEnrollSignature(
  input: {
    piPubKey:  string;
    tokenHash: string;
    timestamp: unknown;
    signature: unknown;
  },
  nowSeconds: number,
): Promise<EnrollSignatureVerdict> {
  const { piPubKey, tokenHash, timestamp, signature } = input;

  if (timestamp === undefined && signature === undefined) return "unsigned";
  if (
    typeof timestamp !== "number" || !Number.isInteger(timestamp) ||
    typeof signature !== "string"
  ) {
    return "malformed";
  }
  if (Math.abs(nowSeconds - timestamp) > REPLAY_WINDOW_SECONDS) return "stale";

  const message = new TextEncoder().encode(
    enrollCanonical(piPubKey, tokenHash, timestamp),
  );
  return (await verifyEd25519(piPubKey, signature, message)) ? "ok" : "bad_signature";
}
