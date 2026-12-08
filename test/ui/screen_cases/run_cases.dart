// The cases of the screen of a run (task S of the trip build)
// (test/ui/screen_cases/screen_case.dart says what a case is). The data is
// INVENTED (test/ui/run/run_fixtures.dart): a run with every row kind of
// the Sidewinder list, a warning of each level, an "at least" and a "not
// judged"; the same run completed; a run that cannot be read.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_access.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/run_fixtures.dart';
import 'screen_case.dart';

/// TEST FIXTURE: the data of the application with the runs of [runs].
final class RunCaseData extends FixedApplicationData implements RunsData {
  /// The data that gives [runs].
  RunCaseData(this.runs_);

  /// The runs it gives.
  final FakeRunsRepository runs_;

  @override
  Future<RunsRepository> runs() async => runs_;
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
    name: 'a run in progress that cannot be read',
    screen: RunScreen,
    data: _data(RunUnreadable(fixtureHead())),
    open: _open,
  ),
];
