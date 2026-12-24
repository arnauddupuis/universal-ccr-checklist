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

// A CLOSING WHOSE SAVES PARTLY FAIL (round K21; the corrections review of the
// texts wave, S6; the report of round K20, "For the main session"): two
// timers run, the closing (the abort confirmed from the menu of the bar, or
// the big button) stops both, the save of the first succeeds and the save
// of the second fails. The first timer IS stopped, its time held saved: its
// alert must go, or the phone alerts for a timer the screen shows stopped
// (the join leaves it: this process asked for it). The second still runs:
// its alert stays, and rings once at its end.
//
// What the dialog and the big button say (round K21b; the review of round
// K21, S2 and S3): when no save succeeded, TX611 (closingTimersNotSaved,
// "nothing was closed"); when one succeeded and another failed, TX687
// (closingTimersPartlySaved), as TX611 does not say that a timer was
// stopped; and once a touch of the abort dialog stopped a timer, a later
// failure of the same dialog never says "Nothing changed" (TX607).
//
// Driven through the screens of the application (RunRoutes.openRun, the
// menu of the bar, the dialog, the big button) on the REAL runs repository
// over a database seeded from the shipped files
// (test/data/repositories/runs_repository_support.dart), with the REAL
// wiring of the timer alerts (StartedTimerAlerts) over the fake phone
// (FakeNotifications, every call recorded).
//
// The two timed rows are R35 and R46 of the shipped Sidewinder list: their
// durations come from the generated files and are read from the view, never
// typed here.
//
// TEST FIXTURES, INVENTED: the starts of the timers, the failure of the
// save, and what runs_repository_support.dart names as invented.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../data/repositories/runs_repository_support.dart';
import '../../reminders/support.dart' show RecordingNotifications;
import '../../support/app_fixtures.dart';
import '../run/real_sidewinder_reads.dart' show changedAt;
import 'closing_fixtures.dart' show en;

/// FIELD-44, REQUIREMENTS.md, line 92, "End of a timer".
const String _field44 =
    'FIELD-44, REQUIREMENTS.md, line 92: "The phone also alerts when the '
    'application is in the background or the phone is locked."';

/// FIELD-45, REQUIREMENTS.md, line 92.
const String _field45 =
    'FIELD-45, REQUIREMENTS.md, line 92: "The time a test was really held is '
    'recorded."';

/// The data of the application with the REAL runs repository [real].
final class _RealData extends FixedApplicationData {
  _RealData(this.real);

  final RunsRepository real;

  @override
  Future<RunsRepository> runs() async => real;
}

/// The real repository of [fx] whose save of the time held of the step
/// [failing] (and of each step of [alsoFailing]) fails (TEST FIXTURE: a
/// write that fails), every save of a time held written down; each run it
/// gives the screens last changed now (as in
/// test/completion/outcomes_test.dart: no offer to redo the positive check).
/// While [failReads] is set, a read of the run fails, and while [failAbort]
/// is set, an abort fails (TEST FIXTURES too).
final class _Failing extends DatabaseRunsRepository {
  _Failing(RunsFixture fx) : super(database: fx.store, content: fx.content);

  /// The step whose save of a time held fails, or null.
  String? failing;

  /// The other steps whose save of a time held fails.
  final Set<String> alsoFailing = {};

  /// Whether a read of the run fails.
  bool failReads = false;

  /// How many reads of the run failed.
  int readsFailed = 0;

  /// Whether an abort fails.
  bool failAbort = false;

  /// How many aborts failed.
  int abortsFailed = 0;

  /// Every save of a timer WITH a time held asked: its step, and whether it
  /// reached the database.
  final List<(String, bool)> heldSaves = [];

  @override
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) {
    if (held != null) {
      final fails = stepKey == failing || alsoFailing.contains(stepKey);
      heldSaves.add((stepKey, !fails));
      if (fails) return Future.error(StateError('INVENTED failure'));
    }
    return super.saveTimer(runId, stepKey, startedAt: startedAt, held: held);
  }

  @override
  Future<RunRead> run(int runId) async {
    if (failReads) {
      readsFailed++;
      throw StateError('INVENTED failure of a read');
    }
    final read = await super.run(runId);
    return read is RunOpened ? RunOpened(changedAt(read, systemNow())) : read;
  }

  @override
  Future<AbortOutcome> abort(int runId, {String? reason}) {
    if (failAbort) {
      abortsFailed++;
      return Future.error(StateError('INVENTED failure of an abort'));
    }
    return super.abort(runId, reason: reason);
  }
}

