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

// THE ALERTS OF A CLOSING WHOSE SAVES PARTLY FAIL, BY THE PHASE OF EACH
// TIMER (round K21b; the review of round K21, S1). Before an abort or the
// final confirmation, `RunTimersJoin.beforeClosing` saves the time held of
// every timer still running; when one save fails after others succeeded,
// the closing takes off the alerts of the timers it stopped
// (`cancelStoppedTimerAlerts` over `RunTimersNotSaved.stoppedSlots`, what
// the abort dialog and the big button call). ONLY a timer stopped BEFORE
// ITS END loses its alert (the time held written is below its duration). A
// timer that reached its end, whether the closing wrote its end or it was
// kept going, keeps its alert and its notification: the rule of the join
// (`RunTimersJoin.keptSlots`) and decision D108 (c), "a timer that ENDED
// keeps its alert ... a cancel would lose it" (docs/step-7/cell-reminders.md,
// section 7); a notification in the shade is never taken out.
//
// On the REAL runs repository over a database seeded from the shipped files
// (test/data/repositories/runs_repository_support.dart), the REAL wiring of
// the timer alerts (StartedTimerAlerts) over the fake phone
// (FakeNotifications, every call recorded), the queue of writes of a screen
// and a clock the test moves. No duration is typed here: each comes from
// the view of the shipped Sidewinder list (R35, R37, R46), and whether a row
// offers "keep going" too.
//
// The shipped Sidewinder list has THREE timed rows, so the three phases the
// brief names (stopped before its end, past its end with its end not
// written, kept going) and the failing save are two cases of three timers.
//
// TEST FIXTURES, INVENTED: the instants of the clock and of the starts, the
// failure of the save, the words of the alerts, and what
// runs_repository_support.dart names as invented.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart'
    show exactMomentOf;
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/run/run_join.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart'
    show RunKeepGoing;
import 'package:universal_ccr_checklist/ui/run/run_write_queue.dart';
import 'package:universal_ccr_checklist/ui/run_closing/closing_texts.dart'
    show cancelStoppedTimerAlerts;

import '../../data/repositories/runs_repository_support.dart'
    show RunsFixture, r35, r37, r46, rowOf;
import '../../reminders/support.dart' show RecordingNotifications;
import '../../support/app_fixtures.dart' show RecordingLog;

/// FIELD-44, REQUIREMENTS.md, line 92, "End of a timer".
const String _field44 =
    'FIELD-44, REQUIREMENTS.md, line 92: "The phone also alerts when the '
    'application is in the background or the phone is locked."';

/// FIELD-45, REQUIREMENTS.md, line 92.
const String _field45 =
    'FIELD-45, REQUIREMENTS.md, line 92: "The time a test was really held is '
    'recorded."';

/// TEST FIXTURE, INVENTED: the instant the join first asks the alerts.
final DateTime _asked = DateTime.utc(2026, 12, 6, 8, 5, 30);

/// The real repository of [fx] whose save of a time held for the step
/// [failing] fails (TEST FIXTURE: a write that fails).
final class _Failing extends DatabaseRunsRepository {
  _Failing(RunsFixture fx) : super(database: fx.store, content: fx.content);

  String? failing;

  @override
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) {
    if (held != null && stepKey == failing) {
      return Future.error(StateError('INVENTED failure'));
    }
    return super.saveTimer(runId, stepKey, startedAt: startedAt, held: held);
  }
}

/// The clock of the timers and of the phone.
final class _Clock {
  DateTime at = _asked;

  DateTime call() => at;
}

/// One run of the shipped Sidewinder list on a new database, the screen's
/// queue of writes and holder of the "keep going" choices, the join, and the
/// real wiring of the alerts over the fake phone.
final class _Case {
  _Case._(
    this.fx,
    this.runs,
    this.id,
    this.clock,
    this.phone,
    this.recorded,
    this.alerts,
    this.keepGoing,
    this.join,
  );

