import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:moongate/services/plugin_request.dart';

// v0.9.87: the access token is never part of an address the app requests.
// These tests pin the shape of every request to the plugin's own endpoints,
// the 405 fallback that keeps plugins older than 0.6.34 working, and the
// camera-frame rewrite for the tunnel.

const _token = 'eyJhbGciOiJFZERTQSJ9.eyJzdWIiOiJ4In0.c2lnbmF0dXJl-_AbC';
const _lan   = 'http://192.168.1.50';
const _tun   = 'https://abc-def-ghi.trycloudflare.com';

/// Run [body] with every `http.*` call answered by [handler]; returns the
/// requests the app made, in order.
Future<List<http.Request>> _served(
  FutureOr<http.Response> Function(http.Request) handler,
  Future<void> Function() body,
) async {
  final seen = <http.Request>[];
  await http.runWithClient(body, () => MockClient((req) async {
        seen.add(req);
        return handler(req);
      }));
  return seen;
}

http.Response _status(String pluginVersion) => http.Response(
    jsonEncode({
      'result': {'plugin_version': pluginVersion, 'status': {}},
    }),
    200);

Future<http.Response> _fetch(
  String printerId, {
  String base     = _lan,
  String token    = _token,
  bool   isLan    = true,
  String chamber  = 'auto',
  Duration timeout = const Duration(seconds: 2),
}) =>
    fetchPluginStatus(
      printerId: printerId,
      base:      base,
      token:     token,
      isLan:     isLan,
      chamber:   chamber,
      timeout:   timeout,
    );

