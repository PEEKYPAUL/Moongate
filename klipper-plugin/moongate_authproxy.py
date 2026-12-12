"""
Moongate v0.4 - auth proxy.

Sits in front of Moonraker (127.0.0.1:7125) and Mainsail/Fluidd nginx
(127.0.0.1:80). After v0.4 install, `cloudflared` targets this proxy
instead of Moonraker directly.

Every HTTP request and WebSocket upgrade reaching this proxy must carry a
valid EdDSA access token (issued by the Moongate Supabase backend for the
printer's verified owner). Without a token - or with a bad/expired one,
or with a token for a different owner - the response is always a constant
401 with no body content that could leak printer state, Moonraker version,
or Mainsail presence.

Verification logic is imported directly from `moongate_standalone.py` so the
proxy and the in-Moonraker plugin verify tokens identically. If the security
model ever changes (claim names, key handling, JWKS source), both update
together.

Environment variables (all optional):

    MG_LISTEN_HOST       default 127.0.0.1 (cloudflared is on the same host)
    MG_LISTEN_PORT       default 8443
    MG_MOONRAKER         default http://127.0.0.1:7125
    MG_MAINSAIL          default http://127.0.0.1:80
    MG_PLUGIN_DIR        default /home/pi/moongate/klipper-plugin
                         (where moongate_standalone.py lives - added to sys.path)
    MG_JWKS_TTL_SECONDS  default 3600
    MG_LOG_LEVEL         default INFO

Run standalone:
    python3 moongate_authproxy.py

Or as a systemd service - see moongate-authproxy.service.
"""

from __future__ import annotations

import asyncio
import ipaddress
import logging
import os
import sys
from pathlib import Path
from typing import Optional, Tuple
from urllib.parse import urlsplit

from aiohttp import ClientSession, ClientTimeout, WSMsgType, web

# ─── Make moongate_standalone importable ────────────────────────────────────

PLUGIN_DIR = Path(os.environ.get(
    "MG_PLUGIN_DIR", "/home/pi/moongate/klipper-plugin"))
if str(PLUGIN_DIR) not in sys.path:
    sys.path.insert(0, str(PLUGIN_DIR))

from moongate_standalone import (  # noqa: E402  (import after path manipulation)
    DEFAULT_SUPABASE_ANON_KEY,
    DEFAULT_SUPABASE_URL,
    FRONTENDS_FILE,
    JWKS_CACHE,
    OWNER_FILE,
    AccessTokenVerifier,
    JwksCache,
    OwnerState,
    _import_cloud_deps,
    frontend_upstream,
    install_token_redaction,
    load_frontends_file,
)

# ─── Config ─────────────────────────────────────────────────────────────────

LISTEN_HOST   = os.environ.get("MG_LISTEN_HOST", "127.0.0.1")
LISTEN_PORT   = int(os.environ.get("MG_LISTEN_PORT", "8443"))
MOONRAKER_URL = os.environ.get("MG_MOONRAKER", "http://127.0.0.1:7125").rstrip("/")
MAINSAIL_URL  = os.environ.get("MG_MAINSAIL",  "http://127.0.0.1:80").rstrip("/")
JWKS_TTL      = int(os.environ.get("MG_JWKS_TTL_SECONDS", "3600"))
LOG_LEVEL     = os.environ.get("MG_LOG_LEVEL", "INFO").upper()

# Path prefixes routed to Moonraker. Everything else → Mainsail nginx
# (which serves Mainsail/Fluidd static assets and the pairing page).
MOONRAKER_PATH_PREFIXES: Tuple[str, ...] = (
    "/printer",
    "/server",
    "/access",
    "/machine",
    "/api",
    "/websocket",
)

# v0.9.0: external-camera relay. A request to this exact path forwards a
# snapshot / MJPEG-stream GET to a caller-supplied LAN camera URL (?u=...) -
# e.g. an old phone running an IP-webcam app that Klipper can't see. Owner-
# token gated like every other path; the target is SSRF-checked (literal
# private IPv4 only) by _extcam_target_ok before any connection is opened.
EXTCAM_PATH = "/mg-extcam"
EXTCAM_MAX_BYTES = 16 * 1024 * 1024

