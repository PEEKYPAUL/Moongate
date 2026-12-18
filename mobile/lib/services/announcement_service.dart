import 'dart:convert';
import 'dart:io' show Platform;

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v0.9.89: announcements. Paul edits one public file in the repo
/// (`docs/announcements.json`); the app reads it when the dashboard opens and
/// shows the newest message this phone has not shown yet, once, as a dialog
/// (features/dashboard/announcement_dialog.dart).
///
/// No account, no identifier and no printer detail goes with the request: it
/// is a plain download of a public file from the host the GitHub build
/// already uses for its update check. Every build and every mode asks
/// (Paul's pick, 18/12/2026), which is why the privacy policy names it.
///
/// The file, newest message first:
///
///     {"messages": [{
///       "id": "2026-12-0xui",              // unique; shown once per phone
///       "title": "...", "body": "...",     // plain text
///       "level": "info" | "important",     // optional, label colour only
///       "button": {"label": "...", "url": "https://..."},   // optional
///       "from": "2026-12-18", "until": "2027-01-15",        // optional, inclusive
///       "platforms": ["android", "ios"],   // optional
///       "below_version": "0.9.88",         // optional: only older apps
///       "test": true,                      // optional: tester phones only
///       "translations": {"de": {"title": "...", "body": "...",
///                               "button_label": "..."}}     // optional
///     }]}
///
/// A message marked `"test": true` shows only on a phone with tester mode on
/// (seven taps on the version line at the foot of the dashboard menu), so a
/// message can be tried on a real phone before it is posted to everyone.
///
/// A message that is malformed is skipped; a file that is malformed, missing
/// or unreachable shows nothing. The rules are pure functions, unit-tested in
/// test/announcement_test.dart.
class Announcement {
  final String  id;
  final bool    important;
  final String  title;
  final String  body;
  final String? buttonLabel;
  final String? buttonUrl;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.important = false,
    this.buttonLabel,
    this.buttonUrl,
  });
}

/// `major.minor.patch` from "0.9.88", "v0.9.88" or "0.9.88+161"; null when it
/// does not start with a version.
List<int>? parseAppVersion(String? v) {
  if (v == null) return null;
  final m = RegExp(r'^\s*v?(\d+)\.(\d+)(?:\.(\d+))?').firstMatch(v);
  if (m == null) return null;
  return [
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3) ?? '0'),
  ];
}

bool _versionBelow(List<int> a, List<int> b) {
  for (var i = 0; i < 3; i++) {
    if (a[i] < b[i]) return true;
    if (a[i] > b[i]) return false;
  }
  return false;
}

/// A `YYYY-MM-DD` day as a comparable number (20261218), null for anything
/// else. Days are compared as the phone's own calendar days.
int? _dayNumber(Object? raw) {
  if (raw is! String) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(raw.trim());
  if (m == null) return null;
  return int.parse(m.group(1)!) * 10000 +
      int.parse(m.group(2)!) * 100 +
      int.parse(m.group(3)!);
}

String? _text(Object? raw, int maxLength) {
  if (raw is! String) return null;
  final t = raw.trim();
  if (t.isEmpty) return null;
  return t.length <= maxLength ? t : t.substring(0, maxLength);
}

/// Only a plain https address may sit behind the dialog's button.
String? _httpsUrl(Object? raw) {
  final t = _text(raw, 500);
  if (t == null) return null;
  final u = Uri.tryParse(t);
  if (u == null || u.scheme != 'https' || u.host.isEmpty) return null;
  return t;
}