void main() {
  setUp(PluginStatusTransport.reset);

  group('pluginRequest - where the token goes', () {
    test('LAN: in the body, no Authorization header, nothing in the URL', () {
      final r = pluginRequest(
          base: _lan, path: '/server/moongate/control', token: _token,
          isLan: true, body: {'action': 'pause'});
      expect(r.method, 'POST');
      expect(r.uri.toString(), '$_lan/server/moongate/control');
      expect(r.headers, {'Content-Type': 'application/json'});
      expect(jsonDecode(r.body), {'action': 'pause', 'mg_token': _token});
    });

    test('tunnel: in the body AND a Bearer header for the auth proxy', () {
      final r = pluginRequest(
          base: _tun, path: '/server/moongate/control', token: _token,
          isLan: false, body: {'action': 'pause'});
      expect(r.uri.toString(), '$_tun/server/moongate/control');
      expect(r.headers['Authorization'], 'Bearer $_token');
      expect(r.headers['Content-Type'], 'application/json');
      expect(jsonDecode(r.body), {'action': 'pause', 'mg_token': _token});
    });

    test('a cloudless LAN-only printer has no token: none is sent', () {
      final r = pluginRequest(
          base: _lan, path: '/server/moongate/control', token: '',
          isLan: true, body: {'action': 'pause'});
      expect(jsonDecode(r.body), {'action': 'pause'});
      expect(r.headers.containsKey('Authorization'), isFalse);
    });

    test('query values are encoded and stay in the URL; the token never does',
        () {
      final r = pluginRequest(
          base: _tun, path: '/server/moongate/temp-watch', token: _token,
          isLan: false, method: 'DELETE', query: {'id': 'soak a&b'});
      expect(r.method, 'DELETE');
      expect(r.uri.toString(), '$_tun/server/moongate/temp-watch?id=soak%20a%26b');
      expect(r.uri.queryParameters, {'id': 'soak a&b'});
      expect(r.uri.toString().contains(_token), isFalse);
    });

    test('no request built here ever has the token in its address', () {
      final requests = [
        for (final isLan in [true, false]) ...[
          controlRequest(
              base: isLan ? _lan : _tun, token: _token, isLan: isLan,
              action: 'cancel'),
          tempWatchArmRequest(
              base: isLan ? _lan : _tun, token: _token, isLan: isLan,
              payload: {'id': 'soak', 'wait': {'bed': 60}}),
          tempWatchCancelRequest(
              base: isLan ? _lan : _tun, token: _token, isLan: isLan,
              id: 'soak'),
        ],
      ];
      for (final r in requests) {
        expect(r.uri.toString().contains(_token), isFalse, reason: '${r.uri}');
        expect(r.uri.toString().contains('mg_token'), isFalse,
            reason: '${r.uri}');
        expect(jsonDecode(r.body)['mg_token'], _token);
      }
    });
  });

  group('the three plugin calls', () {
    test('control: POST with the action in the body', () {
      final r = controlRequest(
          base: _lan, token: _token, isLan: true, action: 'emergency_stop');
      expect(r.method, 'POST');
      expect(r.uri.toString(), '$_lan/server/moongate/control');
      expect(jsonDecode(r.body),
          {'action': 'emergency_stop', 'mg_token': _token});
    });

    test('arm a temperature watch: the payload is sent as it was built', () {
      final payload = {
        'id': 'soak', 'wait': {'bed': 60.0}, 'soak': 300, 'then_start': 'a.gcode',
      };
      final r = tempWatchArmRequest(
          base: _tun, token: _token, isLan: false, payload: payload);
      expect(r.method, 'POST');
      expect(r.uri.toString(), '$_tun/server/moongate/temp-watch');
      expect(jsonDecode(r.body), {...payload, 'mg_token': _token});
      expect(payload.containsKey('mg_token'), isFalse,
          reason: "the caller's map is not modified");
    });

    test('cancel a watch: DELETE, id in the URL, token in the body', () {
      final r = tempWatchCancelRequest(
          base: _lan, token: _token, isLan: true, id: 'soak');
      expect(r.method, 'DELETE');
      expect(r.uri.toString(), '$_lan/server/moongate/temp-watch?id=soak');
      expect(jsonDecode(r.body), {'mg_token': _token});
    });

    test('send() uses the method it names', () async {
      final seen = await _served((_) => http.Response('{}', 200), () async {
        await controlRequest(
            base: _lan, token: _token, isLan: true, action: 'pause').send();
        await tempWatchCancelRequest(
            base: _lan, token: _token, isLan: true, id: 'x').send();
      });
      expect(seen.map((r) => r.method), ['POST', 'DELETE']);
      expect(jsonDecode(seen[1].body), {'mg_token': _token});
    });
  });

  group('fetchPluginStatus - plugin 0.6.34 and newer', () {
    test('LAN: one POST, token and chamber in the body', () async {
      late http.Response got;
      final seen = await _served((_) => _status('0.6.34'), () async {
        got = await _fetch('p1', chamber: 'temperature_sensor Chamber');
      });
      expect(got.statusCode, 200);
      expect(seen, hasLength(1));
      expect(seen[0].method, 'POST');
      expect(seen[0].url.toString(), '$_lan/server/moongate/status');
      expect(seen[0].headers.containsKey('Authorization'), isFalse);
      expect(jsonDecode(seen[0].body),
          {'chamber': 'temperature_sensor Chamber', 'mg_token': _token});
    });

    test('tunnel: the same, plus the Bearer header', () async {
      final seen = await _served((_) => _status('0.6.34'), () async {
        await _fetch('p1', base: _tun, isLan: false);
      });
      expect(seen, hasLength(1));
      expect(seen[0].url.toString(), '$_tun/server/moongate/status');
      expect(seen[0].headers['Authorization'], 'Bearer $_token');
    });

    for (final code in [401, 404, 500, 502, 503]) {
      test('a $code is returned as it came, with no second request', () async {
        late http.Response got;
        final seen = await _served((_) => http.Response('x', code), () async {
          got = await _fetch('p1');
        });
        expect(got.statusCode, code);
        expect(seen, hasLength(1));
        expect(PluginStatusTransport.usesPost('p1'), isTrue);
      });
    }

    test('a slow printer times out exactly as before', () async {
      await _served((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return _status('0.6.34');
      }, () async {
        await expectLater(
            _fetch('p1', timeout: const Duration(milliseconds: 50)),
            throwsA(isA<TimeoutException>()));
      });
    });
  });

  group('fetchPluginStatus - a plugin older than 0.6.34', () {
    http.Response oldPlugin(http.Request req) => req.method == 'POST'
        ? http.Response('{"error":{"code":405}}', 405)
        : _status('0.6.31');

    test('405 to the POST: asked again the old way, in the same call',
        () async {
      late http.Response got;
      final seen = await _served(oldPlugin, () async {
        got = await _fetch('old', chamber: 'auto');
      });
      expect(got.statusCode, 200);
      expect(seen.map((r) => r.method), ['POST', 'GET']);
      expect(seen[1].url.toString(),
          '$_lan/server/moongate/status?mg_token=$_token&chamber=auto');
      expect(seen[1].body, isEmpty);
    });

    test('from then on that printer costs one request per poll, not two',
        () async {
      final seen = await _served(oldPlugin, () async {
        await _fetch('old');
        await _fetch('old');
        await _fetch('old');
      });
      expect(seen.map((r) => r.method), ['POST', 'GET', 'GET', 'GET']);
    });

    test('other printers are not affected', () async {
      final seen = await _served(
          (req) => req.url.host == '192.168.1.50'
              ? oldPlugin(req)
              : _status('0.6.34'),
          () async {
        await _fetch('old');
        await _fetch('new', base: 'http://192.168.1.60');
        await _fetch('new', base: 'http://192.168.1.60');
      });
      expect(seen.map((r) => '${r.method} ${r.url.host}'), [
        'POST 192.168.1.50', 'GET 192.168.1.50',
        'POST 192.168.1.60', 'POST 192.168.1.60',
      ]);
    });

    test('the old form through the tunnel is exactly what the app used to send',
        () async {
      final seen = await _served(oldPlugin, () async {
        await _fetch('old', base: _tun, isLan: false, chamber: 'a b');
      });
      expect(seen[1].method, 'GET');
      expect(seen[1].url.toString(),
          '$_tun/server/moongate/status?mg_token=$_token&chamber=a%20b');
      expect(seen[1].headers.containsKey('Authorization'), isFalse);
    });

    test('a LAN-only printer on an old plugin: the old tokenless URL', () async {
      final seen = await _served(oldPlugin, () async {
        await _fetch('old', token: '');
      });
      expect(jsonDecode(seen[0].body), {'chamber': 'auto'});
      expect(seen[1].url.toString(),
          '$_lan/server/moongate/status?mg_token=&chamber=auto');
    });

    test('once its status reports 0.6.34 the printer goes back to POST',
        () async {
      var updated = false;
      final seen = await _served(
          (req) => updated ? _status('0.6.34') : oldPlugin(req), () async {
        await _fetch('old');                                   // POST 405, GET
        PluginStatusTransport.noteVersion('old', '0.6.31');    // still old
        await _fetch('old');                                   // GET
        updated = true;                                        // plugin updated
        await _fetch('old');                                   // GET (not known yet)
        PluginStatusTransport.noteVersion('old', '0.6.34');    // its answer says so
        await _fetch('old');                                   // POST
      });
      expect(seen.map((r) => r.method), ['POST', 'GET', 'GET', 'GET', 'POST']);
    });

    test('an unknown or missing version never moves a printer', () {
      PluginStatusTransport.markGetOnly('old');
      for (final v in [null, '', 'garbage', '0.6.33']) {
        PluginStatusTransport.noteVersion('old', v);
        expect(PluginStatusTransport.usesPost('old'), isFalse, reason: '$v');
      }
      PluginStatusTransport.noteVersion('old', '0.7.0');
      expect(PluginStatusTransport.usesPost('old'), isTrue);
    });
  });

  group('frameRequestFor - camera frames', () {
    test('tunnel snapshot: token out of the address, into a header', () {
      final f = frameRequestFor('$_tun/webcam/?action=snapshot&mg_token=$_token');
      expect(f.uri, Uri.parse('$_tun/webcam/?action=snapshot'));
      expect(f.headers, {'Authorization': 'Bearer $_token'});
    });

    test('external-camera relay: the target stays byte for byte', () {
      const target = 'u=http%3A%2F%2F192.168.1.9%3A8080%2Fvideo%3Fa%3D1%26b%3D2';
      final f = frameRequestFor('$_tun/mg-extcam?$target&mg_token=$_token');
      expect(f.uri.toString(), '$_tun/mg-extcam?$target');
      expect(f.uri.queryParameters['u'], 'http://192.168.1.9:8080/video?a=1&b=2');
      expect(f.headers, {'Authorization': 'Bearer $_token'});
    });

    test('wherever the token sits in the query', () {
      expect(frameRequestFor('$_tun/x?mg_token=$_token&a=1&b=2').uri,
          Uri.parse('$_tun/x?a=1&b=2'));
      expect(frameRequestFor('$_tun/x?a=1&mg_token=$_token&b=2').uri,
          Uri.parse('$_tun/x?a=1&b=2'));
      expect(frameRequestFor('$_tun/x?mg_token=$_token').uri,
          Uri.parse('$_tun/x'));
    });

    test('a LAN or direct camera URL is not touched and gets no header', () {
      for (final url in [
        '$_lan/webcam/?action=snapshot',
        'http://192.168.1.9:8080/video',
        'http://192.168.1.251:1984/api/frame.jpeg?src=camera',
        '$_lan/webcam/?action=snapshot&xmg_token=1&mg_tokens=2',
      ]) {
        final f = frameRequestFor(url);
        expect(f.uri, Uri.parse(url), reason: url);
        expect(f.headers, isEmpty, reason: url);
      }
    });

    test('an encoded token value is decoded for the header', () {
      final f = frameRequestFor('$_tun/webcam/?mg_token=a%2Eb%2Dc&action=snapshot');
      expect(f.headers, {'Authorization': 'Bearer a.b-c'});
      expect(f.uri, Uri.parse('$_tun/webcam/?action=snapshot'));
    });
  });
}
