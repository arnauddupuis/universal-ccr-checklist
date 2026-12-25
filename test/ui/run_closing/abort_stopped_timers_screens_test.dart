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

// FU11 of docs/step-7/questions-for-arnaud.md (line 95), "A timer stopped
// by an abort", through the screens: "Is that what the record of an aborted
// checklist should say: a) yes, as today; b) the time held is recorded,
// with no warning for a timer that the abort stopped." His words of
// 2026-12-25 (line 97): "b (the checklist was aborted, so we don't know if
// the timed check would have completed. The fact that the diver abort the
// checklist is a strong indication that he knows that his CCR is not safe
// to dive)." Decision D130 (e), round E.
//
// Driven through the screens of the application (RunRoutes.openRun, the
// menu of the bar, the abort dialog, the big button and the final
// confirmation) on the REAL runs repository over a database seeded from the
// SHIPPED files (test/data/repositories/runs_repository_support.dart): the
// timed rows R35 (the negative check), R37 (the positive check) and R46
// (the pre-breathe) of the Sidewinder list, their durations read from the
// view. What the record of each abort carries, in each case:
// - the timers that the abort confirmed from the bar stopped: their time
//   held, no warning that the test was stopped before its duration;
// - a timer that the diver stopped himself before: its warning
//   (REQUIREMENTS.md, line 92), unchanged;
// - an abort that failed after the timers were stopped, touched again in
//   the SAME dialog: no warning (the dialog remembers the steps it stopped);
// - the same, but the diver went back to the checklist and aborted from a
//   NEW dialog: the warning is recorded (nothing stores "stopped by an
//   abort": the limit, decision D130 (e));
// - the big button stopped the timer ("A timer is running"), then the
//   diver aborted from the final confirmation: the warning is recorded
//   (FU11 was not asked of the big button: the check of the readings,
//   "Readings that would be wider than his words").
// A second part, on the fake runs repository, holds what the dialog asks
// of the repository.
//
// TEST FIXTURES, INVENTED: the starts of the timers, the times held, the
// failures of an abort, and what runs_repository_support.dart names as
// invented.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_join.dart'
    show RunTimersNotSaved;
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/run_closing_menu.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../data/repositories/runs_repository_support.dart';
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/real_sidewinder_reads.dart' show changedAt;
import '../run/run_fixtures.dart' show fixtureRunId;
import 'closing_fixtures.dart'
    show
        FakeTimerAlerts,
        closings,
        completableView,
        en,
        fakeRunsWith,
        homeOf,
        startClosing,
        touch,
        touchMenu;

/// FIELD-57, REQUIREMENTS.md line 92.
const String _field57 =
    'A timed test stopped before its duration is recorded and is a warning; '
    'this includes the pre-breathe.';

/// FIELD-45, REQUIREMENTS.md line 92.
const String _field45 = 'The time a test was really held is recorded.';

/// The data of the application with the REAL runs repository [real].
final class _RealData extends FixedApplicationData {
  _RealData(this.real);

  final RunsRepository real;

  @override
  Future<RunsRepository> runs() async => real;
}

/// The real repository of [fx]; each run it gives the screens last changed
/// now (as in test/completion/outcomes_test.dart: no offer to redo the
/// positive check). While [failAbort] is set, an abort fails before it
/// reaches the database (TEST FIXTURE: a write that fails).
final class _Real extends DatabaseRunsRepository {
  _Real(RunsFixture fx) : super(database: fx.store, content: fx.content);

  bool failAbort = false;

  @override
  Future<RunRead> run(int runId) async {
    final read = await super.run(runId);
    return read is RunOpened ? RunOpened(changedAt(read, systemNow())) : read;
  }

  @override
  Future<AbortOutcome> abort(int runId, {String? reason}) {
    if (failAbort) {
      return Future.error(StateError('INVENTED failure of an abort'));
    }
    return super.abort(runId, reason: reason);
  }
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

/// One run of the shipped Sidewinder list on its run screen.
final class _Case {
  _Case(this.fx, this.runs, this.id);

