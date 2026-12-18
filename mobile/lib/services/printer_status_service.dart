import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/notif_fields.dart';
import '../models/printer_config.dart';
import '../models/temp_watch.dart';
import 'frontend_choice.dart';
import 'lan_discovery_service.dart';
import 'plugin_request.dart';
import 'print_progress.dart';
import 'printer_access_cache.dart';
import 'printer_liveness_service.dart';
import 'printer_registry.dart';
import 'printer_status_registry.dart';
import 'supabase_service.dart';
import 'webcam_fetch_diag.dart';

/// Polls the Moongate plugin's /server/moongate/status endpoint for one
/// printer.
///
/// v0.3.0 changes from v0.2.x:
///   • There is no longer any local-IP / tunnel candidate logic. The Pi
///     is only reachable via the tunnel URL that Supabase hands out from
///     /printer-access. The plugin endpoint validates the EdDSA token we
///     attach.
///   • Before every poll the service asks [PrinterAccessCache] for a
///     fresh `{tunnel_url, access_token}`. The cache reuses the token
///     until ~30s before its 5-min TTL, then refreshes via Supabase.
///   • On 401 from the Pi we invalidate the access entry and retry once
///     - the token may be expired or revoked.
class PrinterStatusService {
  final PrinterConfig config;

  final _controller = StreamController<PrinterStatus>.broadcast();
  Timer? _timer;
  bool _disposed = false;
  bool _polling  = false;

  // ── Flap guard (v0.9.54) ─────────────────────────────────────────────────
  // Some home networks micro-drop the WiFi for well under a second (WPA
  // re-auth, AP roaming - a Centauri tester's router does it about once a
  // minute), which fails exactly one poll. The placeholder statuses below
  // carry no printer data, so letting a single bad poll through blanks a
  // healthy tile (webcam + temps vanish) AND demotes it a tier in the
  // auto-arrange sort - two flapping printers then visibly leapfrog each
  // other. _emit therefore swallows the FIRST placeholder after a real
  // status; a genuine outage confirms on the next poll (~5-10 s later).
  PrinterStatus? _lastEmitted;
  bool _degradePending = false;

  /// 'offline' / 'starting_up' / 'waiting' replace the whole tile content
  /// rather than updating it - the states worth debouncing.
  static bool _isPlaceholder(PrinterStatus s) =>
      s.state == 'offline' || s.state == 'starting_up' || s.state == 'waiting';

  void _emit(PrinterStatus s) {
    if (_disposed) return;
    final last = _lastEmitted;
    if (_isPlaceholder(s) && last != null && !_isPlaceholder(last)) {
      if (!_degradePending) {
        _degradePending = true;   // first strike: keep the last good status
        return;
      }
    }
    _degradePending = false;
    _lastEmitted    = s;
    _controller.add(s);
  }

  // ── Chamber sensor discovery (kept from v0.2.x - same logic) ─────────────
  /// Discovery's default pick: the object named exactly "chamber", else the
  /// first partial match. The key the status parser and the supplement query
  /// actually use is [_chamberKey], where the user's per-printer choice (the
  /// v0.9.77 chamber picker) wins over it.
  String? _chamberAuto;
  String? get _chamberKey => _liveChamberSensor ?? _chamberAuto;
  bool    _chamberDiscovered = false;

  /// Extra extruder object names beyond the first (`extruder1`, `extruder2`, ...)
  /// found in the object list, for multi-toolhead printers - empty on an
  /// ordinary single-hotend machine. Discovered once alongside the chamber
  /// sensor. Excludes `extruder_stepper <name>` helpers (those aren't hotends).
  /// Used as the fallback when there's no klipper-toolchanger object.
  List<String> _extraExtruderKeys = const [];

  /// Authoritative klipper-toolchanger enumeration: (tool number → that tool's
  /// own extruder heater object name), learned once from the `[toolchanger]` +
  /// `[tool <name>]` objects. Non-empty only on a real tool changer; then it
  /// takes precedence over [_extraExtruderKeys] (handles any heater naming and
  /// gives the true active tool). Empty → fall back to the extruder scan.
  List<({int number, String extruder})> _toolchangerTools = const [];

  /// Matches an extra-hotend object name (`extruder1`, `extruder2`, ...); the
  /// bare `extruder` (T0) is handled separately.
  static final _extruderNumRe = RegExp(r'^extruder\d+$');

  // ── File-metadata cache for accurate progress + ETA ──────────────────────
  // The slicer's gcode body byte offsets, cached per filename. They drive the
  // Mainsail-matching "file position (relative)" progress in _parseStatus -
  // (file_position − start) / (end − start) - via [computePrintProgress].
  // The same metadata reply carries the slicer's estimated_time and
  // filament_total, which feed the Mainsail-style blend in
  // [printRemainingSeconds] (the tile's time chip).
  int?    _gcodeStartByte;
  int?    _gcodeEndByte;
  double? _slicerEstimateSec;
  double? _filamentTotalMm;
  String? _metadataFilename;

  // ── LAN-first state ──────────────────────────────────────────────────────
  // The printer's last-known LAN URL is fetched from /status (Pi reports
  // local_ip + http_port). When set, EVERY poll tries LAN before the
  // tunnel - so reconnecting to home WiFi after being on cellular flips
  // the tile back to "Local" on the very next poll. The cost is one ~2s
  // LAN timeout per poll when off-LAN; that's the trade we explicitly
  // want per the user's "always check for local first" rule.
  //
  // `_currentLanUrl` is a mutable copy initialised from the PrinterConfig
  // snapshot. Subsequent /status responses update it in-place so the very
  // next poll uses the freshly-learned LAN URL.
  //
  // v0.5.0: [LanDiscoveryService] takes priority over this when present.
  // The discovered URL is what the Pi is *currently* advertising on mDNS;
  // the persisted one might be stale (DHCP renewal, router reboot). See
  // docs/v0.5-lan-discovery-design.md §8.1.
  String? _currentLanUrl;

  // v0.5.0: bump every poll. Trigger a fresh mDNS browse every Nth poll
  // (N=15 ≈ 1 min at 4 s polling) so IP changes are picked up promptly
  // without spamming the network. See docs/v0.5-lan-discovery-design.md §7.4.
  int _pollCount = 0;
  static const int _mDnsBrowseEveryNPolls = 15;

  // ── Startup grace window ──────────────────────────────────────────────────
  // A freshly-paired or rebooting Pi legitimately has no tunnel URL yet and
  // may not answer on LAN for a few seconds, so we show 'starting_up' for a
  // bounded window after this service's first poll. Once it elapses with the
  // printer still unreachable on every path we report 'offline' instead of
  // sticking on "Starting up…" forever - the bug this fixes is a just-paired
  // host that's actually powered off, which never gets a tunnel URL (so
  // tunnelReady stays false indefinitely) and used to sit on 'starting_up'.
  DateTime? _firstPollAt;
  static const Duration _startupGrace = Duration(seconds: 45);

  /// Why the most recent /status attempt resolved as it did (ok / http_401 /
  /// http_404 / timeout / error) - set inside _tryMoongateEndpoint and
  /// captured by the bug-report diagnostics.
  String? _lastEndpointReason;

  /// Accumulates THIS poll's diagnostics (both the LAN and the tunnel attempt
  /// outcomes) so a bug report shows the tunnel result too - not just LAN. The
  /// old code only ever recorded the LAN attempt, which is exactly why a tunnel
  /// 500 never surfaced in a report. Reset at the top of every poll.
  Map<String, dynamic> _pollDiag = {};

  void _recordPollDiag(Map<String, dynamic> updates) {
    _pollDiag = {..._pollDiag, ...updates, 'at': DateTime.now().toIso8601String()};
    PrinterStatusRegistry.instance.recordPoll(config.id, _pollDiag);
  }

  /// The user's current custom camera URL for this printer, read LIVE from the
  /// registry each poll - so a change made via the tile gear takes effect on
  /// the next poll without recreating the service. Falls back to the snapshot
  /// the service was constructed with.
  String? get _liveCustomCameraUrl {
    for (final p in PrinterRegistry.instance.printers) {
      if (p.id == config.id) return p.customCameraUrl;
    }
    return config.customCameraUrl;
  }

  /// The camera the user picked from the tile's switcher (uid/name key),
  /// read LIVE from the registry each poll like [_liveCustomCameraUrl] so a
  /// switch takes effect on the very next poll without recreating the
  /// service. Null = first camera.
  String? get _liveSelectedWebcam {
    for (final p in PrinterRegistry.instance.printers) {
      if (p.id == config.id) return p.selectedWebcam;
    }
    return config.selectedWebcam;
  }

  /// The chamber sensor the user picked by holding the chamber chip (the
  /// Klipper object name), read LIVE from the registry each poll like
  /// [_liveSelectedWebcam]. Null = Auto (discovery's own pick).
  String? get _liveChamberSensor {
    for (final p in PrinterRegistry.instance.printers) {
      if (p.id == config.id) return p.chamberSensor;
    }
    return config.chamberSensor;
  }

