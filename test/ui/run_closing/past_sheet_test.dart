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

// The two closing lines and a past checklist typed by hand, on the closing
// screens (round B of his answers of 2026-12-25). REQUIREMENTS.md, line 172:
// "They are not shown when a scanned sheet or a past checklist typed by hand
// is validated: it is a past sheet."; follow-up FU8 of
// docs/step-7/questions-for-arnaud.md, his words (line 85): "a"; decision
// D131 (c): a run whose date is an earlier day than the day it was started;
// the layer decides it, the head says it: RunHead.howEntered).
//
// NOT SETTLED, held here as built: the reminder lists that follow the
// checklist stay shown after a past checklist typed by hand (follow-up
// FU18 (b) asks him).
//
// On the whole application with the fake runs repository and the INVENTED
// views of test/ui/run/run_fixtures.dart and the INVENTED reminder list of
// test/reminder_lists/reminder_list_views.dart (TEST FIXTURES).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_closing_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../reminder_lists/reminder_list_views.dart'
    show inventedReminderList;
import '../../rules/support/trial.dart' show expectQuoted;
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../../support/units_fixtures.dart';
import 'closing_fixtures.dart';

/// CHK-47, REQUIREMENTS.md line 172.
const String chk47 =
    'L172: "They are not shown when a scanned sheet or a past checklist typed '
    'by hand is validated: it is a past sheet."';

/// CHK-11, REQUIREMENTS.md line 172.
const String chk11 =
    'L172: "When the checklist is validated, we show these 2 lines, for every '
    'CCR: "Always perform a bubble check." and "Always know your PO2!"."';

/// The title of [inventedReminderList], a TEST FIXTURE.
const String _reminderTitle = 'Invented reminders after the checklist';

/// [view] with its head entered as [how].
RunView _entered(RunView view, HowEntered how) {
  final h = view.head;
  return RunView(
    head: RunHead(
      runId: h.runId,
      unitId: h.unitId,
      unitName: h.unitName,
      state: h.state,
      date: h.date,
      time: h.time,
      listTitle: h.listTitle,
      listLanguage: h.listLanguage,
      lastChangedAt: h.lastChangedAt,
      abortReason: h.abortReason,
      howEntered: how,
    ),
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
  );
}

/// The data of the application: [runs], and the INVENTED reminder list
/// after the completed list of the run [fixtureRunId].
FixedApplicationData _data(FakeRunsRepository runs) => FixedApplicationData(
  catalogue: FixedCatalogue(
    fixtureUnitModels(),
    remindersAfter: {
      fixtureRunId: <ReminderList>[inventedReminderList()],
    },
  ),
  runs: runs,
);

