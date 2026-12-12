import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/print_history.dart';
import '../models/printer_config.dart';
import 'lan_discovery_service.dart';
import 'plugin_request.dart';
import 'printer_access_cache.dart';
import 'printer_registry.dart';
import 'supabase_service.dart';

typedef MotionPanelState = ({
  String homedAxes,
  List<double> position,
  bool forceMoveEnabled,
});

MotionPanelState parseMotionPanelState(Map<String, dynamic> response) {
  final status = response['result']?['status'] as Map<String, dynamic>? ?? {};
  final toolhead = status['toolhead'] as Map<String, dynamic>? ?? {};
  final configfile = status['configfile'] as Map<String, dynamic>? ?? {};
  final settings = configfile['settings'] as Map<String, dynamic>? ?? {};
  final forceMove = settings['force_move'] as Map<String, dynamic>? ?? {};
  final enabled = forceMove['enable_force_move'];
  return (
    homedAxes: (toolhead['homed_axes'] as String? ?? '').toLowerCase(),
    position: (toolhead['position'] as List<dynamic>? ?? const [])
        .whereType<num>()
        .map((value) => value.toDouble())
        .toList(),
    forceMoveEnabled: enabled == true || enabled.toString().toLowerCase() == 'true',
  );
}

/// Sends print-control commands to the Moongate plugin.
///
/// v0.3.0: each call fetches a fresh `{tunnel_url, access_token}` from
/// Supabase (via [PrinterAccessCache]) before hitting the Pi. The plugin
/// validates the EdDSA token and proxies the action through to Klipper.
class PrintControlService {
  final PrinterConfig config;
  PrintControlService(this.config);

  /// Send a print control action.
  /// [action]: `pause` | `resume` | `cancel` | `firmware_restart` | `emergency_stop`
  /// Returns `true` if the Pi accepted the command.
  /// Freshest LAN base for this printer: what the status service last learned
  /// (registry-live), else the construction-time config. Used by the LAN-only
  /// (cloudless) path, which has no tunnel to fall back to.
  String? _liveLanUrl() =>
      PrinterRegistry.instance.printers
          .firstWhere((p) => p.id == config.id, orElse: () => config)
          .lanUrl ??
      config.lanUrl;

  /// Live lanOnly flag - the registry copy wins over the construction-time
  /// config so a Direct-mode toggle takes effect on the next action without
  /// recreating this service.
  bool get _liveLanOnly =>
      PrinterRegistry.instance.printers
          .firstWhere((p) => p.id == config.id, orElse: () => config)
          .lanOnly;

  Future<bool> sendAction(String action) async {
    // Cloudless LAN-only printer: hit the plugin over the LAN with no token
    // (the lan_only plugin trusts the LAN). No Supabase, no tunnel fallback.
    if (_liveLanOnly) {
      final lanUrl = _liveLanUrl();
      if (lanUrl == null) return false;
      return _send(lanUrl, '', action,
                   isLan: true, timeout: const Duration(seconds: 3));
    }

    if (!SupabaseService.instance.ready) return false;

    PrinterAccess access;
    try {
      access = await PrinterAccessCache.instance.get(config.id);
    } catch (_) {
      return false;
    }

    // v0.5.0: pick the freshest available LAN URL.
    //   1. A discovered URL from mDNS (= what the Pi is *currently*
    //      advertising on the LAN - survives DHCP IP changes).
    //   2. The registry-live lanUrl (what the status service most
    //      recently learned from a successful /status response). This
    //      read closes the v0.4.x bug where the control service captured
    //      `config.lanUrl` at construction and never re-read it, so an
    //      IP change picked up by the status service didn't propagate to
    //      pause/resume/cancel until the tile was rebuilt.
    //   3. Fall through to the construction-time config.lanUrl if the
    //      registry entry has vanished (race during printer removal).
    //
    // See docs/v0.5-lan-discovery-design.md §8.2 and §10.2.
    final discovered = LanDiscoveryService.instance.lookup(config.id);
    final live = PrinterRegistry.instance.printers
        .firstWhere(
          (p) => p.id == config.id,
          orElse: () => config,
        )
        .lanUrl;
    final lanUrl = discovered ?? live;
    if (lanUrl != null &&
        await _send(lanUrl, access.accessToken, action,
                    isLan: true, timeout: const Duration(seconds: 2))) {
      return true;
    }

    // Tunnel only when the cloud has reported one. v0.5.0: a freshly-paired
    // printer can be controlled over LAN before its tunnel exists, so a null
    // tunnel here is normal, not a failure.
    if (access.tunnelUrl != null &&
        await _send(access.tunnelUrl!, access.accessToken, action,
                    isLan: false, timeout: const Duration(seconds: 10))) {
      return true;
    }

    // 401 / network blip - drop the cache and retry tunnel once with a
    // fresh token. LAN already tried.
    PrinterAccessCache.instance.invalidateAfterReject(config.id);
    try {
      access = await PrinterAccessCache.instance.get(config.id);
    } catch (_) {
      return false;
    }
    if (access.tunnelUrl == null) return false;
    return _send(access.tunnelUrl!, access.accessToken, action,
                 isLan: false, timeout: const Duration(seconds: 10));
  }

  /// Ask the plugin to update itself via Moonraker's update manager
  /// (plugin 0.6.16+, advertised as `plugin_can_self_update` in /status).
  /// Returns true when the printer ACCEPTED the request - the update itself
  /// runs on the Pi in the background and ends in a Moonraker restart, so
  /// completion is observed by the tile's normal /status polls reporting the
  /// new plugin_version (which clears the update badge by itself).
  Future<bool> updatePlugin() => sendAction('update_plugin');

