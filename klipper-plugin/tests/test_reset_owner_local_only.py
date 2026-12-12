#!/usr/bin/env python3
"""v0.6.33: POST /server/moongate/reset-owner answers another device on the
LAN and nobody else.

Everything the auth proxy forwards reaches Moonraker from loopback (the proxy
drops the client-address headers), so "the caller is 127.0.0.1" cannot mean
"the caller is local". The endpoint therefore refuses loopback as well as
public addresses; on the Pi itself the MOONGATE_RESET_OWNER macro is the way.

_is_lan_request itself is unchanged and still counts loopback as LAN - that
is pinned here too, so a later edit cannot quietly move the rule.

Stdlib-only on purpose, same loader as test_lan_only_no_deps.py:

    python3 klipper-plugin/tests/test_reset_owner_local_only.py
"""

import asyncio
import importlib.util
import ipaddress
import sys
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


mod = _load("moongate_reset_owner_local")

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


def make_plugin():
    plugin = object.__new__(mod.MoongatePlugin)      # no __init__: no Moonraker
    plugin.server = SimpleNamespace(error=lambda msg, code=400: Refused(msg, code))
    plugin.resets = 0

    async def fake_reset():
        plugin.resets += 1
        return True, 200

    plugin._do_factory_reset = fake_reset
    return plugin


def reset_from(ip, attr="ip_addr"):
    """Outcome of a reset-owner call arriving from `ip`: ('ok', n) or
    ('refused', http code, n) where n = how many resets actually ran."""
    plugin = make_plugin()
    request = SimpleNamespace(**({attr: ip} if ip is not None else {}))
    try:
        result = asyncio.run(plugin._handle_reset_owner(request))
    except Refused as exc:
        return ("refused", exc.code, plugin.resets)
    return ("ok" if result.get("ok") else "bad", plugin.resets)


# ── Another device on the LAN: allowed ──────────────────────────────────────

for ip in ("192.168.1.50", "10.0.0.7", "172.16.4.4", "172.31.255.1",
           "169.254.10.10", "fd12:3456::1", "::ffff:192.168.1.50"):
    check(f"LAN device {ip} -> reset runs", reset_from(ip), ("ok", 1))

check("address given as an ipaddress object",
      reset_from(ipaddress.ip_address("192.168.1.50")), ("ok", 1))
check("address on the older `remote_ip` attribute",
      reset_from("192.168.1.50", attr="remote_ip"), ("ok", 1))

# ── Loopback: refused, nothing wiped ────────────────────────────────────────

for ip in ("127.0.0.1", "127.0.0.2", "127.255.255.254", "::1",
           "::ffff:127.0.0.1", "::FFFF:127.0.0.1", "localhost"):
    check(f"loopback {ip} -> 403, no reset", reset_from(ip), ("refused", 403, 0))

check("loopback as an ipaddress object",
      reset_from(ipaddress.ip_address("127.0.0.1")), ("refused", 403, 0))

# ── Everyone else: refused, as before ───────────────────────────────────────

for ip in ("8.8.8.8", "172.32.0.1", "172.15.0.1", "2001:db8::1", "not-an-ip"):
    check(f"non-LAN {ip} -> 403, no reset", reset_from(ip), ("refused", 403, 0))

check("no address at all -> 403 (fail closed)",
      reset_from(None), ("refused", 403, 0))

# ── _is_lan_request keeps its meaning ───────────────────────────────────────

plugin = make_plugin()
lan = lambda ip: plugin._is_lan_request(SimpleNamespace(ip_addr=ip))  # noqa: E731
check("_is_lan_request: loopback is still LAN", lan("127.0.0.1"), True)
check("_is_lan_request: ::1 is still LAN",      lan("::1"),       True)
check("_is_lan_request: private is LAN",        lan("192.168.1.2"), True)
check("_is_lan_request: public is not",         lan("1.1.1.1"),   False)
check("_is_lan_request: nothing is not",
      plugin._is_lan_request(SimpleNamespace()), False)

loop = lambda ip: plugin._is_loopback_request(SimpleNamespace(ip_addr=ip))  # noqa: E731
check("_is_loopback_request: LAN address is not loopback", loop("192.168.1.2"), False)
check("_is_loopback_request: no address is not loopback",
      plugin._is_loopback_request(SimpleNamespace()), False)

print(f"\n{PASS} passed, {FAIL} failed")
sys.exit(1 if FAIL else 0)