  /// The user's configured light status object for this printer (e.g.
  /// `output_pin caselight`), read LIVE from the registry each poll like
  /// [_liveCustomCameraUrl] so an edit in the lighting overlay takes effect on
  /// the next poll. Null/empty → no real-state read (the tile falls back to
  /// tracking taps optimistically).
  String? get _liveLightStatusObject {
    PrinterConfig live = config;
    for (final p in PrinterRegistry.instance.printers) {
      if (p.id == config.id) {
        live = p;
        break;
      }
    }
    // Only read the light's real state when lighting is actually enabled for
    // this printer - otherwise an orphaned/disabled status object would be
    // polled needlessly.
    if (!live.lightingEnabled) return null;
    final raw = live.lightStatusObject;
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  bool get _withinStartupGrace =>
      _firstPollAt != null &&
      DateTime.now().difference(_firstPollAt!) < _startupGrace;

  /// The custom-camera override value the webcam selection has set aside as
  /// dead this session (see [resolveWebcamSource]). Latched on the VALUE
  /// rather than a bool: the fallback's own first successful fetch resets
  /// the failure counters, which would otherwise re-arm the dead override on
  /// the next poll and flap the tile between two cameras - while any edit or
  /// clear in the gear dialog changes the value and so re-arms the override
  /// immediately. Session-only by design.
  String? _customDownForUrl;

  /// The same latch for the printer's own reported camera: the webcam-entry
  /// value (external URL, else snapshot path) the selection has set aside as
  /// dead this session in favour of the default snapshot path (see
  /// [resolveWebcamSource]). Fixing the entry in Mainsail changes the value
  /// the very next poll reports, which re-arms it immediately. Session-only
  /// by design.
  String? _nativeDownForUrl;

  PrinterStatusService(this.config)
      : _currentLanUrl = config.lanUrl,
        _uiType        = config.uiType,
        _uiTypeChecked = config.uiType != null;

  Stream<PrinterStatus> get stream => _controller.stream;

  String? get uiType => _uiType;

  /// Ask Moonraker for the toolhead position and homed axes on every poll. Set
  /// by the Single-printer dashboard for the printer on screen; it rides the
  /// progress query each poll already makes, so it costs no extra request (and
  /// no Supabase call - the query goes straight to the Pi).
  bool wantPosition = false;

  // ── UI-type detection (Mainsail vs Fluidd) ───────────────────────────────
  // The tile renders the appropriate logo as a webcam placeholder when no
  // camera is configured, AND as a "the printer is currently offline" hint
  // so the tile stays identifiable when the K3 is powered off. Detection
  // is done once per printer (persisted in PrinterConfig) by sniffing the
  // root page HTML for "mainsail" or "fluidd".
  String? _uiType;
  // Seeded `true` when the config already has a persisted uiType - saves a
  // redundant root-page fetch on every cold launch.
  bool    _uiTypeChecked;

  Future<void> _detectUiType(String baseUrl, String accessToken,
      {required bool isLan}) async {
    _uiTypeChecked = true;
    try {
      final uri      = Uri.parse('$baseUrl/');
      // Tunnel-side the Mainsail root is gated by the auth proxy, so we send
      // the EdDSA token. On LAN we hit nginx directly, which serves the root
      // without auth - and sending the Bearer there would be wrong (see
      // _authedGet).
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final body = response.body.toLowerCase();
        String? detected;
        // 0xUI first: its page calls itself "based on Mainsail".
        if (body.contains('0xui')) {
          detected = '0xui';
        } else if (body.contains('mainsail')) {
          detected = 'mainsail';
        } else if (body.contains('fluidd')) {
          detected = 'fluidd';
        }
        if (detected != null) {
          _uiType = detected;
          // Persist so a future cold launch can show the logo immediately,
          // even before any poll succeeds (printer powered off, Pi rebooting).
          PrinterRegistry.instance.updateUiType(config.id, detected).ignore();
        }
      }
    } catch (_) {
      // Detection failed - retry on next successful poll
      _uiTypeChecked = false;
    }
  }

  void start({Duration interval = const Duration(seconds: 4)}) {
    _poll();
    _timer = Timer.periodic(interval, (_) => _poll());
  }

  /// Trigger an immediate poll outside the timer cadence - e.g. when the app
  /// returns to the foreground. Aggressive battery optimisation (Samsung
  /// Freecess et al.) can freeze the process and suspend our [Timer], leaving
  /// the tile stuck on a stale 'offline'; polling on resume recovers it at
  /// once instead of waiting for the next tick. Cheap: [_poll] no-ops if one
  /// is already in flight.
  void pollNow() => _poll();

  /// Poll on app resume. Re-seeds cloud liveness FIRST, then polls: while
  /// backgrounded the process can be frozen (dropping the liveness Realtime
  /// socket and freezing its re-seed timer), leaving [PrinterLivenessService]
  /// with a stale 'offline' `last_seen`. Without the re-seed the gate below
  /// would keep skipping a printer that has since come back on, so the tile
  /// stays offline until a cold start (the notification service, on its own
  /// isolate, meanwhile shows it correctly). The fleet-wide re-seed is coalesced
  /// across tiles into one SELECT.
  Future<void> resumePoll() async {
    await PrinterLivenessService.instance.refresh();
    await _poll();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _controller.close();
  }

  void _log(String msg) => dev.log(msg, name: 'MOONGATE/STATUS/${config.id.substring(0, 8)}');

  Future<void> _poll() async {
    if (_disposed || _polling) return;
    _polling = true;
    try {
      await _doPoll();
    } finally {
      _polling = false;
    }
  }

  /// Live lanOnly flag - the registry copy wins over the construction-time
  /// config so a Direct-mode toggle takes effect on the very next poll
  /// without recreating this service (mirrors PrintControlService).
  bool get _liveLanOnly =>
      PrinterRegistry.instance.printers
          .firstWhere((p) => p.id == config.id, orElse: () => config)
          .lanOnly;