# The access token may ride in the query string (clients that cannot set a
# header or a cookie). It is consumed here; upstream only the plugin's own
# endpoints still need it - they re-verify it to keep the owner binding in
# step - so every other forwarded request has it removed (0.6.33) and it
# stays out of the web server's access log.
TOKEN_QUERY_PARAM  = "mg_token"
PLUGIN_PATH_PREFIX = "/server/moongate/"

# Headers that name the client's address. Never forwarded: upstream must see
# every proxied request as coming from this host and nothing else.
CLIENT_ADDRESS_HEADERS = frozenset({
    "x-forwarded-for", "x-real-ip", "forwarded",
})

# RFC 7230 hop-by-hop headers - never forwarded.
HOP_BY_HOP_HEADERS = frozenset({
    "connection", "keep-alive", "proxy-authenticate", "proxy-authorization",
    "te", "trailers", "transfer-encoding", "upgrade",
})

# Constant 401 body. No version, no path echo, no detail. The only signal
# is "this URL exists and refuses you" - same for every reason it refuses.
UNAUTHORIZED_BODY = "unauthorized\n"

logger = logging.getLogger("moongate.authproxy")


# ─── OwnerWatcher ───────────────────────────────────────────────────────────
# Re-reads owner.json when its mtime changes so the proxy picks up the
# post-pairing owner binding written by moongate_standalone without a
# restart.

class OwnerWatcher:
    def __init__(self, path: Path) -> None:
        self.path = path
        self._owner: Optional[OwnerState] = None
        self._mtime: float = 0.0
        self._poll()

    def _poll(self) -> Optional[OwnerState]:
        try:
            mtime = self.path.stat().st_mtime
        except FileNotFoundError:
            if self._owner is not None:
                logger.info("owner.json deleted - proxy now in unpaired mode")
                self._owner = None
                self._mtime = 0.0
            return None

        if mtime != self._mtime:
            new_owner = OwnerState.load(self.path)
            self._owner = new_owner
            self._mtime = mtime
            if new_owner:
                logger.info(
                    "owner loaded: user=%s..., printer=%s...",
                    new_owner.owner_user_id[:8], new_owner.printer_id[:8],
                )
            else:
                logger.warning("owner.json present but unparseable")
        return self._owner

    @property
    def current(self) -> Optional[OwnerState]:
        return self._poll()


# ─── FrontendsWatcher ───────────────────────────────────────────────────────
# v0.6.32: re-reads frontends.json ({type: port} of the web interfaces the
# component found on this Pi) by mtime, so a tunnel session's `mg_ui` cookie
# can be routed to Fluidd on :81 without a proxy restart. Missing file = an
# older plugin = {} = every request to the default upstream, as before.

class FrontendsWatcher:
    def __init__(self, path: Path) -> None:
        self.path = path
        self._frontends: dict = {}
        self._mtime: float = 0.0
        self._poll()

    def _poll(self) -> dict:
        try:
            mtime = self.path.stat().st_mtime
        except FileNotFoundError:
            if self._frontends:
                self._frontends = {}
                self._mtime = 0.0
            return self._frontends
        if mtime != self._mtime:
            self._frontends = load_frontends_file(self.path)
            self._mtime = mtime
            logger.info("web interfaces: %s", self._frontends or "none listed")
        return self._frontends

    @property
    def current(self) -> dict:
        return self._poll()


# ─── Authentication ─────────────────────────────────────────────────────────

def _extract_token(request: web.Request) -> Optional[str]:
    """Pull EdDSA token from (in priority order):
      1. Authorization: Bearer <token>
      2. mg_token cookie
      3. ?mg_token=<token> query param
    """
    auth = request.headers.get("Authorization", "")
    if auth[:7].lower() == "bearer " and len(auth) > 7:
        return auth[7:].strip()

    cookie = request.cookies.get("mg_token")
    if cookie:
        return cookie.strip()

    qp = request.query.get("mg_token")
    if qp:
        return qp.strip()

    return None


