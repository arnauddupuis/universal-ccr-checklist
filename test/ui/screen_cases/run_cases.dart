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

// The cases of the screen of a run (tasks S and G of the trip build)
// (test/ui/screen_cases/screen_case.dart says what a case is).
// - Task S: the data is INVENTED (test/ui/run/run_fixtures.dart): a run with
//   every row kind of the Sidewinder list, a warning of each level, an "at
//   least" and a "not judged"; the same run completed; a run that cannot be
//   read.
// - Task G, second part: a run started before Metric or Imperial was
//   chosen (decision D65 (f)), on the same INVENTED run.
// - Task G: the SHIPPED Sidewinder list as the REAL runs repository gives
//   it (test/ui/run/real_sidewinder_reads.dart), with the parts of M6 in the
//   slot, on the clock of the cases: each phase of the three timers (R35,
//   R37, R46) and each state of the worksheet at R11 and R42, by kind, the
//   first timer scrolled into view.
// - Wave 1, task B (decision D86 (b)): the SHIPPED Sidewinder list as the
//   REAL runs repository gives it, opened at the top on the clock of the
//   cases, later than the last change of the run by the delay of the
//   general rule GR3 or more: the box of the offer to redo the positive
//   check above the list.
// - Task K2 (wave 4): a warning box of each level under the fields of a
//   number, a text and a cell of a worksheet, on the INVENTED run
//   (docs/step-7/reviews/m5/wave-2-review-s-a11y.md, "Should" 5).
// - Task F of wave 2 (decision D91): the two fields of the value in hours
//   and minutes of row R22 of the SHIPPED Sidewinder list as the REAL runs
//   repository gives it, empty, holding a duration, and not a duration yet,
//   brought into view; on the INVENTED run, a value in hours and minutes
//   that cannot be read, and one read only in a completed run.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart' show RedoDelay;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/real_sidewinder_reads.dart';
import '../run/run_fixtures.dart';
import 'screen_case.dart';

/// TEST FIXTURE: the data of the application with the runs of [runs].
final class RunCaseData extends FixedApplicationData {
  /// The data that gives [runs].
  RunCaseData(FakeRunsRepository runs) : super(runs: runs);
}

/// TEST FIXTURE: the data holding [read] as the run [fixtureRunId].
RunCaseData Function() _data(RunRead read) =>
    () => RunCaseData(FakeRunsRepository()..runs[fixtureRunId] = read);

/// Opens the screen of the run [fixtureRunId] from the home screen.
Future<void> _open(WidgetTester tester) async {
  unawaited(
    RunRoutes.openRun(tester.element(find.byType(HomeScreen)), fixtureRunId),
  );
  await tester.pumpAndSettle();
}

/// TEST FIXTURE: the run with every row kind, a warning of each level, an
/// "at least" and a "not judged", a missing value, and states of each kind.
RunView judgedSidewinderShapedView({RunState state = RunState.inProgress}) {
  RunJudgementView at(WarningLevel level) =>
      RunWarningAt(fixtureWarning(level));
  return sidewinderShapedView(
    state: state,
    states: {
      'fixture.R8': AnswerState.failed,
      'fixture.R9': AnswerState.passed,
      'fixture.R13': AnswerState.passed,
      'fixture.R15': AnswerState.skipped,
    },
    blocks: {'fixture.V8': true},
    entries: {
      'fixture.V9': const RunEntryText('Fixture text typed'),
      'fixture.V8': const RunEntryTyping('9,'),
      'fixture.C1.1': RunEntryNumber(ExactDecimal.parse('10')),
    },
    judged: {
      'fixture.R8': [
        at(WarningLevel.info),
        at(WarningLevel.warning),
        at(WarningLevel.critical),
        RunWarningAtLeast(
          fixtureWarning(WarningLevel.warning),
          mayBeHigher: const [WaitsFor('fixture.Q1')],
        ),
        const RunNotJudged(
          NotJudged(
            place: RunPlace(stepKey: 'fixture.R8'),
            what: null,
            why: Because(NotJudgedReason.cellTypeUnknown),
          ),
        ),
      ],
    },
  );
}