  Future<void> _doPoll() async {
    // Cloudless LAN-only printer: no Supabase, no tunnel. Poll the plugin over
    // the LAN with an empty token (the lan_only plugin skips auth) and reuse
    // the exact same /status parsing as the cloud path.
    if (_liveLanOnly) {
      await _doPollLanOnly();
      return;
    }
    _firstPollAt ??= DateTime.now();
    _pollDiag = {};
    if (!SupabaseService.instance.ready) {
      // Supabase isn't authenticated yet (cold start, no network).
      if (!_disposed) _emit(PrinterStatus.offline);
      return;
    }

    // 0. v0.5.0: every Nth poll, kick off a non-blocking mDNS browse so
    //    the LanDiscoveryService cache stays fresh against IP changes.
    //    Fire-and-forget - never gate the poll itself on the browse.
    _pollCount++;
    if (_pollCount % _mDnsBrowseEveryNPolls == 1) {
      LanDiscoveryService.instance.refresh().ignore();
    }

    // 0.5 Liveness gate. Don't spend an Edge call (/printer-access mints the
    //     token) on a printer with no token-free sign of life. We learn
    //     online/offline from the cloud's last_seen over Realtime
    //     ([PrinterLivenessService] - NOT an Edge Function) and, failing that, a
    //     token-free LAN probe (so LAN still works when the heartbeat/cloud is
    //     down). A powered-off printer (stale last_seen, no LAN) thus costs zero
    //     Edge Function calls. Skipped during the startup grace so a fresh pair
    //     or app-resume still comes up via the normal "starting up" path below.
    final inStartupGrace =
        DateTime.now().difference(_firstPollAt!) < _startupGrace;
    if (!inStartupGrace &&
        PrinterLivenessService.instance.isKnownOffline(config.id)) {
      // Positive evidence the printer is offline (cloud last_seen is stale).
      // Confirm with a token-free LAN HEAD first - a Pi that's up on the LAN but
      // failing its heartbeats (e.g. clock skew) is still reachable and must not
      // be skipped. Only when that ALSO fails do we declare offline without
      // minting a token. Unknown / fresh last_seen falls through and polls - we
      // never gate on missing data, so a slow/failed seed can't show a live
      // printer offline.
      final probeUrl =
          LanDiscoveryService.instance.lookup(config.id) ?? _currentLanUrl;
      final lanUp = probeUrl != null && await _lanHeadReachable(probeUrl);
      if (!lanUp) {
        if (!_disposed) _emit(PrinterStatus.offline);
        return;
      }
    }

    // 1. Fresh access token (+ tunnel URL when known) from Supabase.
    //    v0.5.0: the token now comes back even before the Pi has reported a
    //    tunnel URL (access.tunnelUrl == null in that window) so the LAN
    //    path isn't gated on the cloud→tunnel round-trip. We only land in
    //    'starting_up' below when BOTH LAN and tunnel are unavailable.
    PrinterAccess access;
    try {
      access = await PrinterAccessCache.instance.get(config.id);
    } on PrinterUnavailableException {
      // Legacy 503 (Pi pre-v0.5 server, or server says wait): nothing we
      // can do without a token. Surface "starting up".
      if (!_disposed) _emit(PrinterStatus.startingUp);
      return;
    } on PrinterNotFoundException {
      _log('Printer not found in Supabase - emitting offline');
      if (!_disposed) _emit(PrinterStatus.offline);
      return;
    } catch (e) {
      _log('Access fetch failed: $e');
      if (!_disposed) _emit(PrinterStatus.offline);
      return;
    }

    // Whether the cloud knows the tunnel yet - surfaced on the tile as the
    // background "remote ready / connecting" hint regardless of which path
    // wins this poll.
    final bool tunnelReady = access.tunnelUrl != null;

    // Local-only mode (the dashboard's quick cloud toggle): the tunnel is not
    // used as a transport - LAN-first below stays, the remote fallback and the
    // tunnel reachability probe are skipped, so a printer with no reachable
    // LAN address settles to offline instead of connecting remotely. Re-read
    // every poll (SharedPreferences is a cached in-memory read) so a toggle
    // takes effect on the next 4s tick without restarting the pollers.
    final localOnly =
        (await SharedPreferences.getInstance()).getBool(kLocalOnlyKey) ?? false;

    // 2. Discover chamber sensor on first reach
    if (!_chamberDiscovered) {
      await _discoverChamberSensor(access);
    }

    // 3. LAN-first on every poll. Same EdDSA token works on LAN or
    //    tunnel; the 2s fast-fail timeout inside _tryMoongateEndpoint
    //    caps the off-LAN penalty.
    //
    //    v0.5.0: a freshly-discovered URL from mDNS takes precedence over
    //    the persisted lanUrl. When both are set and the discovered one
    //    differs (Pi just moved IPs), we go straight to the new IP
    //    without wasting a poll on the stale persisted one. Crucially this
    //    runs even when tunnelReady is false - pairing happens on-LAN, so
    //    the tile can go "Local" the instant the owner binds, with the
    //    tunnel still coming up in the background.
    final discoveredLanUrl = LanDiscoveryService.instance.lookup(config.id);
    final lanUrl = discoveredLanUrl ?? _currentLanUrl;
    if (lanUrl != null) {
      _lastEndpointReason = null;
      final lan = await _tryMoongateEndpoint(
          baseUrl: lanUrl, access: access, isLan: true, tunnelReady: tunnelReady);
      // Capture why this LAN /status attempt resolved as it did, for the
      // bug-report diagnostics (ok / http_401 / http_404 / timeout / error).
      _recordPollDiag({
        'lan_url': lanUrl,
        'lan_status': _lastEndpointReason ?? 'unknown',
        if (discoveredLanUrl != null) 'discovered_url': discoveredLanUrl,
      });
      if (lan != null) {
        if (!_disposed) _emit(lan);
        return;
      }
    }

    // 4. Tunnel via Cloudflare - only when we actually have a URL, and never
    //    in Local-only mode.
    if (!localOnly && access.tunnelUrl != null) {
      final tunnelStatus = await _tryMoongateEndpoint(
          baseUrl: access.tunnelUrl!, access: access, isLan: false, tunnelReady: true);
      _recordPollDiag({
        'tunnel_url': access.tunnelUrl,
        'tunnel_status': _lastEndpointReason ?? 'unknown',
      });
      if (tunnelStatus != null) {
        if (!_disposed) _emit(tunnelStatus);
        return;
      }

      // 5. A 401 means the token itself was rejected (e.g. invalidated
      //    server-side) - a fresh one may work, so drop the cache and try ONCE
      //    more before declaring offline. For any other failure (timeout,
      //    offline, 404) a new token can't help: the Pi simply isn't reachable,
      //    so re-minting is pure waste. Re-minting on every poll for an
      //    offline-but-still-paired printer (whose stale tunnel URL keeps this
      //    branch alive) was the dominant source of /printer-access Edge
      //    Function calls - so we skip it unless the failure was an auth reject.
      //    v0.9.71: the drop is a held one - a Pi that rejects EVERY token
      //    (clock skew) on a 3 s poll made one phone mint 1,110 times an
      //    hour; under the hold the cached token stays and the poll goes
      //    straight to the offline/waiting verdict below (step 6).
      if (_lastEndpointReason == 'http_401' &&
          PrinterAccessCache.instance.invalidateAfterReject(config.id)) {
        try {
          access = await PrinterAccessCache.instance.get(config.id);
        } catch (_) {
          if (!_disposed) _emit(PrinterStatus.offline);
          return;
        }
        if (access.tunnelUrl != null) {
          final retry = await _tryMoongateEndpoint(
              baseUrl: access.tunnelUrl!, access: access, isLan: false, tunnelReady: true);
          _recordPollDiag({
            'tunnel_url': access.tunnelUrl,
            'tunnel_status': _lastEndpointReason ?? 'unknown',
          });
          if (retry != null) {
            if (!_disposed) _emit(retry);
            return;
          }
        }
      }
    }

    // 6. All Moongate /status paths failed. Distinguish for the user:
    //    • Pi reachable (any HTTP answer) but the Moongate/Klipper stack
    //      isn't responding - e.g. the K3 printer-power toggle is off, so
    //      Moonraker may be up but Klipper isn't ('waiting').
    //    • Nothing answers anywhere, the cloud has no tunnel yet, and we
    //      only started polling moments ago → freshly paired / rebooting,
    //      so show 'starting_up' - but bounded by a grace window.
    //    • Otherwise nothing answers on any path → 'offline'.
    //
    // The grace window is the fix: a just-paired host that is genuinely
    // unreachable (powered off) never heartbeats a tunnel URL, so tunnelReady
    // stays false forever. Without the time bound the tile would sit on
    // "Starting up…" indefinitely instead of settling to offline.
    final reachable = await _isPiReachable(access, lanOnly: localOnly);
    if (reachable) {
      if (!_disposed) _emit(PrinterStatus.waiting);
      return;
    }
    if (!_disposed) {
      _emit(
        (!tunnelReady && _withinStartupGrace)
            ? PrinterStatus.startingUp
            : PrinterStatus.offline,
      );
    }
  }

  // ── LAN-only (cloudless) poll ────────────────────────────────────────────
  // A printer added from a `moongate://lan` QR has no Supabase row and no
  // tunnel. We hit the plugin's /status directly on the LAN with an empty
  // token; the lan_only plugin trusts the LAN and skips the EdDSA check, so the
  // response (and all the supplementary LAN queries, which already send no auth
  // header) come back exactly as on the cloud LAN path. No Edge calls, ever.
  Future<void> _doPollLanOnly() async {
    _firstPollAt ??= DateTime.now();
    _pollDiag = {};
    final lanUrl = _currentLanUrl;
    if (lanUrl == null) {
      if (!_disposed) _emit(PrinterStatus.offline);
      return;
    }
    final access = PrinterAccess(
      tunnelUrl:   null,
      accessToken: '',
      expiresAt:   DateTime.now().add(const Duration(days: 365)),
    );
    _lastEndpointReason = null;
    final status = await _tryMoongateEndpoint(
        baseUrl: lanUrl, access: access, isLan: true, tunnelReady: false);
    _recordPollDiag({
      'lan_only':   true,
      'lan_url':    lanUrl,
      'lan_status': _lastEndpointReason ?? 'unknown',
    });
    if (!_disposed) _emit(status ?? PrinterStatus.offline);
  }

  // ── Reachability probe ───────────────────────────────────────────────────
  // HEADs the LAN URL (if we have one and haven't been failing it) and the
  // tunnel URL. ANY HTTP response back - auth proxy's 401, nginx's 200/304
  // for the Mainsail root, even an upstream-down 502 - proves the Pi
  // answered. We only get an exception when nothing on that host is
  // listening. Used to differentiate "Klipper not running" from "Pi off"
  // after the moongate /status path has given up.
  Future<bool> _isPiReachable(PrinterAccess access, {bool lanOnly = false}) async {
    // Include the mDNS-discovered URL, not just the persisted one: right after
    // a fresh pair the LAN /status poll may have failed (owner-bind/token not
    // settled yet) so _currentLanUrl is still null - but the printer is plainly
    // on the network. Probing the discovered URL here keeps the tile on
    // "Starting up…" instead of flipping to a scary "Offline" while it settles.
    // [lanOnly] (Local-only mode) skips the tunnel probe - even a HEAD is
    // remote traffic the toggle promises not to send.
    final discovered = LanDiscoveryService.instance.lookup(config.id);
    final candidates = <String>[
      if (discovered != null) discovered,
      if (_currentLanUrl != null) _currentLanUrl!,
      if (!lanOnly && access.tunnelUrl != null) access.tunnelUrl!,
    ];
    for (final base in candidates) {
      try {
        // 4s, not 2s: a Cloudflare Quick Tunnel cold-start can exceed 2s, and a
        // slow-but-alive host should read as "reachable", not "offline".
        await http.head(Uri.parse(base)).timeout(const Duration(seconds: 4));
        return true;
      } catch (_) {
        // Refused / timeout / DNS - try next candidate
      }
    }
    return false;
  }

