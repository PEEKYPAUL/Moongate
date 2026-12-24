# Moongate heartbeat Worker

The printer heartbeat (`POST`, signed by the Pi every 5 minutes) running on
Cloudflare Workers instead of a Supabase Edge Function. It is a straight port
of `supabase/functions/printer-heartbeat`: same request, same signature check,
same answers (204 / 400 / 401 / 404 / 410 / 500), same database write through
the `record_heartbeat_v2` RPC.

**Why:** Supabase bills Edge Function calls (2M a month on Pro, 500k free) but
not database API calls. Heartbeats are about 90 % of all Edge Function calls.
Moving them here takes the project back under the free tier, and the Worker
fits Cloudflare's free plan (100k requests a day).

**What stays the same:** the app is unchanged. The tunnel URL is encrypted
with the same key as before, so `printer-access` on Supabase still decrypts
it. The Supabase `printer-heartbeat` function stays deployed for older plugins
and as the fallback: plugin 0.6.35+ sends to the Worker and falls back to
Supabase for any beat the Worker itself did not answer. That covers an
unreachable Worker and a 5xx, and also every answer Cloudflare gives in the
Worker's place: a 429 once the plan's daily quota is used up, a 403 from a
firewall rule, a 404 if the Worker is ever removed.

## Files

- `src/index.ts`: the Worker (no dependencies, WebCrypto only).
- `test/heartbeat.test.ts`: tests, run with `npm test` (Node 22.6+, no install).
- `wrangler.toml`: name, `SUPABASE_URL`, logs switched on.

## One-time setup

1. **Deploy access.** In Cloudflare: My Profile, API Tokens, Create Token,
   template "Edit Cloudflare Workers". In GitHub: Settings, Secrets and
   variables, Actions, add `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`.
2. **First deploy.** GitHub Actions, "Deploy heartbeat Worker", Run workflow
   on `master` (the job refuses any other branch).
   The Worker appears as `moongate-heartbeat` on the account's
   `*.workers.dev` subdomain.
3. **Worker secrets.** Cloudflare dashboard, Workers, `moongate-heartbeat`,
   Settings, Variables and Secrets, add as type Secret:
   - `SUPABASE_SERVICE_ROLE_KEY`: Supabase, Project Settings, API keys,
     the service role (or `sb_secret_`) key.
   - `MOONGATE_TUNNEL_URL_KEY`: the SAME value as the Supabase Edge Function
     secret of that name. A different key would break every remote
     connection until the next heartbeat lands on Supabase.
   - optional `MOONGATE_MUTED_IPS`: same meaning as on Supabase.
4. **Smoke test.** `curl -i -X POST https://moongate-heartbeat.<sub>.workers.dev -d '{}'`
   should answer `400 {"error":"bad_request","detail":"pi_public_key required"}`.
   A real Pi pointed at it (config.json `"heartbeat_url"`) should log
   `Heartbeat: reported tunnel URL` and `MOONGATE_STATUS` should say
   `Heartbeat route: Cloudflare Worker (0 fallbacks to Supabase)`.
5. **Switch the fleet.** Set `DEFAULT_HEARTBEAT_URL` in
   `klipper-plugin/moongate_standalone.py` to the Worker URL and ship the
   plugin (live-rig pass first).

## Watching it

Cloudflare dashboard, Workers, `moongate-heartbeat`, Observability: requests,
status codes and errors per minute. Per-caller IP counts (the spinner hunts on
the Supabase Logs Explorer) need the Logs view with the `cf-connecting-ip`
request header.
