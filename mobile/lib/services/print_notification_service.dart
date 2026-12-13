import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../models/heat_alerts.dart';
import '../models/notif_events.dart';
import '../models/notif_fields.dart';
import '../models/printer_config.dart';
import '../models/widget_snapshot.dart';
import 'app_l10n_loader.dart';
import 'heatsoak_timers.dart';
import 'plugin_request.dart';
import 'print_control_service.dart';
import 'print_progress.dart';
import 'printer_access_cache.dart';
import 'printer_registry.dart';
import 'supabase_service.dart';
import 'widget_feed.dart';

// ── Tuning ────────────────────────────────────────────────────────────────
// Two silent LOW channels, plus the loud heat-soak one below:
//   • "Print status" (the foreground service's own channel) - the persistent,
//     status-only roster of every printer (Name - Printing / Ready / Idle /
//     Offline). No numbers; the live detail lives on the cards;
//   • "Print jobs" - one live card per active print: progress while it runs,
//     then a clearable "Finished <time>" summary.
// History: the cards originally lived on a HIGH channel so they could buzz,
// but a HIGH card always outranks the LOW roster and Android kept re-sorting
// the two ("swapping places"), so v0.9.27 merged them onto the roster's
// channel. What actually pins the order though is BOTH being LOW + each card
// fixing its `when` to the print start while the roster refreshes to "now"
// every poll (see _postActiveCard) - so the cards are now back on their OWN
// silent channel. That restores per-category control in Android's settings:
// the roster can be hidden on its own (a user-requested setup - print cards
// only) while the service keeps running and the cards keep coming.
const _serviceChannelId     = 'moongate_print_progress';
const _serviceChannelName   = 'Print status';
const _serviceChannelDesc   = 'A live, at-a-glance status of all your printers.';
// The per-print cards' channel. A FRESH id (not the retired
// 'moongate_print_alerts') so nobody's years-old block of that channel
// silently swallows their cards.
const _cardsChannelId       = 'moongate_print_cards';
const _cardsChannelName     = 'Print jobs';
const _cardsChannelDesc     =
    'A live card for each running print, then its finished summary.';
// Legacy HIGH-importance card channel from before v0.9.27. Kept only so
// onStart can delete it from existing installs.
const _legacyCardsChannelId = 'moongate_print_alerts';
const _serviceId            = 4711;

// Discrete, attention-grabbing channel for the one-shot heat alerts armed from
// a tile's preheat sheet: "Heat-soak complete" when the countdown elapses and
// "At temperature" (v0.9.67) when the heaters set there reach their targets.
// HIGH (it buzzes) - unlike the silent status roster + cards - because the whole
// point is to call the user back to the machine. A separate channel so it can
// be muted on its own. Same id as the original "Heat soak timer" channel: re-
// creating it under the new name just renames it in the user's settings, with
// any mute they set preserved. See HeatsoakTimers (the armed alerts) and
// _maybeFireHeatSoak.
const _heatsoakChannelId   = 'moongate_heatsoak';
const _heatsoakChannelName = 'Heat alerts';
const _heatsoakChannelDesc =
    'Alerts you when a printer reaches the temperatures set in its preheat '
    'sheet, or when a preheat / heat-soak timer finishes.';

// Loud one-shot channel for exceptional printer events - a print pausing, a
// print failing (with Klipper's reason), the machine erroring out, or a
// MOONGATE_NOTIFY message from a macro. HIGH (it buzzes): these are the
// moments an iPhone gets an APNs push for (plugin 0.6.25), and Android's
// poll-driven equivalent has to call the user back the same way - the silent
// roster/cards deliberately never do. Its own channel so it can be muted on
// its own. A FRESH id (not the retired 'moongate_print_alerts') so nobody's
// years-old block of that channel silently swallows these.
const _eventChannelId   = 'moongate_event_alerts';
const _eventChannelName = 'Printer alerts';
const _eventChannelDesc =
    'Alerts when a print pauses or fails, a printer errors out, or a '
    'printer macro sends a message.';

// Default poll cadence, overridden by the user's "Update frequency" setting
// (`notif_poll_interval`). The chosen interval is the ACTUAL poll rate - there
// is no idle backoff, so a print start / error / recovery shows within one
// tick. LAN-first, so it's free at home and a long print costs ~1-2 MB cellular.
// Progress-milestone alerts (v0.9.79): DEFAULT importance (sounds once, no
// heads-up), separately mutable, and - being ordinary non-ongoing
// notifications - bridged to a paired watch, which the pinned live card never
// is. The opt-in finished alert rides the Printer alerts channel instead.
const _milestoneChannelId   = 'moongate_milestones';
const _milestoneChannelName = 'Progress milestones';
const _milestoneChannelDesc =
    'A short alert as a print passes each progress step you chose. '
    'Reaches a paired watch.';

const _defaultPollIntervalMs = 30000;

/// Map the persisted `notif_poll_interval` enum name to milliseconds.
int _pollIntervalMsFromPref(String? name) => switch (name) {
      's5'  => 5000,
      's10' => 10000,
      's15' => 15000,
      'm1'  => 60000,
      _     => _defaultPollIntervalMs, // 's30' / unset
    };

/// The user's chosen UI locale as AppLocalizations - usable from the
/// background isolate (no BuildContext), so the notification reads in the same
/// language as the app. Shared with the widget feed: see [loadAppL10n].
Future<AppLocalizations> _loadL10n() => loadAppL10n();

/// Main-isolate manager for the opt-in print-notification foreground service.
/// The actual polling runs in a background isolate (`_PrintTaskHandler`) so it
/// survives the UI being backgrounded. OFF by default - see
/// `printNotificationsEnabledProvider`.
class PrintNotificationService {
  PrintNotificationService._();
  static final PrintNotificationService instance = PrintNotificationService._();

  bool _configured = false;
  int  _configuredIntervalMs = _defaultPollIntervalMs;

  /// Read the user's chosen poll interval (ms) from SharedPreferences.
  Future<int> _readPollIntervalMs() async {
    final prefs = await SharedPreferences.getInstance();
    return _pollIntervalMsFromPref(prefs.getString('notif_poll_interval'));
  }

  void _configure(int intervalMs) {
    if (_configured && _configuredIntervalMs == intervalMs) return;
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: _serviceChannelId,
        channelName: _serviceChannelName,
        channelDescription: _serviceChannelDesc,
        // LOW + onlyAlertOnce: a silent, persistent progress notification that
        // updates in place without buzzing on every percent.
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(intervalMs),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
    _configured = true;
    _configuredIntervalMs = intervalMs;
  }

  /// Request the Android 13+ POST_NOTIFICATIONS permission. Returns true when
  /// granted. Safe to call before [start].
  Future<bool> requestPermission() async {
    _configure(await _readPollIntervalMs());
    final result = await FlutterForegroundTask.requestNotificationPermission();
    return result == NotificationPermission.granted;
  }

  /// Start the foreground service if it isn't already running.
  Future<void> start() async {
    _configure(await _readPollIntervalMs());
    if (await FlutterForegroundTask.isRunningService) return;
    final l = await _loadL10n();
    await FlutterForegroundTask.startService(
      serviceId: _serviceId,
      notificationTitle: 'Moongate',
      notificationText: l.printNotifWatching,
      notificationIcon: const NotificationIcon(
          metaDataName: 'com.moongate.app.notification_icon'),
      callback: startPrintNotificationCallback,
    );
  }

  /// Stop the foreground service if it is running.
  Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
    // The home-screen widget is fed by this service's ticks: with nothing
    // polling any more, flip its last snapshot to stale (greyed, "updated N
    // min ago", refresh glyph) rather than let a dead print read as live.
    // Idempotent - nothing to do when no snapshot was ever written.
    await WidgetFeed.markStale();
  }

  /// Align the running service with the persisted on/off toggle. Called at
  /// startup and whenever the toggle changes.
  Future<void> sync(bool enabled) => enabled ? start() : stop();

  // ── Roster visibility (Android notification-channel settings) ────────────
  //
  // The persistent all-printers roster is the foreground service's own
  // notification: the app must always post it, but its VISIBILITY belongs to
  // the user via its notification channel. With the print cards on their own
  // channel, hiding just the roster's gives a "cards only" shade - the menu
  // row below the Notification content entry surfaces that.

  static const _notifSettings =
      MethodChannel('com.moongate.app/notif_settings');

  /// True when the user has hidden the roster's channel in Android's
  /// notification settings (importance == none); null when it can't be read
  /// (channel not created yet, or pre-Android 8).
  Future<bool?> isRosterHidden() async {
    try {
      final channels = await FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.getNotificationChannels();
      final roster =
          channels?.where((c) => c.id == _serviceChannelId).firstOrNull;
      if (roster == null) return null;
      return roster.importance == Importance.none;
    } catch (_) {
      return null;
    }
  }

  /// Open Android's own settings page for the roster's notification channel -
  /// the one place its visibility can actually be flipped.
  Future<void> openRosterChannelSettings() async {
    try {
      await _notifSettings.invokeMethod(
          'openChannelSettings', {'channelId': _serviceChannelId});
    } catch (_) {}
  }

  /// Re-read the poll interval and, if the service is running, restart it so a
  /// new cadence takes effect at once (the repeat interval is fixed at service
  /// start, so changing it needs a stop/start).
  Future<void> reschedule() async {
    if (await FlutterForegroundTask.isRunningService) {
      await stop();
      await start();
    }
  }

  /// Poke the running background task to refresh the notification immediately -
  /// call after the printer set changes (pair / remove / restore) so it updates
  /// at once instead of waiting for the next poll. No-op when off.
  Future<void> refreshNow() async {
    if (await FlutterForegroundTask.isRunningService) {
      FlutterForegroundTask.sendDataToTask('refresh');
    }
  }
}

/// Foreground-task isolate entry point. MUST be a top-level function.
@pragma('vm:entry-point')
void startPrintNotificationCallback() {
  FlutterForegroundTask.setTaskHandler(_PrintTaskHandler());
}

/// Home-screen widget: the refresh glyph's background entry point (home_widget
/// runs it in a headless engine via its interactivity callback - registered
/// from main()). Shown only while the service is off, so a one-shot poll is
/// the only way to get fresh numbers: it reuses the service's own poll code on
/// a throwaway handler and writes a snapshot still marked `monitoring: false`
/// (the service is not running; the hint says so). MUST be top-level.
@pragma('vm:entry-point')
Future<void> widgetRefreshCallback(Uri? uri) async {
  if (uri == null || uri.toString() != WidgetFeed.refreshUri) return;
  try {
    ui.DartPluginRegistrant.ensureInitialized();
  } catch (_) {}
  await _PrintTaskHandler().refreshWidgetOnce();
}