  final RunsFixture fx;
  final _Real runs;
  final int id;
}

/// Opens a run whose timers of [running] started five seconds ago and run,
/// and whose timers of [stoppedByTheDiver] were stopped by the diver half
/// way (their time held saved), on its run screen.
Future<_Case> _start(
  WidgetTester tester, {
  required List<String> running,
  List<String> stoppedByTheDiver = const [],
}) async {
  final fx = (await tester.runAsync(RunsFixture.open))!;
  await tester.runAsync(
    () => fx.store.setMeasurementSystem(db.MeasurementSystem.metric),
  );
  final id = (await tester.runAsync(fx.start))!;
  final now = DateTime.now().toUtc();
  await tester.runAsync(() async {
    final opened = await fx.view(id);
    for (final row in running) {
      expect(
        await fx.runs.saveTimer(
          id,
          row,
          startedAt: now.subtract(const Duration(seconds: 5)),
          held: null,
        ),
        const Saved(),
      );
    }
    for (final row in stoppedByTheDiver) {
      final length = (rowOf(opened, row).timed!.timer as TimedRow).length;
      expect(
        await fx.runs.saveTimer(
          id,
          row,
          startedAt: now.subtract(length ~/ 2),
          held: length ~/ 2,
        ),
        const Saved(),
      );
    }
  });
  final runs = _Real(fx);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await _settle(tester);
    await tester.runAsync(fx.store.close);
  });
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: _RealData(runs),
    clock: () => DateTime(2026, 12, 7, 10),
    timerAlerts: FakeTimerAlerts(),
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
    until: () => find.byKey(const Key('closingComplete')).evaluate().isNotEmpty,
  );
  return _Case(fx, runs, id);
}

/// Opens the abort from the menu of the bar when its dialog is not shown,
/// and confirms it, until [until].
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

/// The steps of the warnings "stopped before its duration" recorded for the
/// run of [c], in the order they were recorded.
Future<List<String>> _stoppedEarly(WidgetTester tester, _Case c) =>
    _ask(tester, () async {
      final steps = {
        for (final a in await c.fx.store.answersOf(c.id)) a.id: a.stepKey,
      };
      return [
        for (final w in await c.fx.store.warningsOf(c.id))
          if (w.cause == WarningCause.timedTestStopped.wire) steps[w.answerId]!,
      ];
    });

/// The status of the run of [c], and the time held of each of [rows].
Future<(db.RunStatus, Map<String, Duration?>)> _stored(
  WidgetTester tester,
  _Case c,
  List<String> rows,
) => _ask(tester, () async {
  final held = {
    for (final a in await c.fx.store.answersOf(c.id)) a.stepKey: a.held,
  };
  return (
    (await c.fx.store.run(c.id))!.status,
    {for (final r in rows) r: held[r]},
  );
});

/// The keys of the dialog and the menu.
const Key _abortConfirm = Key('closingAbortConfirm');
const Key _menuAbort = Key('closingMenuAbort');

