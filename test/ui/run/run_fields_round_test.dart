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

// The fields of the run screen after the correction round of the trip
// build (task K2, wave 4): a stale read over a field just left, a number
// with too many decimals, the guards of the text fields, "not saved" on a
// step, a worksheet slot with no target, and the action key that moves on
// to the next field. On the fake runs repository with the INVENTED view of
// run_fixtures.dart: every number, text, cell and question here is an
// INVENTED test fixture.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import '../../support/fake_runs_repository.dart';
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The text field of the number field of the value [valueKey].
Finder _numberField(String valueKey) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is RunNumberField && w.slot.target?.valueKey == valueKey,
  ),
  matching: find.byType(TextField),
);

/// The field labelled [label] (its label is drawn in it).
Finder _field(String label) => find.widgetWithText(TextField, label).first;

String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

bool _focused(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).focusNode!.hasFocus;

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// The diver leaves the field that has the focus, as a touch elsewhere does.
Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

RunEntry _number(String text) => RunEntryNumber(ExactDecimal.parse(text));

/// TEST FIXTURE, INVENTED: a judgement placed on the value [stepKey].
RunJudgementView _warning(String stepKey) =>
    RunWarningAt(fixtureWarning(WarningLevel.warning, stepKey: stepKey));

void main() {
  group('a stale read over a field just left (wave-2-review-s-state.md, '
      '"Should" 3, probe P5)', () {
    testWidgets('a number field: "1", then "12", left; a read made before the '
        'save of "12" ended brings "1": the field keeps "12"; the next read '
        'that brings "12" changes nothing', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '1');
      await _type(tester, field, '12');
      await _leave(tester);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(entries: {'fixture.V8': _number('1')}),
      );
      expect(_text(tester, field), '12');
      await showRead(
        tester,
        runs,
        sidewinderShapedView(entries: {'fixture.V8': _number('12')}),
      );
      expect(_text(tester, field), '12');
      // A read that then brings another value (here, emptied INVENTED by
      // another way) is shown: the field is not frozen.
      await showRead(
        tester,
        runs,
        sidewinderShapedView(entries: {'fixture.V8': _number('7')}),
      );
      expect(_text(tester, field), '7');
    });

    testWidgets('a stale read of what the field held before any typing (the '
        'empty value) does not clear it either', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '4');
      await _leave(tester);
      await showRead(tester, runs, sidewinderShapedView());
      expect(_text(tester, field), '4');
    });

    testWidgets('a text field (the location): "a", then "ab", left; a stale '
        'read of "a" leaves "ab"', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _field('Fixture location:');
      await _type(tester, field, 'a');
      await _type(tester, field, 'ab');
      await _leave(tester);
      await showRead(tester, runs, _withLocation('a'));
      expect(_text(tester, field), 'ab');
      await showRead(tester, runs, _withLocation('ab'));
      await showRead(tester, runs, _withLocation('INVENTED elsewhere'));
      expect(_text(tester, field), 'INVENTED elsewhere');
    });
  });

  group('the guards of the text fields (wave-2-review-s-state.md, "Should" '
      '2: T1, T2, T3)', () {
    testWidgets('T1: a read that comes back never replaces a text field that '
        'has the focus', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _field('Fixture location:');
      await _type(tester, field, 'Fixture typed');
      expect(_focused(tester, field), isTrue);
      await showRead(tester, runs, _withLocation('INVENTED other'));
      expect(_text(tester, field), 'Fixture typed');
    });

    testWidgets('T2: the judgements of a text value wait until its field '
        'loses the focus', (tester) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          judged: {
            'fixture.V9': [_warning('fixture.R14')],
          },
        ),
      );
      await pumpRunScreen(tester, runs);
      final row = find.byWidgetPredicate(
        (w) => w is RunRow && w.row.key == 'fixture.R14',
      );
      Finder boxes() =>
          find.descendant(of: row, matching: find.byType(RunJudgements));
      int shown() => tester
          .widgetList<RunJudgements>(boxes())
          .fold(0, (n, j) => n + j.judgements.length);
      expect(shown(), 1);
      await _type(
        tester,
        find.descendant(of: row, matching: find.byType(TextField)),
        'Fixture',
      );
      expect(shown(), 0);
      await _leave(tester);
      expect(shown(), 1);
    });

    testWidgets('T3: a save that fails keeps what is typed once the field is '
        'left, also when a read of the old value comes back', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..failures[FakeRunWrite.saveRunText] = StateError('fixture');
      await pumpRunScreen(tester, runs);
      final field = _field('Fixture location:');
      await _type(tester, field, 'Fixture typed');
      await _leave(tester);
      expect(find.text(_en.runNotSaved), findsOneWidget);
      // A read for a change elsewhere: the location is still not stored.
      await showRead(
        tester,
        runs,
        sidewinderShapedView(states: {'fixture.R8': AnswerState.passed}),
      );
      expect(_text(tester, field), 'Fixture typed');
      expect(find.text(_en.runNotSaved), findsOneWidget);
    });
  });

  testWidgets('B2: a step whose save fails says "not saved" on its row, in '
      'the neutral line (wave-2-review-s-state.md, "Should" 2)', (
    tester,
  ) async {
    final runs = fakeRunsWith(sidewinderShapedView())
      ..failures[FakeRunWrite.saveStepState] = StateError('fixture');
    await pumpRunScreen(tester, runs);
    final box = find.byKey(const ValueKey('runBox.fixture.R8'));
    await tester.ensureVisible(box);
    await tester.pumpAndSettle();
    await tester.tap(box);
    await tester.pumpAndSettle();
    final row = find.byWidgetPredicate(
      (w) => w is RunRow && w.row.key == 'fixture.R8',
    );
    expect(
      find.descendant(of: row, matching: find.text(_en.runNotSaved)),
      findsOneWidget,
    );
    // The box is free again: a failed save brings no read to wait for.
    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(runs.calls, hasLength(2));
  });

  testWidgets('W1: a worksheet slot with no target, at a row of a run in '
      'progress, draws no field and says why (no field would have a save to '
      'make: wave-2-review-s-state.md, "Should" 2)', (tester) async {
    final runs = fakeRunsWith(
      sidewinderShapedView(extra: [_stepWithASlotWithNoTarget()]),
    );
    await pumpRunScreen(tester, runs);
    final row = find.byWidgetPredicate(
      (w) => w is RunRow && w.row.key == 'fixture.R94',
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (w) => w is RunNumberField && w.slot.position?.position == 2,
        ),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: row,
        matching: find.text(
          _en.runCellTakesNoValue('2', _en.runNotDecidedYet('fixture.Q94')),
        ),
      ),
      findsOneWidget,
    );
    // The other positions take their reading.
    expect(
      find.descendant(
        of: row,
        matching: find.byWidgetPredicate(
          (w) => w is RunNumberField && w.slot.position?.position == 1,
        ),
      ),
      findsOneWidget,
    );
  });

  group('too many decimals (wave-2-review-s-state.md, "Should" 7)', () {
    testWidgets('a text kept as typed with more decimals than the field '
        'takes (stored before the cut of FU9 existed) says "too many '
        'decimals", with the most the field takes; a text that is not a '
        'number yet still says "not a number yet"', (tester) async {
      // INVENTED: the field takes the application's own count of decimals
      // (the view gives none: decision D21). Typed today, such a number is
      // cut (run_fields_cut_decimals_test.dart); a run in progress may still
      // hold a text stored before.
      final most = runFieldDefaultDecimals;
      final typed = '9.${'1' * (most + 1)}';
      final runs = fakeRunsWith(
        sidewinderShapedView(entries: {'fixture.V8': RunEntryTyping(typed)}),
      );
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      expect(_text(tester, field), typed);
      expect(find.text(_en.runTooManyDecimals('$most')), findsOneWidget);
      expect(find.text(_en.runNotANumber), findsNothing);
      await _type(tester, field, '9,');
      await _leave(tester);
      expect(find.text(_en.runNotANumber), findsOneWidget);
      expect(find.text(_en.runTooManyDecimals('$most')), findsNothing);
    });

    testWidgets('the decimals of the file count: a value that takes one '
        'decimal says so at two; on a closed run the text kept says the same', (
      tester,
    ) async {
      // INVENTED: a value of one decimal.
      RunView view({RunState state = RunState.inProgress, RunEntry? entry}) =>
          sidewinderShapedView(
            state: state,
            extra: [
              fixtureStep(
                'fixture.R95',
                95,
                'Fixture step of one decimal',
                values: [
                  RunValueView(
                    valueKey: 'fixture.V95',
                    type: const Known(ValueType.number),
                    spec: fixtureSpec(
                      const RunUnitOfFile(FormatUnit.volts),
                      maxDecimals: 1,
                    ),
                    slots: [
                      fixtureSlot(
                        'fixture.R95',
                        'fixture.V95',
                        entry: entry ?? const RunEntryEmpty(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          );
      final runs = fakeRunsWith(view());
      await pumpRunScreen(tester, runs);
      await _type(tester, _numberField('fixture.V95'), '1.25');
      await _leave(tester);
      expect(find.text(_en.runTooManyDecimals('1')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          view(state: RunState.completed, entry: const RunEntryTyping('1.25')),
        ),
      );
      final row = find.byWidgetPredicate(
        (w) => w is RunRow && w.row.key == 'fixture.R95',
      );
      await tester.ensureVisible(row);
      expect(
        find.descendant(
          of: row,
          matching: find.text(_en.runTooManyDecimals('1')),
        ),
        findsOneWidget,
      );
    });
  });

  group('the action key of the keyboard (wave-2-review-s-a11y.md, "Should" '
      '4)', () {
    testWidgets('a field that is not the last says "next", and its key moves '
        'the focus on to the next field of the screen, past the boxes and '
        'the buttons between them', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final location = _field('Fixture location:');
      await _type(tester, location, 'Fixture');
      expect(
        tester.widget<TextField>(location).textInputAction,
        TextInputAction.next,
      );
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      // The depth of the header comes next, then the buddy.
      final depth = _numberField('fixture.V1');
      expect(_focused(tester, depth), isTrue);
      expect(
        tester.widget<TextField>(depth).textInputAction,
        TextInputAction.next,
      );
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(_focused(tester, _field('Fixture buddy:')), isTrue);
      // From the buddy, past the boxes of the steps, to the first field of a
      // step (the readings of the worksheet).
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      final primary = FocusManager.instance.primaryFocus!;
      final cell = find.descendant(
        of: find.byWidgetPredicate(
          (w) =>
              w is RunNumberField &&
              w.slot.target?.valueKey == 'fixture.C1' &&
              w.slot.position?.position == 1,
        ),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(cell).focusNode, same(primary));
    });

    testWidgets('on a line that holds several fields, the action key moves '
        'the focus to the next field of that line, from its start (the five '
        'languages are written from left to right), then to the line under '
        'it (docs/step-7/reviews/m5/wave-4-review-k2.md, "Should" 4, fault '
        'M7; decision D69 (d))', (tester) async {
      // TEST FIXTURE, INVENTED: no screen of the shipped list puts two
      // fields that move the focus by `focusNextField` on one line (the
      // only such line holds the hours and the minutes of a duration, whose
      // hours move the focus to its minutes themselves): three fields on a
      // line and one under them, each moving on as every field of the run
      // screen does.
      final nodes = [for (var i = 0; i < 4; i++) FocusNode()];
      addTearDown(() {
        for (final n in nodes) {
          n.dispose();
        }
      });
      Widget field(int i) => SizedBox(
        width: 120,
        child: TextField(
          key: ValueKey('invented.$i'),
          focusNode: nodes[i],
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => focusNextField(nodes[i]),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Row(children: [field(0), field(1), field(2)]),
                field(3),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('invented.0')));
      await tester.pump();
      for (final expected in [1, 2, 3]) {
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pump();
        expect(
          [for (final n in nodes) n.hasFocus],
          [for (var i = 0; i < 4; i++) i == expected],
          reason: 'field $expected next',
        );
      }
    });

    testWidgets('on the last field of the screen that moves on (before the '
        'free notes, which write a new line), the key moves to the notes; '
        'with no field after it, the key leaves the field and the keyboard '
        'closes, as "done" does', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final notes = _field(_en.runNotesLabel);
      expect(
        tester.widget<TextField>(notes).textInputAction,
        TextInputAction.newline,
      );
      // The last field before the notes: the second half of the worksheet,
      // cell 3.
      final last = find.descendant(
        of: find.byWidgetPredicate(
          (w) =>
              w is RunNumberField &&
              w.slot.target?.valueKey == 'fixture.C3' &&
              w.slot.position?.position == 3,
        ),
        matching: find.byType(TextField),
      );
      await _type(tester, last, '5');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(_focused(tester, notes), isTrue);
      // A field with none after it: the INVENTED screen of two fields.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_twoFields());
      await tester.enterText(find.byType(TextField).first, 'a');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(_focused(tester, find.byType(TextField).last), isTrue);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context?.widget,
        isNot(isA<EditableText>()),
      );
      expect(_focused(tester, find.byType(TextField).first), isFalse);
      expect(_focused(tester, find.byType(TextField).last), isFalse);
    });
  });
}

/// TEST FIXTURE: the view with [location] stored.
RunView _withLocation(String location) {
  final view = sidewinderShapedView();
  return RunView(
    head: view.head,
    diverName: view.diverName,
    location: location,
    buddy: view.buddy,
    notes: view.notes,
    unitCellCount: view.unitCellCount,
    appTextsLanguage: view.appTextsLanguage,
    headers: view.headers,
    sections: view.sections,
  );
}

/// TEST FIXTURE, INVENTED: a step whose worksheet has, at position 2, a cell
/// that takes no value (no target).
RunRowView _stepWithASlotWithNoTarget() {
  final sheet = fixtureWorksheet(stepKey: 'fixture.R94', firstHalf: true);
  final lines = [
    for (final line in sheet.lines)
      if (line.position.position != 2)
        line
      else
        RunWorksheetLine(
          position: const RunCellAtPosition(
            2,
            cellId: 102,
            takesNoValue: WaitsFor('fixture.Q94'),
          ),
          cells: [
            RunWorksheetTyped(
              RunValueSlot(
                position: const RunCellAtPosition(
                  2,
                  cellId: 102,
                  takesNoValue: WaitsFor('fixture.Q94'),
                ),
                entry: const RunEntryEmpty(),
              ),
              atThisRow: true,
            ),
            ...line.cells.skip(1),
          ],
        ),
  ];
  return fixtureStep(
    'fixture.R94',
    94,
    'Fixture step with a slot with no target',
    worksheets: [
      RunWorksheetView(
        worksheetId: sheet.worksheetId,
        title: sheet.title,
        columns: sheet.columns,
        lines: lines,
        shows: sheet.shows,
      ),
    ],
  );
}

/// TEST FIXTURE: two text fields of the run screen, alone on a screen.
Widget _twoFields() => MaterialApp(
  theme: AppThemes.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: Column(
      children: [
        for (final label in ['Fixture first', 'Fixture last'])
          RunTextField(
            stored: null,
            label: label,
            spokenName: label,
            readOnly: false,
            save: (_) async => const WriteDone<SaveOutcome>(Saved()),
          ),
      ],
    ),
  ),
);