  /// Token-free LAN reachability check for the liveness gate: HEAD [lanUrl] and
  /// treat ANY HTTP answer (even a 401 from the auth proxy) as "the Pi is up on
  /// this network". No access token needed, so it never costs an Edge call - it's
  /// how a printer that's offline-from-the-cloud but actually reachable on the
  /// LAN (e.g. a clock-skewed Pi whose heartbeats 401) still gets polled. When
  /// the phone is remote, the private LAN IP simply fast-fails (no route).
  Future<bool> _lanHeadReachable(String lanUrl) async {
    try {
      await http.head(Uri.parse(lanUrl)).timeout(const Duration(seconds: 2));
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Authed GET helper ────────────────────────────────────────────────────
  // v0.4 puts an EdDSA auth proxy in front of Moonraker on the tunnel
  // side; un-authed calls to /printer/* and /server/* return 401, so we
  // attach the access token as Authorization: Bearer on every tunnel-side
  // GET.
  //
  // On LAN we MUST NOT send that header. The LAN request reaches Moonraker
  // directly (nginx → Moonraker over loopback, no auth proxy in the path),
  // and Moonraker treats any Authorization: Bearer as one of ITS OWN JWTs -
  // it tries to decode our EdDSA access token, fails, and returns 401
  // "JWT Decode Error". That silently broke the progress bar, chamber temp,
  // and accurate-progress metadata on LAN. LAN is trusted by subnet (and the
  // moongate /status path authenticates via ?mg_token= in the query), so no
  // Authorization header is needed - or wanted - there.
  Future<http.Response> _authedGet(
    Uri uri,
    String accessToken, {
    required bool isLan,
    required Duration timeout,
  }) {
    return http
        .get(uri,
            headers: isLan ? null : {'Authorization': 'Bearer $accessToken'})
        .timeout(timeout);
  }

  // ── Chamber sensor discovery (one call per service lifetime) ─────────────

  Future<void> _discoverChamberSensor(PrinterAccess access) async {
    // Best-effort, once per service lifetime: the discovered/persisted LAN URL
    // first, then the tunnel. v0.9.77: the tunnel is tried when the LAN call
    // FAILS, not only when no LAN URL exists. Away from home the saved LAN
    // address never answers, so before this the remote dashboard never
    // completed discovery and showed whichever chamber sensor the plugin had
    // picked (the first in config order) instead of the app's own rule, a
    // different number from the one shown at home. With neither base
    // available (fresh pair, tunnel not up) we skip and retry next poll.
    final lanBase = LanDiscoveryService.instance.lookup(config.id)
        ?? _currentLanUrl;
    for (final (base, isLan) in <(String, bool)>[
      if (lanBase != null) (lanBase, true),
      if (access.tunnelUrl != null) (access.tunnelUrl!, false),
    ]) {
      if (await _discoverObjectsFrom(base, access.accessToken, isLan: isLan)) {
        return;
      }
    }
  }

  /// One `/printer/objects/list` round trip against [base]. True once the
  /// list came back 200 and discovery is done, false to try the next base.
  /// LAN fails fast (2 s, like the status call) so an off-LAN poll is not
  /// stalled by the dead address; the tunnel gets Cloudflare headroom.
  Future<bool> _discoverObjectsFrom(String base, String accessToken,
      {required bool isLan}) async {
    try {
      final uri      = Uri.parse('$base/printer/objects/list');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: Duration(seconds: isLan ? 2 : 5));
      if (response.statusCode == 200) {
        final body    = jsonDecode(response.body) as Map<String, dynamic>;
        final objects =
            (body['result']?['objects'] as List<dynamic>?) ?? [];
        // A printer can expose several "chamber" sensors (e.g. a
        // temperature_combined "Chamber" that averages "Chamber_Rear" and
        // "Chamber_Y"). Prefer the sensor named exactly "chamber", the
        // combined or standalone reading the user means, and only fall back to
        // the first partial match when there is no exact one.
        // v0.9.77: the same four prefixes and rule the plugin applies
        // (pick_chamber_key), so LAN, tunnel and the Pi agree.
        _chamberAuto = defaultChamberKey(
            [for (final o in objects) o.toString()]);

        // Multi-toolhead: collect any extruder1, extruder2 ... (T1 and up).
        // Klipper names extra hotends extruderN; the bare `extruder` is T0 and
        // is always queried, and `extruder_stepper <name>` helpers carry a
        // space, so an exact ^extruder\d+$ match picks out only real hotends.
        final extra = <String>[];
        for (final obj in objects) {
          final key = obj.toString();
          if (RegExp(r'^extruder\d+$').hasMatch(key)) extra.add(key);
        }
        extra.sort((a, b) =>
            int.parse(a.substring(8)).compareTo(int.parse(b.substring(8))));
        _extraExtruderKeys = extra;

        // Prefer the authoritative klipper-toolchanger enumeration when the
        // printer exposes a `[toolchanger]` object: read each `[tool <name>]`
        // object (the space excludes `tool_probe ...`) for its own extruder
        // heater + tool number. This handles any heater naming the bare
        // extruderN scan would miss and yields the real active tool. If it
        // comes back empty we keep the extruderN scan above as the fallback.
        if (objects.any((o) => o.toString() == 'toolchanger')) {
          final toolKeys = objects
              .map((o) => o.toString())
              .where((k) => k.startsWith('tool '))
              .toList();
          if (toolKeys.isNotEmpty) {
            _toolchangerTools = await _queryToolMap(
                base, accessToken, toolKeys, isLan: isLan);
          }
        }

        // Only mark discovery done once the list call actually returned 200, so
        // a cold-tunnel 502/503 on the first poll retries next time instead of
        // giving up for the whole service lifetime (which left chamber blank).
        _chamberDiscovered = true;
        return true;
      }
    } catch (_) {
      // Network blip - try the next base, then again next poll.
    }
    return false;
  }

  /// One-shot query of a tool changer's `[tool <name>]` objects → the
  /// (tool number, extruder heater name) for each, sorted by number. Each tool
  /// object names its own extruder, so this is naming-agnostic. Returns empty on
  /// any failure (the caller then falls back to the extruderN scan).
  Future<List<({int number, String extruder})>> _queryToolMap(
      String base, String accessToken, List<String> toolKeys,
      {required bool isLan}) async {
    try {
      final query    = toolKeys.map(Uri.encodeComponent).join('&');
      final uri      = Uri.parse('$base/printer/objects/query?$query');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode != 200) return const [];
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final s    = body['result']?['status'] as Map<String, dynamic>?;
      if (s == null) return const [];
      final tools = <({int number, String extruder})>[];
      for (final key in toolKeys) {
        final obj = s[key] as Map<String, dynamic>?;
        if (obj == null) continue;
        final extruder = (obj['extruder'] as String?)?.trim();
        if (extruder == null || extruder.isEmpty) continue;
        tools.add((
          number:   (obj['tool_number'] as num?)?.toInt() ?? 0,
          extruder: extruder,
        ));
      }
      tools.sort((a, b) => a.number.compareTo(b.number));
      return tools;
    } catch (_) {
      return const [];
    }
  }

  // ── File metadata for accurate progress ──────────────────────────────────
  // Fetches the printing file's gcode body byte offsets (once per filename) so
  // _parseStatus can report Mainsail's "file position (relative)" progress.