/// Runs in the background isolate. On each tick it polls every printer's
/// `/status`, refreshes the persistent status roster (one line per printer),
/// and maintains a live "Print jobs" card per active print - progress while it
/// runs, a clearable summary when it finishes (clearing it resets the print so
/// the dashboard and roster settle to Ready together).
class _PrintTaskHandler extends TaskHandler {
  final _alerts = FlutterLocalNotificationsPlugin();
  bool _busy = false;
  // Per-printer lifecycle of its print card: none → active (a live print) → done
  // (a clearable finished/cancelled/error summary). Drives when the card is
  // posted, updated and cleared. In-memory only - a service restart re-derives
  // it from the next poll.
  final Map<String, _CardPhase> _cardPhase = {};
  // Wall-clock (epoch ms) each printer's current card started. Used as the card's
  // fixed `when` so it sorts just under the roster - see _postActiveCard.
  final Map<String, int> _cardStartedAt = {};
  // Cloud last_seen per printer, refreshed once per tick by a single RLS-scoped
  // SELECT (PostgREST, NOT an Edge Function). Lets _poll skip the token mint for
  // a printer that's positively offline - see _isKnownOffline.
  Map<String, DateTime> _lastSeen = {};
  // Per-printer gcode byte offsets (from file metadata), cached per filename so
  // the notification's progress matches Mainsail's file-relative default and the
  // dashboard. Fetched once per print - see _fetchOffsets.
  final Map<String, _MetaOffsets> _meta = {};

  /// Per-printer extra-hotend object keys (`extruder1`, `extruder2`, ...),
  /// discovered once via `printer/objects/list` so multi-toolhead temps can be
  /// supplemented each tick. A cached empty list means "single hotend - never
  /// re-query"; a printer absent from the map hasn't been discovered yet.
  final Map<String, List<String>> _extraExtruders = {};

  // Last state seen from a LIVE poll, per printer - the transition baseline
  // for the loud event alerts (printEventFor). Absent until the first live
  // observation after the service starts: that one only records, never buzzes,
  // so a restart can't re-alert whatever state a printer was already in.
  // Synthetic placeholders (live: false) and offline ticks leave it untouched.
  final Map<String, String> _lastLiveState = {};
  // Last MOONGATE_NOTIFY sequence number seen per printer (from /status
  // `last_notify`, plugin 0.6.26+). Same baseline rule via shouldAlertCustom.
  final Map<String, int> _lastNotifySeq = {};
  // Heat-soak alerts armed from the preheat sheet (UI isolate), keyed by
  // printer - one snapshot per tick (see _tick) so _fetchStatus knows which
  // printers need their extra hotends supplemented while idle, and
  // _maybeFireHeatSoak can judge each live poll. See models/heat_alerts.dart.
  Map<String, HeatSoakArm> _heatArms = const {};
  late AppLocalizations _l;
  // Which notification segments to show + their order - re-read from prefs each
  // tick (the user edits them on the main isolate). Defaults to all-on.
  NotifFieldsConfig _fields = NotifFieldsConfig.defaults();
  // Local-only mode (kLocalOnlyKey) - re-read each tick like _fields; while
  // true the tunnel is skipped as a transport in _poll/_isReachable.
  bool _localOnly = false;
  // The opt-in loud finished alert + the progress-milestone cadence (v0.9.79),
  // re-read each tick like _fields.
  bool _finishedAlert = false;
  MilestoneMode _milestones = MilestoneMode.off;
  // Last milestone index alerted (or baselined) per printer for its CURRENT
  // print - see _maybeFireMilestone. Cleared when the print ends.
  final Map<String, int> _lastMilestone = {};
  // The current print's thumbnail per printer, tagged with its filename, for
  // the big-picture finished / milestone alerts. Null bytes = the file has no
  // embedded thumbnail (looked up once, not retried). See _fetchThumb.
  final Map<String, (String, Uint8List?)> _thumbs = {};

  void _log(String msg) => dev.log(msg, name: 'MOONGATE/NOTIF');

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    // Background isolate: register plugins so http / shared_preferences /
    // supabase channels work here.
    try {
      ui.DartPluginRegistrant.ensureInitialized();
    } catch (_) {}

