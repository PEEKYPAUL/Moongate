// Tests for the /enroll-prepare signature check.
//
//   node --experimental-strip-types --test supabase/tests/enroll_signature.test.ts
//
// (Node 22.6+. Name the file: Node 22 does not take a folder.)

import { test } from "node:test";
import assert from "node:assert/strict";

import {
  checkEnrollSignature,
  enrollCanonical,
  REPLAY_WINDOW_SECONDS,
} from "../functions/enroll-prepare/signature.ts";

// Produced by the plugin's own signing path (the real DeviceKey and
// MoongatePlugin._enroll_signed in klipper-plugin/moongate_standalone.py)
// with the device key seeded from bytes 1..32 and the pairing code
// "GATE-1234-5678". Ed25519 signatures are deterministic, so this pins the
// canonical string on both sides: if either end changes it, this fails.
const PLUGIN_VECTOR = {
  piPubKey:  "ebVWLo/mVPlAeLES6KmLp5AfhTrmlb7X4OORC60ElmQ=",
  tokenHash: "bs3wq4yCj4Vld1s3aCB68HmJy0+1efT/PyKD7jDtM5U=",
  timestamp: 1797100000,
  signature:
    "yk+UEi5koHNswkJ6l0v9wMUuJBET55cD0i8ClHD1NK6N1WAf3Vx6CMDOCjpP/6/vCIEkA4cWlBki9poxUnyfAA==",
};

const b64 = (bytes: ArrayBuffer | Uint8Array) =>
  Buffer.from(bytes as ArrayBuffer).toString("base64");

async function freshKey() {
  const pair = (await crypto.subtle.generateKey(
    "Ed25519", true, ["sign", "verify"],
  )) as CryptoKeyPair;
  const piPubKey = b64(await crypto.subtle.exportKey("raw", pair.publicKey));
  const sign = async (text: string) =>
    b64(await crypto.subtle.sign("Ed25519", pair.privateKey, new TextEncoder().encode(text)));
  return { piPubKey, sign };
}

const HASH = b64(new Uint8Array(32).fill(7));
const NOW  = 1800000000;

test("a request signed by the plugin verifies", async () => {
  const verdict = await checkEnrollSignature(PLUGIN_VECTOR, PLUGIN_VECTOR.timestamp);
  assert.equal(verdict, "ok");
});

test("canonical string is the documented one", () => {
  assert.equal(
    enrollCanonical("PK", "HASH", 123),
    "moongate-enroll\nPK\nHASH\n123",
  );
});

test("a fresh key signs and verifies; either edge of the window is accepted", async () => {
  const { piPubKey, sign } = await freshKey();
  for (const ts of [NOW, NOW - REPLAY_WINDOW_SECONDS, NOW + REPLAY_WINDOW_SECONDS]) {
    const signature = await sign(enrollCanonical(piPubKey, HASH, ts));
    assert.equal(
      await checkEnrollSignature({ piPubKey, tokenHash: HASH, timestamp: ts, signature }, NOW),
      "ok",
    );
  }
});

test("outside the window is stale, whichever way the clock is off", async () => {
  const { piPubKey, sign } = await freshKey();
  for (const ts of [NOW - REPLAY_WINDOW_SECONDS - 1, NOW + REPLAY_WINDOW_SECONDS + 1]) {
    const signature = await sign(enrollCanonical(piPubKey, HASH, ts));
    assert.equal(
      await checkEnrollSignature({ piPubKey, tokenHash: HASH, timestamp: ts, signature }, NOW),
      "stale",
    );
  }
});

test("a signature does not carry over to another hash, key or time", async () => {
  const a = await freshKey();
  const b = await freshKey();
  const signature = await a.sign(enrollCanonical(a.piPubKey, HASH, NOW));
  const otherHash = b64(new Uint8Array(32).fill(9));

  assert.equal(
    await checkEnrollSignature(
      { piPubKey: a.piPubKey, tokenHash: otherHash, timestamp: NOW, signature }, NOW),
    "bad_signature",
  );
  assert.equal(
    await checkEnrollSignature(
      { piPubKey: b.piPubKey, tokenHash: HASH, timestamp: NOW, signature }, NOW),
    "bad_signature",
  );
  assert.equal(
    await checkEnrollSignature(
      { piPubKey: a.piPubKey, tokenHash: HASH, timestamp: NOW + 1, signature }, NOW),
    "bad_signature",
  );
});

test("garbage signatures are refused, not thrown", async () => {
  const { piPubKey } = await freshKey();
  for (const signature of ["", "not base64 !!", b64(new Uint8Array(64)), b64(new Uint8Array(10))]) {
    assert.equal(
      await checkEnrollSignature({ piPubKey, tokenHash: HASH, timestamp: NOW, signature }, NOW),
      "bad_signature",
    );
  }
});

test("no signature fields at all is 'unsigned' (an older plugin)", async () => {
  const { piPubKey } = await freshKey();
  assert.equal(
    await checkEnrollSignature(
      { piPubKey, tokenHash: HASH, timestamp: undefined, signature: undefined }, NOW),
    "unsigned",
  );
});

test("half a signature, or the wrong types, is malformed", async () => {
  const { piPubKey, sign } = await freshKey();
  const signature = await sign(enrollCanonical(piPubKey, HASH, NOW));
  const cases: Array<{ timestamp: unknown; signature: unknown }> = [
    { timestamp: NOW,        signature: undefined },
    { timestamp: undefined,  signature },
    { timestamp: String(NOW), signature },
    { timestamp: NOW + 0.5,  signature },
    { timestamp: null,       signature: null },
    { timestamp: NOW,        signature: 42 },
  ];
  for (const c of cases) {
    assert.equal(
      await checkEnrollSignature({ piPubKey, tokenHash: HASH, ...c }, NOW),
      "malformed",
    );
  }
});