  Future<void> _fetchFileMetadata(
      String baseUrl, String accessToken, String? filename,
      {required bool isLan}) async {
    if (filename == null || filename.isEmpty) return;
    if (filename == _metadataFilename) return;
    _gcodeStartByte    = null;
    _gcodeEndByte      = null;
    _slicerEstimateSec = null;
    _filamentTotalMm   = null;
    _metadataFilename  = null;
    try {
      final encoded  = Uri.encodeComponent(filename);
      final uri      = Uri.parse(
          '$baseUrl/server/files/metadata?filename=$encoded');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final result =
            jsonDecode(response.body)['result'] as Map<String, dynamic>?;
        final start = (result?['gcode_start_byte'] as num?)?.toInt();
        final end   = (result?['gcode_end_byte']   as num?)?.toInt();
        // The slicer's own numbers for the ETA blend - kept even when the
        // offsets are missing (progress just falls back, the chip still gains
        // the slicer estimate).
        _slicerEstimateSec = (result?['estimated_time'] as num?)?.toDouble();
        _filamentTotalMm   = (result?['filament_total'] as num?)?.toDouble();
        // Only cache (and stop re-fetching) once we have a usable range; a file
        // Moonraker is still analysing may omit the offsets for a moment.
        if (start != null && end != null && end > start) {
          _gcodeStartByte   = start;
          _gcodeEndByte     = end;
          _metadataFilename = filename;
        }
      }
    } catch (_) {}
  }

  // ── Moongate plugin endpoint ─────────────────────────────────────────────

  Future<PrinterStatus?> _tryMoongateEndpoint({
    required String        baseUrl,
    required PrinterAccess access,
    required bool          isLan,
    required bool          tunnelReady,
  }) async {
    try {
      // LAN: fast-fail at 2s so off-LAN polling doesn't stall.
      // Tunnel: 8s for Cloudflare Quick Tunnel cold-start latency.
      final timeout = isLan
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8);
      // v0.9.87: the access token goes in the request body, not the URL
      // (plugin_request.dart); a plugin older than 0.6.34 is asked the old
      // way after its first 405.
      // v0.9.77: name the chamber sensor the user picked (or "auto") so the
      // plugin (0.6.30+) folds that one in and judges its temperature
      // watches against it. Older plugins ignore the parameter.
      final response = await fetchPluginStatus(
        printerId: config.id,
        base:      baseUrl,
        token:     access.accessToken,
        isLan:     isLan,
        chamber:   _liveChamberSensor ?? 'auto',
        timeout:   timeout,
      );
      if (response.statusCode == 401) {
        _lastEndpointReason = 'http_401';
        return null;
      }
      if (response.statusCode != 200) {
        _lastEndpointReason = 'http_${response.statusCode}';
        return null;
      }

      final body   = jsonDecode(response.body) as Map<String, dynamic>;
      final result = body['result'] as Map<String, dynamic>;
      final status = Map<String, dynamic>.from(
          result['status'] as Map<String, dynamic>);
      PluginStatusTransport.noteVersion(
          config.id, result['plugin_version'] as String?);

      if (_chamberKey != null && status[_chamberKey!] == null) {
        await _supplementaryChamberQuery(baseUrl, access.accessToken, status,
            isLan: isLan);
      }
      // The plugin's /status only returns the first extruder, so fetch the extra
      // hotends (and the active tool) separately for a multi-toolhead printer -
      // same supplement pattern the chamber sensor uses. Prefer the toolchanger
      // path (each tool's own extruder + the active tool) and fall back to the
      // extruderN scan when this isn't a tool changer.
      if (_toolchangerTools.isNotEmpty) {
        await _supplementaryToolchangerQuery(baseUrl, access.accessToken, status,
            isLan: isLan);
      } else if (_extraExtruderKeys.isNotEmpty) {
        await _supplementaryExtruderQuery(baseUrl, access.accessToken, status,
            isLan: isLan);
      }
      if (status['display_status'] == null ||
          status['virtual_sdcard'] == null ||
          wantPosition) {
        await _supplementaryProgressQuery(baseUrl, access.accessToken, status,
            isLan: isLan);
      }
      final lightObj = _liveLightStatusObject;
      if (lightObj != null && status[lightObj] == null) {
        await _supplementaryLightQuery(
            baseUrl, access.accessToken, lightObj, status, isLan: isLan);
      }

      final stats = status['print_stats'] as Map<String, dynamic>? ?? {};
      if (stats['state'] == 'printing') {
        await _fetchFileMetadata(
            baseUrl, access.accessToken, stats['filename'] as String?,
            isLan: isLan);
      }

      // Fire-and-forget UI detection on the first successful connection so
      // the tile knows whether to show the Mainsail or Fluidd logo when no
      // webcam is configured.
      if (!_uiTypeChecked) _detectUiType(baseUrl, access.accessToken, isLan: isLan);

      _lastEndpointReason = 'ok';
      return _parseStatus(
        status: status,
        moongateResult: result,
        isLan: isLan,
        baseUrl: baseUrl,
        accessToken: access.accessToken,
        tunnelReady: tunnelReady,
      );
    } on TimeoutException {
      _lastEndpointReason = 'timeout';
      return null;
    } catch (_) {
      _lastEndpointReason = 'error';
      return null;
    }
  }

  // ── Temperature objects (v0.9.77 chamber picker) ─────────────────────────

  /// The Klipper object prefixes that report a temperature the chamber chip
  /// could show. Mirrors the plugin's TEMP_OBJECT_PREFIXES.
  static const temperatureObjectPrefixes = [
    'temperature_sensor ',
    'heater_generic ',
    'temperature_fan ',
    'temperature_combined ',
  ];

  static bool isTemperatureObject(String key) =>
      temperatureObjectPrefixes.any(key.startsWith);

  /// The part after the prefix, e.g. `temperature_sensor Chamber_Low` ->
  /// `Chamber_Low`; the key itself when it carries no prefix.
  static String sensorName(String key) {
    final i = key.indexOf(' ');
    return i < 0 ? key : key.substring(i + 1);
  }

  /// `Chamber_Low` -> `Chamber Low`, the way Mainsail's panel shows it.
  static String sensorDisplayName(String key) =>
      sensorName(key).replaceAll('_', ' ');

  static bool isChamberNamed(String key) =>
      isTemperatureObject(key) &&
      sensorName(key).toLowerCase().contains('chamber');

  /// The default chamber sensor when the user has not chosen one: the object
  /// named exactly "chamber" (any case) wins, else the first temperature
  /// object whose name contains "chamber", else null. The plugin's
  /// pick_chamber_key applies the same rule.
  static String? defaultChamberKey(List<String> objects) {
    String? partial;
    for (final key in objects) {
      if (!isChamberNamed(key)) continue;
      if (sensorName(key).toLowerCase() == 'chamber') return key;
      partial ??= key;
    }
    return partial;
  }

  /// Every temperature-reporting object the printer lists, with its live
  /// reading, for the chamber picker sheet. LAN first, then the tunnel, the
  /// same two bases discovery uses. Empty when nothing answers.
  Future<List<TemperatureSensorReading>> listTemperatureSensors() async {
    final PrinterAccess access;
    try {
      access = await PrinterAccessCache.instance.get(config.id);
    } catch (_) {
      return const [];
    }
    final lanBase = LanDiscoveryService.instance.lookup(config.id)
        ?? _currentLanUrl;
    for (final (base, isLan) in <(String, bool)>[
      if (lanBase != null) (lanBase, true),
      if (access.tunnelUrl != null) (access.tunnelUrl!, false),
    ]) {
      try {
        final timeout  = Duration(seconds: isLan ? 2 : 6);
        final listResp = await _authedGet(
            Uri.parse('$base/printer/objects/list'), access.accessToken,
            isLan: isLan, timeout: timeout);
        if (listResp.statusCode != 200) continue;
        final listBody = jsonDecode(listResp.body) as Map<String, dynamic>;
        final objects  = [
          for (final o in (listBody['result']?['objects'] as List<dynamic>?)
                  ?? const [])
            if (isTemperatureObject(o.toString())) o.toString(),
        ];
        if (objects.isEmpty) return const [];
        final query = objects.map(Uri.encodeComponent).join('&');
        final qResp = await _authedGet(
            Uri.parse('$base/printer/objects/query?$query'), access.accessToken,
            isLan: isLan, timeout: timeout);
        Map<String, dynamic>? s;
        if (qResp.statusCode == 200) {
          final qBody = jsonDecode(qResp.body) as Map<String, dynamic>;
          s = qBody['result']?['status'] as Map<String, dynamic>?;
        }
        return [
          for (final key in objects)
            TemperatureSensorReading(
              key:         key,
              temperature: ((s?[key] as Map<String, dynamic>?)?['temperature']
                      as num?)
                  ?.toDouble(),
              target: ((s?[key] as Map<String, dynamic>?)?['target'] as num?)
                      ?.toDouble() ??
                  0,
            ),
        ];
      } catch (_) {
        // Timeout / refused on this base - try the next one.
      }
    }
    return const [];
  }

  Future<void> _supplementaryChamberQuery(
      String baseUrl, String accessToken, Map<String, dynamic> status,
      {required bool isLan}) async {
    try {
      final encoded  = Uri.encodeComponent(_chamberKey!);
      final uri      = Uri.parse(
          '$baseUrl/printer/objects/query?$encoded');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final s    = body['result']?['status'] as Map<String, dynamic>?;
        final data = s?[_chamberKey!];
        if (data != null) status[_chamberKey!] = data;
      }
    } catch (_) {}
  }

  // ── Extra toolheads (multi-extruder printers) ────────────────────────────

  /// Fetches the extra hotends (`extruder1`, `extruder2`, ...) plus `toolhead`
  /// (for the currently-selected tool) in one query and folds them into
  /// [status]. The Moongate plugin's /status only carries the first extruder,
  /// so a multi-toolhead printer needs this supplement - it works on LAN and
  /// through the tunnel proxy, exactly like the chamber query.
  Future<void> _supplementaryExtruderQuery(
      String baseUrl, String accessToken, Map<String, dynamic> status,
      {required bool isLan}) async {
    try {
      final objects = [..._extraExtruderKeys, 'toolhead'];
      final query   = objects.map(Uri.encodeComponent).join('&');
      final uri      = Uri.parse('$baseUrl/printer/objects/query?$query');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final s    = body['result']?['status'] as Map<String, dynamic>?;
        if (s != null) {
          for (final key in objects) {
            if (s[key] != null) status[key] = s[key];
          }
        }
      }
    } catch (_) {}
  }

  /// Multi-toolhead supplement for a klipper-toolchanger: fetch the
  /// `toolchanger` object (for the active tool) plus each mapped tool's extruder
  /// heater (for its live temp) in one query, folded into [status]. 'extruder'
  /// (T0) is already in the plugin /status but re-querying is harmless. Pi-
  /// direct, so no added Supabase Edge calls.
  Future<void> _supplementaryToolchangerQuery(
      String baseUrl, String accessToken, Map<String, dynamic> status,
      {required bool isLan}) async {
    try {
      final objects = <String>{
        'toolchanger',
        for (final t in _toolchangerTools) t.extruder,
      }.toList();
      final query    = objects.map(Uri.encodeComponent).join('&');
      final uri      = Uri.parse('$baseUrl/printer/objects/query?$query');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final s    = body['result']?['status'] as Map<String, dynamic>?;
        if (s != null) {
          for (final key in objects) {
            if (s[key] != null) status[key] = s[key];
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _supplementaryProgressQuery(
      String baseUrl, String accessToken, Map<String, dynamic> status,
      {required bool isLan}) async {
    try {
      // The Single-printer dashboard's X Y Z readout rides this same query.
      final query = wantPosition
          ? 'display_status&virtual_sdcard&webhooks&toolhead=position,homed_axes'
          : 'display_status&virtual_sdcard&webhooks';
      final uri = Uri.parse('$baseUrl/printer/objects/query?$query');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final s    = body['result']?['status'] as Map<String, dynamic>?;
        if (s != null) {
          if (status['display_status'] == null && s['display_status'] != null) {
            status['display_status'] = s['display_status'];
          }
          if (status['virtual_sdcard'] == null && s['virtual_sdcard'] != null) {
            status['virtual_sdcard'] = s['virtual_sdcard'];
          }
          // Klipper health - drives the tile's after-E-STOP restart button.
          if (s['webhooks'] != null) status['webhooks'] = s['webhooks'];
          // Position + homed axes merge INTO any toolhead object already
          // folded in (a multi-toolhead printer's carries the active extruder).
          final head = s['toolhead'];
          if (wantPosition && head is Map<String, dynamic>) {
            final existing = status['toolhead'];
            status['toolhead'] = existing is Map<String, dynamic>
                ? {...existing, ...head}
                : head;
          }
        }
      }
    } catch (_) {}
  }

  // ── Light status object (v0.9.8) ─────────────────────────────────────────

  Future<void> _supplementaryLightQuery(String baseUrl, String accessToken,
      String object, Map<String, dynamic> status, {required bool isLan}) async {
    try {
      final encoded  = Uri.encodeComponent(object);
      final uri      = Uri.parse('$baseUrl/printer/objects/query?$encoded');
      final response = await _authedGet(
          uri, accessToken,
          isLan: isLan,
          timeout: const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final s    = body['result']?['status'] as Map<String, dynamic>?;
        final data = s?[object];
        if (data != null) status[object] = data;
      }
    } catch (_) {}
  }

  /// Interpret a light object's Klipper status into on/off. `output_pin` exposes
  /// a `value` (0..1, on if > 0); LED types (led / neopixel / dotstar) expose
  /// `color_data` as a list of [r,g,b,w] channels - on if any channel of any
  /// pixel is lit. Null when the shape isn't recognised.
  static bool? _interpretLight(dynamic data) {
    if (data is! Map) return null;
    final value = data['value'];
    if (value is num) return value > 0;
    final colorData = data['color_data'];
    if (colorData is List) {
      for (final px in colorData) {
        if (px is List) {
          for (final ch in px) {
            if (ch is num && ch > 0) return true;
          }
        }
      }
      return false;
    }
    return null;
  }

  /// go2rtc rewrite: a go2rtc camera configured in Mainsail (or pasted as a
  /// custom URL) points at the PLAYER PAGE - `.../stream.html?src=NAME` with
  /// an optional `mode=` - which is HTML, so the snapshot loop can never
  /// render a frame from it. go2rtc serves a single JPEG of the same source
  /// at `.../api/frame.jpeg?src=NAME`, so rewrite to that. Path handled
  /// segment-wise so a reverse-proxy subpath (e.g. `/go2rtc/stream.html`)
  /// survives. Anything that isn't a go2rtc player URL returns null.
  @visibleForTesting
  static String? go2rtcFrameUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;
    final segs = uri.pathSegments;
    if (segs.isEmpty || segs.last.toLowerCase() != 'stream.html') return null;
    final src = uri.queryParameters['src'];
    if (src == null || src.isEmpty) return null;
    return uri.replace(
      pathSegments:    [...segs.sublist(0, segs.length - 1), 'api', 'frame.jpeg'],
      queryParameters: {'src': src},
    ).toString();
  }

  static bool _sameFrontends(
      List<PrinterFrontend> a, List<PrinterFrontend> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Parse the plugin's `webcams` list (0.6.22+) into [PrinterWebcam]s,
  /// falling back to ONE entry synthesised from the legacy flat webcam_*
  /// fields when the list is absent or empty (older plugin) - downstream
  /// code then has a single shape either way. Empty only when the poll
  /// carried no webcam info at all (e.g. no plugin path).
  @visibleForTesting
  static List<PrinterWebcam> parseWebcamList(
      Map<String, dynamic>? moongateResult) {
    if (moongateResult == null) return const [];
    final raw  = moongateResult['webcams'];
    final cams = <PrinterWebcam>[];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        cams.add(PrinterWebcam(
          name:             (e['name'] as String?)?.trim() ?? '',
          uid:              (e['uid']  as String?)?.trim(),
          snapshotPath:     e['snapshot_path'] as String?,
          flipH:            (e['flip_horizontal'] as bool?) ?? false,
          flipV:            (e['flip_vertical']   as bool?) ?? false,
          rotation:         (e['rotation']        as num?)?.toInt() ?? 0,
          targetFps:        (e['target_fps']      as num?)?.toInt() ?? 15,
          streamExternal:   (e['stream_external']   as String?)?.trim(),
          snapshotExternal: (e['snapshot_external'] as String?)?.trim(),
        ));
      }
    }
    if (cams.isNotEmpty) return cams;
    final snapshotPath = moongateResult['webcam_snapshot_path'] as String?;
    final streamExt    = (moongateResult['webcam_stream_external']   as String?)?.trim();
    final snapExt      = (moongateResult['webcam_snapshot_external'] as String?)?.trim();
    final hasAny = (snapshotPath != null && snapshotPath.isNotEmpty) ||
        (streamExt != null && streamExt.isNotEmpty) ||
        (snapExt   != null && snapExt.isNotEmpty);
    if (!hasAny) return const [];
    return [
      PrinterWebcam(
        name:             '',
        snapshotPath:     snapshotPath,
        flipH:            (moongateResult['webcam_flip_horizontal'] as bool?) ?? false,
        flipV:            (moongateResult['webcam_flip_vertical']   as bool?) ?? false,
        rotation:         (moongateResult['webcam_rotation']    as num?)?.toInt() ?? 0,
        targetFps:        (moongateResult['webcam_target_fps']  as num?)?.toInt() ?? 15,
        streamExternal:   streamExt,
        snapshotExternal: snapExt,
      ),
    ];
  }

  /// True when the plugin found no camera entry at all - a 0.6.22+ plugin
  /// sends `webcams` as an empty list - and its flat fields hold only the
  /// defaults it fills in for that case: the standard snapshot path and no
  /// external address. [parseWebcamList] still synthesises one entry from
  /// them, so the tile gets a quiet try at the standard path (a stock
  /// Crowsnest answers there with no entry), but a failure on such an entry
  /// means "no camera", not "check its address". A plugin older than 0.6.22
  /// sends no list, so its default path is taken at face value.
  @visibleForTesting
  static bool webcamIsUnconfiguredGuess(Map<String, dynamic>? moongateResult) {
    if (moongateResult == null) return false;
    final raw = moongateResult['webcams'];
    if (raw is! List || raw.isNotEmpty) return false;
    String? nonEmpty(Object? v) {
      final t = (v as String?)?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }
    if (nonEmpty(moongateResult['webcam_stream_external'])   != null ||
        nonEmpty(moongateResult['webcam_snapshot_external']) != null) {
      return false;
    }
    return nonEmpty(moongateResult['webcam_snapshot_path']) ==
        kDefaultWebcamPath;
  }

  /// The camera [key] names, else the first (a deleted/renamed pick must
  /// fall back to camera 1 rather than blank the tile). Null only when
  /// [cams] is empty. Also used by the camera picker sheet to mark the
  /// active row, so sheet and poll can never disagree on the fallback.
  static PrinterWebcam? selectWebcam(List<PrinterWebcam> cams, String? key) {
    if (cams.isEmpty) return null;
    if (key != null && key.isNotEmpty) {
      for (final c in cams) {
        if (c.key == key) return c;
      }
    }
    return cams.first;
  }

  // ── Shared status parser (unchanged from v0.2.x logic) ───────────────────

  PrinterStatus _parseStatus({
    required Map<String, dynamic> status,
    required Map<String, dynamic>? moongateResult,
    required bool                 isLan,
    required String               baseUrl,
    required String               accessToken,
    required bool                 tunnelReady,
  }) {
    final printStats = status['print_stats'] as Map<String, dynamic>? ?? {};
    final extruder   = status['extruder']    as Map<String, dynamic>? ?? {};
    final heaterBed  = status['heater_bed']  as Map<String, dynamic>? ?? {};

    Map<String, dynamic>? chamberSensor = _chamberKey != null
        ? status[_chamberKey!] as Map<String, dynamic>?
        : null;
    if (chamberSensor == null) {
      // Fallback when discovery has not set a key yet: scan whatever sensors
      // are in this payload for a chamber one, case-insensitively, so a
      // mixed-case name like "Chamber" is caught too.
      for (final entry in status.entries) {
        final k = entry.key.toLowerCase();
        if ((k.startsWith('temperature_sensor ') ||
             k.startsWith('heater_generic ') ||
             k.startsWith('temperature_fan ')) &&
            k.contains('chamber')) {
          final v = entry.value;
          if (v is Map<String, dynamic>) chamberSensor = v;
          break;
        }
      }
    }

    final displayStatus = status['display_status'] as Map<String, dynamic>? ?? {};
    final virtualSdcard = status['virtual_sdcard'] as Map<String, dynamic>? ?? {};

    final state = (printStats['state'] as String?) ?? 'startup';

    final double displayProg =
        (displayStatus['progress'] as num?)?.toDouble() ?? 0.0;
    final double sdcardProg =
        (virtualSdcard['progress'] as num?)?.toDouble() ?? 0.0;
    final double? filePosition =
        (virtualSdcard['file_position'] as num?)?.toDouble();

    // File-relative progress - matches Mainsail's default and the notification
    // (single source of truth in computePrintProgress). The slicer-time
    // estimate that used to lead here read several % ahead of Mainsail.
    final double progress = computePrintProgress(
      filePosition:    filePosition,
      gcodeStartByte:  _gcodeStartByte,
      gcodeEndByte:    _gcodeEndByte,
      displayProgress: displayProg,
      sdcardProgress:  sdcardProg,
    );

    // v0.9.59 multicam: every camera the plugin reports (0.6.22+ sends the
    // full list; older plugins yield one synthesised entry) plus the one the
    // user picked from the tile's switcher. Everything below - the persisted
    // transforms, the snapshot URL, the external-camera routing - runs on
    // the SELECTED camera, so a switch simply re-runs this path next poll.
    final webcams  = parseWebcamList(moongateResult);
    final selected = selectWebcam(webcams, _liveSelectedWebcam);
    // v0.9.84: the web interfaces the Pi serves (plugin 0.6.32+; [] before).
    final frontends = parseFrontendList(moongateResult);

    // Persist the selected camera's transform info - keeps the tile correct
    // on next launch. Also pick up the Pi's local_ip if it surfaced, so
    // future polls can try LAN first.
    if (moongateResult != null) {
      final flipH    = selected?.flipH     ?? false;
      final flipV    = selected?.flipV     ?? false;
      final rotation = selected?.rotation  ?? 0;
      final fps      = selected?.targetFps ?? 15;
      PrinterRegistry.instance.updateWebcamInfo(
        config.id,
        flipH:     flipH,
        flipV:     flipV,
        rotation:  rotation,
        targetFps: fps,
      ).ignore();

      // v0.9.84: remember the interfaces the Pi serves (plugin 0.6.32+), so
      // the printer page's pre-warm on the next cold start already knows
      // about a second UI. Only a non-empty list is persisted: the first
      // poll after a Moonraker restart answers [] while the plugin's probe
      // is still running, and that must not wipe what we know.
      if (frontends.isNotEmpty && !_sameFrontends(frontends, config.frontends)) {
        PrinterRegistry.instance.updateFrontends(config.id, frontends).ignore();
      }

      final lip  = moongateResult['local_ip']  as String?;
      final port = (moongateResult['http_port'] as num?)?.toInt() ?? 80;
      if (lip != null && lip.isNotEmpty && lip != 'localhost') {
        final newLanUrl = port == 80 ? 'http://$lip' : 'http://$lip:$port';
        // Update the service's mutable copy IMMEDIATELY so the very next
        // poll tries LAN first. Also persist to the registry for cold-start.
        _currentLanUrl = newLanUrl;
        PrinterRegistry.instance.updateLanUrl(config.id, newLanUrl).ignore();
      }

      // Record the Pi's plugin version in this poll's diagnostics so a bug
      // report shows which plugin the printer is actually running (absent =
      // pre-v0.6.4 plugin that doesn't report it yet - itself a useful signal).
      final pluginVersion = moongateResult['plugin_version'] as String?;
      if (pluginVersion != null && pluginVersion.isNotEmpty) {
        _recordPollDiag({'plugin_version': pluginVersion});
      }
    }

    // Which camera does this tile fetch? Precedence (override > auto-detected
    // > Pi snapshot path), URL building for both transport paths, and the
    // dead-override fallback all live in [resolveWebcamSource] (pure,
    // unit-tested). This block only supplies the live inputs: the override
    // value, its hard-failure verdict from the session's fetch history, and
    // the per-value latch that keeps the fallback from flapping (the
    // fallback's own first success resets the counters - see
    // [_customDownForUrl]). The probe URL mirrors what WebcamView actually
    // fetched for the override: on LAN the (go2rtc-normalised) URL itself,
    // tunnelled the Pi's /mg-extcam relay path (queries are redacted in the
    // diag, so the relay path stands in for whatever it forwarded to).
    final customUrl = _liveCustomCameraUrl?.trim();
    final customFetchProbe = customUrl == null || customUrl.isEmpty
        ? null
        : isLan
            ? (go2rtcFrameUrl(customUrl) ?? customUrl)
            : '$baseUrl/mg-extcam';
    final customDead = customFetchProbe != null &&
        WebcamFetchDiag.consecutiveHardFailures(config.id, customFetchProbe) >=
            kDeadCameraThreshold;

    // The same verdict for the printer's own reported camera (the external
    // auto-detect if present, else its snapshot path). A webcam entry can
    // outlive the camera service it points at - the field case: go2rtc
    // swapped for Crowsnest, the Mainsail entry never updated - and the
    // plugin faithfully reports the dead address forever. The probe mirrors
    // what WebcamView actually fetches for that camera on this transport.
    String? nonEmpty(String? s) {
      final t = s?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }
    final nativeExternal = nonEmpty(selected?.snapshotExternal) ??
        nonEmpty(selected?.streamExternal);
    final nativePath  = nonEmpty(selected?.snapshotPath);
    final nativeValue = nativeExternal ?? nativePath;
    final nativeFetchProbe = nativeExternal != null
        ? (isLan
            ? (go2rtcFrameUrl(nativeExternal) ?? nativeExternal)
            : '$baseUrl/mg-extcam')
        : nativePath != null
            ? '$baseUrl$nativePath'
            : null;
    final nativeDead = nativeFetchProbe != null &&
        WebcamFetchDiag.consecutiveHardFailures(config.id, nativeFetchProbe) >=
            kDeadCameraThreshold;

    final source = resolveWebcamSource(
      customUrl:     customUrl,
      autoSnapshot:  selected?.snapshotExternal,
      autoStream:    selected?.streamExternal,
      snapshotPath:  selected?.snapshotPath,
      baseUrl:       baseUrl,
      isLan:         isLan,
      accessToken:   accessToken,
      customDead:    customDead,
      customLatched: _customDownForUrl != null && _customDownForUrl == customUrl,
      nativeDead:    nativeDead,
      nativeLatched: _nativeDownForUrl != null && _nativeDownForUrl == nativeValue,
    );
    _customDownForUrl = source.customCameraDown     ? customUrl   : null;
    _nativeDownForUrl = source.configuredCameraDown ? nativeValue : null;
    final webcamSnapshotUrl = source.url;
    final webcamIsExternal  = source.isExternal;
    // No entry anywhere: the URL above is the plugin's standard-path
    // default, tried quietly. A failure on it reads as "no camera" in the
    // tile, not as an address to check (webcamIsUnconfiguredGuess).
    final webcamIsGuess = (customUrl == null || customUrl.isEmpty) &&
        !webcamIsExternal &&
        webcamIsUnconfiguredGuess(moongateResult);

    final lightObj = _liveLightStatusObject;
    final bool? lightOn =
        lightObj != null ? _interpretLight(status[lightObj]) : null;

    // Klipper health from Moonraker's webhooks object: "shutdown" (e.g. after an
    // emergency stop) or "error" means the machine needs a firmware restart to
    // come back - the tile then shows a restart button instead of the E-STOP
    // triangle. (Also corrects the misleading "idle" a shut-down printer showed.)
    final webhooks       = status['webhooks'] as Map<String, dynamic>?;
    final klippyState    = webhooks?['state'] as String?;
    final klippyShutdown =
        klippyState == 'shutdown' || klippyState == 'error';

    // Multi-toolhead list, built from whatever extruder objects are present in
    // the merged status map. On plugin 0.6.12+ the /status call itself carries
    // every extruder + toolhead + toolchanger, so this works even when the app's
    // own object queries can't get through (e.g. a remote / VPN client); on
    // older plugins the supplements above fold the same objects in when they
    // can. Active tool: the toolchanger's tool_number, else toolhead.extruder. A
    // single-hotend printer yields just T0, so the tile shows the grid only when
    // there's more than one.
    final activeToolNum =
        ((status['toolchanger'] as Map<String, dynamic>?)?['tool_number']
                as num?)
            ?.toInt();
    final activeKey =
        (status['toolhead'] as Map<String, dynamic>?)?['extruder'] as String?;
    final toolheads = <ToolheadTemp>[];
    for (final key in status.keys) {
      if (key != 'extruder' && !_extruderNumRe.hasMatch(key)) continue;
      final obj = status[key] as Map<String, dynamic>?;
      if (obj == null || obj.isEmpty) continue;
      final idx = key == 'extruder' ? 0 : int.tryParse(key.substring(8)) ?? 0;
      toolheads.add(ToolheadTemp(
        index:  idx,
        temp:   (obj['temperature'] as num?)?.toDouble() ?? 0,
        target: (obj['target']      as num?)?.toDouble() ?? 0,
        active: activeToolNum != null
            ? idx == activeToolNum
            : key == (activeKey ?? 'extruder'),
      ));
    }
    toolheads.sort((a, b) => a.index.compareTo(b.index));

    // Single-printer dashboard: X Y Z + homed axes (only when requested, see
    // [wantPosition]) and the slicer's layer counts when it reports them.
    final toolhead = status['toolhead'] as Map<String, dynamic>?;
    final rawPos   = toolhead?['position'];
    final position = rawPos is List && rawPos.length >= 3
        ? [for (final v in rawPos.take(3)) (v as num?)?.toDouble() ?? 0.0]
        : null;
    final layerInfo = printStats['info'] as Map<String, dynamic>?;

    return PrinterStatus(
      state:              state,
      progress:           progress,
      printDurationSec:   (printStats['print_duration']  as num?)?.toDouble() ?? 0,
      filamentUsedMm:     (printStats['filament_used']   as num?)?.toDouble(),
      filamentTotalMm:    _filamentTotalMm,
      slicerEstimateSec:  _slicerEstimateSec,
      hotendTemp:         (extruder['temperature']       as num?)?.toDouble() ?? 0,
      hotendTarget:       (extruder['target']            as num?)?.toDouble() ?? 0,
      bedTemp:            (heaterBed['temperature']      as num?)?.toDouble() ?? 0,
      bedTarget:          (heaterBed['target']           as num?)?.toDouble() ?? 0,
      chamberTemp:        (chamberSensor?['temperature'] as num?)?.toDouble() ?? 0,
      chamberTarget:      (chamberSensor?['target']      as num?)?.toDouble() ?? 0,
      toolheads:          toolheads,
      filename:           printStats['filename']         as String?,
      connection:         isLan ? PrinterConnection.local : PrinterConnection.remote,
      tunnelReady:        tunnelReady,
      webcamSnapshotUrl:  webcamSnapshotUrl,
      webcamFlipH:     selected?.flipH     ?? false,
      webcamFlipV:     selected?.flipV     ?? false,
      webcamRotation:  selected?.rotation  ?? 0,
      webcamTargetFps: selected?.targetFps ?? 15,
      webcamIsExternal: webcamIsExternal,
      webcamIsGuess:    webcamIsGuess,
      webcams:          webcams,
      frontends:        frontends,
      lightOn:          lightOn,
      klippyShutdown:   klippyShutdown,
      pluginVersion:    moongateResult?['plugin_version'] as String?,
      pluginCanSelfUpdate:
          (moongateResult?['plugin_can_self_update'] as bool?) ?? false,
      customCameraDown: source.customCameraDown,
      configuredCameraDown: source.configuredCameraDown,
      tempWatches:      TempWatchInfo.listFromJson(moongateResult?['temp_watches']),
      filaments:        LoadedFilament.listFromJson(moongateResult?['filaments']),
      queue:            PrintQueue.fromPlugin(moongateResult?['job_queue']),
      position:         position,
      homedAxes:        toolhead?['homed_axes'] as String?,
      currentLayer:     (layerInfo?['current_layer'] as num?)?.toInt(),
      totalLayer:       (layerInfo?['total_layer']   as num?)?.toInt(),
    );
  }
}

