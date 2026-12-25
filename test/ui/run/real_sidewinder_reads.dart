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

// The views of a run of the SHIPPED Sidewinder list as the REAL runs
// repository gives them (task G of the trip build: the screen cases of the
// timers and of the worksheet, docs/step-7/reviews/m5/trip-build-plan.md,
// wave 3, G): a database file in a temporary folder, seeded from the files
// of assets/checklists/ (test/data/repositories/runs_repository_support.dart),
// a run started on it, its timers and its worksheet readings saved through
// the repository, and the view read back. The screen cases then hand those
// views to the screen through the fake runs repository (a case cannot hold
// a database open across its frames), so what a case draws is what the
// repository gave: its rows, its timers, its worksheet table and its
// judgement. Built once per test process, then kept: the views are plain
// values.
//
// The run of the fixture was last changed when its database was filled, on
// the clock of the repository's fixture (runs_repository_support.dart), a
// day before the clock of the screen cases and further before the clock of
// the machine: a run screen given these views as they are would show the
// offer to redo the positive check (decision D86 (b)), on the clock of the
// machine, depending on its date. A test or a case of the run screen that
// is not about the offer gives the screen a view whose last change is the
// instant of the clock the screen is given ([changedAt]): no time has
// passed since, under the delay of the offer whatever the delay, so no box
// shows, whatever the date of the machine (decision D87 (3)).
//
// No domain value is typed here: every duration is the timer's of the view,
// every unit the column's. TEST FIXTURES, INVENTED: the instants (from the
// clock of the screen cases), the millivolt readings, the last change given
// by [changedAt], and what the repository's fixture names as invented (the
// unit, its cells, the day).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import '../../data/repositories/runs_repository_support.dart';
import '../screen_cases/screen_case.dart' show screenCaseNow;

/// The states of the timers and of the worksheet that the cases show.
enum RealRunState {
  /// No timer run; no reading typed.
  ready,

  /// The three timers running; every reading of the first and the third
  /// column typed (the second column then shows its dash and its line).
  running,

  /// The three timers at their end, recorded; one reading half typed.
  reached,

  /// The three timers stopped before their end, with what the rules say
  /// of it; one reading of oxygen far below the others (the linearity
  /// with its warning).
  stoppedShort,
}

/// TEST FIXTURE, INVENTED: a reading in air.
final ExactDecimal _air = ExactDecimal.parse('10.5');

/// TEST FIXTURE, INVENTED: a reading in oxygen close to the others.
final ExactDecimal _oxygen = ExactDecimal.parse('47.2');

/// TEST FIXTURE, INVENTED: a reading in oxygen far below the others.
final ExactDecimal _oxygenLow = ExactDecimal.parse('21.3');

/// TEST FIXTURE, INVENTED: a reading half typed.
const String _halfTyped = '9,';

Map<RealRunState, RunRead>? _kept;

/// The run of each [RealRunState], as the real repository reads it.
Future<Map<RealRunState, RunRead>> realSidewinderReads(
  WidgetTester tester,
) async {
  final kept = _kept;
  if (kept != null) return kept;
  final reads = (await tester.runAsync(_build))!;
  return _kept = reads;
}

Future<Map<RealRunState, RunRead>> _build() async {
  final fx = await RunsFixture.open();
  final now = screenCaseNow();
  final reads = <RealRunState, RunRead>{};
  for (final state in RealRunState.values) {
    final id = await fx.start();
    var view = await fx.view(id);
    for (final key in [r35, r37, r46]) {
      final timer = rowOf(view, key).timed!.timer as TimedRow;
      final TimerRecord? record = switch (state) {
        RealRunState.ready => null,
        // Started a second ago.
        RealRunState.running => startTimer(
          timer,
          TimerRecord.none,
          now.subtract(const Duration(seconds: 1)),
        ),
        // Started twice its duration ago, its end written.
        RealRunState.reached => settleTimer(
          timer,
          startTimer(timer, TimerRecord.none, now.subtract(timer.length * 2))!,
          now,
        ),
        // Started its duration ago, stopped half way.
        RealRunState.stoppedShort => stopTimer(
          timer,
          startTimer(timer, TimerRecord.none, now.subtract(timer.length))!,
          now.subtract(timer.length ~/ 2),
        ),
      };
      if (record == null) continue;
      expect(
        await fx.runs.saveTimer(
          id,
          key,
          startedAt: record.startedAt!,
          held: record.held,
        ),
        const Saved(),
      );
    }
    // A reading [number], or a text [typing] that is not yet a number.
    Future<void> type(
      String rowKey,
      String column,
      int p,
      ExactDecimal? number, {
      String? typing,
    }) async {
      final sheet = sheetOf(view, rowKey, w1);
      final spec = sheet.columns.singleWhere((c) => c.columnId == column).spec;
      expect(
        await fx.runs.saveNumber(
          id,
          typedSlot(sheet, column, p).target!,
          number: number,
          typedText: typing,
          typedIn: spec.unit,
        ),
        const Saved(),
      );
    }

    for (var p = 1; p <= fx.cells.length; p++) {
      switch (state) {
        case RealRunState.ready:
          break;
        case RealRunState.running:
          await type(r11, c1, p, _air);
          await type(r42, c3, p, _oxygen);
        case RealRunState.reached:
          // Half typed at the second position: a text that is not yet a
          // number (decision D61 (b)).
          if (p == 2) {
            await type(r11, c1, p, null, typing: _halfTyped);
          } else {
            await type(r11, c1, p, _air);
          }
        case RealRunState.stoppedShort:
          await type(r11, c1, p, _air);
          await type(r42, c3, p, p == fx.cells.length ? _oxygenLow : _oxygen);
      }
    }
    view = await fx.view(id);
    _expectShape(state, view);
    reads[state] = RunOpened(view);
    expect(await fx.runs.cancel(id), const RunCancelled());
  }
  return reads;
}