/// TEST FIXTURE: the run with a warning of each level, an "at least" and a
/// "not judged" placed under the fields of a number (fixture.V8), of a text
/// (fixture.V9) and of a cell of the worksheet (fixture.C1.1), each holding
/// a value; every warning is INVENTED (run_fixtures.dart).
RunView _warnedFieldsView() {
  List<RunJudgementView> under(String stepKey) => [
    for (final level in WarningLevel.values)
      RunWarningAt(fixtureWarning(level, stepKey: stepKey)),
    RunWarningAtLeast(
      fixtureWarning(WarningLevel.warning, stepKey: stepKey),
      mayBeHigher: const [WaitsFor('fixture.Q1')],
    ),
    RunNotJudged(
      NotJudged(
        place: RunPlace(stepKey: stepKey),
        what: null,
        why: const WaitsFor('fixture.Q2'),
      ),
    ),
  ];
  return sidewinderShapedView(
    entries: {
      'fixture.V8': RunEntryNumber(ExactDecimal.parse('95')),
      'fixture.V9': const RunEntryText('Fixture text typed'),
      'fixture.C1.1': RunEntryNumber(ExactDecimal.parse('10')),
    },
    judged: {
      'fixture.V8': under('fixture.R13'),
      'fixture.V9': under('fixture.R14'),
      'fixture.C1.1': under('fixture.R11'),
    },
  );
}

/// Frames a tenth of a second apart: a running timer redraws for ever.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Opens the screen of the real Sidewinder run in [state] as the route
/// builds it, on the clock of the cases ([screenCaseNow]: a timer's phase
/// depends on the instant), brings the first timer into view, then touches
/// the buttons [touch] (by key) of every timer that offers it.
Future<void> Function(WidgetTester) _openReal(
  RealRunState state, {
  String? touch,
}) => (tester) async {
  final reads = await realSidewinderReads(tester);
  final home = tester.element(find.byType(HomeScreen));
  final data = home.read<DiverData>() as FixedApplicationData;
  // Last changed at the instant of the clock of the cases: no box of the
  // offer to redo the positive check (decision D87 (3)); the one case of
  // the box is [_openRealWithTheOffer].
  data.runs_.runs[fixtureRunId] = RunOpened(
    changedAt(reads[state]!, screenCaseNow()),
  );
  unawaited(
    Navigator.of(home).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => RunRoutes.runScreenOf(
          context,
          const RunRoute(fixtureRunId),
          now: screenCaseNow,
        ),
      ),
    ),
  );
  await _frames(tester);
  expect(find.byKey(const Key('redoOffer')), findsNothing);
  if (touch != null) {
    // Each touch takes its button away (the timer keeps going, or runs).
    final buttons = find.byKey(Key(touch));
    expect(buttons, findsWidgets, reason: touch);
    for (var i = 0; i < 3 && buttons.evaluate().isNotEmpty; i++) {
      await tester.ensureVisible(buttons.first);
      await _frames(tester);
      await tester.tap(buttons.first);
      await _frames(tester);
    }
    expect(buttons, findsNothing, reason: touch);
  }
  await tester.ensureVisible(find.byType(TimedStepPart).first);
  await _frames(tester);
};

/// Opens the screen of the real Sidewinder run, timers ready, on the clock
/// of the cases ([screenCaseNow]), at its top: the clock is later than the
/// last change of the run by the delay of the offer to redo the positive
/// check (the view's own, from the shipped cell types file) or more, so the
/// box of the offer is shown (decision D86 (b)).
Future<void> _openRealWithTheOffer(WidgetTester tester) async {
  final reads = await realSidewinderReads(tester);
  final read = reads[RealRunState.ready]! as RunOpened;
  final delay = read.view.positiveChecks.first.delay;
  expect(
    delay is RuleUsable<RedoDelay> &&
        !screenCaseNow().isBefore(
          read.view.head.lastChangedAt.add(delay.value.length),
        ),
    isTrue,
    reason: 'the clock of the cases is past the delay of the offer',
  );
  final home = tester.element(find.byType(HomeScreen));
  final data = home.read<DiverData>() as FixedApplicationData;
  data.runs_.runs[fixtureRunId] = read;
  unawaited(
    Navigator.of(home).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => RunRoutes.runScreenOf(
          context,
          const RunRoute(fixtureRunId),
          now: screenCaseNow,
        ),
      ),
    ),
  );
  await _frames(tester);
  expect(find.byKey(const Key('redoOffer')), findsOneWidget);
}

/// Opens the screen of the real Sidewinder run, timers ready, whose value
/// V15 of row R22 holds [stored] (null: nothing; a whole number of minutes;
/// the text of a duration not complete yet), as the route builds it, and
/// brings the two fields of that value into view (decision D91).
Future<void> Function(WidgetTester) _openRealR22(Object? stored) =>
    (tester) async {
      final reads = await realViewsWithV15(tester);
      final home = tester.element(find.byType(HomeScreen));
      final data = home.read<DiverData>() as FixedApplicationData;
      data.runs_.runs[fixtureRunId] = reads[stored]!;
      unawaited(
        Navigator.of(home).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => RunRoutes.runScreenOf(
              context,
              const RunRoute(fixtureRunId),
              now: screenCaseNow,
            ),
          ),
        ),
      );
      await _frames(tester);
      expect(find.byKey(const Key('redoOffer')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('runDurationMinutes')));
      await _frames(tester);
    };