/// Puts the menu of the bar of the fake run [fixtureRunId] on a page above
/// the home screen, with [beforeClosing] and [beforeAbort].
Future<void> _pumpMenu(
  WidgetTester tester,
  Future<void> Function() beforeClosing, {
  BeforeAbort? beforeAbort,
}) async {
  unawaited(
    Navigator.of(homeOf(tester)).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            actions: [
              RunClosingMenu(
                runId: fixtureRunId,
                beforeClosing: beforeClosing,
                beforeAbort: beforeAbort,
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('on the real repository and the shipped Sidewinder list', () {
    testWidgets('FU11 (his answer "b"), FIELD-45, line 92: "$_field45": the '
        'abort confirmed from the bar while the negative check, the positive '
        'check and the pre-breathe run stops them; the record holds the time '
        'held of each and NO warning that the test was stopped before its '
        'duration', (tester) async {
      final c = await _start(tester, running: [r35, r37, r46]);
      await _abort(tester, until: () => _shown(UnitScreen));
      expect(find.byType(UnitScreen), findsOneWidget);
      final (status, held) = await _stored(tester, c, [r35, r37, r46]);
      expect(status, db.RunStatus.aborted);
      expect(held.values, everyElement(isNotNull), reason: '$held');
      expect(await _stoppedEarly(tester, c), isEmpty);
      expect(await _ask(tester, () => c.fx.store.verifyRunHash(c.id)), isNull);
    });

    testWidgets('FU11 and FIELD-57, line 92: "$_field57" A timer that THE '
        'DIVER stopped himself before the abort (R46) keeps its warning; the '
        'one the abort stopped (R35) has none', (tester) async {
      final c = await _start(tester, running: [r35], stoppedByTheDiver: [r46]);
      await _abort(tester, until: () => _shown(UnitScreen));
      final (status, held) = await _stored(tester, c, [r35, r46]);
      expect(status, db.RunStatus.aborted);
      expect(held.values, everyElement(isNotNull));
      expect(await _stoppedEarly(tester, c), [r46]);
    });

    testWidgets('FU11: an abort that FAILS after the timers were stopped '
        '(TX686), touched again in the SAME dialog: the dialog remembers the '
        'timer it stopped, and the record has no warning for it', (
      tester,
    ) async {
      final c = await _start(tester, running: [r35]);
      c.runs.failAbort = true;
      await _abort(tester, until: () => _says(en.closingNotSavedTimersStopped));
      expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
      final (status, held) = await _stored(tester, c, [r35]);
      expect(status, db.RunStatus.inProgress);
      expect(held[r35], isNotNull, reason: 'the abort stopped it');
      c.runs.failAbort = false;
      await _abort(tester, until: () => _shown(UnitScreen));
      expect((await _stored(tester, c, [r35])).$1, db.RunStatus.aborted);
      expect(await _stoppedEarly(tester, c), isEmpty);
    });

    testWidgets('FU11, THE LIMIT: an abort that fails after the timers were '
        'stopped, then "Back to the checklist" and an abort from a NEW '
        'dialog: nothing stored says that the abort stopped the timer, so '
        'its warning is recorded (line 92)', (tester) async {
      final c = await _start(tester, running: [r35]);
      c.runs.failAbort = true;
      await _abort(tester, until: () => _says(en.closingNotSavedTimersStopped));
      await _touch(
        tester,
        find.byKey(const Key('closingAbortBack')),
        until: () => !_shown(AbortDialog),
      );
      expect(find.byType(RunScreen), findsOneWidget);
      c.runs.failAbort = false;
      await _abort(tester, until: () => _shown(UnitScreen));
      expect((await _stored(tester, c, [r35])).$1, db.RunStatus.aborted);
      expect(await _stoppedEarly(tester, c), [r35]);
    });

    testWidgets('FU11 was asked of the abort only: the BIG BUTTON stops the '
        'running timer ("A timer is running", then "Stop the timer and '
        'continue"), and the abort from the final confirmation records its '
        'warning, as before this round', (tester) async {
      final c = await _start(tester, running: [r35]);
      await _touch(
        tester,
        find.byKey(const Key('closingComplete')),
        until: () => _shown(RunningTimersDialog),
      );
      await _touch(
        tester,
        find.byKey(const Key('closingTimersStop')),
        until: () =>
            _shown(RunConfirmationScreen) &&
            find.byKey(const Key('closingAbortOpen')).evaluate().isNotEmpty,
      );
      await _touch(
        tester,
        find.byKey(const Key('closingAbortOpen')).first,
        until: () => _shown(AbortDialog),
      );
      await _touch(
        tester,
        find.byKey(_abortConfirm),
        until: () => _shown(UnitScreen),
      );
      final (status, held) = await _stored(tester, c, [r35]);
      expect(status, db.RunStatus.aborted);
      expect(held[r35], isNotNull);
      expect(await _stoppedEarly(tester, c), [r35]);
    });
  });

  group('what the dialog asks of the repository (fake runs)', () {
    testWidgets('FU11: given beforeAbort, the dialog calls it in place of '
        'beforeClosing and aborts with the steps it stopped', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startClosing(tester, runs);
      final order = <String>[];
      await _pumpMenu(
        tester,
        () async => order.add('beforeClosing'),
        beforeAbort: () async {
          order.add('beforeAbort');
          return {'fixture.R35'};
        },
      );
      await touchMenu(tester, _menuAbort);
      await touch(tester, _abortConfirm);
      expect(order, ['beforeAbort']);
      expect(runs.abortStops, [
        {'fixture.R35'},
      ]);
      expect(closings(runs), ['abort(41, null)']);
    });

    testWidgets('FU11: with no timer stopped (beforeAbort gives none), or '
        'with no beforeAbort, the plain abort is asked, as before', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView());
      await startClosing(tester, runs);
      await _pumpMenu(tester, () async {}, beforeAbort: () async => {});
      await touchMenu(tester, _menuAbort);
      await touch(tester, _abortConfirm);
      expect(runs.abortStops, isEmpty);
      expect(closings(runs), ['abort(41, null)']);
    });

    testWidgets('FU11: the steps are remembered across the touches of ONE '
        'dialog: a save that partly failed (the steps it saved), then an '
        'abort that failed, then a touch that stops nothing: the abort that '
        'is written is asked with every step stopped', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startClosing(tester, runs);
      var touches = 0;
      await _pumpMenu(
        tester,
        () async {},
        beforeAbort: () async {
          touches++;
          if (touches == 1) {
            throw RunTimersNotSaved(
              ['fixture.R46'],
              savedStepKeys: ['fixture.R35'],
            );
          }
          return touches == 2 ? {'fixture.R46'} : <String>{};
        },
      );
      await touchMenu(tester, _menuAbort);
      await touch(tester, _abortConfirm);
      expect(closings(runs), isEmpty, reason: 'nothing aborted');
      runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
      await touch(tester, _abortConfirm);
      expect(runs.abortStops, [
        {'fixture.R35', 'fixture.R46'},
      ]);
      runs.failures.clear();
      await touch(tester, _abortConfirm);
      expect(touches, 3);
      expect(runs.abortStops, [
        {'fixture.R35', 'fixture.R46'},
        {'fixture.R35', 'fixture.R46'},
      ]);
      expect(closings(runs), hasLength(2));
    });
  });
}