/// The message to show from the file's text, or null when there is none for
/// this phone: the FIRST entry (the file is newest first) that is well
/// formed, not in [seen], inside its dates on [today], meant for [platform]
/// ('android' / 'ios') and, with `below_version`, for an app older than
/// that. A `"test": true` entry needs [tester]; anything else in `test`
/// than false hides the entry from everyone else, so a typo never turns a
/// test into a broadcast. [languageCode] picks a translation when the entry
/// carries one; each missing translated field falls back to the English one.
Announcement? pickAnnouncement(
  String fileText, {
  required String      platform,
  required String      appVersion,
  required DateTime    today,
  required Set<String> seen,
  bool   tester       = false,
  String languageCode = 'en',
}) {
  final Object? root;
  try {
    root = jsonDecode(fileText);
  } catch (_) {
    return null;
  }
  if (root is! Map) return null;
  final list = root['messages'];
  if (list is! List) return null;

  final installed = parseAppVersion(appVersion);
  final day = today.year * 10000 + today.month * 100 + today.day;

  for (final e in list) {
    if (e is! Map) continue;
    final id    = _text(e['id'], 80);
    var   title = _text(e['title'], 120);
    var   body  = _text(e['body'], 1200);
    if (id == null || title == null || body == null) continue;
    if (seen.contains(id)) continue;
    if (e.containsKey('test') && e['test'] != false && !tester) continue;

    // A date that is present but unreadable hides the message: a typo must
    // never turn a scheduled message into a permanent one.
    if (e.containsKey('from')) {
      final from = _dayNumber(e['from']);
      if (from == null || day < from) continue;
    }
    if (e.containsKey('until')) {
      final until = _dayNumber(e['until']);
      if (until == null || day > until) continue;
    }

    final platforms = e['platforms'];
    if (platforms != null) {
      if (platforms is! List) continue;
      final wanted = platforms
          .whereType<String>()
          .map((p) => p.trim().toLowerCase())
          .toSet();
      if (!wanted.contains(platform)) continue;
    }

    if (e.containsKey('below_version')) {
      final below = parseAppVersion(
          e['below_version'] is String ? e['below_version'] as String : null);
      if (below == null || installed == null) continue;
      if (!_versionBelow(installed, below)) continue;
    }

    final button = e['button'];
    var buttonLabel = button is Map ? _text(button['label'], 40) : null;
    final buttonUrl = button is Map ? _httpsUrl(button['url']) : null;

    final translations = e['translations'];
    final tr = translations is Map ? translations[languageCode] : null;
    if (tr is Map) {
      title = _text(tr['title'], 120) ?? title;
      body  = _text(tr['body'], 1200) ?? body;
      if (buttonLabel != null) {
        buttonLabel = _text(tr['button_label'], 40) ?? buttonLabel;
      }
    }

    final level = e['level'];
    final hasButton = buttonLabel != null && buttonUrl != null;
    return Announcement(
      id:          id,
      title:       title,
      body:        body,
      important:   level is String && level.trim().toLowerCase() == 'important',
      buttonLabel: hasButton ? buttonLabel : null,
      buttonUrl:   hasButton ? buttonUrl : null,
    );
  }
  return null;
}

/// [seen] with [id] added, oldest dropped past [cap]: the list only has to
/// outlive the messages still in the file.
List<String> seenWith(List<String> seen, String id, {int cap = 60}) {
  final out = [...seen.where((s) => s != id), id];
  return out.length <= cap ? out : out.sublist(out.length - cap);
}

class AnnouncementService {
  static const _url =
      'https://raw.githubusercontent.com/PEEKYPAUL/moongate/master/docs/announcements.json';
  static const _seenKey = 'announcements_seen';
  static const _testerKey = 'announcement_tester';

  /// Whether this phone also shows messages marked `"test": true`.
  static Future<bool> isTester() async =>
      (await SharedPreferences.getInstance()).getBool(_testerKey) ?? false;

  static Future<void> setTester(bool on) async =>
      (await SharedPreferences.getInstance()).setBool(_testerKey, on);

  /// The message to show now, or null (none, offline, bad file, timeout).
  static Future<Announcement?> next({required String languageCode}) async {
    try {
      final uri =
          Uri.parse('$_url?cb=${DateTime.now().millisecondsSinceEpoch}');
      final resp = await http.get(
        uri,
        headers: const {'Cache-Control': 'no-cache', 'Pragma': 'no-cache'},
      ).timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return null;
      final prefs = await SharedPreferences.getInstance();
      return pickAnnouncement(
        utf8.decode(resp.bodyBytes),
        platform:     Platform.isIOS ? 'ios' : 'android',
        appVersion:   (await PackageInfo.fromPlatform()).version,
        today:        DateTime.now(),
        seen:         (prefs.getStringList(_seenKey) ?? const <String>[]).toSet(),
        tester:       prefs.getBool(_testerKey) ?? false,
        languageCode: languageCode,
      );
    } catch (_) {
      return null;
    }
  }

  /// Remember [id] so the message never shows on this phone again.
  static Future<void> markSeen(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _seenKey, seenWith(prefs.getStringList(_seenKey) ?? const [], id));
  }
}
