import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:http/http.dart' as http;

import '../config/plugin_version.dart';

/// How the app calls the plugin's OWN endpoints (`/server/moongate/...`).
///
/// Since v0.9.87 the access token goes in the JSON body, never in the URL. A
/// URL ends up in places a body does not: the printer's web-server log on the
/// LAN, and Moonraker's log whenever a request fails. Moonraker merges a JSON
/// body into the request arguments, so the plugin reads `mg_token` exactly
/// where it always did - that half works on every plugin version.
///
/// Through the tunnel the auth proxy has to see the token too, and it does not
/// read bodies: there the same token also rides in an `Authorization: Bearer`
/// header, which the proxy checks and strips. On the LAN that header must NOT
/// be sent - Moonraker would take it for one of its own JWTs and answer 401.
///
/// The one endpoint that needs a newer plugin is `/status`: it was GET-only
/// until plugin 0.6.34, and a GET carries no body. [fetchPluginStatus] POSTs
/// it and falls back to the old GET-with-query form for a plugin that answers
/// 405, remembering that per printer for the rest of the session.

/// First plugin whose `/server/moongate/status` answers POST.
const String kStatusPostMinPlugin = '0.6.34';

const String _kStatusPath    = '/server/moongate/status';
const String _kControlPath   = '/server/moongate/control';
const String _kTempWatchPath = '/server/moongate/temp-watch';

/// One request to a plugin endpoint, ready to send.
class PluginRequest {
  final String              method; // 'POST' or 'DELETE'
  final Uri                 uri;
  final Map<String, String> headers;
  final String              body;

  const PluginRequest({
    required this.method,
    required this.uri,
    required this.headers,
    required this.body,
  });

  Future<http.Response> send() => method == 'DELETE'
      ? http.delete(uri, headers: headers, body: body)
      : http.post(uri, headers: headers, body: body);
}

/// Build a request to [path] on the printer at [base].
///
/// [token] goes in the body as `mg_token` (left out when empty: a cloudless
/// LAN-only printer has no tokens) next to [body]'s own fields, and in a
/// Bearer header only when the request goes through the tunnel. [query] is
/// for values that are not secret; the token never goes there.
PluginRequest pluginRequest({
  required String base,
  required String path,
  required String token,
  required bool   isLan,
  String               method = 'POST',
  Map<String, String>  query  = const {},
  Map<String, dynamic> body   = const {},
}) {
  final qs = query.entries
      .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
      .join('&');
  return PluginRequest(
    method:  method,
    uri:     Uri.parse(qs.isEmpty ? '$base$path' : '$base$path?$qs'),
    headers: {
      'Content-Type': 'application/json',
      if (!isLan && token.isNotEmpty) 'Authorization': 'Bearer $token',
    },
    body:    jsonEncode({
      ...body,
      if (token.isNotEmpty) 'mg_token': token,
    }),
  );
}

/// `POST /server/moongate/control` - pause, resume, cancel and friends.
PluginRequest controlRequest({
  required String base,
  required String token,
  required bool   isLan,
  required String action,
}) =>
    pluginRequest(
      base:  base,
      path:  _kControlPath,
      token: token,
      isLan: isLan,
      body:  {'action': action},
    );

/// `POST /server/moongate/temp-watch` - arm (or replace) a temperature watch.
PluginRequest tempWatchArmRequest({
  required String               base,
  required String               token,
  required bool                 isLan,
  required Map<String, dynamic> payload,
}) =>
    pluginRequest(
      base:  base,
      path:  _kTempWatchPath,
      token: token,
      isLan: isLan,
      body:  payload,
    );

/// `DELETE /server/moongate/temp-watch?id=...` - cancel one watch.
PluginRequest tempWatchCancelRequest({
  required String base,
  required String token,
  required bool   isLan,
  required String id,
}) =>
    pluginRequest(
      method: 'DELETE',
      base:   base,
      path:   _kTempWatchPath,
      token:  token,
      isLan:  isLan,
      query:  {'id': id},
    );

