import 'package:flutter_test/flutter_test.dart';
import 'package:moongate/services/supabase_service.dart';

// What the pairing screen shows for each answer /printer-claim can give.
// A status with no message of its own comes back null, and the caller then
// reports the raw status.
void main() {
  test('404 is an expired or used code', () {
    final e = pairingExceptionForStatus(404);
    expect(e, isA<PairingNotFoundException>());
    expect(e.toString(),
        'Pairing code expired or already used. Run MOONGATE_PAIR on the printer again.');
  });

  test('409 is a printer that is already paired', () {
    final e = pairingExceptionForStatus(409);
    expect(e, isA<PairingConflictException>());
    expect(e.toString(), contains('already paired'));
  });

  test('429 is the attempt limit, in plain words', () {
    final e = pairingExceptionForStatus(429);
    expect(e, isA<PairingRateLimitedException>());
    expect(e.toString(),
        'Too many wrong pairing codes. Wait an hour, then run MOONGATE_PAIR on the printer again.');
    // Never the raw status or an exception dump.
    expect(e.toString(), isNot(contains('429')));
    expect(e.toString(), isNot(contains('Exception')));
  });

  test('other statuses have no message of their own', () {
    for (final status in [200, 400, 401, 403, 500, 502, 503]) {
      expect(pairingExceptionForStatus(status), isNull, reason: '$status');
    }
  });
}
