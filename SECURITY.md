# Security

> The README has a [TL;DR version](README.md#how-it-works) of the architecture. This is the longer write-up - what we defend, what we don't, and how to verify both. If you find something wrong here please open an issue or contact me directly (see [Reporting a vulnerability](#reporting-a-vulnerability) below).

---

## What changed in v0.4

The v0.2 version of this document documented a known hole in the original Cloudflare-Quick-Tunnel design: the tunnel terminated at nginx on the Pi, which served Mainsail to anyone with the URL. **v0.4 closes that hole.** The Cloudflare tunnel now terminates at an auth proxy on the Pi that rejects any request without a short-lived signed access token; nginx and Moonraker are no longer reachable directly from the internet.

If you're running v0.2.x and want the protection in v0.4: re-install via the v0.4 `install.sh` and re-pair. No data migrates from v0.2 - it's a hard cutover.

---

## Threat model

What Moongate **claims** to protect (v0.4):

| You | Adversary | Defence |
|---|---|---|
| Your printer is paired | A stranger somehow learning the tunnel URL - saw your screen, fished it out of a log, social-engineered a friend | The Pi-side auth proxy gates every internet-facing path behind a short-lived signed access token. The URL alone returns flat `401 Unauthorized` with a constant-length 13-byte body, no `WWW-Authenticate`, no `Server` header, no fingerprint of what's running underneath. **Empirically verified** across a 35-vector attack matrix on a live tunnel - see [Verifying the promise](#verifying-the-promise) below |
| You scanned the QR code on your PC | A bystander seeing the screen for a few seconds | Pair codes are time-limited, attempt-capped, single-use. The pair page is **LAN-only** - visiting the equivalent URL through the tunnel returns 401 |
| You installed the app on your phone | Another app on the same phone trying to read your session | The cloud session lives in the app's private storage (sandboxed to the app's UID; no other app can read it without root), and it is an anonymous, printer-scoped session with no credentials behind it. The app-lock PIN hash goes further, via `flutter_secure_storage` → Android Keystore |
| You lost the phone | Whoever finds it tries to control your printer | Un-pair the printer from any other paired device - `Dashboard → Remove printer`. The cloud middleman releases the association and any cached tokens become useless. The lost phone must re-pair from scratch (which requires being on your home WiFi) to recover access |
| Someone records a request mid-flight | Replays it later | Every request goes over HTTPS (tunnel) or HTTP-on-LAN. Access tokens are short-lived (minutes, not days); the replay window is small, and the same token never works again after refresh |
| You're at a friend's house showing the app | His WiFi happens to share your home subnet AND an unrelated device sits at your printer's LAN IP | The LAN attempt fails to produce a valid Moongate-shaped response - the tile falls through to the tunnel within ~2 s |

What Moongate **does not** claim to protect:

| Situation | Why we can't help |
|---|---|
| The Pi itself is compromised (rooted, malicious user has shell) | The device signing key lives on the Pi. If an attacker has root, they can sign requests. We rely on standard POSIX file permissions (mode 0600, owner-only) - sufficient against the standard "other Pi user" / "Moonraker bug grants read access to non-owner files" cases, useless against root. **You must trust your Pi.** |
| Your unlocked phone is in a hostile party's hands | The app sandbox stops other apps from reading the session; it doesn't stop someone using the unlocked app interactively. They have the same access you would (the optional app lock is what stands in their way) |
| The cloud middleman is compromised | The middleman's compromise is bounded - it can issue tokens but cannot send G-code. An attacker who fully compromises the middleman could issue tokens for any printer paired to it. We rely on the operator's security; the [`docs/v0.3-supabase-design.md`](docs/v0.3-supabase-design.md) design doc covers the specific isolation guarantees and the layered defences (per-tenant database-side isolation, per-Pi key binding, per-tenant token-claim binding) |
| Cloudflare is compromised or compelled (subpoena, court order) | Cloudflare terminates TLS at their edge. They see request URLs, headers, and bodies in plaintext for the leg between your phone and the edge. Their ToS apply. If this is unacceptable, swap `cloudflared` for any other tunnel that points at the auth proxy's port - Moongate doesn't care which tunnel you use |
| HTTP traffic between your phone and the Pi is sniffed on your LAN | Local Moonraker is plain HTTP. This is the standard Klipper setup, not a Moongate choice. The access token is sent in headers; on LAN, anyone with the WiFi password who is actively MITM-ing your TCP can read it. If you need LAN encryption, put nginx + TLS in front of Moonraker (outside Moongate's scope) |
| You port-forward port 80 / 7125 from your router to the Pi | Don't. The whole point of the tunnel + auth proxy is so you never need to. If you do anyway, the public LAN port bypasses the auth proxy and anyone who finds the IP can hammer Moonraker directly |
| Someone on your own LAN (or inside your VPN) targets a **Direct (LAN/VPN)** printer | Direct mode deliberately trusts what Moonraker trusts: anyone your `[authorization] trusted_clients` admits has Moonraker-level control - the same standing Mainsail and Fluidd have on every stock install. Moongate adds no second gate on the LAN, and your VPN's membership *is* the remote perimeter. See [Direct (LAN/VPN) mode](#direct-lanvpn-mode-v0951) |
| A malicious developer pushes a backdoored APK | All releases are GitHub Actions builds from `master`. You can read the commits. You can build the APK yourself (see [DEVELOPMENT.md](DEVELOPMENT.md)) |
| You pair a friend's phone and they later misuse it | Once paired, a phone has full operator-level control over the printer. Same as handing them the Mainsail URL on your LAN. Un-pair the device from `Dashboard → Remove printer` when you no longer want them to have access |

---

## What the tunnel actually exposes (v0.4)

Short answer: **just 401s.**

Every request through `https://<your-tunnel>.trycloudflare.com` reaches the auth proxy first. The proxy checks for a valid short-lived access token in (priority order):

1. `Authorization: Bearer <token>` header
2. `mg_token=<token>` cookie
3. `mg_token=<token>` query parameter

Since v0.9.84 (plugin 0.6.32) the app may also send an `mg_ui=<type>` cookie naming the web interface it wants (`mainsail`, `fluidd`, and from plugin 0.6.35 `0xui`). It is not a credential and grants nothing: the proxy only consults it *after* the token check passes, it can only select an interface type the plugin's own localhost probe listed in `~/.config/moongate/frontends.json` (never a port or address of the cookie's choosing), and any other value falls back to the default upstream. Both cookies are stripped before the request is forwarded, so neither reaches Moonraker or nginx.