  // v0.9.87: the token and the action go in the JSON body, nothing in the
  // URL (plugin_request.dart). Moonraker merges the body into the request
  // arguments, so every plugin version reads them where it always did.
  Future<bool> _send(
    String baseUrl,
    String token,
    String action, {
    required bool     isLan,
    required Duration timeout,
  }) async {
    try {
      final response = await controlRequest(
        base:   baseUrl,
        token:  token,
        isLan:  isLan,
        action: action,
      ).send().timeout(timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── G-code library: list stored files + start a print ─────────────────────
  //
  // These talk to Moonraker directly (not the plugin's /control endpoint),
  // mirroring how PrinterStatusService already pulls /printer/objects/query
  // and /server/files/metadata: on LAN no auth header (Moonraker trusts the
  // subnet), on the tunnel a Bearer token (the auth proxy gates it). So the
  // feature needs no plugin update - it rides the same transparent proxy.

  /// List the G-code files stored on the printer (Moonraker `gcodes` root),
  /// newest first, together with the connection (LAN or tunnel) that answered
  /// - so [fetchThumbnail] can reuse that exact path instead of re-probing LAN
  /// on every row (the per-row LAN timeout is what stalled thumbnails on the
  /// tunnel). Returns null when every path failed; the file list may be empty
  /// when the printer simply has no files yet.
  Future<GcodeListing?> listGcodes() async {
    String? winBase;
    var winLan = false;
    final files = await _viaLanThenTunnel<List<GcodeFile>>(
        (base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/server/files/list?root=gcodes');
        final resp = await http
            .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final result =
            (jsonDecode(resp.body)['result'] as List<dynamic>?) ?? const [];
        final files = result
            .whereType<Map<String, dynamic>>()
            .map(GcodeFile.fromJson)
            .where((f) => f.isGcode)
            .toList()
          ..sort((a, b) => b.modified.compareTo(a.modified));
        winBase = base;
        winLan = isLan;
        return files;
      } catch (_) {
        return null;
      }
    });
    if (files == null || winBase == null) return null;
    return GcodeListing(files: files, base: winBase!, isLan: winLan);
  }

  /// Start printing a stored file by its `gcodes`-relative path. LAN-first,
  /// then tunnel; returns true once Moonraker accepts the start.
  Future<bool> startPrint(String filename) async {
    final ok = await _viaLanThenTunnel((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/printer/print/start'
            '?filename=${Uri.encodeComponent(filename)}');
        final resp = await http
            .post(uri,
                headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        // null (not false) on a non-200 so the next path is still tried - a LAN
        // Moonraker that rejects an untrusted POST falls back to the tunnel.
        return resp.statusCode == 200 ? true : null;
      } catch (_) {
        return null;
      }
    });
    return ok ?? false;
  }

  // ── Klipper macros: list the defined macros + run one ──────────────────────
  //
  // Same transparent-proxy story as the G-code calls above: `printer/objects/
  // list` and `printer/gcode/script` are core Moonraker endpoints, so on LAN
  // they go header-less and on the tunnel they carry the Bearer token the auth
  // proxy gates - no plugin update needed. `objects/query` is already used by
  // PrinterStatusService over the tunnel, and `gcode/script` is just an action
  // POST like `print/start`, so both are known to pass the proxy.

  /// List the Klipper macros defined on the printer - the `[gcode_macro …]`
  /// sections, read from Moonraker's `printer/objects/list` and filtered to the
  /// `gcode_macro ` objects. Hidden: `_`-prefixed helpers (Klipper's private-
  /// macro convention) and Moongate's own plumbing macros (`MOONGATE_*` - one
  /// of which unpairs the printer). Returns the bare macro names, alphabetised
  /// (case-insensitively); null when every path failed, an empty list when the
  /// printer simply defines no user macros.
  Future<List<String>?> listMacros() async {
    const prefix = 'gcode_macro ';
    return _viaLanThenTunnel<List<String>>((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/printer/objects/list');
        final resp = await http
            .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final objects =
            (jsonDecode(resp.body)['result']?['objects'] as List<dynamic>?) ??
                const [];
        return objects
            .whereType<String>()
            .where((o) => o.startsWith(prefix))
            .map((o) => o.substring(prefix.length))
            .where((name) =>
                !name.startsWith('_') &&
                !name.toUpperCase().startsWith('MOONGATE_'))
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      } catch (_) {
        return null;
      }
    });
  }

  /// Parameters referenced by a macro's Jinja template. Klipper does not
  /// publish a formal macro signature, so `params.NAME` is the source of truth.
  Future<List<MacroControlParameter>?> macroParameters(String macro) async {
    return _viaLanThenTunnel<List<MacroControlParameter>>(
        (base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/printer/objects/query?configfile');
        final resp = await http
            .get(uri,
                headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final settings = jsonDecode(resp.body)['result']?['status']?['configfile']
            ?['settings'] as Map<String, dynamic>?;
        if (settings == null) return null;
        final sectionName = 'gcode_macro $macro'.toLowerCase();
        Map<String, dynamic>? section;
        for (final entry in settings.entries) {
          if (entry.key.toLowerCase() == sectionName && entry.value is Map) {
            section = Map<String, dynamic>.from(entry.value as Map);
            break;
          }
        }
        return inferMacroParameters(section?['gcode'] as String? ?? '');
      } catch (_) {
        return null;
      }
    });
  }

  /// [configTooForForceMove]: the configfile object rides along only for the
  /// static `force_move.enable_force_move` flag and can be a multi-hundred-KB
  /// download over the tunnel, so only the first load asks for it; the
  /// per-command refreshes query the toolhead alone and the caller carries
  /// the known flag forward.
  Future<MotionPanelState?> motionPanelState(
      {bool configTooForForceMove = true}) async {
    return _viaLanThenTunnel<MotionPanelState>((base, token, isLan) async {
      try {
        final uri = Uri.parse(configTooForForceMove
            ? '$base/printer/objects/query?toolhead&configfile'
            : '$base/printer/objects/query?toolhead');
        final resp = await http
            .get(uri,
                headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        return parseMotionPanelState(
            jsonDecode(resp.body) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    });
  }

  /// Live command help from Klipper. Keep the connection explicit so callers
  /// cannot accidentally retry a command on a second transport.
  Future<Map<String, String>?> fetchGcodeHelpOn(
      String base, String token, bool isLan) async {
    try {
      final uri = Uri.parse('$base/printer/gcode/help');
      final response = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: isLan ? 4 : 12));
      if (response.statusCode != 200) return null;
      final raw = jsonDecode(response.body)['result'];
      final map = <String, String>{};
      if (raw is Map) raw.forEach((k, v) => map['$k'] = '$v');
      return map;
    } catch (_) {
      return null;
    }
  }

  /// For the lighting config screen: the printer's runnable macros (same filter
  /// as [listMacros]) plus its light-capable objects (output_pin / led /
  /// neopixel / dotstar), each as the full Klipper object name so the status
  /// poll can query its live value. One `printer/objects/list` fetch; null when
  /// every path failed.
  Future<({List<String> macros, List<String> lightObjects})?>
      listLightingTargets() async {
    const macroPrefix = 'gcode_macro ';
    const lightPrefixes = [
      'output_pin ', 'led ', 'neopixel ', 'dotstar ', 'pca9533 ', 'pca9632 ',
    ];
    return _viaLanThenTunnel((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/printer/objects/list');
        final resp = await http
            .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final objects =
            (jsonDecode(resp.body)['result']?['objects'] as List<dynamic>?) ??
                const [];
        final strs = objects.whereType<String>().toList();
        final macros = strs
            .where((o) => o.startsWith(macroPrefix))
            .map((o) => o.substring(macroPrefix.length))
            .where((name) =>
                !name.startsWith('_') &&
                !name.toUpperCase().startsWith('MOONGATE_'))
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        final lights = strs
            .where((o) => lightPrefixes.any((p) => o.startsWith(p)))
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        return (macros: macros, lightObjects: lights);
      } catch (_) {
        return null;
      }
    });
  }

