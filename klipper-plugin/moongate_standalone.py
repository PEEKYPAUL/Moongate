"""
Moongate - single-file Moonraker component.

The version Mainsail's Software Update panel shows is derived from the repo's
git tags (the vX.Y.Z release tags), not from a version string in this file;
see install.sh for the clone settings that make tag-based detection work. The
MOONGATE_PLUGIN_VERSION constant below is separate - it is reported only in
bug-report diagnostics to identify the exact plugin build, and does not drive
the update panel.

Replaces the v0.2.x Pi-issued HS256 JWT model with EdDSA tokens issued by
Supabase Edge Functions. The Pi:
  • Owns an Ed25519 device keypair (~/.config/moongate/device_ed25519)
  • Pre-registers enrollment-token hashes via /enroll-prepare (signed, 0.6.33)
  • Heartbeats the current Cloudflare Quick Tunnel URL (signed) every 5 min
  • Verifies inbound EdDSA JWTs against Supabase's /jwks (cached, 1 h TTL)
  • Stores the bound owner_user_id after the first valid /status or /control
    call - that user is the printer's owner from then on

Deploy as ~/moonraker/moonraker/components/moongate.py (install.sh symlinks).

Post-update chores run HERE, at component load (0.6.28+): Moonraker never
executes an extension's install_script (it only scans it for PKGLIST
lines), so klipper-plugin/update.sh is a manual tool and everything that
must follow a git pull without sudo lives in _post_update_chores().

Endpoints registered:
  POST /server/moongate/pair          - start a pairing session (called by macro)
  GET  /server/moongate/qr            - return the current QR URL
  GET  /server/moongate/status        - printer state (EdDSA-authed)
  POST /server/moongate/status        - the same, token in the JSON body (0.6.34)
  POST /server/moongate/control       - pause/resume/cancel/etc. (EdDSA-authed)
  POST /server/moongate/reset-owner   - wipe pairing (another LAN device only)
  GET  /server/moongate/pair-page     - JSON metadata for the HTML pair page

Macros (in moongate.cfg via install.sh):
  MOONGATE_PAIR           - start a new pairing session
  MOONGATE_RESET_OWNER    - clear local owner state to allow re-pairing
  MOONGATE_STATUS         - cloud + tunnel health in the console
  MOONGATE_NOTIFY         - push a custom message to the owner's phone(s)
  MOONGATE_TEMP_NOTIFY    - alert once temperatures are reached / cooled (v0.6.27)
"""
from __future__ import annotations

import asyncio
import base64
import hashlib
import json
import logging
import re
import secrets
import string
import subprocess
import time
import urllib.error
import urllib.parse
import urllib.request
from dataclasses import asdict, dataclass
from email.utils import parsedate_to_datetime
from pathlib import Path
from typing import Any, Dict, Optional

# v0.6.17: PyJWT + cryptography only power CLOUD mode (pairing, heartbeat
# signing, token verification). LAN-only installs never touch them, and the
# embedded hosts in docs/third-party-printers.md (no pip, no prebuilt wheels)
# can't install them at all - so their absence must not stop the module from
# loading.
#
# v0.6.20: the import moved from module level into _import_cloud_deps(),
# called only when CLOUD mode constructs. A module-level try-import still
# LOADED the pair whenever they happened to be installed, and a
# present-but-unused cryptography costs ~6.5 MB of RSS inside Moonraker
# (measured on a 32-bit Pi: module import ~1 MB without the pair, ~7.5 MB
# with) - real money on the ~112 MB embedded hosts LAN-only exists for.
# _CLOUD_DEPS_ERROR doubles as the "why" surfaced in the log, the
# MOONGATE_PAIR console output and error responses when a CLOUD-mode box is
# missing them; it stays None until cloud construction first probes.
#
# v0.6.21: the auth proxy is a SEPARATE process that imports this module's
# verifier classes without ever constructing MoongatePlugin (the one place
# the probe ran), so it must call _import_cloud_deps() itself at startup.
# 0.6.20 shipped without that: pyjwt stayed None there and every tunnel
# request died as an unhandled 500 while LAN and heartbeats stayed healthy
# (first field report 2026-08-03).
pyjwt             = None  # type: ignore[assignment]
serialization     = None  # type: ignore[assignment]
Ed25519PrivateKey = None  # type: ignore[assignment]
Ed25519PublicKey  = None  # type: ignore[assignment]
_CLOUD_DEPS_ERROR: Optional[str] = None
_CLOUD_DEPS_PROBED = False


def _import_cloud_deps() -> Optional[str]:
    """Import PyJWT + cryptography into the module globals, once. Returns
    None on success, else the human-readable reason (also kept in
    _CLOUD_DEPS_ERROR). Idempotent - the verdict is cached either way."""
    global pyjwt, serialization, Ed25519PrivateKey, Ed25519PublicKey
    global _CLOUD_DEPS_ERROR, _CLOUD_DEPS_PROBED
    if _CLOUD_DEPS_PROBED:
        return _CLOUD_DEPS_ERROR
    _CLOUD_DEPS_PROBED = True
    try:
        import jwt as _pyjwt  # PyJWT
        from cryptography.hazmat.primitives import serialization as _serialization
        from cryptography.hazmat.primitives.asymmetric.ed25519 import (
            Ed25519PrivateKey as _priv,
            Ed25519PublicKey as _pub,
        )
    except ImportError as exc:
        _CLOUD_DEPS_ERROR = (
            f"cloud dependencies unavailable ({exc}); cloud pairing and "
            "heartbeats are disabled. Install PyJWT[crypto] + cryptography into "
            "Moonraker's Python, or run LAN-only (lan_only: true)."
        )
        return _CLOUD_DEPS_ERROR
    pyjwt             = _pyjwt
    serialization     = _serialization
    Ed25519PrivateKey = _priv
    Ed25519PublicKey  = _pub
    return None

logger = logging.getLogger("moonraker.moongate")

# Bumped on each release; surfaced in the /status response so the app's bug
# reports show which plugin a Pi is actually running - the #1 triage blind spot
# (an old plugin explains most "works on LAN / fails over tunnel" reports).
MOONGATE_PLUGIN_VERSION = "0.6.35"


# ═══════════════════════════════════════════════════════════════════════════════
# Paths + defaults
# ═══════════════════════════════════════════════════════════════════════════════

CONFIG_DIR   = Path.home() / ".config" / "moongate"
DEVICE_KEY   = CONFIG_DIR / "device_ed25519"
OWNER_FILE   = CONFIG_DIR / "owner.json"
# v0.6.32: the web interfaces this Pi serves ({"frontends": [{type, port}]}),
# written by the component after each probe and read by the auth proxy (a
# separate process) to route a tunnel session to the interface the app chose.
FRONTENDS_FILE = CONFIG_DIR / "frontends.json"
CONFIG_FILE  = CONFIG_DIR / "config.json"
JWKS_CACHE   = CONFIG_DIR / "jwks.json"

# v0.4.4 - Avahi mDNS advertisement for LAN discovery from the v0.5+ app.
# See docs/v0.5-lan-discovery-design.md §6 for the full design.
# AVAHI_SERVICE_TMP lives in the pi-owned config dir; the install-time
# sudoers entry at /etc/sudoers.d/moongate-avahi permits exactly one cp
# from AVAHI_SERVICE_TMP to AVAHI_SERVICE_FILE and one rm of the latter.
AVAHI_SERVICE_FILE = Path("/etc/avahi/services/moongate.service")
AVAHI_SERVICE_TMP  = CONFIG_DIR / "moongate-avahi.service.tmp"

AVAHI_SERVICE_TEMPLATE = """<?xml version="1.0" standalone='no'?>
<!DOCTYPE service-group SYSTEM "avahi-service.dtd">
<service-group>
  <name replace-wildcards="yes">Moongate on %h</name>
  <service>
    <type>_moongate._tcp</type>
    <port>{http_port}</port>
    <txt-record>printer_id={printer_id}</txt-record>
    <txt-record>http_port={http_port}</txt-record>
    <txt-record>version=v0.5</txt-record>
  </service>
</service-group>
"""

# v0.3.0 talks to one centrally-hosted Supabase project. Override via
# ~/.config/moongate/config.json if you ever want a self-hosted backend.
DEFAULT_SUPABASE_URL = "https://wlmmaoupmupbrrkcjglj.supabase.co"

# v0.6.35 (CF Workers Phase 1): heartbeats go to a Cloudflare Worker that does
# exactly what the printer-heartbeat Edge Function does and writes to the same
# database (cloudflare/heartbeat-worker). Supabase meters Edge Function calls
# and heartbeats were ~90 % of them. The Edge Function stays live: any beat
# the Worker itself did not answer (see worker_answered) falls back to it,
# and older plugins keep using it. Empty = Supabase only. Used ONLY with the default supabase_url, so a
# self-hosted backend never sends its heartbeats to our Worker; config.json
# "heartbeat_url" overrides either way ("" switches the Worker off).
DEFAULT_HEARTBEAT_URL = ""
DEFAULT_SUPABASE_ANON_KEY = (
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9."
    "eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndsbW1hb3VwbXVwYnJya2NqZ2xqIiwicm9sZSI6"
    "ImFub24iLCJpYXQiOjE3Nzk2NTAyMzYsImV4cCI6MjA5NTIyNjIzNn0."
    "EnIxrykASzZCBBCJtDVJetiWBFKGgFTQDRdkyhBCasw"
)

DEFAULT_CONFIG = {
    "supabase_url":               DEFAULT_SUPABASE_URL,
    "supabase_anon_key":          DEFAULT_SUPABASE_ANON_KEY,
    "http_port":                  80,
    "heartbeat_interval_seconds": 300,   # 5 min
    "jwks_ttl_seconds":           3600,  # 1 hour
    "enrollment_ttl_seconds":     600,   # 10 min
    # LAN-only mode: no cloud, no tunnel. Set true by install.sh --lan-only.
    # Pairing becomes a cloud-free "add by LAN address" QR, and /status +
    # /control skip the EdDSA token (LAN is trusted by subnet, exactly as
    # Moonraker's own trusted_clients treats it). See _authenticate + _handle_qr.
    "lan_only":                   False,
    # v0.6.23 tunnel watchdog: self-heal a wedged cloudflared (see the
    # TunnelWatchdog block comment). On by default; [moongate]
    # tunnel_watchdog in moonraker.conf overrides, same as lan_only.
    "tunnel_watchdog":            True,
}

ACCESS_TOKEN_AUDIENCE = "moongate-printer"
ACCESS_TOKEN_ISSUER   = "moongate"

# Enrollment-token format: GATE-XXXX-XXXX, digits only (easy to type on phone)
CODE_CHARS = string.digits

# /enroll-prepare is signed with a timestamp the server holds to a 60 s window.
# When it answers 401 and its Date header shows this Pi's clock is off by more
# than this, the request is retried once on the server's time - a Pi with a
# wrong clock must still be able to pair (it could before requests were signed).
ENROLL_SKEW_RETRY_SECONDS = 5


# ═══════════════════════════════════════════════════════════════════════════════
# Log hygiene (0.6.33)
# ═══════════════════════════════════════════════════════════════════════════════
# Moonraker logs every request it answers with an error, full URL included,
# and on our endpoints that URL carries the caller's access token
# (?mg_token=...). moonraker.log is the file people attach to a support
# request, so the token has no business in it. The filter below rewrites any
# log record that carries the parameter before it is written, for the file
# and the journal alike. The auth proxy installs it in its own process too.

# Two spellings: the URL parameter (mg_token=VALUE) and the way the same
# argument reads when a dict of request arguments is logged, which Moonraker
# does in verbose mode ('mg_token': 'VALUE' / "mg_token": "VALUE").
_TOKEN_IN_LOG = re.compile(
    r"""(mg_token(?:=|['"]\s*:\s*['"]))[^&\s"',)}]+""")
REDACTED      = "<redacted>"


class _TokenRedactFilter(logging.Filter):
    def filter(self, record: logging.LogRecord) -> bool:
        try:
            message = record.getMessage()
            if "mg_token" in message:
                record.msg  = _TOKEN_IN_LOG.sub(r"\1" + REDACTED, message)
                record.args = ()
        except Exception:
            pass    # log hygiene must never break logging itself
        return True


def install_token_redaction() -> int:
    """Attach the redaction filter to every handler of the root logger, once
    each. Returns how many handlers carry it."""
    handlers = logging.getLogger().handlers
    for handler in handlers:
        if not any(isinstance(f, _TokenRedactFilter) for f in handler.filters):
            handler.addFilter(_TokenRedactFilter())
    return len(handlers)


# ═══════════════════════════════════════════════════════════════════════════════
# Network helpers (kept from v0.2.x - same cloudflared URL detection logic)
# ═══════════════════════════════════════════════════════════════════════════════

def _get_local_ip() -> str:
    import socket
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "localhost"


# Cloudflare's tunnel-provisioning API lives on the same trycloudflare.com
# domain but is NOT a tunnel - cloudflared prints it in its own output/logs, and
# the loose regex below otherwise matches it (seen in the wild as a bogus
# reported URL, https://api.trycloudflare.com). Never treat it as our tunnel.
_NON_TUNNEL_URLS = {"https://api.trycloudflare.com"}


def _get_tunnel_url() -> Optional[str]:
    """Return the active Cloudflare Quick Tunnel URL or None."""
    pattern = re.compile(r"https://[a-z0-9-]+\.trycloudflare\.com")

    def _pick(text: str, *, last: bool) -> Optional[str]:
        urls = [u for u in pattern.findall(text) if u not in _NON_TUNNEL_URLS]
        if not urls:
            return None
        return urls[-1] if last else urls[0]

    # 1. cloudflared local REST API - always-live URL
    for port in (20241, 2000):
        for path in ("/quicktunnel", "/metrics", "/"):
            try:
                with urllib.request.urlopen(f"http://localhost:{port}{path}", timeout=2) as resp:
                    body = resp.read().decode(errors="replace")
                    url = _pick(body, last=False)
                    if url:
                        return url
            except Exception:
                pass

    # 2. log file - last match survives URL rotation
    for p in (Path("/run/moongate-tunnel.log"), Path("/tmp/moongate-tunnel.log")):
        if p.exists():
            try:
                url = _pick(p.read_text(), last=True)
                if url:
                    return url
            except Exception:
                pass

    # 3. journalctl fallback
    for unit in ("moongate-tunnel", "cloudflared"):
        try:
            result = subprocess.run(
                ["journalctl", "-u", unit, "--no-pager", "-n", "500"],
                capture_output=True, text=True, timeout=5,
            )
            url = _pick(result.stdout, last=True)
            if url:
                return url
        except Exception:
            pass
    return None


def _get_tunnel_subdomain(tunnel_url: Optional[str]) -> Optional[str]:
    if not tunnel_url:
        return None
    m = re.search(r"https?://([a-z0-9-]+)\.trycloudflare\.com", tunnel_url)
    return m.group(1) if m else None


def _b64std(data: bytes) -> str:
    return base64.b64encode(data).decode()


def _b64url_pad(s: str) -> bytes:
    return base64.urlsafe_b64decode(s + "=" * (-len(s) % 4))


# v0.6.22 - every enabled Moonraker webcam rides /status (`webcams: [...]`),
# not just the first, so the app's dashboard tile can offer a camera switcher.
# Payload backstop: nobody runs 8 cameras on one printer; a runaway list (a
# scripted config gone wrong) must not bloat every 4-second poll.
_WEBCAM_LIST_CAP = 8


def _external_cam_url(raw: Any) -> Optional[str]:
    """An absolute http(s) URL whose host is some OTHER device on the
    network (not localhost / 127.x) - i.e. a camera Moonraker can't
    snapshot for us, e.g. an old phone running an IP-webcam app and
    configured in Mainsail as a stream_url like
    http://192.168.0.107:8080/video. Returns the URL, else None. The
    app uses it directly on LAN, or via the /mg-extcam proxy remote."""
    s = (raw or "").strip()
    m = re.match(r"^https?://([^/:]+)", s, re.IGNORECASE)
    if not m:
        return None
    host = m.group(1).lower()
    if host == "localhost" or host.startswith("127."):
        return None
    return s


def _webcam_entry(cam: dict, index: int = 0) -> dict:
    """Normalise ONE raw Moonraker webcam entry into the shape /status
    carries. Defensive on every field - one half-configured camera must
    never take the whole list (or the poll) down with it."""
    _default_path = "/webcam/?action=snapshot"
    _default_fps  = 15

    stream_external   = _external_cam_url(cam.get("stream_url"))
    snapshot_external = _external_cam_url(cam.get("snapshot_url"))

    # Relative Pi-served snapshot path for the normal (Crowsnest / uv4l)
    # case. An absolute EXTERNAL snapshot_url must NOT leak into
    # snapshot_path - the app would build tunnel_base + absolute_url and
    # get garbage - so fall back to the default and surface the external
    # URL separately via snapshot_external instead.
    snap_raw = (cam.get("snapshot_url") or "").strip()
    if snapshot_external:
        snap = _default_path
    elif snap_raw:
        snap = re.sub(
            r"^https?://(localhost|127\.0\.0\.1)(:\d+)?", "", snap_raw)
    else:
        snap = _default_path

    raw_fps = cam.get("target_fps", _default_fps)
    try:
        tgt_fps = int(raw_fps)
        if tgt_fps < 1 or tgt_fps > 60:
            tgt_fps = _default_fps
    except (TypeError, ValueError):
        tgt_fps = _default_fps

    try:
        rotation = int(cam.get("rotation", 0) or 0)
    except (TypeError, ValueError):
        rotation = 0

    # Moonraker names default to "webcam"; an empty one still needs a label
    # the app can show in the picker. uid is the stable identity (survives
    # renames); older Moonraker without uids falls back to name matching.
    name = str(cam.get("name") or "").strip() or f"Camera {index + 1}"
    uid  = str(cam.get("uid")  or "").strip() or None

    return {
        "name":              name,
        "uid":               uid,
        "snapshot_path":     snap or _default_path,
        "flip_horizontal":   bool(cam.get("flip_horizontal", False)),
        "flip_vertical":     bool(cam.get("flip_vertical",   False)),
        "rotation":          rotation,
        "target_fps":        tgt_fps,
        "stream_external":   stream_external,
        "snapshot_external": snapshot_external,
    }


def _webcam_entries(webcams: Any) -> list:
    """The full normalised camera list for /status: enabled entries only,
    original Moonraker order kept (index feeds the fallback names), capped
    at _WEBCAM_LIST_CAP."""
    entries: list = []
    if not isinstance(webcams, list):
        return entries
    for i, cam in enumerate(webcams):
        if not isinstance(cam, dict):
            continue
        if cam.get("enabled", True) is False:
            continue
        entries.append(_webcam_entry(cam, i))
        if len(entries) >= _WEBCAM_LIST_CAP:
            break
    return entries


# ═══════════════════════════════════════════════════════════════════════════════
# DeviceKey - Ed25519 keypair persisted on disk
# ═══════════════════════════════════════════════════════════════════════════════

class DeviceKey:
    """Ed25519 device identity. Private key never leaves the Pi. Public key
    is shared via the QR (so the app can send it to Supabase /printer-claim)
    and embedded in heartbeats (so Supabase can verify Pi-signed payloads)."""

    def __init__(self, path: Path) -> None:
        self.path = path
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.exists():
            self._priv = serialization.load_pem_private_key(path.read_bytes(), password=None)
            if not isinstance(self._priv, Ed25519PrivateKey):
                raise RuntimeError(f"Unexpected key type at {path}: {type(self._priv).__name__}")
        else:
            self._priv = Ed25519PrivateKey.generate()
            path.write_bytes(self._priv.private_bytes(
                encoding=serialization.Encoding.PEM,
                format=serialization.PrivateFormat.PKCS8,
                encryption_algorithm=serialization.NoEncryption(),
            ))
            path.chmod(0o600)
            logger.info("Generated new Ed25519 device key at %s", path)

    @property
    def public_bytes(self) -> bytes:
        return self._priv.public_key().public_bytes(
            encoding=serialization.Encoding.Raw,
            format=serialization.PublicFormat.Raw,
        )

    @property
    def public_key_b64(self) -> str:
        return _b64std(self.public_bytes)

    def sign(self, message: bytes) -> bytes:
        return self._priv.sign(message)

    def sign_b64(self, message: bytes) -> str:
        return _b64std(self.sign(message))


# ═══════════════════════════════════════════════════════════════════════════════
# JwksCache - fetch + cache the EdDSA verification keys
# ═══════════════════════════════════════════════════════════════════════════════

class JwksCache:
    # Minimum spacing between /jwks fetch ATTEMPTS. A successful fetch is
    # naturally rate-limited by `ttl` (it updates _fetched_at), but a FAILED
    # one is not - fetch_now() leaves _fetched_at stale on failure, so before
    # this guard a Pi whose fetch never succeeds (no network, or a broken
    # cryptography lib yielding "no usable keys" from a 200) re-fetched on
    # EVERY token verification. One such Pi was ~245 calls/hr - nearly all
    # the jwks Edge Function invocations fleet-wide (2026-07-09 log audit).
    # Worst case this adds ~2 min of 401s after an outage before keys land.
    FETCH_RETRY_SECONDS = 120

    def __init__(self, supabase_url: str, anon_key: str, cache_path: Path, ttl: int) -> None:
        self.supabase_url = supabase_url.rstrip("/")
        self.anon_key     = anon_key
        self.cache_path   = cache_path
        self.ttl          = ttl
        self._keys:        Dict[str, Ed25519PublicKey] = {}
        self._fetched_at:  float                       = 0.0
        self._attempt_at:  float                       = 0.0
        self._load_from_disk()

    def _load_from_disk(self) -> None:
        if not self.cache_path.exists():
            return
        try:
            data = json.loads(self.cache_path.read_text())
            self._fetched_at = float(data.get("fetched_at", 0))
            for jwk in data.get("keys", []):
                self._add_jwk(jwk)
        except Exception as exc:
            logger.warning("Failed to load JWKS cache: %s", exc)

    def _add_jwk(self, jwk: dict) -> None:
        if jwk.get("kty") != "OKP" or jwk.get("crv") != "Ed25519":
            return
        kid = jwk.get("kid")
        x   = jwk.get("x")
        if not kid or not x:
            return
        try:
            self._keys[kid] = Ed25519PublicKey.from_public_bytes(_b64url_pad(x))
        except Exception as exc:
            logger.warning("Skipping unparseable JWK kid=%s: %s", kid, exc)

    def fetch_now(self) -> bool:
        """Synchronously fetch /jwks. Returns True iff at least one key landed."""
        self._attempt_at = time.time()
        url = f"{self.supabase_url}/functions/v1/jwks"
        req = urllib.request.Request(url, headers={"apikey": self.anon_key})
        try:
            with urllib.request.urlopen(req, timeout=10) as resp:
                if resp.status != 200:
                    logger.warning("JWKS fetch returned HTTP %d", resp.status)
                    return False
                data = json.loads(resp.read().decode())
        except Exception as exc:
            logger.warning("JWKS fetch failed: %s", exc)
            return False

        prior = self._keys
        self._keys = {}
        for jwk in data.get("keys", []):
            self._add_jwk(jwk)

        if not self._keys:
            # Bad fetch - keep prior cache rather than going zero-key.
            self._keys = prior
            logger.warning("JWKS fetch returned no usable keys; keeping prior cache")
            return False

        self._fetched_at = time.time()
        try:
            self.cache_path.write_text(json.dumps({
                "fetched_at": self._fetched_at,
                "keys":       data.get("keys", []),
            }, indent=2))
        except OSError as exc:
            logger.warning("Could not persist JWKS cache: %s", exc)

        logger.info("JWKS refreshed; %d key(s) cached", len(self._keys))
        return True

    def get_key(self, kid: str) -> Optional[Ed25519PublicKey]:
        now = time.time()
        if (now - self._fetched_at > self.ttl
                and now - self._attempt_at > self.FETCH_RETRY_SECONDS):
            self.fetch_now()
        return self._keys.get(kid)