// ── Webcam source selection ───────────────────────────────────────────────────
//
// Which camera should the tile fetch this poll? Pure and top-level so the
// precedence - and especially the dead-camera fallbacks - is unit-testable
// without a service or network. Precedence: a healthy user override (the tile
// gear) > a camera auto-detected from Mainsail's webcam config > the plain Pi
// snapshot path. A custom override whose address keeps hard-failing
// ([customDead], measured against the shared [kDeadCameraThreshold]) is set
// aside in favour of the printer's own camera when one exists - visibly, via
// [PrinterStatus.customCameraDown] - because a pinned-but-dead address
// otherwise masks a perfectly good camera forever (the field case: a
// forgotten phone-webcam experiment left in the gear dialog). With nothing to
// fall back to, the override stays and the tile's plain unreachable state
// tells the truth as before. The override itself is never modified.
//
// The printer's own reported camera gets the same treatment ([nativeDead] /
// [nativeLatched]): a webcam entry can outlive the camera service it points
// at (the field case: go2rtc swapped for Crowsnest, the Mainsail entry never
// updated - both broke identically because Mainsail honours the same entry),
// and the plugin faithfully reports the dead address forever. Once hard-dead
// it yields ONE hop toward the default snapshot path - a dead auto-detect
// falls to the Pi snapshot path (for an external-only entry the plugin
// already fills that with the default), a dead non-default path falls to
// [kDefaultWebcamPath] itself - and never further: when the hop lands on
// another dead address the unreachable state tells the truth as before.
// Visible via [PrinterStatus.configuredCameraDown]; the entry stays the
// user's (Mainsail's) to fix, and fixing it re-arms the selection on the
// next poll because the reported value changes.

