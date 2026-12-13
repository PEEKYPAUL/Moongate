#!/usr/bin/env python3
"""v0.6.34: /server/moongate/status answers POST as well as GET.

The app (v0.9.87+) sends the access token in a JSON body instead of the URL.
Moonraker merges a JSON body into the request arguments, so the handlers read
it exactly where they always did; the one thing the plugin has to do is accept
the method. A plugin older than this answers such a POST with 405, which is
the app's cue to ask that printer the old way.

What this pins:
  - /status is registered for GET and POST (GET must stay: older apps),
  - the other endpoints keep the methods they had,
  - _authenticate takes the token from the merged arguments whether it came
    from the URL or from the body (same dict either way), and still refuses a
    request without one.

Stdlib-only on purpose, same loader as test_lan_only_no_deps.py:

    python3 klipper-plugin/tests/test_status_post.py
"""

import importlib.util
import sys
import tempfile
from pathlib import Path
from types import SimpleNamespace

PLUGIN_PATH = Path(__file__).resolve().parents[1] / "moongate_standalone.py"


def _load(name):
    spec = importlib.util.spec_from_file_location(name, PLUGIN_PATH)
    mod  = importlib.util.module_from_spec(spec)
    # Register before exec: @dataclass looks its module up in sys.modules.
    sys.modules[name] = mod
    try:
        spec.loader.exec_module(mod)
    except BaseException:
        del sys.modules[name]
        raise
    return mod


mod = _load("moongate_status_post")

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


class Refused(Exception):
    def __init__(self, message, code):
        super().__init__(message)
        self.code = code


class FakeServer:
    def __init__(self):
        self.endpoints = {}

    def register_endpoint(self, path, methods, callback, *a, **k):
        self.endpoints[path] = (list(methods), callback)

    def register_remote_method(self, *a, **k): pass
    def lookup_component(self, *a, **k):       raise KeyError("not in test")
    def get_host_info(self):                   return {"port": 80}
    def error(self, msg, code=500):            return Refused(msg, code)


class FakeConfig:
    def __init__(self, opts):
        self._opts   = opts
        self._server = FakeServer()

    def get_server(self):            return self._server
    def get(self, k, d=None):        return self._opts.get(k, d)
    def getboolean(self, k, d=None): return self._opts.get(k, d)
    def getint(self, k, d=None):     return self._opts.get(k, d)


# ── Registration ────────────────────────────────────────────────────────────

with tempfile.TemporaryDirectory() as tmp:
    plugin = mod.MoongatePlugin(FakeConfig({"lan_only": True, "data_path": tmp}))
    eps    = plugin.server.endpoints

    check("status answers GET and POST",
          sorted(eps["/server/moongate/status"][0]), ["GET", "POST"])
    check("status handler unchanged",
          eps["/server/moongate/status"][1], plugin._handle_status)
    check("control is still POST only",
          eps["/server/moongate/control"][0], ["POST"])
    check("temp-watch keeps its three methods",
          sorted(eps["/server/moongate/temp-watch"][0]), ["DELETE", "GET", "POST"])
    check("reset-owner is still POST only",
          eps["/server/moongate/reset-owner"][0], ["POST"])
    check("pair is still POST only", eps["/server/moongate/pair"][0], ["POST"])
    check("qr is still GET only",    eps["/server/moongate/qr"][0],   ["GET"])

# ── _authenticate reads the merged arguments ────────────────────────────────

def cloud_plugin(verify):
    p = object.__new__(mod.MoongatePlugin)          # no __init__: no Moonraker
    p._lan_only_override = False                    # cloud mode
    p._config   = {}
    p.server    = FakeServer()
    p.verifier  = SimpleNamespace(verify=verify)
    p._pending  = None
    p.owner     = mod.OwnerState(printer_id="P1", owner_user_id="U1",
                                 paired_at="2026-01-01T00:00:00Z")
    return p


seen = []


def verify(token, expected_pid):
    seen.append((token, expected_pid))
    if token != "good":
        return None
    return mod.TokenClaims(sub="U1", printer_id="P1", aud="a", iss="i",
                           exp=0, iat=0, jti="j")


def request(args):
    return SimpleNamespace(get_args=lambda: args)


p = cloud_plugin(verify)

# What Moonraker hands the handler for  POST {"mg_token": ..., "chamber": ...}
claims = p._authenticate(request({"mg_token": "good", "chamber": "auto"}))
check("token from a JSON body is accepted", claims.printer_id, "P1")
check("it is verified against the bound printer", seen[-1], ("good", "P1"))

# ... and for  GET ?mg_token=...&chamber=...  (identical dict)
claims = p._authenticate(request({"mg_token": "good", "chamber": "auto"}))
check("token from the URL is still accepted", claims.printer_id, "P1")


def refused(args):
    try:
        p._authenticate(request(args))
    except Refused as exc:
        return exc.code
    return "accepted"


check("no token -> 401",            refused({"chamber": "auto"}), 401)
check("empty token -> 401",         refused({"mg_token": ""}),    401)
check("bad token in a body -> 401", refused({"mg_token": "bad"}), 401)

print(f"\n{PASS} passed, {FAIL} failed")
sys.exit(1 if FAIL else 0)