/// TEST FIXTURE: the view of [read] as the real repository gave it, with
/// its last change at [at]: the instant of the clock that the run screen is
/// given (the clock of the screen cases, or, for a screen opened by the
/// route, the clock of the phone at the opening), so that no time has
/// passed since the last change and the screen shows no offer to redo the
/// positive check (decision D87 (3)). Every other field of the view is the
/// repository's: a field that the copy forgot fails here.
RunView changedAt(RunRead read, DateTime at) {
  final view = (read as RunOpened).view;
  RunView withHead(RunHead head) => RunView(
    head: head,
    diverName: view.diverName,
    location: view.location,
    buddy: view.buddy,
    notes: view.notes,
    unitCellCount: view.unitCellCount,
    appTextsLanguage: view.appTextsLanguage,
    headers: view.headers,
    sections: view.sections,
    unplaced: view.unplaced,
    blockers: view.blockers,
    skippedAtCompletion: view.skippedAtCompletion,
    positiveChecks: view.positiveChecks,
  );
  expect(withHead(view.head), view, reason: 'the copy keeps every field');
  final head = view.head;
  return withHead(
    RunHead(
      runId: head.runId,
      unitId: head.unitId,
      unitName: head.unitName,
      state: head.state,
      date: head.date,
      time: head.time,
      listTitle: head.listTitle,
      listLanguage: head.listLanguage,
      lastChangedAt: at.toUtc(),
      abortReason: head.abortReason,
      howEntered: head.howEntered,
    ),
  );
}

/// The view of [state] holds what its case is meant to show, as the
/// repository judged it.
void _expectShape(RealRunState state, RunView view) {
  final onOxygen = [
    for (final w in warningsOf(view))
      if (w.place.valueKey == c3 || w.place.valueKey == c4) w,
  ];
  final timerWarnings = [
    for (final key in [r35, r37, r46]) ...rowOf(view, key).timed!.judgements,
  ];
  switch (state) {
    case RealRunState.ready:
      expect(timerWarnings, isEmpty);
      for (final key in [r35, r37, r46]) {
        expect(rowOf(view, key).timed!.record, TimerRecord.none);
      }
    case RealRunState.running:
      expect(onOxygen, isEmpty, reason: 'readings close to each other');
    case RealRunState.reached:
      expect(timerWarnings, isEmpty, reason: 'every end reached');
    case RealRunState.stoppedShort:
      expect(timerWarnings, isNotEmpty, reason: 'stopped before the end');
      expect(onOxygen, isNotEmpty, reason: 'the linearity is judged');
  }
}

/// The value V15 of row R22 of the shipped file, in hours and minutes.
const String _v15 = 'sidewinder.V15';

/// The views of the shipped Sidewinder list that the REAL repository gives
/// with the value V15 of row R22 (decision D91) holding each of: nothing
/// (null), a whole number of minutes (60, 63, 90), or the text of a duration
/// not complete yet ("1:75"); TEST FIXTURES, INVENTED. Each view is last
/// changed at the instant of the clock of the screen cases ([changedAt]).
/// Read once per test process.
Map<Object?, RunRead>? _keptWithV15;

Future<Map<Object?, RunRead>> realViewsWithV15(WidgetTester tester) async {
  final kept = _keptWithV15;
  if (kept != null) return kept;
  return _keptWithV15 = (await tester.runAsync(() async {
    final fx = await RunsFixture.open();
    final out = <Object?, RunRead>{};
    for (final stored in <Object?>[null, 60, 63, 90, '1:75']) {
      final id = await fx.start();
      final target = (await fx.view(id)).valueOf(_v15)!.slots.single.target!;
      if (stored != null) {
        expect(
          await fx.runs.saveHoursAndMinutes(
            id,
            target,
            minutes: stored is int ? stored : null,
            typedText: stored is String ? stored : null,
          ),
          const Saved(),
        );
      }
      out[stored] = RunOpened(
        changedAt(await fx.runs.run(id), screenCaseNow()),
      );
      expect(await fx.runs.cancel(id), const RunCancelled());
    }
    return out;
  }))!;
}
