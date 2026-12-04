import 'package:flutter_test/flutter_test.dart';
import 'package:moongate/models/print_history.dart';

void main() {
  group('outcomeForStatus - folding Moonraker job statuses', () {
    test('the three user-facing outcomes', () {
      expect(outcomeForStatus('completed'), PrintOutcome.completed);
      expect(outcomeForStatus('cancelled'), PrintOutcome.cancelled);
      expect(outcomeForStatus('error'), PrintOutcome.failed);
    });

    test('every way a job stops without being asked reads as failed', () {
      expect(outcomeForStatus('klippy_shutdown'), PrintOutcome.failed);
      expect(outcomeForStatus('klippy_disconnect'), PrintOutcome.failed);
      expect(outcomeForStatus('interrupted'), PrintOutcome.failed);
      expect(outcomeForStatus('server_exit'), PrintOutcome.failed);
    });

    test('a running job and the unknown say nothing', () {
      expect(outcomeForStatus('in_progress'), isNull);
      expect(outcomeForStatus('something_new'), isNull);
      expect(outcomeForStatus(null), isNull);
    });
  });

  group('lastOutcomes - one mark per file from a newest-first page', () {
    Map<String, dynamic> job(String? file, String status) =>
        {'filename': file, 'status': status, 'end_time': 1.0};

    test('the newest job for a file wins', () {
      final out = lastOutcomes([
        job('benchy.gcode', 'cancelled'),
        job('benchy.gcode', 'completed'),
        job('benchy.gcode', 'error'),
      ]);
      expect(out, {'benchy.gcode': PrintOutcome.cancelled});
    });

    test('files are independent and keep their folder prefix', () {
      final out = lastOutcomes([
        job('calibration/pa.gcode', 'completed'),
        job('seat.gcode', 'error'),
        job('calibration/pa.gcode', 'error'),
      ]);
      expect(out, {
        'calibration/pa.gcode': PrintOutcome.completed,
        'seat.gcode': PrintOutcome.failed,
      });
    });

    test('a print still running keeps the outcome of the job before it', () {
      final out = lastOutcomes([
        job('seat.gcode', 'in_progress'),
        job('seat.gcode', 'completed'),
      ]);
      expect(out, {'seat.gcode': PrintOutcome.completed});
    });

    test('jobs with no filename or an unknown status are skipped', () {
      final out = lastOutcomes([
        job(null, 'completed'),
        job('', 'completed'),
        job('x.gcode', 'weird'),
        job('x.gcode', 'cancelled'),
      ]);
      expect(out, {'x.gcode': PrintOutcome.cancelled});
    });

    test('no history at all is an empty map, not null', () {
      expect(lastOutcomes(const []), isEmpty);
    });
  });
}