  static Future<_Case> open() async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final runs = _Failing(fx);
    final clock = _Clock();
    final phone = FakeNotifications(
      now: clock.call,
      permitted: true,
      exactPermitted: true,
    );
    final recorded = RecordingNotifications(phone);
    final alerts = StartedTimerAlerts(
      notifications: recorded,
      touches: const Stream.empty(),
      runInProgress: () async => id,
      log: RecordingLog(),
      now: clock.call,
    );
    addTearDown(alerts.stop);
    final keepGoing = RunKeepGoing();
    final join = RunTimersJoin(
      runs: () async => runs,
      runId: id,
      queue: RunWriteQueue(
        runs: () async => runs,
        runId: id,
        log: RecordingLog(),
      ),
      keepGoing: keepGoing,
      alerts: alerts,
      now: clock.call,
    );
    return _Case._(
      fx,
      runs,
      id,
      clock,
      phone,
      recorded,
      alerts,
      keepGoing,
      join,
    );
  }

  final RunsFixture fx;
  final _Failing runs;
  final int id;
  final _Clock clock;
  final FakeNotifications phone;
  final RecordingNotifications recorded;
  final StartedTimerAlerts alerts;
  final RunKeepGoing keepGoing;
  final RunTimersJoin join;

  Future<RunView> view() => fx.view(id);

  /// The timer of [row], from the view.
  Future<TimedRow> timerOf(String row) async =>
      rowOf(await view(), row).timed!.timer as TimedRow;

  /// The number of [row], the slot of its alert.
  Future<int> numberOf(String row) async => rowOf(await view(), row).number!;

  Future<int> keyOf(String row) async =>
      StartedTimerAlerts.keyOf(await numberOf(row))!.value;

  Future<TimerRecord> recordOf(String row) async =>
      rowOf(await view(), row).timed!.record;

  /// Saves the start of the timer of [row] at [at].
  Future<void> start(String row, DateTime at) async {
    expect(
      await fx.runs.saveTimer(id, row, startedAt: at, held: null),
      const Saved(),
    );
  }

  /// The join as the screen runs it: settles the run read now and asks the
  /// alert of each running timer (TEST FIXTURE: its words).
  Future<void> settle() async {
    await join.settle(
      await view(),
      (row, timer, endsAt) => TimerAlert(
        slot: row.number!,
        endsAt: endsAt,
        title: 'Fixture title',
        body: 'Fixture body ${row.number}',
      ),
    );
  }

  /// The keys of the alerts pending on the phone.
  List<int> get pending => [
    for (final n in phone.scheduledExact) n.content.key.value,
  ];

  /// The keys of the notifications in the shade.
  List<int> get inShade => [for (final c in phone.shown) c.key.value];

  /// The calls that change what the phone holds.
  List<String> get writes => [
    for (final c in recorded.calls)
      if (c.startsWith('cancel') || c.startsWith('schedule')) c,
  ];

  /// The closing as the abort dialog and the big button run it: the
  /// timers stopped and saved, and when a save fails, the alerts of the
  /// timers it stopped taken off.
  Future<RunTimersNotSaved> closeWithAFailure() async {
    try {
      await join.beforeClosing();
    } on RunTimersNotSaved catch (error) {
      await cancelStoppedTimerAlerts(
        alerts,
        error.stoppedSlots,
        RecordingLog(),
      );
      return error;
    }
    fail('the closing did not fail');
  }
}

/// The later of the ends of [timers] all started at [start].
DateTime _later(DateTime start, List<TimedRow> timers) =>
    start.add(timers.map((t) => t.length).reduce((a, b) => a > b ? a : b));

