#!/usr/bin/env python3
"""v0.6.33: access tokens are kept out of the log.

Moonraker logs every request it answers with an error, URL and all, and on
the plugin's endpoints that URL carries the caller's access token
(?mg_token=...). The plugin (and the auth proxy, in its own process) puts a
filter on the root logger's handlers that rewrites the value before the
record is written.

What this pins:
  - the token value is replaced, the rest of the line is untouched,
  - both ways a record can be built (ready-made text, or text + arguments),
  - records without the parameter pass through as the very same objects,
  - a record that cannot even be formatted still gets logged (the filter
    never raises and never drops a record),
  - installing twice does not stack filters.

Stdlib-only on purpose, same loader as test_lan_only_no_deps.py:

    python3 klipper-plugin/tests/test_log_redaction.py
"""

import importlib.util
import logging
import sys
from pathlib import Path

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


mod = _load("moongate_log_redaction")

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


class Capture(logging.Handler):
    """Stands in for Moonraker's queue handler on the root logger."""

    def __init__(self):
        super().__init__()
        self.lines   = []
        self.records = []

    def emit(self, record):
        self.records.append(record)
        try:
            self.lines.append(record.getMessage())
        except Exception as exc:                 # an unformattable record
            self.lines.append(f"<unformattable: {type(exc).__name__}>")


root     = logging.getLogger()
previous = list(root.handlers)
for h in previous:
    root.removeHandler(h)
capture = Capture()
root.addHandler(capture)
root.setLevel(logging.DEBUG)
logging.raiseExceptions = False          # as in production: never print to stderr

TOKEN = "eyJhbGciOiJFZERTQSJ9.eyJzdWIiOiJ4In0.c2lnbmF0dXJl-_AbC"

try:
    check("install reports the root handlers", mod.install_token_redaction(), 1)
    check("one filter on the handler", len(capture.filters), 1)
    mod.install_token_redaction()
    check("installing again does not stack", len(capture.filters), 1)

    log = logging.getLogger("tornado.access")     # a child: records propagate to root

    # ── Moonraker's own request line (ready-made text) ──────────────────────
    log.info(f"502 GET /server/moongate/status?mg_token={TOKEN}&chamber=auto "
             "(192.168.1.5) [_TRUSTED_USER_] 24.02ms")
    check("request line, token in the middle",
          capture.lines[-1],
          "502 GET /server/moongate/status?mg_token=<redacted>&chamber=auto "
          "(192.168.1.5) [_TRUSTED_USER_] 24.02ms")

    log.info(f"502 GET /server/moongate/status?mg_token={TOKEN} (192.168.1.5) 13.03ms")
    check("token as the last parameter",
          capture.lines[-1],
          "502 GET /server/moongate/status?mg_token=<redacted> (192.168.1.5) 13.03ms")

    # ── Text + arguments ────────────────────────────────────────────────────
    log.warning("%d %s %.2fms", 401, f"POST /server/moongate/control?mg_token={TOKEN}&action=pause", 2.5)
    check("text + arguments",
          capture.lines[-1],
          "401 POST /server/moongate/control?mg_token=<redacted>&action=pause 2.50ms")
    check("arguments are cleared once rewritten", capture.records[-1].args, ())

    log.error('upstream GET failed: URL("http://127.0.0.1:7125/x?mg_token=%s")', TOKEN)
    check("token inside quotes and brackets",
          capture.lines[-1],
          'upstream GET failed: URL("http://127.0.0.1:7125/x?mg_token=<redacted>")')

    log.info(f"a?mg_token={TOKEN}&b=1 then b?x=2&mg_token={TOKEN}")
    check("two tokens on one line",
          capture.lines[-1], "a?mg_token=<redacted>&b=1 then b?x=2&mg_token=<redacted>")

    log.info(f"404 GET /server/files/a%20b%2Fc.gcode?mg_token={TOKEN} (10.0.0.2)")
    check("percent signs elsewhere in the line survive",
          capture.lines[-1],
          "404 GET /server/files/a%20b%2Fc.gcode?mg_token=<redacted> (10.0.0.2)")

    # ── 0.6.34: the token as a request ARGUMENT (Moonraker's verbose mode
    #    logs the argument dict; the app now sends the token in a JSON body) ──
    log.debug(f"HTTP Request::POST /server/moongate/status::"
              f"{{'mg_token': '{TOKEN}', 'chamber': 'auto'}}")
    check("argument dict, Python spelling",
          capture.lines[-1],
          "HTTP Request::POST /server/moongate/status::"
          "{'mg_token': '<redacted>', 'chamber': 'auto'}")

    log.debug('body: {"action": "pause", "mg_token": "%s"}', TOKEN)
    check("argument dict, JSON spelling",
          capture.lines[-1], 'body: {"action": "pause", "mg_token": "<redacted>"}')

    log.debug(f'{{"mg_token":"{TOKEN}"}}')
    check("JSON without spaces", capture.lines[-1], '{"mg_token":"<redacted>"}')

    check("the token is in none of the captured lines",
          any(TOKEN in line for line in capture.lines), False)

    # ── Everything else is left alone ───────────────────────────────────────
    msg, args = "%d GET %s", (200, "/server/info")
    log.info(msg, *args)
    rec = capture.records[-1]
    check("no token -> same text object",      rec.msg is msg, True)
    check("no token -> same arguments",        rec.args, args)
    check("no token -> formats as before",     capture.lines[-1], "200 GET /server/info")

    log.info("mg_token is mentioned, mg_tokens=1 and xmg_token too")
    check("the bare word is not a parameter",
          capture.lines[-1], "mg_token is mentioned, mg_tokens=1 and xmg_token too")

    # ── A record that cannot be formatted is still delivered ────────────────
    before = len(capture.records)
    log.info("%d items", "not-a-number")
    check("unformattable record still reaches the handler",
          len(capture.records), before + 1)

    f = capture.filters[0]
    check("the filter always says yes",
          f.filter(logging.LogRecord("x", logging.INFO, __file__, 1, "%d", ("x",), None)),
          True)
finally:
    root.removeHandler(capture)
    for h in previous:
        root.addHandler(h)

print(f"\n{PASS} passed, {FAIL} failed")
sys.exit(1 if FAIL else 0)
