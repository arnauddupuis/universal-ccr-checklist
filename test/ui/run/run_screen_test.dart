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

// The screen of a run (task S of the trip build; map of M5, C.2 and E), on
// the fake runs repository with the INVENTED view of run_fixtures.dart,
// which has every row kind of the Sidewinder list, and on the view of the
// REAL shipped Sidewinder list built from the generated file.
//
// Each test that proves a requirement names it beside the sentence of
// REQUIREMENTS.md it quotes; a test that proves the part of a sentence that
// the screen holds says which part.
import 'dart:async';
import 'dart:ui' show CheckedState;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/screen_awake/screen_awake.dart';
import 'package:universal_ccr_checklist/ui/common/draft_notice.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_places.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart' show RunScreen;

import '../../support/fake_runs_repository.dart';
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

Finder _box(String key) => find.byKey(ValueKey('runBox.$key'));
Finder _more(String key) => find.byKey(ValueKey('runMore.$key'));

/// Brings the row [key] into view.
Future<void> _see(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('steps', () {
    testWidgets('FIELD-37, "The diver marks a step as passed in one touch, '
        'on the box of the row": one touch on the box saves "passed", once, '
        'and nothing else', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _see(tester, _box('fixture.R8'));
      await tester.tap(_box('fixture.R8'));
      await tester.pumpAndSettle();
      expect(runs.calls, ['saveStepState(41, fixture.R8, passed)']);
    });

    testWidgets('a touch on a passed box clears it; the box shows the state '
        'the view stores, not the one asked', (tester) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(states: {'fixture.R8': AnswerState.passed}),
      );
      await pumpRunScreen(tester, runs);
      await _see(tester, _box('fixture.R8'));
      expect(
        tester.getSemantics(_box('fixture.R8')),
        matchesSemantics(
          label: _en.runBoxClear(
            '1',
            'Fixture step with a tick only',
            _en.runStatePassed,
          ),
          isChecked: true,
          hasCheckedState: true,
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(_box('fixture.R8'));
      await tester.pumpAndSettle();
      expect(runs.calls, ['saveStepState(41, fixture.R8, notAnswered)']);
      // Until the read says otherwise, the step is still passed.
      expect(find.text(_en.runStatePassed), findsOneWidget);
    });

    testWidgets('a double touch while the save runs writes once: the box '
        'shows that it saves, and a touch meanwhile sends nothing', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..holdWrites = Completer<void>();
      await pumpRunScreen(tester, runs);
      await _see(tester, _box('fixture.R8'));
      await tester.tap(_box('fixture.R8'));
      await tester.pump();
      await tester.tap(_box('fixture.R8'), warnIfMissed: false);
      await tester.pump();
      expect(
        tester.getSemantics(_box('fixture.R8')),
        matchesSemantics(
          label: _en.runBoxSaving('1'),
          hasCheckedState: true,
          isButton: true,
        ),
      );
      expect(
        find.descendant(
          of: _box('fixture.R8'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      runs.holdWrites!.complete();
      await tester.pumpAndSettle();
      expect(runs.calls, ['saveStepState(41, fixture.R8, passed)']);
    });

    testWidgets('a double touch whose second touch comes after the save '
        'ended and before the read that shows it writes ONCE: the box waits '
        'for the next read of the run (docs/step-7/reviews/m5/'
        'wave-2-review-s-state.md, "Should" 4, probe P7: a double touch '
        'cleared the step it passed)', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _see(tester, _box('fixture.R8'));
      await tester.tap(_box('fixture.R8'));
      await tester.pump();
      await tester.pump();
      await tester.tap(_box('fixture.R8'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(runs.calls, ['saveStepState(41, fixture.R8, passed)']);
      // The read shows it passed: a touch now clears it.
      await showRead(
        tester,
        runs,
        sidewinderShapedView(states: {'fixture.R8': AnswerState.passed}),
      );
      await tester.tap(_box('fixture.R8'));
      await tester.pumpAndSettle();
      expect(runs.calls, [
        'saveStepState(41, fixture.R8, passed)',
        'saveStepState(41, fixture.R8, notAnswered)',
      ]);
      // A read that does not show the state asked (made before the save)
      // frees the box too: the box then shows what that read gives.
      await showRead(tester, runs, sidewinderShapedView());
      await tester.tap(_box('fixture.R8'));
      await tester.pumpAndSettle();
      expect(runs.calls.last, 'saveStepState(41, fixture.R8, passed)');
    });

    testWidgets('a read that shows the state asked and lands BEFORE the save '
        'returns leaves the box free: the next touch is sent at once '
        '(docs/step-7/reviews/m5/wave-4-review-k2.md, "Should" 1, fault M6; '
        'decision D69 (d))', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..holdWrites = Completer<void>();
      await pumpRunScreen(tester, runs);
      await _see(tester, _box('fixture.R8'));
      await tester.tap(_box('fixture.R8'));
      await tester.pump();
      expect(runs.calls, ['saveStepState(41, fixture.R8, passed)']);
      // The change of the run is announced while the save has not returned.
      final reads = runs.reads;
      runs.runs[fixtureRunId] = RunOpened(
        sidewinderShapedView(states: {'fixture.R8': AnswerState.passed}),
      );
      runs.emit(DataChange(const {DataArea.runContent}));
      await tester.pump();
      await tester.pump();
      expect(runs.reads, reads + 1, reason: 'read before the save returns');
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(runs.reads, reads + 1, reason: 'no read after it');
      // No later read: the box shows "passed" and a touch clears it.
      await tester.tap(_box('fixture.R8'));
      await tester.pumpAndSettle();
      expect(runs.calls, [
        'saveStepState(41, fixture.R8, passed)',
        'saveStepState(41, fixture.R8, notAnswered)',
      ]);
    });

    testWidgets('a box that waits for its read is freed by a NEW read only: '
        'the screen built again with the same view (no read) leaves it '
        'waiting, and a second touch sends nothing (docs/step-7/reviews/m5/'
        'wave-4-review-k2.md, "Should" 2, fault M5; decision D69 (d))', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _see(tester, _box('fixture.R8'));
      await tester.tap(_box('fixture.R8'));
      await tester.pump();
      await tester.pump();
      expect(runs.calls, ['saveStepState(41, fixture.R8, passed)']);
      final reads = runs.reads;
      // The screen built again, with the view it has.
      tester.element(find.byType(RunScreen)).markNeedsBuild();
      await tester.pump();
      await tester.tap(_box('fixture.R8'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(runs.reads, reads, reason: 'no new read');
      expect(runs.calls, ['saveStepState(41, fixture.R8, passed)']);
    });

    testWidgets('FIELD-38, ""failed" and "skipped / not applicable" are '
        'behind a second, separate control on the same row.": the second '
        'control is on the row of the box, at its other end, at least 24 dp '
        'from it, and its sheet offers them', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _see(tester, _more('fixture.R15'));
      final box = tester.getRect(_box('fixture.R15'));
      final more = tester.getRect(_more('fixture.R15'));
      expect(more.top, box.top, reason: 'on the same row');
      expect(more.left - box.right, greaterThanOrEqualTo(24));
      expect(find.text(_en.runAnswerFailed), findsNothing);
      await tester.tap(_more('fixture.R15'));
      await tester.pumpAndSettle();
      expect(find.text(_en.runAnswerFailed), findsOneWidget);
      expect(find.text(_en.runAnswerSkipped), findsOneWidget);
      expect(runs.calls, isEmpty, reason: 'opening the sheet writes nothing');
    });

    testWidgets('FIELD-32, "a step that failed gets a "failed" mark, which '
        'is recorded.", the part of the screen: "Failed" in the second '
        'control saves the state failed of that step', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _see(tester, _more('fixture.R8'));
      await tester.tap(_more('fixture.R8'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.runAnswerFailed));
      await tester.pumpAndSettle();
      expect(runs.calls, ['saveStepState(41, fixture.R8, failed)']);
    });

    testWidgets('FIELD-33, "A step can also be "skipped / not applicable", a '
        'state of its own, distinct from done.": on an optional step the '
        'second control saves skipped, and the row says "Skipped / not '
        'applicable", not "Passed"', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _see(tester, _more('fixture.R15'));
      await tester.tap(_more('fixture.R15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.runAnswerSkipped));
      await tester.pumpAndSettle();
      expect(runs.calls, ['saveStepState(41, fixture.R15, skipped)']);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(states: {'fixture.R15': AnswerState.skipped}),
      );
      expect(
        find.text(_en.runStepStateOptional(_en.runStateSkipped)),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(_box('fixture.R15')),
        matchesSemantics(
          label: _en.runBoxPass(
            '7',
            'Fixture optional step with a text',
            _en.runStepStateOptional(_en.runStateSkipped),
          ),
          hasCheckedState: true,
          isButton: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('FIELD-34, "A step that is not optional cannot be '
        'skipped.": the second control of a mandatory step, and of a step '
        'whose tick is not decided, offers no skip', (tester) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          extra: [
            fixtureStep(
              'fixture.R90',
              90,
              'Fixture step whose tick is not decided',
              decidedTick: const Undecided('fixture.Q90'),
            ),
          ],
        ),
      );
      await pumpRunScreen(tester, runs);
      for (final key in ['fixture.R8', 'fixture.R90']) {
        await _see(tester, _more(key));
        await tester.tap(_more(key));
        await tester.pumpAndSettle();
        expect(find.text(_en.runAnswerFailed), findsOneWidget);
        expect(find.text(_en.runAnswerSkipped), findsNothing);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
      }
      expect(find.text(_en.runTickNotDecided('fixture.Q90')), findsOneWidget);
      expect(runs.calls, isEmpty);
    });

    testWidgets('FIELD-18, "every step of a checklist becomes a tick in the '
        'application, also when the paper form prints no tick box": every '
        'step of the run has a box, and only the steps', (tester) async {
      final view = sidewinderShapedView();
      await pumpRunScreen(tester, fakeRunsWith(view));
      final steps = [
        for (final row in view.rows)
          if (row.step != null) row.key,
      ];
      expect(steps, hasLength(14));
      for (final key in steps) {
        expect(_box(key), findsOneWidget, reason: key);
        expect(_more(key), findsOneWidget, reason: key);
      }
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('runBox.'),
        ),
        findsNWidgets(steps.length),
      );
    });

    testWidgets('a failed step shows the warning the view places on it, by '
        'the word of its level; the screen raises none itself', (tester) async {
      final warning = RunWarningAt(fixtureWarning(WarningLevel.critical));
      final runs = fakeRunsWith(
        sidewinderShapedView(
          states: {'fixture.R8': AnswerState.failed},
          judged: {
            'fixture.R8': [warning],
          },
        ),
      );
      await pumpRunScreen(tester, runs);
      expect(
        find.text(
          _en.warningLine(_en.warningLevelCritical, _en.runWarningFailedStep),
        ),
        findsOneWidget,
      );
      // The same failed step with no judgement in the view: nothing is said.
      await showRead(
        tester,
        runs,
        sidewinderShapedView(states: {'fixture.R8': AnswerState.failed}),
      );
      expect(
        find.text(_en.runWarningFailedStep, findRichText: true),
        findsNothing,
      );
      expect(find.textContaining(_en.warningLevelCritical), findsNothing);
    });
  });

  group('the rows that are not steps', () {
    testWidgets('FIELD-17, "a checklist can carry notes that are not '
        'steps": a note, and a child note under its step, are drawn as text '
        'with no box and no control', (tester) async {
      await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
      for (final (key, text) in [
        ('fixture.R32', 'Fixture note'),
        ('fixture.R36', 'Fixture child note of the timed step'),
        ('fixture.R49', 'Fixture last note'),
      ]) {
        expect(find.text(text), findsOneWidget);
        expect(_box(key), findsNothing);
        expect(_more(key), findsNothing);
      }
      // A child note is drawn under its parent, set in from it.
      final parent = tester.getTopLeft(
        find.text(_en.runNumbered('12', 'Fixture timed step')),
      );
      final child = tester.getTopLeft(
        find.text('Fixture child note of the timed step'),
      );
      expect(child.dy, greaterThan(parent.dy));
    });

    testWidgets('FIELD-55, "A reminder that is one step inside a checklist, '
        'such as the FX CCR pre-jump drill, is shown in place, without a '
        'tick.": the reminder is in its place among the rows, with the word '
        '"Reminder" and its number, and no box', (tester) async {
      await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
      final reminder = find.text(
        _en.runReminderNumbered('15', 'Fixture reminder'),
      );
      expect(reminder, findsOneWidget);
      expect(_box('fixture.R47'), findsNothing);
      expect(_more('fixture.R47'), findsNothing);
      final before = tester.getTopLeft(
        find.text(_en.runNumbered('14', 'Fixture optional timed step')),
      );
      final after = tester.getTopLeft(find.text('Fixture last note'));
      final at = tester.getTopLeft(reminder);
      expect(at.dy, greaterThan(before.dy));
      expect(at.dy, lessThan(after.dy));
    });

    testWidgets('FIELD-16: a sub-step with no tick of its own is text where '
        'it is, with no box and no note (decision D86 (a); it was the note '
        'of decision D61 (k))', (tester) async {
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            extra: [
              fixturePlain(
                'fixture.R91',
                RowKind.subStep,
                'Fixture sub-step',
                parentKey: 'fixture.R49',
              ),
            ],
          ),
        ),
      );
      expect(find.text('Fixture sub-step'), findsOneWidget);
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('Fixture sub-step'),
            matching: find.byType(RunRow),
          ),
          matching: find.byType(RunMessage),
        ),
        findsNothing,
      );
      expect(_box('fixture.R91'), findsNothing);
    });

    testWidgets('a row whose kind is not decided says its question and draws '
        'no control', (tester) async {
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            extra: [
              RunRowView(
                key: 'fixture.R92',
                kind: const Undecided('fixture.Q92'),
                text: [fixtureText('Fixture row of no kind')],
              ),
            ],
          ),
        ),
      );
      expect(find.text(_en.runKindNotDecided('fixture.Q92')), findsOneWidget);
      expect(_box('fixture.R92'), findsNothing);
    });
  });

  group('the header and the notes', () {
    testWidgets('FIELD-22, ""Dive Location" and "Dive Buddy" are optional '
        'fields that any checklist can have.": the header rows of the '
        'location and the buddy are text fields that say "Optional" and '
        'save what is typed', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final location = find.widgetWithText(TextField, 'Fixture location:');
      final buddy = find.widgetWithText(TextField, 'Fixture buddy:');
      expect(location, findsOneWidget);
      expect(buddy, findsOneWidget);
      expect(find.text(_en.runOptional), findsAtLeastNWidgets(2));
      await tester.enterText(location, 'Fixture site');
      await tester.enterText(buddy, 'Fixture buddy');
      await tester.pumpAndSettle();
      expect(runs.calls, [
        'saveRunText(41, location, Fixture site)',
        'saveRunText(41, buddy, Fixture buddy)',
      ]);
    });

    testWidgets('FIELD-15, "a checklist has a free notes field": the free '
        'notes are the last field of the list, on several lines, saved as '
        'typed', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView(notes: 'Fixture notes'));
      await pumpRunScreen(tester, runs);
      final notes = find.widgetWithText(TextField, _en.runNotesLabel);
      expect(notes, findsOneWidget);
      expect(tester.widget<TextField>(notes).controller!.text, 'Fixture notes');
      expect(tester.widget<TextField>(notes).maxLines, isNull);
      final last = tester.getTopLeft(find.text('Fixture last note'));
      expect(tester.getTopLeft(notes).dy, greaterThan(last.dy));
      await tester.enterText(notes, 'Fixture notes\nsecond line');
      await tester.pumpAndSettle();
      expect(runs.calls, [
        'saveRunText(41, notes, Fixture notes\nsecond line)',
      ]);
    });

    testWidgets('CHK-08, "The date needs to be changeable by hand (it is a '
        'pre-filled editable field)": the date and the time of the run are '
        'shown in fields, and a date typed is saved with the time', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final date = find.widgetWithText(TextField, 'Fixture date:').first;
      final time = find.widgetWithText(TextField, _en.runTimeLabel);
      expect(tester.widget<TextField>(date).controller!.text, '2026-12-06');
      expect(tester.widget<TextField>(time).controller!.text, '08:15');
      await tester.enterText(date, '2026-12-05');
      await tester.pumpAndSettle();
      await tester.enterText(time, '07:40');
      await tester.pumpAndSettle();
      expect(runs.calls, [
        'saveDateTime(41, 2026-12-05, 08:15)',
        // The date field left for the time: the diver settles on the date
        // typed, an earlier day than the one the run had (REQUIREMENTS.md,
        // line 172; his "a" to FU8; the review of round B of his answers of
        // 2026-12-25, M1).
        'saveDateTime(41, 2026-12-05, 08:15, settled from 2026-12-06)',
        'saveDateTime(41, 2026-12-05, 07:40)',
      ]);
    });

    testWidgets('a date refused because a position would not hold exactly '
        'one cell keeps the date of the run and says which positions, with '
        'a way to the unit (decision D61 (a))', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..saveOutcomes[FakeRunWrite.saveDateTime] = RefusedCellsAtDate([
          const RunNoCellAtPosition(2),
        ]);
      await pumpRunScreen(tester, runs);
      await tester.enterText(
        find.widgetWithText(TextField, 'Fixture date:').first,
        '2025-01-05',
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.runDateRefused('2025-01-05', '2')), findsOneWidget);
      expect(find.text(_en.runOpenUnit), findsOneWidget);
    });

    testWidgets('a time that is not HH:MM is not saved, and says so in the '
        'neutral style once the field is left', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await tester.enterText(
        find.widgetWithText(TextField, _en.runTimeLabel),
        '7:4',
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.runTimeErrorShape), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(_en.runTimeErrorShape), findsOneWidget);
      expect(runs.calls, isEmpty);
    });
  });

  group('the list', () {
    testWidgets('CHK-06, "A scrollable checklist is probably the best '
        'format." and no "fields that appears over time": every row of the '
        'run is built in ONE scrolling list from the first frame, in the '
        'order of the view, and a tick adds no field', (tester) async {
      final view = sidewinderShapedView();
      final runs = fakeRunsWith(view);
      await pumpRunScreen(tester, runs);
      expect(find.byKey(const Key('runList')), findsOneWidget);
      expect(
        find.ancestor(
          of: find.byKey(const Key('runList')),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
        reason: 'one list, in no other',
      );
      final rows = find.byType(RunRow);
      expect(rows, findsNWidgets(view.rows.length));
      final keys = [
        for (final element in rows.evaluate())
          (element.widget as RunRow).row.key,
      ];
      expect(keys, [for (final row in view.rows) row.key]);
      final fields = find.byType(TextField).evaluate().length;
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          states: {
            for (final row in view.rows)
              if (row.step != null) row.key: AnswerState.passed,
          },
        ),
      );
      expect(find.byType(TextField).evaluate().length, fields);
    });

    testWidgets('the progress in the bar counts the steps answered of the '
        'steps of the run: the reminders and the notes are not counted', (
      tester,
    ) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          states: {
            'fixture.R8': AnswerState.passed,
            'fixture.R9': AnswerState.failed,
            'fixture.R15': AnswerState.skipped,
          },
        ),
      );
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runProgress('3', '14')), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const Key('runProgress'))),
        matchesSemantics(label: _en.runProgressSpoken(3, 14)),
      );
    });

    testWidgets('the draft notice is not shown at the top of a running '
        'checklist (docs/HANDOFF.md, "The sheet of the application\'s '
        'texts"; the plan of the trip build, section 1, point 10)', (
      tester,
    ) async {
      await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
      expect(find.byType(DraftNotice), findsNothing);
      expect(find.text(_en.homeDraftNotice), findsNothing);
    });

    testWidgets('what the view holds about the run as a whole is shown at '
        'the top, never dropped', (tester) async {
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            unplaced: [
              RunWarningAt(
                fixtureWarning(
                  WarningLevel.warning,
                  cause: WarningCause.notJudgedAtClosing,
                ),
              ),
            ],
          ),
        ),
      );
      final line = find.text(
        _en.warningLine(
          _en.warningLevelWarning,
          _en.runWarningNotJudgedAtClosing,
        ),
      );
      expect(line, findsOneWidget);
      expect(
        tester.getTopLeft(line).dy,
        lessThan(tester.getTopLeft(find.text('Fixture diver:')).dy),
      );
    });

    testWidgets('a closed run is shown read-only: no box to touch, no second '
        'control, no field, and the complete button and the menu are not '
        'placed', (tester) async {
      await pumpRunScreen(
        tester,
        fakeRunsWith(sidewinderShapedView(state: RunState.completed)),
      );
      expect(find.text(_en.runClosedCompleted), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(IconButton), findsNothing);
      expect(
        tester.getSemantics(_box('fixture.R8')),
        matchesSemantics(
          label: _en.runBoxReadOnly('1', _en.runStateNotAnswered),
          hasCheckedState: true,
        ),
      );
    });

    testWidgets('a run that cannot be read says so, in progress or closed, '
        'and shows nothing of its rows', (tester) async {
      final runs = FakeRunsRepository()
        ..runs[fixtureRunId] = RunUnreadable(fixtureHead());
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runUnreadableInProgress), findsOneWidget);
      expect(find.byType(RunRow), findsNothing);
      runs.runs[fixtureRunId] = RunUnreadable(
        fixtureHead(state: RunState.aborted),
      );
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(find.text(_en.runUnreadableClosed), findsOneWidget);
    });

    testWidgets('a run cancelled meanwhile is gone, and is read no more: a '
        'new run that takes its number shows nothing new', (tester) async {
      final runs = FakeRunsRepository();
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runGone), findsOneWidget);
      final reads = runs.reads;
      runs.runs[fixtureRunId] = RunOpened(sidewinderShapedView());
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(runs.reads, reads);
      expect(find.text(_en.runGone), findsOneWidget);
      expect(find.byType(RunRow), findsNothing);
    });

    testWidgets('a failed read says so and reads again on "Try again"', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..readFailure = StateError('fixture');
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runReadFailed), findsOneWidget);
      runs.readFailure = null;
      await tester.tap(find.text(_en.commonTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(RunRow), findsWidgets);
    });

    testWidgets('the screen reads again on a change of the fields of a run, '
        'of the runs and of the settings, and not on another change', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      for (final (area, reads) in [
        (DataArea.units, 0),
        (DataArea.runContent, 1),
        (DataArea.runs, 1),
        (DataArea.settings, 1),
      ]) {
        final before = runs.reads;
        runs.emit(DataChange({area}));
        await tester.pumpAndSettle();
        expect(runs.reads - before, reads, reason: area.name);
      }
    });
  });

  group('left and found again', () {
    testWidgets('CHK-27, "it reopens where it was left", the part of the '
        'screen within the life of the process (places in memory): the '
        'screen opens at the row the diver changed last, kept outside the '
        'data of the run', (tester) async {
      final places = MemoryRunPlaces();
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs, places: places);
      await _see(tester, _box('fixture.R42'));
      await tester.tap(_box('fixture.R42'));
      await tester.pumpAndSettle();
      expect(await places.lastChanged(fixtureRunId), 'fixture.R42');
      // Left, then opened again: R42 is in view, the top of the list is not.
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpRunScreen(tester, runs, places: places);
      final view = tester.getRect(find.byKey(const Key('runList')));
      expect(view.contains(tester.getCenter(_box('fixture.R42'))), isTrue);
      expect(
        tester.getRect(find.text('Fixture diver:')).bottom,
        lessThan(view.top),
      );
    });

    testWidgets('with no row changed yet, the screen opens at the first step '
        'not answered; with a row given by the route, at that row', (
      tester,
    ) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          states: {
            for (final key in [
              'fixture.R8',
              'fixture.R9',
              'fixture.R10',
              'fixture.R11',
              'fixture.R13',
              'fixture.R14',
              'fixture.R15',
              'fixture.R18',
              'fixture.R20',
              'fixture.R22',
              'fixture.R24',
            ])
              key: AnswerState.passed,
          },
        ),
      );
      await pumpRunScreen(tester, runs);
      var view = tester.getRect(find.byKey(const Key('runList')));
      expect(view.contains(tester.getCenter(_box('fixture.R35'))), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpRunScreen(tester, runs, focusStepKey: 'fixture.R46');
      view = tester.getRect(find.byKey(const Key('runList')));
      expect(view.contains(tester.getCenter(_box('fixture.R46'))), isTrue);
    });

    testWidgets('CHK-26, "the earlier ticks stay as they are": opened again, '
        'the screen shows every state the run stores, as stored, and writes '
        'nothing by itself', (tester) async {
      final states = {
        'fixture.R8': AnswerState.passed,
        'fixture.R9': AnswerState.failed,
        'fixture.R15': AnswerState.skipped,
      };
      final runs = fakeRunsWith(sidewinderShapedView(states: states));
      await pumpRunScreen(tester, runs);
      for (final MapEntry(:key, :value) in states.entries) {
        final semantics = tester.getSemantics(_box(key));
        expect(
          semantics.flagsCollection.isChecked == CheckedState.isTrue,
          value == AnswerState.passed,
          reason: key,
        );
      }
      expect(find.text(_en.runStatePassed), findsOneWidget);
      expect(find.text(_en.runStateFailed), findsOneWidget);
      expect(
        find.text(_en.runStepStateOptional(_en.runStateSkipped)),
        findsOneWidget,
      );
      expect(runs.calls, isEmpty);
    });
  });

  group('the screen kept on', () {
    testWidgets('PLAT-10, "keep the screen on while a checklist is running": '
        'kept on while a run in progress is shown, released when the screen '
        'is left', (tester) async {
      final awake = FakeScreenAwake();
      await pumpRunScreen(
        tester,
        fakeRunsWith(sidewinderShapedView()),
        awake: awake,
      );
      expect(awake.isOn, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(awake.isOn, isFalse);
      expect(awake.calls, ['keepOn', 'release']);
    });

    testWidgets('PLAT-10, as above: not kept on for a closed run', (
      tester,
    ) async {
      final awake = FakeScreenAwake();
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs, awake: awake);
      expect(awake.isOn, isTrue);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(state: RunState.completed),
      );
      expect(awake.isOn, isFalse);
    });

    testWidgets('PLAT-10, as above: released when the application leaves the '
        'screen, and asked again when it comes back to the foreground', (
      tester,
    ) async {
      final awake = FakeScreenAwake();
      await pumpRunScreen(
        tester,
        fakeRunsWith(sidewinderShapedView()),
        awake: awake,
      );
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      expect(awake.isOn, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(awake.isOn, isTrue);
      expect(awake.calls, ['keepOn', 'release', 'keepOn']);
    });
  });

  group('a screen on top (decision D62 (e))', () {
    testWidgets('a screen put on top keeps the run screen as it was under '
        'it: what is typed, the writes that run, the field that had the '
        'focus; the phone may sleep while the run is under it', (tester) async {
      final awake = FakeScreenAwake();
      final runs = fakeRunsWith(sidewinderShapedView())
        ..holdWrites = Completer<void>();
      await pumpRunScreen(tester, runs, awake: awake);
      final field = find.widgetWithText(TextField, 'Fixture location:');
      await tester.enterText(field, 'Fixture');
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Fixture screen on top')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Fixture screen on top'), findsOneWidget);
      expect(awake.isOn, isFalse);
      // The write asked before ends while the run is under the other screen.
      runs.holdWrites!.complete();
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      expect(awake.isOn, isTrue);
      expect(tester.widget<TextField>(field).controller!.text, 'Fixture');
      expect(
        tester.widget<TextField>(field).focusNode!.hasFocus,
        isTrue,
        reason: 'the focus comes back to the field',
      );
      expect(runs.calls, ['saveRunText(41, location, Fixture)']);
    });
  });

  group('the real shipped Sidewinder list', () {
    testWidgets('every row of the generated Sidewinder list is drawn, in '
        'order, with its kind: a box on each step, none on a reminder or a '
        'note (the view built from the file without the repository: its '
        'worksheets and its application texts are not built here)', (
      tester,
    ) async {
      final view = shippedSidewinderView();
      await pumpRunScreen(tester, fakeRunsWith(view));
      expect(tester.takeException(), isNull);
      expect(find.byType(RunRow), findsNWidgets(view.rows.length));
      for (final row in view.rows) {
        final kind = row.kind.valueOrNull;
        expect(
          _box(row.key),
          row.step == null ? findsNothing : findsOneWidget,
          reason: row.key,
        );
        if (kind == RowKind.reminder) expect(row.step, isNull, reason: row.key);
      }
      // A placeholder of a value of another row is drawn as a visible blank
      // while nothing is typed (row R9 shows the depth of R4).
      expect(find.textContaining(placeholderBlank), findsWidgets);
    });
  });

  testWidgets('the fields of a value in a per-cell row are drawn one per '
      'cell, in the order of the positions', (tester) async {
    await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
    final fields = [
      for (var p = 1; p <= 3; p++)
        // Each labelled above it, not inside it (decision D72 (b)).
        find.descendant(
          of: find.ancestor(
            of: find.text(_en.runCellValue('$p', 'Fixture typed one')),
            matching: find.byType(RunNumberField),
          ),
          matching: find.byType(TextField),
        ),
    ];
    for (final field in fields) {
      expect(field, findsOneWidget);
    }
    expect(
      tester.getTopLeft(fields[0]).dy,
      lessThan(tester.getTopLeft(fields[1]).dy),
    );
    expect(
      tester.getTopLeft(fields[1]).dy,
      lessThan(tester.getTopLeft(fields[2]).dy),
    );
    expect(find.byType(RunNumberField), findsWidgets);
  });
}
