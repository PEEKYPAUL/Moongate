/// Pure logic for the "last outcome" marks on the Start a print list
/// (v0.9.85, a user request): Moonraker keeps a job history per printer
/// (`/server/history/list`), and like Mainsail's file list the sheet shows one
/// small mark per file for how its MOST RECENT job ended - printed, cancelled
/// or failed - so a user can see at a glance what has already been printed and
/// what went wrong before.
///
/// Kept free of Flutter imports so the status folding is unit-testable.
library;

/// How a file's most recent job ended.
enum PrintOutcome { completed, cancelled, failed }

/// Fold one Moonraker job `status` into an outcome, or null for a job that
/// says nothing about the file yet (`in_progress`) or a status we don't know.
///
/// Moonraker's history statuses: `completed`, `cancelled`, `error`,
/// `klippy_shutdown`, `klippy_disconnect`, `interrupted` (Moonraker went down
/// mid-print), `server_exit` and `in_progress`. Everything that stopped the
/// job without the user asking for it reads as failed.
PrintOutcome? outcomeForStatus(String? status) {
  switch (status) {
    case 'completed':
      return PrintOutcome.completed;
    case 'cancelled':
      return PrintOutcome.cancelled;
    case 'error':
    case 'klippy_shutdown':
    case 'klippy_disconnect':
    case 'interrupted':
    case 'server_exit':
      return PrintOutcome.failed;
    default:
      return null;
  }
}

/// The last outcome per file from a history page in NEWEST-FIRST order (as
/// `/server/history/list?order=desc` returns it): the first job seen for a
/// filename wins, later (older) ones are ignored. Jobs with no filename or an
/// outcome-less status (a print still running) are skipped, so a file whose
/// current job is in progress keeps the outcome of the job before it.
///
/// Keys are the `gcodes`-relative path exactly as the history records it,
/// which is the same path the file list reports.
Map<String, PrintOutcome> lastOutcomes(Iterable<Map<String, dynamic>> jobs) {
  final out = <String, PrintOutcome>{};
  for (final j in jobs) {
    final name = j['filename'];
    if (name is! String || name.isEmpty) continue;
    if (out.containsKey(name)) continue;
    final outcome = outcomeForStatus(j['status'] as String?);
    if (outcome == null) continue;
    out[name] = outcome;
  }
  return out;
}