  /// POST a single G-code line to Moonraker's `printer/gcode/script` over
  /// [base]. Returns true on HTTP 200, else null so [_viaLanThenTunnel] tries
  /// the next path. One command per call: callers that set several things (e.g.
  /// [setHeaterTargets]) issue one request each rather than a newline-joined
  /// batch, so a single heater can't abort the rest and each result is visible.
  Future<bool?> _postGcode(
      String base, String token, bool isLan, String gcode) async {
    try {
      final uri = Uri.parse('$base/printer/gcode/script'
          '?script=${Uri.encodeComponent(gcode)}');
      final resp = await http
          .post(uri,
              headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: isLan ? 4 : 12));
      // null (not false) on non-200 so the next path is still tried.
      return resp.statusCode == 200 ? true : null;
    } catch (_) {
      return null;
    }
  }

  /// Run a Klipper macro by name via Moonraker's `printer/gcode/script`. Klipper
  /// uppercases the command token before dispatch, so the name is sent verbatim
  /// from the object list. LAN-first, then tunnel; returns true once Moonraker
  /// accepts it (200).
  Future<bool> runMacro(String macro) async {
    final ok = await _viaLanThenTunnel(
        (base, token, isLan) => _postGcode(base, token, isLan, macro));
    return ok ?? false;
  }

  /// Connection resolved by the last [runPanelCommand], reused by the next
  /// one so a jog session pays the LAN probe once, not per tap. Dropped
  /// whenever a POST fails to reach Moonraker; the next command re-resolves
  /// (the console sheet's drop-and-reprobe pattern).
  ConsoleSnapshot? _panelConnection;

  /// Run a generated control-panel command exactly once on a resolved path.
  /// Panel commands must not use the LAN-then-tunnel retry ladder: if a reply
  /// is lost after the printer moved (or a macro started), retrying would run
  /// it twice. Unlike the console there is no `!!` line to lean on, so a
  /// Klipper refusal (HTTP 400, e.g. "Must home axis first" or a cold
  /// extrude) counts as failure here rather than as console-style success.
  Future<bool> runPanelCommand(String command) async {
    var connection = _panelConnection;
    if (connection == null) {
      connection = await fetchConsole(count: 1);
      if (connection == null) return false;
      _panelConnection = connection;
    }
    final result = await sendConsoleCommand(connection.base, connection.token,
        connection.isLan, command, errorOn400: true);
    if (!result.delivered) {
      _panelConnection = null;
      return false;
    }
    return result.error == null;
  }

  // ── Console: G-code history + sending raw commands ──────────────────────────
  //
  // Same transparent-proxy story again: `server/gcode_store` (Moonraker's
  // rolling console cache) and `printer/gcode/script` are core endpoints, so
  // LAN goes header-less and the tunnel carries the Bearer token - no plugin
  // update. One twist: console sends must NOT ride [_viaLanThenTunnel].
  // `gcode/script` only answers once the command *completes* (a homing run can
  // take a minute), so a LAN attempt timing out mid-move would "fall back" to
  // the tunnel and run the same command on the printer TWICE. Instead the
  // history fetch resolves the winning connection (the [listGcodes] +
  // thumbnail pattern) and [sendConsoleCommand] posts on exactly that path,
  // once.

  /// Fetch the rolling console history (`server/gcode_store` - it survives
  /// the sheet opening and closing, so the console opens with context from
  /// before it existed) plus the connection that answered, which the sheet's
  /// refresh ticks and sends then reuse. Null when every path failed.
  Future<ConsoleSnapshot?> fetchConsole({int count = 100}) async {
    String? winBase;
    var winToken = '';
    var winLan   = false;
    final lines = await _viaLanThenTunnel<List<ConsoleLine>>(
        (base, token, isLan) async {
      final got = await fetchConsoleOn(base, token, isLan, count: count);
      if (got == null) return null;
      winBase  = base;
      winToken = token;
      winLan   = isLan;
      return got;
    });
    if (lines == null || winBase == null) return null;
    return ConsoleSnapshot(
        lines: lines, base: winBase!, token: winToken, isLan: winLan);
  }

  /// Re-read the console history over an already-resolved connection - the
  /// sheet's periodic tick. Deliberately no LAN/tunnel re-probe here: on a
  /// null return the sheet drops its connection and the next tick runs
  /// [fetchConsole] again (covering a Pi IP change or the phone leaving the
  /// LAN mid-session) - so the 2s cadence stays one cheap GET, not a probe.
  Future<List<ConsoleLine>?> fetchConsoleOn(
      String base, String token, bool isLan,
      {int count = 100}) async {
    try {
      final uri = Uri.parse('$base/server/gcode_store?count=$count');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: isLan ? 4 : 12));
      if (resp.statusCode != 200) return null;
      final store =
          (jsonDecode(resp.body)['result']?['gcode_store'] as List<dynamic>?) ??
              const [];
      return store
          .whereType<Map<String, dynamic>>()
          .map(ConsoleLine.fromJson)
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Send one console command over the connection [fetchConsole] resolved -
  /// a single POST, no fallback (see the section comment: a retry on another
  /// path could run a slow-but-executing command twice). `gcode/script` blocks
  /// until Klipper finishes the command, so the timeout is generous and the
  /// sheet doesn't gate on this future for the echo - the store ticks carry it.
  ///
  /// `delivered: false` means the POST never reached Moonraker (the sheet
  /// shows a local failure line). A non-200 answer carries Moonraker's
  /// [error] message for the states the store can't report - above all
  /// "Klippy Host not connected": a dead Klipper appends nothing to the
  /// store, so without this the sheet would sit silent. Klipper's own gcode
  /// errors (HTTP 400) return NO [error]: Klipper echoes those into the
  /// store itself as `!!` lines, and doubling them up reads as two failures.
  /// A response timeout counts as delivered: the command reached the printer
  /// and is still running - the store shows its output when it lands.
  ///
  /// [errorOn400] is for callers WITHOUT a console view: Klipper's own gcode
  /// errors come back as HTTP 400, which the console deliberately treats as
  /// success (the store's `!!` line already reports it); a caller that shows
  /// no store lines passes true so the refusal surfaces as [error] instead.
  Future<({bool delivered, String? error})> sendConsoleCommand(
      String base, String token, bool isLan, String command,
      {bool errorOn400 = false}) async {
    try {
      final uri = Uri.parse('$base/printer/gcode/script'
          '?script=${Uri.encodeComponent(command)}');
      final resp = await http
          .post(uri,
              headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: isLan ? 90 : 100));
      if (resp.statusCode == 200 || (resp.statusCode == 400 && !errorOn400)) {
        return (delivered: true, error: null);
      }
      String? message;
      try {
        final err = jsonDecode(resp.body)['error'];
        message =
            (err is Map<String, dynamic> ? err['message'] : null) as String?;
      } catch (_) {}
      return (delivered: true, error: message ?? 'HTTP ${resp.statusCode}');
    } on TimeoutException {
      return (delivered: true, error: null);
    } catch (_) {
      return (delivered: false, error: null);
    }
  }

  // ── Config file system: list, read, write ───────────────────────────────────
  //
  // Still the same transparent proxy - `server/files/*` is core Moonraker,
  // and Moonraker serves it whether or not Klipper is alive. That's the
  // point: a printer.cfg broken badly enough to keep Klipper down is fixed
  // through exactly these endpoints. Remote Mainsail users save configs
  // through the auth proxy every day, so the write path is field-proven.
  // Like the console, everything after the initial listing rides the ONE
  // connection the listing resolved - a config write must never retry
  // across paths, and the listing already proved which path answers.

  /// List every file under Moonraker's `config` root (the listing is
  /// recursive; folders are derived from the paths client-side), plus the
  /// connection that answered for reads/writes to reuse. Moongate's own
  /// `.moongate-bak` safety copies are filtered out - they exist to be
  /// restored from, not browsed into. Null when every path failed.
  Future<ConfigListing?> listConfigFiles() async {
    String? winBase;
    var winToken = '';
    var winLan   = false;
    final files = await _viaLanThenTunnel<List<ConfigFileEntry>>(
        (base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/server/files/list?root=config');
        final resp = await http
            .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final result =
            (jsonDecode(resp.body)['result'] as List<dynamic>?) ?? const [];
        winBase  = base;
        winToken = token;
        winLan   = isLan;
        return result
            .whereType<Map<String, dynamic>>()
            .map(ConfigFileEntry.fromJson)
            .where((f) => f.path.isNotEmpty && !f.isMoongateBackup)
            .toList()
          ..sort((a, b) => a.path.toLowerCase().compareTo(b.path.toLowerCase()));
      } catch (_) {
        return null;
      }
    });
    if (files == null || winBase == null) return null;
    return ConfigListing(
        files: files, base: winBase!, token: winToken, isLan: winLan);
  }

  /// Download one config file's text over the resolved connection. Decoded
  /// as UTF-8 with malformed bytes replaced rather than thrown - a config
  /// with a stray Latin-1 comment must still open.
  Future<String?> readConfigFile(
      String base, String token, bool isLan, String path) async {
    try {
      final encoded = path.split('/').map(Uri.encodeComponent).join('/');
      final uri = Uri.parse('$base/server/files/config/$encoded');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: isLan ? 6 : 20));
      if (resp.statusCode != 200) return null;
      return utf8.decode(resp.bodyBytes, allowMalformed: true);
    } catch (_) {
      return null;
    }
  }

  /// Upload (overwrite) one config file - Moonraker's multipart
  /// `server/files/upload`, `root=config`, the subfolder in the `path`
  /// field and the file name on the part. A single POST on the resolved
  /// connection, same as console sends: no cross-path retry for writes.
  /// Moonraker answers 201 (older builds 200) on success.
  Future<bool> writeConfigFile(String base, String token, bool isLan,
      String path, String content) async {
    try {
      final req =
          http.MultipartRequest('POST', Uri.parse('$base/server/files/upload'));
      if (!isLan) req.headers['Authorization'] = 'Bearer $token';
      req.fields['root'] = 'config';
      final slash = path.lastIndexOf('/');
      if (slash > 0) req.fields['path'] = path.substring(0, slash);
      req.files.add(http.MultipartFile.fromString('file', content,
          filename: slash > 0 ? path.substring(slash + 1) : path));
      final resp =
          await req.send().timeout(Duration(seconds: isLan ? 10 : 25));
      return resp.statusCode == 201 || resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Klipper's state as Moonraker reports it (`server/info` `klippy_state`:
  /// ready / startup / shutdown / error) over the resolved connection - the
  /// editor's after-restart watch, which is what turns "Save and restart"
  /// from a blind write into a guarded one (came back in error → offer the
  /// backup). Null when the call failed.
  Future<String?> fetchKlippyState(
      String base, String token, bool isLan) async {
    try {
      final uri = Uri.parse('$base/server/info');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(Duration(seconds: isLan ? 4 : 12));
      if (resp.statusCode != 200) return null;
      return jsonDecode(resp.body)['result']?['klippy_state'] as String?;
    } catch (_) {
      return null;
    }
  }

  // ── Heaters: detect object names + set target temperatures ─────────────────
  //
  // `SET_HEATER_TEMPERATURE HEATER=<name> TARGET=<°C>` is a core Klipper gcode,
  // so it rides the same transparent `printer/gcode/script` proxy as [runMacro]
  // - no plugin update. The one wrinkle is the heater's object NAME: it's almost
  // always `extruder` / `heater_bed`, but a custom config can call them
  // something else (e.g. `[heater_generic hotend]`). So we ask the printer for
  // its `available_heaters` and map by convention, falling back to the Klipper
  // defaults the rest of the app already assumes (PrinterStatusService reads
  // `extruder` / `heater_bed` directly).

  /// The printer's hotend + bed heater object names for SET_HEATER_TEMPERATURE.
  /// Reads `available_heaters` from Moonraker; on any failure returns the
  /// Klipper defaults (`extruder` / `heater_bed`) so a standard machine still
  /// works without the probe.
  Future<({String hotend, String bed})> detectHeaters() async =>
      mapHeaterNames(await availableHeaters());

  /// The printer's `available_heaters` (Klipper's `heaters` object), or an
  /// empty list when the probe fails. Public so the preheat sheet can map
  /// the hotend / bed names AND spot a chamber heater from one round trip.
  Future<List<String>> availableHeaters() async {
    final names =
        await _viaLanThenTunnel<List<String>>((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/printer/objects/query?heaters');
        final resp = await http
            .get(uri,
                headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final body = jsonDecode(resp.body) as Map<String, dynamic>;
        final result = body['result'] as Map<String, dynamic>?;
        final status = result?['status'] as Map<String, dynamic>?;
        final heaters = status?['heaters'] as Map<String, dynamic>?;
        final raw = heaters?['available_heaters'] as List<dynamic>?;
        return (raw ?? const []).whereType<String>().toList();
      } catch (_) {
        return null;
      }
    });
    return names ?? const [];
  }

  /// The chamber HEATER object name (`heater_generic chamber` and the like)
  /// when the printer actively heats its chamber, else null - most chambers
  /// are passive (warmed by the bed) and only carry a sensor. Static + visible
  /// for testing without a live printer.
  static String? mapChamberHeater(List<String> available) {
    for (final a in available) {
      final l = a.toLowerCase();
      if (l.startsWith('heater_generic') && l.contains('chamber')) return a;
    }
    return null;
  }

  /// Pick the hotend + bed heater object names from a printer's [available]
  /// heaters. Hotend: the primary `extruder`, else any `extruder<N>` / a name
  /// containing "hotend", else the default `extruder`. Bed: `heater_bed`, else a
  /// name containing "bed", else the default `heater_bed`. Static + visible for
  /// testing the mapping without a live printer.
  static ({String hotend, String bed}) mapHeaterNames(List<String> available) {
    String resolve(
        List<String> exact, bool Function(String) loose, String fallback) {
      for (final want in exact) {
        for (final a in available) {
          if (a.toLowerCase() == want) return a;
        }
      }
      for (final a in available) {
        if (loose(a.toLowerCase())) return a;
      }
      return fallback;
    }

    final hotend = resolve(
      const ['extruder'],
      (a) => a.startsWith('extruder') || a.contains('hotend'),
      'extruder',
    );
    final bed = resolve(
      const ['heater_bed'],
      (a) => a.contains('bed'),
      'heater_bed',
    );
    return (hotend: hotend, bed: bed);
  }

  /// Set one or more heater target temperatures. [targets] maps each heater
  /// OBJECT name (`extruder`, `extruder1`, ... , `heater_bed`) to its °C target;
  /// pass 0 to turn one off. Sends ONE `SET_HEATER_TEMPERATURE` request per
  /// heater over the transparent `printer/gcode/script` proxy (no plugin update),
  /// reusing a single resolved connection. Returns true once every heater is
  /// accepted, false when [targets] is empty or any heater is rejected. Used by
  /// the preheat sheet, including multi-toolhead machines that set every hotend
  /// (up to 6) at once.
  ///
  /// One request per heater rather than a single newline-joined script: separate
  /// commands stop one heater's error from aborting the rest, and each result is
  /// logged so a multi-toolhead set that only takes on some hotends is
  /// diagnosable. The connection is resolved once and reused, so a 6-hotend set
  /// does not pay a LAN-probe timeout per command.
  Future<bool> setHeaterTargets(Map<String, double> targets) async {
    if (targets.isEmpty) return false;
    final cmds = targets.entries
        .map((e) =>
            'SET_HEATER_TEMPERATURE HEATER=${e.key} TARGET=${e.value.round()}')
        .toList();
    final result = await _viaLanThenTunnel<bool>((base, token, isLan) async {
      // The first command doubles as the connection probe: a miss returns null
      // so _viaLanThenTunnel falls through to the next path; the rest then ride
      // the same connection.
      final firstOk = await _postGcode(base, token, isLan, cmds.first);
      dev.log('${isLan ? 'lan' : 'tunnel'} "${cmds.first}" -> $firstOk',
          name: 'MOONGATE/PREHEAT');
      if (firstOk != true) return null;
      var allOk = true;
      for (final cmd in cmds.skip(1)) {
        final ok = await _postGcode(base, token, isLan, cmd);
        dev.log('"$cmd" -> $ok', name: 'MOONGATE/PREHEAT');
        if (ok != true) allOk = false;
      }
      return allOk;
    });
    return result ?? false;
  }

  /// Convenience for the common single-hotend + bed case. A null target leaves
  /// that heater untouched; 0 turns one off. Thin wrapper over
  /// [setHeaterTargets].
  Future<bool> setHeaters({
    double? hotend,
    double? bed,
    required String hotendName,
    required String bedName,
  }) =>
      setHeaterTargets({
        if (hotend != null) hotendName: hotend,
        if (bed != null) bedName: bed,
      });

  /// Clear a finished job and return Klipper's print state to standby (Idle).
  ///
  /// After a print ends, `print_stats.state` stays at `complete` (or
  /// `cancelled`) until something clears it, so the tile keeps showing
  /// "Done"/"Cancelled". `SDCARD_RESET_FILE` unloads the virtual-sdcard file and
  /// calls `print_stats.reset()`, which returns the state to `standby` - the
  /// same gcode Mainsail/Fluidd fire from their post-print "clear" action (it
  /// resets the stats even when no file is loaded, and Klipper only refuses it
  /// when run *from* the SD file mid-print, which never applies here). Rides the
  /// same transparent `printer/gcode/script` proxy as [runMacro] (no plugin
  /// update); because it changes the *real* Klipper state, both the dashboard
  /// poll and the notification isolate read Idle on their next cycle.
  Future<bool> resetPrintState() async {
    final ok = await _viaLanThenTunnel((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/printer/gcode/script'
            '?script=${Uri.encodeComponent('SDCARD_RESET_FILE')}');
        final resp = await http
            .post(uri,
                headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        // null (not false) on non-200 so the next path is still tried.
        return resp.statusCode == 200 ? true : null;
      } catch (_) {
        return null;
      }
    });
    return ok ?? false;
  }

  // ── Power devices: list + switch a Moonraker [power …] device ──────────────
  //
  // Moonraker's device_power component manages [power …] sections (any type -
  // shelly / gpio / tplink / tasmota …) and stays up while the printer itself
  // is powered off, so these work even when Klipper is down - the "switch the
  // printer on from its tile" case. Core Moonraker endpoints → same transparent
  // proxy as the macro/file calls, no plugin update.

  /// This printer's Moonraker power devices (name + on/off + whether Moonraker
  /// locks it during a print). Null when every path failed; empty when the
  /// printer defines no [power …] device. Works whenever Moonraker is reachable,
  /// including while the printer it controls is off.
  Future<List<PowerDevice>?> listPowerDevices() async {
    return _viaLanThenTunnel<List<PowerDevice>>((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/machine/device_power/devices');
        final resp = await http
            .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        if (resp.statusCode != 200) return null;
        final list =
            (jsonDecode(resp.body)['result']?['devices'] as List<dynamic>?) ??
                const [];
        return list
            .whereType<Map<String, dynamic>>()
            .map(PowerDevice.fromJson)
            .toList();
      } catch (_) {
        return null;
      }
    });
  }

  /// Switch a power [device] on or off via Moonraker. LAN-first, then tunnel;
  /// true once Moonraker accepts it (200). Moonraker itself refuses to power a
  /// `locked_while_printing` device off mid-print, so a rejected off returns
  /// false rather than cutting a running print.
  Future<bool> setPowerDevice(String device, bool on) async {
    final ok = await _viaLanThenTunnel((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/machine/device_power/device'
            '?device=${Uri.encodeComponent(device)}'
            '&action=${on ? 'on' : 'off'}');
        final resp = await http
            .post(uri,
                headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 4 : 12));
        return resp.statusCode == 200 ? true : null;
      } catch (_) {
        return null;
      }
    });
    return ok ?? false;
  }

  /// Fetch a slicer-embedded thumbnail for [file] over the already-resolved
  /// [base]/[isLan] connection from [listGcodes] - no per-row LAN re-probe,
  /// which is what stalled thumbnails on the tunnel. Reads the file's metadata
  /// for a suitable thumbnail, then pulls it from the gcodes store. Returns the
  /// image bytes, an empty list when the file has no embedded thumbnail, or
  /// null on failure (logged for diagnosis).
  Future<Uint8List?> fetchThumbnail(GcodeFile file,
      {required String base, required bool isLan, bool largest = false}) async {
    // The token is only needed for the tunnel's Bearer header; on LAN Moonraker
    // trusts the subnet, so skip the Supabase fetch entirely (a LAN-only
    // printer has no cloud row to fetch, and it saves an Edge call otherwise).
    Map<String, String>? headers;
    if (!isLan) {
      final PrinterAccess access;
      try {
        access = await PrinterAccessCache.instance.get(config.id);
      } catch (_) {
        return null;
      }
      headers = {'Authorization': 'Bearer ${access.accessToken}'};
    }
    final where = isLan ? 'lan' : 'tunnel';
    try {
      final metaUri = Uri.parse('$base/server/files/metadata'
          '?filename=${Uri.encodeComponent(file.path)}');
      final metaResp = await http
          .get(metaUri, headers: headers)
          .timeout(Duration(seconds: isLan ? 5 : 15));
      if (metaResp.statusCode != 200) {
        dev.log('thumb meta HTTP ${metaResp.statusCode} ($where) ${file.path}',
            name: 'MOONGATE/THUMB');
        return null;
      }
      final thumbs = (jsonDecode(metaResp.body)['result']?['thumbnails']
              as List<dynamic>?) ??
          const [];
      int widthOf(Map<String, dynamic> t) => (t['width'] as num?)?.toInt() ?? 0;
      final sized = thumbs.whereType<Map<String, dynamic>>().toList()
        ..sort((a, b) => widthOf(a).compareTo(widthOf(b)));
      if (sized.isEmpty) return Uint8List(0); // no embedded thumbnail
      // Largest no wider than 400px (crisp in the tile, light over the tunnel);
      // fall back to the smallest if every thumbnail is larger. [largest]
      // (the file-info dialog, v0.9.76) takes the biggest the slicer wrote.
      final capped = sized.where((t) => widthOf(t) <= 400).toList();
      final best = largest
          ? sized.last
          : (capped.isNotEmpty ? capped.last : sized.first);
      final rel = best['relative_path'] as String?;
      if (rel == null) return Uint8List(0);
      // relative_path is relative to the gcode file's parent folder, so prepend
      // that folder to get the path within the gcodes root.
      final dir = file.folder;
      final thumbPath = dir == null ? rel : '$dir/$rel';
      final encoded = thumbPath.split('/').map(Uri.encodeComponent).join('/');
      final imgUri = Uri.parse('$base/server/files/gcodes/$encoded');
      final imgResp = await http
          .get(imgUri, headers: headers)
          .timeout(Duration(seconds: isLan ? 6 : 20));
      if (imgResp.statusCode != 200) {
        dev.log('thumb img HTTP ${imgResp.statusCode} ($where) $thumbPath',
            name: 'MOONGATE/THUMB');
        return null;
      }
      return imgResp.bodyBytes;
    } catch (e) {
      dev.log('thumb error ($where) ${file.path}: $e', name: 'MOONGATE/THUMB');
      return null;
    }
  }

  /// Moonraker's metadata for a stored G-code file, the bits the layer viewer
  /// shows before the body arrives: the layer count, layer height and object
  /// height the slicer wrote, and `gcode_start_byte` (where the commands start,
  /// after the embedded thumbnails) so the download can skip the preamble.
  /// Null when the metadata can't be read; fields are null when absent.
  Future<GcodeMeta?> fetchGcodeMeta(GcodeFile file,
      {required String base, required bool isLan}) async {
    final headers = await _headersFor(isLan);
    if (headers == null && !isLan) return null;
    try {
      final uri = Uri.parse('$base/server/files/metadata'
          '?filename=${Uri.encodeComponent(file.path)}');
      final resp = await http
          .get(uri, headers: headers)
          .timeout(Duration(seconds: isLan ? 5 : 15));
      if (resp.statusCode != 200) return null;
      final r = jsonDecode(resp.body)['result'];
      if (r is! Map<String, dynamic>) return null;
      double? d(String k) => (r[k] is num) ? (r[k] as num).toDouble() : null;
      int? n(String k) => (r[k] is num) ? (r[k] as num).toInt() : null;
      return GcodeMeta(
        layerCount:     n('layer_count'),
        layerHeight:    d('layer_height'),
        objectHeight:   d('object_height'),
        gcodeStartByte: n('gcode_start_byte'),
        size:           n('size') ?? file.size,
      );
    } catch (_) {
      return null;
    }
  }

  /// Download a stored G-code file's body over the already-resolved
  /// [base]/[isLan] connection (what [listGcodes] answered on), streaming so
  /// [onProgress] can drive a bar: `received` bytes so far and `total` (-1 when
  /// the server sent no length). With [startByte] the request carries a
  /// `Range` header so the slicer's thumbnail preamble stays on the Pi; a
  /// server that ignores it answers 200 with the whole file, which the parser
  /// handles just the same. [cancel] completing aborts the stream and the
  /// result is null. Null on any failure (logged).
  Future<Uint8List?> downloadGcode(GcodeFile file,
      {required String base,
      required bool isLan,
      int startByte = 0,
      void Function(int received, int total)? onProgress,
      Future<void>? cancel}) async {
    final headers = await _headersFor(isLan);
    if (headers == null && !isLan) return null;
    final where = isLan ? 'lan' : 'tunnel';
    final encoded = file.path.split('/').map(Uri.encodeComponent).join('/');
    final uri = Uri.parse('$base/server/files/gcodes/$encoded');
    final client = http.Client();
    try {
      final req = http.Request('GET', uri);
      if (headers != null) req.headers.addAll(headers);
      if (startByte > 0) req.headers['Range'] = 'bytes=$startByte-';
      final resp = await client
          .send(req)
          .timeout(Duration(seconds: isLan ? 8 : 25));
      if (resp.statusCode != 200 && resp.statusCode != 206) {
        dev.log('gcode HTTP ${resp.statusCode} ($where) ${file.path}',
            name: 'MOONGATE/GCODE');
        return null;
      }
      final total = resp.contentLength ?? -1;
      final out = BytesBuilder(copy: false);
      var received = 0;
      var cancelled = false;
      final sub = resp.stream.listen((chunk) {
        out.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      });
      final done = sub.asFuture<void>();
      if (cancel != null) {
        unawaited(cancel.then((_) {
          cancelled = true;
          sub.cancel();
        }));
      }
      await done.timeout(const Duration(minutes: 5));
      if (cancelled) return null;
      return out.takeBytes();
    } catch (e) {
      dev.log('gcode error ($where) ${file.path}: $e', name: 'MOONGATE/GCODE');
      return null;
    } finally {
      client.close();
    }
  }

  /// Bearer header for the tunnel, or null on LAN (Moonraker trusts the
  /// subnet). Returns null on the tunnel too when the token can't be fetched -
  /// callers check [isLan] to tell the two apart.
  Future<Map<String, String>?> _headersFor(bool isLan) async {
    if (isLan) return null;
    try {
      final access = await PrinterAccessCache.instance.get(config.id);
      return {'Authorization': 'Bearer ${access.accessToken}'};
    } catch (_) {
      return null;
    }
  }

  /// Resolve the freshest LAN base then the tunnel, running [call] against each
  /// until one returns non-null. Mirrors [sendAction]'s path order - including
  /// the one-shot token refresh + tunnel retry - so a fresh-paired (tunnel-
  /// less) printer still works on LAN and a stale token self-heals.
  // ── Temperature watches (plugin 0.6.27+) ──────────────────────────────────
  //
  // The Start-print dialog's "preheat and soak first" and "tell me when it's
  // cool enough to remove" are watches the PLUGIN runs (models/temp_watch.dart
  // builds the bodies), so the phone can be asleep and iPhones get them as
  // pushes. Same auth as /control: the token rides in the JSON body. On a plugin
  // older than 0.6.27 the endpoint doesn't exist (404 → null → next path →
  // false); the dialog gates on the reported version before offering the rows.

  /// Arm (or replace) a watch. True once the plugin accepted it.
  Future<bool> armTempWatch(Map<String, dynamic> payload) async {
    final ok = await _viaLanThenTunnel<bool>((base, token, isLan) async {
      try {
        final resp = await tempWatchArmRequest(
          base:    base,
          token:   token,
          isLan:   isLan,
          payload: payload,
        ).send().timeout(Duration(seconds: isLan ? 8 : 20));
        dev.log(
            '${isLan ? 'lan' : 'tunnel'} temp-watch ${payload['id']} -> '
            '${resp.statusCode} ${resp.body}',
            name: 'MOONGATE/TEMPWATCH');
        if (resp.statusCode == 200) return true;
        // 400 = the plugin refused the body; no other path will do better.
        return resp.statusCode == 400 ? false : null;
      } catch (e) {
        dev.log('temp-watch failed: $e', name: 'MOONGATE/TEMPWATCH');
        return null;
      }
    });
    return ok ?? false;
  }

  /// Cancel the watch [id] (the tile line's tap). True when the plugin answered.
  Future<bool> cancelTempWatch(String id) async {
    final ok = await _viaLanThenTunnel<bool>((base, token, isLan) async {
      try {
        final resp = await tempWatchCancelRequest(
          base:  base,
          token: token,
          isLan: isLan,
          id:    id,
        ).send().timeout(Duration(seconds: isLan ? 6 : 15));
        return resp.statusCode == 200 ? true : null;
      } catch (_) {
        return null;
      }
    });
    return ok ?? false;
  }

  /// The slicer's first-layer bed / hotend and chamber temperatures from the
  /// file's Moonraker metadata, to pre-fill the preheat row. Null when the
  /// metadata can't be read; a field is null when the slicer didn't write it.
  Future<FileTemps?> fetchFileTemps(String path) {
    return _viaLanThenTunnel<FileTemps>((base, token, isLan) async {
      try {
        final uri = Uri.parse('$base/server/files/metadata'
            '?filename=${Uri.encodeComponent(path)}');
        final resp = await http
            .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
            .timeout(Duration(seconds: isLan ? 5 : 15));
        if (resp.statusCode != 200) return null;
        final r = jsonDecode(resp.body)['result'];
        if (r is! Map<String, dynamic>) return null;
        double? temp(String key) {
          final v = r[key];
          return v is num && v > 0 ? v.toDouble() : null;
        }
        return FileTemps(
          bed:     temp('first_layer_bed_temp'),
          hotend:  temp('first_layer_extr_temp'),
          chamber: temp('chamber_temp'),
        );
      } catch (_) {
        return null;
      }
    });
  }

  // ── Job history: how each file's last print ended (v0.9.85) ───────────────

  /// The outcome of the most recent job per file from Moonraker's job
  /// history (`/server/history/list`, newest first), keyed by the
  /// `gcodes`-relative path the file list uses - see [lastOutcomes]. Feeds
  /// the Start a print sheet's per-row mark (printed / cancelled / failed),
  /// the same at-a-glance read Mainsail's file list gives.
  ///
  /// Same transparent LAN-then-tunnel ladder as the file list, so no plugin
  /// update; [limit] caps the page - a few hundred jobs covers every file a
  /// printer realistically still holds. Null when every path failed (the
  /// sheet then simply shows no marks); an empty map when the printer has no
  /// history yet.
  Future<Map<String, PrintOutcome>?> fetchLastOutcomes({int limit = 500}) =>
      _viaLanThenTunnel<Map<String, PrintOutcome>>(
          (base, token, isLan) async {
        try {
          final uri = Uri.parse(
              '$base/server/history/list?limit=$limit&order=desc');
          final resp = await http
              .get(uri,
                  headers: isLan ? null : {'Authorization': 'Bearer $token'})
              .timeout(Duration(seconds: isLan ? 4 : 12));
          if (resp.statusCode != 200) return null;
          final jobs = jsonDecode(resp.body)['result']?['jobs'];
          if (jobs is! List) return null;
          return lastOutcomes(jobs.whereType<Map<String, dynamic>>());
        } catch (_) {
          return null;
        }
      });

  // ── Print queue (Moonraker's job_queue, v0.9.78) ─────────────────────────
  //
  // Six core Moonraker endpoints on the same LAN-then-tunnel ladder as
  // startPrint: header-less on LAN, Bearer on the tunnel (the auth proxy
  // forwards every method on /server/*). Every call answers with the whole
  // queue, which the queue sheet repaints from. The tile's "Up next" line
  // reads the plugin's folded copy instead (PrinterStatus.queue, 0.6.31+).

  Future<PrintQueue?> queueStatus() =>
      _queueCall('GET', '/server/job_queue/status');

  /// Append [filenames] (`gcodes`-relative paths). Moonraker rejects the whole
  /// call when any file is missing.
  Future<PrintQueue?> queueAdd(List<String> filenames) =>
      _queueCall('POST', '/server/job_queue/job',
          body: {'filenames': filenames});

  /// Remove the given jobs, or every job with [all].
  Future<PrintQueue?> queueRemove({List<String>? jobIds, bool all = false}) =>
      _queueCall(
          'DELETE',
          all
              ? '/server/job_queue/job?all=true'
              : '/server/job_queue/job?job_ids='
                  '${(jobIds ?? const <String>[]).map(Uri.encodeComponent).join(',')}');

  /// Move one job to the front (Moonraker's only reorder).
  Future<PrintQueue?> queueJump(String jobId) => _queueCall(
      'POST', '/server/job_queue/jump?job_id=${Uri.encodeComponent(jobId)}');

  Future<PrintQueue?> queuePause() =>
      _queueCall('POST', '/server/job_queue/pause');

  Future<PrintQueue?> queueStart() =>
      _queueCall('POST', '/server/job_queue/start');

  Future<PrintQueue?> _queueCall(String method, String path,
      {Map<String, dynamic>? body}) {
    return _viaLanThenTunnel((base, token, isLan) async {
      try {
        final req = http.Request(method, Uri.parse('$base$path'));
        if (!isLan) req.headers['Authorization'] = 'Bearer $token';
        if (body != null) {
          req.headers['Content-Type'] = 'application/json';
          req.body = jsonEncode(body);
        }
        final streamed = await req
            .send()
            .timeout(Duration(seconds: isLan ? 4 : 12));
        final resp = await http.Response.fromStream(streamed)
            .timeout(const Duration(seconds: 8));
        // null (not a value) on a non-200 so the next path is still tried.
        if (resp.statusCode != 200) return null;
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        return PrintQueue.fromMoonraker(json['result']);
      } catch (_) {
        return null;
      }
    });
  }

  Future<T?> _viaLanThenTunnel<T>(
      Future<T?> Function(String base, String token, bool isLan) call) async {
    // Cloudless LAN-only printer: LAN only, token-free, no Supabase.
    if (_liveLanOnly) {
      final lanUrl = _liveLanUrl();
      if (lanUrl == null) return null;
      return call(lanUrl, '', true);
    }
    if (!SupabaseService.instance.ready) return null;

    PrinterAccess access;
    try {
      access = await PrinterAccessCache.instance.get(config.id);
    } catch (_) {
      return null;
    }

    final discovered = LanDiscoveryService.instance.lookup(config.id);
    final live = PrinterRegistry.instance.printers
        .firstWhere((p) => p.id == config.id, orElse: () => config)
        .lanUrl;
    final lanUrl = discovered ?? live;
    if (lanUrl != null) {
      final r = await call(lanUrl, access.accessToken, true);
      if (r != null) return r;
    }

    if (access.tunnelUrl != null) {
      final r = await call(access.tunnelUrl!, access.accessToken, false);
      if (r != null) return r;
    }

    // 401 / network blip - drop the cache, refresh the token, retry tunnel once.
    PrinterAccessCache.instance.invalidateAfterReject(config.id);
    try {
      access = await PrinterAccessCache.instance.get(config.id);
    } catch (_) {
      return null;
    }
    if (access.tunnelUrl != null) {
      return call(access.tunnelUrl!, access.accessToken, false);
    }
    return null;
  }
}

