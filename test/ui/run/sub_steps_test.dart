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

// FIELD-16, REQUIREMENTS.md line 96: "Sub-steps: some checklists print
// sub-steps under a step (the FX CCR does). They are shown under their
// step." (decision D86 (a), task A of wave 1).
//
// The application runs on a database file seeded with the INVENTED model
// "nest" (test/ui/screen_cases/sub_step_cases.dart): its list L1 holds a
// step, a sub-step with no tick of its own, a sub-step with a mandatory
// tick, an optional sub-step under that one, a sub-step three levels down,
// and a last step. The run is started and read by the REAL runs repository
// and the run screen is opened by its route, as the tests of the run screen
// on a real database do (test/completion/one_at_a_time_test.dart).
//
// TEST FIXTURES, INVENTED: the model, its list, its texts, the unit, its
// cells, the days and the moment of the clock. The phone is Arnaud's, 412 x
// 915 dp (docs/step-7/decisions.md, D86: a Pixel 8a, about 412 dp wide).
import 'dart:async';

import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show NewCell;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart' show RunMessage;
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import '../../rules/support/trial.dart' show expectQuoted;
import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show runScreenRead, settleOnData, startOnData, temporaryFolder;
import '../screen_cases/sub_step_cases.dart';
import '../screens_room_test.dart' show loadRoboto;
import '../text_room.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// FIELD-16. REQUIREMENTS.md, line 96.
const String field16 =
    'L96: "some checklists print sub-steps under a step (the FX CCR does). '
    'They are shown under their step."';

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp.
const Size phone = Size(412, 915);

/// TEST FIXTURE, INVENTED: the moment of the clock of the application.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The phone at [scale] times the text size.
void phoneAt(WidgetTester tester, double scale) {
  tester.view.physicalSize = phone;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// What a test of the run of "nest" holds: the data of the application,
/// the real runs repository, and the run.
class NestOnScreen {
  NestOnScreen(this.data, this.runs, this.runId);

  final DatabaseApplicationData data;
  final RunsRepository runs;
  final int runId;

  /// The view of the run as the real repository reads it, once the writes
  /// that the screen started have ended. A write of the screen runs in the
  /// zone of the frames: while a read waits in the real zone, no frame is
  /// pumped and a write that has begun cannot end, so the read is tried for
  /// a short real time, and the frames are pumped between two tries.
  Future<RunView> view(WidgetTester tester) async {
    for (var i = 0; i < 100; i++) {
      final read = await tester.runAsync(
        () => runs
            .run(runId)
            .then<RunRead?>((read) => read)
            .timeout(const Duration(milliseconds: 200), onTimeout: () => null),
      );
      if (read != null) {
        expect(read, isA<RunOpened>(), reason: '$read');
        return (read as RunOpened).view;
      }
      await tester.pump();
    }
    fail('the run was not read');
  }

  /// The state of the step [key], as stored.
  Future<AnswerState> stateOf(WidgetTester tester, String key) async =>
      (await view(tester)).rows.singleWhere((r) => r.key == key).step!.state;
}

/// Starts the application on a new database seeded with [nestFiles], enters
/// a unit of "nest" with [cells] cells, starts [list] on it through the
/// real runs repository, and opens the run screen by its route.
Future<NestOnScreen> openNest(
  WidgetTester tester, {
  required int cells,
  required String list,
}) async {
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    nestFiles(),
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database.
    await tester.pumpWidget(const SizedBox.shrink());
    // The run screen reads the run once more as it goes
    // (`_forgetPlaceIfClosed`, lib/ui/run/run_screen.dart), in one
    // transaction: a read of ours, started after it, waits behind it. The
    // database closed before that read ends printed "This database has
    // already been closed" (decision D98 (b) (4)).
    var ended = false;
    unawaited(
      data
          .units()
          .then((units) => units.currentUnits())
          .whenComplete(() => ended = true),
    );
    await settleOnData(tester, until: () => ended);
    expect(ended, isTrue, reason: 'the reads of the screen ended');
    await tester.runAsync(data.close);
  });
  final (runs, runId) = (await tester.runAsync(() async {
    final model = (await (await data.catalogue()).shippedModels()).singleWhere(
      (m) => m.modelKey == nestModel,
    );
    expect(model.cellsAllowed, nestCellsAllowed);
    final units = await data.units();
    final unit = await units.addUnit(
      modelId: model.modelId!,
      name: 'Invented unit',
      cellCount: cells,
    );
    final type = (await units.cellTypesOffered()).firstWhere(
      (t) => t.typeKey == 'cell-types.CT21',
    );
    for (var p = 1; p <= cells; p++) {
      await units.addCell(
        NewCell(
          unitId: unit,
          cellTypeId: type.id,
          position: p,
          installationDate: CalendarDate(2026, 11, 2),
        ),
      );
    }
    final runs = await data.runs();
    final startable = (await runs.startableLists(unit)).singleWhere(
      (l) => l.title.valueOrNull?.entries['en'] == nestTitles[list],
    );
    final started = await runs.start(
      unitId: unit,
      definitionId: startable.definitionId,
      date: CalendarDate(2026, 12, 7),
      time: ClockTime(8, 0),
    );
    return (runs, (started as RunStarted).runId);
  }))!;
  unawaited(
    RunRoutes.openRun(
      tester.element(find.byType(HomeScreen, skipOffstage: false)),
      runId,
    ),
  );
  await settleOnData(tester, until: runScreenRead);
  return NestOnScreen(data, runs, runId);
}