# ═══════════════════════════════════════════════════════════════════════════════
# AccessTokenVerifier
# ═══════════════════════════════════════════════════════════════════════════════

@dataclass
class TokenClaims:
    sub:        str
    printer_id: str
    aud:        str
    iss:        str
    exp:        int
    iat:        int
    jti:        str


# Placeholder claims returned by _authenticate in LAN-only mode. The status and
# control handlers only call _authenticate for its enforcement side-effect and
# ignore the return, so the field values are never read - they just satisfy the
# type. LAN-only has no owner/token concept.
_LAN_ONLY_CLAIMS = TokenClaims(
    sub="lan-only", printer_id="lan-only", aud=ACCESS_TOKEN_AUDIENCE,
    iss=ACCESS_TOKEN_ISSUER, exp=0, iat=0, jti="lan-only",
)


class AccessTokenVerifier:
    def __init__(self, jwks: JwksCache) -> None:
        self.jwks = jwks

    def verify(
        self,
        token: str,
        expected_printer_id: Optional[str],
    ) -> Optional[TokenClaims]:
        try:
            header = pyjwt.get_unverified_header(token)
        except pyjwt.PyJWTError as exc:
            logger.debug("Bad JWT header: %s", exc)
            return None

        kid = header.get("kid")
        if not kid:
            return None

        key = self.jwks.get_key(kid)
        if key is None:
            logger.debug("No JWKS entry for kid=%s", kid)
            return None

        pem = key.public_bytes(
            encoding=serialization.Encoding.PEM,
            format=serialization.PublicFormat.SubjectPublicKeyInfo,
        )

        try:
            payload = pyjwt.decode(
                token, pem,
                algorithms=["EdDSA"],
                audience=ACCESS_TOKEN_AUDIENCE,
                issuer=ACCESS_TOKEN_ISSUER,
                options={"require": ["exp", "iat", "sub", "aud", "iss"]},
            )
        except pyjwt.PyJWTError as exc:
            logger.debug("JWT verify failed: %s", exc)
            return None

        printer_id = payload.get("printer_id")
        if not printer_id:
            return None
        if expected_printer_id and printer_id != expected_printer_id:
            logger.warning("printer_id mismatch (got %s, owner %s)",
                           printer_id, expected_printer_id)
            return None
        # No owner ("sub") pin here: a validly-signed, printer-scoped token is
        # only ever minted by the cloud to the printer's CURRENT owner, so
        # _authenticate honors a token bearing a new sub (a cloud ownership
        # transfer, e.g. a backup restore) by re-binding, rather than refusing.

        return TokenClaims(
            sub=payload["sub"], printer_id=printer_id,
            aud=payload["aud"], iss=payload["iss"],
            exp=int(payload["exp"]), iat=int(payload["iat"]),
            jti=str(payload.get("jti", "")),
        )


# ═══════════════════════════════════════════════════════════════════════════════
# OwnerState - persisted (printer_id, owner_user_id) after first claim
# ═══════════════════════════════════════════════════════════════════════════════

@dataclass
class OwnerState:
    printer_id:    str
    owner_user_id: str
    paired_at:     str  # ISO8601

    @classmethod
    def load(cls, path: Path) -> Optional["OwnerState"]:
        if not path.exists():
            return None
        try:
            return cls(**json.loads(path.read_text()))
        except Exception as exc:
            logger.warning("Failed to load owner.json: %s", exc)
            return None

    def save(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(asdict(self), indent=2))
        path.chmod(0o600)


# ═══════════════════════════════════════════════════════════════════════════════
# SupabaseClient
# ═══════════════════════════════════════════════════════════════════════════════

def heartbeat_url_for(cfg: dict) -> str:
    """Where heartbeats go (see DEFAULT_HEARTBEAT_URL). An explicit
    config.json "heartbeat_url" wins, "" included; otherwise the Worker only
    for our own hosted backend, never for a self-hosted supabase_url."""
    if "heartbeat_url" in cfg:
        return str(cfg.get("heartbeat_url") or "").strip()
    if str(cfg.get("supabase_url", "")).rstrip("/") == DEFAULT_SUPABASE_URL:
        return DEFAULT_HEARTBEAT_URL
    return ""


def worker_answered(status: int, answer: dict) -> bool:
    """True when a reply through the heartbeat Worker's URL is the Worker's
    own: a success, or one of its JSON errors (they all carry "error").

    Anything else on that URL was answered by Cloudflare's edge instead of
    our code - a 429 once the plan's daily request quota is used up, a 403
    from a firewall rule, a 404 if the Worker or its route is ever removed,
    a 5xx error page - or never arrived (status 0). None of those says
    anything about this printer, so the beat goes to Supabase instead."""
    if status in (200, 204):
        return True
    return status in (400, 401, 404, 410) and "error" in answer


class SupabaseClient:
    """Synchronous HTTP client for our Edge Function endpoints. Synchronous
    because these calls are rare (pairing + heartbeat) and Moonraker plugins
    can mix sync stdlib calls into async handlers cleanly."""

    def __init__(self, url: str, anon_key: str, heartbeat_url: str = "") -> None:
        self.url           = url.rstrip("/")
        self.anon_key      = anon_key
        self.heartbeat_url = (heartbeat_url or "").strip()
        # Fallbacks taken since start (no answer from the Worker). Surfaced in
        # the status macro so a broken Worker shows up without log digging.
        self.heartbeat_fallbacks = 0
        # Clock delta (local − server) in seconds, taken from the most recent
        # response's Date header. Lets a 401 be explained as clock drift - the
        # usual cause of "everything's running but remote never connects" - rather
        # than a bald "signature or replay window failure". None until first seen.
        self._server_skew: Optional[float] = None

    def _post(self, path: str, body: dict, timeout: float = 10.0) -> tuple[int, dict]:
        return self._post_url(f"{self.url}/functions/v1{path}", path, body, timeout)

    def _post_url(self, full_url: str, label: str, body: dict,
                  timeout: float = 10.0) -> tuple[int, dict]:
        data     = json.dumps(body).encode()
        req      = urllib.request.Request(
            full_url, data=data, method="POST",
            headers={"apikey": self.anon_key, "Content-Type": "application/json"},
        )
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                self._note_server_date(resp.headers)
                raw = resp.read().decode() if resp.length != 0 else ""
                return resp.status, (json.loads(raw) if raw else {})
        except urllib.error.HTTPError as exc:
            self._note_server_date(exc.headers)
            try:
                body_dict = json.loads(exc.read().decode())
            except Exception:
                body_dict = {}
            return exc.code, body_dict
        except Exception as exc:
            logger.warning("Supabase request %s failed: %s", label, exc)
            return 0, {"error": str(exc)}

    def _note_server_date(self, headers: Any) -> None:
        """Record clock skew (local − server, seconds) from a response's Date
        header. Cheap and side-channel - every Edge Function response carries one,
        so a later 401 can be attributed to a wrong Pi clock with no extra call."""
        try:
            date_hdr = headers.get("Date") if headers is not None else None
            if not date_hdr:
                return
            server_epoch = parsedate_to_datetime(date_hdr).timestamp()
        except (TypeError, ValueError, AttributeError):
            return
        self._server_skew = time.time() - server_epoch

    def clock_skew_seconds(self) -> Optional[float]:
        """Most recent (local − server) clock delta in seconds, or None if no
        response has carried a parseable Date header yet."""
        return self._server_skew

    def enroll_prepare(
        self,
        pi_public_key_b64: str,
        token_hash_b64: str,
        timestamp: int,
        signature_b64: str,
    ) -> tuple[int, dict]:
        """Register the hash of a fresh pairing code for this Pi. Pi-signed
        (0.6.33) and verified server-side against pi_public_key exactly like
        the heartbeat, so a pairing for this key can only be opened here."""
        return self._post("/enroll-prepare", {
            "pi_public_key": pi_public_key_b64,
            "token_hash":    token_hash_b64,
            "timestamp":     timestamp,
            "signature":     signature_b64,
        })

    def heartbeat(
        self,
        pi_public_key_b64: str,
        tunnel_url: str,
        timestamp: int,
        signature_b64: str,
    ) -> tuple[int, dict]:
        body = {
            "pi_public_key": pi_public_key_b64,
            "tunnel_url":    tunnel_url,
            "timestamp":     timestamp,
            "signature":     signature_b64,
        }
        if self.heartbeat_url:
            status, answer = self._post_url(
                self.heartbeat_url, "heartbeat (worker)", body)
            # The Worker's own answers are authoritative (the same ones the
            # Edge Function gives). Everything else falls back, with the
            # SAME signed payload: the timestamp is still inside the 60 s
            # replay window seconds later.
            if worker_answered(status, answer):
                return status, answer
            self.heartbeat_fallbacks += 1
            logger.warning(
                "Heartbeat Worker answered %s - falling back to Supabase", status)
        return self._post("/printer-heartbeat", body)

    def send_push(
        self,
        pi_public_key_b64: str,
        event: str,
        detail: str,
        timestamp: int,
        signature_b64: str,
    ) -> tuple[int, dict]:
        """Tell the cloud a print changed state so it can push a notification
        to the owner's phone(s). Pi-signed, verified server-side against
        pi_public_key exactly like the heartbeat. Fires only on real events
        (start / finish / fail), so it's a trickle, not a poll."""
        return self._post("/send-push", {
            "pi_public_key": pi_public_key_b64,
            "event":         event,
            "detail":        detail,
            "timestamp":     timestamp,
            "signature":     signature_b64,
        })

    def release_pi_signed(
        self,
        pi_public_key_b64: str,
        timestamp: int,
        signature_b64: str,
    ) -> tuple[int, dict]:
        """Force-release the printer row in Supabase using a Pi-signed
        request. Server verifies the signature against pi_public_key and
        deletes the row regardless of owner. Used by MOONGATE_RESET_OWNER
        so a wiped-app user can re-pair from a fresh anon UID."""
        return self._post("/release-printer", {
            "pi_public_key": pi_public_key_b64,
            "timestamp":     timestamp,
            "signature":     signature_b64,
        })


# ═══════════════════════════════════════════════════════════════════════════════
# Tunnel watchdog (v0.6.23)
# ═══════════════════════════════════════════════════════════════════════════════
# The one hole in the self-healing story used to be the tunnel itself:
# heartbeats retry forever and cloudflared reconnects after network loss, but a
# cloudflared whose connection is gone for good (a stale path after an ISP
# flap, a router that silently dropped the long-lived link) just sits there -
# the tile reads offline remotely while everything on the Pi looks healthy,
# and the only fix was a human restarting something. Field case 2026-08-08:
# one printer of a four-printer household unreachable remotely for exactly
# this reason while its heartbeats kept landing.
#
# The cure is a self-probe through the front door: right after a heartbeat
# SUCCEEDS (which proves DNS + outbound internet at that moment), fetch our
# own public tunnel URL with a deliberately-bogus token and expect the
# authproxy's 401. That one request exercises the whole remote path:
# Cloudflare edge -> tunnel -> cloudflared -> authproxy. Enough consecutive
# failures while the internet is provably fine means the tunnel side is
# wedged, and restarting moongate-tunnel mints a fresh URL that the very next
# heartbeat reports - the app follows within a poll, nobody has to know.
#
# Deliberate non-goals:
#  - No probe without a fresh heartbeat success. A WAN outage fails both
#    paths, and restarting the tunnel then only churns - or kills a link that
#    was about to survive. In the field case above, a sibling printer's tunnel
#    outlived the router flap precisely because nothing touched it.
#  - Only transport-level failures and Cloudflare's own tunnel-down answer
#    (HTTP 530 / error 1033) count as strikes. Any DELIVERED response - the
#    expected 401 gate, even a 502 - proves the tunnel path works; what is
#    behind it is not a problem a tunnel restart can fix.
#  - A heal budget with a loud stand-down: a tunnel that stays dead through
#    fresh URLs has a problem that deserves a human, not an infinite URL
#    rotation.
# Probes cost nothing cloud-side (the bogus token dies inside the authproxy,
# logged there at debug level) and run at most once per PROBE_GAP_SECONDS
# even during the heartbeat's fast cadences.

_WATCHDOG_PROBE_PATH = "/server/moongate/status?mg_token=mg-watchdog-probe"


