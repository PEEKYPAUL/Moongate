-- Moongate - attempt limit on pairing claims.
--
-- A pairing code is short enough to type by hand, so the number of wrong
-- codes one app identity may submit is now capped: 10 failed claims inside a
-- rolling hour, after which claim_printer answers 'rate_limited' (the
-- printer-claim Edge Function turns that into HTTP 429) until the hour is up.
-- A correct code is refused too while the cap is reached, and a successful
-- claim does not clear the count.
--
-- This migration:
--   1. claim_failures - one row per app identity: failures in the current
--      window. Closed to clients like every other internal table.
--   2. claim_printer  - same signature and grants. Takes the caller's
--      claim_failures row FOR UPDATE first, so one identity's claims run one
--      at a time and parallel requests cannot outrun the cap; counts every
--      'not_found' outcome; also locks the enrollment row it reads.
--   3. moongate_cleanup_inactive - also prunes claim_failures rows whose
--      window ended more than a day ago.
--
-- Deploy order: MIGRATION FIRST, then
-- `supabase functions deploy printer-claim`. Either half alone is safe: the
-- old function answers the new status with its existing 404, and the new
-- function never sees the status from the old RPC.
--
-- Idempotent. Safe to re-run.

BEGIN;

-- ============================================================================
-- 1. claim_failures
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.claim_failures (
  user_id      uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  window_start timestamptz NOT NULL DEFAULT now(),
  fail_count   int         NOT NULL DEFAULT 0
);

COMMENT ON TABLE public.claim_failures IS
  'Failed pairing claims per app identity in the current one-hour window. Written only by claim_printer.';