/// The slice of Moonraker's file metadata the layer viewer uses
/// ([PrintControlService.fetchGcodeMeta]). Every field but [size] is what the
/// slicer wrote and may be missing.
class GcodeMeta {
  final int? layerCount;
  final double? layerHeight;
  final double? objectHeight;
  final int? gcodeStartByte;
  final int size;
  const GcodeMeta({
    this.layerCount,
    this.layerHeight,
    this.objectHeight,
    this.gcodeStartByte,
    required this.size,
  });
}

/// Result of [PrintControlService.listGcodes]: the files plus the connection
/// (LAN or tunnel) that answered, reused for fetching each row's thumbnail so
/// thumbnails don't re-probe LAN per row.
class GcodeListing {
  final List<GcodeFile> files;
  final String base;
  final bool isLan;
  const GcodeListing(
      {required this.files, required this.base, required this.isLan});
}

/// A G-code file stored on the printer, parsed from Moonraker's
/// `/server/files/list?root=gcodes` response.
class GcodeFile {
  /// Path relative to the gcodes root, e.g. `calibration/benchy.gcode`.
  final String path;

  /// Last-modified time in unix seconds (0 when unknown).
  final double modified;

  /// File size in bytes (0 when unknown).
  final int size;

  const GcodeFile({
    required this.path,
    required this.modified,
    required this.size,
  });