def _unauthorized() -> web.Response:
    return web.Response(
        status=401,
        text=UNAUTHORIZED_BODY,
        headers={"Cache-Control": "no-store"},
    )


async def _authorize(request: web.Request) -> Optional[web.Response]:
    """Returns None if the request is authorized to proceed, otherwise
    returns a 401 Response to send back."""
    token = _extract_token(request)
    if not token:
        logger.debug("401: no token (%s %s)", request.method, request.path)
        return _unauthorized()

    owner: Optional[OwnerState] = request.app["owner"].current
    expected_pid = owner.printer_id if owner else None

    verifier: AccessTokenVerifier = request.app["verifier"]

    # AccessTokenVerifier.verify is sync and may perform a JWKS refetch
    # (network I/O) on cache miss. Run in the default thread pool so the
    # aiohttp event loop is never blocked.
    #
    # No owner ("sub") pin here - mirrors the in-Moonraker plugin's
    # _authenticate since the v0.6.3 ownership-transfer fix (a validly-
    # signed, printer-scoped token is honored whatever owner it names; the
    # cloud only ever mints one to the printer's current owner, so a new sub
    # is a legitimate cloud ownership transfer e.g. a backup restore).
    # NOTE: that fix dropped verify()'s expected_owner parameter but missed
    # THIS call site - passing a third arg raised TypeError on every tunnel
    # request → HTTP 500 (LAN was unaffected, it doesn't go through here).
    claims = await asyncio.to_thread(
        verifier.verify, token, expected_pid,
    )
    if claims is None:
        logger.debug("401: bad token (%s %s)", request.method, request.path)
        return _unauthorized()

    # Hand the verified claims downstream in case any future handler needs
    # them. The current handler doesn't.
    request["mg_claims"] = claims
    return None


# ─── Routing + header sanitisation ──────────────────────────────────────────

def _backend_for(path: str, ui: Optional[str] = None,
                 frontends: Optional[dict] = None) -> str:
    """Moonraker for its API paths; otherwise the web UI - the one the
    app's `mg_ui` cookie names when the component's probe listed it
    (v0.6.32), else the MG_MAINSAIL default. Both UIs talk to the same
    Moonraker, so only the page itself changes."""
    for prefix in MOONRAKER_PATH_PREFIXES:
        if path == prefix or path.startswith(prefix + "/"):
            return MOONRAKER_URL
    return frontend_upstream(ui, frontends or {}, MAINSAIL_URL)


def _forward_request_headers(request: web.Request) -> dict[str, str]:
    """Copy request headers for the upstream call, stripping hop-by-hop
    headers, the inbound Host, our own Authorization header, the mg_token
    cookie, and the client-address headers (X-Forwarded-For from cloudflared,
    plus X-Real-IP and Forwarded, which a client could set itself).

    We intentionally do NOT forward X-Forwarded-For. Moonraker uses it to
    determine the source IP for its trusted_clients check; passing the
    real internet client IP causes Moonraker to reject the request (it's
    not in 10.0.0.0/8, 127.0.0.0/8, etc.). Dropping the header lets
    Moonraker see the request as coming from the auth proxy on 127.0.0.1,
    which is in the default trusted_clients range - so Moonraker trusts
    us. The actual access decision is made at our proxy *before* the
    request ever reaches Moonraker (EdDSA gate); Moonraker's own auth is
    a no-op when fronted by us.

    Bonus: real client IPs never end up in Moonraker / Mainsail logs."""
    out: dict[str, str] = {}
    for name, value in request.headers.items():
        lower = name.lower()
        if lower in HOP_BY_HOP_HEADERS:
            continue
        if lower in ("host", "authorization") or lower in CLIENT_ADDRESS_HEADERS:
            continue
        if lower == "cookie":
            kept = "; ".join(
                kv for kv in value.split(";")
                if not kv.strip().startswith(("mg_token=", "mg_ui="))
            )
            if kept:
                out["Cookie"] = kept
            continue
        out[name] = value

    out["X-Forwarded-Proto"] = "https"
    return out


