import 'dart:async';

import '../../core/time/clock.dart';
import '../../data/repositories/runs_repository.dart';
import '../common/timer_alerts.dart';
import '../common/write_outcome.dart';
import 'run_access.dart';
import 'run_row_parts.dart';
import 'run_write_queue.dart';

/// The timers of ONE screen of a run, joined to the run screen (task G of
/// the trip build; docs/step-7/reviews/m5/map-m6.md, section D, "T-join";
/// the contract of the seams, part G):
///
/// - [settle], when the screen opens and when the application comes back
///   to the front: the timers whose end passed while the screen was away
///   are written AT THEIR END (the time held is the duration, never the time
///   to now: `settleStepTimers`), and the alert of every timer still running
///   is asked of the phone again (`TimerAlerts.scheduleEnd`, which replaces
///   what is pending under the same slot);
/// - [beforeClosing], what the run screen gives the closing (the type
///   `BeforeClosing` of lib/ui/run_closing): every write of the screen ends
///   first, the run is read again, and every timer still running is stopped
///   with the diver's "keep going" choices of the screen (`stepTimersAtClosing`
///   with `keptGoing:` the ONE holder of the screen, decision D63 (d)); its
///   future completes with [RunTimersNotSaved] when one of those saves does
///   not end as saved (decision D65 (c)).
///
/// Every timer is the one the view carries (`RunView.stepTimers`), built
/// once by the runs repository: nothing here derives a timer, and nothing
/// here imports the timer model (it comes through the repository's file,
/// which hides the functions that build or settle a timer from a row of the
/// file: decision D64 (c)).
///
/// Every write goes through the ONE queue of writes of the screen, so it
/// lands in order with the writes of the fields and of the parts; the queue
/// writes one record of a timer once ([RunWriteQueue.saveTimer]), so that an
/// end seen both by the join and by the part of its row is written once.
final class RunTimersJoin {
  /// The timers of the run [runId], read through [runs], written through
  /// [queue], at the instants of [now]; [alerts] are the alerts of the phone
  /// and [keepGoing] the ONE holder of the "keep going" choices of the
  /// screen.
  RunTimersJoin({
    required this.runs,
    required this.runId,
    required this.queue,
    required this.keepGoing,
    required this.alerts,
    required this.now,
  });

  /// The runs repository.
  final RunsSource runs;

  /// The run.
  final int runId;

  /// The queue of writes of the screen.
  final RunWriteQueue queue;

  /// The ONE holder of the "keep going" choices of the screen.
  final RunKeepGoing keepGoing;

  /// The alerts of the phone.
  final TimerAlerts alerts;

  /// The clock of the timers.
  final Now now;

  /// Settles the timers of [view], the view just read: writes, in order,
  /// the time held of each timer whose end passed (the duration), and waits
  /// for those writes; then asks the phone again for the alert of each
  /// timer still running, at its end, with the slot of the number of its
  /// row (a row whose number is null gets no alert, and no slot is ever
  /// computed: `TimerAlert.slot`). [alertOf] gives the texts of an alert
  /// (the texts the part of the row schedules with: decision D65 (j)); null
  /// gives no alert. Does nothing for a run that is not in progress.
  ///
  /// Returns the alerts asked, in the order of the timers.
  Future<List<TimerAlert>> settle(
    RunView view,
    TimerAlert? Function(RunRowView row, TimedRow timer, DateTime endsAt)
    alertOf,
  ) async {
    if (view.head.state != RunState.inProgress) return const [];
    final settlement = settleStepTimers(view.stepTimers, now());
    await Future.wait([
      for (final write in settlement.writes)
        queue.saveTimer(
          write.stepKey,
          startedAt: write.record.startedAt!,
          held: write.record.held,
        ),
    ]);
    final asked = <TimerAlert>[];
    for (final running in settlement.running) {
      final row = _rowOf(view, running.stepKey);
      final timer = row?.timed?.timer;
      if (row == null || row.number == null || timer is! TimedRow) continue;
      final alert = alertOf(row, timer, running.endsAt);
      if (alert == null) continue;
      asked.add(alert);
      await alerts.scheduleEnd(alert);
    }
    return asked;
  }

  /// What the screen does before a closing (decision D61 (h); the type
  /// `BeforeClosing`): waits until every write asked so far has ended (a
  /// write that runs lands before the closing reads anything), reads the run
  /// again, and saves, through the queue, the time held of every timer still
  /// running: the time elapsed for one before its end, the duration for one
  /// past its end that nobody stopped nor kept going, the time really held
  /// for one kept going (`stepTimersAtClosing` with `keptGoing:` the choices
  /// of [keepGoing]). Waits for each of those saves.
  ///
  /// Completes with a [RunTimersNotSaved] error, once every save has ended,
  /// when one of them did not end as [Saved] (decision D65 (c)): the closing
  /// then opens nothing and writes nothing. Completes with the error of the
  /// read when the run cannot be read. Cancels no alert: the closing does
  /// (`TimerAlerts.cancelAll`).
  Future<void> beforeClosing() async {
    await queue.drained;
    final read = await (await runs()).run(runId);
    final view = switch (read) {
      RunOpened(:final view) => view,
      // No timer of an unreadable run is known, and a run gone has none:
      // the closing reads the run itself and says what it finds.
      RunUnreadable() || RunGone() => null,
    };
    if (view == null || view.head.state != RunState.inProgress) return;
    final writes = stepTimersAtClosing(
      view.stepTimers,
      now(),
      keptGoing: keepGoing.byStep,
    );
    final outcomes = await Future.wait([
      for (final write in writes)
        queue.saveTimer(
          write.stepKey,
          startedAt: write.record.startedAt!,
          held: write.record.held,
        ),
    ]);
    final failed = [
      for (final (i, outcome) in outcomes.indexed)
        if (outcome is! WriteDone<SaveOutcome> || outcome.value is! Saved)
          writes[i].stepKey,
    ];
    if (failed.isNotEmpty) throw RunTimersNotSaved(failed);
  }

  static RunRowView? _rowOf(RunView view, String key) {
    for (final row in view.rows) {
      if (row.key == key) return row;
    }
    return null;
  }
}

/// The time held of a timer still running could not be saved before a
/// closing (decision D65 (c)): what the future of `beforeClosing` completes
/// with. The closing opens nothing, writes nothing, and says in place that
/// the timers could not be saved.
final class RunTimersNotSaved implements Exception {
  /// The timers of the steps [stepKeys] were not saved.
  RunTimersNotSaved(List<String> stepKeys)
    : stepKeys = List.unmodifiable(stepKeys);

  /// The steps whose timer was not saved.
  final List<String> stepKeys;

  @override
  String toString() => 'RunTimersNotSaved(${stepKeys.join(', ')})';
}