/// The pre-0.6.34 status call: GET, token in the query string. Only used for
/// a printer whose plugin has answered 405 to the POST form.
Uri legacyStatusUri({
  required String base,
  required String token,
  required String chamber,
}) =>
    Uri.parse('$base$_kStatusPath'
        '?mg_token=${Uri.encodeComponent(token)}'
        '&chamber=${Uri.encodeComponent(chamber)}');

/// A camera frame request as it should go on the wire.
class FrameRequest {
  final Uri                 uri;
  final Map<String, String> headers;

  const FrameRequest(this.uri, this.headers);
}

/// Take the token of a tunnel camera URL out of the address.
///
/// The status service hands the camera widgets one ready-made URL, and for a
/// tunnelled printer that URL names its token (`mg_token=`). Here the token
/// is moved into a Bearer header, which the auth proxy accepts just the same,
/// and the rest of the URL is left exactly as written. A URL without the
/// parameter - every LAN address, every camera reached directly - comes back
/// untouched and with no header at all.
FrameRequest frameRequestFor(String url) {
  final q = url.indexOf('?');
  if (q < 0) return FrameRequest(Uri.parse(url), const {});

  String? token;
  final kept = <String>[];
  for (final part in url.substring(q + 1).split('&')) {
    final eq  = part.indexOf('=');
    final key = eq < 0 ? part : part.substring(0, eq);
    if (key == 'mg_token') {
      token = eq < 0 ? '' : Uri.decodeQueryComponent(part.substring(eq + 1));
    } else {
      kept.add(part);
    }
  }
  if (token == null) return FrameRequest(Uri.parse(url), const {});

  final base = url.substring(0, q);
  return FrameRequest(
    Uri.parse(kept.isEmpty ? base : '$base?${kept.join('&')}'),
    token.isEmpty ? const {} : {'Authorization': 'Bearer $token'},
  );
}

/// Which printers have to be asked for their status the old way.
///
/// A plugin older than [kStatusPostMinPlugin] answers the POST with 405. That
/// is remembered here, per printer, for the life of the process (the UI and
/// the notification service each keep their own copy), so an old plugin
/// costs one extra request per session rather than one per poll. A status
/// answer names its plugin version, so a plugin updated mid-session is moved
/// back to POST by [noteVersion].
class PluginStatusTransport {
  PluginStatusTransport._();

  static final Set<String> _getOnly = <String>{};

  static bool usesPost(String printerId) => !_getOnly.contains(printerId);

  static void markGetOnly(String printerId) => _getOnly.add(printerId);

  static void noteVersion(String printerId, String? pluginVersion) {
    if (pluginVersionAtLeast(pluginVersion, kStatusPostMinPlugin)) {
      _getOnly.remove(printerId);
    }
  }

  @visibleForTesting
  static void reset() => _getOnly.clear();
}

/// One `/server/moongate/status` fetch for [printerId].
///
/// POST with the token in the body. On a 405 (plugin older than 0.6.34) the
/// same call is made again in the old form and that printer stays on it.
/// Every other answer - 200, 401, 404, 502 - is returned as it came, so the
/// callers' handling of those is exactly what it was. [timeout] applies to
/// each request on its own.
Future<http.Response> fetchPluginStatus({
  required String   printerId,
  required String   base,
  required String   token,
  required bool     isLan,
  required String   chamber,
  required Duration timeout,
}) async {
  if (PluginStatusTransport.usesPost(printerId)) {
    final response = await pluginRequest(
      base:  base,
      path:  _kStatusPath,
      token: token,
      isLan: isLan,
      body:  {'chamber': chamber},
    ).send().timeout(timeout);
    if (response.statusCode != 405) return response;
    PluginStatusTransport.markGetOnly(printerId);
  }
  return http
      .get(legacyStatusUri(base: base, token: token, chamber: chamber))
      .timeout(timeout);
}