def _upstream_path_qs(request: web.Request) -> str:
    """Path + query string for the upstream call: exactly what arrived,
    minus the access token on anything that is not one of the plugin's own
    endpoints (see TOKEN_QUERY_PARAM). Every other parameter is passed
    through untouched and in order."""
    rel = request.rel_url
    query = rel.query_string
    if not query or request.path.startswith(PLUGIN_PATH_PREFIX):
        return rel.path_qs
    kept = "&".join(
        part for part in query.split("&")
        if part.split("=", 1)[0] != TOKEN_QUERY_PARAM
    )
    return f"{rel.path}?{kept}" if kept else rel.path


def _forward_response_headers(headers) -> dict[str, str]:
    # Preserve Content-Length when upstream sends one. Stripping it forces
    # aiohttp into Transfer-Encoding: chunked, which adds per-chunk
    # framing overhead and prevents the client from pre-allocating /
    # showing progress. For Mainsail's ~2MB JS bundle over Cloudflare +
    # cellular, the extra round-trips were enough to trip a WebView
    # cancel mid-stream (observed as "Cannot write to closing transport"
    # on the proxy side, ERR_INCOMPLETE_CHUNKED_ENCODING on the client).
    return {
        k: v for k, v in headers.items()
        if k.lower() not in HOP_BY_HOP_HEADERS
    }


# ─── HTTP proxy ─────────────────────────────────────────────────────────────

async def _proxy_http(
    request: web.Request, backend_base: str,
) -> web.StreamResponse:
    client: ClientSession = request.app["client"]
    target_url = backend_base + _upstream_path_qs(request)
    # Path only for the journal: the query string can carry mg_token.
    log_target = backend_base + request.path
    headers = _forward_request_headers(request)

    # Streaming request body. aiohttp can take a StreamReader directly.
    body = request.content if request.body_exists else None

    try:
        async with client.request(
            request.method, target_url,
            headers=headers,
            data=body,
            allow_redirects=False,
        ) as upstream:
            response = web.StreamResponse(
                status=upstream.status,
                reason=upstream.reason,
                headers=_forward_response_headers(upstream.headers),
            )
            await response.prepare(request)
            # 256 KiB chunks: large enough that a ~2 MB Mainsail bundle is
            # ~8 await round-trips instead of ~32, small enough that
            # backpressure on cellular doesn't pile up. The actual TCP
            # write size on the wire is independent.
            async for chunk in upstream.content.iter_chunked(256 * 1024):
                await response.write(chunk)
            await response.write_eof()
            return response
    except asyncio.CancelledError:
        raise
    except (ConnectionResetError, ConnectionAbortedError) as exc:
        # Client (cloudflared / WebView) closed the connection mid-stream.
        # 499 is the de-facto "client closed request" code (nginx-ism);
        # aiohttp may not even get to send it because the client is gone,
        # but the empty Response is a valid return value either way.
        # Debug-only log because this is normal behaviour (back-button
        # mid-load, cellular handoff, WebView cancel for any reason).
        logger.debug("client disconnect during %s %s: %s",
                     request.method, log_target, exc)
        return web.Response(status=499, text="")
    except Exception as exc:
        logger.warning("upstream %s %s failed: %s",
                       request.method, log_target, exc)
        return web.Response(status=502, text="bad gateway\n")


# ─── External-camera relay ──────────────────────────────────────────────────


