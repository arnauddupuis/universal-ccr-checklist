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

// The cases of the closing screens of a run (task C of the trip build)
// (test/ui/screen_cases/screen_case.dart says what a case is): the final
// confirmation in its normal and its critical variant, with what stops a
// completion, of a run that cannot be read, closed or gone; the screen of
// the two closing lines, and the same for a run that is not completed; the
// dialogs of the abort, of the cancel and of a timer still running. On the
// INVENTED views of test/ui/run/run_fixtures.dart (their keys and texts say
// "fixture"), and on the SHIPPED Sidewinder list as the REAL runs
// repository gives it (test/ui/run/real_sidewinder_reads.dart): nothing
// answered (every blocker of the real list), and the timers stopped short
// (the warnings of the real rules).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_closing_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/cancel_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/real_sidewinder_reads.dart';
import '../run/run_fixtures.dart';
import '../run_closing/closing_fixtures.dart'
    show completableView, sharedWorksheetRows, warningAt, withBlockers;
import 'screen_case.dart';

/// TEST FIXTURE: the data holding [read] as the run [fixtureRunId].
FixedApplicationData Function() _data(RunRead read) =>
    () => FixedApplicationData(
      runs: FakeRunsRepository()..runs[fixtureRunId] = read,
    );

/// Opens the route [name] of the run [fixtureRunId] from the home screen.
Future<void> Function(WidgetTester) _route(String name) => (tester) async {
  final home = tester.element(find.byType(HomeScreen));
  unawaited(
    name == RunClosingRoutes.confirm
        ? RunClosingRoutes.openConfirmation(home, fixtureRunId)
        : RunClosingRoutes.showCompleted(Navigator.of(home), fixtureRunId),
  );
  await tester.pumpAndSettle();
};

/// Opens the final confirmation of the real Sidewinder run in [state].
Future<void> Function(WidgetTester) _openReal(RealRunState state) =>
    (tester) async {
      final reads = await realSidewinderReads(tester);
      final home = tester.element(find.byType(HomeScreen));
      final data = home.read<DiverData>() as FixedApplicationData;
      data.runs_.runs[fixtureRunId] = reads[state]!;
      unawaited(RunClosingRoutes.openConfirmation(home, fixtureRunId));
      await tester.pumpAndSettle();
    };

/// Shows [dialog] alone on a page above the home screen: the guidelines of
/// the screens read every text drawn, and the page dimmed under a modal
/// barrier would be read too; the dialog is the same widget there.
Future<void> Function(WidgetTester) _dialog(Widget dialog) => (tester) async {
  unawaited(
    Navigator.of(tester.element(find.byType(HomeScreen))).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(body: Center(child: dialog)),
      ),
    ),
  );
  await tester.pumpAndSettle();
};

/// TEST FIXTURE: a run that can be completed, with a warning of each level,
/// an "at least", a "not judged", a warning of a shared worksheet, a failed
/// step and skipped steps.
RunView _judged({bool critical = false}) => completableView(
  states: {
    'fixture.R8': AnswerState.failed,
    'fixture.R15': AnswerState.skipped,
  },
  judged: {
    'fixture.R8': [
      warningAt(WarningLevel.info),
      warningAt(WarningLevel.warning),
      if (critical) warningAt(WarningLevel.critical),
      RunWarningAtLeast(
        fixtureWarning(WarningLevel.warning),
        mayBeHigher: const [WaitsFor('fixture.Q1')],
      ),
      const RunNotJudged(
        NotJudged(
          place: RunPlace(stepKey: 'fixture.R8'),
          what: null,
          why: WaitsFor('fixture.Q2'),
        ),
      ),
    ],
  },
  extra: sharedWorksheetRows([
    warningAt(WarningLevel.warning, stepKey: 'fixture.R61'),
  ]),
);