/// The data of a real case: the fake runs repository, which the case fills
/// with the view the real repository gave.
RunCaseData _realData() => RunCaseData(FakeRunsRepository());

/// The screen of a run, in the states worth trying.
final List<ScreenCase> runCases = [
  ScreenCase(
    name: 'a run in progress, every row kind of the Sidewinder list, judged',
    screen: RunScreen,
    data: _data(RunOpened(judgedSidewinderShapedView())),
    open: _open,
  ),
  ScreenCase(
    name: 'a run completed, read-only',
    screen: RunScreen,
    data: _data(
      RunOpened(judgedSidewinderShapedView(state: RunState.completed)),
    ),
    open: _open,
  ),
  ScreenCase(
    name:
        'a run in progress with a warning box of each level under the '
        'field of a number, of a text and of a cell of the worksheet (task '
        'K2 of the trip build)',
    screen: RunScreen,
    data: _data(RunOpened(_warnedFieldsView())),
    open: _open,
  ),
  ScreenCase(
    name: 'a run in progress that cannot be read',
    screen: RunScreen,
    data: _data(RunUnreadable(fixtureHead())),
    open: _open,
  ),
  ScreenCase(
    name:
        'a run started before Metric or Imperial was chosen: its depth says '
        'to choose the setting in the settings (decision D65 (f))',
    screen: RunScreen,
    data: _data(
      RunOpened(
        sidewinderShapedView(
          depthUnit: const RunUnitNotDecided(
            WaitsFor(unitsSettingNotChosenKey),
          ),
        ),
      ),
    ),
    open: _open,
  ),
  ScreenCase(
    name:
        'the real Sidewinder run opened after the delay of the offer to redo '
        'the positive check: the box of the offer above the list (decision '
        'D86 (b))',
    screen: RunScreen,
    data: _realData,
    open: _openRealWithTheOffer,
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: the timers ready, no reading in the '
        'worksheet',
    screen: RunScreen,
    data: _realData,
    open: _openReal(RealRunState.ready),
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: the timers running, the readings typed, '
        'the second column with its one line',
    screen: RunScreen,
    data: _realData,
    open: _openReal(RealRunState.running),
    settle: false,
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: the timers at their end, a reading half '
        'typed',
    screen: RunScreen,
    data: _realData,
    open: _openReal(RealRunState.reached),
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: "keep going" chosen where the model offers '
        'it, a reading half typed',
    screen: RunScreen,
    data: _realData,
    open: _openReal(RealRunState.reached, touch: 'timerKeepGoing'),
    settle: false,
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: the timers stopped short, the linearity '
        'with its warning',
    screen: RunScreen,
    data: _realData,
    open: _openReal(RealRunState.stoppedShort),
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: the timers run again after a stop, the '
        'linearity with its warning',
    screen: RunScreen,
    data: _realData,
    open: _openReal(RealRunState.stoppedShort, touch: 'timerRunAgain'),
    settle: false,
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: row R22, its two fields of hours and '
        'minutes empty (decision D91)',
    screen: RunScreen,
    data: _realData,
    open: _openRealR22(null),
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: row R22 holding a duration, 1 h 30, in '
        'its sentence (decision D91)',
    screen: RunScreen,
    data: _realData,
    open: _openRealR22(90),
  ),
  ScreenCase(
    name:
        'the real Sidewinder run: row R22 not a duration yet, "1" and "75", '
        'with its line (decision D91 (b))',
    screen: RunScreen,
    data: _realData,
    open: _openRealR22('1:75'),
  ),
  ScreenCase(
    name:
        'a run in progress whose value in hours and minutes cannot be read '
        '(decision D91 (d))',
    screen: RunScreen,
    data: _data(
      RunOpened(
        sidewinderShapedView(
          entries: {'fixture.V15': const RunEntryUnreadable()},
        ),
      ),
    ),
    open: _open,
  ),
  ScreenCase(
    name:
        'a run completed, read-only, its value in hours and minutes a '
        'duration (decision D91)',
    screen: RunScreen,
    data: _data(
      RunOpened(
        sidewinderShapedView(
          state: RunState.completed,
          entries: {'fixture.V15': const RunEntryHoursAndMinutes(90)},
        ),
      ),
    ),
    open: _open,
  ),
];
