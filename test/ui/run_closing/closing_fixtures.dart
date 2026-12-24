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

// Test fixtures of the closing screens (task C of the trip build): the whole
// application started on the fake runs repository, the run opened through
// RunRoutes.openRun as every screen opens it, and the helpers that touch the
// big button, the menu of the bar and the dialogs. The views are the
// INVENTED views of test/ui/run/run_fixtures.dart (their keys and texts say
// "fixture"): no limit, level, duration or sentence of a sheet is typed
// here.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/parts/support/parts_fixtures.dart' show FakeTimerAlerts;
import '../run/run_fixtures.dart';

export '../run/parts/support/parts_fixtures.dart' show FakeTimerAlerts;
export '../run/run_fixtures.dart'
    show
        fakeRunsWith,
        fixtureHead,
        fixtureRunId,
        fixtureStep,
        fixtureWarning,
        sidewinderShapedView;

/// The English texts.
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE, INVENTED: the instant of the clock of the application.
DateTime closingNow() => DateTime(2026, 12, 7, 10);

/// Starts the application on [data] (the fake runs [runs] by default) with
/// the alerts [alerts], and returns the alerts.
Future<FakeTimerAlerts> startClosing(
  WidgetTester tester,
  FakeRunsRepository runs, {
  FakeTimerAlerts? alerts,
  ApplicationData? data,
  RecordingLog? log,
}) async {
  final given = alerts ?? FakeTimerAlerts();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: data ?? FixedApplicationData(runs: runs),
    clock: closingNow,
    timerAlerts: given,
    log: log,
  );
  return given;
}

/// The context of the home screen.
BuildContext homeOf(WidgetTester tester) =>
    tester.element(find.byType(HomeScreen, skipOffstage: false));

/// Opens the run [fixtureRunId] from the home screen, as every screen opens
/// a run.
Future<void> openTheRun(WidgetTester tester) async {
  unawaited(RunRoutes.openRun(homeOf(tester), fixtureRunId));
  await tester.pumpAndSettle();
}

/// Starts the application on [runs] and opens the run.
Future<FakeTimerAlerts> startOnRun(
  WidgetTester tester,
  FakeRunsRepository runs, {
  FakeTimerAlerts? alerts,
  RecordingLog? log,
}) async {
  final given = await startClosing(tester, runs, alerts: alerts, log: log);
  await openTheRun(tester);
  return given;
}

/// Touches the widget [key], scrolled into view first.
Future<void> touch(WidgetTester tester, Key key, {bool settle = true}) async {
  final target = find.byKey(key);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// The first touch of the big button of the run screen.
Future<void> touchBigButton(WidgetTester tester, {bool settle = true}) =>
    touch(tester, const Key('closingComplete'), settle: settle);

/// Opens the menu of the bar of the run screen and touches [item].
Future<void> touchMenu(WidgetTester tester, Key item) async {
  await tester.tap(find.byKey(const Key('closingMenu')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(item));
  await tester.pumpAndSettle();
}

/// The writes of [runs] that close a run.
List<String> closings(FakeRunsRepository runs) => [
  for (final call in runs.calls)
    if (call.startsWith('complete(') ||
        call.startsWith('abort(') ||
        call.startsWith('cancel('))
      call,
];

/// TEST FIXTURE: the INVENTED Sidewinder-shaped run with nothing that stops
/// its completion and no judgement: every mandatory step passed, the
/// optional steps R15 and R46 left unanswered (the view lists them as
/// skipped at the completion, as the repository would).
RunView completableView({
  Map<String, List<RunJudgementView>> judged = const {},
  Map<String, AnswerState> states = const {},
  List<RunJudgementView> unplaced = const [],
  List<RunRowView> extra = const [],
}) {
  final base = sidewinderShapedView(
    states: {for (final key in _mandatory) key: AnswerState.passed, ...states},
    judged: judged,
    unplaced: unplaced,
    extra: extra,
  );
  return RunView(
    head: base.head,
    diverName: base.diverName,
    location: base.location,
    buddy: base.buddy,
    notes: base.notes,
    unitCellCount: base.unitCellCount,
    appTextsLanguage: base.appTextsLanguage,
    headers: base.headers,
    sections: base.sections,
    unplaced: base.unplaced,
    skippedAtCompletion: [
      for (final row in base.rows)
        if (row.step?.tick == const Known(Tick.optional) &&
            row.step?.state == AnswerState.notAnswered)
          row.key,
    ],
  );
}

/// [view] with [blockers], as the repository gives a view whose completion
/// is stopped (and so nothing to skip at a completion).
RunView withBlockers(RunView view, List<RunBlocker> blockers) => RunView(
  head: view.head,
  diverName: view.diverName,
  location: view.location,
  buddy: view.buddy,
  notes: view.notes,
  unitCellCount: view.unitCellCount,
  appTextsLanguage: view.appTextsLanguage,
  headers: view.headers,
  sections: view.sections,
  unplaced: view.unplaced,
  blockers: blockers,
);

/// The mandatory steps of the INVENTED view.
const List<String> _mandatory = [
  'fixture.R8',
  'fixture.R9',
  'fixture.R10',
  'fixture.R11',
  'fixture.R13',
  'fixture.R14',
  'fixture.R18',
  'fixture.R20',
  'fixture.R24',
  'fixture.R35',
  'fixture.R42',
];

/// TEST FIXTURE: a warning of [level] placed on the step [stepKey].
RunJudgementView warningAt(
  WarningLevel level, {
  String stepKey = 'fixture.R8',
}) => RunWarningAt(fixtureWarning(level, stepKey: stepKey));

/// TEST FIXTURE, INVENTED: two passed steps that show the SAME worksheet,
/// as the repository gives it at each row that fills it (decision D65 (i)):
/// the first fills its one typed column ([RunWorksheetTyped.atThisRow]
/// true), the second shows it read-only; the cell at position 2 carries
/// [judged] at both.
List<RunRowView> sharedWorksheetRows(List<RunJudgementView> judged) {
  RunWorksheetView sheet({required bool here}) => RunWorksheetView(
    worksheetId: 'fixture.W9',
    title: const Known(null),
    columns: [
      RunWorksheetColumn(
        columnId: 'fixture.C9',
        label: Known(LocalizedText.english('Fixture column')),
        spec: const RunNumberSpec(
          unit: RunNoUnit(),
          required: Known(true),
          maxDecimals: null,
        ),
        filledByDiver: true,
        filledHere: here,
      ),
    ],
    lines: [
      for (var p = 1; p <= 3; p++)
        RunWorksheetLine(
          position: RunCellAtPosition(p, cellId: 100 + p),
          cells: [
            RunWorksheetTyped(
              RunValueSlot(
                position: RunCellAtPosition(p, cellId: 100 + p),
                entry: const RunEntryEmpty(),
                judgements: p == 2 ? judged : const [],
              ),
              atThisRow: here,
            ),
          ],
        ),
    ],
  );
  return [
    fixtureStep(
      'fixture.R61',
      61,
      'Fixture step that fills the shared worksheet',
      state: AnswerState.passed,
      worksheets: [sheet(here: true)],
    ),
    fixtureStep(
      'fixture.R62',
      62,
      'Fixture step that shows the shared worksheet',
      state: AnswerState.passed,
      worksheets: [sheet(here: false)],
    ),
  ];
}