/// The closing screens, in the states worth trying.
final List<ScreenCase> runClosingCases = [
  ScreenCase(
    name: 'the final confirmation, normal: warnings, failed and skipped steps',
    screen: RunConfirmationScreen,
    data: _data(RunOpened(_judged())),
    open: _route(RunClosingRoutes.confirm),
  ),
  ScreenCase(
    name: 'the final confirmation, critical: TX7 first',
    screen: RunConfirmationScreen,
    data: _data(RunOpened(_judged(critical: true))),
    open: _route(RunClosingRoutes.confirm),
  ),
  ScreenCase(
    name: 'the final confirmation with what stops the completion',
    screen: RunConfirmationScreen,
    data: _data(
      RunOpened(
        withBlockers(sidewinderShapedView(), const [
          RunBlocker(
            kind: RunBlockerKind.stepNotAnswered,
            stepKey: 'fixture.R8',
          ),
          RunBlocker(
            kind: RunBlockerKind.valueMissing,
            stepKey: 'fixture.R11',
            valueKey: 'fixture.C1',
            position: 3,
          ),
          RunBlocker(
            kind: RunBlockerKind.notDecided,
            stepKey: 'fixture.R46',
            notDecided: WaitsFor('fixture.Q31'),
          ),
        ]),
      ),
    ),
    open: _route(RunClosingRoutes.confirm),
  ),
  ScreenCase(
    name: 'the final confirmation of a run that cannot be read',
    screen: RunConfirmationScreen,
    data: _data(RunUnreadable(fixtureHead())),
    open: _route(RunClosingRoutes.confirm),
  ),
  ScreenCase(
    name: 'the final confirmation of a run already closed',
    screen: RunConfirmationScreen,
    data: _data(RunOpened(sidewinderShapedView(state: RunState.aborted))),
    open: _route(RunClosingRoutes.confirm),
  ),
  ScreenCase(
    name: 'the final confirmation of a run gone',
    screen: RunConfirmationScreen,
    data: () => FixedApplicationData(runs: FakeRunsRepository()),
    open: _route(RunClosingRoutes.confirm),
  ),
  ScreenCase(
    name:
        'the final confirmation of the real Sidewinder run, nothing '
        'answered: every blocker of the real list',
    screen: RunConfirmationScreen,
    data: () => FixedApplicationData(runs: FakeRunsRepository()),
    open: _openReal(RealRunState.ready),
  ),
  ScreenCase(
    name:
        'the final confirmation of the real Sidewinder run, the timers '
        'stopped short: the warnings of the real rules',
    screen: RunConfirmationScreen,
    data: () => FixedApplicationData(runs: FakeRunsRepository()),
    open: _openReal(RealRunState.stoppedShort),
  ),
  ScreenCase(
    name: 'the two closing lines after a completion',
    screen: RunCompletedScreen,
    data: _data(RunOpened(sidewinderShapedView(state: RunState.completed))),
    open: _route(RunClosingRoutes.completed),
  ),
  ScreenCase(
    name: 'the screen after a completion, for a run not completed: no line',
    screen: RunCompletedScreen,
    data: _data(RunOpened(sidewinderShapedView(state: RunState.aborted))),
    open: _route(RunClosingRoutes.completed),
  ),
  ScreenCase(
    name: 'the second confirmation of an abort',
    screen: AbortDialog,
    data: _data(RunOpened(completableView())),
    open: _dialog(const AbortDialog(runId: fixtureRunId, unitId: 3)),
  ),
  ScreenCase(
    name: 'the confirmation of a cancel',
    screen: CancelDialog,
    data: _data(RunOpened(completableView())),
    open: _dialog(const CancelDialog(runId: fixtureRunId, unitId: 3)),
  ),
  ScreenCase(
    name: 'a timer still running at the big button',
    screen: RunningTimersDialog,
    data: _data(RunOpened(completableView())),
    open: _dialog(
      const RunningTimersDialog(steps: ['Step 12: Fixture timed step']),
    ),
  ),
];
