#!/usr/bin/env python3
"""v0.6.35 (CF Workers Phase 1): heartbeats go to the Cloudflare Worker and
fall back to the Supabase Edge Function only when the Worker cannot answer.

Stdlib-only, same loader as test_heartbeat_pair_window.py:

    python3 klipper-plugin/tests/test_heartbeat_worker_route.py
"""

import importlib.util
import sys
from pathlib import Path

PLUGIN_PATH = Path(__file__).resolve().parents[1] / "moongate_standalone.py"
BLOCKED     = ("jwt", "cryptography")


def _load(name):
    saved = {d: sys.modules.get(d) for d in BLOCKED}
    for dep in BLOCKED:
        sys.modules[dep] = None  # import -> ImportError, like an embedded host
    try:
        spec = importlib.util.spec_from_file_location(name, PLUGIN_PATH)
        mod  = importlib.util.module_from_spec(spec)
        sys.modules[name] = mod
        spec.loader.exec_module(mod)
        return mod
    finally:
        for dep, was in saved.items():
            if was is None:
                sys.modules.pop(dep, None)
            else:
                sys.modules[dep] = was


mg = _load("moongate_hb_route")

WORKER = "https://moongate-heartbeat.example.workers.dev"


def _client(answers, heartbeat_url=WORKER):
    """A SupabaseClient whose network is a scripted list of (status, body)."""
    sb    = mg.SupabaseClient(mg.DEFAULT_SUPABASE_URL, "anon", heartbeat_url)
    calls = []

    def fake(full_url, label, body, timeout=10.0):
        calls.append((full_url, dict(body)))
        return answers.pop(0)

    sb._post_url = fake
    return sb, calls


def _beat(sb):
    return sb.heartbeat("PK", "https://t.trycloudflare.com", 1_800_000_000, "SIG")


def test_worker_answer_is_used():
    sb, calls = _client([(204, {})])
    assert _beat(sb) == (204, {})
    assert [c[0] for c in calls] == [WORKER]
    assert sb.heartbeat_fallbacks == 0


def test_worker_4xx_is_authoritative_no_fallback():
    for status, body in [(404, {"error": "not_found"}),
                         (410, {"error": "printer_released"}),
                         (401, {"error": "unauthorized"})]:
        sb, calls = _client([(status, body)])
        assert _beat(sb) == (status, body)
        assert len(calls) == 1, status
        assert sb.heartbeat_fallbacks == 0


def test_unreachable_worker_falls_back_with_the_same_payload():
    sb, calls = _client([(0, {"error": "timed out"}), (204, {})])
    assert _beat(sb) == (204, {})
    assert calls[0][0] == WORKER
    assert calls[1][0] == mg.DEFAULT_SUPABASE_URL + "/functions/v1/printer-heartbeat"
    assert calls[0][1] == calls[1][1]  # same signature + timestamp
    assert sb.heartbeat_fallbacks == 1


def test_worker_5xx_falls_back():
    sb, calls = _client([(500, {"error": "internal_error"}), (404, {"error": "not_found"})])
    assert _beat(sb) == (404, {"error": "not_found"})
    assert len(calls) == 2
    assert sb.heartbeat_fallbacks == 1


def test_answers_from_cloudflare_itself_fall_back():
    # Not the Worker's JSON: Cloudflare's edge answering for it. The body
    # arrives as {} (it is HTML or plain text, not JSON).
    for status in (429, 403, 404, 401, 400, 410, 405, 302, 503):
        sb, calls = _client([(status, {}), (204, {})])
        assert _beat(sb) == (204, {}), status
        assert len(calls) == 2, status
        assert calls[1][0] == mg.DEFAULT_SUPABASE_URL + "/functions/v1/printer-heartbeat"
        assert calls[0][1] == calls[1][1], status
        assert sb.heartbeat_fallbacks == 1, status


def test_a_json_error_with_an_unknown_status_falls_back():
    # Only the statuses the Worker is written to give count as its answer.
    for status in (429, 403, 405):
        sb, calls = _client([(status, {"error": "whatever"}), (204, {})])
        assert _beat(sb) == (204, {}), status
        assert sb.heartbeat_fallbacks == 1, status


def test_worker_answered():
    assert mg.worker_answered(204, {}) and mg.worker_answered(200, {})
    assert mg.worker_answered(404, {"error": "not_found"})
    assert mg.worker_answered(410, {"error": "printer_released"})
    assert mg.worker_answered(401, {"error": "unauthorized"})
    assert mg.worker_answered(400, {"error": "bad_request", "detail": "x"})
    assert not mg.worker_answered(404, {})
    assert not mg.worker_answered(0, {"error": "timed out"})
    assert not mg.worker_answered(500, {"error": "internal_error"})
    assert not mg.worker_answered(429, {})


def test_no_worker_url_goes_straight_to_supabase():
    sb, calls = _client([(204, {})], heartbeat_url="")
    assert _beat(sb) == (204, {})
    assert [c[0] for c in calls] == [mg.DEFAULT_SUPABASE_URL + "/functions/v1/printer-heartbeat"]


def test_route_selection():
    default = mg.DEFAULT_CONFIG.copy()
    assert mg.heartbeat_url_for(default) == mg.DEFAULT_HEARTBEAT_URL
    # A self-hosted backend never sends heartbeats to our Worker.
    assert mg.heartbeat_url_for({**default, "supabase_url": "https://mine.supabase.co"}) == ""
    # An explicit config.json value wins either way, "" switches it off.
    assert mg.heartbeat_url_for({**default, "heartbeat_url": WORKER}) == WORKER
    assert mg.heartbeat_url_for({**default, "heartbeat_url": ""}) == ""
    assert mg.heartbeat_url_for(
        {**default, "supabase_url": "https://mine.supabase.co", "heartbeat_url": WORKER}) == WORKER
    # A trailing slash on the default URL still counts as ours.
    assert mg.heartbeat_url_for(
        {**default, "supabase_url": mg.DEFAULT_SUPABASE_URL + "/"}) == mg.DEFAULT_HEARTBEAT_URL


if __name__ == "__main__":
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_")]
    for t in tests:
        t()
        print(f"ok  {t.__name__}")
    print(f"{len(tests)} passed")