def _extcam_target_ok(raw: str) -> Optional[str]:
    """Validate a client-supplied external-camera URL before the proxy will
    fetch it. Returns the URL to forward to, or None if it fails the SSRF
    allow-list.

    Only plain http to a LITERAL private IPv4 is allowed - that's a camera on
    the local network (a phone webcam, an IP cam). Everything that could turn
    this relay into a weapon is refused:
      • non-http schemes (file://, gopher://, …)
      • hostnames (no DNS lookup at all → no DNS-rebinding window)
      • loopback 127/8        → can't pivot to Moonraker / this proxy
      • link-local 169.254/16 → can't reach cloud metadata (169.254.169.254)
      • public / CGNAT / multicast / reserved / unspecified
    """
    if not raw:
        return None
    try:
        parts = urlsplit(raw)
    except ValueError:
        return None
    if parts.scheme != "http":
        return None
    host = parts.hostname
    if not host:
        return None
    try:
        ip = ipaddress.ip_address(host)
    except ValueError:
        return None  # not a bare IP literal → reject
    if ip.version != 4 or not ip.is_private:
        return None
    if (ip.is_loopback or ip.is_link_local or ip.is_multicast
            or ip.is_reserved or ip.is_unspecified):
        return None
    return raw


def _extcam_log_target(raw: str) -> str:
    """Loggable form of a client-supplied camera URL: scheme + host + path,
    query dropped (a camera URL can carry credentials, and our own request
    URL carries mg_token - neither belongs in the journal)."""
    if not raw:
        return "(empty)"
    try:
        p = urlsplit(raw)
    except ValueError:
        return "(unparseable)"
    return f"{p.scheme or '?'}://{p.netloc or '?'}{p.path or ''}"


async def _proxy_extcam(request: web.Request) -> web.StreamResponse:
    """Relay a snapshot / MJPEG frame from a LAN camera the client points us
    at. Auth was already enforced by _authorize. The app reads one frame then
    disconnects; the byte cap is a backstop against a target that streams
    forever, and the content-type gate stops us relaying arbitrary content
    from whatever happens to answer on that host:port.

    Every NON-frame outcome logs one terse line (the happy path stays
    silent - the /run-log lesson). The app swallows relay failures by design,
    so without these lines a remote camera that never frames is invisible at
    every layer; with them, `journalctl -u moongate-authproxy` names the
    failing hop: gate reject (a https/hostname URL in the tile gear), an
    upstream error, or a 200 that carried no image (the cold-camera-that-
    couldn't-start signature)."""
    raw = request.query.get("u", "")
    target = _extcam_target_ok(raw)
    if target is None:
        logger.info("extcam reject (not plain-http private-IPv4): %s",
                    _extcam_log_target(raw))
        return web.Response(status=400, text="bad target\n",
                            headers={"Cache-Control": "no-store"})

    client: ClientSession = request.app["client"]
    headers = {
        "User-Agent": "moongate-extcam",
        "Accept": "image/jpeg, image/*, multipart/x-mixed-replace, */*",
    }
    try:
        async with client.request(
            "GET", target, headers=headers, allow_redirects=False,
        ) as upstream:
            if upstream.status != 200:
                logger.info("extcam %s -> upstream %s",
                            _extcam_log_target(target), upstream.status)
                return web.Response(status=502, text="camera error\n")
            ctype = upstream.headers.get("Content-Type", "")
            low = ctype.lower()
            if not (low.startswith("image/")
                    or "multipart/x-mixed-replace" in low
                    or low.startswith("application/octet-stream")):
                # A 200 with an empty/none content-type is how a camera
                # backend that failed to start its producer answers.
                logger.info("extcam %s -> 200 but content-type %r",
                            _extcam_log_target(target), ctype[:60])
                return web.Response(status=415, text="unsupported\n")

            response = web.StreamResponse(
                status=200,
                headers={
                    "Content-Type": ctype or "application/octet-stream",
                    "Cache-Control": "no-store",
                },
            )
            await response.prepare(request)
            sent = 0
            async for chunk in upstream.content.iter_chunked(64 * 1024):
                await response.write(chunk)
                sent += len(chunk)
                if sent >= EXTCAM_MAX_BYTES:
                    break
            if sent == 0:
                # Image content-type but not one byte of body - the upstream
                # accepted the request and produced nothing.
                logger.info("extcam %s -> 200 with 0 bytes",
                            _extcam_log_target(target))
            await response.write_eof()
            return response
    except asyncio.CancelledError:
        raise
    except (ConnectionResetError, ConnectionAbortedError):
        # App got its frame and closed the connection - normal.
        return web.Response(status=499, text="")
    except Exception as exc:
        logger.warning("extcam %s failed: %s",
                       _extcam_log_target(target), exc)
        return web.Response(status=502, text="camera unreachable\n")


