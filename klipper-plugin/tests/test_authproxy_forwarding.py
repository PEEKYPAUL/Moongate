#!/usr/bin/env python3
"""v0.6.33: what the auth proxy passes upstream.

  - The access token in the query string (`mg_token`) is consumed by the
    proxy. Only the plugin's own endpoints under /server/moongate/ still get
    it; every other forwarded URL has it removed, so it stays out of the web
    server's access log. Everything else in the URL is forwarded exactly as
    before this change.
  - Headers that name the client's address (X-Forwarded-For, X-Real-IP,
    Forwarded) are never forwarded, so upstream sees every proxied request as
    coming from this host - whatever the client claims.

Unlike the other suites this one needs aiohttp (the proxy's own dependency);
it skips cleanly where that is missing. Run it with Moonraker's Python on a
Pi, or any environment that has aiohttp:

    python3 klipper-plugin/tests/test_authproxy_forwarding.py
"""

import os
import sys
from pathlib import Path

PLUGIN_DIR = Path(__file__).resolve().parents[1]

try:
    from aiohttp.test_utils import make_mocked_request
except ImportError:
    print("SKIP: aiohttp is not installed in this Python")
    sys.exit(0)

os.environ["MG_PLUGIN_DIR"] = str(PLUGIN_DIR)
sys.path.insert(0, str(PLUGIN_DIR))
import moongate_authproxy as proxy  # noqa: E402  (after the path setup)

PASS = 0
FAIL = 0


def check(label, got, want):
    global PASS, FAIL
    if got == want:
        PASS += 1
        print(f"  ok: {label}")
    else:
        FAIL += 1
        print(f"FAIL: {label}: got {got!r}, want {want!r}")


def upstream(path_qs):
    return proxy._upstream_path_qs(make_mocked_request("GET", path_qs))


def before_this_change(path_qs):
    """What the proxy forwarded before 0.6.33 for the same URL."""
    return make_mocked_request("GET", path_qs).rel_url.path_qs


# ── The token is removed from everything that is not the plugin's ───────────

check("snapshot URL",
      upstream("/webcam/?action=snapshot&mg_token=aaa.bbb.ccc"),
      "/webcam/?action=snapshot")
check("token as the only parameter -> no query string left",
      upstream("/webcam/?mg_token=aaa.bbb.ccc"), "/webcam/")
check("token first",
      upstream("/webcam/?mg_token=t&action=stream"), "/webcam/?action=stream")
check("token in the middle, valueless parameters kept in order",
      upstream("/printer/objects/query?print_stats&mg_token=t&toolhead"),
      "/printer/objects/query?print_stats&toolhead")
check("websocket upgrade", upstream("/websocket?mg_token=t"), "/websocket")
check("percent-encoded parameter name",
      upstream("/x?mg%5Ftoken=t&a=1"), "/x?a=1")
check("repeated token parameters all go",
      upstream("/x?mg_token=a&b=2&mg_token=c"), "/x?b=2")

# ── The plugin's own endpoints still receive it ─────────────────────────────

for url in ("/server/moongate/status?mg_token=t",
            "/server/moongate/control?mg_token=t&action=pause",
            "/server/moongate/temp-watch?mg_token=t"):
    check(f"kept for {url.split('?')[0]}", upstream(url), before_this_change(url))

# ── Nothing else about a URL changes ────────────────────────────────────────

UNTOUCHED = (
    "/",
    "/index.html",
    "/server/info",
    "/server/files/metadata?filename=folder/a%20b.gcode",
    "/server/files/metadata?filename=a%26b%3Dc%2Bd.gcode",
    "/server/history/list?limit=500&order=desc",
    "/printer/objects/query?print_stats&toolhead=position",
    "/x?a=mg_token",                # a VALUE that happens to say mg_token
    "/x?xmg_token=1&mg_tokens=2",   # look-alike names
    "/x?a=1&&b=2",
    "/webcam/?action=stream",
)
for url in UNTOUCHED:
    check(f"unchanged: {url}", upstream(url), before_this_change(url))

# With the token present, the rest is byte for byte what it was without it.
for rest in ("filename=folder/a%20b.gcode", "filename=a%26b%3Dc%2Bd.gcode",
             "limit=500&order=desc", "u=http%3A%2F%2F192.168.1.9%2Fshot.jpg"):
    check(f"only the token goes: {rest}",
          upstream(f"/server/files/metadata?{rest}&mg_token=t"),
          before_this_change(f"/server/files/metadata?{rest}"))

# ── Client-address headers never go upstream ────────────────────────────────

request = make_mocked_request("GET", "/server/info", headers={
    "Host":              "abc.trycloudflare.com",
    "Authorization":     "Bearer aaa.bbb.ccc",
    "X-Forwarded-For":   "203.0.113.9",
    "X-Real-IP":         "192.168.1.50",
    "x-real-ip":         "192.168.1.51",
    "Forwarded":         "for=192.168.1.50",
    "Cookie":            "mg_token=aaa; mg_ui=fluidd; theme=dark",
    "User-Agent":        "Moongate/0.9.86",
    "Accept":            "application/json",
})
out   = proxy._forward_request_headers(request)
lower = {k.lower(): v for k, v in out.items()}

for name in ("x-forwarded-for", "x-real-ip", "forwarded", "authorization", "host"):
    check(f"dropped: {name}", name in lower, False)
check("User-Agent kept", lower.get("user-agent"), "Moongate/0.9.86")
check("Accept kept",     lower.get("accept"),     "application/json")
check("X-Forwarded-Proto set by the proxy", lower.get("x-forwarded-proto"), "https")
check("proxy cookies removed, the rest kept",
      [c.strip() for c in lower.get("cookie", "").split(";")], ["theme=dark"])

print(f"\n{PASS} passed, {FAIL} failed")
sys.exit(1 if FAIL else 0)