  factory GcodeFile.fromJson(Map<String, dynamic> j) => GcodeFile(
        path:     (j['path'] as String?) ?? '',
        modified: (j['modified'] as num?)?.toDouble() ?? 0,
        size:     (j['size'] as num?)?.toInt() ?? 0,
      );

  bool get isGcode {
    final p = path.toLowerCase();
    return p.endsWith('.gcode') || p.endsWith('.gco') || p.endsWith('.g');
  }

  /// Just the filename, without any subdirectory prefix.
  String get name {
    final i = path.lastIndexOf('/');
    return i >= 0 ? path.substring(i + 1) : path;
  }

  /// The subdirectory the file lives in, or null when it sits at the root.
  String? get folder {
    final i = path.lastIndexOf('/');
    return i > 0 ? path.substring(0, i) : null;
  }

  DateTime? get modifiedAt => modified > 0
      ? DateTime.fromMillisecondsSinceEpoch((modified * 1000).round())
      : null;
}

/// Result of [PrintControlService.fetchConsole]: the console history plus the
/// connection that answered. The sheet holds onto it so refresh ticks stay a
/// single GET and every send goes out on the one path known to be alive
/// (never a LAN-then-tunnel retry, which could run a command twice).
class ConsoleSnapshot {
  final List<ConsoleLine> lines;
  final String base;
  final String token;
  final bool isLan;
  const ConsoleSnapshot({
    required this.lines,
    required this.base,
    required this.token,
    required this.isLan,
  });
}