/// The screen after the completion of the run of [view], shown above home.
Future<void> _completedScreen(WidgetTester tester, RunView view) async {
  final runs = FakeRunsRepository()..runs[fixtureRunId] = RunOpened(view);
  await startClosing(tester, runs, data: _data(runs));
  unawaited(
    RunClosingRoutes.showCompleted(
      Navigator.of(tester.element(find.byType(HomeScreen))),
      fixtureRunId,
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(RunCompletedScreen), findsOneWidget);
}

void main() {
  test('the sentences quoted here are in REQUIREMENTS.md, word for word', () {
    expectQuoted(chk47);
    expectQuoted(chk11);
  });

  testWidgets('CHK-47, $chk47 A completed run whose date is an earlier day '
      'than the day it was started (his "a" to FU8): the screen after the completion shows '
      'neither "Always perform a bubble check." nor "Always know your '
      'PO2!"; the reminder list that follows the checklist is still shown '
      '(FU18 (b), not answered), and "Done"', (tester) async {
    await _completedScreen(
      tester,
      _entered(
        sidewinderShapedView(state: RunState.completed),
        HowEntered.typedByHand,
      ),
    );
    expect(find.text(en.closingBubbleCheck), findsNothing);
    expect(find.text(en.closingKnowYourPo2), findsNothing);
    expect(find.byKey(const Key('closingBubbleCheck')), findsNothing);
    expect(find.byKey(const Key('closingKnowYourPo2')), findsNothing);
    expect(find.text(_reminderTitle), findsOneWidget);
    expect(find.byKey(const Key('closingDone')), findsOneWidget);
    await touch(tester, const Key('closingDone'));
    expect(find.byType(RunCompletedScreen), findsNothing);
  });

  testWidgets('CHK-11, $chk11 The same run entered in the application '
      '(its date never moved to an earlier day): the two lines, then the '
      'reminder list, then "Done"', (tester) async {
    await _completedScreen(
      tester,
      sidewinderShapedView(state: RunState.completed),
    );
    expect(find.text(en.closingBubbleCheck), findsOneWidget);
    expect(find.text(en.closingKnowYourPo2), findsOneWidget);
    expect(find.text(_reminderTitle), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(_reminderTitle)).dy,
      greaterThan(tester.getBottomLeft(find.text(en.closingKnowYourPo2)).dy),
    );
  });

  testWidgets('CHK-47 on the final confirmation: a typed run completed while '
      'another screen was on top (a touch on a notification, decision D62 '
      '(e)): once back, the lines given in place on the confirmation are '
      'not shown; the reminder list is (FU18 (b))', (tester) async {
    final runs = fakeRunsWith(
      _entered(completableView(), HowEntered.typedByHand),
    );
    await startClosing(tester, runs, data: _data(runs));
    await openTheRun(tester);
    await touchBigButton(tester);
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    runs.holdWrites = Completer<void>();
    await touch(tester, const Key('closingCompleteConfirm'), settle: false);
    final opened = homeOf(tester)
        .read<AppNavigator>()
        .openUnitFromNotification(3);
    expect(opened, isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(UnitScreen), findsOneWidget);
    runs.holdWrites!.complete();
    runs.holdWrites = null;
    await tester.pumpAndSettle();
    expect(closings(runs), ['complete($fixtureRunId)']);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    expect(find.byType(ClosingLines), findsOneWidget);
    expect(find.text(en.closingBubbleCheck), findsNothing);
    expect(find.text(en.closingKnowYourPo2), findsNothing);
    expect(find.text(_reminderTitle), findsOneWidget);
    expect(find.byKey(const Key('closingDone')), findsOneWidget);
  });

  testWidgets('CHK-47, $chk47 On the final confirmation, the lines follow '
      'the LAST READ of the run that succeeded, not a read that failed since '
      '(the review 2 of round B of his answers of 2026-12-25, M3, probe PG): '
      'a typed run completed while another screen was on top, then a read '
      'that fails once back: neither line', (tester) async {
    final runs = fakeRunsWith(
      _entered(completableView(), HowEntered.typedByHand),
    );
    await startClosing(tester, runs, data: _data(runs));
    await openTheRun(tester);
    await touchBigButton(tester);
    runs.holdWrites = Completer<void>();
    await touch(tester, const Key('closingCompleteConfirm'), settle: false);
    homeOf(tester).read<AppNavigator>().openUnitFromNotification(3);
    await tester.pumpAndSettle();
    runs.readFailure = StateError('INVENTED read failure');
    runs.holdWrites!.complete();
    runs.holdWrites = null;
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    runs.emit(DataChange(const {DataArea.runs}));
    await tester.pumpAndSettle();
    expect(closings(runs), ['complete($fixtureRunId)']);
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    expect(find.byType(ClosingLines), findsOneWidget);
    expect(find.text(en.closingBubbleCheck), findsNothing);
    expect(find.text(en.closingKnowYourPo2), findsNothing);
    expect(find.text(_reminderTitle), findsOneWidget);
  });

  testWidgets('the same on the final confirmation for a run entered in the '
      'application: the two lines in place', (tester) async {
    final runs = fakeRunsWith(completableView());
    await startClosing(tester, runs, data: _data(runs));
    await openTheRun(tester);
    await touchBigButton(tester);
    runs.holdWrites = Completer<void>();
    await touch(tester, const Key('closingCompleteConfirm'), settle: false);
    homeOf(tester).read<AppNavigator>().openUnitFromNotification(3);
    await tester.pumpAndSettle();
    runs.holdWrites!.complete();
    runs.holdWrites = null;
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ClosingLines), findsOneWidget);
    expect(find.text(en.closingBubbleCheck), findsOneWidget);
    expect(find.text(en.closingKnowYourPo2), findsOneWidget);
  });

  for (final (first, then) in [
    (HowEntered.inApplication, HowEntered.typedByHand),
    (HowEntered.typedByHand, HowEntered.inApplication),
  ]) {
    final shown = then == HowEntered.inApplication;
    testWidgets('CHK-11, $chk11 and CHK-47, $chk47 On the final '
        'confirmation, the lines follow a LATER successful read (the review '
        'of round B of his answers of 2026-12-25, S3): the run read as '
        '${first.name}, then read again as ${then.name} after a change of '
        'the runs, completed while another screen was on top: '
        '${shown ? 'the two lines' : 'neither line'} once back', (
      tester,
    ) async {
      final runs = fakeRunsWith(_entered(completableView(), first));
      await startClosing(tester, runs, data: _data(runs));
      await openTheRun(tester);
      await touchBigButton(tester);
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      runs.runs[fixtureRunId] = RunOpened(_entered(completableView(), then));
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      runs.holdWrites = Completer<void>();
      await touch(tester, const Key('closingCompleteConfirm'), settle: false);
      homeOf(tester).read<AppNavigator>().openUnitFromNotification(3);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(closings(runs), ['complete($fixtureRunId)']);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      expect(find.byType(ClosingLines), findsOneWidget);
      expect(
        find.text(en.closingBubbleCheck),
        shown ? findsOneWidget : findsNothing,
      );
      expect(
        find.text(en.closingKnowYourPo2),
        shown ? findsOneWidget : findsNothing,
      );
      expect(find.text(_reminderTitle), findsOneWidget);
    });
  }

  test('closingLinesShownFor: not for a past checklist typed by hand; for a '
      'run entered in the application; a scanned sheet is not built (M9) '
      'and nothing is decided for it here', () {
    RunHead head(HowEntered how) => _entered(sidewinderShapedView(), how).head;
    // M9 (the import of a scanned sheet) must decide HowEntered.scanned here
    // (review S6): REQUIREMENTS.md line 172 hides the lines for "a scanned
    // sheet"; "The exception is a scanned paper list dated the same day as
    // the scan."
    expect(closingLinesShownFor(head(HowEntered.typedByHand)), isFalse);
    expect(closingLinesShownFor(head(HowEntered.inApplication)), isTrue);
  });
}