/// The box of the step [key].
Finder box(String key) => find.byKey(ValueKey('runBox.$key'));

/// The control of the other answers of the step [key].
Finder more(String key) => find.byKey(ValueKey('runMore.$key'));

/// The run screen's list.
Finder get _list => find
    .descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byType(Scrollable),
    )
    .first;

/// Brings [target] into view.
Future<void> see(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(target, 200, scrollable: _list);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

/// Touches [target], brought into view first, and lets the write and the
/// read that follows it end.
Future<void> touch(WidgetTester tester, Finder target) async {
  await see(tester, target);
  await tester.tap(target);
  await settleOnData(tester);
}

/// Lets the screen save the answer [state] of the step [key] and read it
/// back: until its box says that state.
Future<void> shows(WidgetTester tester, String key, AnswerState state) =>
    settleOnData(
      tester,
      until: () => (tester.widget<Semantics>(box(key)).properties.label ?? '')
          .contains(stateText(_en, state)),
    );

/// The texts of the rows of list L1, in the order of the file, as the run
/// screen draws them (the steps with their number).
List<(String, Finder)> _rowsInOrder() => [
  (nestStep, find.text(_en.runNumbered('1', nestStepText))),
  (nestTextSub, find.text(nestTextSubText)),
  (nestTickedSub, find.text(nestTickedSubText)),
  (nestSubOfSub, find.text(nestSubOfSubText)),
  (nestThirdLevel, find.text(nestThirdLevelText)),
  (nestLastStep, find.text(_en.runNumbered('2', nestLastStepText))),
];

void main() {
  setUpAll(loadRoboto);

  testWidgets('FIELD-16, "$field16": every sub-step is shown under its step, '
      'in the order of the file; each is set in one level more than its '
      'parent, down to the second level; a sub-step with a tick of its own '
      'has a box and its other answers, a sub-step without one is text with '
      'no box and no note', (tester) async {
    expectQuoted(field16);
    phoneAt(tester, 1);
    await openNest(tester, cells: 3, list: nestSubSteps);
    for (final (key, text) in _rowsInOrder()) {
      expect(text, findsOneWidget, reason: key);
    }
    // The order, read on one scroll position: the whole list is short and
    // holds on the screen of the phone at the normal text size.
    final ys = [
      for (final (_, text) in _rowsInOrder())
        tester.getTopLeft(find.descendant(of: _list, matching: text)).dy,
    ];
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThan(ys[i - 1]), reason: _rowsInOrder()[i].$1);
    }
    // The boxes and the texts set in, level by level, the third level as
    // the second.
    final step = tester.getTopLeft(box(nestStep)).dx;
    expect(tester.getTopLeft(box(nestLastStep)).dx, step);
    expect(tester.getTopLeft(box(nestTickedSub)).dx, step + runNestingIndent);
    expect(
      tester.getTopLeft(box(nestSubOfSub)).dx,
      step + 2 * runNestingIndent,
    );
    // A sub-step with no box starts where the text of a sub-step of its
    // level starts: set in from the text of its parent.
    double textAt(String text) => tester.getTopLeft(find.text(text)).dx;
    final stepText = textAt(_en.runNumbered('1', nestStepText));
    expect(textAt(nestTextSubText), stepText + runNestingIndent);
    expect(textAt(nestTextSubText), textAt(nestTickedSubText));
    expect(textAt(nestSubOfSubText), stepText + 2 * runNestingIndent);
    expect(
      textAt(nestThirdLevelText),
      stepText + runNestingLevels * runNestingIndent,
    );
    // A tick of its own: a box and the other answers; none: neither.
    for (final key in [nestStep, nestTickedSub, nestSubOfSub, nestLastStep]) {
      expect(box(key), findsOneWidget, reason: key);
      expect(more(key), findsOneWidget, reason: key);
    }
    for (final (key, text) in [
      (nestTextSub, nestTextSubText),
      (nestThirdLevel, nestThirdLevelText),
    ]) {
      expect(box(key), findsNothing, reason: key);
      expect(more(key), findsNothing, reason: key);
      // No note under it: the note of the trip build is gone.
      expect(
        find.descendant(
          of: find.ancestor(of: find.text(text), matching: find.byType(RunRow)),
          matching: find.byType(RunMessage),
        ),
        findsNothing,
        reason: key,
      );
    }
    // The ticked sub-step is drawn as a step is drawn: its state under its
    // text, its value with its field.
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(nestTickedSubText),
          matching: find.byType(RunRow),
        ),
        matching: find.text(_en.runStateNotAnswered),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(nestTickedSubText),
          matching: find.byType(RunRow),
        ),
        matching: find.byType(TextField),
      ),
      findsOneWidget,
    );
  });

  testWidgets('FIELD-16, "$field16": the sub-step with a tick of its own is '
      'passed by one touch on its box, failed through its other answers, '
      'cleared by a touch again, and each answer is saved; a screen reader '
      'hears it with the number of the step it is under', (tester) async {
    expectQuoted(field16);
    phoneAt(tester, 1);
    final run = await openNest(tester, cells: 3, list: nestSubSteps);
    expect(await run.stateOf(tester, nestTickedSub), AnswerState.notAnswered);
    final handle = tester.ensureSemantics();
    await see(tester, box(nestTickedSub));
    expect(
      tester.getSemantics(box(nestTickedSub)).label,
      _en.runBoxPass('1', nestTickedSubText, _en.runStateNotAnswered),
    );
    handle.dispose();
    await touch(tester, box(nestTickedSub));
    await shows(tester, nestTickedSub, AnswerState.passed);
    expect(await run.stateOf(tester, nestTickedSub), AnswerState.passed);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text(nestTickedSubText),
          matching: find.byType(RunRow),
        ),
        matching: find.text(_en.runStatePassed),
      ),
      findsOneWidget,
    );
    await touch(tester, more(nestTickedSub));
    await tester.tap(find.text(_en.runAnswerFailed));
    await shows(tester, nestTickedSub, AnswerState.failed);
    expect(await run.stateOf(tester, nestTickedSub), AnswerState.failed);
    await touch(tester, box(nestTickedSub));
    await shows(tester, nestTickedSub, AnswerState.passed);
    expect(await run.stateOf(tester, nestTickedSub), AnswerState.passed);
    await touch(tester, box(nestTickedSub));
    await shows(tester, nestTickedSub, AnswerState.notAnswered);
    expect(await run.stateOf(tester, nestTickedSub), AnswerState.notAnswered);
    // The optional sub-step under it, two levels down, likewise; it may be
    // skipped (an optional step).
    await touch(tester, box(nestSubOfSub));
    await shows(tester, nestSubOfSub, AnswerState.passed);
    expect(await run.stateOf(tester, nestSubOfSub), AnswerState.passed);
    await touch(tester, more(nestSubOfSub));
    await tester.tap(find.text(_en.runAnswerSkipped));
    await shows(tester, nestSubOfSub, AnswerState.skipped);
    expect(await run.stateOf(tester, nestSubOfSub), AnswerState.skipped);
  });

  testWidgets('FIELD-16, "$field16", decision D93 (5): a sub-step is named '
      'by the number of its step AND its own text, the way its box is read: '
      'the control of its other answers, the sheet it opens, and the name a '
      'screen reader hears for its value; a step keeps its own words', (
    tester,
  ) async {
    expectQuoted(field16);
    phoneAt(tester, 1);
    await openNest(tester, cells: 3, list: nestSubSteps);
    final handle = tester.ensureSemantics();
    // The control of the other answers.
    await see(tester, more(nestTickedSub));
    expect(
      tester.widget<IconButton>(more(nestTickedSub)).tooltip,
      _en.runSubStepOtherAnswers('1', nestTickedSubText),
    );
    expect(
      tester.widget<IconButton>(more(nestSubOfSub)).tooltip,
      _en.runSubStepOtherAnswers('1', nestSubOfSubText),
    );
    expect(
      tester.widget<IconButton>(more(nestStep)).tooltip,
      _en.runOtherAnswers('1'),
    );
    // The value of the sub-step: its step, its text, then its label.
    final field = find.descendant(
      of: find.ancestor(
        of: find.text(nestTickedSubText),
        matching: find.byType(RunRow),
      ),
      matching: find.byType(TextField),
    );
    expect(field, findsOneWidget);
    final heard = tester.getSemantics(field).label;
    expect(
      heard,
      startsWith('${_en.runStepValueSpoken('1', nestTickedSubText)}, '),
      reason: heard,
    );
    // The sheet of the other answers: the number of its step, then the text
    // of the sub-step, read together as its title.
    await tester.tap(more(nestTickedSub));
    await tester.pumpAndSettle();
    expect(find.text(_en.runOtherAnswersTitle('1')), findsOneWidget);
    final named = find.byKey(const Key('runOtherAnswersSubStep'));
    expect(named, findsOneWidget);
    expect(tester.widget<Text>(named).data, nestTickedSubText);
    final title = tester.getSemantics(named);
    expect(title.label, contains(_en.runOtherAnswersTitle('1')));
    expect(title.label, contains(nestTickedSubText));
    expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
    Navigator.of(tester.element(named)).pop();
    await tester.pumpAndSettle();
    // The sheet of a step: its number only, as before.
    await see(tester, more(nestStep));
    await tester.tap(more(nestStep));
    await tester.pumpAndSettle();
    expect(find.text(_en.runOtherAnswersTitle('1')), findsOneWidget);
    expect(named, findsNothing);
    Navigator.of(tester.element(find.text(_en.runOtherAnswersTitle('1'))))
        .pop();
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('FIELD-16, "$field16": the completion is stopped while the '
      'sub-step whose tick is mandatory is not answered, and passes once it '
      'is answered on the screen', (tester) async {
    expectQuoted(field16);
    phoneAt(tester, 1);
    final run = await openNest(tester, cells: 3, list: nestSubSteps);
    await touch(tester, box(nestStep));
    await shows(tester, nestStep, AnswerState.passed);
    await touch(tester, box(nestLastStep));
    await shows(tester, nestLastStep, AnswerState.passed);
    expect(await run.stateOf(tester, nestStep), AnswerState.passed);
    expect(await run.stateOf(tester, nestLastStep), AnswerState.passed);
    final before = await run.view(tester);
    expect(before.blockers, [
      const RunBlocker(
        kind: RunBlockerKind.stepNotAnswered,
        stepKey: nestTickedSub,
      ),
    ]);
    await touch(tester, box(nestTickedSub));
    await shows(tester, nestTickedSub, AnswerState.passed);
    final after = await run.view(tester);
    expect(after.blockers, isEmpty);
    // The optional sub-step left unanswered is recorded as skipped.
    expect(after.skippedAtCompletion, contains(nestSubOfSub));
    final completed = await tester.runAsync(() => run.runs.complete(run.runId));
    expect(completed, isA<RunCompleted>());
  });

  testWidgets('FIELD-16, "$field16": through the screens, the final '
      'confirmation names the sub-step that stops the completion by its text '
      'alone (it has no number of its own), its line leads back to it, and '
      'once it is answered the run is completed by the two touches '
      '(docs/step-7/reviews/m5/wave-1b-review-a.md, "Should" 7)', (
    tester,
  ) async {
    expectQuoted(field16);
    phoneAt(tester, 1);
    final run = await openNest(tester, cells: 3, list: nestSubSteps);
    await touch(tester, box(nestStep));
    await shows(tester, nestStep, AnswerState.passed);
    await touch(tester, box(nestLastStep));
    await shows(tester, nestLastStep, AnswerState.passed);
    const big = Key('closingComplete');
    // The final confirmation reads the run: real time passes until it is
    // shown with what it read.
    Future<void> confirm() async {
      await see(tester, find.byKey(big));
      await tester.tap(find.byKey(big));
      await settleOnData(
        tester,
        until: () =>
            find
                .byKey(const Key('closingCompleteConfirm'))
                .evaluate()
                .isNotEmpty &&
            find.byType(CircularProgressIndicator).evaluate().isEmpty,
      );
    }

    await confirm();
    final blocker = find.byKey(const ValueKey('closingBlocker.0'));
    expect(blocker, findsOneWidget);
    expect(find.byKey(const ValueKey('closingBlocker.1')), findsNothing);
    final said = [
      for (final t in tester.widgetList<RichText>(
        find.descendant(of: blocker, matching: find.byType(RichText)),
      ))
        t.text.toPlainText(),
    ];
    expect(said, contains(nestTickedSubText), reason: '$said');
    expect(said, contains(_en.closingBlockerNotAnswered), reason: '$said');
    expect(
      said,
      isNot(contains(_en.closingStepLine('-', nestTickedSubText))),
      reason: 'never a step with a dash: $said',
    );
    // Its line leads back to the sub-step, which is answered there.
    await tester.tap(blocker);
    await settleOnData(tester, until: runScreenRead);
    expect(box(nestTickedSub), findsOneWidget);
    await touch(tester, box(nestTickedSub));
    await shows(tester, nestTickedSub, AnswerState.passed);
    await confirm();
    expect(blocker, findsNothing);
    await tester.tap(find.byKey(const Key('closingCompleteConfirm')));
    await settleOnData(
      tester,
      until: () =>
          find.byType(RunCompletedScreen).evaluate().isNotEmpty &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty,
    );
    final closed = (await tester.runAsync(() => run.runs.record(run.runId)))!;
    expect(closed, isA<RecordOpened>(), reason: '$closed');
    expect((closed as RecordOpened).record.view.head.state, RunState.completed);
  });

  testWidgets('FIELD-16, "$field16": a sub-step without a tick of its own '
      'takes no touch: touching its text saves nothing', (tester) async {
    expectQuoted(field16);
    phoneAt(tester, 1);
    final run = await openNest(tester, cells: 3, list: nestSubSteps);
    final before = await run.view(tester);
    for (final text in [nestTextSubText, nestThirdLevelText]) {
      await touch(tester, find.text(text));
      final handle = tester.ensureSemantics();
      expect(
        tester
            .getSemantics(find.text(text))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
        reason: text,
      );
      handle.dispose();
    }
    expect(await run.view(tester), before);
    for (final key in [nestTextSub, nestThirdLevel]) {
      expect(
        before.rows.singleWhere((r) => r.key == key).step,
        isNull,
        reason: key,
      );
    }
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('FIELD-16, "$field16": at ${(scale * 100).round()}% text on '
        'a phone of 412 x 915, every row of the sub-steps has room for its '
        'words and every field for a value (decision D72 (c))', (tester) async {
      expectQuoted(field16);
      phoneAt(tester, scale);
      await openNest(tester, cells: 3, list: nestSubSteps);
      for (final (key, text) in _rowsInOrder()) {
        await see(tester, text);
        expect(tester.takeException(), isNull, reason: key);
        expectTextsHaveRoom(tester, where: key);
        expectFieldsHaveRoom(tester, where: key);
      }
    });
  }
}