# ─── WebSocket proxy ────────────────────────────────────────────────────────

# Per-direction frame buffer between the reader and writer halves of
# _relay_one_direction. Sized for ~8 s of typical Mainsail/Moonraker
# WS traffic (~4 frames/sec during a print): big enough to absorb a
# transient cellular send-stall, small enough to apply backpressure
# if the destination is genuinely stuck. See _relay_one_direction for
# the why.
_WS_QUEUE_MAXSIZE = 32


async def _relay_one_direction(src, dst, label: str) -> None:
    """Read from `src` and write to `dst` with a queue between them.

    The naive `async for msg in src: await dst.send(msg)` shape blocks
    the source-side read loop whenever the destination is slow - and on
    cellular through the tunnel, `dst.send` can take 4-6 s. aiohttp's
    autoping (which is what carries Moonraker's keepalive pings through
    this layer, since heartbeat=None is set on both legs by design)
    only fires when the read side calls receive() next. A blocked
    sender therefore meant Moonraker saw a 6 s pong RTT on a localhost
    socket, decided the connection was dead, and closed the WS with
    code 1000. Mainsail then showed "Connection failed" every 30-60 s
    on cellular.

    Splitting reads from writes via a small asyncio.Queue keeps the
    reader loop tight - autoping fires on its own schedule regardless
    of how slow the destination is. The queue's maxsize provides
    backpressure if dst is consistently slow: once 32 frames pile up,
    queue.put blocks the reader too, but only after several seconds
    of slack vs the previous shape's immediate stall.
    """
    queue: "asyncio.Queue[Optional[Tuple[str, object]]]" = asyncio.Queue(
        maxsize=_WS_QUEUE_MAXSIZE,
    )

    async def reader() -> None:
        try:
            async for msg in src:
                if msg.type == WSMsgType.TEXT:
                    await queue.put(("text", msg.data))
                elif msg.type == WSMsgType.BINARY:
                    await queue.put(("binary", msg.data))
                elif msg.type in (WSMsgType.CLOSE,
                                  WSMsgType.CLOSED,
                                  WSMsgType.ERROR):
                    break
        finally:
            # Sentinel: tell the writer to drain & exit. Wrapped in
            # try because the writer may already be dead and the
            # queue may be full at cancellation.
            try:
                queue.put_nowait(None)
            except asyncio.QueueFull:
                pass

    async def writer() -> None:
        while True:
            item = await queue.get()
            if item is None:
                return
            kind, data = item
            try:
                if kind == "text":
                    await dst.send_str(data)  # type: ignore[arg-type]
                elif kind == "binary":
                    await dst.send_bytes(data)  # type: ignore[arg-type]
            except Exception:
                # dst is closed or in an unsendable state. Bail; the
                # reader will exit when src closes.
                return

    reader_task = asyncio.create_task(reader())
    writer_task = asyncio.create_task(writer())
    try:
        # Whichever side finishes first wins - the other gets cancelled
        # so a half-closed leg can't keep the other end alive.
        await asyncio.wait(
            {reader_task, writer_task},
            return_when=asyncio.FIRST_COMPLETED,
        )
    except Exception as exc:
        logger.debug("ws relay %s wait raised: %s", label, exc)
    finally:
        for t in (reader_task, writer_task):
            if not t.done():
                t.cancel()
        # Reap cancellations so we don't leave dangling tasks.
        await asyncio.gather(reader_task, writer_task,
                             return_exceptions=True)


