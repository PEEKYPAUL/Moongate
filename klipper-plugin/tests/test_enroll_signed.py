#!/usr/bin/env python3
"""v0.6.33: /enroll-prepare is signed with the device key, and pairing codes
come from `secrets`.

What this pins:
  - the canonical string the Pi signs (the server half lives in
    supabase/functions/enroll-prepare/signature.ts and is pinned by
    supabase/tests/enroll_signature.test.ts with a vector made by this code),
  - the four fields that go on the wire,
  - the clock-skew retry: a 401 with a wrong Pi clock is retried ONCE on the
    server's time, so a Pi that cannot keep time can still pair,
  - no retry when the clock is fine or unknown (a 401 is then a real refusal),
  - the code generator's shape and its source of randomness.

Stdlib-only on purpose, same loader as test_lan_only_no_deps.py:

    python3 klipper-plugin/tests/test_enroll_signed.py
"""

import importlib.util
import re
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


mod = _load("moongate_enroll_signed")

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


NOW = 1_797_100_000
mod.time.time = lambda: NOW + 0.7     # the plugin truncates to whole seconds


class FakeDevice:
    public_key_b64 = "PUBKEY"

    def __init__(self):
        self.signed = []

    def sign_b64(self, message: bytes) -> str:
        self.signed.append(message)
        return f"SIG{len(self.signed)}"


class FakeSb:
    def __init__(self, statuses, skew):
        self.statuses = list(statuses)
        self.skew     = skew
        self.calls    = []

    def enroll_prepare(self, pk, token_hash, ts, sig):
        self.calls.append((pk, token_hash, ts, sig))
        return self.statuses.pop(0), {}

    def clock_skew_seconds(self):
        return self.skew


def run(statuses, skew):
    device = FakeDevice()
    sb     = FakeSb(statuses, skew)
    stub   = SimpleNamespace(device=device, sb=sb)
    status, _ = mod.MoongatePlugin._enroll_signed(stub, "HASH")
    return status, device, sb


# ── The happy path ──────────────────────────────────────────────────────────

status, device, sb = run([200], skew=None)
check("accepted first time -> one request", (status, len(sb.calls)), (200, 1))
check("canonical string",
      device.signed[0], b"moongate-enroll\nPUBKEY\nHASH\n1797100000")
check("fields on the wire",
      sb.calls[0], ("PUBKEY", "HASH", 1797100000, "SIG1"))

# ── Wrong Pi clock: one retry on the server's time ──────────────────────────

# Pi is two hours ahead (skew = local - server = +7200).
status, device, sb = run([401, 200], skew=7200.0)
check("401 + clock 2 h fast -> retried and accepted",
      (status, len(sb.calls)), (200, 2))
check("retry is stamped with the server's time",
      sb.calls[1][2], NOW - 7200)
check("retry is signed over the corrected timestamp",
      device.signed[1], b"moongate-enroll\nPUBKEY\nHASH\n1797092800")
check("retry carries the new signature", sb.calls[1][3], "SIG2")

# Pi is a day behind.
status, device, sb = run([401, 200], skew=-86400.0)
check("401 + clock a day slow -> retried on server time",
      (status, sb.calls[1][2]), (200, NOW + 86400))

# The retry happens once; a second refusal is the answer.
status, device, sb = run([401, 401], skew=7200.0)
check("still 401 after the retry -> gives up", (status, len(sb.calls)), (401, 2))

# ── No retry when the clock is not the problem ──────────────────────────────

status, device, sb = run([401], skew=None)
check("401 + clock unknown -> no retry", (status, len(sb.calls)), (401, 1))

status, device, sb = run([401], skew=2.0)
check("401 + clock within a few seconds -> no retry",
      (status, len(sb.calls)), (401, 1))

status, device, sb = run([426], skew=7200.0)
check("other refusals are not retried", (status, len(sb.calls)), (426, 1))

status, device, sb = run([0], skew=7200.0)
check("network failure is not retried here", (status, len(sb.calls)), (0, 1))

# ── SupabaseClient puts the signature on the wire ───────────────────────────

client = mod.SupabaseClient("https://example.invalid", "anon")
posted = []
client._post = lambda path, body, timeout=10.0: (posted.append((path, body)) or (200, {}))
client.enroll_prepare("PK", "HASH", 123, "SIG")
check("enroll_prepare body",
      posted[0],
      ("/enroll-prepare", {"pi_public_key": "PK", "token_hash": "HASH",
                           "timestamp": 123, "signature": "SIG"}))

# ── Pairing codes ───────────────────────────────────────────────────────────

codes = {mod.MoongatePlugin._generate_enrollment_token() for _ in range(200)}
check("code shape GATE-dddd-dddd",
      all(re.fullmatch(r"GATE-\d{4}-\d{4}", c) for c in codes), True)
check("codes differ from call to call", len(codes) > 190, True)

picks = []
real_choice = mod.secrets.choice
mod.secrets.choice = lambda seq: (picks.append(seq) or real_choice(seq))
mod.MoongatePlugin._generate_enrollment_token()
mod.secrets.choice = real_choice
check("eight digits drawn from secrets", len(picks), 8)
check("the `random` module is no longer imported", hasattr(mod, "random"), False)

print(f"\n{PASS} passed, {FAIL} failed")
sys.exit(1 if FAIL else 0)
