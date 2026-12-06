import 'package:flutter_test/flutter_test.dart';
import 'package:moongate/models/notif_fields.dart';

void main() {
  group('hidesWhenActiveOnly - the "Show only active prints" roster rule', () {
    test('rows that read Ready or Idle are hidden', () {
      expect(hidesWhenActiveOnly('standby'), isTrue);
      expect(hidesWhenActiveOnly('waiting'), isTrue);
      // A finished or cancelled print reads "Ready": it leaves the bar at once.
      expect(hidesWhenActiveOnly('complete'), isTrue);
      expect(hidesWhenActiveOnly('cancelled'), isTrue);
      // Anything unknown renders as Ready too, so it is hidden with the rest.
      expect(hidesWhenActiveOnly('some_new_state'), isTrue);
    });

    test('printers doing something stay listed', () {
      expect(hidesWhenActiveOnly('printing'), isFalse);
      expect(hidesWhenActiveOnly('paused'), isFalse);
      expect(hidesWhenActiveOnly('error'), isFalse);
      expect(hidesWhenActiveOnly('startup'), isFalse);
      expect(hidesWhenActiveOnly('starting_up'), isFalse);
      expect(hidesWhenActiveOnly('connecting'), isFalse);
    });

    test('a warming printer reads Heating and stays, whatever its state', () {
      expect(hidesWhenActiveOnly('standby', heating: true), isFalse);
      expect(hidesWhenActiveOnly('complete', heating: true), isFalse);
      expect(hidesWhenActiveOnly('printing', heating: true), isFalse);
    });

    test('Offline rows are the online-only filter\'s business, never hidden here',
        () {
      expect(hidesWhenActiveOnly(null), isFalse);
      expect(hidesWhenActiveOnly('shutdown'), isFalse);
    });

    test('the pref key rides the settings backup under its own name', () {
      expect(kNotifActiveOnlyKey, 'notif_active_only');
    });
  });
}