async def _proxy_websocket(
    request: web.Request, backend_base: str,
) -> web.WebSocketResponse:
    # Auth is enforced on the upgrade request (already done by _authorize
    # before this is called). Subsequent frames inherit that trust until
    # close; standard pattern for token-auth'd WebSockets.
    #
    # heartbeat=None on both legs is deliberate:
    #   - Both Moonraker and Mainsail have their own WS keepalive logic.
    #   - Adding our own heartbeat on top means three layers of pings
    #     (theirs + ours-toward-them + ours-toward-the-other-side). Each
    #     ping needs an auto-pong from the asyncio loop, which under
    #     load (the proxy also handles 4 s status polling + asset
    #     forwarding) was queueing behind data frames. Moonraker's
    #     "Pong Time Elapsed: 6.03 s" log entries showed the pong RTT
    #     drifting up to 6 s on a localhost socket - well past its own
    #     timeout. Moonraker then closed the WS (code 1000), Mainsail
    #     showed "Connection failed" and reconnected.
    #   - With heartbeat disabled here, Moonraker's own pings flow
    #     through aiohttp's autoping path (which IS still on, see below)
    #     and we don't compete for the loop. Mainsail's status-update
    #     traffic (sub-second cadence) keeps the connection from going
    #     idle long enough for any intermediary to drop it.
    client_ws = web.WebSocketResponse(autoping=True, heartbeat=None)
    await client_ws.prepare(request)

    target_url = backend_base + _upstream_path_qs(request)
    if target_url.startswith("http://"):
        target_url = "ws://" + target_url[len("http://"):]
    elif target_url.startswith("https://"):
        target_url = "wss://" + target_url[len("https://"):]

    # Forward identification headers (User-Agent etc.) to Moonraker so
    # its log reflects the real client, not "Python/3.11 aiohttp/...".
    #
    # Origin MUST be stripped: Moonraker enforces cors_domains on WS
    # upgrades. The browser's Origin is the tunnel hostname (e.g.
    # `https://abc.trycloudflare.com`), which is not - and cannot
    # practically be - in the user's cors_domains list (tunnel URL
    # rotates on every Pi reboot). Without an Origin header Moonraker
    # treats the upgrade as a non-browser request and accepts it
    # because the connection is from a trusted_clients address
    # (127.0.0.1, since the proxy fronts everything). Same effect as
    # before this commit when we passed no headers at all - but we
    # keep User-Agent etc. for log visibility.
    #
    # Sec-WebSocket-* are dropped because aiohttp's ws_connect generates
    # its own (different key, etc.) and would conflict with stale values.
    _WS_HEADERS_TO_DROP = {"sec-websocket-key", "sec-websocket-version",
                           "sec-websocket-extensions",
                           "sec-websocket-protocol",
                           "origin"}
    ws_headers = {
        k: v for k, v in _forward_request_headers(request).items()
        if k.lower() not in _WS_HEADERS_TO_DROP
    }

    client: ClientSession = request.app["client"]
    try:
        async with client.ws_connect(
            target_url, autoping=True, heartbeat=None,
            headers=ws_headers,
            timeout=ClientTimeout(total=None, connect=10),
        ) as backend_ws:
            await asyncio.gather(
                _relay_one_direction(
                    client_ws, backend_ws, "client→backend"),
                _relay_one_direction(
                    backend_ws, client_ws, "backend→client"),
                return_exceptions=True,
            )
    except Exception as exc:
        # Path only: the query string can carry mg_token.
        logger.warning("ws connect to %s%s failed: %s",
                       backend_base, request.path, exc)

    if not client_ws.closed:
        await client_ws.close(code=1011, message=b"backend gone")
    return client_ws


# ─── Unified handler ────────────────────────────────────────────────────────

@web.middleware
async def _unhandled_error_middleware(request, handler):
    """Last-resort catch: journal the traceback and answer a terse 500.
    Without this, an unhandled exception renders aiohttp's stock HTML error
    page ("Server got itself in trouble") and the journal shows NOTHING - the
    0.6.20 pyjwt=None regression served that page to every tunnel request
    with zero log lines to find it by. request.path deliberately, not
    path_qs: the query string can carry mg_token."""
    try:
        return await handler(request)
    except asyncio.CancelledError:
        raise
    except web.HTTPException:
        raise
    except Exception:
        logger.exception("unhandled error serving %s %s",
                         request.method, request.path)
        return web.Response(status=500, text="internal error\n",
                            headers={"Cache-Control": "no-store"})