Since plugin 0.6.33 the proxy also consumes the `mg_token` query parameter. Once the token is verified it is removed from every forwarded URL except the plugin's own endpoints under `/server/moongate/` (they re-verify it to keep the owner binding in step), so it does not reach nginx's access log, and the proxy's own journal lines carry the path only. Headers that name the client's address (`X-Forwarded-For`, `X-Real-IP`, `Forwarded`) are dropped as well: Moonraker sees every tunnel request as coming from the Pi itself, whatever the client sends.

From app v0.9.87 the app no longer uses the query parameter for its own requests. Calls to the plugin's endpoints carry the token in the JSON body, on the LAN and through the tunnel alike, and through the tunnel the same token also rides in the `Authorization` header for the proxy. Camera frames through the tunnel use the header alone. The status call needs plugin 0.6.34, which accepts it as a POST; an older plugin answers 405 and the app then asks that printer the old way. The query parameter stays accepted, for older app versions.

Moonraker itself logs any request it answers with an error together with its full URL. From plugin 0.6.33 the plugin filters those log records, so the value of `mg_token` is written to `moonraker.log` and the journal as `<redacted>`.

If none of those is valid, the proxy returns `401 Unauthorized` with:
- A constant-length 13-byte body (`unauthorized\n`)
- `Cache-Control: no-store`
- **No** `WWW-Authenticate` challenge (would tell an attacker what kind of auth is expected)
- **No** `Server` header (would tell an attacker what's behind it)
- **No** Moonraker-specific headers, no nginx fingerprint, no Mainsail HTML

If the token IS valid, the proxy forwards to nginx, which routes to Mainsail / Moonraker / the webcam stream / the Moongate plugin exactly as it always did on LAN.

### The printer page never leaves the printer (v0.9.70)

The app's printer page is a web view whose only job is the printer's own web UI. Since v0.9.70 a link inside it that points anywhere other than the printer's own address - a commit in the Update Manager, a Spoolman panel link, the docs - is handed to the phone's own browser instead of loading inside that web view. No third-party page is ever rendered inside the app with the printer session's context, and the tunnel's token cookie stays where it was scoped: on the tunnel host. Links to the printer itself still open in place.

### Verifying the promise

The "tunnel URL leak → nothing" promise was empirically tested across a 35-vector attack matrix on a live tunnel during v0.4.0 testing. Covered:

- **Path traversal:** bare `/`, `/moongate-pair.html`, `/index.html`, literal `..`, percent-encoded `%2e%2e`
- **Native Moonraker endpoints:** `/printer/info`, `/server/info`, `/printer/objects/list`, `/server/files/list`, `/access/info`, `/machine/system_info`, `/api/version`
- **Dangerous POSTs:** `gcode/script` (with `M104 S280` to try heating the hotend), `print/start`, `emergency_stop`, `firmware_restart`, `files/upload` multipart, `DELETE /files/...`
- **Garbage auth:** Bearer with random bytes, `mg_token` cookie with random bytes, query-param with random bytes, all three combined
- **WebSocket upgrades:** with and without WS headers
- **Method variants:** HEAD, OPTIONS, PUT, PATCH
- **Mainsail static assets:** chunked JS bundle names, manifest, config.json, favicons
- **Fingerprinting:** poking response headers for `Server`, `X-Powered-By`, version banners

Every single vector returned 401 with the constant 13-byte body. The only headers reaching the client come from Cloudflare itself (`Server: cloudflare`, `CF-Ray: ...`) - those identify Cloudflare's edge, not what's behind it.

To verify on your own Pi: pick any path, hit it with `curl -s -o /dev/null -w "%{http_code} %{size_download}\n" https://<your-tunnel>/whatever`. You should see `401 13`. If you see anything else, please open an issue.

### What an attacker with a valid token CAN do

If an attacker somehow obtains a *live, unexpired* token (e.g. they have root on the Pi and read the signing key, or they have control of the cloud middleman):

- Everything Mainsail can do - control the printer in real time, upload G-code, run macros, watch the webcam, trigger emergency stop, etc.

The token IS the perimeter. We protect the token; the token protects the printer.

### External-camera relay (`/mg-extcam`, v0.9.0+)

Moongate can show a camera that isn't served by Klipper - e.g. an old phone running an IP-webcam app on the LAN. On the home network the app fetches that camera directly. To make it work **remotely**, the auth proxy gained one new route, `/mg-extcam`, which fetches a snapshot/stream from a camera URL the app supplies (`?u=...`) and relays it back.

This is the one place the proxy forwards somewhere other than local nginx / Moonraker, so it's deliberately constrained:

- It's behind the **same token gate** as everything else - an unauthenticated `/mg-extcam` request is just another flat 401.
- The target is validated before any connection is opened (`_extcam_target_ok` in [`klipper-plugin/moongate_authproxy.py`](klipper-plugin/moongate_authproxy.py)): **plain http to a literal private IPv4 only** (RFC1918). Hostnames (no DNS lookup → no rebinding), loopback (no pivot to Moonraker / the proxy), link-local / cloud-metadata (`169.254/16`), and all public addresses are refused - so the relay can't reach localhost services or act as an open internet proxy.
- Only `image/*` / `multipart/x-mixed-replace` responses are relayed, with a byte cap.

Net effect: a holder of a valid owner token can pull camera frames from a **private LAN camera**, and nothing else.

---

## Pairing flow

### LAN-only by design

The pair page is reachable at `http://<pi-ip>/moongate-pair.html` on your home WiFi only. Visiting the equivalent URL through the tunnel returns 401, because the auth proxy gates everything - including the pair page - and the user pairing does not yet have a token.

This is intentional. Pairing requires being on the same network as the Pi anyway; gating the pair page closes the v0.2.x window where a leaked tunnel URL meant anyone could pair their own device.

### The two pair paths

**Manual code path** (user types the code):

```
PC / tablet (Klipper console)    Phone (Moongate app)         Pi
────────────────────────────     ────────────────────         ────────────────
1. MOONGATE_PAIR
2. [code visible in console]
3.                               user types code
4.                               app → middleman → claim ──►  plugin sees new owner
                                                              on next heartbeat
5.                               printer appears in
                                 dashboard
```

**QR path** (user scans the QR with the app):

```
PC / tablet (browser)            Phone (Moongate app)         Pi
────────────────────────────     ────────────────────         ────────────────
1.                                                            MOONGATE_PAIR generates
                                                              code + pair record
2. open moongate-pair.html       
   on the LAN URL
3. browser fetches QR
4. renders QR
5.                               user scans QR
6.                               app → middleman → claim ──►  plugin sees new owner
                                                              on next heartbeat
7.                               printer appears in
                                 dashboard
```

Both paths produce the same outcome: an entry in the dashboard, and the printer's auth proxy newly aware that this user is the owner.

**Attempt limit.** A pairing code lasts 10 minutes and works once. Wrong codes are also counted per app identity: after 10 failed claims inside an hour the middleman answers `429` to every claim from that identity, correct code included, until the hour is up (`claim_printer` in [`supabase/migrations/20261212120000_claim_attempt_limit.sql`](supabase/migrations/20261212120000_claim_attempt_limit.sql)).

**Signed enrolment.** From plugin 0.6.33 the request that opens a pairing (`enroll-prepare`) is signed with the Pi's Ed25519 device key over the key, the hash of the code and a timestamp, and the middleman verifies it the way it verifies a heartbeat. A pairing for a given Pi can then only be opened by that Pi. Requests from older plugins are still accepted until `MOONGATE_ENROLL_REQUIRE_SIGNATURE` is switched on for the function (see [`supabase/README.md`](supabase/README.md)). The code itself is drawn from the operating system's secure random source.

**Owner reset.** `MOONGATE_RESET_OWNER` in the Klipper console un-pairs a printer. Its HTTP form, `POST /server/moongate/reset-owner`, answers only another device on the LAN. From plugin 0.6.33 it refuses a request that arrives from the Pi itself, because that is also where everything forwarded from the tunnel arrives from.

---

## Transport

### LAN

```
Phone ──HTTP/1.1── WiFi router ──HTTP/1.1── Pi:80 (nginx) ── localhost:7125 (Moonraker)
```

- Plain HTTP. Same as Mainsail's own UI when you load it from a browser.
- The access token is carried in the `Authorization: Bearer` header on every Moongate-mediated call. Moonraker's own endpoints (called as a fallback) ignore the header - they're trusted-clients on LAN by default.
- Anyone on the same WiFi can already reach Moonraker without Moongate, so we're not creating new exposure.
- If you want LAN-level encryption: stand up nginx + Let's Encrypt or a self-signed cert, point Moonraker through it, and the Moongate app will hit it the same way (HTTPS LAN URL works the same as HTTP LAN URL).

### Remote (Cloudflare Quick Tunnel)

```
Phone ──HTTPS/QUIC── Cloudflare edge ──TLS── cloudflared (on Pi) ── localhost:<auth_proxy>
                                                                       │
                                                                       ▼
                                                                     nginx (on localhost)
                                                                       │
                                                                       ▼
                                                                     Moonraker / Mainsail / webcam
```

- `cloudflared` runs as `moongate-tunnel.service` configured by the installer.
- The tunnel makes an **outbound** connection from the Pi to Cloudflare's edge - no inbound ports are opened on your router.
- Cloudflare assigns a random subdomain like `racing-partly-mouse-surprised.trycloudflare.com`. The subdomain rotates each time `cloudflared` restarts.
- The subdomain is not enumerable (random words from a large dictionary), but **it does not need to be a secret** - leaking it gives an attacker only 401s. The access token is the actual auth.
- TLS is terminated at Cloudflare's edge and re-established for the leg to the Pi. Cloudflare sees plaintext requests in between. **By using a Cloudflare tunnel you are accepting Cloudflare's [terms of service](https://www.cloudflare.com/website-terms/).**

If you don't want Cloudflare in the picture, point the cloudflared step at any other tunneling layer that reaches the auth proxy's port (Tailscale Funnel, frp, ngrok paid, a self-hosted nginx-on-VPS reverse proxy, etc.). The auth proxy doesn't care what's in front of it.

---

## Direct (LAN/VPN) mode (v0.9.51)

An opt-in, per-printer alternative to everything above: a Pi installed in LAN-only mode (the installer's **Direct (LAN/VPN)** answer, or `install.sh --lan-only`) runs **no tunnel, no auth proxy, and makes zero outbound calls** - and the app, in its **Direct (LAN/VPN)** mode, talks straight to Moonraker on the LAN (or across your own WireGuard / Tailscale VPN) with **no cloud account and no tokens**.

What that changes, stated plainly:

- **The trust boundary is Moonraker's `trusted_clients`, nothing else.** In LAN-only mode the plugin's `/status` and `/control` endpoints skip the access-token check; a request only reaches them after clearing Moonraker's own authorization, exactly like every Mainsail/Fluidd request on a stock install. On the LAN, Moongate is as trusted - and as unauthenticated - as any other Moonraker client. This is not a new exposure class: stock nginx already proxies Moonraker unauthenticated on port 80.
- **Remote access is your VPN's perimeter.** There is no tunnel to leak and no token to steal; if your WireGuard/Tailscale subnet is in `trusted_clients`, VPN membership is the credential. Choose that subnet deliberately (Tailscale uses `100.64.0.0/10`).
- **Nothing is stored in the cloud.** A Direct-added printer has no cloud row, sends no heartbeats, and mints no tokens - the middleman never learns it exists.
- **The tunnel path is unaffected.** The token bypass applies only when the plugin itself runs `lan_only`. On a half-converged box (flag set but the tunnel stack somehow still running) the auth proxy still does its own independent token verification, so the internet-facing promise above - flat 401s without a valid broker-signed token - holds regardless of the plugin's mode.
- **Switching modes is explicit.** A cloud-paired printer flipped to Direct in the app simply stops using its cloud identity (and can flip back); converting a box's *install* between modes is a deliberate re-run of the installer, answering the mode question the other way (or forcing it with `--lan-only` / `MOONGATE_LAN_ONLY=`). The interactive default always keeps the box's current mode, so a repair re-run can't silently stand up a tunnel on a LAN-only box.

## What the plugin can see and do

The Moongate plugin is a Moonraker component, which means it runs in the Moonraker process with the privileges of whoever launched Moonraker (typically the `klipper` or `pi` user). Moonraker has full control over Klipper.

Practical implications:

- **Any holder of a valid access token can run `pause`, `resume`, `cancel`, `firmware_restart`, or `emergency_stop`.** Print control is the explicit purpose of the auth-gated `/server/moongate/control` endpoint.
- **Status polling only reads.** Each poll reads Klipper state through Moonraker: `print_stats`, `extruder`, `heater_bed`, `display_status`, `virtual_sdcard`, `webhooks` (Klipper's ready/shutdown state), the discovered chamber sensor, the extra hotends and tool changer on multi-tool printers, a configured light's status object, the printing file's metadata, and - for the printer shown on the Single-printer dashboard only (v0.9.69) - the toolhead position and homed axes. Since v0.9.77 the poll also names the chamber sensor the user picked (`chamber=`); the plugin accepts only an object the printer lists and folds that one in instead of its default, still a read. Since v0.9.78 the plugin (0.6.31+) also reads Moonraker's print queue status into the same answer. No other Klipper objects, and nothing is written by the poll.
- **The plugin does not run arbitrary G-code on behalf of token holders.** There is no `POST /server/moongate/gcode` endpoint. Print control is restricted to the whitelisted actions above plus one addition in plugin 0.6.16: **`update_plugin`**, which triggers Moonraker's *own* update manager for the Moongate component (the app's one-tap plugin update). It updates exactly one thing - the already-installed Moongate component, from its already-configured source - is refused while a print is running or paused, and gives a token holder no new capability they didn't have via Mainsail's Software Update panel. Adding further actions requires editing [`klipper-plugin/moongate_standalone.py`](klipper-plugin/moongate_standalone.py) and auditing the new behaviour.
- **Temperature watches (plugin 0.6.27+).** `/server/moongate/temp-watch` (GET / POST / DELETE) is auth-gated exactly like `/control`. A token holder can arm a watch that sets heater targets (`SET_HEATER_TEMPERATURE` for a named heater, targets outside 0-400 °C are ignored), waits for temperatures, and optionally starts a stored G-code file by path once the watch fires - and only if the printer is idle at that moment. That is the same reach a token holder already has through Moonraker's own `print/start` and `gcode/script` routes behind the tunnel; the plugin adds no new capability and still runs no arbitrary G-code. The `MOONGATE_TEMP_NOTIFY` macro arms the same kind of watch from the printer's own config, needing no token. Watches are stored as `temp_watches.json` in the plugin's data directory.
- **Print queue (v0.9.78).** The app's queue sheet calls Moonraker's own `/server/job_queue/*` routes (status, add, remove, jump, pause, start) through the LAN path or the tunnel, exactly like `print/start`: the auth proxy forwards them for a valid token holder, who already has the same reach through Mainsail behind the tunnel. Adding a job only names a file already stored on the printer. The plugin adds nothing here beyond the read-only fold above and never edits `moonraker.conf` (the sheet shows the `automatic_transition` line for the user to add themselves).
- **The plugin reads its own state from `~/.config/moongate/`** and calls `systemctl` / `journalctl` to discover the current tunnel URL when its own log lookup fails. It does not read `printer.cfg` or any other Klipper internals beyond what Moonraker exposes. The one file it writes in Moonraker's config directory is the installer-managed `moongate.cfg` (0.6.27+): at start it appends any Moongate macro missing from that file so badge-updated printers get the macros a re-run of the installer would have written; a `moongate.cfg` without the installer's header is left alone, and `printer.cfg` is never touched.

The auth proxy is even more constrained - it doesn't talk to Klipper at all, it just routes HTTP / WebSocket between Cloudflare and nginx. The verifier classes it uses for token checks are imported from the plugin file, not duplicated, so signature semantics stay single-source. Since plugin **0.6.14** it also keeps **no per-request access log**: earlier versions wrote one to `/run/moongate-authproxy.log` on the Pi, including the short-lived `mg_token` query values (local to the Pi and cleared on reboot, but more than a proxy needs to record); now only its own warnings and errors are emitted, into the systemd journal. Plugin **0.6.18** adds exactly one class of line to that: when the external-camera relay **fails** to deliver a frame (rejected target, camera error, or an empty answer), one short journal line records the outcome - with the camera address stripped to scheme, host and path, so neither `mg_token` nor any camera credential can appear. Successful frames still log nothing.

---

## Backup restore & in-app reports (v0.6.3)

**Ownership is cloud-authoritative.** A printer's owner is whoever the cloud says it is. The Pi binds an owner on first contact and, since v0.6.3, **re-binds** when it receives a *validly-signed, printer-scoped* access token bearing a new identity - because the middleman only ever mints such a token to the printer's current owner. This is what lets a restored backup reconnect without re-pairing. It does **not** weaken the tunnel promise: an unsigned / forged / wrong-printer token is still rejected with a flat 401; only a token the cloud already vouched for can move the binding, and access tokens are short-lived.

**Restore codes.** A config backup made by v0.6.3+ carries a single-use *restore code*. Only its SHA-256 is stored server-side (in `restore_grants`, like enrollment tokens); the raw code lives only in the user's backup file, expires in 90 days, and is consumed on first redeem (which re-assigns the original identity's printers to the redeemer). Anyone holding the backup file can therefore reclaim those printers - treat the file as sensitive - but the code is **scoped** (printers only, never a login), **expiring**, and **single-use**. Redemption locks the code's row, so two requests carrying the same code are handled one after the other and only the first succeeds.

**Session continuity (v0.9.81).** The phone's cloud session rotates its refresh token on every refresh, and the middleman revokes the whole session if a rotated token is ever presented again (replay protection). Two parts of the app used to refresh independently from their own copies - the UI and the background print-notification service - so one of them eventually replayed a rotated token, the session was revoked, and the next cold start created a new anonymous identity that owned none of the user's printers. v0.9.81 keeps one refresher per install: every part of the app re-reads the saved session before refreshing and adopts a newer rotation instead of replaying an old one, and background services never sign in. Replay protection stays on; nothing about what a token can do changes. An install whose identity was already lost is told so on the dashboard and in its bug report, and its printers need a re-pair (or the operator can re-home their records to the new identity, exactly what a restore code does).

**Session storage (v0.9.82).** The cloud library no longer touches the saved session at all: Moongate writes it itself, in the app's private storage, and clears it only on a deliberate "Delete data". The reason is reliability, not secrecy - the library used to restore the copy at start without waiting, and would sign an expired copy out and delete it mid-startup, which is how v0.9.81 lost identities on a cold start - but it also means exactly one piece of code decides when that copy is written or removed. What the middleman rejects, and what a session can do, are unchanged: an explicit "this token or session no longer exists" is still the end of that identity; a rate limit or a dropped connection is not. Bug reports now include a short trace of the session handling's own decisions (timestamps and outcomes, never tokens).

**In-app reports.** The `feedback` table is locked down like the rest of the schema - no client read/write. Only the `submit-feedback` Edge Function (service role) writes; only the Supabase dashboard or the secret-gated `read-feedback` function reads (it requires an `x-moongate-debug` header matched, in constant time, against a server-only `MOONGATE_DEBUG_KEY`, so the public anon key can't read it). Reports carry diagnostics - app / device / network / per-printer connection state, and (newer app versions) each printer's webcam fetch state with camera addresses stripped of their query strings - but no print content, files, tokens, or personal data.

**Released printers & plugin dormancy (v0.9.49-v0.9.50).** Removing a printer now **soft-deletes** its record at the middleman instead of erasing it at once; the existing cleanup job hard-deletes it after one week. Two consequences worth stating. *Data retention:* for up to a week after you remove a printer, the middleman still holds its record (name, device public key, last-seen time - never print content); before v0.9.49 that data disappeared immediately. This is deliberate: the tombstone is what lets the printer's own heartbeat receive an explicit **"released"** answer, so the Pi plugin (0.6.15+) stops contacting the middleman right away instead of retrying a dead record forever. *Enumeration:* "released" vs "never existed" is only ever revealed to a caller whose request is **signed by that printer's own device key** - the signature is verified before any lookup - so nothing about other users' printers can be probed. The dormant plugin keeps a 6-hourly pulse and wakes instantly on `MOONGATE_PAIR`, so recovery needs no special steps.

**v0.6.4 - the tunnel regression was fail-closed.** A v0.6.3 change altered the token verifier's `verify()` signature but missed the auth proxy's call site, so every tunnel-side request raised instead of validating - remote access returned a flat **500 and was denied**. It failed *closed*: nothing behind the tunnel was exposed, no auth check was bypassed, and LAN access (which never traverses the proxy) was unaffected. v0.6.4 fixed the call site; re-running the Pi installer deploys it. The plugin-version field added for diagnostics in the same release is a build identifier only - it carries no secret.

---

**Renaming a printer (v0.9.71).** `rename-printer` is the only client-initiated write to a printer record besides pairing and release: the caller's own session token in, a service-role update of the **name alone**, scoped to a record the caller owns that hasn't been revoked. Anything else gets the same constant 404 as release, so it leaks nothing about other records, and the name is capped at 64 characters as at pairing. Clients still have no direct write access to the table. It exists because the iPhone push title is built from that record, so a rename made in the app has to reach it.

## Table grants are explicit (September 2026)

Supabase no longer grants Data API access to new tables in the `public` schema automatically (new projects since 30 May 2026, existing projects from 30 October 2026). Moongate's tables all predate that and kept their grants, so the live service was never affected: a new user pairing a printer only ever creates *rows* in tables that already exist. What did change is the schema source. Every earlier migration relied on the automatic grants and only ever `REVOKE`d, so a rebuild from [`supabase/migrations/`](supabase/migrations/) after the cut-over would have produced tables nobody could reach. Migration `20260923120000_explicit_table_grants.sql` now states the whole posture in one place, and it is narrower than the old defaults: `service_role` (the Edge Functions) holds `SELECT/INSERT/UPDATE/DELETE` on the five tables and nothing more; `authenticated` (the app's anonymous session) holds `SELECT` on `printers` only, filtered by the "select own printers" policy; the bare `anon` role holds nothing; and the `TRUNCATE`, `REFERENCES` and `TRIGGER` privileges the old defaults handed out are revoked from every role. The Pi never touches the Data API at all, it only calls Edge Functions. Verify query and the rule for future tables: [`supabase/README.md`](supabase/README.md) section 3.5.

## Realtime liveness & token TTL (v0.9.15-v0.9.16)

**Heartbeats on Cloudflare Workers (plugin 0.6.35+).** The heartbeat endpoint moves from a Supabase Edge Function to a Cloudflare Worker to cut metered Edge Function calls. The trust model is unchanged: the Worker verifies the Pi's Ed25519 signature and the replay window before any lookup, exactly as the Edge Function does, and returns the same answers. Two secrets now also live in Cloudflare's secret store: the Supabase service-role key (to call the `record_heartbeat_v2` RPC) and the tunnel-URL encryption key (the same key the Edge Functions hold, so `printer-access` still decrypts). Both are set in the Cloudflare dashboard, never committed, and never sent to the Pi or the app. The tunnel-URL key still never enters the database, so the key separation between database and encryption key holds. The accepted cost is a second vendor holding the service-role key. The Worker refuses a request body over 4 KB before parsing it, and its deploy workflow is manual, runs only from `master`, has read-only access to the repository and uses a pinned deploy tool.

**Realtime is scoped by the existing RLS policy.** v0.9.16 lets the app learn each printer's online/offline state from the cloud over a **Supabase Realtime** subscription on the `printers` table, so it can stop requesting access for a powered-off printer (migration `supabase/migrations/20260619120000_printers_realtime.sql`: `ALTER PUBLICATION supabase_realtime ADD TABLE public.printers`). This **does not widen access**: Realtime delivery for `printers` is gated by the *same* "select own printers" row-level-security policy that already governs every read of that table, so a client only ever receives change events for its own printer rows - exactly the rows it could already `SELECT`. No new policy, no broader grant. The migration also sets **`REPLICA IDENTITY FULL`** on the table so that the owner column is present in the WAL for `UPDATE` events (a heartbeat changes `last_seen` / `tunnel_url`, not `owner_user_id`); without it the policy column would be absent on the change event and Realtime would simply *not deliver* the update - a fail-closed default. The row already contains nothing secret (tunnel URL, last-seen timestamp, owner handle), and the LAN path is untouched: liveness only suppresses remote token requests, it never authenticates anything.

**Access-token TTL is now 30 minutes** (`ACCESS_TOKEN_TTL_SECONDS = 1800` in [`supabase/functions/_shared/accessToken.ts`](supabase/functions/_shared/accessToken.ts)), raised over time from 5 to cut how often the app calls `/printer-access`. It remains short-lived in the sense the threat model relies on - minutes, not days - so the replay window stays small and a refreshed token still supersedes the old one. The token is still the perimeter; nothing else about its scope or signing changed.

**`/printer-access` accepts only well-formed printer ids.** The mint endpoint validates the id's shape (a UUID) before touching the database: anything else, including the synthetic local ids the app mints for Direct (LAN/VPN) printers, gets the same constant 404 as a printer that doesn't exist - no oracle, no server errors. The app holds the same line from its side: a Direct printer's id is refused locally before any network call is made, so Direct mode's "mints no tokens" promise is enforced in code at both ends, not just by design intent.

---

## In-app updater (v0.9.17)

> Applies to the **GitHub / KIAUH early-access (sideload) build** only. As of #178 the Google Play build is a separate flavor that ships **without** the self-updater and **without** `REQUEST_INSTALL_PACKAGES` - Google Play delivers its updates instead, and the App Store does the same for the iPhone build.

The update banner can download and install a new version **without leaving the app** (Android only, sideload build). That adds the `REQUEST_INSTALL_PACKAGES` permission and a `FileProvider`, so it's worth stating what it can and can't do:

- It downloads the APK over **HTTPS from the project's GitHub Releases** - the same artifact you'd get by tapping the download link yourself - into the app's private cache directory, then hands that file to **Android's system package installer** via a `content://` `FileProvider` URI.
- The install is **not silent**: Android shows its standard "install this update?" confirmation, and the first time it requires the user to grant "install unknown apps" for Moongate. A sideloaded app cannot install anything without that interaction.
- **Android enforces signature continuity.** A downloaded APK can only *replace* the installed app if it's signed with the **same release key**. A tampered or differently-signed APK is rejected by the installer - so a compromised download, or a swapped Release asset, can't silently turn Moongate into a malicious build; it simply fails to install.
- On any failure (network, or the user declining the permission) it falls back to opening the release in the browser. The updater never installs anything the user couldn't already install by hand from the Releases page.

---

## Messages from the developer (v0.9.89)

From v0.9.89 the app downloads one public file, `docs/announcements.json` on this repository's `master` branch, each time the dashboard opens, and may show one message from it as a dialog.

- **What is sent:** an ordinary web request for a public file. No account, identifier or printer detail goes with it. Every build and mode makes it, so GitHub sees the device's IP address, as the privacy policy says.
- **Who can post:** only someone who can commit to this repository. There is no server-side switch, database row or API behind it.
- **What a message can do:** show plain text and, optionally, one button. The text is never rendered as markup. The button only opens an `https://` address in the phone's browser, outside the app; any other kind of address is dropped.
- **What it cannot do:** reach a printer, change a setting, run anything, or show more than once per phone.
- **Separately, on a 0xUI page:** the app adds a style rule that hides 0xUI's own top bar and removes spare padding under its tabs. It changes how the page looks, nothing else.

## How to audit Moongate yourself

| Question | Where to look |
|---|---|
| How is each request authenticated on the Pi side? | [`klipper-plugin/moongate_authproxy.py`](klipper-plugin/moongate_authproxy.py) - `AccessTokenVerifier` is imported from `moongate_standalone.py` and called per request |
| What endpoints does the plugin expose, and which are gated? | `MoongatePlugin.__init__` in `klipper-plugin/moongate_standalone.py` - grep for `register_endpoint`. Anything under `/server/moongate/*` reaching the plugin already cleared the auth proxy on the tunnel side |
| What does the proxy return for an unauthenticated request? | [`klipper-plugin/moongate_authproxy.py`](klipper-plugin/moongate_authproxy.py) - search for the constant 401 path |
| Where are tokens stored on the phone? | [`mobile/lib/services/supabase_service.dart`](mobile/lib/services/supabase_service.dart) - the cloud session (an anonymous refresh token) is written by Moongate itself to the app's private storage (v0.9.82; the library gets `EmptyLocalStorage`); the app-lock PIN hash is in `flutter_secure_storage` → Android Keystore ([`pin_service.dart`](mobile/lib/services/pin_service.dart)) |
| Where do G-code files the viewer downloads go? | [`mobile/lib/services/gcode_cache.dart`](mobile/lib/services/gcode_cache.dart) - the app's own cache folder (no permission, not user-visible), capped at ~300 MB and emptied at every app launch; Save to phone writes only where you choose in the system save sheet |
| Who refreshes the cloud session while the notification service runs? | [`mobile/lib/services/session_refresh_policy.dart`](mobile/lib/services/session_refresh_policy.dart) decides, [`mobile/lib/services/supabase_service.dart`](mobile/lib/services/supabase_service.dart) acts: one refresher per install (v0.9.81), the saved session is re-read and adopted before any refresh, background isolates never sign in; since v0.9.82 the same service owns the saved copy, and only the middleman's explicit "gone" codes end an identity (the rest retry) - pinned by [`mobile/test/session_recovery_test.dart`](mobile/test/session_recovery_test.dart) against the real library |
| What about per-printer access tokens? | [`mobile/lib/services/printer_access_cache.dart`](mobile/lib/services/printer_access_cache.dart) - short-lived (30 min TTL), in-memory only, refreshed via the middleman |
| Is the Realtime `printers` subscription scoped? | [`supabase/migrations/20260619120000_printers_realtime.sql`](supabase/migrations/20260619120000_printers_realtime.sql) - only adds the table to the publication + `REPLICA IDENTITY FULL`; the existing "select own printers" RLS policy gates delivery. App side: [`mobile/lib/services/printer_liveness_service.dart`](mobile/lib/services/printer_liveness_service.dart) |
| Where does the Cloudflare tunnel get installed from? | [`klipper-plugin/install.sh`](klipper-plugin/install.sh) - downloads `cloudflared` from the official Cloudflare GitHub release |
| What ProGuard rules are active in release? | [`mobile/android/app/proguard-rules.pro`](mobile/android/app/proguard-rules.pro) |
| How does CI sign the APK? | [`.github/workflows/build-android.yml`](.github/workflows/build-android.yml) step "Set up release signing" - decodes a base64 keystore from GitHub Secrets |
| What's the deep design rationale for the cloud middleman? | [`docs/v0.3-supabase-design.md`](docs/v0.3-supabase-design.md) and [`docs/v0.4-secure-remote-access-design.md`](docs/v0.4-secure-remote-access-design.md) - threat model, key isolation guarantees, alternatives discussion (why not WireGuard / Tailscale / ZeroTier / mesh VPN) |

If any of those don't match the code at HEAD, this document is wrong - please open an issue.

---

## What we explicitly chose not to do

These are real options that came up during v0.4 design and were rejected, in case you're wondering why we didn't.

- **WireGuard on Android.** Requires the user to grant the OS-level `VpnService` permission, which Google Play increasingly disfavours for non-VPN-product apps. No native NAT-traversal mechanism - needs a relay anyway for ~85% of home networks. Closed off at the design stage; see the alternatives appendix in [`docs/v0.4-secure-remote-access-design.md`](docs/v0.4-secure-remote-access-design.md).
- **Tailscale / Headscale / ZeroTier / NetBird.** Either paid above 3 nodes, requires accounts, or requires self-hosting infrastructure that defeats "no VPN setup". Documented in the same appendix.
- **Browser-side Mainsail login via `force_logins` in Moonraker.** Was the v0.2.x recommended mitigation; the auth-proxy approach in v0.4 is strictly stronger (no Mainsail HTML ever leaves the Pi for unauthenticated requests) and doesn't require the user to type a Moonraker password into Mainsail every time the cookie expires.

---

## Reporting a vulnerability

If you find a security issue, please **do not** open a public GitHub issue. Instead:

- Open a private security advisory: <https://github.com/PEEKYPAUL/Moongate/security/advisories/new>
- Or message [@PEEKYPAUL](https://github.com/PEEKYPAUL) directly

Reports should include:

1. The affected version (`Drawer → Moongate vX.Y.Z` or the value in `mobile/pubspec.yaml`)
2. A short description of the issue
3. The simplest steps to reproduce it
4. The impact you believe it has

Reasonable-disclosure window: I'll aim to acknowledge within 7 days and ship a fix within 30 days when feasible. Coordinated disclosure timing is welcome - if you're a researcher with a publication plan, say so in the initial report.

There is no bug bounty. There is gratitude.