/// The clock of the fake phone and of the wiring: the clock of the machine
/// (the run screen times its timers on it: `RunRoutes.runScreenOf`) until a
/// test sets it, to let an alarm ring.
final class _PhoneClock {
  DateTime? at;

  DateTime call() => at ?? DateTime.now().toUtc();
}

/// One run of the shipped Sidewinder list, its timers of R35 and R46
/// started five seconds ago, opened on its run screen through the routes of
/// the application, with the real wiring of the alerts.
final class _Case {
  _Case(this.fx, this.runs, this.id, this.phone, this.recorded, this.clock);

  final RunsFixture fx;
  final _Failing runs;
  final int id;
  final FakeNotifications phone;
  final RecordingNotifications recorded;
  final _PhoneClock clock;

  int keyOf(String row) => StartedTimerAlerts.keyOf(numbers[row]!)!.value;

  /// The numbers of the rows, from the view.
  final Map<String, int> numbers = {};

  /// When each timer ends, from the view.
  final Map<String, DateTime> ends = {};

  /// The keys of the alerts pending on the phone.
  List<int> get pending => [
    for (final n in phone.scheduledExact) n.content.key.value,
  ];

  /// How many times the alert of [row] was shown.
  int shownOf(String row) =>
      phone.shown.where((c) => c.key.value == keyOf(row)).length;

  /// The calls that change what the phone holds.
  List<String> get writes => [
    for (final c in recorded.calls)
      if (c.startsWith('cancel') || c.startsWith('schedule')) c,
  ];
}

/// Lets the database answer: real time passes between the frames until
/// [until] holds (or for a number of frames).
Future<void> _settle(WidgetTester tester, {bool Function()? until}) async {
  for (var i = 0; i < 300; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (until == null ? i >= 15 : until()) return;
  }
}

Future<void> _touch(
  WidgetTester tester,
  Finder finder, {
  bool Function()? until,
}) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester, until: until);
}

bool _shown(Type type) => find.byType(type).evaluate().isNotEmpty;

bool _says(String text) => find.text(text).evaluate().isNotEmpty;

/// What [ask] gives, asked in the zone of the test while the database
/// answers between the frames.
Future<T> _ask<T>(WidgetTester tester, Future<T> Function() ask) async {
  T? got;
  var done = false;
  unawaited(
    ask().then((value) {
      got = value;
      done = true;
    }),
  );
  await _settle(tester, until: () => done);
  expect(done, isTrue);
  return got as T;
}

Future<RunView> _view(WidgetTester tester, _Case c) async =>
    switch (await _ask(tester, () => c.fx.runs.run(c.id))) {
      RunOpened(:final view) => view,
      final other => fail('not opened: $other'),
    };

TimerRecord _record(RunView view, String row) =>
    view.rows.singleWhere((r) => r.key == row).timed!.record;

