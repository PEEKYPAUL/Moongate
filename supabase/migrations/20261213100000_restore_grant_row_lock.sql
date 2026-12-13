-- Moongate - redeem_restore_grant takes the grant row under a lock.
--
-- A restore code is single-use. Two redemptions of the same code arriving at
-- the same moment are now handled one after the other: the second waits for
-- the first to finish, then sees the code as used and gets the same
-- 'not_found' answer as any other invalid code.
--
-- Same signature, same return shape, same grants (CREATE OR REPLACE keeps the
-- service_role-only EXECUTE set by 20260619170000). The only change to the
-- body is FOR UPDATE on the first SELECT.
--
-- Idempotent. Safe to re-run.

BEGIN;

CREATE OR REPLACE FUNCTION public.redeem_restore_grant(
  p_token_hash_b64 text,
  p_new_user_id    uuid
)
RETURNS table(printer_id uuid, printer_name text, status text)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_grant restore_grants%ROWTYPE;
BEGIN
  SELECT * INTO v_grant
  FROM restore_grants
  WHERE token_hash = decode(p_token_hash_b64, 'base64')
  FOR UPDATE;

  IF NOT FOUND
     OR v_grant.expires_at < now()
     OR v_grant.used_at IS NOT NULL
  THEN
    RETURN QUERY SELECT NULL::uuid, NULL::text, 'not_found'::text;
    RETURN;
  END IF;

  -- Re-home the grantor's live printers onto the redeeming identity and
  -- return exactly those rows.
  RETURN QUERY
  WITH rebound AS (
    UPDATE printers
    SET owner_user_id = p_new_user_id
    WHERE owner_user_id = v_grant.user_id
      AND revoked_at IS NULL
    RETURNING id, name
  )
  SELECT rebound.id, rebound.name, 'ok'::text FROM rebound;

  -- Single-use: consume the grant.
  UPDATE restore_grants
  SET used_at = now(), used_by_user_id = p_new_user_id
  WHERE token_hash = v_grant.token_hash;
END;
$$;

COMMENT ON FUNCTION public.redeem_restore_grant IS
  'Called by Edge Function redeem-restore-grant. Locks the grant row, validates it (exists, not expired, not used), re-assigns the grantor''s live printers to the redeemer, marks the grant used, returns the rebound printers. Single-use.';

COMMIT;