async def handle(request: web.Request) -> web.StreamResponse:
    deny = await _authorize(request)
    if deny is not None:
        return deny

    if request.path == EXTCAM_PATH:
        return await _proxy_extcam(request)

    # v0.6.32: the app marks the interface it wants with an mg_ui cookie
    # (never a port - only a type the component's own probe listed routes).
    backend = _backend_for(
        request.path,
        request.cookies.get("mg_ui"),
        request.app["frontends"].current,
    )

    if request.headers.get("Upgrade", "").lower() == "websocket":
        return await _proxy_websocket(request, backend)

    return await _proxy_http(request, backend)


# ─── Lifecycle ──────────────────────────────────────────────────────────────

async def _on_startup(app: web.Application) -> None:
    # auto_decompress=False is critical for transparent proxying. The
    # default decompresses gzipped upstream responses server-side, but we
    # forward Content-Encoding: gzip unchanged - so the client would try
    # to gunzip already-decompressed bytes and fail. Disabling means the
    # raw compressed bytes are relayed end-to-end, with Content-Encoding
    # and Content-Length intact and matching each other.
    app["client"] = ClientSession(
        timeout=ClientTimeout(total=None, connect=10),
        auto_decompress=False,
    )
    jwks = JwksCache(
        DEFAULT_SUPABASE_URL, DEFAULT_SUPABASE_ANON_KEY,
        JWKS_CACHE, JWKS_TTL,
    )
    await asyncio.to_thread(jwks.fetch_now)
    app["verifier"] = AccessTokenVerifier(jwks)
    app["owner"] = OwnerWatcher(OWNER_FILE)
    app["frontends"] = FrontendsWatcher(FRONTENDS_FILE)
    logger.info(
        "moongate-authproxy ready on %s:%d → Moonraker=%s, Mainsail=%s",
        LISTEN_HOST, LISTEN_PORT, MOONRAKER_URL, MAINSAIL_URL,
    )


async def _on_cleanup(app: web.Application) -> None:
    client: ClientSession = app["client"]
    await client.close()


def make_app() -> web.Application:
    app = web.Application(middlewares=[_unhandled_error_middleware])
    app.on_startup.append(_on_startup)
    app.on_cleanup.append(_on_cleanup)
    # One catch-all that handles every HTTP method on every path, including
    # WebSocket upgrades.
    app.router.add_route("*", "/{tail:.*}", handle)
    return app


def main() -> None:
    logging.basicConfig(
        level=getattr(logging, LOG_LEVEL, logging.INFO),
        format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
    )
    # 0.6.33: nothing this process logs may carry an access token.
    install_token_redaction()
    # v0.6.21: moongate_standalone imports PyJWT/cryptography lazily (0.6.20,
    # so LAN-only never pays their RAM) and the probe only runs when the
    # Moonraker component constructs in cloud mode - in ITS process. This
    # process reuses that module's verifier classes and must run the probe
    # itself, or pyjwt stays None and every tunnel request dies as an
    # unhandled 500. The proxy only exists on cloud-mode installs, so the
    # deps are a hard requirement: exit loud and let systemd surface it
    # rather than serve a broken tunnel.
    deps_err = _import_cloud_deps()
    if deps_err is not None:
        logger.critical("cannot start: %s", deps_err)
        sys.exit(1)
    # access_log=None: aiohttp's default access logger writes one INFO line
    # per proxied request, and at the app's poll cadence that is ~13 MB/day
    # into a log nothing rotates (it filled a Pi's /run tmpfs in ~2 weeks).
    # The lines also carry the mg_token query parameter. Warnings/errors
    # from the proxy itself still log normally.
    web.run_app(make_app(), host=LISTEN_HOST, port=LISTEN_PORT, access_log=None)


if __name__ == "__main__":
    main()