def _probe_tunnel(
    tunnel_url: str, timeout: float = 6.0,
) -> tuple[Optional[int], Optional[str]]:
    """GET our own public tunnel URL. Returns (http_status, None) when any
    HTTP answer came back, (None, error_string) when the transport failed."""
    req = urllib.request.Request(
        tunnel_url.rstrip("/") + _WATCHDOG_PROBE_PATH,
        headers={"User-Agent": f"moongate-watchdog/{MOONGATE_PLUGIN_VERSION}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            return resp.status, None
    except urllib.error.HTTPError as exc:
        return exc.code, None
    except Exception as exc:
        return None, str(exc) or exc.__class__.__name__


def classify_probe(status: Optional[int], error: Optional[str]) -> str:
    """'dead' only when nothing came back at all (transport failure) or
    Cloudflare itself said the tunnel is down (530, error 1033). Any other
    answer was DELIVERED through the tunnel - the only question the watchdog
    asks. The healthy answer is specifically the authproxy's 401, but a 502
    (authproxy down) still proves the tunnel works, and restarting the tunnel
    for it would thrash without fixing anything."""
    if error is not None or status == 530:
        return "dead"
    return "alive"


class TunnelWatchdog:
    """Pure decision state for the tunnel self-heal - no I/O, unit-tested in
    tests/test_tunnel_watchdog.py. The HeartbeatLoop feeds it probe verdicts;
    it answers with the action to take."""

    PROBE_GAP_SECONDS     = 240       # at most one probe per steady heartbeat
    STRIKES_TO_HEAL       = 3         # ~15 min of confirmed tunnel-dead
    HEAL_BUDGET           = 3         # restarts allowed per rolling window -
    BUDGET_WINDOW_SECONDS = 6 * 3600  # beyond that, stand down until it heals

    def __init__(self) -> None:
        self._strikes:    int             = 0
        self._last_probe: float           = 0.0
        self._heal_times: list[float]     = []
        self._throttled:  bool            = False
        self.heal_count:  int             = 0
        self.last_heal:   Optional[int]   = None

    def should_probe(self, now: float) -> bool:
        return (now - self._last_probe) >= self.PROBE_GAP_SECONDS

    def note_probe(self, verdict: str, now: float) -> Optional[str]:
        """Feed one probe verdict ('alive' / 'dead'). Returns "heal" (restart
        the tunnel now), "throttle" (budget exhausted - returned once, on the
        transition, for a single loud log line), or None."""
        self._last_probe = now
        if verdict != "dead":
            self._strikes   = 0
            self._throttled = False
            return None
        self._strikes += 1
        if self._strikes < self.STRIKES_TO_HEAL:
            return None
        self._strikes = 0
        cutoff = now - self.BUDGET_WINDOW_SECONDS
        self._heal_times = [t for t in self._heal_times if t > cutoff]
        if len(self._heal_times) >= self.HEAL_BUDGET:
            first = not self._throttled
            self._throttled = True
            return "throttle" if first else None
        self._throttled = False
        self._heal_times.append(now)
        self.heal_count += 1
        self.last_heal   = int(now)
        return "heal"

    def snapshot(self) -> dict:
        """Tiny (three keys) - rides every /status answer so support can read
        the heal history from the app's diagnostics without SSH."""
        return {
            "heals":     self.heal_count,
            "last_heal": self.last_heal,
            "state":     "throttled" if self._throttled else "ok",
        }


# ── MOONGATE_STATUS wording (v0.6.23) ─────────────────────────────────────────
# The console macro answers the two questions support always asks first: can
# this printer talk to the cloud database, and does its public tunnel actually
# answer? Both checks are LIVE (a real signed heartbeat; the watchdog's own
# probe) - these two pure functions turn the raw results into console wording,
# so the whole diagnosis matrix is unit-testable without a network. Plain
# text; the macro handler adds the M118 prefixes.

def describe_db_check(
    status: int, body: dict, skew: Optional[float], paired: bool,
) -> list[str]:
    if status in (200, 204):
        line = "Cloud database: OK - heartbeat accepted"
        if skew is not None:
            line += f" (clock offset {skew:+.0f}s)"
        return [line]
    if status == 404:
        if paired:
            return [
                "Cloud database: reachable - but this printer's",
                "registration is GONE (removed in the app?).",
                "Run MOONGATE_PAIR to re-pair.",
            ]
        return [
            "Cloud database: reachable - printer not registered",
            "yet. Run MOONGATE_PAIR to pair.",
        ]
    if status == 410:
        return [
            "Cloud database: reachable - the owner released",
            "this printer. Run MOONGATE_PAIR to pair again.",
        ]
    if status == 401:
        if skew is not None and abs(skew) > 60:
            return [
                f"Cloud database: REFUSED - Pi clock is ~{skew:+.0f}s",
                "vs server time (limit 60s). Remote access fails",
                "until the clock syncs: timedatectl, or htpdate",
                "if your network blocks NTP.",
            ]
        return ["Cloud database: REFUSED - signature rejected."]
    if status == 0:
        err = body.get("error", "network error")
        return [f"Cloud database: UNREACHABLE - {err}"]
    return [
        f"Cloud database: HTTP {status} - a platform blip?",
        "Try MOONGATE_STATUS again in a minute.",
    ]


# The full-blackout easter egg (2026-08-08): when neither the cloud nor the
# tunnel answers, the report closes with the words of the community member
# whose router outage inspired MOONGATE_STATUS.
COOKED_LINE = '"Yeah, it\'s cooked mate" - Schlonky'


def describe_tunnel_check(
    tunnel_url: Optional[str],
    status: Optional[int],
    error: Optional[str],
    watchdog: Optional[dict],
    now: float,
) -> list[str]:
    if not tunnel_url:
        return [
            "Tunnel: NOT RUNNING - no URL published.",
            "Check: sudo systemctl status moongate-tunnel",
        ]
    if classify_probe(status, error) == "dead":
        why   = error if error is not None else f"HTTP {status}"
        lines = [
            "Tunnel: BROKEN - published but unreachable",
            f"from the internet ({why}).",
        ]
        if watchdog is None:
            lines.append("Tunnel watchdog is OFF (config).")
        elif watchdog.get("state") == "throttled":
            lines += [
                "Watchdog STOOD DOWN (restarts didn't fix it).",
                "Check: sudo journalctl -u moongate-tunnel -n 50",
            ]
        else:
            lines.append("The watchdog restarts it within ~15 min.")
    elif status == 401:
        lines = [
            "Tunnel: ACTIVE - answers correctly from the",
            f"internet: {tunnel_url}",
        ]
    elif status == 502:
        lines = [
            "Tunnel: delivers, but the auth layer is DOWN",
            "(HTTP 502). Check:",
            "sudo journalctl -u moongate-authproxy -n 50",
        ]
    else:
        lines = [f"Tunnel: delivers, unexpected answer HTTP {status}."]
    if watchdog and watchdog.get("heals"):
        last = watchdog.get("last_heal")
        if last:
            mins = max(0, int((now - last) // 60))
            lines.append(
                f"Watchdog: {watchdog['heals']} self-heal(s), "
                f"last {mins} min ago.")
        else:
            lines.append(f"Watchdog: {watchdog['heals']} self-heal(s).")
    return lines


# ═══════════════════════════════════════════════════════════════════════════════
# HeartbeatLoop
# ═══════════════════════════════════════════════════════════════════════════════

class HeartbeatLoop:
    """Periodically reports the current tunnel URL to Supabase. Signed with
    the Pi's Ed25519 device key. The server matches the public key to find
    the printer row and updates tunnel_url_enc + last_seen."""

    def __init__(
        self,
        device: DeviceKey,
        sb: SupabaseClient,
        interval: int,
        on_unpaired_cb=None,
        on_dormant_cb=None,
        pending_pair_cb=None,
        watchdog=None,
        restart_tunnel_cb=None,
    ) -> None:
        self.device      = device
        self.sb          = sb
        self.interval    = interval
        self.on_unpaired = on_unpaired_cb
        self.on_dormant  = on_dormant_cb
        # Tunnel watchdog (v0.6.23): fed a probe verdict after each heartbeat
        # SUCCESS; restart_tunnel_cb fires when it decides the tunnel needs a
        # fresh start. Both None when disabled (config) or impossible (LAN-only).
        self.watchdog       = watchdog
        self.restart_tunnel = restart_tunnel_cb
        # Answers "is a pairing session open right now?" (an un-redeemed,
        # un-expired GATE code). Consulted by the 404/410 handlers: while a
        # user is mid-pair the row's absence is EXPECTED (reset-owner released
        # it; the replacement only appears when the code is redeemed), so it
        # must not put the loop to sleep - that stranded a re-pair with no
        # heartbeat for up to 6 h (Lucas, 2026-07-28).
        self.pending_pair = pending_pair_cb
        self._task: Optional[asyncio.Task] = None
        self._last_url_reported: Optional[str] = None
        # Orphan dormancy (v0.6.15). A Pi whose cloud row is gone for good
        # used to heartbeat forever - ~8.6k Edge Function calls/month each at
        # the steady cadence, and one pre-0.6.10 spinner ≈ the whole free
        # quota (2026-06-24 and 2026-07-13 log audits). Once the server has
        # answered "no such printer" for a full day with no pairing activity,
        # or has said outright that the owner released this printer (410),
        # the loop drops to a 6-hourly pulse. Any poke (MOONGATE_PAIR, an
        # owner bind) or an accepted heartbeat wakes it instantly, so every
        # recovery path is untouched. In-memory only: a Moonraker restart
        # buys one more day of steady-cadence probing before re-dorming,
        # which is self-limiting and makes a stuck-dormant state impossible.
        self._dormant:         bool            = False
        self._notfound_streak: int             = 0
        self._notfound_since:  Optional[float] = None
        # Wall-clock deadline until which we hold the fast bootstrap cadence
        # after a pairing poke, so a transient send failure (e.g. flaky WiFi)
        # doesn't drop us to the 5-minute interval mid-pair. 0 = not active.
        self._fast_deadline: float = 0.0
        # Created in _run() so it binds to the running loop. None until
        # the loop has started; request_immediate_send() is a no-op in
        # that window.
        self._poke_event: Optional[asyncio.Event] = None

    def start(self) -> None:
        if self._task is None or self._task.done():
            try:
                loop = asyncio.get_event_loop()
            except RuntimeError:
                logger.warning("No running event loop; heartbeat will be deferred")
                return
            self._task = loop.create_task(self._run())

    # Quick-retry cadence used after Pi boot while cloudflared hasn't
    # published a URL yet (or while the cloud row hasn't been created).
    # ~20-25 s of cloudflared startup × 300 s heartbeat interval = up to
    # 5 minutes of "Starting up..." tile state for a user who pairs
    # right after a Pi reboot. With this we catch the URL within a few
    # seconds of cloudflared publishing it.
    _BOOTSTRAP_INTERVAL = 5

    # Upper bound on any fast-cadence window (bootstrap, post-poke, post-404).
    # Inside a window we keep the 5 s bootstrap cadence until a report succeeds,
    # but never longer than this, so a genuinely offline or orphaned Pi falls
    # back to the steady interval instead of retrying forever. It is also what
    # stops a one-off "No route to host" during pairing from costing a full
    # 5-minute heartbeat cycle (flaky-WiFi boards like the CB1).
    _FAST_WINDOW_SECONDS = 180

    # Dormancy trigger: this many CONSECUTIVE confirmed "not_found" answers
    # spanning at least _DORMANT_AFTER_SECONDS, with no pairing activity in
    # between. The count floor keeps a handful of stray 404s from qualifying;
    # the time floor keeps a legitimate "reset tonight, re-pair tomorrow" gap
    # from qualifying (waiting costs ~288 calls per orphan event - nothing
    # next to the ~8.6k/month an orphan burns forever). Only bodies carrying
    # the server's own {"error": "not_found"} marker count, so a proxy/CDN
    # 404 during an outage can never dorm the fleet.
    _DORMANT_MIN_STREAK    = 12
    _DORMANT_AFTER_SECONDS = 24 * 3600

    # Dormant pulse cadence. ~4 calls/day (vs ~288) keeps "the row came back"
    # recovery alive without the cost - and means dormant never equals dead.
    _DORMANT_INTERVAL = 6 * 3600

    async def _run(self) -> None:
        # First heartbeat after a brief delay so cloudflared has time to come up
        await asyncio.sleep(5)
        self._poke_event = asyncio.Event()
        # Arm the bootstrap fast window so we catch cloudflared's URL within a
        # few seconds of it publishing. Bounded by _FAST_WINDOW_SECONDS so a Pi
        # that never lands a cloud row (e.g. orphaned by reset-owner) does not
        # poll /printer-heartbeat every 5 s forever.
        self._fast_deadline = time.time() + self._FAST_WINDOW_SECONDS
        while True:
            try:
                self._send_one()
            except Exception as exc:
                logger.warning("Heartbeat iteration crashed: %s", exc)
            # Until we've successfully reported a URL once, poll fast
            # so the cloud picks up the tunnel within seconds of
            # cloudflared coming online. After the first successful
            # heartbeat, drop to the configured cadence.
            # Fast cadence only inside a bounded window: the bootstrap window
            # (armed above), the post-poke window (request_immediate_send), or
            # the post-404 re-pair window. Each is capped by _FAST_WINDOW_SECONDS
            # so a Pi that never lands a cloud row falls back to the steady
            # interval instead of polling every 5 s forever. A dormant orphan
            # sits below even the steady interval, on the 6-hourly pulse.
            fast = time.time() < self._fast_deadline
            if self._dormant:
                effective_interval = self._DORMANT_INTERVAL
            elif fast:
                effective_interval = self._BOOTSTRAP_INTERVAL
            else:
                effective_interval = self.interval
            # Wait for either the scheduled interval OR a poke from
            # MOONGATE_PAIR. Poke wakes the loop early so the cloud sees
            # the current tunnel URL before the user's app calls
            # /printer-access, instead of the user waiting up to
            # `interval` seconds in "Starting up..." tile state.
            try:
                await asyncio.wait_for(self._poke_event.wait(), timeout=effective_interval)
                self._poke_event.clear()
                logger.debug("Heartbeat poked - sending early")
            except asyncio.TimeoutError:
                pass  # Normal interval elapsed
            except asyncio.CancelledError:
                return

    def request_immediate_send(self) -> None:
        """Wake the heartbeat loop to send NOW, and hold the fast bootstrap
        cadence until the report succeeds (bounded by [_FAST_WINDOW_SECONDS]).

        This is what makes re-pairing resilient to a transient network blip: a
        single failed heartbeat (e.g. 'No route to host' on flaky WiFi) used to
        drop the loop back to the 5-minute interval, so the freshly-created cloud
        row didn't get its tunnel URL for minutes - a long "Starting up…" wait.
        Now we keep retrying every few seconds until the cloud accepts it.

        Idempotent; the poke itself is a no-op until the loop has started (the
        first 5 s post-boot), but the fast window is still armed.

        A poke is also what wakes a dormant orphan: every pairing path runs
        through here (MOONGATE_PAIR and the owner bind in _authenticate), so
        dormancy ends the instant a user starts pairing - no special recovery
        step to know about."""
        self._fast_deadline = time.time() + self._FAST_WINDOW_SECONDS
        self._clear_orphan_state("pairing activity")
        if self._poke_event is not None:
            self._poke_event.set()

    def _send_one(self) -> None:
        tunnel = _get_tunnel_url()
        if not tunnel:
            logger.debug("Heartbeat skipped - tunnel URL not yet available")
            return

        ts        = int(time.time())
        pk_b64    = self.device.public_key_b64
        canonical = f"moongate-heartbeat\n{pk_b64}\n{tunnel}\n{ts}".encode()
        sig_b64   = self.device.sign_b64(canonical)

        status, body = self.sb.heartbeat(pk_b64, tunnel, ts, sig_b64)
        if status in (200, 204):
            # Got through - drop out of the post-poke fast window and resume the
            # steady cadence.
            self._fast_deadline = 0.0
            self._clear_orphan_state("heartbeat accepted")
            if tunnel != self._last_url_reported:
                logger.info("Heartbeat: reported tunnel URL %s", tunnel)
                self._last_url_reported = tunnel
            # A landed heartbeat is the watchdog's anchor: the internet works
            # RIGHT NOW, so a failing tunnel probe indicts the tunnel alone.
            self._check_tunnel_health(tunnel)
            return
        if status == 404:
            logger.warning("Heartbeat 404 - printer record gone server-side")
            # The cloud row we knew is gone, typically because a re-pair or
            # reset-owner created a NEW row. On the FIRST 404 after we were
            # healthy, hold the fast bootstrap cadence for a bounded window so we
            # report our tunnel URL into that new row within ~5 s, instead of
            # waiting up to a full heartbeat interval (5 min). Without this,
            # re-pairing on a network that blocks mDNS left the tile
            # "Starting up…" for minutes while the app waited.
            #
            # Crucially we only arm on that first 404 (while _last_url_reported
            # is still set). Repeated 404s mean the Pi is genuinely orphaned and
            # no new row is coming, so we must NOT keep re-arming or it would
            # spin at 5 s forever (~720 calls/hour). Left alone the window lapses
            # and the loop falls back to the steady cadence (~12 calls/hour).
            #
            # Exception: an OPEN pairing session keeps re-arming. The row
            # appears the instant the user redeems the GATE code, and the fast
            # cadence is what turns that into a live tile within ~5 s. Bounded
            # by the code's TTL (the callback answers False once it expires),
            # so the worst case is one TTL of fast polling per MOONGATE_PAIR.
            if self._pair_in_flight() or self._last_url_reported is not None:
                self._fast_deadline = time.time() + self._FAST_WINDOW_SECONDS
            self._last_url_reported = None
            if self.on_unpaired:
                try:
                    self.on_unpaired()
                except Exception as exc:
                    logger.warning("on_unpaired callback failed: %s", exc)
            # Count only the server's own answer towards dormancy - a generic
            # gateway/CDN 404 (no marker body) stays a transient.
            if body.get("error") == "not_found":
                self._note_confirmed_notfound()
            return
        if status == 410:
            # Explicit, server-verified answer: the owner deliberately released
            # this printer (its tombstone row is still on the server). No
            # guessing needed - stop the cloud chatter right away. MOONGATE_PAIR
            # wakes us and pairs again as if nothing happened.
            logger.warning("Heartbeat 410 - the owner released this printer")
            self._last_url_reported = None
            if self.on_unpaired:
                try:
                    self.on_unpaired()
                except Exception as exc:
                    logger.warning("on_unpaired callback failed: %s", exc)
            if body.get("error") == "printer_released":
                if self._pair_in_flight():
                    # The reset-owner → re-pair race (0.6.15 regression): the
                    # poke MOONGATE_PAIR sends lands here BEFORE the user has
                    # redeemed the new GATE code, so the only row is the
                    # tombstone. Dorming now would leave the freshly-claimed
                    # row with no tunnel URL for up to 6 h ("app can't
                    # connect"). Stay awake on the fast cadence instead; once
                    # the code is redeemed the next beat lands 200, and once
                    # it expires un-redeemed the next 410 dorms as designed.
                    logger.info(
                        "Heartbeat 410 during an open pairing session - "
                        "staying awake until the code is redeemed or expires")
                    self._fast_deadline = time.time() + self._FAST_WINDOW_SECONDS
                else:
                    self._enter_dormant("released by its owner")
            return
        if status == 401:
            skew = self.sb.clock_skew_seconds()
            if skew is not None and abs(skew) > 60:
                logger.warning(
                    "Heartbeat 401: Pi clock is ~%+ds vs server time (limit ±60s) - "
                    "remote access will keep failing until the clock is synced. A Pi "
                    "has no battery clock; if NTP is blocked, sync over HTTPS (htpdate). "
                    "Check with: timedatectl",
                    int(skew),
                )
            else:
                logger.warning("Heartbeat 401 - signature or replay window failure")
            return
        logger.warning("Heartbeat HTTP %s: %s", status, body)

    # ── Tunnel watchdog (v0.6.23) ────────────────────────────────────────────

    def _check_tunnel_health(self, tunnel: str) -> None:
        """Runs only right after a heartbeat SUCCESS (the internet anchor -
        see the TunnelWatchdog block comment). Sync like the heartbeat itself:
        a healthy tunnel answers in well under a second; a dead one costs the
        probe timeout a handful of times per heal, the same class of stall as
        the heartbeat's own timeout on a bad network."""
        wd = self.watchdog
        if wd is None:
            return
        now = time.time()
        if not wd.should_probe(now):
            return
        status, error = _probe_tunnel(tunnel)
        verdict = classify_probe(status, error)
        action  = wd.note_probe(verdict, now)
        if verdict == "dead":
            logger.warning(
                "Tunnel self-probe failed (%s) while heartbeats succeed - the "
                "tunnel is unreachable from the internet",
                error if error is not None else f"HTTP {status}")
        if action == "heal" and self.restart_tunnel is not None:
            logger.warning(
                "Tunnel watchdog: restarting moongate-tunnel for a fresh URL "
                "(heal #%d)", wd.heal_count)
            try:
                self.restart_tunnel()
            except Exception as exc:
                logger.warning(
                    "Tunnel watchdog: restart request failed: %s", exc)
        elif action == "throttle":
            logger.error(
                "Tunnel watchdog: %d restarts inside %d h did not produce a "
                "working tunnel - standing down until it answers again. The "
                "tunnel has a problem a restart does not fix (check: sudo "
                "journalctl -u moongate-tunnel -n 50).",
                wd.HEAL_BUDGET, wd.BUDGET_WINDOW_SECONDS // 3600)

    # ── Orphan dormancy (v0.6.15) ────────────────────────────────────────────

    @property
    def dormant(self) -> bool:
        return self._dormant

    def _pair_in_flight(self) -> bool:
        """True while an un-redeemed, un-expired GATE code is outstanding."""
        try:
            return bool(self.pending_pair and self.pending_pair())
        except Exception as exc:
            logger.warning("pending_pair callback failed: %s", exc)
            return False

    def _note_confirmed_notfound(self) -> None:
        """Advance the orphan evidence: one more confirmed "no such printer"
        answer. Network errors and 401s neither count nor reset - only an
        accepted heartbeat or pairing activity clears the streak."""
        now = time.time()
        if self._notfound_since is None:
            self._notfound_since = now
        self._notfound_streak += 1
        if (not self._dormant
                and self._notfound_streak >= self._DORMANT_MIN_STREAK
                and now - self._notfound_since >= self._DORMANT_AFTER_SECONDS
                and now >= self._fast_deadline):
            self._enter_dormant("unknown to the cloud for a day")

    def _clear_orphan_state(self, reason: str) -> None:
        self._notfound_streak = 0
        self._notfound_since  = None
        if self._dormant:
            self._dormant = False
            logger.info("Heartbeat waking from dormant (%s)", reason)

    def _enter_dormant(self, why: str) -> None:
        if self._dormant:
            return
        self._dormant = True
        logger.warning(
            "Heartbeat going dormant (this printer was %s): dropping to one "
            "pulse every %d h. Run MOONGATE_PAIR to pair again at any time.",
            why, self._DORMANT_INTERVAL // 3600)
        if self.on_dormant:
            try:
                self.on_dormant(why)
            except Exception as exc:
                logger.warning("on_dormant callback failed: %s", exc)


# ═══════════════════════════════════════════════════════════════════════════════
# PrintEventWatcher - local print-state watch → push notifications
# ═══════════════════════════════════════════════════════════════════════════════

# ── Notification text helpers (v0.6.25) ─────────────────────────────────────
#
# Pure so the stdlib tests can pin them; both feed the send-push "detail"
# field, whose server cap is 200 chars.

def _error_detail(state_message: Any) -> str:
    """Reduce Klipper's multi-line shutdown message to its useful first line.
    The boilerplate tail ("Once the underlying issue is corrected...") never
    says anything the first line doesn't, and a push body wants one line."""
    for line in str(state_message or "").splitlines():
        line = re.sub(r"[\x00-\x1f\x7f]", " ", line).strip()
        if line:
            return line[:180]
    return ""


def _notify_text(raw: Any) -> str:
    """Sanitise a MOONGATE_NOTIFY message: control chars become spaces,
    whitespace collapses, and the result is capped at the server's detail
    limit. Returns "" when nothing displayable is left."""
    text = re.sub(r"[\x00-\x1f\x7f]", " ", str(raw or ""))
    text = re.sub(r"\s+", " ", text).strip()
    return text[:200]


def _next_notify(prev: Optional[dict], text: str, ts: int) -> dict:
    """Build the /status `last_notify` record for one accepted MOONGATE_NOTIFY
    message (v0.6.26 - the Android pickup). `seq` climbs by one per message
    within this plugin process; the app alerts on a seq INCREASE while it is
    watching and re-baselines silently on first sight or a reset (a Moonraker
    restart starts the count again), so nothing ever replays."""
    seq = int(prev["seq"]) + 1 if prev else 1
    return {"seq": seq, "ts": ts, "text": text}


# ── Temperature watches (v0.6.27) ─────────────────────────────────────────────
#
# A watch is "wait for these temperatures, in whichever direction each one
# needs, optionally hold them for a soak time, then say so ONCE" - the same
# rules the app's own Android heat-soak alert used (models/heat_alerts.dart),
# moved onto the printer so the phone can be asleep and an iPhone gets it too.
# Two ways to arm one: the MOONGATE_TEMP_NOTIFY macro from any gcode, and the
# app through /server/moongate/temp-watch (the Start-print dialog's "preheat
# and soak first" / "tell me when it's cool enough to remove"). Fired watches
# go out through the MOONGATE_NOTIFY path (push for iPhones, `last_notify` in
# /status for Android). Watches are plain dicts so they persist as JSON:
#
#   id          "macro" | "app-soak" | "app-cool" (a new arm replaces its id)
#   wait        {role: goal °C}  roles: extruder, extruderN, bed, chamber
#   dirs        {role: "up" | "down"} decided from the reading when armed
#   soak        minutes every temperature must hold after being reached
#   msg         text to send; {bed} {chamber} {extruder} {mins} {temps}
#               {file} are filled in; "" = a default line
#   then_start  gcodes-relative file to start when the watch fires (idle only)
#   after_print judging waits until a print has run AND ended (cool-down)
#   armed_ts / active_ts / reached_ts   epoch seconds; seen_print bool

TEMP_WATCH_MARGIN_C = 3.0        # warming: "at temperature" within this of the goal
TEMP_WATCH_GRACE_S  = 90         # a zero target this soon after arming = SET not landed yet
TEMP_WATCH_STALE_S  = 6 * 3600   # a watch that never gets there is dropped silently
TEMP_WATCH_LATE_S   = 3600       # a soak deadline noticed this late is dropped, not fired
TEMP_WATCH_POLL_S   = 20
TEMP_WATCH_MAX_SOAK = 600        # minutes (10 h) - a stray digit can't arm a day-long soak
TEMP_WATCH_IDS      = ("macro", "app-soak", "app-cool")

# The macro install.sh writes into moongate.cfg - kept HERE as the single
# source of truth so the plugin can add it to an existing moongate.cfg on a
# one-tap update (the installer only ever ran once on most printers), and a
# test asserts install.sh carries the same text.
STATUS_MACRO_CFG = """[gcode_macro MOONGATE_STATUS]
description: Report Moongate cloud + tunnel health in the console
gcode:
    {action_call_remote_method("moongate_status")}
"""

NOTIFY_MACRO_CFG = """[gcode_macro MOONGATE_NOTIFY]
description: Push a custom Moongate notification to your phone (MSG="text")
gcode:
    {action_call_remote_method("moongate_notify", message=params.MSG|default("")|string)}
"""

TEMP_NOTIFY_MACRO_CFG = """[gcode_macro MOONGATE_TEMP_NOTIFY]
description: Alert your phone once temperatures are reached or cooled (BED= EXTRUDER= CHAMBER= SOAK=min MSG="text" CANCEL=1)
gcode:
    {action_call_remote_method("moongate_temp_notify", bed=params.BED|default("")|string, extruder=params.EXTRUDER|default("")|string, chamber=params.CHAMBER|default("")|string, soak=params.SOAK|default("")|string, msg=params.MSG|default("")|string, cancel=params.CANCEL|default("")|string)}
"""


def _temp_role_rank(role: str) -> int:
    """Hotends by tool number, then the bed, then the chamber."""
    if role == "extruder":
        return 0
    if role.startswith("extruder") and role[8:].isdigit():
        return int(role[8:])
    if role == "bed":
        return 1 << 20
    if role == "chamber":
        return 1 << 21
    return 1 << 22


def _temp_role_ok(role: str) -> bool:
    return role in ("extruder", "bed", "chamber") or (
        role.startswith("extruder") and role[8:].isdigit())


def _temp_label(role: str) -> str:
    if role == "extruder":
        return "Hotend"
    if role.startswith("extruder"):
        return "T" + role[8:]
    return "Bed" if role == "bed" else "Chamber"


# v0.6.30: the chamber sensor. Every Klipper object that reports a
# temperature the app could show as "Chamber" - the same four prefixes the
# app's own picker lists.
TEMP_OBJECT_PREFIXES = (
    "temperature_sensor ",
    "heater_generic ",
    "temperature_fan ",
    "temperature_combined ",
)


def temperature_objects(objects: list) -> list:
    """The temperature-reporting objects in a printer/objects/list answer,
    in the printer's own order."""
    return [o for o in objects
            if isinstance(o, str) and o.startswith(TEMP_OBJECT_PREFIXES)]


def pick_chamber_key(objects: list) -> Optional[str]:
    """The default chamber sensor when the app has not chosen one: the object
    named exactly "chamber" (any case) wins, else the first temperature object
    whose name contains "chamber", else None. Before 0.6.30 the plugin took
    the first "chamber" match in config order, which on a rig with Chamber,
    Chamber_Low, Chamber_Mid and Chamber_Toolhead could show the toolhead
    sensor over the tunnel while the app's own rule showed Chamber on LAN."""
    partial: Optional[str] = None
    for obj in temperature_objects(objects):
        name = obj.split(" ", 1)[1].lower() if " " in obj else ""
        if "chamber" not in name:
            continue
        if name == "chamber":
            return obj
        if partial is None:
            partial = obj
    return partial


def temp_watch_readings(status: dict, chamber_key: Optional[str]) -> dict:
    """{role: (temperature, target)} from a printer/objects/query status
    block. The bed is heater_bed, T0 is Klipper's bare `extruder`, extra
    hotends keep their extruderN name, the chamber is whichever object the
    discovery found (a passive sensor reports target 0)."""
    out: dict = {}
    if not isinstance(status, dict):
        return out
    for name, obj in status.items():
        if not isinstance(obj, dict) or "temperature" not in obj:
            continue
        if name == "heater_bed":
            role = "bed"
        elif chamber_key and name == chamber_key:
            role = "chamber"
        elif name == "extruder" or (name.startswith("extruder") and name[8:].isdigit()):
            role = name
        else:
            continue
        try:
            out[role] = (float(obj.get("temperature") or 0.0),
                         float(obj.get("target") or 0.0))
        except (TypeError, ValueError):
            continue
    return out


def temp_watch_new(wid: str, wait: dict, readings: dict, *, soak: int = 0,
                   msg: str = "", then_start: str = "", after_print: bool = False,
                   force_dir: Optional[str] = None, now: Optional[float] = None) -> dict:
    """Build a watch. Each temperature's direction comes from the reading at
    this moment: above the goal now means wait for it to COOL to it, else wait
    for it to WARM to it (force_dir overrides, for the app's cool-down watch
    whose goals are computed from readings that are still cold)."""
    now  = time.time() if now is None else now
    wait = {r: float(g) for r, g in wait.items() if _temp_role_ok(r) and float(g) > 0}
    dirs = {}
    for role, goal in wait.items():
        if force_dir in ("up", "down"):
            dirs[role] = force_dir
            continue
        cur = readings.get(role)
        dirs[role] = "down" if cur is not None and cur[0] > goal else "up"
    soak = max(0, min(int(soak or 0), TEMP_WATCH_MAX_SOAK))
    return {
        "id":          wid,
        "wait":        wait,
        "dirs":        dirs,
        "soak":        soak,
        "msg":         _notify_text(msg),
        "then_start":  str(then_start or "")[:512],
        "after_print": bool(after_print),
        "armed_ts":    int(now),
        "active_ts":   0 if after_print else int(now),
        "reached_ts":  0,
        "seen_print":  False,
    }


def judge_temp_watch(w: dict, readings: dict, print_state: Optional[str],
                     now: float, margin: float = TEMP_WATCH_MARGIN_C) -> str:
    """One poll's verdict for a watch: "wait", "fire" or "cancel". Mutates
    the watch (seen_print / active_ts / reached_ts) so the caller persists it.

    Warming heaters are judged against their LIVE target when the printer
    reports one (a PRINT_START retarget moves the goal, like the app), a
    target of 0 after the grace window means the preheat was abandoned
    (cancel), a passive chamber is judged against the typed value. Cooling
    goals are plain "at or below". A soak clock starts the first poll where
    everything is reached and a sag does not reset it; the deadline noticed
    more than an hour late is dropped rather than fired."""
    wait = w.get("wait") or {}
    if not wait:
        return "cancel"
    if w.get("after_print"):
        if print_state in ("printing", "paused"):
            w["seen_print"] = True
            return "wait"
        if not w.get("seen_print"):
            # Armed before the print ran (the soak may still be heating).
            return "cancel" if now - w["armed_ts"] > TEMP_WATCH_STALE_S else "wait"
        if not w.get("active_ts"):
            w["active_ts"] = int(now)   # the print just ended: judge from here
    active  = w.get("active_ts") or w["armed_ts"]
    reached = w.get("reached_ts") or 0
    dirs    = w.get("dirs") or {}
    if not reached:
        if now - active > TEMP_WATCH_STALE_S:
            return "cancel"
        in_grace = now - active < TEMP_WATCH_GRACE_S
        for role, goal in wait.items():
            r = readings.get(role)
            if r is None:
                return "wait"
            temp, target = r
            if dirs.get(role) == "down":
                if temp > goal:
                    return "wait"
                continue
            if role == "chamber" and target <= 0:
                if temp < goal - margin:
                    return "wait"
                continue
            if target <= 0:
                return "wait" if in_grace else "cancel"
            if temp < target - margin:
                return "wait"
        if int(w.get("soak") or 0) > 0:
            w["reached_ts"] = int(now)
            return "wait"
        return "fire"
    # Soaking: a warming heater switched off = abandoned; a sag does not reset.
    for role in wait:
        if dirs.get(role) == "down" or role == "chamber":
            continue
        r = readings.get(role)
        if r is not None and r[1] <= 0:
            return "cancel"
    due = reached + int(w.get("soak") or 0) * 60
    if now < due:
        return "wait"
    if now - due > TEMP_WATCH_LATE_S:
        return "cancel"
    return "fire"


def temp_watch_message(w: dict, readings: dict, now: float,
                       started: Optional[bool] = None) -> str:
    """The alert text: the watch's own msg with {bed} {chamber} {extruder}
    {hotend} {mins} {temps} {file} filled in, or a default line - "At
    temperature: Bed 100° · Chamber 45°", "Heat-soak complete: ... · soaked
    20 min", "Cooled down: Bed 29° · Chamber 27° · after 47 min". A then_start
    outcome is appended unless the msg placed it itself with {started}."""
    def deg(role: str) -> str:
        r = readings.get(role)
        return f"{round(r[0])}°" if r else "?"

    wait  = w.get("wait") or {}
    dirs  = w.get("dirs") or {}
    order = sorted(wait, key=_temp_role_rank)
    temps = " · ".join(f"{_temp_label(r)} {deg(r)}" for r in order)
    mins  = int(max(0.0, now - (w.get("active_ts") or w.get("armed_ts") or now)) // 60)
    soak  = int(w.get("soak") or 0)
    fname = (w.get("then_start") or "").rsplit("/", 1)[-1]
    text  = (w.get("msg") or "").strip()
    if not text:
        if wait and all(dirs.get(r) == "down" for r in wait):
            text = f"Cooled down: {temps} · after {mins} min"
        elif soak:
            text = f"Heat-soak complete: {temps} · soaked {soak} min"
        else:
            text = f"At temperature: {temps}"
    outcome = ""
    if started is True:
        outcome = f"printing {fname}"
    elif started is False:
        outcome = "not started, printer busy"
    subs = {
        "{bed}":      deg("bed"),
        "{chamber}":  deg("chamber"),
        "{extruder}": deg("extruder"),
        "{hotend}":   deg("extruder"),
        "{mins}":     str(mins),
        "{temps}":    temps,
        "{file}":     fname,
        "{started}":  outcome,
    }
    placed = "{started}" in text
    for key, val in subs.items():
        text = text.replace(key, val)
    if outcome and not placed:
        text = f"{text} · {outcome}"
    return _notify_text(text)


def temp_watch_snapshot(w: dict) -> dict:
    """The /status view of a watch (what the app shows on the tile)."""
    reached = int(w.get("reached_ts") or 0)
    soak    = int(w.get("soak") or 0)
    return {
        "id":          w.get("id"),
        "wait":        dict(w.get("wait") or {}),
        "dirs":        dict(w.get("dirs") or {}),
        "soak":        soak,
        "msg":         w.get("msg") or "",
        "then_start":  w.get("then_start") or "",
        "after_print": bool(w.get("after_print")),
        "armed_ts":    int(w.get("armed_ts") or 0),
        "reached_ts":  reached,
        "due_ts":      (reached + soak * 60) if (reached and soak) else 0,
    }


def _colour_hex(value: Any) -> Optional[str]:
    """A slicer / MMU colour string ("ff0000", "#FF0000", "ff0000ff") as
    "#RRGGBB"; None for an empty string or a colour NAME ("red"), which only
    Happy Hare can resolve (and does, in gate_color_rgb)."""
    if not isinstance(value, str):
        return None
    s = value.strip().lstrip("#")
    if len(s) in (6, 8) and all(c in "0123456789abcdefABCDEF" for c in s):
        return "#" + s[:6].upper()
    return None


def _rgb_hex(value: Any) -> Optional[str]:
    """Happy Hare's gate_color_rgb entry, (r, g, b) floats 0..1, as "#RRGGBB"."""
    if not isinstance(value, (list, tuple)) or len(value) < 3:
        return None
    try:
        parts = [max(0, min(255, int(round(float(v) * 255)))) for v in value[:3]]
    except (TypeError, ValueError):
        return None
    return "#%02X%02X%02X" % tuple(parts)


# ═══════════════════════════════════════════════════════════════════════════════
# v0.6.32: which web interfaces this Pi serves (Mainsail on 80 and Fluidd on
# 81 is the KIAUH two-UI layout). The app's printer page only ever loaded the
# one port the Pi advertises; /status now carries `frontends: [{type, port}]`
# so a 0.9.84+ app can offer a switch and remember the pick per printer. At
# home the app opens the chosen port directly; over the tunnel it sends an
# `mg_ui=<type>` cookie and the auth proxy routes to that port - but ONLY a
# port this probe found, never one the cookie names (see frontend_upstream).
# ═══════════════════════════════════════════════════════════════════════════════

# Ports worth asking even when nginx's config says nothing: KIAUH's defaults
# for a first and second UI (80 / 81, 4408 / 4409 on hosts where 80 is taken),
# the odd 8080 / 8081 install, OctoPrint's 5000.
FRONTEND_CANDIDATE_PORTS = (80, 81, 4408, 4409, 8080, 8081, 5000)
FRONTEND_REFRESH_SECONDS = 600
NGINX_SITES_DIRS = ("/etc/nginx/sites-enabled", "/etc/nginx/conf.d")

# Checked in this order; a page's <title> decides first (Fluidd's page never
# says "mainsail", but a Mainsail page can mention Fluidd further down).
# 0.6.35: 0xUI (a Mainsail redesign, <title>0xUI</title>) comes first, because
# its page describes itself as "based on Mainsail" and would otherwise be
# listed as a second Mainsail and dropped behind the real one.
_FRONTEND_NAMES = ("0xui", "mainsail", "fluidd", "octoprint")


def classify_frontend(html: str) -> Optional[str]:
    """'0xui' | 'mainsail' | 'fluidd' | 'octoprint' from a root page, None for
    anything else (a camera's index, Moonraker's own 404 JSON, a bare
    nginx welcome page). The <title> decides when it names one; otherwise
    the first name the body mentions. Case-insensitive, like the app's own
    uiType sniff, so LAN and tunnel agree on what a port is."""
    if not isinstance(html, str) or not html:
        return None
    lower = html.lower()
    m = re.search(r"<title[^>]*>(.*?)</title>", lower, re.S)
    if m:
        for name in _FRONTEND_NAMES:
            if name in m.group(1):
                return name
    for name in _FRONTEND_NAMES:
        if name in lower:
            return name
    return None


def nginx_listen_ports(dirs: Any = NGINX_SITES_DIRS) -> list:
    """Every port nginx is told to listen on, read from its enabled site
    files (`listen 80;`, `listen [::]:81 default_server;`, `listen
    0.0.0.0:4409;`). Unreadable or absent directories simply add nothing;
    the candidate list covers a box without nginx (an embedded host, a
    different web server)."""
    ports: list = []
    for d in dirs:
        try:
            entries = sorted(p for p in Path(d).iterdir() if p.is_file())
        except OSError:
            continue
        for f in entries:
            try:
                text = f.read_text(errors="replace")
            except OSError:
                continue
            for m in re.finditer(r"^\s*listen\s+([^;]+);", text, re.M):
                for tok in m.group(1).split():
                    pm = re.match(r"^(?:[\w.*\[\]:-]*:)?(\d{1,5})$", tok)
                    if not pm:
                        continue
                    port = int(pm.group(1))
                    if 0 < port < 65536 and port not in ports:
                        ports.append(port)
    return ports


def frontend_probe_ports(http_port: int, moonraker_port: int,
                         nginx_ports: Any) -> list:
    """The ports one probe round asks, in order: the advertised http_port
    first (the default UI), then what nginx listens on, then the usual
    suspects. Moonraker's own port never serves a UI and is left out."""
    ports: list = []
    for p in [http_port, *nginx_ports, *FRONTEND_CANDIDATE_PORTS]:
        try:
            p = int(p)
        except (TypeError, ValueError):
            continue
        if p == moonraker_port or p <= 0 or p >= 65536 or p in ports:
            continue
        ports.append(p)
    return ports


def pick_frontends(found: Any) -> list:
    """(port, type) pairs from a probe -> the /status `frontends` list:
    one entry per interface type (the lowest port wins when the same UI is
    served twice, which is no choice worth offering), sorted by port, the
    shape the app persists: [{"type": "mainsail", "port": 80}, ...]."""
    best: dict = {}
    for item in found or []:
        try:
            port, ui = item
            port = int(port)
        except (TypeError, ValueError):
            continue
        if not isinstance(ui, str) or not ui:
            continue
        if ui not in best or port < best[ui]:
            best[ui] = port
    return [{"type": ui, "port": port}
            for ui, port in sorted(best.items(), key=lambda kv: kv[1])]


def load_frontends_file(path: Path) -> dict:
    """The proxy's view of frontends.json: {type: port}. {} when the file
    is missing or unparseable (an older plugin wrote none), which routes
    every tunnel request to the default upstream exactly as before."""
    try:
        data = json.loads(Path(path).read_text())
    except (OSError, ValueError, TypeError):
        return {}
    out: dict = {}
    for entry in (data.get("frontends") if isinstance(data, dict) else None) or []:
        if not isinstance(entry, dict):
            continue
        ui, port = entry.get("type"), entry.get("port")
        if isinstance(ui, str) and ui and isinstance(port, int) and 0 < port < 65536:
            out[ui] = port
    return out


def frontend_upstream(ui: Optional[str], frontends: dict, default: str) -> str:
    """Where the auth proxy sends a web-UI request: the port the probe found
    for the interface the app's `mg_ui` cookie names, else `default` (the
    MG_MAINSAIL upstream). The cookie can only pick a type the probe itself
    listed - it never carries a port - so a forged cookie cannot point the
    proxy at anything the Pi does not already serve as a web UI."""
    if isinstance(ui, str) and ui in (frontends or {}):
        return f"http://127.0.0.1:{frontends[ui]}"
    return default


# v0.6.31: how many queued jobs ride /status. The app's tile shows the first
# one and a count; the queue sheet asks Moonraker for the whole list itself.
JOB_QUEUE_FOLD_LIMIT = 10


def build_job_queue(answer: Any, automatic: Optional[bool]) -> Optional[dict]:
    """v0.6.31: Moonraker's /server/job_queue/status result shaped for the
    app: {state, automatic_transition, count, jobs: [{job_id, filename,
    time_added}]}. `automatic` is the [job_queue] automatic_transition flag
    (None when it could not be read); with it False, Moonraker pauses the
    queue after every job it loads, which the app explains in its sheet.
    None for an answer that is not a queue (older Moonraker, error page)."""
    if not isinstance(answer, dict) or "queued_jobs" not in answer:
        return None
    raw = answer.get("queued_jobs")
    if not isinstance(raw, list):
        return None
    jobs = []
    for j in raw:
        if not isinstance(j, dict):
            continue
        job_id   = j.get("job_id")
        filename = j.get("filename")
        if not isinstance(job_id, str) or not isinstance(filename, str):
            continue
        jobs.append({
            "job_id":     job_id,
            "filename":   filename,
            "time_added": j.get("time_added"),
        })
    return {
        "state":                str(answer.get("queue_state") or "paused"),
        "automatic_transition": automatic,
        "count":                len(jobs),
        "jobs":                 jobs[:JOB_QUEUE_FOLD_LIMIT],
    }


def build_filaments(status: dict) -> list:
    """v0.6.29: one entry per TOOL with the filament the printer says is
    loaded for it, from a Moonraker objects/query `status` map that carries
    Happy Hare's `mmu` object and / or AFC's per-lane objects:

        {"tool": 1, "slot": "gate 2", "color": "#D62728", "material": "PETG",
         "name": "Red PETG", "loaded": True}

    Happy Hare: tool n -> gate ttg_map[n] -> gate_color_rgb[gate] (floats,
    already resolved from a name or a hex by Happy Hare), gate_material,
    gate_name, gate_status (0 = empty; 1 / 2 = filament present; -1 =
    unknown, which counts as present because most users never tell HH).
    AFC: every "AFC_lane <name>" (or "AFC_stepper <name>") whose `map` is
    "Tn"; colour as written ("#RRGGBB" or "RRGGBB"), material,
    filament_name, loaded when the prep or load sensor sees filament.
    Sorted by tool; [] when the printer has neither. Pure, for the tests."""
    out: list = []
    mmu = status.get("mmu") if isinstance(status, dict) else None
    if isinstance(mmu, dict):
        ttg    = mmu.get("ttg_map") or []
        rgb    = mmu.get("gate_color_rgb") or []
        colors = mmu.get("gate_color") or []
        mats   = mmu.get("gate_material") or []
        names  = mmu.get("gate_name") or []
        stat   = mmu.get("gate_status") or []

        def at(lst: Any, i: int) -> Any:
            return lst[i] if isinstance(lst, (list, tuple)) and 0 <= i < len(lst) else None

        for tool, gate in enumerate(ttg if isinstance(ttg, (list, tuple)) else []):
            try:
                g = int(gate)
            except (TypeError, ValueError):
                continue
            if g < 0:
                continue
            colour = _rgb_hex(at(rgb, g)) or _colour_hex(at(colors, g))
            st = at(stat, g)
            out.append({
                "tool":     tool,
                "slot":     "gate %d" % g,
                "color":    colour,
                "material": (at(mats, g) or None) if isinstance(at(mats, g), str) else None,
                "name":     (at(names, g) or None) if isinstance(at(names, g), str) else None,
                "loaded":   not (isinstance(st, (int, float)) and int(st) == 0),
            })
    else:
        for key, lane in (status.items() if isinstance(status, dict) else []):
            if not isinstance(lane, dict):
                continue
            if not (key.startswith("AFC_lane ") or key.startswith("AFC_stepper ")):
                continue
            m = str(lane.get("map") or "").strip().upper()
            if len(m) < 2 or m[0] != "T" or not m[1:].isdigit():
                continue
            mat  = lane.get("material")
            name = lane.get("filament_name") or lane.get("name")
            out.append({
                "tool":     int(m[1:]),
                "slot":     key.split(" ", 1)[1] if " " in key else key,
                "color":    _colour_hex(lane.get("color")),
                "material": mat if isinstance(mat, str) and mat else None,
                "name":     name if isinstance(name, str) and name else None,
                "loaded":   bool(lane.get("prep")) or bool(lane.get("load"))
                            or bool(lane.get("tool_loaded")),
            })
    out.sort(key=lambda f: f["tool"])
    return out


def parse_temp_notify_args(bed: Any = "", extruder: Any = "", chamber: Any = "",
                           soak: Any = "", msg: Any = "", cancel: Any = "") -> dict:
    """Turn the MOONGATE_TEMP_NOTIFY macro's params into {wait, soak, msg,
    cancel}; a malformed number is simply ignored (the console says what was
    understood)."""
    def num(raw: Any) -> Optional[float]:
        s = str(raw or "").strip()
        if not s:
            return None
        try:
            v = float(s)
        except ValueError:
            return None
        return v if 0 < v <= 400 else None

    wait: dict = {}
    for role, raw in (("bed", bed), ("extruder", extruder), ("chamber", chamber)):
        v = num(raw)
        if v is not None:
            wait[role] = v
    try:
        soak_min = max(0, min(int(float(str(soak or "0").strip() or 0)), TEMP_WATCH_MAX_SOAK))
    except ValueError:
        soak_min = 0
    c = str(cancel or "").strip().lower()
    return {
        "wait":   wait,
        "soak":   soak_min,
        "msg":    _notify_text(msg),
        "cancel": c not in ("", "0", "false", "no"),
    }


class PrintEventWatcher:
    """Polls Moonraker's print_stats AND klippy_state locally and, on a
    meaningful state change (a print starting, finishing, or failing; the
    machine erroring out or shutting down - v0.6.25), sends a Pi-signed event
    to the send-push Edge Function so the printer owner's iPhone gets a
    background alert.

    Detection is entirely local - we poll our own Moonraker, never the cloud -
    so the only Supabase call is the one-shot send when an event actually fires
    (~2 per print, not a continuous stream). Signed with the same Ed25519
    device key as the heartbeat; the server verifies it identically.

    Unpaired / pre-APNs Pis degrade quietly: the send simply 404s (no printer
    row server-side), and we log at debug and carry on."""

    # Local poll cadence. A localhost call is cheap, so this is small enough to
    # catch a finished print promptly without being chatty.
    _POLL_INTERVAL = 20

    def __init__(self, device: DeviceKey, sb: SupabaseClient,
                 moonraker_port: int = 7125, is_dormant=None) -> None:
        self.device = device
        self.sb     = sb
        self.port   = moonraker_port
        # Callable answering "is cloud contact dormant?" (see HeartbeatLoop).
        # A dormant Pi's row is gone server-side, so a send could only 404 -
        # skip it and keep the orphan's cloud footprint at the pulse alone.
        self._is_dormant = is_dormant
        self._task: Optional[asyncio.Task] = None
        # Last print_stats.state we saw. None until the first poll, which only
        # establishes a baseline - we never fire an event for whatever state
        # the printer happens to be in when the plugin loads.
        self._last_state: Optional[str] = None
        # Ditto for klippy_state (v0.6.25 - machine errors).
        self._last_klippy: Optional[str] = None
        # monotonic of the last klippy-error push: the same incident often
        # also drives print_stats to 'error', and one alert per disaster is
        # enough (the klippy one carries the reason).
        self._error_sent_at: Optional[float] = None

    def start(self) -> None:
        try:
            loop = asyncio.get_event_loop()
        except RuntimeError:
            logger.warning("No running event loop; print watcher will be deferred")
            return
        self._task = loop.create_task(self._run())

    async def _run(self) -> None:
        loop = asyncio.get_event_loop()
        while True:
            try:
                # Klippy state first (v0.6.25): /server/info keeps answering
                # while Klipper itself is down, so machine errors are seen
                # exactly when the print_stats poll below goes blind.
                k_state = await loop.run_in_executor(None, self._poll_klippy_state)
                if k_state is not None and k_state != self._last_klippy:
                    k_event = self._klippy_event_for(self._last_klippy, k_state)
                    self._last_klippy = k_state
                    if k_event and self._is_dormant is not None and self._is_dormant():
                        logger.debug(
                            "Push event '%s' skipped - cloud contact dormant", k_event)
                    elif k_event:
                        reason = await loop.run_in_executor(None, self._shutdown_reason)
                        self._error_sent_at = time.monotonic()
                        await loop.run_in_executor(None, self._send_event, k_event, reason)

                state, filename, message = await loop.run_in_executor(
                    None, self._poll_print_state)
                if state is not None and state != self._last_state:
                    event = self._event_for(self._last_state, state)
                    self._last_state = state
                    # A failed print's push carries WHY when Klipper says
                    # (print_stats.message), falling back to the filename.
                    detail = (_error_detail(message) or filename
                              if event == "failed" else filename)
                    if event == "failed" and self._error_sent_at is not None \
                            and time.monotonic() - self._error_sent_at < 60.0:
                        # The klippy watcher already reported this incident,
                        # with the richer reason - one alert per disaster.
                        logger.debug(
                            "Push event 'failed' suppressed - klippy error already reported")
                    elif event and self._is_dormant is not None and self._is_dormant():
                        logger.debug(
                            "Push event '%s' skipped - cloud contact dormant", event)
                    elif event:
                        await loop.run_in_executor(None, self._send_event, event, detail)
            except asyncio.CancelledError:
                return
            except Exception as exc:
                logger.warning("Print watcher iteration crashed: %s", exc)
            try:
                await asyncio.sleep(self._POLL_INTERVAL)
            except asyncio.CancelledError:
                return

    @staticmethod
    def _event_for(prev: Optional[str], state: str) -> Optional[str]:
        """Map a print_stats transition to a push event, or None for the ones
        we don't alert on. prev is None on the first poll (baseline, no event).
        A user-initiated 'cancelled' is deliberately not alerted in v1, and a
        'paused' → 'printing' resume is not treated as a fresh start."""
        if prev is None:
            return None
        if state == "printing" and prev != "paused":
            return "started"
        if state == "paused" and prev == "printing":
            # v0.6.25: filament-runout macros and manual pauses alike - a
            # paused print wants eyes on it either way.
            return "paused"
        if state == "complete":
            return "completed"
        if state == "error":
            return "failed"
        return None

    @staticmethod
    def _klippy_event_for(prev: Optional[str], state: str) -> Optional[str]:
        """Map a klippy_state transition to a push event (v0.6.25). Fires on
        ARRIVAL in an error state only - shutdown<->error shuffles don't
        refire, and recovery back to ready is deliberately silent in v1.
        prev is None on the first poll (baseline: never alert for whatever
        state the printer was already in when the plugin loaded)."""
        bad = ("shutdown", "error")
        if prev is None:
            return None
        if state in bad and prev not in bad:
            return "error"
        return None

    def _poll_klippy_state(self) -> Optional[str]:
        """Read klippy_state from the local Moonraker. /server/info keeps
        answering while Klipper itself is shut down or disconnected - the
        whole point: the print_stats poll goes blind exactly when the machine
        errors out (field report 2026-08-24, a shutdown that mobileraker
        caught and we missed). None on failure = skip the tick, baseline
        undisturbed."""
        try:
            url = f"http://127.0.0.1:{self.port}/server/info"
            with urllib.request.urlopen(url, timeout=5) as resp:
                data = json.loads(resp.read().decode())
            return data["result"].get("klippy_state") or None
        except Exception as exc:
            logger.debug("server/info poll failed: %s", exc)
            return None

    def _shutdown_reason(self) -> str:
        """Best-effort fetch of Klipper's shutdown reason for the push body.
        /printer/info still answers while klippy sits in shutdown (Moonraker
        proxies its cached state); a failure just means a reason-less
        notification, never a missed one."""
        try:
            url = f"http://127.0.0.1:{self.port}/printer/info"
            with urllib.request.urlopen(url, timeout=5) as resp:
                data = json.loads(resp.read().decode())
            return _error_detail(data["result"].get("state_message"))
        except Exception as exc:
            logger.debug("printer/info poll failed: %s", exc)
            return ""

    def _poll_print_state(self) -> tuple[Optional[str], str, str]:
        """Read print_stats.state, .filename and .message from the local
        Moonraker. message carries the gcode-level failure reason ("Move out
        of range ...", "Must home axis first") when state is error - v0.6.25
        surfaces it in the push instead of just the filename. Returns
        (None, "", "") on any failure so the loop simply skips this tick
        without disturbing the baseline."""
        try:
            url = f"http://127.0.0.1:{self.port}/printer/objects/query?print_stats"
            with urllib.request.urlopen(url, timeout=5) as resp:
                data = json.loads(resp.read().decode())
            ps = data["result"]["status"]["print_stats"]
            return (ps.get("state"), (ps.get("filename") or ""),
                    (ps.get("message") or ""))
        except Exception as exc:
            logger.debug("print_stats poll failed: %s", exc)
            return None, "", ""

    def _send_event(self, event: str, detail: str) -> bool:
        """Sign + send one push event. Returns True when the server accepted
        it (v0.6.25: MOONGATE_NOTIFY acks the outcome in the console)."""
        ts        = int(time.time())
        pk_b64    = self.device.public_key_b64
        detail    = (detail or "")[:200]
        canonical = f"moongate-push\n{pk_b64}\n{event}\n{detail}\n{ts}".encode()
        sig_b64   = self.device.sign_b64(canonical)

        status, body = self.sb.send_push(pk_b64, event, detail, ts, sig_b64)
        if status in (200, 204):
            logger.info("Push event '%s' sent", event)
            return True
        elif status == 404:
            logger.debug("Push event '%s' skipped - printer not paired server-side", event)
        else:
            logger.warning("Push event '%s' failed: HTTP %s %s", event, status, body)
        return False


# ═══════════════════════════════════════════════════════════════════════════════
# PendingPair - the active enrollment-token session
# ═══════════════════════════════════════════════════════════════════════════════

@dataclass
class PendingPair:
    raw_token:  str
    expires_at: float
    qr_payload: str


# ── Self-update capability (v0.6.24) ────────────────────────────────────────
#
# 0.6.16's one-tap update advertised itself unconditionally, but it only works
# where Moonraker's update manager actually manages a "moongate" client - the
# installer writes that section, the manual installs of
# docs/third-party-printers.md don't, and COSMOS has no update_manager at all.
# There the app's "Update now" fired a background POST that died quietly on
# the printer and the badge never cleared (field report: an Elegoo Centauri
# Carbon, 2026-08-14). Decide from a real /machine/update/status answer
# instead; pure so the stdlib tests can pin the matrix.

def _self_update_decision(status: Optional[int], body: Any) -> Optional[bool]:
    """True/False = definitive (cacheable: install kind can't change under a
    running Moonraker); None = Moonraker wasn't ready to answer - probe again
    on a later poll."""
    if status == 404:
        return False       # update_manager component not loaded at all
    if status != 200:
        return None        # startup 503, transport 599, ...
    try:
        data = json.loads(body)
    except (ValueError, TypeError):
        return None        # the COSMOS startup race: 200 with the UI's HTML
    if not isinstance(data, dict):
        return None
    info = (data.get("result") or {}).get("version_info")
    if not isinstance(info, dict):
        return None        # 200 JSON but not update-manager shaped
    return "moongate" in info


# ═══════════════════════════════════════════════════════════════════════════════
# Plugin entry point
# ═══════════════════════════════════════════════════════════════════════════════

# ═══════════════════════════════════════════════════════════════════════════════
# Post-update chores (0.6.28) - the pieces of klipper-plugin/update.sh that
# need no sudo, run by the plugin itself every time Moonraker starts.
#
# Moonraker's update manager never executes an extension's install_script:
# the option is deprecated and only scanned for PKGLIST lines (its docs:
# "Moonraker will not run this script"). So a panel or badge update is a
# `git pull` plus a Moonraker restart and nothing else - every migration
# update.sh carried since 0.6.14 only ever ran where someone re-ran
# install.sh or invoked update.sh by hand. Component load is the one hook
# every update path shares, so the idempotent chores on user-owned files
# live here. The authproxy journal migration needs root and stays in
# update.sh.
# ═══════════════════════════════════════════════════════════════════════════════

def _has_line(path: Path, line: str) -> bool:
    try:
        return any(entry.strip() == line
                   for entry in path.read_text(encoding="utf-8").splitlines())
    except OSError:
        return False


def _append_line(path: Path, line: str) -> None:
    """Append `line` to `path` (creating it), never gluing it onto a last
    line that lacks its newline - seen in the field with another tool's
    moonraker.asvc entry, where a bare append corrupted both names."""
    text = path.read_text(encoding="utf-8") if path.exists() else ""
    if text and not text.endswith("\n"):
        text += "\n"
    path.write_text(text + line + "\n", encoding="utf-8")


def moonraker_git_exclude_file(component_path: Path) -> Optional[Path]:
    """The .git/info/exclude of the Moonraker checkout `component_path` sits
    in (this file as Moonraker imported it: the symlink, never its target),
    or None when it is not inside a git checkout - package and vendor
    installs never show the untracked-files note. Understands a `.git` file
    (worktree, submodule) as well as the usual directory."""
    root = component_path.absolute().parent.parent.parent
    git  = root / ".git"
    if git.is_dir():
        return git / "info" / "exclude"
    if not git.is_file():
        return None
    try:
        head = git.read_text(encoding="utf-8").strip()
    except OSError:
        return None
    if not head.startswith("gitdir:"):
        return None
    gitdir = Path(head[len("gitdir:"):].strip())
    if not gitdir.is_absolute():
        gitdir = root / gitdir
    parts = gitdir.parts
    if "worktrees" in parts:
        # A worktree's own dir carries no info/; git reads the common dir's.
        gitdir = Path(*parts[:parts.index("worktrees")])
    return gitdir / "info" / "exclude"


def ensure_moonraker_git_exclude(component_path: Path) -> Optional[bool]:
    """Put this component's path on Moonraker's per-clone ignore list so its
    Software Update panel stops reporting "Repo has untracked source files"
    (the panel re-reads the repo on its next refresh). The list is never
    committed, Moonraker's own pulls never touch it, and an ignored file
    also survives the `git clean -d -f` of a hard recovery. Returns True
    when the line was added, False when it was already there, None when
    there is nothing to do (no git checkout, unexpected layout)."""
    parts = component_path.absolute().parts
    if len(parts) < 3 or parts[-3:-1] != ("moonraker", "components"):
        return None
    exclude = moonraker_git_exclude_file(component_path)
    if exclude is None:
        return None
    line = "/moonraker/components/" + parts[-1]
    if _has_line(exclude, line):
        return False
    exclude.parent.mkdir(parents=True, exist_ok=True)
    _append_line(exclude, line)
    return True


def ensure_asvc_entry(asvc_file: Path, unit_file: Path,
                      name: str = "moongate-tunnel") -> Optional[bool]:
    """List the tunnel unit in moonraker.asvc so the tunnel watchdog may ask
    Moonraker to restart it - Moonraker only touches units listed there and
    reads the file when it starts. Only where the unit exists (a LAN-only
    box has none). True = added, False = present, None = no unit."""
    if not unit_file.is_file():
        return None
    if _has_line(asvc_file, name):
        return False
    _append_line(asvc_file, name)
    return True


def refresh_pair_page(src: Path, webroots: list) -> list:
    """Copy the QR pairing page into every web root that exists when the
    copy there is missing or differs (a Mainsail/Fluidd update replaces its
    folder, and before 0.6.28 a panel update of Moongate never re-copied
    the page). Returns the paths written."""
    try:
        data = src.read_bytes()
    except OSError:
        return []
    written: list = []
    for root in webroots:
        if not root.is_dir():
            continue
        dest = root / src.name
        try:
            if dest.is_file() and dest.read_bytes() == data:
                continue
            dest.write_bytes(data)
            written.append(dest)
        except OSError as exc:
            logger.warning("Moongate: could not refresh %s: %s", dest, exc)
    return written


def load_component(config: Any) -> "MoongatePlugin":
    return MoongatePlugin(config)


class MoongatePlugin:
    def __init__(self, config: Any) -> None:
        self.server = config.get_server()

        # 0.6.33: keep access tokens out of moonraker.log from here on.
        install_token_redaction()

        # ── v0.6.17: optional [moongate] options in moonraker.conf ───────────
        # Embedded hosts (docs/third-party-printers.md) often can't run
        # install.sh or write ~/.config, so the knobs that matter there live in
        # the one file they CAN edit. Everything defaults to the historic
        # behaviour: config.json keeps working, moonraker.conf wins when set.
        conf_lan_only  = None
        conf_data_path = None
        conf_mr_port   = None
        conf_watchdog  = None
        try:
            conf_lan_only  = config.getboolean("lan_only", None)
            conf_data_path = config.get("data_path", None)
            conf_mr_port   = config.getint("moonraker_port", None)
            conf_watchdog  = config.getboolean("tunnel_watchdog", None)
        except Exception:
            pass  # duck-typed/legacy config objects: historic defaults

        self._data_dir        = (Path(conf_data_path).expanduser()
                                 if conf_data_path else CONFIG_DIR)
        self._device_key_file = self._data_dir / "device_ed25519"
        self._owner_file      = self._data_dir / "owner.json"
        self._config_file     = self._data_dir / "config.json"
        self._jwks_cache_file = self._data_dir / "jwks.json"
        self._avahi_tmp_file  = self._data_dir / "moongate-avahi.service.tmp"
        # v0.6.32: the web interfaces this Pi serves, probed in the background
        # (first /status after a start, then every FRONTEND_REFRESH_SECONDS)
        # and mirrored to frontends.json for the auth proxy's routing.
        self._frontends_file  = self._data_dir / "frontends.json"
        self._frontends: list = []
        self._frontends_at: float = 0.0
        self._frontends_task: Any = None
        try:
            self._data_dir.mkdir(parents=True, exist_ok=True)
        except OSError as exc:
            logger.error(
                "Moongate: cannot create data dir %s (%s). Set data_path in "
                "the [moongate] section to a writable location.",
                self._data_dir, exc)
            raise

        self._config                  = self._load_config()
        self._lan_only_override       = conf_lan_only
        self._tunnel_watchdog_override = conf_watchdog

        # Where Moonraker itself listens: an explicit moonraker_port wins,
        # else ask the server (embedded builds bind :80, not :7125), else the
        # stock default.
        mr_port = conf_mr_port
        if not mr_port:
            try:
                mr_port = int(self.server.get_host_info().get("port") or 0)
            except Exception:
                mr_port = 0
        self._moonraker_port = mr_port or 7125

        # Cloud machinery only exists when cloud mode is both wanted and
        # possible. LAN-only skips it wholesale (no Ed25519 keygen, no key
        # file, zero extra deps); a CLOUD-mode box missing PyJWT/cryptography
        # still loads (the LAN endpoints keep working) and says exactly what
        # is wrong in the log and its error responses instead of crashing
        # Moonraker.
        # LAN-only never probes the cloud deps, so a host that happens to have
        # PyJWT/cryptography installed doesn't pay their ~6.5 MB for machinery
        # that is never constructed (v0.6.20; the embedded-host RAM complaint).
        self._plugin_error = None if self.lan_only else _import_cloud_deps()
        cloud_ready        = not self.lan_only and self._plugin_error is None

        self.owner = OwnerState.load(self._owner_file)
        if cloud_ready:
            self.device    = DeviceKey(self._device_key_file)
            self.jwks      = JwksCache(
                self._config["supabase_url"],
                self._config["supabase_anon_key"],
                self._jwks_cache_file,
                int(self._config["jwks_ttl_seconds"]),
            )
            self.verifier  = AccessTokenVerifier(self.jwks)
            self.sb        = SupabaseClient(
                self._config["supabase_url"],
                self._config["supabase_anon_key"],
                heartbeat_url_for(self._config),
            )
            self.tunnel_watchdog = (
                TunnelWatchdog() if self.tunnel_watchdog_enabled else None)
            self.heartbeat = HeartbeatLoop(
                self.device, self.sb,
                int(self._config["heartbeat_interval_seconds"]),
                on_unpaired_cb=self._on_unpaired,
                on_dormant_cb=self._on_dormant,
                pending_pair_cb=lambda: (
                    self._pending is not None
                    and time.time() < self._pending.expires_at
                ),
                watchdog=self.tunnel_watchdog,
                restart_tunnel_cb=self._restart_tunnel_service,
            )
            self.watcher   = PrintEventWatcher(
                self.device, self.sb,
                moonraker_port=self._moonraker_port,
                is_dormant=lambda: self.heartbeat.dormant,
            )
        else:
            self.device          = None
            self.jwks            = None
            self.verifier        = None
            self.sb              = None
            self.heartbeat       = None
            self.watcher         = None
            self.tunnel_watchdog = None

        self._pending: Optional[PendingPair]   = None
        self._chamber_auto: Optional[str]      = None   # discovery's default pick (pick_chamber_key)
        self._chamber_pick: Optional[str]      = None   # the app's chosen sensor (v0.6.30 /status?chamber=), None = auto
        self._temp_objects: list               = []     # every temperature object, for validating that choice
        self._chamber_key_checked: bool        = False
        self._extra_extruders                  = []     # extruder1, extruder2, ... (multi-toolhead)
        self._has_toolchanger                  = False  # klipper-toolchanger printer
        self._has_mmu                          = False  # Happy Hare's `mmu` object (v0.6.29)
        self._afc_lanes: list                  = []     # AFC's "AFC_lane <name>" objects (v0.6.29)
        self._can_self_update: Optional[bool]  = None   # update_manager manages us? None = not probed yet
        self._self_update_probe_at             = 0.0    # monotonic; retry gap for indeterminate probes
        self._notify_last: Optional[float]     = None   # monotonic; MOONGATE_NOTIFY rate limit
        self._last_notify: Optional[dict]      = None   # /status last_notify {seq, ts, text} (v0.6.26)
        # v0.6.27: temperature watches {id: watch}, persisted so a Moonraker
        # restart mid-soak keeps counting; the loop only runs while one exists.
        self._temp_watch_file                  = self._data_dir / "temp_watches.json"
        self._temp_watches: dict               = self._temp_watch_load()
        self._temp_watch_task: Optional[asyncio.Task] = None
        self._macros_added: list               = []     # macros appended to moongate.cfg, Klipper restart pending

        # HTTP endpoints
        self.server.register_endpoint("/server/moongate/pair",        ["POST"], self._handle_pair)
        self.server.register_endpoint("/server/moongate/qr",          ["GET"],  self._handle_qr)
        # 0.6.34: /status answers POST too, so the app can send the access
        # token in the JSON body (Moonraker merges a JSON body into the request
        # arguments) and keep it out of the URL. GET stays for older apps.
        self.server.register_endpoint("/server/moongate/status",      ["GET", "POST"], self._handle_status)
        self.server.register_endpoint("/server/moongate/control",     ["POST"], self._handle_control)
        self.server.register_endpoint("/server/moongate/reset-owner", ["POST"], self._handle_reset_owner)
        self.server.register_endpoint("/server/moongate/pair-page",   ["GET"],  self._handle_pair_page)
        self.server.register_endpoint("/server/moongate/temp-watch",  ["GET", "POST", "DELETE"], self._handle_temp_watch)

        # Klipper macros
        self.server.register_remote_method("moongate_generate_pair_code", self._klipper_pair)
        self.server.register_remote_method("moongate_reset_owner",        self._klipper_reset_owner)
        self.server.register_remote_method("moongate_status",             self._klipper_status)
        self.server.register_remote_method("moongate_notify",             self._klipper_notify)
        self.server.register_remote_method("moongate_temp_notify",        self._klipper_temp_notify)

        # Bootstrap JWKS (best effort) and start the heartbeat + print-watch loops.
        # LAN-only mode has no cloud: skip all of it so the plugin makes zero
        # outbound calls (no Supabase JWKS fetch, no heartbeat, no print-event push).
        if cloud_ready:
            self.jwks.fetch_now()
            self.heartbeat.start()
            self.watcher.start()
        elif self.lan_only:
            logger.info("Moongate LAN-only mode: cloud loops disabled (no tunnel, no Supabase).")
        else:
            logger.error("Moongate: %s", self._plugin_error)

        owner_str = (
            f"{self.owner.owner_user_id[:8]}.../{self.owner.printer_id[:8]}..."
            if self.owner else "unpaired"
        )
        # The version is in the line so the log itself says which build is
        # running (0.6.33; it used to read "v0.3" whatever the version).
        logger.info("Moongate plugin %s loaded. Owner: %s. Tunnel: %s",
                    MOONGATE_PLUGIN_VERSION, owner_str,
                    _get_tunnel_url() or "not up")

        # v0.4.4: defensive re-write of the Avahi service file if the Pi
        # is paired but the file isn't there. Covers (a) upgrade from
        # pre-v0.4.4, (b) manual deletion, (c) the file being lost during
        # a system update that wiped /etc/avahi/services/.
        # Cloud mode only: a LAN-only (or deps-missing) box never advertises -
        # a stale owner.json from an earlier cloud install must not trigger
        # sudo attempts on hosts that have neither sudo nor avahi.
        if (self.device is not None and self.owner is not None
                and not AVAHI_SERVICE_FILE.exists()):
            self._write_avahi_service()

        # v0.6.27: a watch armed before a Moonraker restart carries on, and
        # a moongate.cfg written by an older installer gains the new macro.
        self._temp_watch_ensure_loop()
        self._refresh_macros_cfg()
        # 0.6.28: what update.sh would do if Moonraker ran it (it never does).
        self._post_update_chores()

    # ── Config ────────────────────────────────────────────────────────────────

    def _load_config(self) -> dict:
        cfg = DEFAULT_CONFIG.copy()
        if self._config_file.exists():
            try:
                user_cfg = json.loads(self._config_file.read_text())
                if isinstance(user_cfg, dict):
                    cfg.update(user_cfg)
            except Exception as exc:
                logger.warning("Bad config.json (%s); using defaults", exc)
        return cfg

    @property
    def http_port(self) -> int:
        try:
            return int(self._config.get("http_port", 80))
        except (TypeError, ValueError):
            return 80

    @property
    def lan_only(self) -> bool:
        # moonraker.conf's [moongate] lan_only (when present) beats config.json
        # - the embedded-host path, where config.json may not even exist.
        if self._lan_only_override is not None:
            return bool(self._lan_only_override)
        return bool(self._config.get("lan_only", False))

    @property
    def tunnel_watchdog_enabled(self) -> bool:
        # Same precedence as lan_only: [moongate] tunnel_watchdog beats
        # config.json, default on. The off switch exists for setups where the
        # tunnel is deliberately managed by hand (or a URL rotation mid-print
        # watch is unacceptable) - everything else should want self-healing.
        if self._tunnel_watchdog_override is not None:
            return bool(self._tunnel_watchdog_override)
        return bool(self._config.get("tunnel_watchdog", True))

    # ── Tunnel watchdog plumbing (v0.6.23) ───────────────────────────────────

    def _restart_tunnel_service(self) -> None:
        """Restart moongate-tunnel through Moonraker's machine component - the
        same allowed-services path the web UIs use for service buttons, so no
        sudoers of our own. Needs `moongate-tunnel` in moonraker.asvc
        (install.sh writes it; the plugin adds it at load since 0.6.28). Called
        sync from the heartbeat loop; the real work runs on the event loop."""

        async def _do() -> None:
            try:
                machine: Any = self.server.lookup_component("machine")
                await machine.do_service_action("restart", "moongate-tunnel")
                logger.info(
                    "Tunnel watchdog: moongate-tunnel restarted - the fresh "
                    "URL reaches the cloud with the next heartbeat")
            except Exception as exc:
                if "not allowed" in str(exc).lower():
                    # Moonraker refused: moonraker.asvc lacked our entry when
                    # Moonraker read it at startup (an install that predates
                    # the watchdog; 0.6.28 adds the line at load, honoured
                    # from the next restart). Permanent for this session -
                    # disable, so the loop does not strike/heal forever
                    # without being able to act.
                    logger.error(
                        "Tunnel watchdog: Moonraker refused to manage "
                        "moongate-tunnel (%s). Add a 'moongate-tunnel' line "
                        "to ~/printer_data/moonraker.asvc (plugin 0.6.28+ "
                        "does that itself) and restart Moonraker once more. "
                        "Watchdog disabled until then.", exc)
                    self.tunnel_watchdog = None
                    if self.heartbeat is not None:
                        self.heartbeat.watchdog = None
                else:
                    logger.warning(
                        "Tunnel watchdog: restart attempt failed: %s", exc)

        try:
            asyncio.get_event_loop().create_task(_do())
        except RuntimeError:
            logger.warning("Tunnel watchdog: no running event loop for the restart")

    # ── Pairing ───────────────────────────────────────────────────────────────

    @staticmethod
    def _generate_enrollment_token() -> str:
        # secrets, not random: the code is a credential for its 10 minutes.
        part1 = "".join(secrets.choice(CODE_CHARS) for _ in range(4))
        part2 = "".join(secrets.choice(CODE_CHARS) for _ in range(4))
        return f"GATE-{part1}-{part2}"

    def _enroll_signed(self, hash_b64: str) -> tuple[int, dict]:
        """POST /enroll-prepare for `hash_b64`, signed with the device key.

        The signature covers a timestamp, so a Pi whose clock is wrong would
        be refused (401). The server's Date header tells us by how much, and
        one retry on the server's time gets the pairing through."""
        pk_b64 = self.device.public_key_b64

        def attempt(ts: int) -> tuple[int, dict]:
            canonical = f"moongate-enroll\n{pk_b64}\n{hash_b64}\n{ts}".encode()
            return self.sb.enroll_prepare(
                pk_b64, hash_b64, ts, self.device.sign_b64(canonical))

        status, body = attempt(int(time.time()))
        if status == 401:
            skew = self.sb.clock_skew_seconds()
            if skew is not None and abs(skew) > ENROLL_SKEW_RETRY_SECONDS:
                logger.warning(
                    "enroll-prepare refused the request and this Pi's clock "
                    "is %+.0f s off the server's - retrying on server time. "
                    "Remote access needs the clock fixed (NTP).", skew)
                status, body = attempt(int(time.time() - skew))
        return status, body

    def _lan_qr_payload(self) -> Optional[str]:
        """LAN-only QR: ``moongate://lan?v=1&ip=<lan-ip>&port=<http-port>&name=<host>``.

        No cloud, no enrollment token - it just tells the app to add this
        printer by its LAN address and talk to Moonraker directly. Static (the
        IP/port), so it needs no pairing session and never expires. Returns
        None only if the Pi's LAN IP can't be determined."""
        import socket
        local_ip = _get_local_ip()
        if not local_ip or local_ip == "localhost":
            return None
        params = {"v": "1", "ip": local_ip, "port": str(self.http_port)}
        try:
            host = socket.gethostname()
        except Exception:
            host = ""
        if host:
            params["name"] = host
        return "moongate://lan?" + urllib.parse.urlencode(params)

    def _start_pairing(self) -> Optional[PendingPair]:
        if self.lan_only:
            # LAN-only: no Supabase enrollment. The QR carries only the LAN
            # address; the app adds the printer directly and talks to Moonraker
            # over the LAN (no owner binding, no tunnel).
            qr = self._lan_qr_payload()
            if qr is None:
                logger.error("LAN-only pair: could not determine the Pi's LAN IP")
                return None
            pending = PendingPair(
                raw_token="", expires_at=time.time() + 3600, qr_payload=qr,
            )
            self._pending = pending
            return pending

        if self.device is None:
            # Cloud mode without its deps: _plugin_error says how to fix it.
            logger.error("Moongate pair unavailable: %s", self._plugin_error)
            return None

        raw  = self._generate_enrollment_token()
        hash_b64 = _b64std(hashlib.sha256(raw.encode()).digest())

        status, body = self._enroll_signed(hash_b64)
        if status not in (200, 204):
            logger.error("enroll-prepare failed: HTTP %s %s", status, body)
            return None

        # v0.5.1: embed the Pi's LAN address in the QR so the app can connect
        # Local the instant it scans - no mDNS round-trip, no waiting for the
        # cloud heartbeat. This is the key to "instant Local on pair": a fresh
        # pair has no mDNS advert yet (the Pi only advertises AFTER an owner
        # binds, and binding needs a LAN call first - a chicken-and-egg the
        # app can't break on its own). The QR is generated here (we know our
        # own IP) and scanned on the same network, so the private IP is a pure
        # LAN-local hand-off - it never travels through the cloud. After the
        # owner binds over this URL, mDNS takes over to keep Local alive across
        # IP changes. Older apps ignore unknown query params, so this is
        # backward-compatible.
        local_ip = _get_local_ip()
        qr_params = {
            "v":  "3",
            "pk": self.device.public_key_b64,
            "et": raw,
        }
        if local_ip and local_ip != "localhost":
            qr_params["ip"]   = local_ip
            qr_params["port"] = str(self.http_port)
        qr = "moongate://pair?" + urllib.parse.urlencode(qr_params)
        pending = PendingPair(
            raw_token=raw,
            expires_at=time.time() + int(self._config["enrollment_ttl_seconds"]),
            qr_payload=qr,
        )
        self._pending = pending
        return pending

    async def _klipper_pair(self) -> None:
        """MOONGATE_PAIR macro entry point."""
        if self.lan_only:
            await self._klipper_pair_lan()
            return

        if self.device is None:
            # Cloud mode but the crypto deps are missing (embedded host or a
            # broken venv): a generic "Supabase unreachable" would send the
            # user chasing their network, so say the real cause.
            script = "\n".join([
                "M118 ============================================",
                "M118 Moongate: cloud pairing unavailable.",
                "M118 Python deps missing (PyJWT + cryptography).",
                "M118 Install them into Moonraker's Python, or",
                "M118 reinstall Moongate in LAN-only mode.",
                "M118 ============================================",
            ])
            try:
                klippy_apis: Any = self.server.lookup_component("klippy_apis")
                await klippy_apis.run_gcode(script)
            except Exception as exc:
                logger.error("run_gcode failed: %s", exc)
            return

        pending = self._start_pairing()
        await asyncio.sleep(0.3)

        if pending is not None:
            # User is now actively waiting to scan. Kick the heartbeat so
            # the cloud has a fresh tunnel URL by the time their app calls
            # /printer-access - saves up to `heartbeat_interval_seconds`
            # (5 min default) of "Starting up..." tile state.
            self.heartbeat.request_immediate_send()

        if pending is None:
            script = "\n".join([
                "M118 ============================================",
                "M118 Moongate: pair failed (Supabase unreachable).",
                "M118 Check internet and try MOONGATE_PAIR again.",
                "M118 ============================================",
            ])
        else:
            local_ip   = _get_local_ip()
            port_sfx   = "" if self.http_port == 80 else f":{self.http_port}"
            local_page = f"http://{local_ip}{port_sfx}/moongate-pair.html"

            logger.info("MOONGATE PAIR CODE: %s", pending.raw_token)
            logger.info("Pair page (LAN):  %s", local_page)

            # v0.4: the pair page is intentionally only reachable on LAN.
            # The tunnel-side moongate-pair.html sits behind the EdDSA
            # auth proxy and returns 401 to anyone without a valid token
            # - which a new user pairing for the first time doesn't have
            # yet. Initial pairing requires being on the same network as
            # the printer; after pairing, the app uses the tunnel for
            # remote access transparently and the user never sees the
            # pair URL again.
            ttl_min = int(self._config["enrollment_ttl_seconds"]) // 60
            lines = [
                "M118 ==========================================",
                "M118 Moongate pairing",
                "M118 ==========================================",
                "M118 RECOMMENDED - Scan the QR code.",
                "M118 Open this URL on a PC, tablet, or",
                "M118 another phone:",
                f"M118   {local_page}",
                "M118 then scan it with the Moongate app",
                "M118 (Add Printer > Scan QR code).",
                "M118 ==========================================",
                "M118 ALTERNATIVE - GATE code. Type it in the",
                "M118 app: Add Printer > GATE code field.",
                f"M118   {pending.raw_token}",
                "M118 DO NOT SHARE this code.",
                "M118 If shared by accident: MOONGATE_RESET_OWNER",
                "M118 ==========================================",
                f"M118 Code expires in {ttl_min} minutes.",
            ]
            script = "\n".join(lines)

        try:
            klippy_apis: Any = self.server.lookup_component("klippy_apis")
            await klippy_apis.run_gcode(script)
        except Exception as exc:
            logger.error("run_gcode failed: %s", exc)

    async def _klipper_pair_lan(self) -> None:
        """MOONGATE_PAIR in LAN-only mode: no cloud, no GATE code. Print the
        pair-page URL (scan the QR) and the direct LAN address (manual add)."""
        local_ip = _get_local_ip()
        if not local_ip or local_ip == "localhost":
            script = "\n".join([
                "M118 ==========================================",
                "M118 Moongate LAN-only: could not find the Pi's LAN IP.",
                "M118 Check the network, then try MOONGATE_PAIR again.",
                "M118 ==========================================",
            ])
        else:
            port_sfx   = "" if self.http_port == 80 else f":{self.http_port}"
            local_page = f"http://{local_ip}{port_sfx}/moongate-pair.html"
            lan_addr   = f"http://{local_ip}{port_sfx}"
            logger.info("MOONGATE LAN-only pair page: %s", local_page)
            script = "\n".join([
                "M118 ==========================================",
                "M118 Moongate LAN-only (no tunnel, no cloud)",
                "M118 ==========================================",
                "M118 RECOMMENDED - Scan the QR code.",
                "M118 Open this URL on a PC, tablet, or",
                "M118 another phone:",
                f"M118   {local_page}",
                "M118 then scan it with the Moongate app",
                "M118 (Add Printer > Scan QR code).",
                "M118 ==========================================",
                "M118 ALTERNATIVE - Add Printer > Direct",
                "M118 (LAN/VPN), enter this address:",
                f"M118   {lan_addr}",
                "M118 ==========================================",
                "M118 Your phone must be on this LAN / your VPN.",
            ])
        try:
            klippy_apis: Any = self.server.lookup_component("klippy_apis")
            await klippy_apis.run_gcode(script)
        except Exception as exc:
            logger.error("run_gcode failed: %s", exc)

    async def _klipper_reset_owner(self) -> None:
        """MOONGATE_RESET_OWNER macro entry point. Wipes local owner binding
        AND attempts a Pi-signed force-release of the cloud row so a fresh
        app install (new anon UID) can re-pair without bouncing off
        'already_paired'. Closes the v0.3.1 un-pair gap."""
        prior_pid = self.owner.printer_id[:8] if self.owner else None
        had_owner, cloud_status = await self._do_factory_reset()

        await asyncio.sleep(0.3)
        if had_owner:
            local_msg = f"M118 Moongate: owner state wiped (was {prior_pid}…)"
        else:
            local_msg = "M118 Moongate: no owner state (already unpaired)"
        cloud_msg = self._cloud_status_m118(cloud_status)
        script = "\n".join([
            "M118 ============================================",
            local_msg,
            cloud_msg,
            "M118 Run MOONGATE_PAIR to re-pair.",
            "M118 ============================================",
        ])
        try:
            klippy_apis: Any = self.server.lookup_component("klippy_apis")
            await klippy_apis.run_gcode(script)
        except Exception as exc:
            logger.error("run_gcode failed: %s", exc)

    async def _klipper_status(self) -> None:
        """MOONGATE_STATUS macro entry point (v0.6.23, a user ask): the two
        questions support always asks first - can this printer talk to the
        cloud database, and does its public tunnel actually answer? - checked
        LIVE and printed to the console. The tunnel check is the watchdog's
        own probe; the database check is a real signed heartbeat, which also
        freshens the cloud row - a diagnosis that heals staleness for free."""
        klippy_apis: Any = self.server.lookup_component("klippy_apis")

        async def _say(script: str) -> None:
            try:
                await klippy_apis.run_gcode(script)
            except Exception as exc:
                logger.error("run_gcode failed: %s", exc)

        banner = "M118 ============================================"
        title  = f"M118 Moongate status (plugin {MOONGATE_PLUGIN_VERSION})"
        if self.lan_only:
            port_sfx = "" if self.http_port == 80 else f":{self.http_port}"
            await _say("\n".join([
                banner, title,
                "M118 Mode: LAN-only - no cloud, no tunnel,",
                "M118 by design. The app connects directly:",
                f"M118   http://{_get_local_ip()}{port_sfx}",
                banner,
            ]))
            return
        if self._plugin_error is not None:
            await _say("\n".join([
                banner, title,
                "M118 Mode: cloud - BROKEN: missing Python deps.",
                f"M118 {self._plugin_error}",
                banner,
            ]))
            return

        await _say("M118 Moongate: checking cloud + tunnel (a few seconds)...")

        tunnel = _get_tunnel_url()
        # Database half. With a tunnel URL: a real signed heartbeat - the
        # authoritative answer (row state, clock skew, and it freshens
        # last_seen). Without one there is nothing safe to send (a
        # placeholder URL would overwrite the row's stored URL), so just
        # prove the Edge Function answers at all: an empty POST is rejected
        # with a 4xx by validation, which is exactly "reachable".
        if tunnel:
            ts        = int(time.time())
            pk_b64    = self.device.public_key_b64
            canonical = (
                f"moongate-heartbeat\n{pk_b64}\n{tunnel}\n{ts}".encode())
            hb_status, hb_body = self.sb.heartbeat(
                pk_b64, tunnel, ts, self.device.sign_b64(canonical))
            db_dead  = hb_status == 0
            db_lines = describe_db_check(
                hb_status, hb_body, self.sb.clock_skew_seconds(),
                paired=self.owner is not None)
            if self.sb.heartbeat_url:
                db_lines.append(
                    "Heartbeat route: Cloudflare Worker"
                    f" ({self.sb.heartbeat_fallbacks} fallbacks to Supabase)")
            if hb_status in (200, 204) and self.heartbeat is not None \
                    and self.heartbeat.dormant:
                # The row is back but the loop sits on the 6-hourly dormant
                # pulse - wake it through the public poke so its own
                # bookkeeping (not ours) clears the orphan state.
                self.heartbeat.request_immediate_send()
        else:
            probe_status, probe_body = self.sb._post("/printer-heartbeat", {})
            db_dead = probe_status == 0
            if db_dead:
                err = probe_body.get("error", "network error")
                db_lines = [f"Cloud database: UNREACHABLE - {err}"]
            else:
                db_lines = [
                    "Cloud database: reachable (function answered",
                    f"HTTP {probe_status}) - but no heartbeat is possible",
                    "until the tunnel publishes a URL.",
                ]

        # Tunnel half - the watchdog's own probe, read-only. Its verdict is
        # deliberately NOT fed into the watchdog's state machine: diagnosis
        # observes; only the heartbeat-success anchor decides.
        t_status, t_error = (None, None)
        if tunnel:
            t_status, t_error = _probe_tunnel(tunnel)
        wd_snapshot = (self.tunnel_watchdog.snapshot()
                       if self.tunnel_watchdog else None)
        tunnel_lines = describe_tunnel_check(
            tunnel, t_status, t_error, wd_snapshot, time.time())

        mode = "M118 Mode: cloud" + (
            " (paired)" if self.owner else " (NOT PAIRED)")
        report = [banner, title, mode]
        report += [f"M118 {ln}" for ln in db_lines]
        report += [f"M118 {ln}" for ln in tunnel_lines]
        tunnel_dead = (not tunnel
                       or classify_probe(t_status, t_error) == "dead")
        if db_dead and tunnel_dead:
            report.append(f"M118 {COOKED_LINE}")
        report.append(banner)
        await _say("\n".join(report))

    async def _klipper_notify(self, message: str = "") -> None:
        """MOONGATE_NOTIFY macro entry point (v0.6.25, a user ask): push a
        custom notification to the owner's phone(s) from any gcode - slicer
        end-gcode, filament-runout handlers, timelapse hooks. The text is the
        macro's MSG param, sanitised and capped; sends are rate-limited so a
        macro stuck in a loop can't hose the phone (or the meter).

        v0.6.26: iPhones get the message as a push; Android has no push path,
        so its foreground notification service polls /status instead and
        alerts on a fresh `last_notify` seq while it is watching. Every
        accepted message is recorded there BEFORE the push is attempted, so
        a cloud hiccup can't hide it from a phone on the LAN."""
        klippy_apis: Any = self.server.lookup_component("klippy_apis")

        async def _say(line: str) -> None:
            try:
                await klippy_apis.run_gcode(f"M118 {line}")
            except Exception as exc:
                logger.error("run_gcode failed: %s", exc)

        text = _notify_text(message)
        if not text:
            await _say('Moongate: nothing to send - use MOONGATE_NOTIFY MSG="your text".')
            return
        now = time.monotonic()
        if self._notify_last is not None and now - self._notify_last < 10.0:
            await _say("Moongate: notification skipped - at most one send per 10 s.")
            return
        self._notify_last = now
        self._last_notify = _next_notify(self._last_notify, text, int(time.time()))
        if self.watcher is None:
            if self.lan_only:
                # Direct-mode printers sit outside the app's Android alert
                # service today (it skips lanOnly printers) - say so rather
                # than promise an alert that can't arrive.
                await _say("Moongate: LAN-only mode has no push path - "
                           "message kept in /status only.")
            else:
                await _say("Moongate: no cloud push (see moonraker.log) - "
                           "message kept for the Android app.")
            return
        loop = asyncio.get_event_loop()
        ok = await loop.run_in_executor(
            None, self.watcher._send_event, "custom", text)
        await _say("Moongate: notification sent."
                   if ok else
                   "Moongate: push NOT sent (see moonraker.log) - "
                   "message kept for the Android app.")


    # ── Temperature watches (v0.6.27) ─────────────────────────────────────────

    def _temp_watch_load(self) -> dict:
        try:
            if not self._temp_watch_file.exists():
                return {}
            raw = json.loads(self._temp_watch_file.read_text(encoding="utf-8"))
        except Exception as exc:
            logger.warning("Moongate: temp_watches.json unreadable (%s) - starting empty", exc)
            return {}
        out: dict = {}
        if isinstance(raw, dict):
            for wid, w in raw.items():
                if (isinstance(w, dict) and isinstance(w.get("wait"), dict)
                        and w.get("wait") and isinstance(w.get("armed_ts"), (int, float))):
                    w["id"] = str(wid)
                    out[str(wid)] = w
        return out

    def _temp_watch_save(self) -> None:
        try:
            if self._temp_watches:
                self._temp_watch_file.write_text(
                    json.dumps(self._temp_watches, indent=1), encoding="utf-8")
            elif self._temp_watch_file.exists():
                self._temp_watch_file.unlink()
        except OSError as exc:
            logger.warning("Moongate: cannot write %s: %s", self._temp_watch_file, exc)

    def _temp_watch_ensure_loop(self) -> None:
        if not self._temp_watches or self._temp_watch_task is not None:
            return
        try:
            loop = asyncio.get_event_loop()
        except RuntimeError:
            return
        self._temp_watch_task = loop.create_task(self._temp_watch_loop())

    async def _temp_watch_loop(self) -> None:
        try:
            while self._temp_watches:
                try:
                    await self._temp_watch_tick()
                except asyncio.CancelledError:
                    raise
                except Exception as exc:
                    logger.warning("Moongate: temperature watch tick failed: %s", exc)
                await asyncio.sleep(TEMP_WATCH_POLL_S)
        except asyncio.CancelledError:
            pass
        finally:
            self._temp_watch_task = None

    async def _temp_watch_query(self, client: Any) -> Optional[dict]:
        """The status block every watch is judged against: print_stats plus
        every heater and the chamber sensor the /status discovery found."""
        from tornado.httpclient import HTTPRequest
        if not self._chamber_key_checked:
            self._chamber_key_checked = await self._discover_objects(client)
        query = "print_stats&heater_bed&extruder"
        if self._chamber_key:
            query += "&" + urllib.parse.quote(self._chamber_key, safe="")
        for key in self._extra_extruders:
            query += "&" + key
        req = HTTPRequest(
            f"http://127.0.0.1:{self._moonraker_port}/printer/objects/query?{query}",
            method="GET", request_timeout=5.0)
        try:
            resp = await client.fetch(req, raise_error=False)
            if resp.code != 200:
                return None
            data = json.loads(resp.body)
        except Exception as exc:
            logger.debug("Moongate: temp watch query failed: %s", exc)
            return None
        result = data.get("result", data) if isinstance(data, dict) else {}
        status = result.get("status") if isinstance(result, dict) else None
        return status if isinstance(status, dict) else None

    async def _temp_watch_tick(self) -> None:
        from tornado.httpclient import AsyncHTTPClient
        client = AsyncHTTPClient()
        status = await self._temp_watch_query(client)
        if status is None:
            return
        print_state = (status.get("print_stats") or {}).get("state")
        readings    = temp_watch_readings(status, self._chamber_key)
        now         = time.time()
        before      = json.dumps(self._temp_watches, sort_keys=True)
        for wid, w in list(self._temp_watches.items()):
            verdict = judge_temp_watch(w, readings, print_state, now)
            if verdict == "wait":
                continue
            self._temp_watches.pop(wid, None)
            if verdict == "cancel":
                logger.info("Moongate: temperature watch '%s' dropped", wid)
                continue
            started: Optional[bool] = None
            if w.get("then_start"):
                started = await self._temp_watch_start_print(client, w["then_start"], print_state)
            text = temp_watch_message(w, readings, now, started)
            logger.info("Moongate: temperature watch '%s' fired: %s", wid, text)
            await self._dispatch_notify(text)
        if json.dumps(self._temp_watches, sort_keys=True) != before:
            self._temp_watch_save()

    async def _temp_watch_start_print(self, client: Any, filename: str,
                                      print_state: Optional[str]) -> bool:
        """Start the queued file once the soak is done - ONLY if the printer
        is idle (someone may have started something else meanwhile)."""
        from tornado.httpclient import HTTPRequest
        if print_state not in ("standby", "complete", "cancelled", "error"):
            return False
        req = HTTPRequest(
            f"http://127.0.0.1:{self._moonraker_port}/printer/print/start"
            f"?filename={urllib.parse.quote(filename, safe='/')}",
            method="POST", body="{}",
            headers={"Content-Type": "application/json"}, request_timeout=10.0)
        try:
            resp = await client.fetch(req, raise_error=False)
        except Exception as exc:
            logger.warning("Moongate: print start after soak failed: %s", exc)
            return False
        if resp.code != 200:
            logger.warning("Moongate: print start after soak: Moonraker HTTP %s", resp.code)
            return False
        return True

    async def _temp_watch_set_heaters(self, targets: dict) -> None:
        """SET_HEATER_TEMPERATURE for each heater the app asked to preheat."""
        klippy_apis: Any = self.server.lookup_component("klippy_apis")
        for heater, target in targets.items():
            h = re.sub(r"[^A-Za-z0-9_ ]", "", str(heater))[:48]
            try:
                t = float(target)
            except (TypeError, ValueError):
                continue
            if not h or not (0 <= t <= 400):
                continue
            try:
                await klippy_apis.run_gcode(
                    f"SET_HEATER_TEMPERATURE HEATER={h} TARGET={round(t)}")
            except Exception as exc:
                logger.warning("Moongate: SET_HEATER_TEMPERATURE %s failed: %s", h, exc)

    async def _temp_watch_arm(self, wid: str, wait: dict, *, soak: int = 0,
                              msg: str = "", then_start: str = "",
                              after_print: bool = False, set_targets: Optional[dict] = None,
                              cooldown_delta: Optional[float] = None) -> dict:
        """Arm (or replace) the watch `wid`. The reading at this moment fixes
        each temperature's direction; a cool-down watch (`cooldown_delta`) is
        built from those readings instead - bed and chamber goals = now + delta,
        judged only after the print has run and ended."""
        from tornado.httpclient import AsyncHTTPClient
        client   = AsyncHTTPClient()
        status   = await self._temp_watch_query(client) or {}
        readings = temp_watch_readings(status, self._chamber_key)
        force: Optional[str] = None
        if cooldown_delta is not None:
            delta = max(0.0, min(float(cooldown_delta), 50.0))
            wait  = {}
            if "bed" in readings:
                wait["bed"] = round(readings["bed"][0] + delta, 1)
            if "chamber" in readings:
                wait["chamber"] = round(readings["chamber"][0] + delta, 1)
            force = "down"
            after_print = True
        if set_targets:
            await self._temp_watch_set_heaters(set_targets)
            force = "up"
        w = temp_watch_new(wid, wait, readings, soak=soak, msg=msg, then_start=then_start,
                           after_print=after_print, force_dir=force)
        if not w["wait"]:
            raise self.server.error("Nothing to wait for - give at least one temperature", 400)
        self._temp_watches[wid] = w
        self._temp_watch_save()
        self._temp_watch_ensure_loop()
        logger.info("Moongate: temperature watch '%s' armed: %s", wid, temp_watch_snapshot(w))
        return temp_watch_snapshot(w)

    def _temp_watch_cancel(self, wid: Optional[str] = None) -> int:
        if wid:
            n = 1 if self._temp_watches.pop(wid, None) is not None else 0
        else:
            n = len(self._temp_watches)
            self._temp_watches.clear()
        if n:
            self._temp_watch_save()
        return n

    async def _dispatch_notify(self, text: str) -> None:
        """Record + push one alert exactly as MOONGATE_NOTIFY does (no rate
        limit: a watch fires once). Also echoed to the console."""
        text = _notify_text(text)
        if not text:
            return
        self._last_notify = _next_notify(self._last_notify, text, int(time.time()))
        if self.watcher is not None:
            loop = asyncio.get_event_loop()
            await loop.run_in_executor(None, self.watcher._send_event, "custom", text)
        try:
            klippy_apis: Any = self.server.lookup_component("klippy_apis")
            await klippy_apis.run_gcode(f"M118 Moongate: {text}")
        except Exception as exc:
            logger.debug("M118 echo failed: %s", exc)

    async def _handle_temp_watch(self, webrequest: Any) -> dict:
        """GET = the live watches; POST = arm one (JSON body: id, wait {role:
        °C}, set {heater: °C} to preheat first, soak, msg, then_start,
        after_print, cooldown_delta); DELETE = cancel (id, or all)."""
        self._authenticate(webrequest)
        args   = webrequest.get_args()
        method = str(webrequest.get_action() or "GET").upper()
        if method == "GET":
            return {"watches": [temp_watch_snapshot(w) for w in self._temp_watches.values()]}
        wid = re.sub(r"[^a-z0-9_-]", "", str(args.get("id", "app")).lower())[:32] or "app"
        if method == "DELETE":
            n = self._temp_watch_cancel(wid if args.get("id") else None)
            return {"cancelled": n}
        wait = args.get("wait") or {}
        sets = args.get("set") or {}
        if not isinstance(wait, dict) or not isinstance(sets, dict):
            raise self.server.error("'wait' and 'set' must be objects", 400)
        try:
            wait = {str(k): float(v) for k, v in wait.items()}
        except (TypeError, ValueError):
            raise self.server.error("'wait' values must be numbers", 400)
        cooldown = args.get("cooldown_delta")
        try:
            cooldown_delta = float(cooldown) if cooldown not in (None, "") else None
            soak = int(args.get("soak") or 0)
        except (TypeError, ValueError):
            raise self.server.error("'soak' / 'cooldown_delta' must be numbers", 400)
        after = args.get("after_print")
        after_print = after is True or str(after).lower() in ("1", "true", "yes")
        snap = await self._temp_watch_arm(
            wid, wait, soak=soak, msg=str(args.get("msg") or ""),
            then_start=str(args.get("then_start") or ""), after_print=after_print,
            set_targets=sets or None, cooldown_delta=cooldown_delta)
        return {"armed": snap}

    async def _klipper_temp_notify(self, bed: Any = "", extruder: Any = "", chamber: Any = "",
                                   soak: Any = "", msg: Any = "", cancel: Any = "") -> None:
        """MOONGATE_TEMP_NOTIFY macro entry point (v0.6.27, a user ask): arm a
        temperature watch from any gcode - PRINT_END's "tell me when it has
        cooled", PRINT_START's heat soak - without blocking the queue."""
        klippy_apis: Any = self.server.lookup_component("klippy_apis")

        async def _say(line: str) -> None:
            try:
                await klippy_apis.run_gcode(f"M118 {line}")
            except Exception as exc:
                logger.error("run_gcode failed: %s", exc)

        p = parse_temp_notify_args(bed, extruder, chamber, soak, msg, cancel)
        if p["cancel"]:
            n = self._temp_watch_cancel("macro")
            await _say("Moongate: temperature watch cancelled." if n
                       else "Moongate: no temperature watch to cancel.")
            return
        if not p["wait"]:
            await _say('Moongate: nothing to wait for - use MOONGATE_TEMP_NOTIFY '
                       'BED=60 CHAMBER=40 SOAK=10 MSG="Soak done" (CANCEL=1 clears).')
            return
        try:
            snap = await self._temp_watch_arm("macro", p["wait"], soak=p["soak"], msg=p["msg"])
        except Exception as exc:
            await _say(f"Moongate: could not arm the temperature watch ({exc}).")
            return
        parts = []
        for role in sorted(snap["wait"], key=_temp_role_rank):
            arrow = "cooling to" if snap["dirs"].get(role) == "down" else "reaching"
            parts.append(f"{_temp_label(role)} {arrow} {round(snap['wait'][role])}°")
        line = "Moongate: will alert once " + " · ".join(parts)
        if snap["soak"]:
            line += f", then held {snap['soak']} min"
        await _say(line + ".")

    def _refresh_macros_cfg(self) -> None:
        """v0.6.27: install.sh writes moongate.cfg ONCE and the one-tap
        update never touches it, so macros added after a printer was
        installed (MOONGATE_STATUS in 0.6.23, MOONGATE_NOTIFY in 0.6.25,
        MOONGATE_TEMP_NOTIFY now) were
        missing until someone re-ran the installer. Append what is missing to
        an installer-managed moongate.cfg; Klipper picks it up on its next
        restart (/status says so meanwhile). A hand-edited file is left alone."""
        candidates: list = []
        try:
            data_path = (self.server.get_app_args() or {}).get("data_path")
            if data_path:
                candidates.append(Path(data_path) / "config" / "moongate.cfg")
        except Exception:
            pass
        candidates.append(Path.home() / "printer_data" / "config" / "moongate.cfg")
        candidates.append(Path.home() / "klipper_config" / "moongate.cfg")
        for cfg in candidates:
            try:
                if not cfg.is_file():
                    continue
                text = cfg.read_text(encoding="utf-8")
            except OSError:
                continue
            if "Managed by the Moongate installer" not in text:
                return
            missing = []
            if "[gcode_macro MOONGATE_STATUS]" not in text:
                missing.append(("MOONGATE_STATUS", STATUS_MACRO_CFG))
            if "[gcode_macro MOONGATE_NOTIFY]" not in text:
                missing.append(("MOONGATE_NOTIFY", NOTIFY_MACRO_CFG))
            if "[gcode_macro MOONGATE_TEMP_NOTIFY]" not in text:
                missing.append(("MOONGATE_TEMP_NOTIFY", TEMP_NOTIFY_MACRO_CFG))
            if not missing:
                return
            try:
                with cfg.open("a", encoding="utf-8") as fh:
                    for _name, block in missing:
                        fh.write("\n" + block.strip("\n") + "\n")
            except OSError as exc:
                logger.warning("Moongate: could not add macros to %s: %s", cfg, exc)
                return
            self._macros_added = [name for name, _ in missing]
            logger.info("Moongate: added %s to %s - restart Klipper to load them",
                        ", ".join(self._macros_added), cfg)
            return

    def _post_update_chores(self) -> None:
        """0.6.28: the no-sudo half of klipper-plugin/update.sh, run at every
        component load because Moonraker never runs that script (see the
        module comment above load_component). Each chore stands alone and
        is best effort; a failure is logged, never fatal."""
        here = Path(__file__)
        try:
            if ensure_moonraker_git_exclude(here):
                logger.info("Moongate: added /moonraker/components/%s to "
                            "Moonraker's .git/info/exclude - the Software "
                            "Update panel drops its 'untracked source files' "
                            "note at its next refresh", here.name)
        except Exception as exc:
            logger.warning("Moongate: could not update Moonraker's git "
                           "exclude: %s", exc)
        try:
            asvc = self._printer_data_dir() / "moonraker.asvc"
            unit = Path("/etc/systemd/system/moongate-tunnel.service")
            if ensure_asvc_entry(asvc, unit):
                now = self._allow_service_now("moongate-tunnel")
                logger.info("Moongate: added moongate-tunnel to %s - the tunnel "
                            "watchdog can self-heal %s", asvc,
                            "from now on" if now else
                            "from Moonraker's next restart")
        except Exception as exc:
            logger.warning("Moongate: could not update moonraker.asvc: %s", exc)
        try:
            src  = here.resolve().parent / "moongate-pair.html"
            home = Path.home()
            roots = [home / "mainsail", self._printer_data_dir() / "www",
                     home / "printer_data" / "www", home / "fluidd"]
            seen: list = []
            for root in roots:
                if root not in seen:
                    seen.append(root)
            for dest in refresh_pair_page(src, seen):
                logger.info("Moongate: refreshed %s", dest)
        except Exception as exc:
            logger.warning("Moongate: could not refresh the pairing page: %s",
                           exc)

    def _allow_service_now(self, name: str) -> bool:
        """Moonraker reads moonraker.asvc once, at startup - before this
        component wrote its line on a first run. Add the unit to the running
        machine component's list as well, so the watchdog is not refused
        until the next restart. The list is Moonraker-private, hence the
        guard: if it is not the plain list it has always been, do nothing
        and let the file take effect on the next restart."""
        try:
            machine: Any = self.server.lookup_component("machine")
            if machine.is_service_allowed(name):
                return True
            allowed = getattr(machine, "_allowed_services", None)
            if isinstance(allowed, list):
                allowed.append(name)
                return True
        except Exception:
            pass
        return False

    def _printer_data_dir(self) -> Path:
        """Moonraker's data path (printer_data), from its own arguments when
        it says, else the MainsailOS default."""
        try:
            data_path = (self.server.get_app_args() or {}).get("data_path")
            if data_path:
                return Path(data_path)
        except Exception:
            pass
        return Path.home() / "printer_data"

    async def _do_factory_reset(self) -> tuple[bool, int]:
        """Shared reset path used by the macro and the HTTP endpoint:
        wipe local owner.json + try to release the cloud row. Returns
        (had_owner_before, cloud_release_status). cloud_status is the
        HTTP code from the Pi-signed POST, with 0 meaning "network
        error / no answer at all"."""
        had_owner = self.owner is not None
        self._wipe_owner()
        # No cloud machinery (LAN-only or missing deps) - nothing to release.
        # Also fixes a lan_only wart: 0.6.16 still fired one outbound release
        # POST here despite the mode's zero-outbound-calls promise.
        if self.device is None:
            return had_owner, 0
        # urllib in SupabaseClient is sync; off-load to a thread so the
        # asyncio loop is free for other work (matters because the macro
        # runs inline on Moonraker's loop).
        loop = asyncio.get_event_loop()
        cloud_status = await loop.run_in_executor(None, self._release_in_cloud)
        return had_owner, cloud_status

    def _release_in_cloud(self) -> int:
        """Sign + POST a release request. Returns the HTTP status.
        0 means the request didn't reach Supabase at all (DNS, offline)."""
        ts        = int(time.time())
        pk_b64    = self.device.public_key_b64
        canonical = f"moongate-release\n{pk_b64}\n{ts}".encode()
        sig_b64   = self.device.sign_b64(canonical)

        status, body = self.sb.release_pi_signed(pk_b64, ts, sig_b64)
        if status == 200:
            logger.info("Cloud row released for pi_pubkey=%s...", pk_b64[:8])
        elif status == 0:
            logger.warning("Cloud release skipped: network unavailable (%s)", body)
        else:
            logger.warning("Cloud release returned HTTP %s: %s", status, body)
        return status

    @staticmethod
    def _cloud_status_m118(status: int) -> str:
        """Turn an HTTP status from _release_in_cloud into a one-line
        M118 message for the Mainsail console."""
        if status == 200:
            return "M118 Cloud row released."
        if status == 0:
            return "M118 Cloud release skipped - network unavailable."
        return f"M118 Cloud release failed - HTTP {status}."

    def _wipe_owner(self) -> None:
        self.owner = None
        try:
            if self._owner_file.exists():
                self._owner_file.unlink()
        except OSError as exc:
            logger.warning("Failed to delete %s: %s", self._owner_file, exc)
        # v0.4.4: stop advertising on mDNS when we lose owner state - the Pi
        # is no longer paired so it shouldn't be discoverable.
        self._remove_avahi_service()

    def _on_unpaired(self) -> None:
        """Heartbeat callback: server says printer is gone."""
        if self.owner is not None:
            logger.warning("Server has no record of this printer - wiping local owner state")
            self._wipe_owner()

    def _on_dormant(self, why: str) -> None:
        """Heartbeat callback: cloud contact just went dormant. Put a notice in
        the Klipper console (best effort - Klipper may be down or mid-restart)
        so someone standing at the printer knows why the app can't see it and
        how to bring it back; moonraker.log always carries the same message."""
        async def _notify() -> None:
            script = "\n".join([
                "M118 ============================================",
                f"M118 Moongate: this printer was {why},",
                "M118 so cloud contact is paused.",
                "M118 The printer itself is unaffected.",
                "M118 Run MOONGATE_PAIR to pair again.",
                "M118 ============================================",
            ])
            try:
                klippy_apis: Any = self.server.lookup_component("klippy_apis")
                await klippy_apis.run_gcode(script)
            except Exception as exc:
                logger.info("Dormant console notice skipped: %s", exc)
        try:
            asyncio.get_event_loop().create_task(_notify())
        except RuntimeError:
            pass

    # ── v0.4.4: Avahi mDNS advertisement ──────────────────────────────────────
    # See docs/v0.5-lan-discovery-design.md §6. The plugin owns the lifecycle
    # of /etc/avahi/services/moongate.service: it writes it on successful
    # owner bind (in _authenticate), removes it on _wipe_owner, and re-writes
    # it defensively at startup if owner.json exists but the service file
    # has gone missing (e.g. manual deletion, upgrade from pre-v0.4.4).
    # All file operations to /etc/avahi/services/ go through sudo with a
    # tightly-scoped sudoers entry installed by install.sh.

    def _write_avahi_service(self) -> None:
        """Install the Avahi service file. Idempotent. Best-effort -
        failures are logged but never interrupt pairing or polling."""
        if self.owner is None:
            return
        try:
            content = AVAHI_SERVICE_TEMPLATE.format(
                printer_id=self.owner.printer_id,
                http_port=self.http_port,
            )
            self._avahi_tmp_file.write_text(content)
            # `sudo -n` fails fast if the sudoers entry isn't in place
            # (e.g. plugin updated from pre-v0.4.4 without re-running
            # install.sh). 5 s timeout because we never want to block
            # pairing on this.
            result = subprocess.run(
                ["sudo", "-n", "/bin/cp",
                 str(self._avahi_tmp_file), str(AVAHI_SERVICE_FILE)],
                check=False, capture_output=True, timeout=5,
            )
            if result.returncode == 0:
                logger.info(
                    "Avahi mDNS advertisement installed (printer_id=%s..., port=%s)",
                    self.owner.printer_id[:8], self.http_port,
                )
            else:
                # Most common cause: sudoers entry missing. Tell the user
                # how to fix without scaring them - pairing itself succeeded.
                logger.warning(
                    "Avahi mDNS advertisement skipped (re-run install.sh "
                    "to enable LAN discovery from the v0.5+ app): %s",
                    result.stderr.decode(errors="replace").strip()
                    or f"exit {result.returncode}",
                )
        except (OSError, subprocess.SubprocessError) as exc:
            logger.warning("Failed to write Avahi service file: %s", exc)
        finally:
            try:
                self._avahi_tmp_file.unlink(missing_ok=True)
            except OSError:
                pass

    def _remove_avahi_service(self) -> None:
        """Remove the Avahi service file (best-effort; no-op if absent)."""
        if not AVAHI_SERVICE_FILE.exists():
            return
        try:
            result = subprocess.run(
                ["sudo", "-n", "/bin/rm", "-f", str(AVAHI_SERVICE_FILE)],
                check=False, capture_output=True, timeout=5,
            )
            if result.returncode == 0:
                logger.info("Avahi mDNS advertisement removed")
            else:
                logger.warning(
                    "Failed to remove Avahi service file: %s",
                    result.stderr.decode(errors="replace").strip()
                    or f"exit {result.returncode}",
                )
        except (OSError, subprocess.SubprocessError) as exc:
            logger.warning("Failed to remove Avahi service file: %s", exc)

    # ── Auth ──────────────────────────────────────────────────────────────────

    def _authenticate(self, webrequest: Any) -> TokenClaims:
        """Verify EdDSA token from ?mg_token= query param. Raises 401 on any
        failure. On first valid call when no owner is recorded, locks in the
        caller as the printer's permanent owner."""
        # LAN-only mode: there is no cloud, so no EdDSA tokens exist. The plugin
        # trusts the LAN exactly as Moonraker does - a request only reaches this
        # endpoint after clearing Moonraker's own trusted_clients gate. No token,
        # no owner binding. (_handle_status/_handle_control ignore the return, and
        # _handle_reset_owner is already token-free by the same reasoning.)
        if self.lan_only:
            return _LAN_ONLY_CLAIMS

        if self.verifier is None:
            # Cloud mode configured but PyJWT/cryptography are missing: no
            # token can ever verify, so say why instead of a bare 401.
            raise self.server.error(
                f"Moongate cloud mode unavailable: {self._plugin_error}", 503)

        args  = webrequest.get_args()
        token = args.get("mg_token", "")
        if not token:
            raise self.server.error("Authorization token required", 401)

        # The stored owner's printer_id normally pins this Pi: a validly-signed
        # token for any OTHER printer_id is refused, so a token minted for a
        # different printer can never re-bind us. The one legitimate way a NEW
        # printer_id appears for this same Pi is a deliberate re-pair that
        # re-enrolled us under a fresh cloud row (the old row was released /
        # recreated, so the cloud id changed). That only happens while a pairing
        # session the user just started on the LAN/console is live - during that
        # window we drop the pin so the new id can first-bind below. Outside
        # pairing the pin stands and an id mismatch is a hard 401.
        pairing = (self._pending is not None
                   and time.time() <= self._pending.expires_at)
        if pairing:
            expected_pid = None
        else:
            expected_pid = self.owner.printer_id if self.owner else None
        claims = self.verifier.verify(str(token), expected_pid)
        if claims is None:
            raise self.server.error("Invalid or expired token", 401)

        # Bind the owner on first contact, AND re-bind if a validly-signed token
        # presents a new owner ("sub") - a cloud ownership transfer such as a
        # backup restore on a fresh install - or a new printer_id from the
        # re-pair described above. The cloud only ever mints a valid, printer-
        # scoped token to the current owner, so the Pi follows the cloud rather
        # than refusing.
        if (self.owner is None
                or self.owner.owner_user_id != claims.sub
                or self.owner.printer_id != claims.printer_id):
            first_bind = self.owner is None
            self.owner = OwnerState(
                printer_id=claims.printer_id,
                owner_user_id=claims.sub,
                paired_at=time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            )
            try:
                self.owner.save(self._owner_file)
                logger.info("Owner %s: user=%s..., printer=%s...",
                            "bound" if first_bind else "re-bound",
                            claims.sub[:8], claims.printer_id[:8])
            except OSError as exc:
                logger.error("Failed to persist owner.json: %s", exc)
            # A pairing session (if one was active) has served its purpose now
            # that a valid token has bound - close it so the printer_id pin is
            # back in force on the very next poll.
            self._pending = None
            # The Pi is discoverable on the LAN only once it has a valid owner
            # (unpaired Pis are intentionally invisible on mDNS - see
            # docs/v0.5-lan-discovery-design.md §6.4). Idempotent on re-bind.
            self._write_avahi_service()
            # Poke a heartbeat so the cloud's last_seen / tunnel URL refresh
            # immediately: on first bind the app reached us over LAN before the
            # cloud knows our tunnel; on a transfer the new owner wants the
            # tunnel reported promptly too - instead of a "Starting up…" wait.
            self.heartbeat.request_immediate_send()
        return claims

    @staticmethod
    def _request_ip(webrequest: Any) -> str:
        """The requester's address as Moonraker reports it ('' when it does
        not say), with an IPv4-mapped IPv6 prefix removed."""
        ip = None
        for attr in ("ip_addr", "remote_ip", "_ip"):
            ip = getattr(webrequest, attr, None)
            if ip:
                break
        if not ip:
            return ""
        ip_str = str(ip)
        if ip_str.lower().startswith("::ffff:"):
            ip_str = ip_str[7:]
        return ip_str

    def _is_loopback_request(self, webrequest: Any) -> bool:
        """True iff the request reached Moonraker from this host itself. That
        is also where everything the auth proxy forwards arrives from (it
        drops the client-address headers), so a loopback caller says nothing
        about where the request really started."""
        ip_str = self._request_ip(webrequest)
        return ip_str in ("::1", "localhost") or ip_str.startswith("127.")

    def _is_lan_request(self, webrequest: Any) -> bool:
        """Heuristic: True iff the requester appears to be on the local LAN."""
        ip_str = self._request_ip(webrequest)
        if not ip_str:
            return False  # fail closed

        if ip_str in ("127.0.0.1", "::1", "localhost"):
            return True
        if ip_str.startswith(("10.", "192.168.")):
            return True
        if ip_str.startswith("172."):
            try:
                octet2 = int(ip_str.split(".")[1])
                if 16 <= octet2 <= 31:
                    return True
            except (ValueError, IndexError):
                pass
        if ip_str.startswith("169.254."):
            return True
        if ip_str.lower().startswith(("fc", "fd")):
            return True
        return False

    # ── Endpoint handlers ─────────────────────────────────────────────────────

    async def _handle_pair(self, webrequest: Any) -> dict:
        pending = self._start_pairing()
        if pending is None:
            if self.lan_only:
                msg = "Could not determine the Pi's LAN IP"
            elif self._plugin_error:
                msg = f"Moongate cloud mode unavailable: {self._plugin_error}"
            else:
                msg = "Supabase /enroll-prepare unreachable"
            raise self.server.error(msg, 502)
        return {
            "code":               pending.raw_token,
            "qr_payload":         pending.qr_payload,
            "local_url":          f"http://{_get_local_ip()}:{self.http_port}",
            "tunnel_url":         None if self.lan_only else _get_tunnel_url(),
            "lan_only":           self.lan_only,
            "expires_in_seconds": max(0, int(pending.expires_at - time.time())),
        }

    async def _handle_qr(self, webrequest: Any) -> dict:
        # LAN-only: the QR is static (LAN address), so serve it directly - no
        # pairing session required, the page shows it the moment it loads.
        if self.lan_only:
            qr = self._lan_qr_payload()
            if qr is None:
                raise self.server.error("Could not determine the Pi's LAN IP", 500)
            return {"qr_url": qr, "tunnel_url": None, "lan_only": True}
        if self._pending is None or time.time() > self._pending.expires_at:
            raise self.server.error("No active pairing session. Run MOONGATE_PAIR first.", 404)
        return {
            "qr_url":     self._pending.qr_payload,
            "tunnel_url": _get_tunnel_url(),
        }

    async def _handle_pair_page(self, webrequest: Any) -> dict:
        if self.lan_only:
            return {
                "qr_url":     self._lan_qr_payload(),
                "tunnel_url": None,
                "subdomain":  None,
                "local_ip":   _get_local_ip(),
                "ready":      True,
                "lan_only":   True,
            }
        tunnel_url = _get_tunnel_url()
        return {
            "qr_url":     self._pending.qr_payload if self._pending else None,
            "tunnel_url": tunnel_url,
            "subdomain":  _get_tunnel_subdomain(tunnel_url),
            "local_ip":   _get_local_ip(),
            "ready":      self._pending is not None,
        }

    async def _handle_status(self, webrequest: Any) -> dict:
        self._authenticate(webrequest)
        from tornado.httpclient import AsyncHTTPClient, HTTPRequest

        client = AsyncHTTPClient()
        if not self._chamber_key_checked:
            # Only mark done on success: a poll during Moonraker's own boot
            # (Klippy routes not registered yet) must not burn the one-shot
            # scan, or a mid-boot poller loses chamber + multi-toolhead
            # detection until the next Moonraker restart.
            self._chamber_key_checked = await self._discover_objects(client)

        # v0.6.30: the app names the chamber sensor it wants folded in
        # (`chamber=<object>`, held per printer by the app; `chamber=auto`
        # returns to the default pick). Only an object the printer really
        # lists is accepted, so a stale or mistyped name changes nothing; the
        # choice also becomes the chamber the temperature watches judge
        # against. An app older than v0.9.77 sends nothing and sees no change.
        self._apply_chamber_choice(webrequest.get_args().get("chamber"))

        query = "print_stats&heater_bed&extruder"
        if self._chamber_key:
            query += "&" + urllib.parse.quote(self._chamber_key, safe="")
        # Multi-toolhead: fold every extra hotend + the active tool + the
        # toolchanger into this one authenticated query, so the app gets the
        # whole multi-toolhead picture straight from /status and never needs its
        # own (transport-fragile) object queries to fill it in.
        for key in self._extra_extruders:
            query += "&" + key
        if self._extra_extruders or self._has_toolchanger:
            query += "&toolhead"
        if self._has_toolchanger:
            query += "&toolchanger"
        # v0.6.29: the filament unit's gate / lane state rides the same call.
        if self._has_mmu:
            query += "&mmu"
        for lane in self._afc_lanes:
            query += "&" + urllib.parse.quote(lane, safe="")

        req = HTTPRequest(
            f"http://127.0.0.1:{self._moonraker_port}/printer/objects/query?{query}",
            method="GET", request_timeout=5.0,
        )
        try:
            resp = await client.fetch(req, raise_error=False)
        except Exception as exc:
            raise self.server.error(f"Failed to reach Moonraker: {exc}", 500)
        if resp.code != 200:
            raise self.server.error(f"Moonraker query returned HTTP {resp.code}", 502)

        try:
            data = json.loads(resp.body)
        except (ValueError, TypeError):
            # Startup race, seen on COSMOS 2026-07-18: a file-serving
            # Moonraker can answer 200 with the web UI's HTML for a moment
            # before the Klippy API routes register. Retryable, so a clean
            # 503 instead of an uncaught-exception 500 in the log.
            raise self.server.error("Moonraker is still starting up", 503)
        result = data.get("result", data)
        result["tunnel_url"] = _get_tunnel_url()
        # Surface the Pi's LAN address so the app can prefer a direct LAN
        # call (with the same EdDSA token) when it's on the same network,
        # skipping the Cloudflare round-trip. Doesn't add port - app pairs
        # it with the configured http_port from its own knowledge.
        result["local_ip"]   = _get_local_ip()
        result["http_port"]  = self.http_port
        result["plugin_version"] = MOONGATE_PLUGIN_VERSION
        # v0.6.29: the filament loaded per tool (Happy Hare gates or AFC
        # lanes), for the viewer's Sliced / Loaded colour switch. [] when the
        # printer has neither, so the app shows no switch.
        result["filaments"] = build_filaments(result.get("status") or {})
        # v0.6.31: Moonraker's print queue (state + the first jobs), so the
        # app's tile and status card show "Up next" from this one call. None
        # when Moonraker does not answer in time; the app then shows nothing.
        result["job_queue"] = await self._job_queue_snapshot(client)
        # v0.6.32: every web interface this Pi serves ([{type, port}]), so
        # the app can offer Mainsail / Fluidd on the printer page. [] until
        # the first background probe lands and on a one-UI box, where the
        # app shows no switch.
        result["frontends"] = self._frontends_snapshot(client)
        # v0.6.26: the last MOONGATE_NOTIFY message {seq, ts, text} for the
        # Android app's poll-driven alerts (iPhones get the push instead).
        # None until a macro fires; the count restarts with the plugin
        # process, which the app treats as a silent re-baseline.
        result["last_notify"] = self._last_notify
        # v0.6.27: live temperature watches (the tile shows "Soaking · 12 min
        # left") and any macro appended to moongate.cfg that still needs a
        # Klipper restart to exist.
        result["temp_watches"] = [temp_watch_snapshot(w) for w in self._temp_watches.values()]
        result["macros_pending_restart"] = list(self._macros_added)
        # v0.6.16: advertises the remote self-update action, so the app's
        # update dialog knows to offer one-tap "Update now" instead of the
        # Mainsail instructions it shows for older plugins. v0.6.24: only
        # advertised where Moonraker's update manager really manages us -
        # a manual install used to get a button whose update died quietly
        # on the printer.
        await self._probe_self_update()
        result["plugin_can_self_update"] = self._can_self_update is True
        # v0.6.23: tunnel-watchdog heal history, so support can read "has this
        # tunnel been self-healing?" from the app's diagnostics without SSH.
        # None when disabled or LAN-only (no tunnel to watch).
        result["tunnel_watchdog"] = (
            self.tunnel_watchdog.snapshot() if self.tunnel_watchdog else None)

        webcam = await self._get_webcam_info(client)
        result["webcam_snapshot_path"]   = webcam["snapshot_path"]
        result["webcam_flip_horizontal"] = webcam["flip_horizontal"]
        result["webcam_flip_vertical"]   = webcam["flip_vertical"]
        result["webcam_rotation"]        = webcam["rotation"]
        result["webcam_target_fps"]      = webcam["target_fps"]
        # Absolute URL of a camera that lives on another device on the LAN
        # (e.g. an old phone used as a webcam), read from Mainsail's webcam
        # config; None for the normal Pi-served camera. The app auto-uses it
        # - directly on LAN, or through the /mg-extcam proxy when remote.
        result["webcam_stream_external"]   = webcam["stream_external"]
        result["webcam_snapshot_external"] = webcam["snapshot_external"]
        # v0.6.22: the FULL camera list (same normalised shape per entry).
        # The flat webcam_* fields above stay the first camera so older
        # apps keep working; a 0.9.59+ app prefers this list and shows its
        # dashboard camera switcher when there's more than one entry.
        result["webcams"] = webcam["webcams"]
        return result

    async def _handle_control(self, webrequest: Any) -> dict:
        self._authenticate(webrequest)
        from tornado.httpclient import AsyncHTTPClient, HTTPRequest

        args   = webrequest.get_args()
        action = str(args.get("action", "")).strip()
        # v0.6.16: one-tap plugin self-update (the app's dashboard badge).
        # Not part of the pass-through map below because it talks to the
        # update manager and must not wait for completion - Moonraker
        # restarts at the end of the update, which would kill a waited-on
        # response anyway.
        if action == "update_plugin":
            return await self._handle_update_plugin()
        action_map = {
            "pause":             "/printer/print/pause",
            "resume":            "/printer/print/resume",
            "cancel":            "/printer/print/cancel",
            "emergency_stop":    "/printer/emergency_stop",
            "firmware_restart":  "/printer/firmware_restart",
        }
        if action not in action_map:
            raise self.server.error(
                f"Unknown action '{action}'. Valid: {list(action_map)}", 400
            )

        client = AsyncHTTPClient()
        req    = HTTPRequest(
            f"http://127.0.0.1:{self._moonraker_port}{action_map[action]}",
            method="POST", body="{}",
            headers={"Content-Type": "application/json"},
            request_timeout=10.0,
        )
        try:
            resp = await client.fetch(req, raise_error=False)
        except Exception as exc:
            raise self.server.error(f"Failed to reach Moonraker: {exc}", 500)
        if resp.code not in (200, 204):
            raise self.server.error(
                f"Moonraker returned HTTP {resp.code} for '{action}'", 502
            )
        return {"action": action, "ok": True}

    async def _probe_self_update(self) -> None:
        """Resolve _can_self_update once, from Moonraker's own answer.

        A definitive answer is cached for the process lifetime; indeterminate
        ones (Moonraker still starting, transport blip) retry on later polls,
        at most once a minute, so a slow boot never wedges the field at a
        guess. Runs on the /status path, so by the time a human opens the
        update dialog the answer has long settled."""
        if self._can_self_update is not None:
            return
        now = time.monotonic()
        if now - self._self_update_probe_at < 60.0:
            return
        self._self_update_probe_at = now
        from tornado.httpclient import AsyncHTTPClient, HTTPRequest
        try:
            resp = await AsyncHTTPClient().fetch(HTTPRequest(
                f"http://127.0.0.1:{self._moonraker_port}/machine/update/status?refresh=false",
                method="GET", request_timeout=3.0,
            ), raise_error=False)
            self._can_self_update = _self_update_decision(resp.code, resp.body)
        except Exception as exc:
            logger.debug("Self-update probe failed: %s", exc)
        if self._can_self_update is False:
            logger.info(
                "Moongate is not managed by Moonraker's update manager - "
                "one-tap update disabled. Manual installs update by "
                "re-copying the plugin file (docs/third-party-printers.md).")

    async def _handle_update_plugin(self) -> dict:
        """One-tap plugin self-update (v0.6.16, driven by the app's dashboard
        update badge; caller already authenticated by _handle_control).

        Refuses while a print is running or paused: the update ends in a
        Moonraker restart, and although Klipper keeps printing through one,
        there is no reason to gamble mid-print.

        Fires Moonraker's own update manager - POST
        /machine/update/client?name=moongate, the same route used to update
        the RatRig remotely on 2026-07-10 (the plain /machine/update/update
        404s on Moonraker v0.10) - and returns immediately: waiting would be
        pointless because the restart kills the connection anyway. The app
        watches plugin_version on its normal /status polls to see the update
        land, which is also what clears its badge.

        v0.6.24: refuses cleanly when the update manager doesn't manage us
        (manual install) - /status no longer advertises the action there, but
        an app that cached an old answer deserves an honest error rather than
        a fire-and-forget POST that dies quietly on the printer. An
        indeterminate probe proceeds: the POST logs its own outcome and can't
        hurt an idle stack."""
        from tornado.httpclient import AsyncHTTPClient, HTTPRequest

        await self._probe_self_update()
        if self._can_self_update is False:
            raise self.server.error(
                "This install isn't managed by Moonraker's update manager - "
                "update it manually (docs/third-party-printers.md)", 409)

        state = None
        try:
            client = AsyncHTTPClient()
            resp = await client.fetch(HTTPRequest(
                f"http://127.0.0.1:{self._moonraker_port}/printer/objects/query?print_stats",
                method="GET", request_timeout=3.0,
            ), raise_error=False)
            if resp.code == 200:
                ps = json.loads(resp.body).get("result", {}).get("status", {})
                state = (ps.get("print_stats") or {}).get("state")
        except Exception as exc:
            # Klipper down or slow is fine - an update can't hurt an idle
            # stack, so only a POSITIVE "printing" answer blocks.
            logger.debug("update_plugin print-state check skipped: %s", exc)
        if state in ("printing", "paused"):
            raise self.server.error(
                "Printer is mid-print - update after it finishes", 409)

        async def _fire() -> None:
            try:
                resp = await AsyncHTTPClient().fetch(HTTPRequest(
                    f"http://127.0.0.1:{self._moonraker_port}/machine/update/client?name=moongate",
                    method="POST", body=b"", request_timeout=300.0,
                ), raise_error=False)
                logger.info("Plugin self-update finished: HTTP %s", resp.code)
            except Exception as exc:
                # Expected when the update restarts Moonraker mid-request.
                logger.info("Plugin self-update request ended: %s", exc)

        asyncio.get_event_loop().create_task(_fire())
        logger.info("Plugin self-update started from the app")
        return {"update": "started", "ok": True}

    async def _handle_reset_owner(self, webrequest: Any) -> dict:
        """LAN-only owner reset (no token required by design; LAN access is
        a stronger signal than a JWT for recovery). Same semantics as the
        MOONGATE_RESET_OWNER macro: wipes local owner.json AND attempts
        a Pi-signed force-release of the cloud row.

        0.6.33: the caller must be ANOTHER device on the LAN. A loopback
        caller is refused, because requests the auth proxy forwards reach
        Moonraker from loopback too. On the Pi itself, use the macro."""
        if (self._is_loopback_request(webrequest)
                or not self._is_lan_request(webrequest)):
            raise self.server.error(
                "Reset must be triggered from another device on the local "
                "network, or with MOONGATE_RESET_OWNER in the console", 403)
        had_owner, cloud_status = await self._do_factory_reset()
        return {
            "ok":           True,
            "had_owner":    had_owner,
            "cloud_status": cloud_status,
        }

    # ── Webcam + chamber discovery (kept from v0.2.x) ─────────────────────────

    async def _get_webcam_info(self, client: Any) -> dict:
        # Not a staticmethod since v0.6.17: the fetch below needs the
        # instance's resolved Moonraker port. Per-camera normalisation lives
        # in the module-level _webcam_entry/_webcam_entries helpers (v0.6.22)
        # so the stdlib tests can hit it without Moonraker or tornado.
        from tornado.httpclient import HTTPRequest
        _defaults = {
            "snapshot_path":     "/webcam/?action=snapshot",
            "flip_horizontal":   False,
            "flip_vertical":     False,
            "rotation":          0,
            "target_fps":        15,
            "stream_external":   None,
            "snapshot_external": None,
            "webcams":           [],
        }

        try:
            req = HTTPRequest(
                f"http://127.0.0.1:{self._moonraker_port}/server/webcams/list",
                method="GET", request_timeout=2.0,
            )
            resp = await client.fetch(req, raise_error=False)
            if resp.code != 200:
                return _defaults
            data    = json.loads(resp.body)
            entries = _webcam_entries(
                data.get("result", {}).get("webcams", []))
            if not entries:
                return _defaults
            # The flat single-camera fields mirror the FIRST enabled entry -
            # the pre-0.6.22 shape, and what pre-multicam apps keep reading.
            first = entries[0]
            info  = {k: first[k] for k in (
                "snapshot_path", "flip_horizontal", "flip_vertical",
                "rotation", "target_fps", "stream_external",
                "snapshot_external",
            )}
            info["webcams"] = entries
            return info
        except Exception:
            return _defaults

    async def _job_queue_snapshot(self, client: Any) -> Optional[dict]:
        """v0.6.31: one local GET of Moonraker's /server/job_queue/status,
        folded by build_job_queue(). The [job_queue] automatic_transition
        flag comes straight from the component (its `automatic` attribute),
        None when the component or the attribute is not there."""
        from tornado.httpclient import HTTPRequest
        automatic: Optional[bool] = None
        try:
            jq = self.server.lookup_component("job_queue", None)
            flag = getattr(jq, "automatic", None)
            if isinstance(flag, bool):
                automatic = flag
        except Exception:
            pass
        try:
            req = HTTPRequest(
                f"http://127.0.0.1:{self._moonraker_port}/server/job_queue/status",
                method="GET", request_timeout=2.0,
            )
            resp = await client.fetch(req, raise_error=False)
            if resp.code != 200:
                return None
            answer = json.loads(resp.body).get("result")
            return build_job_queue(answer, automatic)
        except Exception:
            return None

    def _frontends_snapshot(self, client: Any) -> list:
        """v0.6.32: the cached `frontends` list for /status. A stale cache
        (older than FRONTEND_REFRESH_SECONDS, or never filled) starts ONE
        background probe; the poll that triggered it still answers at once
        with what is known, so a status call never waits on the probe."""
        stale = (time.monotonic() - self._frontends_at) > FRONTEND_REFRESH_SECONDS
        if stale and (self._frontends_task is None or self._frontends_task.done()):
            self._frontends_task = asyncio.ensure_future(
                self._refresh_frontends(client))
        return list(self._frontends)

    async def _refresh_frontends(self, client: Any) -> None:
        """Probe every candidate port on localhost in parallel (2 s each, a
        closed port refuses at once) and classify the page each serves. The
        result replaces the cache and, when it changed, frontends.json, which
        the auth proxy re-reads by mtime like owner.json."""
        from tornado.httpclient import HTTPRequest

        ports = frontend_probe_ports(
            self.http_port, self._moonraker_port, nginx_listen_ports())

        async def probe(port: int) -> tuple:
            try:
                req = HTTPRequest(
                    f"http://127.0.0.1:{port}/", method="GET",
                    connect_timeout=1.0, request_timeout=2.0,
                )
                resp = await client.fetch(req, raise_error=False)
                if resp.code != 200 or not resp.body:
                    return (port, None)
                head = resp.body[:65536].decode("utf-8", "replace")
                return (port, classify_frontend(head))
            except Exception:
                return (port, None)

        try:
            found = await asyncio.gather(*(probe(p) for p in ports))
        except Exception as exc:
            logger.debug("frontend probe failed: %s", exc)
            found = []
        frontends = pick_frontends(found)
        self._frontends_at = time.monotonic()
        if frontends == self._frontends and self._frontends_file.exists():
            return
        self._frontends = frontends
        logger.info("Moongate: web interfaces: %s",
                    ", ".join(f"{f['type']}:{f['port']}" for f in frontends) or "none found")
        try:
            tmp = self._frontends_file.with_suffix(".json.tmp")
            tmp.write_text(json.dumps(
                {"frontends": frontends, "updated": int(time.time())}))
            tmp.replace(self._frontends_file)
        except OSError as exc:
            logger.warning("Moongate: could not write %s: %s",
                           self._frontends_file, exc)

    @property
    def _chamber_key(self) -> Optional[str]:
        """The chamber sensor /status folds in and the temperature watches
        read: the app's choice when it has made one, else discovery's default."""
        return self._chamber_pick or self._chamber_auto

    def _apply_chamber_choice(self, want: Any) -> None:
        """v0.6.30: take the app's `chamber=` choice from a /status call.
        "auto" (or "") clears it; any other value must be one of the printer's
        temperature objects or it is ignored. Logged only when it changes."""
        if want is None:
            return
        want = str(want).strip()
        if want in ("", "auto"):
            new: Optional[str] = None
        elif want in self._temp_objects:
            new = want
        else:
            return
        if new != self._chamber_pick:
            self._chamber_pick = new
            logger.info("Moongate: chamber sensor set by the app: %s",
                        new or f"auto ({self._chamber_auto})")

    async def _discover_objects(self, client: Any) -> bool:
        """One-shot scan of Moonraker's object list for the chamber sensor,
        any extra hotends (extruder1, extruder2, ... on an IDEX / tool
        changer) and whether this is a klipper-toolchanger. The results are
        folded into the /status query so a multi-toolhead printer's extra
        hotends + active tool ride the single authenticated /status call,
        instead of the app having to make its own (transport-fragile) queries.

        Returns True when the scan actually ran (the caller then stops
        re-trying); False when Moonraker/Klippy wasn't ready to answer."""
        from tornado.httpclient import HTTPRequest
        try:
            req = HTTPRequest(
                f"http://127.0.0.1:{self._moonraker_port}/printer/objects/list",
                method="GET", request_timeout=2.0,
            )
            resp = await client.fetch(req, raise_error=False)
            if resp.code != 200:
                return False
            objects = json.loads(resp.body).get("result", {}).get("objects", [])
            # v0.6.30: the default chamber pick prefers the object named exactly
            # "chamber" (the app's rule); the app can override it per printer
            # through /status?chamber=<object> (see _handle_status).
            self._temp_objects = temperature_objects(objects)
            self._chamber_auto = pick_chamber_key(objects)
            if self._chamber_auto:
                logger.info("Moongate: chamber sensor detected: '%s'", self._chamber_auto)
            # Extra hotends: Klipper names them extruder1, extruder2, ... (the
            # bare `extruder` is T0 and is always queried; an `extruder_stepper
            # <name>` helper carries a space, so the isdigit() check skips it).
            extra = [o for o in objects
                     if o.startswith("extruder") and o[8:].isdigit()]
            extra.sort(key=lambda o: int(o[8:]))
            self._extra_extruders = extra
            self._has_toolchanger = "toolchanger" in objects
            if extra or self._has_toolchanger:
                logger.info(
                    "Moongate: multi-toolhead detected (extras=%s toolchanger=%s)",
                    extra, self._has_toolchanger)
            # v0.6.29: what filament is LOADED where, for the app's G-code
            # viewer (its Colour view's Sliced / Loaded switch). Happy Hare
            # is one `mmu` object with per-gate lists; AFC is one object per
            # lane ("AFC_lane lane1", older installs "AFC_stepper lane1").
            self._has_mmu = "mmu" in objects
            self._afc_lanes = sorted(
                o for o in objects
                if o.startswith("AFC_lane ") or o.startswith("AFC_stepper "))
            if self._has_mmu or self._afc_lanes:
                logger.info("Moongate: filament unit detected (mmu=%s afc_lanes=%s)",
                            self._has_mmu, self._afc_lanes)
            return True
        except Exception:
            return False
