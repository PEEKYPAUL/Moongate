import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:moongate/services/announcement_service.dart';

String file(List<Map<String, dynamic>> messages) =>
    jsonEncode({'messages': messages});

Announcement? pick(
  String text, {
  String platform = 'android',
  String appVersion = '0.9.89',
  DateTime? today,
  Set<String> seen = const {},
  bool tester = false,
  String languageCode = 'en',
}) =>
    pickAnnouncement(text,
        platform:     platform,
        appVersion:   appVersion,
        today:        today ?? DateTime(2026, 12, 18),
        seen:         seen,
        tester:       tester,
        languageCode: languageCode);

const basic = {'id': 'a', 'title': 'Hello', 'body': 'World'};

void main() {
  group('reading the file', () {
    test('a plain message is picked', () {
      final a = pick(file([basic]))!;
      expect(a.id, 'a');
      expect(a.title, 'Hello');
      expect(a.body, 'World');
      expect(a.important, isFalse);
      expect(a.buttonLabel, isNull);
    });

    test('a broken or empty file shows nothing', () {
      expect(pick('not json'), isNull);
      expect(pick('[]'), isNull);
      expect(pick('{}'), isNull);
      expect(pick('{"messages": "x"}'), isNull);
      expect(pick(file([])), isNull);
    });

    test('a malformed entry is skipped, the next good one is used', () {
      final a = pick(jsonEncode({
        'messages': [
          'junk',
          {'id': 'x', 'title': 'no body'},
          {'id': '', 'title': 't', 'body': 'b'},
          {'id': 'good', 'title': 't', 'body': 'b'},
        ]
      }));
      expect(a!.id, 'good');
    });

    test('the level only marks it important', () {
      expect(pick(file([{...basic, 'level': 'Important'}]))!.important, isTrue);
      expect(pick(file([{...basic, 'level': 'info'}]))!.important, isFalse);
      expect(pick(file([{...basic, 'level': 7}]))!.important, isFalse);
    });
  });

  group('shown once, newest first', () {
    test('a seen message is passed over for the next unseen one', () {
      final text = file([
        {'id': 'new', 'title': 'n', 'body': 'b'},
        {'id': 'old', 'title': 'o', 'body': 'b'},
      ]);
      expect(pick(text)!.id, 'new');
      expect(pick(text, seen: {'new'})!.id, 'old');
      expect(pick(text, seen: {'new', 'old'}), isNull);
    });

    test('the seen list keeps the newest ids and has a cap', () {
      expect(seenWith(['a', 'b'], 'c'), ['a', 'b', 'c']);
      expect(seenWith(['a', 'b'], 'a'), ['b', 'a']);
      expect(seenWith(['a', 'b', 'c'], 'd', cap: 3), ['b', 'c', 'd']);
    });
  });

  group('dates', () {
    final dated = file([
      {...basic, 'from': '2026-12-18', 'until': '2026-12-20'}
    ]);
    test('live from the first day to the last day, both included', () {
      expect(pick(dated, today: DateTime(2026, 12, 17, 23, 59)), isNull);
      expect(pick(dated, today: DateTime(2026, 12, 18, 0, 1)), isNotNull);
      expect(pick(dated, today: DateTime(2026, 12, 20, 23, 59)), isNotNull);
      expect(pick(dated, today: DateTime(2026, 12, 21)), isNull);
    });

    test('an unreadable date hides the message', () {
      expect(pick(file([{...basic, 'until': '20/12/2026'}])), isNull);
      expect(pick(file([{...basic, 'from': 5}])), isNull);
    });
  });

  group('who it is for', () {
    test('platforms', () {
      final ios = file([{...basic, 'platforms': ['iOS']}]);
      expect(pick(ios, platform: 'android'), isNull);
      expect(pick(ios, platform: 'ios'), isNotNull);
      expect(pick(file([{...basic, 'platforms': 'ios'}]), platform: 'ios'),
          isNull);
    });

    test('below_version reaches only older apps', () {
      final text = file([{...basic, 'below_version': '0.9.88'}]);
      expect(pick(text, appVersion: '0.9.87'), isNotNull);
      expect(pick(text, appVersion: '0.9.87+160'), isNotNull);
      expect(pick(text, appVersion: '0.9.88'), isNull);
      expect(pick(text, appVersion: '0.10.0'), isNull);
      expect(pick(text, appVersion: 'garbage'), isNull);
      expect(pick(file([{...basic, 'below_version': 'soon'}])), isNull);
    });
  });

  group('test messages', () {
    final text = file([
      {'id': 'trial', 'title': 't', 'body': 'b', 'test': true},
      {'id': 'real', 'title': 'r', 'body': 'b'},
    ]);
    test('only a tester phone sees a test message', () {
      expect(pick(text)!.id, 'real');
      expect(pick(text, tester: true)!.id, 'trial');
    });
    test('test false is an ordinary message; a mistyped value stays hidden',
        () {
      expect(pick(file([{...basic, 'test': false}])), isNotNull);
      expect(pick(file([{...basic, 'test': 'yes'}])), isNull);
      expect(pick(file([{...basic, 'test': 'yes'}]), tester: true), isNotNull);
    });
  });

  group('the button', () {
    test('needs a label and an https address', () {
      Map<String, dynamic> withButton(Object? b) => {...basic, 'button': b};
      final ok = pick(file([
        withButton({'label': 'Read more', 'url': 'https://example.com/x'})
      ]))!;
      expect(ok.buttonLabel, 'Read more');
      expect(ok.buttonUrl, 'https://example.com/x');
      for (final bad in [
        {'label': 'x', 'url': 'http://example.com'},
        {'label': 'x', 'url': 'javascript:alert(1)'},
        {'label': 'x', 'url': 'intent://scan'},
        {'label': 'x'},
        {'url': 'https://example.com'},
        'https://example.com',
      ]) {
        final a = pick(file([withButton(bad)]))!;
        expect(a.buttonLabel, isNull, reason: '$bad');
        expect(a.buttonUrl, isNull, reason: '$bad');
      }
    });
  });

  group('translations', () {
    final text = file([
      {
        ...basic,
        'button': {'label': 'Read more', 'url': 'https://example.com'},
        'translations': {
          'de': {'title': 'Hallo', 'body': 'Welt', 'button_label': 'Mehr'},
          'fr': {'title': 'Bonjour'},
        },
      }
    ]);
    test('a full translation replaces all three texts', () {
      final a = pick(text, languageCode: 'de')!;
      expect([a.title, a.body, a.buttonLabel], ['Hallo', 'Welt', 'Mehr']);
    });
    test('missing fields and missing languages fall back to English', () {
      final fr = pick(text, languageCode: 'fr')!;
      expect([fr.title, fr.body, fr.buttonLabel],
          ['Bonjour', 'World', 'Read more']);
      final pl = pick(text, languageCode: 'pl')!;
      expect([pl.title, pl.body], ['Hello', 'World']);
    });
  });

  test('app versions parse with and without the v and the build', () {
    expect(parseAppVersion('0.9.88'), [0, 9, 88]);
    expect(parseAppVersion('v0.9.88+161'), [0, 9, 88]);
    expect(parseAppVersion('1.2'), [1, 2, 0]);
    expect(parseAppVersion('nope'), isNull);
    expect(parseAppVersion(null), isNull);
  });
}
