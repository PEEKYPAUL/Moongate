/// The Moongate Pi-plugin version this app release shipped alongside.
///
/// Drives the dashboard's plugin-update badge: a tile whose /status reports an
/// older `plugin_version` than this shows the nudge. Bump it in the SAME PR as
/// any `klipper-plugin/moongate_standalone.py` MOONGATE_PLUGIN_VERSION bump -
/// the two travel together in a release, so the app always knows the newest
/// plugin that existed at its own release time. An app can only ever be
/// behind reality here (never ahead), so the badge can be late but never
/// false.
///
/// 0.6.26 (v0.9.66) is the MOONGATE_NOTIFY-on-Android plugin (#309): the
/// Android alert service reads `last_notify` from /status, so only printers
/// that actually take the update deliver those alerts, and this badge is
/// how the fleet hears about it. (0.6.25 caught up the 0.6.23-0.6.25 run of
/// plugin-only releases: tunnel watchdog + MOONGATE_STATUS, the
/// honestly-earned self-update capability, the notification events.)
///
/// 0.6.27 (v0.9.68) runs the temperature watches on the printer - the
/// Start-print dialog's preheat-and-soak-then-start and "ready to remove"
/// alerts and the MOONGATE_TEMP_NOTIFY macro - so those rows only appear for
/// a printer that has taken it (models/temp_watch.dart, kTempWatchMinPlugin).
///
/// 0.6.28 runs the post-update chores inside the plugin at every Moonraker
/// start, because Moonraker never runs update.sh: the .git/info/exclude
/// line that keeps the Software Update panel quiet, the moonraker.asvc
/// entry the tunnel watchdog needs, and a fresh copy of the pairing page.
/// Nothing in the app keys off it; the badge simply carries the fleet there.
///
/// 0.6.29 (v0.9.76) folds the filament unit into /status: Happy Hare's `mmu`
/// gates or AFC's lanes become a `filaments` list (tool, colour, material,
/// name, loaded), which the G-code viewer's Colour view shows as its
/// Sliced / Loaded switch (models/printer_config.dart, LoadedFilament). A
/// printer on an older plugin simply has no switch.
///
/// 0.6.30 (v0.9.77) takes the chamber sensor the user picked by holding the
/// chamber chip (`/status?chamber=<object>`, PrinterConfig.chamberSensor) and
/// folds that one in, so the tile, the tunnel path and the temperature alerts
/// read the same sensor; its default pick now matches the app's rule (the
/// object named exactly "chamber" first). An older plugin ignores the
/// parameter: the tile still shows the chosen sensor through the app's own
/// supplementary query, only the alerts keep the plugin's default.
///
/// 0.6.31 (v0.9.78) folds Moonraker's print queue into /status (`job_queue`:
/// state, the first jobs, the [job_queue] automatic_transition flag), which
/// feeds the tile's and the single-printer card's "Up next" line
/// (PrinterStatus.queue). The queue sheet itself talks to Moonraker's
/// job_queue endpoints directly, so it works on any plugin.
///
/// 0.6.32 (v0.9.84) lists the web interfaces the Pi serves in /status
/// (`frontends`: Mainsail on 80, Fluidd on 81 and the like) and routes a
/// tunnel session to the one the app's `mg_ui` cookie names, which is what
/// the printer page's Mainsail / Fluidd switch runs on
/// (services/frontend_choice.dart). An older plugin lists nothing, so the
/// page shows no switch.
///
/// 0.6.33 was a plugin-only release: the Pi signs the request that opens a
/// pairing, the access token is kept out of Moonraker's log and off the URLs
/// the auth proxy forwards, and the load line names the plugin version.
///
/// 0.6.34 (v0.9.87) lets `/server/moongate/status` answer POST, so the app
/// can send its access token in the request body instead of the URL
/// (services/plugin_request.dart, kStatusPostMinPlugin). An older plugin
/// answers that POST with 405 and is then asked the old way.
///
/// 0.6.35 (v0.9.88) lists 0xUI (a Mainsail redesign) as its own interface in
/// `frontends`; before it the probe filed a 0xUI page under Mainsail.
const String kCurrentPluginVersion = '0.6.35';

/// True when [reported] is an older plugin version than
/// [kCurrentPluginVersion]. A null/empty [reported] is a pre-v0.6.4 plugin
/// (those don't report a version at all), which is definitively outdated.
/// Unparseable strings compare as current so a custom build is never nagged.
bool pluginVersionIsOutdated(String? reported) {
  if (reported == null || reported.trim().isEmpty) return true;
  final cur = _parse(kCurrentPluginVersion);
  final rep = _parse(reported);
  if (cur == null || rep == null) return false;
  for (var i = 0; i < 3; i++) {
    if (rep[i] < cur[i]) return true;
    if (rep[i] > cur[i]) return false;
  }
  return false;
}

/// True when [reported] parses and is at least [minimum] - the capability
/// gates that arrived WITH a plugin version key off this (e.g. only 0.6.24+
/// earns `plugin_can_self_update` from a real update-manager answer, so a
/// false there means a genuinely manual install, not just an old plugin).
/// Null/empty/unparseable never satisfies a minimum: an unknown version
/// must not be attributed capabilities.
bool pluginVersionAtLeast(String? reported, String minimum) {
  if (reported == null || reported.trim().isEmpty) return false;
  final rep = _parse(reported);
  final min = _parse(minimum);
  if (rep == null || min == null) return false;
  for (var i = 0; i < 3; i++) {
    if (rep[i] > min[i]) return true;
    if (rep[i] < min[i]) return false;
  }
  return true;
}

List<int>? _parse(String v) {
  final m = RegExp(r'^\s*v?(\d+)\.(\d+)(?:\.(\d+))?').firstMatch(v);
  if (m == null) return null;
  return [
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3) ?? '0'),
  ];
}