/// [r46EndsIn], when given: R46 is started so that its end comes that long
/// after now (its duration read from the view), R35 five seconds ago.
Future<_Case> _start(WidgetTester tester, {Duration? r46EndsIn}) async {
  final fx = (await tester.runAsync(RunsFixture.open))!;
  await tester.runAsync(
    () => fx.store.setMeasurementSystem(db.MeasurementSystem.metric),
  );
  final id = (await tester.runAsync(fx.start))!;
  // INVENTED: both timers started five seconds ago (R46, when [r46EndsIn]
  // is given, so that it ends that long from now).
  final now = DateTime.now().toUtc();
  final started = now.subtract(const Duration(seconds: 5));
  await tester.runAsync(() async {
    final opened = await fx.view(id);
    for (final row in [r35, r46]) {
      final length =
          (opened.rows.singleWhere((r) => r.key == row).timed!.timer
                  as TimedRow)
              .length;
      final at = row == r46 && r46EndsIn != null
          ? now.subtract(length).add(r46EndsIn)
          : started;
      expect(
        await fx.runs.saveTimer(id, row, startedAt: at, held: null),
        const Saved(),
      );
    }
  });
  final clock = _PhoneClock();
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
  final runs = _Failing(fx);
  final c = _Case(fx, runs, id, phone, recorded, clock);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await _settle(tester);
    unawaited(alerts.stop());
    await tester.pump();
    await tester.runAsync(fx.store.close);
  });
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: _RealData(runs),
    clock: () => DateTime(2026, 12, 7, 10),
    timerAlerts: alerts,
    settle: false,
  );
  unawaited(
    RunRoutes.openRun(
      tester.element(find.byType(HomeScreen, skipOffstage: false)),
      id,
    ),
  );
  await _settle(
    tester,
    until: () =>
        find.byKey(const Key('closingComplete')).evaluate().isNotEmpty &&
        phone.scheduledExact.length == 2,
  );
  final view = await _view(tester, c);
  for (final row in [r35, r46]) {
    final r = view.rows.singleWhere((r) => r.key == row);
    c.numbers[row] = r.number!;
    c.ends[row] = _record(
      view,
      row,
    ).startedAt!.add((r.timed!.timer as TimedRow).length);
  }
  // The join of the opening asked the alert of each running timer.
  expect(c.pending, unorderedEquals([c.keyOf(r35), c.keyOf(r46)]));
  recorded.calls.clear();
  return c;
}

