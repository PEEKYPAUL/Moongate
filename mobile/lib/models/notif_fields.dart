// The configurable segments of the persistent print-status notification's
// "printing" / "paused" lines, plus the (de)serialisation shared between the
// settings UI (NotificationFieldsNotifier) and the background notification
// isolate (PrintNotificationService). The printer name + status emoji are fixed
// and NOT part of this list.

/// One toggleable + reorderable piece of the notification line.
enum NotifField { progress, remaining, eta, hotend, bed }

/// SharedPreferences keys. Stored as two comma-joined strings (not StringLists)
/// so the values also ride the scalar-only settings backup (SettingsBackup) and
/// parse trivially in the background isolate.
const String kNotifFieldsOrderKey = 'notif_fields_order';
const String kNotifFieldsEnabledKey = 'notif_fields_enabled';

/// When true, the persistent status notification lists ONLY online printers -
/// offline / shut-down machines are filtered out of the roster. The foreground
/// service keeps running regardless; this is purely a display filter. Read by
/// both the settings switch (notifOnlineOnlyProvider) and the background isolate
/// (PrintNotificationService). Rides the settings backup.
const String kNotifOnlineOnlyKey = 'notif_online_only';

/// "Show only active prints" (v0.9.86): the persistent status notification
/// drops the printers whose row would read Ready or Idle, so only printers
/// that are doing something stay listed and a finished print leaves the bar
/// the moment it completes. Display-only - the foreground service keeps
/// polling every printer. Read by the switch (notifActiveOnlyProvider) and the
/// background isolate. Offline rows belong to the online-only filter above, so
/// the two switches combine. Rides the settings backup.
const String kNotifActiveOnlyKey = 'notif_active_only';

/// True when the roster row for Klipper state [state] is hidden by the "Show
/// only active prints" filter: the states whose row reads Ready or Idle
/// (standby, a finished or cancelled print, waiting, anything unknown). A
/// warming printer ([heating]) reads "Heating" and stays, as do printing,
/// paused, error and the starting-up states. A null state is an unreachable
/// printer: its row reads Offline and is the online-only filter's business, so
/// it is never hidden here.
bool hidesWhenActiveOnly(String? state, {bool heating = false}) {
  if (state == null || heating) return false;
  switch (state) {
    case 'printing':
    case 'paused':
    case 'error':
    case 'shutdown':
    case 'startup':
    case 'starting_up':
    case 'connecting':
      return false;
    default:
      return true;
  }
}

/// The dashboard's "Auto-arrange by status" toggle key. ON (default) re-sorts
/// by live status so active prints float to the top; OFF freezes the user's
/// manual drag-to-reorder order. Read by both the dashboard (autoArrangeProvider)
/// and the background isolate, so the persistent notification roster mirrors the
/// dashboard's order in either mode. Rides the settings backup.
const String kAutoArrangeByStatusKey = 'auto_arrange_by_status';

/// The Local-only mode key (the dashboard's quick cloud toggle). While true,
/// the app never uses the Cloudflare tunnel as a transport - the status
/// poller, the printer page, the cameras and the background notification
/// isolate all go LAN-only, and a printer with no reachable LAN address reads
/// offline. Read by the toggle (localOnlyProvider), PrinterStatusService, the
/// printer WebView screen and the background isolate. Deliberately NOT in the
/// settings backup - a restore should never silently cut remote access.
const String kLocalOnlyKey = 'local_only_mode';

/// Opt-in loud "Print finished" alert (v0.9.79). When true, a completed print
/// also posts a buzzing alert on the Printer alerts channel - the one a paired
/// watch receives - on top of the silent finished card. Off by default. Read by
/// the switch (notifFinishedAlertProvider) and the background isolate. Rides
/// the settings backup.
const String kNotifFinishedAlertKey = 'notif_finished_alert';

/// Progress-milestone alerts (v0.9.79): a short, NON-ongoing alert as a print
/// passes each step, so it bridges to a watch (Android never bridges the pinned
/// live card). Stored as a [MilestoneMode] name; unset = off. Rides the backup.
const String kNotifMilestonesKey = 'notif_milestones';

/// How often a running print posts a progress-milestone alert.
enum MilestoneMode {
  off,
  every25,
  every10,
  hourly;

  /// The stored name, or [off] for anything unknown / unset.
  static MilestoneMode fromPref(String? raw) {
    for (final m in values) {
      if (m.name == raw) return m;
    }
    return off;
  }
}

/// Inline markers prefixing the finish-time / temperature segments so each stays
/// self-describing even when the user reorders them. Shared by the live
/// notification renderer and the settings-screen preview so the two never drift.
const String kNotifEtaMarker = '🏁';
const String kNotifHotendMarker = '🔥';
const String kNotifBedMarker = '🟧';

/// The shown fields + their order. Immutable; a fresh instance is produced on
/// every edit so Riverpod notices the change.
class NotifFieldsConfig {
  /// Every field exactly once, in display (left-to-right) order.
  final List<NotifField> order;

  /// The subset currently shown.
  final Set<NotifField> enabled;

  const NotifFieldsConfig(this.order, this.enabled);

  /// Default order - everything on, in the historic reading order.
  static const List<NotifField> defaultOrder = [
    NotifField.progress,
    NotifField.remaining,
    NotifField.eta,
    NotifField.hotend,
    NotifField.bed,
  ];

  /// All fields, all enabled.
  factory NotifFieldsConfig.defaults() =>
      NotifFieldsConfig(List.of(defaultOrder), defaultOrder.toSet());

  static NotifField? _byName(String name) {
    for (final f in NotifField.values) {
      if (f.name == name) return f;
    }
    return null;
  }

  /// Rebuild from the two raw pref strings (either may be null / unset).
  ///
  /// The order is forward-compatible: any field missing from a saved (or older)
  /// order string is appended in [defaultOrder] position, so every field always
  /// appears exactly once. A null `enabledRaw` means "never customised" → all
  /// on; a present value (even empty) is taken verbatim.
  factory NotifFieldsConfig.fromPrefs(String? orderRaw, String? enabledRaw) {
    final order = <NotifField>[];
    if (orderRaw != null) {
      for (final n in orderRaw.split(',')) {
        final f = _byName(n.trim());
        if (f != null && !order.contains(f)) order.add(f);
      }
    }
    for (final f in defaultOrder) {
      if (!order.contains(f)) order.add(f);
    }

    final Set<NotifField> enabled;
    if (enabledRaw == null) {
      enabled = order.toSet();
    } else {
      final e = <NotifField>{};
      for (final n in enabledRaw.split(',')) {
        final f = _byName(n.trim());
        if (f != null) e.add(f);
      }
      enabled = e;
    }
    return NotifFieldsConfig(order, enabled);
  }

  /// Comma-joined order, for SharedPreferences / backup.
  String get orderPref => order.map((f) => f.name).join(',');

  /// Comma-joined enabled subset (in display order), for SharedPreferences /
  /// backup.
  String get enabledPref =>
      order.where(enabled.contains).map((f) => f.name).join(',');
}

/// A representative rendering of [f] for the settings-screen live preview - the
/// real values come from the printer at notification time.
String notifFieldExample(NotifField f) => switch (f) {
      NotifField.progress => '56%',
      NotifField.remaining => '~14m',
      NotifField.eta => '${kNotifEtaMarker}1:20',
      NotifField.hotend => '${kNotifHotendMarker}210°',
      NotifField.bed => '${kNotifBedMarker}60°',
    };