/// How a console line renders: [command] = something sent TO the printer,
/// the rest are Klipper output following its line conventions - `!!` marks
/// an error, `//` a comment/info line, anything else a plain response.
enum ConsoleLineKind { command, error, info, response }

/// One line of Moonraker's `server/gcode_store`: a command the printer
/// received or a line Klipper emitted, with the store's unix timestamp.
class ConsoleLine {
  final String message;
  final double time;
  final bool isCommand;

  const ConsoleLine({
    required this.message,
    required this.time,
    required this.isCommand,
  });

  factory ConsoleLine.fromJson(Map<String, dynamic> j) => ConsoleLine(
        message:   (j['message'] as String?) ?? '',
        time:      (j['time'] as num?)?.toDouble() ?? 0,
        isCommand: j['type'] == 'command',
      );

  ConsoleLineKind get kind {
    if (isCommand) return ConsoleLineKind.command;
    if (message.startsWith('!!')) return ConsoleLineKind.error;
    if (message.startsWith('//')) return ConsoleLineKind.info;
    return ConsoleLineKind.response;
  }
}

/// Result of [PrintControlService.listConfigFiles]: the config root's files
/// plus the connection that answered - reads, writes and the after-restart
/// watch all reuse it (see the file-system section comment).
class ConfigListing {
  final List<ConfigFileEntry> files;
  final String base;
  final String token;
  final bool isLan;
  const ConfigListing({
    required this.files,
    required this.base,
    required this.token,
    required this.isLan,
  });
}

