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

// The final confirmation of a run (task C of the trip build; map of M7, E.2;
// Arnaud's yes to Q24 of docs/content/app-texts.md): its states, its
// content top to bottom, its buttons in the normal and in the critical
// variant, what stops a completion with its place, each outcome of the
// completion, back, a double touch, and the screen kept on. On the whole
// application with the fake runs repository and the INVENTED views of
// test/ui/run/run_fixtures.dart (TEST FIXTURES: their keys, texts, levels
// and questions say "fixture"; nothing here is a value of a sheet).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/platform/screen_awake/screen_awake.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../rules/support/trial.dart' show expectQuoted;
import '../../support/app_fixtures.dart' show RecordingLog;
import '../../support/fake_runs_repository.dart';
import 'closing_fixtures.dart';

/// Opens the run and its final confirmation (the first touch of the big
/// button).
Future<FakeTimerAlerts> _confirm(
  WidgetTester tester,
  FakeRunsRepository runs,
) async {
  final alerts = await startOnRun(tester, runs);
  await touchBigButton(tester);
  expect(find.byType(RunConfirmationScreen), findsOneWidget);
  return alerts;
}

const Key _big = Key('closingCompleteConfirm');
const Key _abort = Key('closingAbortOpen');

/// Whether the button [key] is in the filled (prominent) style.
bool _prominent(WidgetTester tester, Key key) => find
    .descendant(of: find.byKey(key), matching: find.byType(FilledButton))
    .evaluate()
    .isNotEmpty;

/// The blockers of the INVENTED view: one of each kind, with their places.
const List<RunBlocker> _blockers = [
  RunBlocker(kind: RunBlockerKind.stepNotAnswered, stepKey: 'fixture.R8'),
  RunBlocker(kind: RunBlockerKind.stepSkipped, stepKey: 'fixture.R9'),
  RunBlocker(
    kind: RunBlockerKind.valueMissing,
    stepKey: 'fixture.R11',
    valueKey: 'fixture.C1',
    position: 2,
  ),
  RunBlocker(
    kind: RunBlockerKind.valueMissing,
    stepKey: 'fixture.R15',
    valueKey: 'fixture.V20',
  ),
  RunBlocker(
    kind: RunBlockerKind.valueMissing,
    stepKey: 'fixture.R13',
    valueKey: 'fixture.V8',
  ),
  RunBlocker(
    kind: RunBlockerKind.notDecided,
    stepKey: 'fixture.R46',
    notDecided: WaitsFor('fixture.Q31'),
  ),
];

