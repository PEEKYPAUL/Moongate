// Tests for the shared secret comparison used by /read-feedback.
//
//   node --experimental-strip-types --test supabase/tests/secrets_equal.test.ts
//
// (Node 22.6+. Name the file: Node 22 does not take a folder.)

import { test } from "node:test";
import assert from "node:assert/strict";

import { secretsEqual } from "../functions/_shared/cryptoUtils.ts";

test("equal secrets match", async () => {
  assert.equal(await secretsEqual("s3cret-key", "s3cret-key"), true);
  assert.equal(await secretsEqual("", ""), true);
});

test("a different secret does not match", async () => {
  assert.equal(await secretsEqual("s3cret-key", "s3cret-kez"), false);
  assert.equal(await secretsEqual("S3cret-key", "s3cret-key"), false);
});

test("a prefix, a longer value and an empty value do not match", async () => {
  assert.equal(await secretsEqual("s3cret", "s3cret-key"), false);
  assert.equal(await secretsEqual("s3cret-key-and-more", "s3cret-key"), false);
  assert.equal(await secretsEqual("", "s3cret-key"), false);
  assert.equal(await secretsEqual("s3cret-key", ""), false);
});

test("non-ASCII secrets are compared by their bytes", async () => {
  assert.equal(await secretsEqual("clé-secrète", "clé-secrète"), true);
  assert.equal(await secretsEqual("clé-secrète", "cle-secrete"), false);
});