/// Opens the abort from the menu of the bar and confirms it, until [until].
Future<void> _abort(
  WidgetTester tester, {
  required bool Function() until,
}) async {
  if (!_shown(AbortDialog)) {
    await tester.tap(find.byKey(const Key('closingMenu')));
    await tester.pump();
    await _settle(
      tester,
      until: () =>
          find.byKey(const Key('closingMenuAbort')).evaluate().isNotEmpty,
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
  }
  await _touch(
    tester,
    find.byKey(const Key('closingAbortConfirm')),
    until: until,
  );
}

/// What the case holds right after the partial failure: R35 stopped, its
/// time held saved once, NO alert pending for it (its cancel reached the
/// phone); R46 still running, its alert untouched; the run in progress.
Future<void> _afterThePartialFailure(WidgetTester tester, _Case c) async {
  final view = await _view(tester, c);
  expect(view.head.state, RunState.inProgress);
  expect(_record(view, r35).held, isNotNull, reason: 'R35 is stopped');
  expect(_record(view, r46).held, isNull, reason: 'R46 still runs');
  expect(c.runs.heldSaves, unorderedEquals([(r35, true), (r46, false)]));
  expect(c.writes, ['cancel ${c.keyOf(r35)}']);
  expect(c.pending, [c.keyOf(r46)]);
}

/// R35 rings never; R46 rings ONCE, at its moment, never before.
void _onlyTheRunningOneRings(_Case c) {
  c.clock.at = exactMomentOf(c.ends[r35]!);
  c.phone.fire();
  expect(c.shownOf(r35), 0, reason: 'a timer shown stopped never alerts');
  c.clock.at = exactMomentOf(c.ends[r46]!)
      .subtract(const Duration(milliseconds: 1));
  c.phone.fire();
  expect(c.shownOf(r46), 0, reason: 'never before its moment');
  c.clock.at = exactMomentOf(c.ends[r46]!);
  c.phone.fire();
  c.phone.fire();
  expect(c.shownOf(r46), 1);
  expect(c.shownOf(r35), 0);
}

void main() {
  group('$_field44 $_field45 Two timers run; the closing stops both, the '
      'save of the first succeeds and the save of the second FAILS', () {
    testWidgets('the abort: TX687 (not closed, some stopped, one still '
        'runs), not TX611; the first is stopped '
        'with its time held saved once and NO alert pending for it; the '
        'second still runs, keeps its alert, and rings once at its end, the '
        'first never', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _abort(tester, until: () => _says(en.closingTimersPartlySaved));
      expect(find.text(en.closingTimersPartlySaved), findsOneWidget);
      expect(find.text(en.closingTimersNotSaved), findsNothing);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(find.text(en.closingNotSavedTimersStopped), findsNothing);
      await _afterThePartialFailure(tester, c);
      // Back to the checklist: nothing more reaches the phone.
      await _touch(
        tester,
        find.byKey(const Key('closingAbortBack')),
        until: () => !_shown(AbortDialog),
      );
      expect(find.byType(RunScreen), findsOneWidget);
      expect(c.writes, ['cancel ${c.keyOf(r35)}']);
      _onlyTheRunningOneRings(c);
    });

    testWidgets('the abort, then touched again with the save succeeding: '
        'aborted; the first keeps the ONE time held saved at the first touch, '
        'the second is stopped with its own; no alert is left, nothing '
        'rings', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _abort(tester, until: () => _says(en.closingTimersPartlySaved));
      await _afterThePartialFailure(tester, c);
      final first = _record(await _view(tester, c), r35);
      c.runs.failing = null;
      await _abort(tester, until: () => _shown(UnitScreen));
      expect(find.byType(UnitScreen), findsOneWidget);
      final view = await _view(tester, c);
      expect(view.head.state, RunState.aborted);
      expect(_record(view, r35), first);
      expect(_record(view, r46).held, isNotNull);
      expect(
        c.runs.heldSaves,
        unorderedEquals([(r35, true), (r46, false), (r46, true)]),
      );
      expect(c.pending, isEmpty);
      c.clock.at = exactMomentOf(c.ends[r46]!).add(const Duration(seconds: 1));
      c.phone.fire();
      expect(c.phone.shown, isEmpty);
    });

    testWidgets('the big button ("Stop the timer and continue"): TX687 under '
        'it, not TX611, the final confirmation not opened; the first is '
        'stopped and its '
        'alert gone; the second still runs, keeps its alert, and rings once '
        'at its end', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _touch(
        tester,
        find.byKey(const Key('closingComplete')),
        until: () => _shown(RunningTimersDialog),
      );
      await _touch(
        tester,
        find.byKey(const Key('closingTimersStop')),
        until: () => _says(en.closingTimersPartlySaved),
      );
      expect(find.text(en.closingTimersPartlySaved), findsOneWidget);
      expect(find.text(en.closingTimersNotSaved), findsNothing);
      expect(find.byType(RunConfirmationScreen), findsNothing);
      await _afterThePartialFailure(tester, c);
      _onlyTheRunningOneRings(c);
    });
  });

  group('$_field44 $_field45 What the abort dialog and the big button say '
      'when the saves of the timers fail (round K21b; the review of round '
      'K21, S2 and S3)', () {
    /// The case right after a closing whose saves ALL failed: nothing
    /// stopped, nothing cancelled, both timers still run with their alert.
    Future<void> nothingStopped(WidgetTester tester, _Case c) async {
      final view = await _view(tester, c);
      expect(view.head.state, RunState.inProgress);
      expect(_record(view, r35).held, isNull);
      expect(_record(view, r46).held, isNull);
      expect(c.writes, isEmpty);
      expect(c.pending, unorderedEquals([c.keyOf(r35), c.keyOf(r46)]));
    }

    testWidgets('the abort, NO save succeeding (both fail): TX611, whose '
        'sentence is then true (no timer stopped, nothing closed), never '
        'TX687; nothing is cancelled', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r35;
      c.runs.alsoFailing.add(r46);
      await _abort(tester, until: () => _says(en.closingTimersNotSaved));
      expect(find.text(en.closingTimersNotSaved), findsOneWidget);
      expect(find.text(en.closingTimersPartlySaved), findsNothing);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(c.runs.heldSaves, unorderedEquals([(r35, false), (r46, false)]));
      await nothingStopped(tester, c);
    });

    testWidgets('the big button, NO save succeeding (both fail): TX611 under '
        'it, never TX687; nothing is cancelled', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r35;
      c.runs.alsoFailing.add(r46);
      await _touch(
        tester,
        find.byKey(const Key('closingComplete')),
        until: () => _shown(RunningTimersDialog),
      );
      await _touch(
        tester,
        find.byKey(const Key('closingTimersStop')),
        until: () => _says(en.closingTimersNotSaved),
      );
      expect(find.text(en.closingTimersNotSaved), findsOneWidget);
      expect(find.text(en.closingTimersPartlySaved), findsNothing);
      expect(find.byType(RunConfirmationScreen), findsNothing);
      await nothingStopped(tester, c);
    });

    testWidgets('the abort after a partial failure, touched again while the '
        'checklist cannot be read: TX687 again (R46 still runs), never '
        '"Nothing changed" (TX607); nothing more reaches the phone', (
      tester,
    ) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _abort(tester, until: () => _says(en.closingTimersPartlySaved));
      await _afterThePartialFailure(tester, c);
      c.runs.failReads = true;
      await _abort(
        tester,
        until: () =>
            c.runs.readsFailed >= 2 &&
            (_says(en.closingTimersPartlySaved) || _says(en.closingNotSaved)),
      );
      c.runs.failReads = false;
      expect(c.runs.readsFailed, greaterThanOrEqualTo(2));
      expect(find.text(en.closingTimersPartlySaved), findsOneWidget);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(find.text(en.closingNotSavedTimersStopped), findsNothing);
      expect(find.text(en.closingTimersNotSaved), findsNothing);
      await _afterThePartialFailure(tester, c);
    });

    testWidgets('the abort after a partial failure, touched again when the '
        'save fails AGAIN and none succeeds: TX687 (R35 stopped by the first '
        'touch, R46 still runs), never TX611', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _abort(tester, until: () => _says(en.closingTimersPartlySaved));
      await _afterThePartialFailure(tester, c);
      await _abort(
        tester,
        until: () =>
            c.runs.heldSaves.length == 3 &&
            (_says(en.closingTimersPartlySaved) ||
                _says(en.closingTimersNotSaved)),
      );
      expect(
        c.runs.heldSaves,
        unorderedEquals([(r35, true), (r46, false), (r46, false)]),
      );
      expect(find.text(en.closingTimersPartlySaved), findsOneWidget);
      expect(find.text(en.closingTimersNotSaved), findsNothing);
      expect(c.writes, ['cancel ${c.keyOf(r35)}']);
    });

    testWidgets('the abort after a partial failure; R46 then reaches its end '
        'and its end is written (as the part of its row writes it); touched '
        'again, nothing is left to stop and the ABORT fails: TX686 (the '
        'timers that ran are stopped), never "Nothing changed" (TX607)', (
      tester,
    ) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _abort(tester, until: () => _says(en.closingTimersPartlySaved));
      await _afterThePartialFailure(tester, c);
      final view = await _view(tester, c);
      final record = _record(view, r46);
      final timed =
          view.rows.singleWhere((r) => r.key == r46).timed!.timer as TimedRow;
      // TEST FIXTURE: the end of R46 written as `settleTimer` gives it.
      expect(
        await _ask(
          tester,
          () => c.fx.runs.saveTimer(
            c.id,
            r46,
            startedAt: record.startedAt!,
            held: timed.length,
          ),
        ),
        const Saved(),
      );
      c.runs.failing = null;
      c.runs.failAbort = true;
      await _abort(
        tester,
        until: () =>
            c.runs.abortsFailed == 1 &&
            (_says(en.closingNotSavedTimersStopped) ||
                _says(en.closingNotSaved) ||
                _says(en.closingTimersPartlySaved)) &&
            find.text(en.closingWorking).evaluate().isEmpty,
      );
      expect(c.runs.abortsFailed, 1);
      expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(find.text(en.closingTimersPartlySaved), findsNothing);
      final after = await _view(tester, c);
      expect(after.head.state, RunState.inProgress);
      // Nothing more was saved or cancelled: R46's alert, of a timer that
      // reached its end, stays.
      expect(c.runs.heldSaves, unorderedEquals([(r35, true), (r46, false)]));
      expect(c.writes, ['cancel ${c.keyOf(r35)}']);
      expect(c.pending, [c.keyOf(r46)]);
    });

    testWidgets('the big button after a partial failure, touched again with '
        'the save succeeding: the final confirmation opens; R35 keeps its '
        'ONE time held, R46 is stopped; no alert is left', (tester) async {
      final c = await _start(tester);
      c.runs.failing = r46;
      await _touch(
        tester,
        find.byKey(const Key('closingComplete')),
        until: () => _shown(RunningTimersDialog),
      );
      await _touch(
        tester,
        find.byKey(const Key('closingTimersStop')),
        until: () => _says(en.closingTimersPartlySaved),
      );
      await _afterThePartialFailure(tester, c);
      final first = _record(await _view(tester, c), r35);
      c.runs.failing = null;
      await _touch(
        tester,
        find.byKey(const Key('closingComplete')),
        until: () => _shown(RunningTimersDialog),
      );
      await _touch(
        tester,
        find.byKey(const Key('closingTimersStop')),
        until: () => _shown(RunConfirmationScreen),
      );
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      final view = await _view(tester, c);
      expect(view.head.state, RunState.inProgress);
      expect(_record(view, r35), first);
      expect(_record(view, r46).held, isNotNull);
      expect(c.pending, isEmpty);
    });
  });

  group('$_field44 $_field45 The saves of R46 fail and R46 passes its end '
      'BEFORE the closing (the review of round K21b, M1, its probe UP5)', () {
    testWidgets('the abort: R35 is saved and R46 is not; TX687, never TX611; '
        'R46 still shows that its time is reached, its time held is not '
        'changed, its alert stays; R35 is stopped and its alert gone', (
      tester,
    ) async {
      // INVENTED: R46 ends eight seconds after it is opened.
      final c = await _start(tester, r46EndsIn: const Duration(seconds: 8));
      c.runs.failing = r46;
      // What the row of a timer past its end says, from the texts of the
      // application ("Time reached: {time}.", without its time).
      final reached = en.timerReached('\u0000').split('\u0000').first;
      expect(reached, isNotEmpty);
      Finder reachedRow() => find.textContaining(reached, skipOffstage: false);
      // Real time passes until R46 is past its end on the screen, and the
      // screen's own write of its end has failed.
      for (var i = 0; i < 300; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 200));
        if (reachedRow().evaluate().isNotEmpty &&
            c.runs.heldSaves.contains((r46, false))) {
          break;
        }
      }
      expect(reachedRow(), findsOneWidget);
      expect(c.runs.heldSaves, contains((r46, false)));
      expect(c.runs.heldSaves, isNot(contains((r46, true))));
      expect(_record(await _view(tester, c), r46).held, isNull);
      final savesBefore = c.runs.heldSaves.length;
      c.recorded.calls.clear();

      await _abort(
        tester,
        until: () =>
            _says(en.closingTimersPartlySaved) ||
            _says(en.closingTimersNotSaved),
      );
      expect(find.text(en.closingTimersPartlySaved), findsOneWidget);
      expect(find.text(en.closingTimersNotSaved), findsNothing);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(find.text(en.closingNotSavedTimersStopped), findsNothing);
      // The closing saved R35 once and failed to write the end of R46
      // (the screen may also try it again: every such write failed).
      final closing = c.runs.heldSaves.sublist(savesBefore);
      expect(closing.where((s) => s == (r35, true)), hasLength(1));
      expect(closing, contains((r46, false)));
      expect(closing, everyElement(isIn([(r35, true), (r46, false)])));
      final view = await _view(tester, c);
      expect(view.head.state, RunState.inProgress);
      expect(_record(view, r35).held, isNotNull, reason: 'R35 is stopped');
      expect(
        _record(view, r46).held,
        isNull,
        reason: 'the time held of R46 is not changed',
      );
      // The row of R46, under the dialog, still shows its end.
      expect(reachedRow(), findsOneWidget);
      // R35, stopped before its end, loses its alert; R46, past its end,
      // keeps its own (decision D108 (c)).
      expect(c.writes, contains('cancel ${c.keyOf(r35)}'));
      expect(c.writes, isNot(contains('cancel ${c.keyOf(r46)}')));
      expect(c.pending, contains(c.keyOf(r46)));
      expect(c.pending, isNot(contains(c.keyOf(r35))));
    });
  });
}