/// One file under Moonraker's `config` root, from
/// `/server/files/list?root=config` (recursive - folders are derived from
/// the slashes in [path]).
class ConfigFileEntry {
  /// Path relative to the config root, e.g. `KAMP/Adaptive_Meshing.cfg`.
  final String path;

  /// Last-modified time in unix seconds (0 when unknown).
  final double modified;

  /// File size in bytes (0 when unknown).
  final int size;

  const ConfigFileEntry({
    required this.path,
    required this.modified,
    required this.size,
  });

  factory ConfigFileEntry.fromJson(Map<String, dynamic> j) => ConfigFileEntry(
        path:     (j['path'] as String?) ?? '',
        modified: (j['modified'] as num?)?.toDouble() ?? 0,
        size:     (j['size'] as num?)?.toInt() ?? 0,
      );

  /// Just the filename, without any subdirectory prefix.
  String get name {
    final i = path.lastIndexOf('/');
    return i >= 0 ? path.substring(i + 1) : path;
  }

  /// The subdirectory the file lives in, or null when it sits at the root.
  String? get folder {
    final i = path.lastIndexOf('/');
    return i > 0 ? path.substring(0, i) : null;
  }

  /// The safety copy [PrintControlService.writeConfigFile] callers create
  /// before a first save - hidden from the browser (restored from, not
  /// browsed into). The suffix deliberately doesn't end in `.cfg`, so a
  /// user's `[include *.cfg]` glob can never pull a backup in.
  bool get isMoongateBackup => path.endsWith('.moongate-bak');