-- Grants, RLS and policies as ONE unit (see 20260923120000_explicit_table_grants):
-- service role only, RLS on, no policy = closed to clients.
REVOKE ALL ON TABLE public.claim_failures FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.claim_failures TO service_role;
ALTER TABLE public.claim_failures ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- 2. claim_printer (CREATE OR REPLACE keeps the service_role-only EXECUTE
--    grant from 20260619170000_lock_rpc_execute_to_service_role)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.claim_printer(
  p_token_hash_b64 text,
  p_pi_public_key  text,
  p_name           text,
  p_user_id        uuid
)
RETURNS table(printer_id uuid, status text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  c_max_failures CONSTANT int      := 10;
  c_window       CONSTANT interval := interval '1 hour';

  v_fail               claim_failures%ROWTYPE;
  v_token              enrollment_tokens%ROWTYPE;
  v_existing_id        uuid;
  v_existing_owner     uuid;
  v_new_id             uuid;
  v_effective_pubkey   text;
  v_bad                boolean := false;
BEGIN
  -- Serialise this identity's claims on its own counter row.
  INSERT INTO claim_failures (user_id) VALUES (p_user_id)
  ON CONFLICT (user_id) DO NOTHING;

  SELECT * INTO v_fail
  FROM claim_failures
  WHERE user_id = p_user_id
  FOR UPDATE;

  IF v_fail.window_start <= now() - c_window THEN
    -- The old window is over: start a fresh one.
    UPDATE claim_failures
    SET window_start = now(), fail_count = 0
    WHERE user_id = p_user_id;
    v_fail.fail_count := 0;
  ELSIF v_fail.fail_count >= c_max_failures THEN
    RETURN QUERY SELECT NULL::uuid, 'rate_limited'::text;
    RETURN;
  END IF;

  SELECT * INTO v_token
  FROM enrollment_tokens
  WHERE token_hash = decode(p_token_hash_b64, 'base64')
  FOR UPDATE;

  IF NOT FOUND
     OR v_token.expires_at < now()
     OR v_token.used_at IS NOT NULL
  THEN
    v_bad := true;
  -- Defense-in-depth check: when the caller supplied a pubkey (QR-scan
  -- path), it must match what the Pi pre-registered. Manual code entry
  -- passes NULL and skips this check - the server-side enrollment row
  -- IS the source of truth for which Pi this token belongs to.
  ELSIF p_pi_public_key IS NOT NULL
     AND v_token.pi_public_key <> p_pi_public_key
  THEN
    v_bad := true;
  END IF;

  IF v_bad THEN
    UPDATE claim_failures
    SET fail_count = fail_count + 1
    WHERE user_id = p_user_id;

    RETURN QUERY SELECT NULL::uuid, 'not_found'::text;
    RETURN;
  END IF;

  v_effective_pubkey := v_token.pi_public_key;

  SELECT id, owner_user_id INTO v_existing_id, v_existing_owner
  FROM printers
  WHERE pi_public_key = v_effective_pubkey AND revoked_at IS NULL;

  IF v_existing_id IS NOT NULL THEN
    IF v_existing_owner = p_user_id THEN
      UPDATE enrollment_tokens
      SET used_at = now(), used_by_user_id = p_user_id
      WHERE pi_public_key = v_effective_pubkey;

      RETURN QUERY SELECT v_existing_id, 'ok'::text;
      RETURN;
    END IF;

    RETURN QUERY SELECT v_existing_id, 'already_paired'::text;
    RETURN;
  END IF;

  INSERT INTO printers (owner_user_id, name, pi_public_key)
  VALUES (p_user_id, p_name, v_effective_pubkey)
  RETURNING id INTO v_new_id;

  UPDATE enrollment_tokens
  SET used_at = now(), used_by_user_id = p_user_id
  WHERE pi_public_key = v_effective_pubkey;

  RETURN QUERY SELECT v_new_id, 'ok'::text;
END;
$$;

COMMENT ON FUNCTION public.claim_printer IS
  'Called by Edge Function printer-claim. Atomic claim with idempotent re-pair for same owner; constant error shape for unauthorized callers; at most 10 failed claims per identity per hour (then rate_limited). p_pi_public_key is OPTIONAL - when NULL, the server-side enrollment_tokens.pi_public_key is used as the authoritative key (supports manual code entry as a camera-failure fallback).';

-- ============================================================================
-- 3. moongate_cleanup_inactive (CREATE OR REPLACE keeps its grants)
-- ============================================================================

CREATE OR REPLACE FUNCTION public.moongate_cleanup_inactive()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  deleted_stale    int;
  deleted_revoked  int;
  deleted_tokens   int;
  deleted_failures int;
BEGIN
  -- 1. Stale printers (no heartbeat in 6 weeks)
  DELETE FROM public.printers
  WHERE revoked_at IS NULL
    AND (
      (last_seen IS NULL AND created_at < now() - interval '6 weeks')
      OR last_seen < now() - interval '6 weeks'
    );
  GET DIAGNOSTICS deleted_stale = ROW_COUNT;

  -- 2. Old soft-deleted printers (1-week audit window)
  DELETE FROM public.printers
  WHERE revoked_at < now() - interval '1 week';
  GET DIAGNOSTICS deleted_revoked = ROW_COUNT;

  -- 3. Expired enrollment tokens (1-day grace)
  DELETE FROM public.enrollment_tokens
  WHERE expires_at < now() - interval '1 day';
  GET DIAGNOSTICS deleted_tokens = ROW_COUNT;

  -- 4. Claim-failure counters whose window ended over a day ago
  DELETE FROM public.claim_failures
  WHERE window_start < now() - interval '1 day';
  GET DIAGNOSTICS deleted_failures = ROW_COUNT;

  RAISE NOTICE 'moongate_cleanup: % stale, % revoked, % tokens, % claim counters',
    deleted_stale, deleted_revoked, deleted_tokens, deleted_failures;
END;
$$;

COMMIT;

-- ============================================================================
-- VERIFY (SQL Editor)
--
--   select relrowsecurity from pg_class where relname = 'claim_failures';
--     -> true
--   select grantee, string_agg(privilege_type, ',' order by privilege_type)
--   from information_schema.role_table_grants
--   where table_schema = 'public' and table_name = 'claim_failures'
--     and grantee in ('anon', 'authenticated', 'service_role')
--   group by grantee;
--     -> service_role | DELETE,INSERT,SELECT,UPDATE   (one row only)
--   select has_function_privilege('anon', 'public.claim_printer(text,text,text,uuid)', 'EXECUTE'),
--          has_function_privilege('service_role', 'public.claim_printer(text,text,text,uuid)', 'EXECUTE');
--     -> false | true
-- ============================================================================