/// The snapshot path every standard Crowsnest / mjpg-streamer install
/// answers on - the plugin's own no-entry default (`_default_path` in
/// klipper-plugin/moongate_standalone.py), used here as the one-hop fallback
/// guess when the configured camera is dead.
const String kDefaultWebcamPath = '/webcam/?action=snapshot';

class WebcamSource {
  /// Absolute, ready-to-fetch URL (mg_token included when tunnelled), or
  /// null when this printer has no camera at all.
  final String? url;

  /// True when [url] is an external camera (override or auto-detected) - the
  /// widget then uses the MJPEG-aware single-frame fetcher.
  final bool isExternal;

  /// True when a set-aside dead override is why [url] is the printer's own
  /// camera - drives the tile's tappable notice.
  final bool customCameraDown;

  /// True when the printer's own reported camera was set aside as dead and
  /// [url] is the default-path fallback - drives the tile's sibling notice.
  final bool configuredCameraDown;

  const WebcamSource(
      {this.url,
      this.isExternal = false,
      this.customCameraDown = false,
      this.configuredCameraDown = false});
}

WebcamSource resolveWebcamSource({
  required String? customUrl,
  required String? autoSnapshot,
  required String? autoStream,
  required String? snapshotPath,
  required String  baseUrl,
  required bool    isLan,
  required String  accessToken,
  required bool    customDead,
  required bool    customLatched,
  required bool    nativeDead,
  required bool    nativeLatched,
}) {
  // A Pi-served snapshot URL from a relative path. Tunnel-side carries the
  // EdDSA token in the query string because Image.network can't set headers
  // or cookies - the auth proxy accepts mg_token via query as a documented
  // fallback (see klipper-plugin/moongate_authproxy.py). LAN-side needs no
  // auth because Moonraker / nginx trust the subnet.
  String buildPathUrl(String path) {
    if (isLan) return '$baseUrl$path';
    final sep = path.contains('?') ? '&' : '?';
    return '$baseUrl$path${sep}mg_token=${Uri.encodeComponent(accessToken)}';
  }

  String? pathUrl;
  final path = snapshotPath;
  if (path != null && path.isNotEmpty) {
    pathUrl = buildPathUrl(path);
  }

  // Candidate external URLs, each normalised through the go2rtc player-page
  // rewrite (a pasted player URL is HTML, not an image - swap it for the
  // single-frame endpoint so the tile actually gets frames).
  String? normalise(String? u) {
    final t = u?.trim();
    if (t == null || t.isEmpty) return null;
    return PrinterStatusService.go2rtcFrameUrl(t) ?? t;
  }

  var custom = normalise(customUrl);
  var auto   = normalise(autoSnapshot) ?? normalise(autoStream);

  // A dead (or already set-aside) override yields to the printer's own
  // camera - but only when there IS one to yield to.
  var customCameraDown = false;
  if (custom != null &&
      (customDead || customLatched) &&
      (auto != null || pathUrl != null)) {
    custom = null;
    customCameraDown = true;
  }

  // With no healthy override in charge, a dead (or already set-aside)
  // printer camera takes its one hop toward the default snapshot path.
  var configuredCameraDown = false;
  if (custom == null && (nativeDead || nativeLatched)) {
    if (auto != null) {
      if (pathUrl != null) {
        auto = null;
        configuredCameraDown = true;
      }
    } else if (path != null && path.isNotEmpty && path != kDefaultWebcamPath) {
      pathUrl = buildPathUrl(kDefaultWebcamPath);
      configuredCameraDown = true;
    }
  }

  // External cameras are absolute LAN URLs - typically an MJPEG stream from
  // a phone webcam. On LAN we fetch them directly; remote we route through
  // the Pi's /mg-extcam proxy, which only ever forwards to private LAN IPs
  // (see klipper-plugin/moongate_authproxy.py).
  final external = custom ?? auto;
  if (external != null) {
    final url = isLan
        ? external
        : '$baseUrl/mg-extcam?u=${Uri.encodeComponent(external)}'
            '&mg_token=${Uri.encodeComponent(accessToken)}';
    return WebcamSource(
        url: url,
        isExternal: true,
        customCameraDown: customCameraDown,
        configuredCameraDown: configuredCameraDown);
  }
  return WebcamSource(
      url: pathUrl,
      customCameraDown: customCameraDown,
      configuredCameraDown: configuredCameraDown);
}

/// One temperature-reporting Klipper object with its live reading, as listed
/// by [PrinterStatusService.listTemperatureSensors] for the chamber picker
/// (v0.9.77). [temperature] is null when the query did not answer.
class TemperatureSensorReading {
  final String  key;
  final double? temperature;
  final double  target;

  const TemperatureSensorReading({
    required this.key,
    this.temperature,
    this.target = 0,
  });

  String get name => PrinterStatusService.sensorDisplayName(key);
  bool get isChamberNamed => PrinterStatusService.isChamberNamed(key);
}