    await _alerts.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_moongate'),
    ));
    final androidPlugin = _alerts.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Live print cards get their own silent LOW channel, separate from the
    // roster's, so the roster can be hidden on its own from Android's
    // notification settings. LOW + the fixed per-card `when` (see
    // _postActiveCard) keep them pinned just under the roster - the ordering
    // never depended on sharing its channel. Idempotent.
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _cardsChannelId,
        _cardsChannelName,
        description: _cardsChannelDesc,
        importance: Importance.low,
      ),
    );
    // Retire the old HIGH-importance "Print jobs" channel from earlier builds so
    // it stops lingering in the user's notification settings. No-op if absent.
    await androidPlugin?.deleteNotificationChannel(_legacyCardsChannelId);

    // Discrete HIGH channel for the one-shot heat-soak alert (buzzes, unlike the
    // silent roster). Idempotent - created here so it exists the moment a timer
    // is armed.
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _heatsoakChannelId,
        _heatsoakChannelName,
        description: _heatsoakChannelDesc,
        importance: Importance.high,
      ),
    );

    // Loud HIGH channel for the exceptional-event alerts (paused / failed /
    // printer error / MOONGATE_NOTIFY) - see _maybeFireEventAlerts. Idempotent.
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _eventChannelId,
        _eventChannelName,
        description: _eventChannelDesc,
        importance: Importance.high,
      ),
    );

    // DEFAULT-importance channel for the opt-in progress milestones (v0.9.79):
    // sounds once per milestone, no heads-up banner, mutable on its own.
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _milestoneChannelId,
        _milestoneChannelName,
        description: _milestoneChannelDesc,
        importance: Importance.defaultImportance,
      ),
    );

    // Clear any per-print cards stranded by a previous run (force-stop / crash)
    // so we never show a stale "printing" card. Only our card-id range is
    // touched - never the foreground-service notification (id 4711).
    try {
      for (final a in await _alerts.getActiveNotifications()) {
        final id = a.id;
        if (id != null && id != _serviceId && (id & 0x10000000) != 0) {
          await _alerts.cancel(id);
        }
      }
    } catch (_) {}

    // Supabase in this isolate re-loads the persisted anon session, so it can
    // mint the same per-printer access tokens the app uses. Never signs in
    // here: an identity is the UI isolate's to create (v0.9.81), and the
    // token refresh adopts the UI's rotation instead of racing it.
    try {
      await SupabaseService.instance.initialize(allowSignIn: false);
    } catch (e) {
      _log('Supabase init failed in isolate: $e');
    }

    _l = await _loadL10n(); // localise the notification to the app's language

    // Locale-aware 12/24h clock for the print-finish ETA. This background
    // isolate has no BuildContext (so no TimeOfDay.format); intl's locale
    // formatter needs its symbol data loaded once before DateFormat.jm runs.
    try {
      await initializeDateFormatting();
    } catch (_) {}

    _tick(); // immediate first poll so the notification isn't empty for 30s
  }

  @override
  void onRepeatEvent(DateTime timestamp) => _tick();

  @override
  void onReceiveData(Object data) {
    // Main app signalled a printer add / remove / restore - refresh now rather
    // than waiting for the next 30s/2min tick. _tick() reloads the registry
    // from disk, so it picks up the change immediately.
    _tick();
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {
    // Service stopped (notifications turned off) - remove our per-print cards;
    // the foreground-service roster is torn down by the plugin separately.
    for (final pid in _cardPhase.keys.toList()) {
      try {
        await _alerts.cancel(_cardId(pid));
      } catch (_) {}
    }
    // The widget's snapshot is no longer live - grey it (see WidgetFeed).
    await WidgetFeed.markStale();
  }

  Future<void> _tick() async {
    if (_busy) return;
    _busy = true;
    try {
      // Re-read the notification-content config the user may have changed on the
      // main isolate. SharedPreferences caches per-isolate, so reload() first or
      // we'd never see their edits (same gotcha as the printer-set refresh).
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      _fields = NotifFieldsConfig.fromPrefs(
        prefs.getString(kNotifFieldsOrderKey),
        prefs.getString(kNotifFieldsEnabledKey),
      );
      final onlineOnly = prefs.getBool(kNotifOnlineOnlyKey) ?? false;
      final activeOnly = prefs.getBool(kNotifActiveOnlyKey) ?? false;
      // Local-only mode (the dashboard's cloud toggle): background monitoring
      // is LAN-only too - the tunnel base and its reachability probe are
      // skipped in _poll, so a printer with no LAN answer reads Offline. The
      // reload() above keeps this in step with the toggle within one tick.
      _localOnly = prefs.getBool(kLocalOnlyKey) ?? false;
      // The watch-friendly extras (v0.9.79), toggled on the Notification
      // content screen.
      _finishedAlert = prefs.getBool(kNotifFinishedAlertKey) ?? false;
      _milestones =
          MilestoneMode.fromPref(prefs.getString(kNotifMilestonesKey));
      // Mirror the dashboard's "Auto-arrange by status" toggle (same key +
      // default as autoArrangeProvider): ON floats active prints to the top by
      // live status; OFF keeps the user's saved manual order so the roster
      // matches the tiles.
      final autoArrange = prefs.getBool(kAutoArrangeByStatusKey) ?? true;

      await PrinterRegistry.instance.load();
      final printers = PrinterRegistry.instance.printers;

      // Armed heat-soak alerts - read once per tick, like the prefs above (the
      // preheat sheet writes them on the main isolate).
      _heatArms = await HeatsoakTimers.snapshot();

      // One cheap fleet read of last_seen (PostgREST, not an Edge call) gates the
      // per-printer token mints below, so an offline printer costs zero Edge
      // Function calls even though this service polls 24/7.
      await _refreshLiveness();

      final entries = <(PrinterConfig, _Poll?)>[];
      final postedDoneThisTick = <String>{};

      for (final p in printers) {
        final s = await _poll(p);

        // Only a LIVE /status read (a genuine Klipper state) drives the card
        // lifecycle. A connectivity placeholder (synthetic Idle, live == false)
        // or an offline tick (s == null) must NOT touch the cards - otherwise a
        // transient network blip looks like the print ending and would wrongly
        // clear the card. Offline mid-print just leaves the existing card alone.
        // The same rule guards the loud event alerts: only a live transition
        // (or a fresh MOONGATE_NOTIFY seq) may buzz.
        if (s != null && s.live) {
          await _maybeFireEventAlerts(p, s);
          await _maybeFireHeatSoak(p, s);
          await _updateCardFor(p, s, postedDoneThisTick);
        }

        entries.add((p, s)); // every printer, online or not
      }

      // Float active prints to the top - same ranking the dashboard uses
      // (printerStatusRank), stable within a tier (original order preserved).
      // Only when auto-arrange is on; off = keep the manual dashboard order
      // (entries are already in the registry order the tiles use).
      final sorted = _sortEntries(entries, autoArrange);

      // Feed the home-screen widget from this same poll - one snapshot per
      // tick, every printer in roster order, no second poller (v0.9.79).
      await _publishWidget(sorted, monitoring: true);

      // "Show only online devices": drop offline / shut-down printers from the
      // roster; "Show only active prints" (v0.9.86) drops the Ready / Idle rows
      // too, so a finished print leaves the bar the moment it completes. The
      // foreground service keeps running - both filters are display-only.
      final shown = [
        for (final e in sorted)
          if (!(onlineOnly && _isOffline(e.$2)) &&
              !(activeOnly && _isIdleRow(e.$2)))
            e,
      ];

      // A filter that empties the list gets its own calm line instead of the
      // alarming "No printers": the online-only case keeps the idle watcher
      // line (#126), the active-only case says what it is waiting for.
      final String? emptyLine;
      if (shown.isNotEmpty || printers.isEmpty) {
        emptyLine = null;
      } else if (activeOnly) {
        emptyLine = _l.printNotifWaitingActive;
      } else if (onlineOnly) {
        emptyLine = _l.printNotifWatching;
      } else {
        emptyLine = null;
      }
      await _updatePersistent(shown, emptyLine: emptyLine);

      // A "Finished" card that's vanished from the shade since a prior tick was
      // swiped away or cleared via its ✕ action - treat that as the user
      // clearing the print and reset Klipper to standby, so the dashboard badge
      // and the roster line settle to Ready together.
      await _detectClearedDoneCards(printers, postedDoneThisTick);

      // Heat-soak alerts for printers that no longer exist are dropped here;
      // the live ones were judged per printer above (_maybeFireHeatSoak).
      await _pruneHeatArms(printers);
    } catch (e) {
      _log('tick failed: $e');
    } finally {
      _busy = false;
    }
  }

  /// Sort rank for a printer's notification line - shares printerStatusRank
  /// with the dashboard so the two orderings stay identical. A warming printer
  /// counts as 'heating' (Printing tier); an unreachable one as 'offline'.
  int _rank(_Poll? s) {
    if (s == null) return printerStatusRank('offline');
    if (s.state == 'shutdown') return printerStatusRank('offline');
    if (_warming(s)) return printerStatusRank('heating');
    return printerStatusRank(s.state);
  }

  /// A roster entry that renders as "Offline": unreachable (null poll) or a
  /// shut-down Klipper. The "show only online devices" filter hides these.
  static bool _isOffline(_Poll? s) => s == null || s.state == 'shutdown';

  /// A roster entry that renders as "Ready" or "Idle": the "show only active
  /// prints" filter hides these (rule in hidesWhenActiveOnly; a warming
  /// printer reads "Heating" and stays).
  bool _isIdleRow(_Poll? s) =>
      s != null && hidesWhenActiveOnly(s.state, heating: _warming(s));

  /// Roster order: by [_rank] when [autoArrange] is on (stable within a tier),
  /// else the registry's own order, which is the dashboard's manual order.
  List<(PrinterConfig, _Poll?)> _sortEntries(
      List<(PrinterConfig, _Poll?)> entries, bool autoArrange) {
    if (!autoArrange) return entries;
    final ranked = [for (var i = 0; i < entries.length; i++) (i, entries[i])];
    ranked.sort((a, b) {
      final ra = _rank(a.$2.$2);
      final rb = _rank(b.$2.$2);
      return ra != rb ? ra.compareTo(rb) : a.$1.compareTo(b.$1);
    });
    return [for (final r in ranked) r.$2];
  }

  // ── Home-screen widget feed ────────────────────────────────────────────────

  /// Write the fleet snapshot the Android home-screen widget renders (see
  /// models/widget_snapshot.dart): every printer in [entries]' order, each
  /// with the roster's own state word and the card's remaining / finish
  /// strings, so the widget agrees with the notification to the character.
  Future<void> _publishWidget(List<(PrinterConfig, _Poll?)> entries,
      {required bool monitoring}) async {
    final printers = [for (final e in entries) _widgetPrinter(e.$1, e.$2)];
    await WidgetFeed.publish(WidgetSnapshot(
      updatedAt:  DateTime.now().millisecondsSinceEpoch,
      monitoring: monitoring,
      printers:   printers,
      featured:   pickFeaturedIndex(printers),
      strings:    WidgetFeed.templates(_l),
    ));
  }

  /// One printer's widget row from its poll. The raw [WidgetPrinter.state]
  /// is normalised to what the colour and the rank key off ('offline' for
  /// unreachable / shut down, 'heating' while warming, 'waiting' for the
  /// reachable-but-silent placeholder); the label is the roster's word, except
  /// that a printer the phone cannot reach at all reads "Powered off" on the
  /// widget (Paul's wording; the tiles keep "Offline"). A Klipper that is
  /// reachable but shut down keeps the roster's "Offline".
  WidgetPrinter _widgetPrinter(PrinterConfig p, _Poll? s) {
    if (s == null) {
      return WidgetPrinter(
          id: p.id, name: p.name, state: 'offline', stateLabel: _l.widgetPoweredOff);
    }
    if (s.state == 'shutdown') {
      return WidgetPrinter(
          id: p.id, name: p.name, state: 'offline', stateLabel: _rosterLabel(s));
    }
    final active = s.state == 'printing' || s.state == 'paused';
    final rem    = _remainingSeconds(s);
    final file   = s.filename;
    final layers = active &&
            s.currentLayer != null &&
            (s.totalLayer ?? 0) > 0
        ? _l.singleLayer(s.currentLayer!, s.totalLayer!)
        : null;
    return WidgetPrinter(
      id:             p.id,
      name:           p.name,
      state:          _warming(s) ? 'heating' : s.state,
      stateLabel:     _rosterLabel(s),
      progress:       active ? s.progress : 0,
      remainingSec:   rem?.round(),
      remainingLabel: rem == null ? null : '~${_formatRemaining(rem)}',
      finishClock:    rem == null ? null : _formatFinishClock(rem),
      filename:       active && file != null && file.isNotEmpty
          ? file.split('/').last
          : null,
      layerLabel:     layers,
      hotend:         s.hotend,
      hotendTarget:   s.hotendTarget,
      bed:            s.bed,
      bedTarget:      s.bedTarget,
      chamber:        s.chamberTemp,
    );
  }

  /// One-shot poll for the widget's refresh glyph (service off): the same
  /// set-up onStart does for what the poll needs - Supabase for the access
  /// tokens, the locale, the clock format - then every printer once and a
  /// snapshot, still `monitoring: false`. No notifications are touched: the
  /// cards and alerts belong to the running service alone.
  Future<void> refreshWidgetOnce() async {
    try {
      await SupabaseService.instance
          .initialize(allowSignIn: false, keepFresh: false);
    } catch (e) {
      _log('Supabase init failed for widget refresh: $e');
    }
    _l = await _loadL10n();
    try {
      await initializeDateFormatting();
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      _localOnly        = prefs.getBool(kLocalOnlyKey) ?? false;
      final autoArrange = prefs.getBool(kAutoArrangeByStatusKey) ?? true;
      await PrinterRegistry.instance.load();
      await _refreshLiveness();
      final entries = <(PrinterConfig, _Poll?)>[];
      for (final p in PrinterRegistry.instance.printers) {
        entries.add((p, await _poll(p)));
      }
      await _publishWidget(_sortEntries(entries, autoArrange),
          monitoring: false);
    } catch (e) {
      _log('widget refresh failed: $e');
    }
  }

  Future<void> _updatePersistent(List<(PrinterConfig, _Poll?)> entries,
      {String? emptyLine}) async {
    final String title;
    final String text;
    if (entries.isEmpty) {
      title = 'Moongate';
      // A roster filter that hid every printer passes its own calm line
      // ([emptyLine]) instead of the alarming "No printers", which a user
      // flagged as naggy (#126). The real fix, letting the watcher sleep via
      // push, is tracked separately.
      text = emptyLine ?? _l.printNotifNoPrinters;
    } else if (entries.length == 1) {
      // Single printer: emoji + full status on the title line.
      title = _statusLine(entries.first.$1.name, entries.first.$2,
          withEmoji: true);
      text = '';
    } else {
      // Collapsed glance = just the status emojis (one per printer, in order).
      // Expanded body = the full per-printer lines, with NO repeated emoji so
      // it reads cleanly rather than busy.
      title = entries.map((e) => _emoji(e.$2)).join(' ');
      text = entries.map((e) => _statusLine(e.$1.name, e.$2)).join('\n');
    }
    await FlutterForegroundTask.updateService(
      notificationTitle: title,
      notificationText: text,
    );
  }

  // ── Liveness (offline gate) ─────────────────────────────────────────────────

  /// Refresh every owned printer's cloud last_seen in one RLS-scoped query
  /// (PostgREST - not an Edge Function). Best-effort: on failure we keep the
  /// previous snapshot, and the gate fails open on anything unknown.
  Future<void> _refreshLiveness() async {
    try {
      final rows = await SupabaseService.instance.client
          .from('printers')
          .select('id, last_seen');
      final next = <String, DateTime>{};
      for (final r in rows as List) {
        final id = r['id'] as String?;
        final raw = r['last_seen'] as String?;
        if (id == null || raw == null) continue;
        final ts = DateTime.tryParse(raw);
        if (ts != null) next[id] = ts.toUtc();
      }
      _lastSeen = next;
    } catch (_) {
      // Keep the prior snapshot; _isKnownOffline fails open on unknown ids.
    }
  }

  /// True only with positive evidence the printer is offline: a known last_seen
  /// older than the window (2× the 5-min heartbeat + slack). Unknown → false, so
  /// the gate fails open and polls rather than hiding a live printer.
  bool _isKnownOffline(String printerId) {
    final ts = _lastSeen[printerId];
    if (ts == null) return false;
    return DateTime.now().toUtc().difference(ts) >= const Duration(minutes: 12);
  }

  /// Token-free LAN reachability: HEAD the persisted LAN URL; any HTTP answer
  /// (even 401) means the Pi is up on this network, so a printer that's offline
  /// in the cloud but reachable on the LAN still gets polled. Remote → fast-fail.
  Future<bool> _lanHeadReachable(PrinterConfig p) async {
    final lan = p.lanUrl;
    if (lan == null || lan.isEmpty) return false;
    try {
      await http.head(Uri.parse(lan)).timeout(const Duration(seconds: 2));
      return true;
    } catch (_) {
      return false;
    }
  }

  // ── Polling ───────────────────────────────────────────────────────────────

  Future<_Poll?> _poll(PrinterConfig p) async {
    // Cloudless LAN-only printer: no cloud row exists, so minting a
    // printer-access token here just 404s on every tick. Skip it outright -
    // zero cloud calls. (LAN-side notification polling is a separate follow-up.)
    if (p.lanOnly) return null;

    // Liveness gate (mirrors the dashboard): skip the token mint - an Edge call
    // - for a printer with positive evidence of being offline (stale cloud
    // last_seen) and no token-free LAN answer. Fails open on unknown last_seen.
    if (_isKnownOffline(p.id) && !await _lanHeadReachable(p)) {
      return null; // offline → no token, zero Edge Function cost
    }
    final PrinterAccess access;
    try {
      // Cached per-isolate so a 30 s / 5 s poll loop reuses one token for
      // ~4.5 min instead of minting a fresh one from /printer-access on every
      // single tick. Running 24/7 in this foreground service, the uncached call
      // was a major source of Edge Function invocations - even for printers
      // that are powered off (their last token mints fine regardless).
      access = await PrinterAccessCache.instance.get(p.id);
    } catch (_) {
      return null; // offline / not yet heartbeated / network
    }
    final bases = <(String, bool)>[
      if (p.lanUrl != null && p.lanUrl!.isNotEmpty) (p.lanUrl!, true),
      if (!_localOnly &&
          access.tunnelUrl != null && access.tunnelUrl!.isNotEmpty)
        (access.tunnelUrl!, false),
    ];
    for (final (base, isLan) in bases) {
      final r = await _fetchStatus(p.id, base, access.accessToken, isLan,
          chamberSensor: p.chamberSensor);
      if (r != null) return r;
    }
    // No /status answer on any path. Distinguish a Pi that's up but whose
    // Moongate/Klipper stack isn't responding (Idle) from one that's genuinely
    // unreachable / powered off (Offline). A stale tunnel URL lingers in the
    // cloud after a Pi shuts down (printer-access still hands back the last
    // known one), so "a tunnel URL exists" is NOT proof of life - probe like
    // the dashboard does. The synthetic Idle is marked live: false so it never
    // drives a state-change alert.
    if (await _isReachable(p, access)) {
      // A hard machine error can take /status down with it: Moonraker's
      // objects query dies when Klippy disconnects, so the plugin answers
      // 502 exactly when there's the most to say. /server/info keeps
      // answering then (the same trick the plugin's own push watcher uses),
      // so ask it before settling for the Idle placeholder - a shutdown seen
      // here is a REAL state and drives the machine-error alert.
      for (final (base, isLan) in bases) {
        final health =
            await _fetchKlippyHealth(base, access.accessToken, isLan: isLan);
        if (health == null) continue;
        if (health.state == 'shutdown' || health.state == 'error') {
          return _Poll(
            state: 'shutdown',
            progress: 0,
            printDurationSec: 0,
            reason: health.reason,
            hotend: 0,
            hotendTarget: 0,
            bed: 0,
            bedTarget: 0,
          );
        }
        break; // Klippy is fine - the stack is just starting up / restarting
      }
      return const _Poll(
        state: 'waiting',
        progress: 0,
        printDurationSec: 0,
        hotend: 0,
        hotendTarget: 0,
        bed: 0,
        bedTarget: 0,
        live: false,
      );
    }
    return null; // genuinely unreachable → Offline
  }

  /// HEAD the LAN and tunnel bases: ANY HTTP answer (even a 401 / 502) proves
  /// the host is up; only a thrown error means nothing is listening. Mirrors
  /// [PrinterStatusService] `_isPiReachable` so the notification's
  /// Idle-vs-Offline call matches the dashboard's. Used after every /status
  /// path has failed, to avoid labelling a powered-off printer "Idle".
  Future<bool> _isReachable(PrinterConfig p, PrinterAccess access) async {
    final candidates = <String>[
      if (p.lanUrl != null && p.lanUrl!.isNotEmpty) p.lanUrl!,
      // Local-only mode: even a HEAD to the tunnel is remote traffic the
      // toggle promises not to send.
      if (!_localOnly &&
          access.tunnelUrl != null && access.tunnelUrl!.isNotEmpty)
        access.tunnelUrl!,
    ];
    for (final base in candidates) {
      try {
        await http.head(Uri.parse(base)).timeout(const Duration(seconds: 4));
        return true;
      } catch (_) {
        // Refused / timeout / DNS - try the next candidate.
      }
    }
    return false;
  }

  Future<_Poll?> _fetchStatus(
      String printerId, String base, String token, bool isLan,
      {String? chamberSensor}) async {
    try {
      // v0.9.77: name the chamber sensor the user picked (or "auto"), exactly
      // as the dashboard poll does, so the plugin (0.6.30+) folds that one in
      // and the heat-soak / cool-down alerts judge the same reading the tile
      // shows. Older plugins ignore the parameter.
      // v0.9.87: token in the request body, not the URL - the same call
      // the dashboard poll makes (plugin_request.dart).
      final resp = await fetchPluginStatus(
        printerId: printerId,
        base:      base,
        token:     token,
        isLan:     isLan,
        chamber:   chamberSensor ?? 'auto',
        timeout:   const Duration(seconds: 6),
      );
      if (resp.statusCode != 200) return null;
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      final result = body['result'] as Map<String, dynamic>?;
      PluginStatusTransport.noteVersion(
          printerId, result?['plugin_version'] as String?);
      final status = result?['status'] as Map<String, dynamic>?;
      if (status == null) return null;

      final printStats = status['print_stats'] as Map<String, dynamic>? ?? const {};
      final extruder   = status['extruder']     as Map<String, dynamic>? ?? const {};
      final bed        = status['heater_bed']   as Map<String, dynamic>? ?? const {};
      // The chamber sensor the plugin folds into /status (a temperature_sensor
      // / heater_generic / temperature_fan named *chamber*) - the heat-soak
      // alert's chamber wait reads it. Absent on printers without one.
      final chamber    = _pickChamber(status, chosen: chamberSensor);

      // Last MOONGATE_NOTIFY message (plugin 0.6.26+, /status top level) -
      // rides both return paths below so a macro message still alerts while
      // Klipper is shut down. Absent on older plugins (null seq = untracked);
      // present-but-null on a 0.6.26+ plugin with nothing sent since its
      // start (seq 0 = the baseline that lets its first message alert).
      final hasNotifyKey = result?.containsKey('last_notify') ?? false;
      final lastNotify   = result?['last_notify'] as Map<String, dynamic>?;
      final notifySeq    = lastNotify == null
          ? (hasNotifyKey ? 0 : null)
          : (lastNotify['seq'] as num?)?.toInt();
      final notifyText   = lastNotify?['text'] as String?;

      // The plugin's /status returns ONLY print_stats / heater_bed / extruder -
      // progress lives in display_status & virtual_sdcard, which aren't in this
      // payload. Mirror PrinterStatusService and pull them from a supplementary
      // /printer/objects/query, otherwise % stays pinned at 0 the whole print.
      var display  = status['display_status'] as Map<String, dynamic>?;
      var sdcard   = status['virtual_sdcard'] as Map<String, dynamic>?;
      var webhooks = status['webhooks'] as Map<String, dynamic>?;
      if (display == null || sdcard == null || webhooks == null) {
        final supp = await _fetchProgress(base, token, isLan: isLan);
        display  ??= supp?['display_status'] as Map<String, dynamic>?;
        sdcard   ??= supp?['virtual_sdcard'] as Map<String, dynamic>?;
        webhooks ??= supp?['webhooks'] as Map<String, dynamic>?;
      }

      // Klipper not engaged - e.g. the printer's mainboard is switched off while
      // the Pi stays powered (common, with a separate Pi supply). Moonraker still
      // answers, but print_stats is FROZEN at its last value (often "printing")
      // with no live temps - so trusting it shows a stale "Printing" and leaves
      // the print card stuck. webhooks.state is the source of truth; mirror the
      // dashboard (PrinterStatusService) and treat shutdown/error as offline, so
      // the roster reads Offline and _updateCardFor clears the stuck card.
      final klippyState = webhooks?['state'] as String?;
      if (klippyState == 'shutdown' || klippyState == 'error') {
        return _Poll(
          state:            'shutdown',
          progress:         0,
          printDurationSec: 0,
          // Klipper's own explanation ("Shutdown due to M112 command", MCU
          // errors...) - the machine-error alert's body, like the iOS push.
          reason:     firstDetailLine(webhooks?['state_message'] as String?),
          notifySeq:  notifySeq,
          notifyText: notifyText,
          hotend:           0,
          hotendTarget:     0,
          bed:              0,
          bedTarget:        0,
        );
      }

      final state    = (printStats['state'] as String?) ?? 'standby';
      final filename = printStats['filename'] as String?;
      // `print_stats.info.current_layer` / `total_layer` - set by the slicer's
      // SET_PRINT_STATS_INFO calls; absent otherwise. The widget's layer line.
      final layerInfo = printStats['info'] as Map<String, dynamic>?;

      // File-relative progress, matching Mainsail and the dashboard (shared
      // computePrintProgress). Needs the gcode byte offsets from file metadata;
      // fetch them once per print, cached per printer. Until they load we fall
      // back to display_status / virtual_sdcard (within ~1% of Mainsail).
      _MetaOffsets? offsets;
      if (state == 'printing' && filename != null && filename.isNotEmpty) {
        offsets =
            await _fetchOffsets(printerId, base, token, filename, isLan: isLan);
      }
      // The print's thumbnail for the big-picture finished / milestone alerts
      // (v0.9.79) - one lookup per print, and only while either alert is on.
      if ((_finishedAlert || _milestones != MilestoneMode.off) &&
          (state == 'printing' || state == 'paused') &&
          filename != null &&
          filename.isNotEmpty) {
        await _fetchThumb(printerId, base, token, filename, isLan: isLan);
      }
      final progress = computePrintProgress(
        filePosition:    (sdcard?['file_position'] as num?)?.toDouble(),
        gcodeStartByte:  offsets?.startByte,
        gcodeEndByte:    offsets?.endByte,
        displayProgress: (display?['progress'] as num?)?.toDouble(),
        sdcardProgress:  (sdcard?['progress'] as num?)?.toDouble(),
      );

      // Multi-toolhead temps for the notification's hotend line (Option C:
      // "🔥210° 205° 25°"). Only while a card actually shows temps (printing /
      // paused), and only when the printer reports extra hotends. T0 is the
      // extruder already in this payload; the rest come from a supplement that
      // hits the Pi directly (no Supabase cost), mirroring PrinterStatusService.
      final toolheads = <ToolheadTemp>[
        ToolheadTemp(
          index:  0,
          temp:   (extruder['temperature'] as num?)?.toDouble() ?? 0,
          target: (extruder['target']      as num?)?.toDouble() ?? 0,
        ),
      ];
      // ...and while a heat-soak alert armed for a tool beyond T0 waits on
      // this printer, so an idle IDEX / tool changer's extra readings reach
      // _maybeFireHeatSoak (the roster itself never shows them while idle).
      final wantsExtras =
          _heatArms[printerId]?.needsExtraHotends ?? false;
      if (state == 'printing' || state == 'paused' || wantsExtras) {
        final extras =
            await _discoverExtruders(printerId, base, token, isLan: isLan);
        if (extras.isNotEmpty) {
          final supp = await _fetchExtruders(base, token, extras, isLan: isLan);
          if (supp != null) {
            for (final key in extras) {
              final obj = supp[key] as Map<String, dynamic>?;
              if (obj == null) continue;
              toolheads.add(ToolheadTemp(
                index:  int.tryParse(key.substring(8)) ?? 0,
                temp:   (obj['temperature'] as num?)?.toDouble() ?? 0,
                target: (obj['target']      as num?)?.toDouble() ?? 0,
              ));
            }
            toolheads.sort((a, b) => a.index.compareTo(b.index));
          }
        }
      }

      return _Poll(
        state:            state,
        progress:         progress,
        printDurationSec: (printStats['print_duration'] as num?)?.toDouble() ?? 0,
        filename:         filename,
        // The gcode-level failure reason when Klipper gives one ("Move out of
        // range ...") - print_stats.message accompanies the 'error' state.
        reason:     firstDetailLine(printStats['message'] as String?),
        notifySeq:  notifySeq,
        notifyText: notifyText,
        filamentUsedMm:   (printStats['filament_used']  as num?)?.toDouble(),
        filamentTotalMm:  offsets?.filamentTotalMm,
        slicerEstimateSec: offsets?.estimatedTimeSec,
        hotend:           (extruder['temperature'] as num?)?.toDouble() ?? 0,
        hotendTarget:     (extruder['target']      as num?)?.toDouble() ?? 0,
        bed:              (bed['temperature']      as num?)?.toDouble() ?? 0,
        bedTarget:        (bed['target']           as num?)?.toDouble() ?? 0,
        chamberTemp:      (chamber?['temperature'] as num?)?.toDouble() ?? 0,
        chamberTarget:    (chamber?['target']      as num?)?.toDouble() ?? 0,
        toolheads:        toolheads,
        currentLayer:     (layerInfo?['current_layer'] as num?)?.toInt(),
        totalLayer:       (layerInfo?['total_layer']   as num?)?.toInt(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Supplementary fetch. The moongate /status payload omits display_status,
  /// virtual_sdcard & webhooks (Klipper health), so read them from Moonraker:
  /// LAN goes through nginx untouched (no auth header - Moonraker would reject
  /// our EdDSA token as a bad JWT), the tunnel goes through the auth proxy
  /// (Bearer). Best-effort - null on any failure just leaves progress at 0.
  Future<Map<String, dynamic>?> _fetchProgress(String base, String token,
      {required bool isLan}) async {
    try {
      final uri = Uri.parse(
          '$base/printer/objects/query?display_status&virtual_sdcard&webhooks');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return null;
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      return body['result']?['status'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  /// Klippy's own health via Moonraker's /server/info - which keeps answering
  /// while Klipper is shut down or disconnected, precisely when /status can't
  /// (the plugin's push watcher leans on the same trick). When it reports a bad
  /// state, best-effort /printer/info supplies Klipper's reason. Null when
  /// Moonraker itself didn't answer (powered off / still starting up). Same
  /// transports as _fetchProgress: LAN plain, tunnel through the auth proxy.
  Future<({String state, String reason})?> _fetchKlippyHealth(
      String base, String token,
      {required bool isLan}) async {
    final headers = isLan ? null : {'Authorization': 'Bearer $token'};
    try {
      final resp = await http
          .get(Uri.parse('$base/server/info'), headers: headers)
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return null;
      final body  = jsonDecode(resp.body) as Map<String, dynamic>;
      final state = body['result']?['klippy_state'] as String?;
      if (state == null || state.isEmpty) return null;
      var reason = '';
      if (state == 'shutdown' || state == 'error') {
        try {
          final r = await http
              .get(Uri.parse('$base/printer/info'), headers: headers)
              .timeout(const Duration(seconds: 5));
          if (r.statusCode == 200) {
            final b = jsonDecode(r.body) as Map<String, dynamic>;
            reason = firstDetailLine(b['result']?['state_message'] as String?);
          }
        } catch (_) {
          // A reason-less alert still beats a missed one.
        }
      }
      return (state: state, reason: reason);
    } catch (_) {
      return null;
    }
  }

  /// Fetch + cache the printing file's gcode body byte offsets (per printer, per
  /// filename) so progress can be computed file-relative like Mainsail. Fetched
  /// once per print - the offsets don't change - so it adds no per-tick cost. On
  /// any failure the previous cache entry is kept (progress just falls back).
  Future<_MetaOffsets?> _fetchOffsets(
      String printerId, String base, String token, String filename,
      {required bool isLan}) async {
    final cached = _meta[printerId];
    if (cached != null && cached.filename == filename) return cached;
    try {
      final uri = Uri.parse(
          '$base/server/files/metadata?filename=${Uri.encodeComponent(filename)}');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return cached;
      final result = (jsonDecode(resp.body) as Map<String, dynamic>)['result']
          as Map<String, dynamic>?;
      final m = _MetaOffsets(
        filename,
        (result?['gcode_start_byte'] as num?)?.toInt(),
        (result?['gcode_end_byte']   as num?)?.toInt(),
        (result?['estimated_time']   as num?)?.toDouble(),
        (result?['filament_total']   as num?)?.toDouble(),
      );
      _meta[printerId] = m;
      return m;
    } catch (_) {
      return cached;
    }
  }

  /// Fetch the current print's embedded thumbnail once per file (the largest
  /// no wider than 400 px, like the dashboard tile) and cache it per printer
  /// for the big-picture alerts. A missing thumbnail is remembered as null so
  /// the file isn't re-queried every tick; a transport failure is simply
  /// retried next tick. Same header rule as the other supplements.
  Future<void> _fetchThumb(
      String printerId, String base, String token, String filename,
      {required bool isLan}) async {
    final cached = _thumbs[printerId];
    if (cached != null && cached.$1 == filename) return;
    try {
      final headers = isLan ? null : {'Authorization': 'Bearer $token'};
      final metaUri = Uri.parse(
          '$base/server/files/metadata?filename=${Uri.encodeComponent(filename)}');
      final metaResp = await http
          .get(metaUri, headers: headers)
          .timeout(const Duration(seconds: 5));
      if (metaResp.statusCode != 200) return;
      final thumbs = (jsonDecode(metaResp.body)['result']?['thumbnails']
              as List<dynamic>?) ??
          const [];
      int widthOf(Map<String, dynamic> t) => (t['width'] as num?)?.toInt() ?? 0;
      final sized = thumbs.whereType<Map<String, dynamic>>().toList()
        ..sort((a, b) => widthOf(a).compareTo(widthOf(b)));
      if (sized.isEmpty) {
        _thumbs[printerId] = (filename, null);
        return;
      }
      final capped = sized.where((t) => widthOf(t) <= 400).toList();
      final rel =
          (capped.isNotEmpty ? capped.last : sized.first)['relative_path']
              as String?;
      if (rel == null) {
        _thumbs[printerId] = (filename, null);
        return;
      }
      // relative_path is relative to the gcode's own folder.
      final slash = filename.lastIndexOf('/');
      final path  = slash < 0 ? rel : '${filename.substring(0, slash)}/$rel';
      final imgUri = Uri.parse('$base/server/files/gcodes/'
          '${path.split('/').map(Uri.encodeComponent).join('/')}');
      final imgResp = await http
          .get(imgUri, headers: headers)
          .timeout(const Duration(seconds: 8));
      if (imgResp.statusCode != 200) return;
      _thumbs[printerId] = (filename, imgResp.bodyBytes);
    } catch (_) {}
  }

  // ── Multi-toolhead temps (extra hotends) ─────────────────────────────────

  /// Discover a printer's extra hotend object names (`extruder1`, `extruder2`,
  /// ...) once via `printer/objects/list`, cached per printer. Klipper names
  /// extra hotends `extruder{N}`; `extruder_stepper <name>` helpers carry a
  /// space, so an exact `^extruder\d+$` match picks only real hotends. A cached
  /// empty list means single-hotend (never re-queried). Only cached on a 200 so
  /// a cold-tunnel blip retries next tick. Pi-direct - no Supabase cost.
  Future<List<String>> _discoverExtruders(
      String printerId, String base, String token,
      {required bool isLan}) async {
    final cached = _extraExtruders[printerId];
    if (cached != null) return cached;
    try {
      final uri = Uri.parse('$base/printer/objects/list');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return const [];
      final objects =
          (jsonDecode(resp.body)['result']?['objects'] as List<dynamic>?) ??
              const [];
      final extra = <String>[];
      for (final o in objects) {
        final key = o.toString();
        if (RegExp(r'^extruder\d+$').hasMatch(key)) extra.add(key);
      }
      extra.sort((a, b) =>
          int.parse(a.substring(8)).compareTo(int.parse(b.substring(8))));
      _extraExtruders[printerId] = extra;
      return extra;
    } catch (_) {
      return const [];
    }
  }

  /// Fetch the live objects for [keys] (a printer's extra hotends) in one
  /// `printer/objects/query`, returning the Moonraker `status` map or null on
  /// failure. Same header rule as the other supplements (LAN header-less, tunnel
  /// Bearer).
  Future<Map<String, dynamic>?> _fetchExtruders(
      String base, String token, List<String> keys,
      {required bool isLan}) async {
    try {
      final query = keys.map(Uri.encodeComponent).join('&');
      final uri = Uri.parse('$base/printer/objects/query?$query');
      final resp = await http
          .get(uri, headers: isLan ? null : {'Authorization': 'Bearer $token'})
          .timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return null;
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      return body['result']?['status'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  // ── Formatting ──────────────────────────────────────────────────────────────

  /// True while a heater is still ramping to a set target and we should show a
  /// "Heating" line instead of the static Ready/Idle/0% label - i.e. pre-print
  /// soak, or the start of a print before extrusion (progress still ~0). Not
  /// for a paused print, where "Paused x%" is the more useful line.
  bool _warming(_Poll s) =>
      s.isHeating &&
      s.state != 'paused' &&
      (s.state != 'printing' || s.progress < 0.02);

  /// One line per printer for the status roster: just the name and a plain
  /// state word. All the live detail (progress, ETA, temps) lives on the
  /// per-print "Print jobs" card now, not here.
  String _statusLine(String name, _Poll? s, {bool withEmoji = false}) {
    final e = withEmoji ? '${_emoji(s)} ' : '';
    return '$e$name - ${_rosterLabel(s)}';
  }

  /// The plain state word shown for a printer on the status roster: Offline /
  /// Heating / Printing / Paused / Error / Starting up / Idle / Ready. A
  /// finished or cancelled print reads "Ready" - the printer is free again and
  /// the card carries the outcome.
  String _rosterLabel(_Poll? s) {
    if (s == null) return _l.printStatusOffline;
    if (_warming(s)) return _l.printStatusHeating;
    switch (s.state) {
      case 'printing':
        return _l.printStatusPrinting;
      case 'paused':
        return _l.printStatusPaused;
      case 'complete':
      case 'cancelled':
        return _l.printStatusReady;
      case 'error':
        return _l.printStatusError;
      case 'shutdown':
        return _l.printStatusOffline;
      case 'startup':
      case 'starting_up':
      case 'connecting':
        return _l.printStatusStartingUp;
      case 'waiting':
        return _l.printStatusIdle;
      case 'standby':
      default:
        return _l.printStatusReady;
    }
  }

  /// Render one configured [field] for state [s], or null when it doesn't apply
  /// (e.g. remaining/ETA before the print is far enough along to estimate).
  String? _fieldSegment(NotifField field, _Poll s) {
    switch (field) {
      case NotifField.progress:
        return '${(s.progress * 100).round()}%';
      case NotifField.remaining:
        final rem = _remainingSeconds(s);
        return rem == null ? null : '~${_formatRemaining(rem)}';
      case NotifField.eta:
        final rem = _remainingSeconds(s);
        if (rem == null) return null;
        final clock = _formatFinishClock(rem);
        return clock == null ? null : '$kNotifEtaMarker$clock';
      case NotifField.hotend:
        // Multi-toolhead: list every hotend's live temperature after one 🔥,
        // space-joined and positional (T0, T1, ... in order) - e.g.
        // "🔥210° 205° 25°". A single-hotend printer keeps the classic "🔥210°".
        if (s.toolheads.length > 1) {
          return kNotifHotendMarker +
              s.toolheads.map((t) => '${t.temp.round()}°').join(' ');
        }
        return '$kNotifHotendMarker${s.hotend.round()}°';
      case NotifField.bed:
        return '$kNotifBedMarker${s.bed.round()}°';
    }
  }

  /// Status emoji used as the line / summary prefix.
  String _emoji(_Poll? s) {
    if (s == null) return '⚫';
    if (_warming(s)) return '🔥';
    switch (s.state) {
      case 'printing':
        return '🖨️';
      case 'paused':
        return '⏸️';
      // A finished print reads "Ready" on the roster (see _rosterLabel), so its
      // glance emoji is the ready dot too - the card carries the ✓.
      case 'complete':
        return '🟢';
      case 'error':
        return '🔴';
      case 'shutdown':
        return '⚫';
      case 'waiting':
        return '🟡';
      case 'startup':
      case 'starting_up':
      case 'connecting':
        return '⏳';
      case 'standby':
      default:
        return '🟢';
    }
  }

  /// Print time remaining (seconds) - the shared estimate in
  /// [printRemainingSeconds], which the dashboard tile's ETA chip uses too so
  /// the two surfaces always agree.
  double? _remainingSeconds(_Poll s) => printRemainingSeconds(
        state:             s.state,
        progress:          s.progress,
        printDurationSec:  s.printDurationSec,
        filamentUsedMm:    s.filamentUsedMm,
        filamentTotalMm:   s.filamentTotalMm,
        slicerEstimateSec: s.slicerEstimateSec,
      );

  /// "1h05m" / "14m" - how much longer the print has to run.
  String _formatRemaining(double seconds) => formatRemainingDuration(seconds);

  /// Wall-clock finish time ("1:20 AM" / "13:20") via the shared
  /// [formatFinishClock], localised through the loaded UI locale.
  String? _formatFinishClock(double remainingSeconds) =>
      formatFinishClock(remainingSeconds, _l.localeName);

  // ── Print-job cards ─────────────────────────────────────────────────────────
  //
  // One card per actively-printing printer, posted on the same silent "Print
  // status" channel as the roster so it sits directly under it (never above).
  // It appears quietly when a print starts, updates its progress silently while
  // running, then collapses to a clearable "Finished <time>" card when the job
  // ends. Clearing that card - by swipe or its ✕ action - is detected on the
  // next poll and resets the print, so the dashboard badge and the roster line
  // settle to Ready together.

  /// Stable per-printer notification id for its card. High bit 0x10000000 marks
  /// it as one of ours (and keeps it clear of the foreground-service id 4711),
  /// so a stale card can be recognised and cancelled without touching the
  /// roster notification.
  int _cardId(String printerId) =>
      0x10000000 | (printerId.hashCode & 0x0FFFFFFF);

  /// Drive one printer's card from a fresh live poll. [prev] is its previous
  /// Klipper state (null on the first observation since the service started).
  Future<void> _updateCardFor(
      PrinterConfig p, _Poll s, Set<String> postedDoneThisTick) async {
    final cur = s.state;
    final phase = _cardPhase[p.id] ?? _CardPhase.none;
    final isActive = cur == 'printing' || cur == 'paused';
    final isTerminal =
        cur == 'complete' || cur == 'cancelled' || cur == 'error';

    if (isActive) {
      // Fix the card's timestamp at the print's start (first active tick) so it
      // stays put under the ever-refreshed roster - see _postActiveCard.
      final startedMs = _cardStartedAt.putIfAbsent(
          p.id, () => DateTime.now().millisecondsSinceEpoch);
      await _postActiveCard(p, s, startedMs);
      _cardPhase[p.id] = _CardPhase.active;
      await _maybeFireMilestone(p, s);
    } else if (isTerminal) {
      // Only collapse to a Done card if we were actually tracking a live print.
      // Klipper holds the terminal state until the next print, so seeing it from
      // `none` is a re-observation (launch / a reset elsewhere), not a fresh
      // finish - posting then would show a stray card.
      if (phase == _CardPhase.active) {
        final startedMs =
            _cardStartedAt[p.id] ?? DateTime.now().millisecondsSinceEpoch;
        await _postDoneCard(p, cur, startedMs, reason: s.reason);
        _cardPhase[p.id] = _CardPhase.done;
        postedDoneThisTick.add(p.id);
        // The opt-in loud "Print finished" (v0.9.79) - only for a print we
        // watched complete, never for a re-observed terminal state.
        if (cur == 'complete' && _finishedAlert) await _postFinishedAlert(p, s);
        _lastMilestone.remove(p.id);
      }
    } else {
      // standby / idle / starting up: the printer is free. Clear any card we
      // had - this is also how an in-app reset (or the next print) removes the
      // Done card: the state returns to standby and we cancel here.
      if (phase != _CardPhase.none) {
        await _alerts.cancel(_cardId(p.id));
        _cardPhase[p.id] = _CardPhase.none;
        _cardStartedAt.remove(p.id);
        _lastMilestone.remove(p.id);
        _thumbs.remove(p.id);
      }
    }
  }

  /// Post / update the live card for a running (or paused) print. Pinned
  /// (`ongoing`) so it can't be swiped away mid-print. The detail (progress %,
  /// remaining, ETA, temps) all rides in the one-line [_cardBody] so it reads in
  /// the collapsed shade without expanding - deliberately NO progress bar: in the
  /// collapsed view the bar sits in place of that body line, which is exactly
  /// what users had to expand the card to get past.
  ///
  /// Silent, on the cards' own "Print jobs" channel, with [startedMs] (the
  /// print's start) as a fixed `when`: same LOW importance as the roster so it
  /// can't outrank it, and an older timestamp so the roster - refreshed to
  /// "now" every poll - keeps sorting above it. Together that pins the card
  /// just under the roster and stops the two swapping places in the shade.
  Future<void> _postActiveCard(PrinterConfig p, _Poll s, int startedMs) async {
    final android = AndroidNotificationDetails(
      _cardsChannelId,
      _cardsChannelName,
      channelDescription: _cardsChannelDesc,
      importance: Importance.low,
      priority: Priority.low,
      silent: true,
      onlyAlertOnce: true,
      icon: 'ic_stat_moongate',
      ongoing: true,
      when: startedMs,
      showWhen: false,
    );
    await _alerts.show(_cardId(p.id), p.name, _cardBody(s),
        NotificationDetails(android: android));
  }

  /// Post the clearable summary card for a finished / cancelled / errored print.
  /// Swipeable, with a ✕ "Clear" action; either way of dismissing it is picked
  /// up by [_detectClearedDoneCards] on the next tick. Silent and on the cards'
  /// own "Print jobs" channel, keeping [startedMs] as its `when` so it stays
  /// put under the roster (see _postActiveCard).
  Future<void> _postDoneCard(
      PrinterConfig p, String state, int startedMs, {String? reason}) async {
    final clock = _nowClock();
    final String body;
    switch (state) {
      case 'cancelled':
        body = clock == null
            ? _l.printStatusCancelled
            : '${_l.printStatusCancelled} · $clock';
        break;
      case 'error':
        // Klipper's failure reason (print_stats.message) when it gave one -
        // so the summary card answers "why" like the failed-print alert does.
        body = (reason == null || reason.isEmpty)
            ? _l.printStatusError
            : '${_l.printStatusError} · $reason';
        break;
      default: // complete
        body = clock == null
            ? _l.printNotifFinished
            : '${_l.printNotifFinished} $clock';
    }
    final android = AndroidNotificationDetails(
      _cardsChannelId,
      _cardsChannelName,
      channelDescription: _cardsChannelDesc,
      importance: Importance.low,
      priority: Priority.low,
      silent: true,
      onlyAlertOnce: true,
      icon: 'ic_stat_moongate',
      ongoing: false,
      autoCancel: true,
      when: startedMs,
      showWhen: false,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction('mg_clear', _l.notifClearAction,
            cancelNotification: true),
      ],
    );
    await _alerts.show(
        _cardId(p.id), p.name, body, NotificationDetails(android: android));
  }

  /// Reset any printer whose Done card has disappeared from the shade since a
  /// prior tick (the user swiped it or tapped ✕). Best-effort: if the active
  /// notifications can't be enumerated (old Android), do nothing rather than
  /// fire a spurious reset. Skips cards posted this very tick to avoid a race
  /// with the OS reflecting a freshly-posted notification.
  Future<void> _detectClearedDoneCards(
      List<PrinterConfig> printers, Set<String> postedDoneThisTick) async {
    final waiting = printers
        .where((p) =>
            _cardPhase[p.id] == _CardPhase.done &&
            !postedDoneThisTick.contains(p.id))
        .toList();
    if (waiting.isEmpty) return;

    final Set<int> activeIds;
    try {
      final active = await _alerts.getActiveNotifications();
      activeIds = active.map((a) => a.id).whereType<int>().toSet();
    } catch (_) {
      return;
    }

    for (final p in waiting) {
      if (activeIds.contains(_cardId(p.id))) continue;
      _cardPhase[p.id] = _CardPhase.none; // clear first so we fire just once
      _cardStartedAt.remove(p.id);
      unawaited(PrintControlService(p).resetPrintState());
      _log('done card cleared (${p.name}) → SDCARD_RESET_FILE');
    }
  }

  /// The card's text for a running / paused print: the user-chosen detail
  /// segments (progress / remaining / finish-time / temps). Below 2% progress
  /// the time/progress segments are withheld (Klipper's early estimates are
  /// wild), but the card still reads "Printing started" plus live heat: the
  /// ramp ("25→210°") while warming, else the enabled temperature fields - so
  /// it never looks stalled between the start alert and the first estimate.
  String _cardBody(_Poll s) {
    final segs = _enabledSegments(s);
    if (s.state == 'paused') {
      return segs.isEmpty
          ? _l.printStatusPaused
          : '${_l.printStatusPaused} · ${segs.join(' · ')}';
    }
    // printing
    if (s.progress < 0.02) {
      final heat = _warming(s) ? _heatingSegs(s) : _tempSegments(s);
      return [_l.printNotifStarted, ...heat].join(' · ');
    }
    return segs.isEmpty ? _l.printStatusPrinting : segs.join(' · ');
  }

  /// The enabled detail segments, in the user's chosen order, skipping any that
  /// don't apply yet (e.g. remaining / ETA before the print can be estimated).
  List<String> _enabledSegments(_Poll s) {
    final segs = <String>[];
    for (final f in _fields.order) {
      if (!_fields.enabled.contains(f)) continue;
      final seg = _fieldSegment(f, s);
      if (seg != null) segs.add(seg);
    }
    return segs;
  }

  /// Heater ramp segments ("25→210°"), shown on the card before extrusion while
  /// the printer is still warming up.
  List<String> _heatingSegs(_Poll s) => [
        if (s.hotendTarget > 0) '${s.hotend.round()}→${s.hotendTarget.round()}°',
        if (s.bedTarget > 0) '${s.bed.round()}→${s.bedTarget.round()}°',
      ];

  /// Just the enabled temperature fields (hotend / bed, in the user's chosen
  /// order) - the early-print card shows these once the heaters are at target,
  /// while the time/progress segments are still withheld.
  List<String> _tempSegments(_Poll s) {
    final segs = <String>[];
    for (final f in _fields.order) {
      if (f != NotifField.hotend && f != NotifField.bed) continue;
      if (!_fields.enabled.contains(f)) continue;
      final seg = _fieldSegment(f, s);
      if (seg != null) segs.add(seg);
    }
    return segs;
  }

  /// Localised wall-clock now ("3:45 PM" / "15:45") for the finished card, or
  /// null if the locale's date symbols didn't load.
  String? _nowClock() {
    try {
      return DateFormat.jm(_l.localeName).format(DateTime.now());
    } catch (_) {
      return null;
    }
  }

  // ── Event alerts ────────────────────────────────────────────────────────────

  /// Per-printer notification id for its loud event alert. High bit 0x40000000
  /// keeps it clear of the service id (4711), the print cards (0x10000000) and
  /// the heat-soak alerts (0x20000000) - and outside onStart's stale-card sweep
  /// (`& 0x10000000`), so an alert the user hasn't seen yet survives a service
  /// restart the way the heat-soak one does.
  int _eventAlertId(String printerId) =>
      0x40000000 | (printerId.hashCode & 0x0FFFFFFF);

  /// Fire the loud one-shot alerts for [p]'s fresh live poll [s]: a state
  /// transition worth buzzing about (printEventFor) and/or a fresh
  /// MOONGATE_NOTIFY message. Mirrors the plugin's iOS push matrix (0.6.25) -
  /// same events, same wording - so both platforms hear about the same moments;
  /// resume / cancelled / completed stay silent here just like the pushes.
  Future<void> _maybeFireEventAlerts(PrinterConfig p, _Poll s) async {
    final event = printEventFor(_lastLiveState[p.id], s.state);
    _lastLiveState[p.id] = s.state;
    switch (event) {
      case PrintEvent.paused:
        await _postEventAlert(p, _l.printAlertPaused, s.filename ?? '');
      case PrintEvent.failed:
        // Klipper says WHY when it can (print_stats.message); fall back to the
        // filename, exactly like the plugin's push detail.
        final reason = s.reason ?? '';
        await _postEventAlert(
            p, _l.printAlertFailed, reason.isNotEmpty ? reason : (s.filename ?? ''));
      case PrintEvent.machineError:
        await _postEventAlert(p, _l.printAlertError, s.reason ?? '');
      case null:
        break;
    }

    // MOONGATE_NOTIFY: the plugin (0.6.26+) surfaces the last macro message in
    // /status as `last_notify` {seq, ts, text}; any seq change while we watch
    // is a fresh message (a fall = the plugin restarted and took new ones),
    // and a fresh plugin's null baselines at 0 so its first message alerts.
    // Older plugins simply never send the field.
    final seq = s.notifySeq;
    if (seq != null) {
      if (shouldAlertCustom(_lastNotifySeq[p.id], seq)) {
        final text = (s.notifyText ?? '').trim();
        if (text.isNotEmpty) await _postEventAlert(p, text, '');
      }
      _lastNotifySeq[p.id] = seq;
    }
  }

  /// Post one loud event alert: the printer's name as the title and
  /// `base: detail` (or just `base`) as the body - the same shape send-push
  /// builds for the iOS banner, so one incident reads identically on both.
  Future<void> _postEventAlert(
      PrinterConfig p, String base, String detail) async {
    const android = AndroidNotificationDetails(
      _eventChannelId,
      _eventChannelName,
      channelDescription: _eventChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_moongate',
      autoCancel: true,
    );
    await _alerts.show(
      _eventAlertId(p.id),
      p.name,
      detail.isEmpty ? base : '$base: $detail',
      const NotificationDetails(android: android),
    );
  }

  // ── Finished + milestone alerts (v0.9.79) ───────────────────────────────────
  //
  // Both are ordinary, non-ongoing notifications, so a paired watch (Wear OS /
  // Galaxy Watch) receives them - Android never bridges the pinned live card or
  // the roster. Milestones replace one another (one id per printer) and the
  // finished alert takes that same slot, so a print leaves exactly one card.

  /// Per-printer notification id for its milestone / finished alert. High bits
  /// 0x60000000 keep it clear of the service id (4711), the print cards
  /// (0x10000000), the heat-soak alerts (0x20000000) and the event alerts
  /// (0x40000000), and outside onStart's stale-card sweep (`& 0x10000000`).
  int _progressAlertId(String printerId) =>
      0x60000000 | (printerId.hashCode & 0x0FFFFFFF);

  /// Post a progress milestone when a RUNNING print has crossed into a new
  /// step (milestoneIndex / shouldAlertMilestone). The first look at a print is
  /// a baseline, so a service started mid-print never replays a stale step; a
  /// paused print holds its place.
  Future<void> _maybeFireMilestone(PrinterConfig p, _Poll s) async {
    if (_milestones == MilestoneMode.off) {
      _lastMilestone.remove(p.id);
      return;
    }
    if (s.state != 'printing') return;
    final idx = milestoneIndex(_milestones, s.progress, s.printDurationSec);
    if (idx == null) return;
    final prev = _lastMilestone[p.id];
    _lastMilestone[p.id] = idx;
    if (!shouldAlertMilestone(prev, idx)) return;

    final segs = <String>[];
    final pct  = milestonePercent(_milestones, idx);
    if (pct != null) {
      segs.add('$pct%');
    } else {
      // Hourly: how long it has been printing, then the live percent.
      segs.add('${_l.printStatusPrinting} ${_formatRemaining(s.printDurationSec)}');
      segs.add('${(s.progress * 100).round()}%');
    }
    final rem = _remainingSeconds(s);
    if (rem != null) {
      segs.add('~${_formatRemaining(rem)}');
      final clock = _formatFinishClock(rem);
      if (clock != null) segs.add('$kNotifEtaMarker$clock');
    }
    await _postProgressAlert(
      p,
      segs.join(' · '),
      channelId:   _milestoneChannelId,
      channelName: _milestoneChannelName,
      channelDesc: _milestoneChannelDesc,
      importance:  Importance.defaultImportance,
      priority:    Priority.defaultPriority,
    );
  }

  /// The opt-in loud "Print finished" - printer name as the title, then
  /// `Print finished · file · 2h 21m`, on the Printer alerts channel so it
  /// buzzes (and reaches a watch) unlike the silent finished card.
  Future<void> _postFinishedAlert(PrinterConfig p, _Poll s) async {
    final file = s.filename ?? '';
    final body = [
      _l.printAlertFinished,
      if (file.isNotEmpty) file,
      if (s.printDurationSec > 0) _formatRemaining(s.printDurationSec),
    ].join(' · ');
    await _postProgressAlert(
      p,
      body,
      channelId:   _eventChannelId,
      channelName: _eventChannelName,
      channelDesc: _eventChannelDesc,
      importance:  Importance.high,
      priority:    Priority.high,
    );
  }

  /// One milestone / finished alert, with the print's thumbnail as the large
  /// icon and expanded big picture when the file carries one.
  Future<void> _postProgressAlert(
    PrinterConfig p,
    String body, {
    required String channelId,
    required String channelName,
    required String channelDesc,
    required Importance importance,
    required Priority priority,
  }) async {
    final bytes = _thumbs[p.id]?.$2;
    final bitmap = bytes == null ? null : ByteArrayAndroidBitmap(bytes);
    final android = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: importance,
      priority: priority,
      icon: 'ic_stat_moongate',
      autoCancel: true,
      largeIcon: bitmap,
      styleInformation: bitmap == null
          ? null
          : BigPictureStyleInformation(
              bitmap,
              largeIcon: bitmap,
              hideExpandedLargeIcon: true,
              contentTitle: p.name,
              summaryText: body,
            ),
    );
    await _alerts.show(
        _progressAlertId(p.id), p.name, body, NotificationDetails(android: android));
  }

  // ── Heat-soak alerts ────────────────────────────────────────────────────────

  /// Per-printer notification id for its one-shot heat-soak / at-temperature
  /// alert. High bit 0x20000000 keeps it clear of the service id (4711), the
  /// print cards (0x10000000) and the event alerts (0x40000000) - and outside
  /// onStart's stale-card sweep (`& 0x10000000`), so an unseen alert survives
  /// a service restart.
  int _heatsoakId(String printerId) =>
      0x20000000 | (printerId.hashCode & 0x0FFFFFFF);

  /// Judge one LIVE poll against the printer's armed heat-soak alert
  /// (evaluateHeatSoak): once every temperature the sheet set is reached,
  /// either fire (soak time 0) or start the soak clock - persisting the moment
  /// so a service restart keeps counting; fire when the clock runs out; drop
  /// the arm when it went stale or the heaters were switched off. Fired and
  /// dropped arms are cleared from the store so they never repeat.
  Future<void> _maybeFireHeatSoak(PrinterConfig p, _Poll s) async {
    final arm = _heatArms[p.id];
    if (arm == null) return;
    final live  = _liveReadings(s);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    switch (evaluateHeatSoak(arm: arm, live: live, nowMs: nowMs)) {
      case HeatSoakVerdict.wait:
        return;
      case HeatSoakVerdict.reached:
        final soaking = arm.copyWith(reachedAtMs: nowMs);
        await HeatsoakTimers.arm(p.id, soaking);
        _heatArms = {..._heatArms, p.id: soaking};
        return;
      case HeatSoakVerdict.fire:
        await _postHeatsoakAlert(p, arm, live);
      case HeatSoakVerdict.cancel:
        break;
    }
    await HeatsoakTimers.cancel(p.id);
    _heatArms = {..._heatArms}..remove(p.id);
  }

  /// The poll's readings by role: T0 is the payload's own extruder, T1+ come
  /// from the multi-toolhead supplement (fetched while printing, or on demand
  /// for an arm that names one), the bed is heater_bed, the chamber whichever
  /// *chamber* sensor the plugin folded in. A chamber reading of 0 means the
  /// payload carried none - the role stays absent so an arm waiting on it
  /// keeps waiting rather than misjudging.
  Map<String, HeaterReading> _liveReadings(_Poll s) => {
        hotendRole(0): HeaterReading(s.hotend, s.hotendTarget),
        for (final t in s.toolheads)
          if (t.index > 0) hotendRole(t.index): HeaterReading(t.temp, t.target),
        bedRole: HeaterReading(s.bed, s.bedTarget),
        if (s.chamberTemp > 0)
          chamberRole: HeaterReading(s.chamberTemp, s.chamberTarget),
      };

  /// Post the one-shot alert: "At temperature" when the soak time was 0, else
  /// "Heat-soak complete" - the body naming what was reached ("Bed 100° ·
  /// Chamber 45°") and, for a soak, how long it held.
  Future<void> _postHeatsoakAlert(
      PrinterConfig p, HeatSoakArm arm, Map<String, HeaterReading> live) async {
    const android = AndroidNotificationDetails(
      _heatsoakChannelId,
      _heatsoakChannelName,
      channelDescription: _heatsoakChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_stat_moongate',
      autoCancel: true,
    );
    final summary = heatSoakSummary(
      arm,
      live,
      hotendLabel:  _l.preheatHotend,
      bedLabel:     _l.preheatBed,
      chamberLabel: _l.preheatChamber,
    );
    final soaked = arm.soakMinutes > 0;
    await _alerts.show(
      _heatsoakId(p.id),
      soaked ? _l.heatsoakDoneTitle : _l.atTempTitle,
      soaked
          ? _l.heatsoakDoneSummary(p.name, summary, arm.soakMinutes)
          : _l.atTempBody(p.name, summary),
      const NotificationDetails(android: android),
    );
  }

  /// Drop heat-soak arms for printers no longer present. A printer that is
  /// merely offline keeps its arm until it goes stale - it may come back
  /// within the window.
  Future<void> _pruneHeatArms(List<PrinterConfig> printers) async {
    if (_heatArms.isEmpty) return;
    final known = {for (final p in printers) p.id};
    for (final id in _heatArms.keys) {
      if (!known.contains(id)) await HeatsoakTimers.cancel(id);
    }
  }

  /// The chamber object in a /status payload: a temperature_sensor /
  /// heater_generic / temperature_fan / temperature_combined whose name
  /// contains "chamber" - an exact "chamber" wins over partial matches, the
  /// same preference the dashboard's own discovery applies. Null when none.
  static Map<String, dynamic>? _pickChamber(Map<String, dynamic> status,
      {String? chosen}) {
    // v0.9.77: the user's own pick wins when the payload carries it (a 0.6.30
    // plugin folds it in; an older one may still carry it by coincidence).
    if (chosen != null) {
      final v = status[chosen];
      if (v is Map<String, dynamic>) return v;
    }
    const prefixes = [
      'temperature_sensor ',
      'heater_generic ',
      'temperature_fan ',
      'temperature_combined ',
    ];
    Map<String, dynamic>? partial;
    for (final e in status.entries) {
      final prefix =
          prefixes.firstWhere((p) => e.key.startsWith(p), orElse: () => '');
      if (prefix.isEmpty) continue;
      final name = e.key.substring(prefix.length).toLowerCase();
      if (!name.contains('chamber')) continue;
      final v = e.value;
      if (v is! Map<String, dynamic>) continue;
      if (name == 'chamber') return v;
      partial ??= v;
    }
    return partial;
  }
}

/// Lifecycle of a printer's "Print jobs" card.
enum _CardPhase { none, active, done }

/// One printer's current-file metadata (from Moonraker): the gcode body byte
/// offsets for Mainsail-style file-relative progress, plus the slicer's
/// estimated_time / filament_total for the Mainsail-style remaining-time blend
/// ([printRemainingSeconds]).
class _MetaOffsets {
  final String  filename;
  final int?    startByte;
  final int?    endByte;
  final double? estimatedTimeSec;
  final double? filamentTotalMm;
  const _MetaOffsets(this.filename, this.startByte, this.endByte,
      this.estimatedTimeSec, this.filamentTotalMm);
}

/// A single printer's parsed status - just what the notification needs.
class _Poll {
  final String state;
  final double progress;        // 0..1
  final double printDurationSec;

  /// The printing file (print_stats.filename) - the event alerts' fallback
  /// detail (a paused / failed print names its file, like the iOS push).
  final String? filename;

  /// Why, when the state is bad: print_stats.message for a failed print
  /// ("Move out of range ..."), or Klipper's shutdown reason (webhooks /
  /// printer-info state_message, first line) when [state] is 'shutdown'.
  final String? reason;

  /// Last MOONGATE_NOTIFY message, from /status `last_notify` (plugin
  /// 0.6.26+): a monotonic per-plugin-process sequence number plus the
  /// sanitised text. Null on older plugins.
  final int?    notifySeq;
  final String? notifyText;

  /// Extra inputs for the Mainsail-style remaining-time blend - filament used
  /// (print_stats) against the file's filament_total, and the slicer's own
  /// estimated_time (both file metadata). Null when unknown; the estimate
  /// falls back to elapsed ÷ progress alone.
  final double? filamentUsedMm;
  final double? filamentTotalMm;
  final double? slicerEstimateSec;

  final double hotend;
  final double hotendTarget;
  final double bed;
  final double bedTarget;

  /// The chamber sensor's reading (0 when the payload carried none) and its
  /// target (0 for a passive sensor; a heater_generic chamber reports one).
  final double chamberTemp;
  final double chamberTarget;

  /// Live per-toolhead temperatures for a multi-hotend printer (IDEX / tool
  /// changer), sorted by tool number - populated only while printing / paused,
  /// and only when the printer reports extra hotends. Empty on an ordinary
  /// single-hotend machine, where the notification keeps its classic single 🔥
  /// chip.
  final List<ToolheadTemp> toolheads;

  /// `print_stats.info.current_layer` / `total_layer` when the slicer reports
  /// them (SET_PRINT_STATS_INFO). Null otherwise. The widget's layer line.
  final int? currentLayer;
  final int? totalLayer;

  /// True when this came from a real /status read (a genuine Klipper state).
  /// False for the synthesized "reachable but /status didn't answer" Idle
  /// placeholder - those must never drive a state-change alert (see _tick).
  final bool live;
  const _Poll({
    required this.state,
    required this.progress,
    required this.printDurationSec,
    this.filename,
    this.reason,
    this.notifySeq,
    this.notifyText,
    this.filamentUsedMm,
    this.filamentTotalMm,
    this.slicerEstimateSec,
    required this.hotend,
    required this.hotendTarget,
    required this.bed,
    required this.bedTarget,
    this.chamberTemp = 0,
    this.chamberTarget = 0,
    this.toolheads = const [],
    this.currentLayer,
    this.totalLayer,
    this.live = true,
  });

  // A heater is actively ramping when it has a real target set and the current
  // reading is still meaningfully below it. Drives the "Heating" line during
  // pre-print soak / the start of a print before extrusion - when print_stats
  // is still standby (or printing at 0%) and nothing about the heaters would
  // otherwise show. `_heatTargetFloor` ignores low "keep-warm" trickle targets.
  static const double _heatTargetFloor = 35;
  static const double _heatMargin      = 3;
  bool _ramping(double cur, double tgt) =>
      tgt > _heatTargetFloor && (tgt - cur) > _heatMargin;
  bool get isHeating => _ramping(hotend, hotendTarget) || _ramping(bed, bedTarget);
}