void main() {
  group('$_field44 $_field45 A closing stops three timers and the save of one '
      'FAILS: only the timer stopped BEFORE its end loses its alert (the '
      'review of round K21, S1)', () {
    test('R35 stopped before its end, R37 just past its end with its end '
        'not written yet (its alert rang: in the shade), R46 failing: ONE '
        'cancel, for R35; R37 stays in the shade and rings once; R46 keeps '
        'its alert and rings once at its end', () async {
      final c = await _Case.open();
      final len35 = await c.timerOf(r35);
      final len37 = await c.timerOf(r37);
      final len46 = await c.timerOf(r46);
      // INVENTED: R37 one second before its end when the join asks the
      // alerts; R35 and R46 started one second before.
      final start37 = _asked
          .subtract(len37.length)
          .add(const Duration(seconds: 1));
      final start = _asked.subtract(const Duration(seconds: 1));
      await c.start(r35, start);
      await c.start(r37, start37);
      await c.start(r46, start);
      await c.settle();
      final key35 = await c.keyOf(r35);
      final key37 = await c.keyOf(r37);
      final key46 = await c.keyOf(r46);
      expect(c.pending, unorderedEquals([key35, key37, key46]));
      // R37 reaches its end: its alert rings, and is in the shade.
      final end37 = start37.add(len37.length);
      c.clock.at = exactMomentOf(end37);
      c.phone.fire();
      expect(c.inShade, [key37]);
      // INVENTED: the closing one second past the end of R37, before the
      // screen wrote it (the end of R37 is not in the run yet).
      c.clock.at = end37.add(const Duration(seconds: 1));
      final closedAt = c.clock.at;
      expect(closedAt.difference(start), lessThan(len35.length));
      expect(closedAt.difference(start), lessThan(len46.length));
      expect((await c.recordOf(r37)).held, isNull);
      c.runs.failing = r46;
      c.recorded.calls.clear();
      final error = await c.closeWithAFailure();
      expect(error.stepKeys, [r46]);
      expect(error.stoppedSlots, {await c.numberOf(r35)});
      // R35 stopped before its end; R37 written AT its end (the duration);
      // R46 still runs.
      expect(
        (await c.recordOf(r35)).held,
        allOf(isNotNull, lessThan(len35.length)),
      );
      expect((await c.recordOf(r37)).held, len37.length);
      expect((await c.recordOf(r46)).held, isNull);
      // ONE cancel reaches the phone, for R35.
      expect(c.writes, ['cancel $key35']);
      expect(c.inShade, [key37], reason: 'R37 stays in the shade');
      expect(c.pending, [key46]);
      // Back on the checklist, the join of the screen runs again: nothing
      // more reaches the phone, and R37 is asked again of nobody.
      c.recorded.calls.clear();
      await c.settle();
      expect(c.writes, isEmpty);
      expect(c.pending, [key46]);
      // Nothing rings twice: R35 never, R37 not again (it is pending
      // nowhere), R46 once, at its end.
      c.clock.at = exactMomentOf(_later(start, [len35, len46]));
      c.phone.fire();
      c.phone.fire();
      expect(c.inShade, unorderedEquals([key37, key46]));
      expect(c.pending, isEmpty);
    });

    test('a timer KEPT GOING (its end written by the screen, its alert rang: '
        'in the shade), one stopped before its end, and the third failing: '
        'ONE cancel, for the one stopped before its end; the one kept going '
        'is saved with the time really held and stays in the shade', () async {
      final c = await _Case.open();
      final timers = {
        for (final row in [r35, r37, r46]) row: await c.timerOf(row),
      };
      // The row that offers "keep going", from the shipped file
      // (test/ui/run/run_keep_going_test.dart holds that one does).
      final kept = timers.keys.firstWhere((r) => timers[r]!.keepGoingOffered);
      final others = [
        for (final r in timers.keys)
          if (r != kept) r,
      ];
      final (before, failing) = (others[0], others[1]);
      // INVENTED: the kept one a second before its end when the join asks
      // the alerts; the two others started a second before.
      final startKept = _asked
          .subtract(timers[kept]!.length)
          .add(const Duration(seconds: 1));
      final start = _asked.subtract(const Duration(seconds: 1));
      await c.start(kept, startKept);
      await c.start(before, start);
      await c.start(failing, start);
      await c.settle();
      final keyKept = await c.keyOf(kept);
      final keyBefore = await c.keyOf(before);
      final keyFailing = await c.keyOf(failing);
      expect(c.pending, unorderedEquals([keyKept, keyBefore, keyFailing]));
      // Its end: the alert rings; the screen writes the end at once (the
      // join, half a second later), and the diver keeps going.
      final endKept = startKept.add(timers[kept]!.length);
      c.clock.at = exactMomentOf(endKept);
      c.phone.fire();
      expect(c.inShade, [keyKept]);
      c.clock.at = endKept.add(const Duration(milliseconds: 500));
      await c.settle();
      final ended = await c.recordOf(kept);
      expect(ended.held, timers[kept]!.length);
      c.keepGoing.choose(
        kept,
        chooseKeepGoing(timers[kept]!, ended, c.clock.at)!,
      );
      // INVENTED: the closing two seconds past its end.
      c.clock.at = endKept.add(const Duration(seconds: 2));
      for (final row in [before, failing]) {
        expect(c.clock.at.difference(start), lessThan(timers[row]!.length));
      }
      c.runs.failing = failing;
      c.recorded.calls.clear();
      final error = await c.closeWithAFailure();
      expect(error.stepKeys, [failing]);
      expect(error.stoppedSlots, {await c.numberOf(before)});
      expect(
        (await c.recordOf(kept)).held,
        greaterThan(timers[kept]!.length),
        reason: 'the time really held, past the duration',
      );
      expect(
        (await c.recordOf(before)).held,
        allOf(isNotNull, lessThan(timers[before]!.length)),
      );
      expect((await c.recordOf(failing)).held, isNull);
      expect(c.writes, ['cancel $keyBefore']);
      expect(c.inShade, [keyKept], reason: 'its notification stays');
      expect(c.pending, [keyFailing]);
      c.recorded.calls.clear();
      await c.settle();
      expect(c.writes, isEmpty);
      c.clock.at = exactMomentOf(
        _later(start, [timers[before]!, timers[failing]!]),
      );
      c.phone.fire();
      c.phone.fire();
      expect(c.inShade, unorderedEquals([keyKept, keyFailing]));
      expect(c.pending, isEmpty);
    });
  });

  group('$_field44 $_field45 A closing stops three timers and EVERY save '
      'succeeds: beforeClosing takes off the alert of the timer stopped '
      'BEFORE its end only; the alerts of the timers past their end stay '
      'until the closing is written (the review of round K21b, S2)', () {
    test('R35 stopped before its end; R37 past its end, its alert LATE '
        '(still pending); R46 past its end, its alert rang (in the shade): '
        'ONE cancel, for R35; R37 still rings once; R46 stays in the '
        'shade', () async {
      final c = await _Case.open();
      final len35 = await c.timerOf(r35);
      final len37 = await c.timerOf(r37);
      final len46 = await c.timerOf(r46);
      // INVENTED: R37 and R46 one second before their end when the join
      // asks the alerts; R35 started one second before.
      final start35 = _asked.subtract(const Duration(seconds: 1));
      final start37 = _asked
          .subtract(len37.length)
          .add(const Duration(seconds: 1));
      final start46 = _asked
          .subtract(len46.length)
          .add(const Duration(seconds: 1));
      await c.start(r35, start35);
      await c.start(r37, start37);
      await c.start(r46, start46);
      await c.settle();
      final key35 = await c.keyOf(r35);
      final key37 = await c.keyOf(r37);
      final key46 = await c.keyOf(r46);
      expect(c.pending, unorderedEquals([key35, key37, key46]));
      // INVENTED: the phone rings R46 at its end; the alarm of R37 is late
      // (the phone has not fired it yet).
      final end46 = start46.add(len46.length);
      final end37 = start37.add(len37.length);
      expect(end37, end46, reason: 'both started their length before');
      c.clock.at = exactMomentOf(end46);
      c.phone.fireOne(StartedTimerAlerts.keyOf(await c.numberOf(r46))!);
      expect(c.inShade, [key46]);
      expect(c.pending, unorderedEquals([key35, key37]));
      // INVENTED: the closing one second past both ends, before the screen
      // wrote them.
      c.clock.at = end46.add(const Duration(seconds: 1));
      expect(c.clock.at.difference(start35), lessThan(len35.length));
      c.recorded.calls.clear();
      await c.join.beforeClosing();
      expect(
        (await c.recordOf(r35)).held,
        allOf(isNotNull, lessThan(len35.length)),
      );
      expect((await c.recordOf(r37)).held, len37.length);
      expect((await c.recordOf(r46)).held, len46.length);
      // ONE cancel reaches the phone, for R35, stopped before its end.
      expect(c.writes, ['cancel $key35']);
      expect(c.inShade, [key46], reason: 'R46 stays in the shade');
      expect(c.pending, [key37], reason: 'the late alert of R37 stays');
      // The closing not written (an abort that fails, or the diver back
      // from the final confirmation): the join of the screen runs again,
      // and nothing more reaches the phone.
      c.recorded.calls.clear();
      await c.settle();
      expect(c.writes, isEmpty);
      // The late alert of R37 rings once; R35 never; R46 not again.
      c.phone.fire();
      c.phone.fire();
      expect(c.inShade, unorderedEquals([key46, key37]));
      expect(c.pending, isEmpty);
    });
  });
}