  /// Klipper's SAVE_CONFIG snapshots (`printer-20260829_101530.cfg`),
  /// updater copies that bolt a timestamp after the extension
  /// (crowsnest's `crowsnest.conf.2024-12-22-1121`), and generic backup
  /// suffixes. The date patterns are exact - a real `printer-macros.cfg`
  /// must never match.
  bool get isBackup {
    if (_saveConfigSnapshot.hasMatch(name)) return true;
    final n = name.toLowerCase();
    if (_timestampedBackup.hasMatch(n)) return true;
    return n.endsWith('.bak') || n.endsWith('.bkp') || n.endsWith('~');
  }

  /// Dotfiles, or anything living under a dot-folder (`.theme/…`) - UI-tool
  /// state (Mainsail/Fluidd themes and settings), not printer config.
  bool get isHidden => path.split('/').any((s) => s.startsWith('.'));

  static final RegExp _saveConfigSnapshot =
      RegExp(r'^printer-\d{8}_\d{6}\.cfg$');

  /// A config extension followed by a `YYYY-MM-DD[-HHMM]` tail. Matched
  /// against the lowercased name by [isBackup] and [isEditable]: such a
  /// file is a backup, but it is still config text, so with backups shown
  /// it must open like the file it was copied from.
  static final RegExp _timestampedBackup =
      RegExp(r'\.(cfg|conf)\.\d{4}-\d{2}-\d{2}(-\d{4,6})?$');

  /// Text formats the structured editor opens. Everything else (images,
  /// binaries someone dropped in the folder) stays listed but read-only.
  /// Timestamped backups pass: the extension sits mid-name, but the
  /// content is the config text it was copied from.
  bool get isEditable {
    final n = name.toLowerCase();
    const exts = ['.cfg', '.conf', '.txt', '.ini', '.md', '.json', '.yaml', '.yml'];
    return exts.any(n.endsWith) || _timestampedBackup.hasMatch(n);
  }

  DateTime? get modifiedAt => modified > 0
      ? DateTime.fromMillisecondsSinceEpoch((modified * 1000).round())
      : null;
}

/// A Moonraker power device - a `[power …]` section - from
/// `/machine/device_power/devices`. Type-agnostic: shelly, gpio, tplink,
/// tasmota, etc. all surface here the same way.
class PowerDevice {
  /// The device name (the `[power <name>]` label), e.g. "printer".
  final String name;

  /// True when Moonraker reports the device on. (Moonraker also has transient
  /// "init"/"error" statuses; anything but "on" is treated as off.)
  final bool on;

  /// Moonraker blocks powering this device off while a print is running.
  final bool lockedWhilePrinting;

  const PowerDevice({
    required this.name,
    required this.on,
    required this.lockedWhilePrinting,
  });

  factory PowerDevice.fromJson(Map<String, dynamic> j) => PowerDevice(
        name: (j['device'] as String?) ?? '',
        on: (j['status'] as String?) == 'on',
        lockedWhilePrinting: (j['locked_while_printing'] as bool?) ?? false,
      );
}

/// Slicer temperatures from a file's Moonraker metadata (see
/// [PrintControlService.fetchFileTemps]).
class FileTemps {
  final double? bed;
  final double? hotend;
  final double? chamber;
  const FileTemps({this.bed, this.hotend, this.chamber});
}