void main() {
  group('its states', () {
    testWidgets('loading, then read failed with "Try again", which reads '
        'again', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startClosing(tester, runs);
      runs.holdReads = Completer<void>();
      unawaited(
        Navigator.of(homeOf(tester)).pushNamed<void>(
          '/run/confirm',
          arguments: const RunRoute(fixtureRunId),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(en.closingLoading), findsOneWidget);
      runs.readFailure = StateError('INVENTED failure');
      runs.holdReads!.complete();
      runs.holdReads = null;
      await tester.pumpAndSettle();
      expect(find.text(en.closingReadFailed), findsOneWidget);
      expect(find.byKey(_big), findsNothing);
      runs.readFailure = null;
      await tester.tap(find.text(en.commonTryAgain));
      await tester.pumpAndSettle();
      expect(find.byKey(_big), findsOneWidget);
    });

    testWidgets('gone (cancelled elsewhere): said, and the way home', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.runs.remove(fixtureRunId);
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(find.text(en.closingGone), findsOneWidget);
      expect(find.byKey(_big), findsNothing);
      await touch(tester, const Key('closingGoOn'));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RunScreen), findsNothing);
    });

    testWidgets('already closed: said with its outcome, no control but the '
        'way to the screen of the unit', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.runs[fixtureRunId] = RunOpened(
        sidewinderShapedView(state: RunState.aborted),
      );
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(
        find.text(en.closingAlreadyClosed(en.closingAbortedOutcome)),
        findsOneWidget,
      );
      expect(find.byKey(_big), findsNothing);
      expect(find.byKey(_abort), findsNothing);
      await touch(tester, const Key('closingGoOn'));
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('decisions D63 (c), D65 (b), and his answer "b" to FU10 of '
        'docs/step-7/questions-for-arnaud.md, line 93: a run in '
        'progress that cannot be read offers the abort and never a '
        'completion; a closed one offers nothing', (tester) async {
      final runs = FakeRunsRepository()
        ..runs[fixtureRunId] = RunUnreadable(fixtureHead());
      await startClosing(tester, runs);
      unawaited(
        Navigator.of(homeOf(tester)).pushNamed<void>(
          '/run/confirm',
          arguments: const RunRoute(fixtureRunId),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(en.closingUnreadable), findsOneWidget);
      expect(find.byKey(_big), findsNothing);
      expect(find.text(en.closingQuestion), findsNothing);
      expect(find.byKey(_abort), findsOneWidget);
      runs.runs[fixtureRunId] = RunUnreadable(
        fixtureHead(state: RunState.aborted),
      );
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(find.byKey(_abort), findsNothing);
      expect(find.text(en.closingQuestion), findsNothing);
    });

    testWidgets('a run in progress that cannot be read: its "Aborted / Do '
        'not dive" (TX7) opens the second confirmation of the abort and '
        'never completes (review of task C, outcomes, "Should" 3, R12)', (
      tester,
    ) async {
      final runs = FakeRunsRepository()
        ..runs[fixtureRunId] = RunUnreadable(fixtureHead());
      await startClosing(tester, runs);
      unawaited(
        Navigator.of(homeOf(tester)).pushNamed<void>(
          '/run/confirm',
          arguments: const RunRoute(fixtureRunId),
        ),
      );
      await tester.pumpAndSettle();
      await touch(tester, _abort);
      expect(find.byType(AbortDialog), findsOneWidget);
      expect(closings(runs), isEmpty);
    });

    testWidgets('CHK-39, REQUIREMENTS.md line 173: "The two lines above are '
        'not shown after an abort." The screen after a completion, opened '
        'for an ABORTED run: no closing line, "not completed" said (review '
        'of task C, outcomes, "Should" 3, G2; design, D23)', (tester) async {
      expectQuoted('L173: "The two lines above are not shown after an abort."');
      final runs = fakeRunsWith(sidewinderShapedView(state: RunState.aborted));
      await startClosing(tester, runs);
      unawaited(
        Navigator.of(homeOf(tester)).pushNamed<void>(
          '/run/completed',
          arguments: const RunRoute(fixtureRunId),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RunCompletedScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsNothing);
      expect(find.text(en.closingKnowYourPo2), findsNothing);
      expect(find.byType(ClosingLines), findsNothing);
      expect(find.text(en.closingNotCompleted), findsOneWidget);
    });
  });

  group('its content', () {
    testWidgets('top to bottom: the title of the list and the unit; the '
        'warnings with their place, each once; the failed steps; the '
        'skipped steps, which include the optional steps left unanswered '
        '(REQUIREMENTS.md, line 86: "An optional step left unanswered when '
        'the checklist is completed is recorded as skipped."); the line that '
        'it can no longer be changed; then TX4, then TX7', (tester) async {
      final view = completableView(
        states: {
          'fixture.R8': AnswerState.failed,
          'fixture.R15': AnswerState.skipped,
        },
        judged: {
          'fixture.R8': [warningAt(WarningLevel.warning)],
        },
        extra: sharedWorksheetRows([
          warningAt(WarningLevel.info, stepKey: 'fixture.R61'),
        ]),
      );
      await _confirm(tester, fakeRunsWith(view));
      expect(find.byKey(const Key('closingCritical')), findsNothing);
      double top(Finder f) => tester.getTopLeft(f).dy;
      final title = find.text('Fixture list');
      final unit = find.text(en.closingUnitLine('Fixture unit'));
      final warnings = find.text(en.closingWarningsHeading);
      final failed = find.text(en.closingFailedHeading);
      final skipped = find.text(en.closingSkippedHeading);
      final noChange = find.text(en.closingNoChangeAfter);
      for (final f in [title, unit, warnings, failed, skipped, noChange]) {
        expect(f, findsOneWidget);
      }
      expect(top(title), lessThan(top(unit)));
      expect(top(unit), lessThan(top(warnings)));
      expect(top(warnings), lessThan(top(failed)));
      expect(top(failed), lessThan(top(skipped)));
      expect(top(skipped), lessThan(top(noChange)));
      expect(top(noChange), lessThan(top(find.byKey(_big))));
      expect(top(find.byKey(_big)), lessThan(top(find.byKey(_abort))));
      // The warnings: the one of R8, and the one of the worksheet ONCE (it
      // is in the view at both rows that show it: decision D65 (i)), at its
      // cell, under the row that fills it.
      expect(find.byKey(const ValueKey('closingWarning.0')), findsOneWidget);
      expect(find.byKey(const ValueKey('closingWarning.1')), findsOneWidget);
      expect(find.byKey(const ValueKey('closingWarning.2')), findsNothing);
      expect(find.textContaining(en.closingAtCell(2, '')), findsOneWidget);
      expect(
        find.text(
          en.closingStepLine(
            '61',
            'Fixture step that fills the shared worksheet',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          en.closingStepLine(
            '62',
            'Fixture step that shows the shared worksheet',
          ),
        ),
        findsNothing,
      );
      // The failed step and the skipped ones: R15 skipped by the diver, R46
      // left unanswered and listed by the view.
      expect(
        find.byKey(const ValueKey('closingFailed.fixture.R8')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('closingSkipped.fixture.R15')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('closingSkipped.fixture.R46')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('closingSkipped.fixture.R22')),
        findsOneWidget,
      );
      // No draft notice on the confirmation (TX8, "Shown").
      expect(find.byKey(const Key('draftNotice')), findsNothing);
      // TX4 is the prominent button, TX7 is not.
      expect(_prominent(tester, _big), isTrue);
      expect(_prominent(tester, _abort), isFalse);
    });

    testWidgets('FIELD-07 and CHK-13, REQUIREMENTS.md line 174: "When a '
        'checklist has a critical warning, the final confirmation says so and '
        'offers "Aborted / Do not dive" first." With a critical warning that '
        'will be recorded: the line with the word of the level, TX7 first and '
        'prominent, the big button second and not primary', (tester) async {
      await _confirm(
        tester,
        fakeRunsWith(
          completableView(
            judged: {
              'fixture.R8': [warningAt(WarningLevel.critical)],
            },
          ),
        ),
      );
      expect(find.byKey(const Key('closingCritical')), findsOneWidget);
      expect(
        find.text(
          en.warningLine(en.warningLevelCritical, en.closingHasCritical),
        ),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.byKey(_abort)).dy,
        lessThan(tester.getTopLeft(find.byKey(_big)).dy),
      );
      expect(_prominent(tester, _abort), isTrue);
      expect(_prominent(tester, _big), isFalse);
    });

    testWidgets('an "at least" below critical (decision D61 (g)): no line of '
        'a critical warning, and TX4 stays first', (tester) async {
      await _confirm(
        tester,
        fakeRunsWith(
          completableView(
            judged: {
              'fixture.R8': [
                RunWarningAtLeast(
                  fixtureWarning(WarningLevel.warning),
                  mayBeHigher: const [WaitsFor('fixture.Q1')],
                ),
              ],
            },
          ),
        ),
      );
      expect(find.byKey(const Key('closingCritical')), findsNothing);
      expect(
        tester.getTopLeft(find.byKey(_big)).dy,
        lessThan(tester.getTopLeft(find.byKey(_abort)).dy),
      );
      // Drawn as "at least" its level, with its question.
      expect(find.textContaining('fixture.Q1'), findsOneWidget);
    });

    testWidgets('what is not judged is drawn in a neutral box, as the view '
        'gives it', (tester) async {
      await _confirm(
        tester,
        fakeRunsWith(
          completableView(
            unplaced: const [
              RunNotJudged(
                NotJudged(
                  place: RunPlace(stepKey: 'fixture.R8'),
                  what: null,
                  why: WaitsFor('fixture.Q2'),
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.text(en.closingWholeChecklist), findsOneWidget);
      expect(find.text(en.runNotDecidedYet('fixture.Q2')), findsOneWidget);
    });

    testWidgets('what is not judged is never recorded: it is not under the '
        'heading of the warnings that will be recorded, but under a heading '
        'of its own, after them, in a neutral box (review of task C, domain, '
        '"Should" 1; design, D25)', (tester) async {
      await _confirm(
        tester,
        fakeRunsWith(
          completableView(
            judged: {
              'fixture.R8': [
                warningAt(WarningLevel.warning),
                const RunNotJudged(
                  NotJudged(
                    place: RunPlace(stepKey: 'fixture.R8'),
                    what: null,
                    why: WaitsFor('fixture.Q3'),
                  ),
                ),
              ],
            },
          ),
        ),
      );
      final notJudged = find.text(en.runNotDecidedYet('fixture.Q3'));
      expect(notJudged, findsOneWidget);
      // Under the warnings that will be recorded: the warning only.
      expect(find.byKey(const ValueKey('closingWarning.0')), findsOneWidget);
      expect(find.byKey(const ValueKey('closingWarning.1')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('closingWarning.0')),
          matching: notJudged,
        ),
        findsNothing,
      );
      // Its own heading, below the recorded ones, above the failed steps.
      double top(Finder f) => tester.getTopLeft(f).dy;
      final heading = find.text(en.closingNotJudgedHeading);
      expect(heading, findsOneWidget);
      expect(
        top(heading),
        greaterThan(top(find.byKey(const ValueKey('closingWarning.0')))),
      );
      expect(top(notJudged), greaterThan(top(heading)));
      expect(top(notJudged), lessThan(top(find.text(en.closingFailedHeading))));
      // Neutral: no colour of a level.
      final box = tester.widget<NoticeBox>(
        find.byKey(const ValueKey('closingNotJudged.0')),
      );
      expect(box.style, isNull);
      // With nothing not judged, no such heading.
      await _confirm(tester, fakeRunsWith(completableView()));
      expect(find.text(en.closingNotJudgedHeading), findsNothing);
    });

    testWidgets('with ONLY what is not judged, the heading of the warnings '
        'that will be recorded says "None.", and what is not judged is '
        'under its own heading (docs/step-7/reviews/m5/wave-4-review-k4.md, '
        '"Should" 1; decision D69 (d))', (tester) async {
      await _confirm(
        tester,
        fakeRunsWith(
          completableView(
            judged: {
              'fixture.R8': [
                const RunNotJudged(
                  NotJudged(
                    place: RunPlace(stepKey: 'fixture.R8'),
                    what: null,
                    why: WaitsFor('fixture.Q3'),
                  ),
                ),
              ],
            },
          ),
        ),
      );
      double top(Finder f) => tester.getTopLeft(f).dy;
      expect(find.byKey(const ValueKey('closingWarning.0')), findsNothing);
      expect(find.byKey(const ValueKey('closingNotJudged.0')), findsOneWidget);
      final warnings = top(find.text(en.closingWarningsHeading));
      final notJudged = top(find.text(en.closingNotJudgedHeading));
      // One "None." between the two headings: the one of the warnings.
      expect([
        for (final e in find.text(en.closingNone).evaluate())
          if (top(find.byWidget(e.widget)) > warnings &&
              top(find.byWidget(e.widget)) < notJudged)
            e,
      ], hasLength(1));
    });
  });

  group('what stops the completion (REQUIREMENTS.md, lines 84 and 85)', () {
    testWidgets('FIELD-30 (the screen part), "a checklist cannot be '
        'completed while a mandatory value is missing.", and FIELD-31 (the '
        'screen part), "a checklist can be completed with a step left '
        'unanswered if and only if that step is marked optional.": every '
        'blocker with its place (the step by its number and its text, the '
        'value or the column, the cell, the question it waits for); the big '
        'button replaced by one sentence; the abort still offered', (
      tester,
    ) async {
      final view = withBlockers(sidewinderShapedView(), _blockers);
      await _confirm(tester, fakeRunsWith(view));
      for (var i = 0; i < _blockers.length; i++) {
        expect(
          find.byKey(ValueKey('closingBlocker.$i')),
          findsOneWidget,
          reason: '${_blockers[i]}',
        );
      }
      String at(int i) => tester
          .widgetList<Text>(
            find.descendant(
              of: find.byKey(ValueKey('closingBlocker.$i')),
              matching: find.byType(Text),
            ),
          )
          .map((t) => t.data)
          .join(' | ');
      expect(
        at(0),
        '${en.closingStepLine('1', 'Fixture step with a tick only')} | '
        '${en.closingBlockerNotAnswered}',
      );
      expect(at(1), contains(en.closingBlockerSkipped));
      expect(
        at(2),
        contains(en.closingBlockerMissingCell(2, 'Fixture typed one')),
      );
      expect(at(3), contains(en.closingBlockerMissing('Fixture label')));
      expect(at(4), contains(en.closingBlockerMissingNoLabel));
      expect(
        at(5),
        contains(
          en.closingBlockerNotDecided(en.runNotDecidedYet('fixture.Q31')),
        ),
      );
      expect(find.byKey(_big), findsNothing);
      expect(find.text(en.closingQuestion), findsNothing);
      expect(find.text(en.closingBlockersSentence), findsOneWidget);
      expect(find.byKey(_abort), findsOneWidget);
    });

    testWidgets('decision D65 (d), rule R5.20: a touch on a blocker brings '
        'the EXISTING screen of the run back on top, at its row; the '
        'confirmation is removed; never a second screen of the run', (
      tester,
    ) async {
      final view = withBlockers(sidewinderShapedView(), _blockers);
      await _confirm(tester, fakeRunsWith(view));
      final state = tester.state(find.byType(RunScreen, skipOffstage: false));
      await touch(tester, const ValueKey('closingBlocker.5'));
      expect(find.byType(RunConfirmationScreen), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(tester.state(find.byType(RunScreen)), same(state));
      final list = tester.getRect(find.byKey(const Key('runList')));
      expect(
        list.contains(
          tester.getCenter(find.byKey(const ValueKey('runBox.fixture.R46'))),
        ),
        isTrue,
      );
      // Under it, the home screen and nothing else.
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RunScreen), findsNothing);
    });
  });

  group('the completion (Q24: its SECOND touch completes)', () {
    testWidgets('a double touch completes once; then the screen of the two '
        'closing lines, above the home screen: back never returns to the '
        'run', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await _confirm(tester, runs);
      alerts.calls.clear();
      runs.holdWrites = Completer<void>();
      await touch(tester, _big, settle: false);
      await tester.tap(find.byKey(_big), warnIfMissed: false);
      await tester.pump();
      // While it runs: the button says so, every control is disabled, back
      // does nothing.
      expect(find.text(en.closingWorking), findsOneWidget);
      final abort = tester.widget<ButtonStyleButton>(
        find.descendant(
          of: find.byKey(_abort),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      );
      expect(abort.onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(closings(runs), ['complete(41)']);
      expect(alerts.calls, contains('cancelAll'));
      expect(find.byType(RunCompletedScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsOneWidget);
      expect(find.text(en.closingKnowYourPo2), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(RunScreen), findsNothing);
    });

    testWidgets('CHK-11 (the part "When the checklist is validated, we show '
        'these 2 lines"): the confirmation taken off while the completion '
        'is written (RunRoutes.openRun, from the touch of an alert): the '
        'run is completed once, and the screen of TX5 and TX6 is shown all '
        'the same (decision D67 (d); review of task C, outcomes, "Should" '
        '2)', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.holdWrites = Completer<void>();
      await touch(tester, _big, settle: false);
      expect(find.text(en.closingWorking), findsOneWidget);
      unawaited(
        RunRoutes.openRun(
          tester.element(find.byType(RunConfirmationScreen)),
          fixtureRunId,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsNothing);
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(closings(runs), ['complete(41)']);
      expect(find.byType(RunCompletedScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsOneWidget);
      expect(find.text(en.closingKnowYourPo2), findsOneWidget);
      // Above the home screen only: back never returns to the run.
      expect(find.byType(RunScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('CHK-11 (the part "When the checklist is validated, we show '
        'these 2 lines"): the completion written while the confirmation is '
        'still LEAVING (taken off by RunRoutes.openRun, its route no longer '
        'active, its screen still there for the frames of its exit): the '
        'screen of TX5 and TX6 is shown all the same (docs/step-7/reviews/'
        'm5/wave-4-review-k4.md, "Should" 2; decision D69 (d))', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.holdWrites = Completer<void>();
      await touch(tester, _big, settle: false);
      final confirmation = tester.element(find.byType(RunConfirmationScreen));
      final route = ModalRoute.of(confirmation)!;
      unawaited(RunRoutes.openRun(confirmation, fixtureRunId));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      // Leaving: no longer active, still mounted.
      expect(route.isActive, isFalse);
      expect(confirmation.mounted, isTrue);
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pump();
      await tester.pumpAndSettle();
      expect(closings(runs), ['complete(41)']);
      expect(find.byType(RunCompletedScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsOneWidget);
      expect(find.text(en.closingKnowYourPo2), findsOneWidget);
    });

    testWidgets('a screen put on top while the completion is written (a '
        'touch on a notification, decision D62 (e)): once back, the two '
        'closing lines are given in place, on the confirmation', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.holdWrites = Completer<void>();
      await touch(tester, _big, settle: false);
      final opened = homeOf(tester)
          .read<AppNavigator>()
          .openUnitFromNotification(3);
      expect(opened, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(closings(runs), ['complete(41)']);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      expect(find.byType(ClosingLines), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsOneWidget);
      expect(find.text(en.closingKnowYourPo2), findsOneWidget);
    });

    testWidgets('refused (CompletionRefused): nothing written, said, with '
        'its blockers', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.completeOutcome = CompletionRefused(_blockers.sublist(0, 2));
      await touch(tester, _big);
      expect(find.text(en.closingRefused), findsOneWidget);
      expect(find.byKey(const ValueKey('closingBlocker.0')), findsOneWidget);
      expect(find.byKey(const ValueKey('closingBlocker.1')), findsOneWidget);
      expect(find.byKey(_big), findsNothing);
      expect(find.byType(RunCompletedScreen), findsNothing);
    });

    testWidgets('a refusal is said of the run as it was: the next read of '
        'the run forgets it; with nothing that stops the completion any '
        'more, TX4 is back and the list is the view\'s (review of task C, '
        'outcomes, "Should" 1)', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.completeOutcome = CompletionRefused(_blockers.sublist(0, 2));
      await touch(tester, _big);
      expect(find.text(en.closingRefused), findsOneWidget);
      expect(find.byKey(_big), findsNothing);
      // The diver answered them on the run screen: the run is read again.
      runs.completeOutcome = null;
      runs.emit(DataChange(const {DataArea.runContent}));
      await tester.pumpAndSettle();
      expect(find.text(en.closingRefused), findsNothing);
      expect(find.byKey(const ValueKey('closingBlocker.0')), findsNothing);
      expect(find.byKey(_big), findsOneWidget);
      // And a "not judged" the same way.
      runs.completeOutcome = const CompletionNotJudged();
      await touch(tester, _big);
      expect(find.text(en.closingNotJudged), findsOneWidget);
      runs.completeOutcome = null;
      runs.emit(DataChange(const {DataArea.runContent}));
      await tester.pumpAndSettle();
      expect(find.text(en.closingNotJudged), findsNothing);
      expect(find.byKey(_big), findsOneWidget);
      // A refused list that the view still has: the view's list is shown.
      runs.runs[fixtureRunId] = RunOpened(
        withBlockers(sidewinderShapedView(), _blockers.sublist(2, 3)),
      );
      runs.emit(DataChange(const {DataArea.runContent}));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('closingBlocker.0')), findsOneWidget);
      expect(find.byKey(const ValueKey('closingBlocker.1')), findsNothing);
    });

    testWidgets('not judged (CompletionNotJudged, decision D36 (2), and '
        'his answer "b" to FU10 of docs/step-7/questions-for-arnaud.md, '
        'line 93): said, no completion, the abort offered', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.completeOutcome = const CompletionNotJudged();
      await touch(tester, _big);
      expect(find.text(en.closingNotJudged), findsOneWidget);
      expect(find.byKey(_big), findsNothing);
      expect(find.byKey(_abort), findsOneWidget);
    });

    testWidgets('a failed write: "could not be saved" in place; nothing is '
        'tried again by itself; a new touch completes', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      runs.failures[FakeRunWrite.complete] = StateError('INVENTED failure');
      await touch(tester, _big);
      expect(find.text(en.closingNotSaved), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      expect(closings(runs), ['complete(41)']);
      runs.failures.clear();
      await touch(tester, _big);
      expect(closings(runs), ['complete(41)', 'complete(41)']);
      expect(find.byType(RunCompletedScreen), findsOneWidget);
    });

    testWidgets('closed or gone meanwhile: the next read says which; every '
        'alert of the timers is taken off then, and not before (the big '
        'button leaves the alert of a timer past its end until the run is '
        'closed: the review of round K21b, S2)', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await _confirm(tester, runs);
      expect(alerts.calls, isNot(contains('cancelAll')));
      runs.completeOutcome = const RunAlreadyClosed(RunState.completed);
      runs.runs[fixtureRunId] = RunOpened(
        sidewinderShapedView(state: RunState.completed),
      );
      await touch(tester, _big);
      expect(
        find.text(en.closingAlreadyClosed(en.closingCompletedOutcome)),
        findsOneWidget,
      );
      expect(alerts.calls, contains('cancelAll'));
    });

    testWidgets('R4.5, R4.8: back and the gesture of the system return to '
        'the list with nothing recorded', (tester) async {
      final runs = fakeRunsWith(completableView());
      await _confirm(tester, runs);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(closings(runs), isEmpty);
    });

    testWidgets('TX7 opens the second confirmation of the abort (Q23)', (
      tester,
    ) async {
      await _confirm(tester, fakeRunsWith(completableView()));
      await touch(tester, _abort);
      expect(find.byType(AbortDialog), findsOneWidget);
    });
  });

  group('decision D65 (g): the page keeps the screen on itself', () {
    Future<FakeScreenAwake> pump(
      WidgetTester tester,
      FakeRunsRepository runs,
    ) async {
      final awake = FakeScreenAwake();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AppLog>.value(value: RecordingLog()),
            ChangeNotifierProvider<AppDay>(
              create: (_) => AppDay(now: closingNow)..start(),
            ),
          ],
          child: MaterialApp(
            theme: AppThemes.light,
            localizationsDelegates: applicationLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RunConfirmationScreen(
              runId: fixtureRunId,
              runs: () async => runs,
              awake: awake,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return awake;
    }

    testWidgets('on while the run is in progress and the page is drawn; '
        'released under a page, and kept again when it comes back', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView());
      final awake = await pump(tester, runs);
      expect(awake.isOn, isTrue);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('INVENTED page')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(awake.isOn, isFalse);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(awake.isOn, isTrue);
    });

    testWidgets('kept under a dialog of its own; released when the run is '
        'closed, and when the page is left', (tester) async {
      final runs = fakeRunsWith(completableView());
      final awake = await pump(tester, runs);
      unawaited(
        showDialog<void>(
          context: tester.element(find.byType(RunConfirmationScreen)),
          builder: (_) => const Dialog(child: Text('INVENTED dialog')),
        ),
      );
      await tester.pumpAndSettle();
      expect(awake.isOn, isTrue);
      runs.runs[fixtureRunId] = RunOpened(
        sidewinderShapedView(state: RunState.aborted),
      );
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(awake.isOn, isFalse);
      // Left: released.
      runs.runs[fixtureRunId] = RunOpened(completableView());
      await tester.pumpWidget(const SizedBox.shrink());
      final again = await pump(tester, runs);
      expect(again.isOn, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(again.isOn, isFalse);
    });
  });
}
