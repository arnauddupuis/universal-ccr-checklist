// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:async';

import '../../core/time/clock.dart';
import '../../data/repositories/runs_repository.dart';
import '../common/stale_timer_alerts.dart';
import '../common/timer_alerts.dart';
import '../common/write_outcome.dart';
import 'run_row_parts.dart';
import 'run_write_queue.dart';

export '../common/stale_timer_alerts.dart' show StaleTimerAlerts;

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
  /// gives no alert. Then, when [alerts] is also a [StaleTimerAlerts], it
  /// cancels the timer alerts of this run that the phone holds pending for
  /// a slot no timer may still ring for ([keptSlots]; round K18). Does
  /// nothing for a run that is not in progress.
  ///
  /// Returns the alerts asked, in the order of the timers.
  Future<List<TimerAlert>> settle(
    RunView view,
    TimerAlert? Function(RunRowView row, TimedRow timer, DateTime endsAt)
    alertOf,
  ) async {
    if (view.head.state != RunState.inProgress) return const [];
    final at = now();
    final settlement = settleStepTimers(view.stepTimers, at);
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
    // A timer alert of this run that no timer may still ring for (a Stop
    // saved whose cancel never reached the phone: the process was killed
    // first; the review of K17, "Should be corrected" 3) is cancelled, when
    // the alerts of the phone can do it ([StaleTimerAlerts]).
    await cancelStaleTimerAlerts(
      alerts,
      runId: runId,
      keptSlots: keptSlots(view, at),
    );
    return asked;
  }

  /// The slots of the timers of [view] whose alert may still ring at [at]:
  /// a timer that runs (its alert is asked again by [settle]), and a timer
  /// that reached its end, whether its end is written or not, kept going or
  /// not. The alert of an end that has passed may still be pending: Android
  /// may deliver it late, and after a force-stop the device saw it come
  /// 10.1 s after the end, 5.1 s after the opening
  /// (docs/step-7/trip-release-package-15.md, "Results to read first", 4);
  /// a cancel would lose it, and the cancel of one in the shade cuts its
  /// sound (decision D108 (c)). Not kept: a timer stopped by the diver
  /// before its end (its time held is below its duration), a timer never
  /// started, and every number that is no timed row of [view]. A row whose
  /// number is null has no slot.
  static Set<int> keptSlots(RunView view, DateTime at) => {
    for (final t in view.stepTimers)
      if (_rowOf(view, t.stepKey)?.number case final number?)
        if (t.timer case final TimedRow timed)
          if (_mayStillRing(timerPhase(timed, t.record, at), timed)) number,
  };

  // [keptSlots] asks `timerPhase` WITHOUT the "keep going" choices of the
  // screen, so two of these cases never occur there (the review of K18,
  // S3): `TimerKeepingGoing` (a timer kept going reads as `TimerReached`,
  // its end written or not, and is kept by that case), and `TimerStopped`
  // with a time held EQUAL to the duration (`timerPhase` reads it as
  // `TimerReached(recorded: true)`). They are kept for the switch to name
  // every phase, on the side that keeps the alert: a timer stopped AFTER
  // its end (kept going, then stopped: a time held above the duration) is
  // kept by `held >= timed.length`, as its alert may still be pending late.
  static bool _mayStillRing(TimerPhase phase, TimedRow timed) =>
      switch (phase) {
        TimerRunning() || TimerReached() || TimerKeepingGoing() => true,
        TimerStopped(:final held) => held >= timed.length,
        TimerReady() => false,
      };

  /// What the screen does before a closing (decision D61 (h); the type
  /// `BeforeClosing`): waits until every write asked so far has ended (a
  /// write that runs lands before the closing reads anything), reads the run
  /// again, and saves, through the queue, the time held of every timer still
  /// running: the time elapsed for one before its end, the duration for one
  /// past its end that nobody stopped nor kept going, the time really held
  /// for one kept going (`stepTimersAtClosing` with `keptGoing:` the choices
  /// of [keepGoing]). Waits for each of those saves.
  ///
  /// When every save ended as [Saved], takes off the alert of each timer it
  /// stopped BEFORE its end, by the slot of its row, one by one
  /// (`TimerAlerts.cancel`, as the Stop of a timer does once its time held
  /// is saved): a timer stopped never alerts. The alert of a timer that
  /// reached its end (its time held written as the duration) or was kept
  /// going (a time held above it) stays until the closing is WRITTEN, which
  /// takes off every alert (`TimerAlerts.cancelAll`): while the closing may
  /// still fail, or the diver may still go back from the final confirmation,
  /// the checklist stays in progress, and the cancel of an alert still
  /// pending late, or of one in the shade, would lose it (decision D108
  /// (c); the review of round K21b, S2).
  ///
  /// Completes with a [RunTimersNotSaved] error, once every save has ended,
  /// when one of them did not end as [Saved] (decision D65 (c)): the closing
  /// then opens nothing and writes nothing, and takes off the alerts of the
  /// timers whose save succeeded and that it stopped BEFORE their end
  /// ([RunTimersNotSaved.stoppedSlots]; round K21b).
  /// Completes with the error of the
  /// read when the run cannot be read.
  ///
  /// When every save ended as [Saved], completes with the steps whose
  /// running timer it stopped, its time held saved (none when no timer ran,
  /// or the run is not in progress or not read): what an abort passes on as
  /// the timers that the ABORT stopped (follow-up FU11 of
  /// docs/step-7/questions-for-arnaud.md, his answer "b"; the abort dialog,
  /// `RunsRepository.abortWithStoppedTimers`). A completion does not use it.
  Future<Set<String>> beforeClosing() async {
    await queue.drained;
    final read = await (await runs()).run(runId);
    final view = switch (read) {
      RunOpened(:final view) => view,
      // No timer of an unreadable run is known, and a run gone has none:
      // the closing reads the run itself and says what it finds.
      RunUnreadable() || RunGone() => null,
    };
    if (view == null || view.head.state != RunState.inProgress) {
      return const {};
    }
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
    if (failed.isEmpty) {
      await _cancelStopped({
        for (final write in writes)
          if (_stoppedBeforeItsEnd(view, write))
            ?_rowOf(view, write.stepKey)?.number,
      });
      return {for (final write in writes) write.stepKey};
    }
    final saved = [
      for (final (i, outcome) in outcomes.indexed)
        if (outcome is WriteDone<SaveOutcome> && outcome.value is Saved)
          writes[i],
    ];
    // The timers whose time held WAS saved are stopped, whatever the others
    // did (the corrections review of the texts wave, S6; round K21). The
    // closing takes off the alert of each one it stopped BEFORE its end, by
    // the slot of its row (a row whose number is null has no alert). A timer
    // that reached its end (its time held written as the duration) or was
    // kept going (a time held above it) keeps its alert, as the join keeps it
    // ([keptSlots]): one still pending late may still ring, and the cancel of
    // one in the shade would take it out (decision D108 (c); the review of
    // round K21, S1).
    throw RunTimersNotSaved(
      failed,
      savedStepKeys: [for (final write in saved) write.stepKey],
      stoppedSlots: {
        for (final write in saved)
          if (_stoppedBeforeItsEnd(view, write))
            ?_rowOf(view, write.stepKey)?.number,
      },
    );
  }

  /// Takes off the alert of each slot of [slots], in order. The alerts of
  /// the phone say a failure of the phone in their own log and never throw
  /// for it (lib/startup/timer_alerts_wiring.dart, `cancel`); any other
  /// failure of one cancel is passed over, so that the next slot is still
  /// asked and the closing goes on: its timers are stopped and saved.
  Future<void> _cancelStopped(Set<int> slots) async {
    for (final slot in slots.toList()..sort()) {
      try {
        await alerts.cancel(slot);
      } on Object {
        // Passed over: see above.
      }
    }
  }

  /// Whether [write], a time held that a closing saved, stops its timer of
  /// [view] before its end: the time held is below the duration of its timed
  /// row (the side on which `_mayStillRing` takes the alert off).
  static bool _stoppedBeforeItsEnd(RunView view, TimerWrite write) {
    final held = write.record.held;
    for (final t in view.stepTimers) {
      if (t.stepKey != write.stepKey) continue;
      return switch (t.timer) {
        final TimedRow timed => held != null && held < timed.length,
        _ => false,
      };
    }
    return false;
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
/// the timers could not be saved. The timers whose save DID succeed
/// ([savedStepKeys]) are stopped; the closing takes off the alert of those
/// it stopped before their end ([stoppedSlots]), so that a timer shown
/// stopped never alerts, and leaves the alert of a timer that reached its
/// end; the others still run and keep theirs (round K21; the corrections
/// review of the texts wave, S6; round K21b, the review of round K21, S1).
final class RunTimersNotSaved implements Exception {
  /// The timers of the steps [stepKeys] were not saved; those of the steps
  /// [savedStepKeys] were, and are stopped; [stoppedSlots] are the slots of
  /// those stopped before their end.
  RunTimersNotSaved(
    List<String> stepKeys, {
    List<String> savedStepKeys = const [],
    Set<int> stoppedSlots = const {},
  }) : stepKeys = List.unmodifiable(stepKeys),
       savedStepKeys = List.unmodifiable(savedStepKeys),
       stoppedSlots = Set.unmodifiable(stoppedSlots);

  /// The steps whose timer was not saved.
  final List<String> stepKeys;

  /// The steps whose timer the same closing saved, and so stopped: empty
  /// when no save succeeded.
  final List<String> savedStepKeys;

  /// The slots (`TimerAlert.slot`: the number of the row) of the timers
  /// that the same closing stopped BEFORE their end, their time held saved
  /// below their duration: the alerts it takes off.
  final Set<int> stoppedSlots;

  @override
  String toString() => 'RunTimersNotSaved(${stepKeys.join(', ')})';
}
