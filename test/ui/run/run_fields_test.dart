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

// The fields and the judgements of the run screen (task S of the trip
// build; map of M5, C.2 items 2 to 5, C.4 and E.3), on the fake runs
// repository with the INVENTED view of run_fields.dart. Every number, limit,
// question and cell here is an INVENTED test fixture; the duration of a
// shipped timed row is read from the generated Sidewinder file by the timer
// model, never typed.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart' show rowTimerOf;
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/run/run_duration_field.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart';
import 'package:universal_ccr_checklist/widgets/date_field/field_message_line.dart';

import '../../support/fake_runs_repository.dart';
import '../../timers/support/timer_fixtures.dart';
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _fr = lookupAppLocalizations(const Locale('fr'));

/// TEST FIXTURE, INVENTED: a number of the tests.
final ExactDecimal _nine5 = ExactDecimal.parse('9.5');

/// The call of the fake for a save of a number, written as the fake writes
/// it (test/support/fake_runs_repository.dart).
String _numberCall(
  String step,
  String key,
  Object subject,
  Object? number,
  String? typed,
  RunUnit unit,
) => 'saveNumber(41, $step, $key, $subject, $number, $typed, $unit)';

/// The field labelled [label]: its label is drawn in it, or above it for
/// a field of the worksheet (decision D72 (b)).
Finder _field(String label) => find
    .descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(RunNumberField),
      ),
      matching: find.byType(TextField),
    )
    .first;

/// The text field of the number field of the value [valueKey], at the
/// position [cell] for a value per cell.
Finder _numberField(String valueKey, {int? cell}) => find.descendant(
  of: find.byWidgetPredicate(
    (w) =>
        w is RunNumberField &&
        w.slot.target?.valueKey == valueKey &&
        (cell == null || w.slot.position?.position == cell),
  ),
  matching: find.byType(TextField),
);

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

const RunUnit _percent = RunUnitOfFile(FormatUnit.percent);

// FIELD-67: the sentence of his "all yes" of 2026-12-25 to W27, from his
// answer U3 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W27), written at the end of line 78 of REQUIREMENTS.md by round A. The
// two texts typed below are the two examples of the sentence.
final String _field67 = quoteOf(
  'L78: "A number typed with something around it (a space, as in " 10.2", '
  'or a unit, as in "52 mV") is refused and a message is shown."',
);
const RunUnit _millivolts = RunUnitOfFile(FormatUnit.millivolts);

void main() {
  group('a number typed', () {
    testWidgets('CHK-07, "every time a field is changed, we need to save the '
        'current state of the checklist", the part of the screen: each '
        'change of a number field is saved at once, as it stands', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '9');
      await _type(tester, field, '9.');
      await _type(tester, field, '9.5');
      await _type(tester, field, '');
      expect(runs.calls, [
        _numberCall(
          'fixture.R13',
          'fixture.V8',
          const AboutNothing(),
          ExactDecimal.parse('9'),
          null,
          _percent,
        ),
        _numberCall(
          'fixture.R13',
          'fixture.V8',
          const AboutNothing(),
          null,
          '9.',
          _percent,
        ),
        _numberCall(
          'fixture.R13',
          'fixture.V8',
          const AboutNothing(),
          _nine5,
          null,
          _percent,
        ),
        _numberCall(
          'fixture.R13',
          'fixture.V8',
          const AboutNothing(),
          null,
          null,
          _percent,
        ),
      ]);
    });

    testWidgets('a text that is not a number yet is saved as typed, never '
        'rounded or completed, and shown as "not a number yet" once the '
        'field is left (decision D61 (b))', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '9,');
      expect(find.text(_en.runNotANumber), findsNothing);
      await _leave(tester);
      expect(tester.widget<TextField>(field).controller!.text, '9,');
      expect(find.text(_en.runNotANumber), findsOneWidget);
      expect(runs.calls.single, contains(', null, 9,, '));
      // The view gives it back as typed: the field shows it as typed.
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          entries: {'fixture.V8': const RunEntryTyping('9,')},
        ),
      );
      expect(tester.widget<TextField>(field).controller!.text, '9,');
    });

    // The two examples of the sentence, and two more numbers with something
    // around them that the examples do not show: a space AFTER the number,
    // and a unit with no space (review 1 of round H, Must 3).
    for (final (typed, which) in [
      (' 10.2', 'one of its two examples'),
      ('52 mV', 'one of its two examples'),
      ('10.2 ', 'a space after the number'),
      ('52mV', 'a unit with no space'),
      // The unit of a percentage, typed with a space and with none (the
      // second review of round H, point 1); the unit of each kind of field
      // of a run: run_fields_units_real_test.dart.
      ('21 %', 'the unit of a percentage, with a space'),
      ('21%', 'the unit of a percentage, with no space'),
    ]) {
      testWidgets('FIELD-67, "$_field67": "$typed", $which, '
          'typed in a field of a value and in a millivolt field of the '
          'worksheet, is refused: no number is saved, only the text as typed, '
          'which the field keeps; once the field is left, the message says it '
          'is not a number', (tester) async {
        final runs = fakeRunsWith(sidewinderShapedView());
        await pumpRunScreen(tester, runs);
        for (final field in [
          _numberField('fixture.V8'),
          _field(_en.runCellValue('1', 'Fixture typed one')),
        ]) {
          runs.calls.clear();
          await _type(tester, field, typed);
          expect(tester.widget<TextField>(field).controller!.text, typed);
          expect(runs.calls, isNotEmpty);
          for (final call in runs.calls) {
            expect(call, contains(', null, $typed, '));
          }
          expect(find.text(_en.runNotANumber), findsNothing);
          await _leave(tester);
          expect(tester.widget<TextField>(field).controller!.text, typed);
          expect(find.text(_en.runNotANumber), findsOneWidget);
          // The next field typed: the message stays under this one only.
          await _type(tester, field, '');
          await _leave(tester);
        }
      });
    }

    testWidgets('the decimal mark of the phone\'s region: a stored number is '
        'shown with a comma on a French phone and a point on an English one, '
        'and both marks are read', (tester) async {
      final view = sidewinderShapedView(
        entries: {'fixture.V8': RunEntryNumber(_nine5)},
      );
      final runs = fakeRunsWith(view);
      await pumpRunScreen(
        tester,
        runs,
        locale: const Locale('fr'),
        phone: const Locale('fr', 'FR'),
      );
      final field = _numberField('fixture.V8');
      expect(tester.widget<TextField>(field).controller!.text, '9,5');
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpRunScreen(
        tester,
        fakeRunsWith(view),
        phone: const Locale('en', 'GB'),
      );
      expect(
        tester.widget<TextField>(_numberField('fixture.V8')).controller!.text,
        '9.5',
      );
      await _type(tester, _numberField('fixture.V8'), '9,5');
      expect(
        tester.widget<TextField>(_numberField('fixture.V8')).controller!.text,
        '9,5',
      );
    });

    testWidgets('a millivolt field takes no minus sign (decision D61 (c)): '
        'a minus typed, then a 9, gives 9; another field does take it (a '
        'text PASTED with a minus: run_fields_minus_test.dart)', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final cell = _field(_en.runCellValue('1', 'Fixture typed one'));
      // Typed key by key: the minus, then the 9 (one edit of the whole
      // "-9" is a paste, which the field now keeps as pasted, refused: the
      // review of round D, S2).
      await _type(tester, cell, '-');
      await _type(tester, cell, '9');
      expect(tester.widget<TextField>(cell).controller!.text, '9');
      expect(
        tester.widget<TextField>(cell).keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      expect(runs.calls.single, contains(', 9, null, '));
      runs.calls.clear();
      await _type(tester, _numberField('fixture.V8'), '-9');
      expect(
        runs.calls.single,
        _numberCall(
          'fixture.R13',
          'fixture.V8',
          const AboutNothing(),
          ExactDecimal.parse('-9'),
          null,
          _percent,
        ),
      );
    });

    testWidgets('a read that comes back never replaces the field that has '
        'the focus', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '12');
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          entries: {'fixture.V8': RunEntryNumber(ExactDecimal.parse('1'))},
        ),
      );
      expect(tester.widget<TextField>(field).controller!.text, '12');
      // Once the field is left, what the view stores is shown.
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          entries: {'fixture.V8': RunEntryNumber(ExactDecimal.parse('12'))},
        ),
      );
      await _leave(tester);
      expect(tester.widget<TextField>(field).controller!.text, '12');
    });

    testWidgets('a save that fails keeps what is typed and says "not saved" '
        'in place, in the neutral line, never red', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..failures[FakeRunWrite.saveNumber] = StateError('fixture');
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '12');
      expect(tester.widget<TextField>(field).controller!.text, '12');
      final line = find.ancestor(
        of: find.text(_en.runNotSaved),
        matching: find.byType(FieldMessageLine),
      );
      expect(line, findsOneWidget);
      final text = tester.widget<Text>(find.text(_en.runNotSaved));
      final context = tester.element(line);
      expect(text.style?.color, Theme.of(context).colorScheme.onSurface);
      // A save refused because the database cannot store it says so too.
      runs.failures.clear();
      runs.saveOutcomes[FakeRunWrite.saveNumber] =
          const SaveRefusedNotStorable();
      await _type(tester, field, '123');
      expect(find.text(_en.runNotSaved), findsNothing);
      expect(find.text(_en.runNotSavedNotStorable), findsOneWidget);
      expect(tester.widget<TextField>(field).controller!.text, '123');
    });
  });

  group('what a field says', () {
    testWidgets('"Required" in words before any touch; "missing" only where '
        'the view says that it stops a completion, not on a step not '
        'passed', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runRequired), findsWidgets);
      expect(find.text(_en.runMissing), findsNothing);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          states: {'fixture.R13': AnswerState.passed},
          blocks: {'fixture.V8': true},
        ),
      );
      expect(find.text(_en.runMissing), findsOneWidget);
    });

    testWidgets('FIELD-19, "for the millivolts of the O2 sensors, in air and '
        'in oxygen, a tick is not enough, the value must be written.", the '
        'part of the screen: one field per cell says "Required" before any '
        'touch, and "missing" where the view says the tick is not enough', (
      tester,
    ) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          states: {'fixture.R11': AnswerState.passed},
          blocks: {'fixture.C1': true},
        ),
      );
      await pumpRunScreen(tester, runs);
      for (var p = 1; p <= 3; p++) {
        final field = _field(_en.runCellValue('$p', 'Fixture typed one'));
        expect(field, findsOneWidget);
        expect(
          tester.getSemantics(field).label,
          contains(_en.runRequired),
          reason: 'cell $p',
        );
      }
    });

    testWidgets('FIELD-14, "Scrubber time: in scope as an optional field", '
        'the part of the screen: an optional number field says "Optional", '
        'saves what is typed, and is never "missing"', (tester) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(states: {'fixture.R18': AnswerState.passed}),
      );
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V12');
      expect(tester.getSemantics(field).label, contains(_en.runOptional));
      await _type(tester, field, '2');
      expect(
        runs.calls.single,
        _numberCall(
          'fixture.R18',
          'fixture.V12',
          const AboutNothing(),
          ExactDecimal.parse('2'),
          null,
          const RunUnitOfFile(FormatUnit.hours),
        ),
      );
      await _leave(tester);
      expect(find.text(_en.runMissing), findsNothing);
    });

    testWidgets('the unit is beside the field as the view gives it: a depth '
        'in the unit of the setting, a weight whose unit is not decided '
        'with its question', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runUnitMetres), findsOneWidget);
      expect(find.text(_en.runUnitNotDecided('fixture.Q9')), findsOneWidget);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(system: RunSystem.imperial),
      );
      expect(find.text(_en.runUnitFeet), findsOneWidget);
      expect(find.text(_en.runUnitMetres), findsNothing);
    });

    testWidgets('a placeholder of a value of another row shows its number '
        'with the unit of the setting, and a visible blank while nothing is '
        'typed', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      expect(
        find.text(
          _en.runNumbered(
            '2',
            'Fixture step at the depth of $placeholderBlank',
          ),
        ),
        findsOneWidget,
      );
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          entries: {'fixture.V1': RunEntryNumber(ExactDecimal.parse('12'))},
        ),
      );
      expect(
        find.text(
          _en.runNumbered(
            '2',
            'Fixture step at the depth of '
                '${_en.runNumberWithUnit('12', _en.runUnitMetres)}',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a value this version cannot take (a choice) says so where '
        'it is, never an empty space (decision D61 (k)); a value in hours '
        'and minutes no longer says it (decision D91)', (tester) async {
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            extra: [
              fixtureStep(
                'fixture.R94',
                94,
                'Fixture step with a choice',
                values: [
                  RunValueView(
                    valueKey: 'fixture.V94',
                    type: const Known(ValueType.choice),
                    spec: fixtureSpec(const RunNoUnit()),
                    slots: [fixtureSlot('fixture.R94', 'fixture.V94')],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.text(_en.runCannotBeTyped), findsOneWidget);
      expect(find.byType(RunDurationField), findsOneWidget);
    });

    testWidgets('a position with no cell, with several cells, or with a cell '
        'that takes no value gets no field and a sentence that says why', (
      tester,
    ) async {
      RunValueSlot slot(RunPosition position) =>
          RunValueSlot(position: position, entry: const RunEntryEmpty());
      final runs = fakeRunsWith(
        sidewinderShapedView(
          extra: [
            fixtureStep(
              'fixture.R93',
              93,
              'Fixture step of the positions',
              values: [
                RunValueView(
                  valueKey: 'fixture.V93',
                  type: const Known(ValueType.cellMillivoltsInAir),
                  spec: fixtureSpec(_millivolts),
                  label: Known(LocalizedText.english('Fixture reading')),
                  slots: [
                    slot(const RunNoCellAtPosition(1)),
                    slot(RunCellsAtPosition(2, cellIds: const [7, 8])),
                    slot(
                      const RunCellAtPosition(
                        3,
                        cellId: 9,
                        takesNoValue: WaitsFor('fixture.Q93'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runCellNone('1')), findsOneWidget);
      expect(find.text(_en.runCellSeveral('2')), findsOneWidget);
      expect(
        find.text(
          _en.runCellTakesNoValue('3', _en.runNotDecidedYet('fixture.Q93')),
        ),
        findsOneWidget,
      );
      for (var p = 1; p <= 3; p++) {
        expect(
          find.widgetWithText(
            TextField,
            _en.runCellValue('$p', 'Fixture reading'),
          ),
          findsNothing,
        );
      }
    });
  });

  group('the judgements in place', () {
    testWidgets('the warnings of a value wait until its field loses the '
        'focus; then every warning placed on it is drawn, each by the word '
        'of its level, in the colours of its level (decisions D37, D61 '
        '(f))', (tester) async {
      final low = RunWarningAt(
        fixtureWarning(
          WarningLevel.warning,
          stepKey: 'fixture.R13',
          cause: WarningCause.valueLimit,
          side: LimitSide.low,
          number: ExactDecimal.parse('7.5'),
          numberRaises: true,
          unit: FormatUnit.percent,
        ),
      );
      final high = RunWarningAtLeast(
        fixtureWarning(
          WarningLevel.info,
          stepKey: 'fixture.R13',
          cause: WarningCause.valueLimit,
          side: LimitSide.high,
          number: ExactDecimal.parse('80'),
          numberRaises: false,
          unit: FormatUnit.percent,
        ),
        mayBeHigher: const [WaitsFor('fixture.Q5')],
      );
      final open = const RunNotJudged(
        NotJudged(
          place: RunPlace(stepKey: 'fixture.R13'),
          what: 'fixture.limit',
          why: WaitsFor('fixture.Q6'),
        ),
      );
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '7');
      final judged = sidewinderShapedView(
        entries: {'fixture.V8': RunEntryNumber(ExactDecimal.parse('7'))},
        judged: {
          'fixture.V8': [low, high, open],
        },
      );
      await showRead(tester, runs, judged);
      final lowText = _en.warningLine(
        _en.warningLevelWarning,
        _en.runWarningAtOrBelow(_en.runNumberWithUnit('7.5', '%')),
      );
      final highText = _en.runWarningAtLeast(
        _en.warningLevelInfo,
        'fixture.Q5',
        _en.runWarningAbove(_en.runNumberWithUnit('80', '%')),
      );
      final openText = _en.runNotDecidedYet('fixture.Q6');
      expect(find.text(lowText), findsNothing, reason: 'still typing');
      await _leave(tester);
      expect(find.text(lowText), findsOneWidget);
      expect(find.text(highText), findsOneWidget);
      expect(find.text(openText), findsOneWidget);
      final context = tester.element(find.text(lowText));
      final box = tester.widget<NoticeBox>(
        find.ancestor(of: find.text(lowText), matching: find.byType(NoticeBox)),
      );
      expect(box.style, levelStyle(context, WarningLevel.warning));
      final neutral = tester.widget<NoticeBox>(
        find.ancestor(
          of: find.text(openText),
          matching: find.byType(NoticeBox),
        ),
      );
      expect(neutral.style, isNull);
    });

    testWidgets('nothing is drawn when the view places nothing: the screen '
        'computes no warning from what is typed', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      // A number far from anything, with no judgement in the view.
      await _type(tester, _numberField('fixture.V8'), '999');
      await _leave(tester);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          entries: {'fixture.V8': RunEntryNumber(ExactDecimal.parse('999'))},
        ),
      );
      expect(find.byType(NoticeBox), findsOneWidget, reason: 'R10 only');
    });

    testWidgets('a limit is written with the decimal mark of the phone', (
      tester,
    ) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          judged: {
            'fixture.V14': [
              RunWarningAt(
                fixtureWarning(
                  WarningLevel.warning,
                  stepKey: 'fixture.R20',
                  cause: WarningCause.valueLimit,
                  side: LimitSide.low,
                  number: ExactDecimal.parse('7.5'),
                  numberRaises: true,
                  unit: FormatUnit.volts,
                ),
              ),
            ],
          },
        ),
      );
      await pumpRunScreen(
        tester,
        runs,
        locale: const Locale('fr'),
        phone: const Locale('fr', 'FR'),
      );
      expect(
        find.text(
          _fr.warningLine(
            _fr.warningLevelWarning,
            _fr.runWarningAtOrBelow(_fr.runNumberWithUnit('7,5', 'V')),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('CHK-19, "The warning is shown on the home screen, during '
        'the checklist and as a notification.", the part "during the '
        'checklist": the age of each cell at the date of the run, with the '
        'warnings of its age judged by the view', (tester) async {
      await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
      for (var p = 1; p <= 3; p++) {
        expect(
          find.text(_en.runCellAge('$p', _en.ageMonths(12 - p), '2026-0$p-01')),
          findsOneWidget,
        );
      }
      expect(
        find.text(
          _en.warningLine(
            _en.warningLevelInfo,
            _en.cellInstallationDateMissing,
          ),
        ),
        findsOneWidget,
      );
    });
  });

  group('without the parts of M6 (map of M5, C.4)', () {
    testWidgets('the worksheet: one field per cell for the column the row '
        'fills; a computation not done is a dash with ONE line under the '
        'table; a computation that waits for a reading is drawn as nothing; '
        'a computed number as the view gives it; the texts of the worksheet '
        'under it', (tester) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          entries: {
            'fixture.C1.1': RunEntryNumber(ExactDecimal.parse('10')),
            'fixture.C1.2': RunEntryNumber(ExactDecimal.parse('11')),
            'fixture.C3.1': RunEntryNumber(ExactDecimal.parse('48.25')),
          },
        ),
      );
      await pumpRunScreen(tester, runs);
      final dash = find.textContaining(RunWorksheetFallback.notDoneDash);
      expect(dash, findsNWidgets(2), reason: 'cells 1 and 2 at R11');
      // The column waits for a question: the line says that this version
      // does not show it, and names no question (decision D73 (e)).
      expect(
        find.text(_en.worksheetColumnNotDecided('Fixture computed one')),
        findsOneWidget,
      );
      expect(find.textContaining('fixture.Q3'), findsNothing);
      expect(
        find.text(
          _en.runLabelledValue(
            _en.runCellValue('1', 'Fixture computed two'),
            _en.runNumberWithUnit('48.25', 'mV'),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(_en.runCellValue('2', 'Fixture computed two')),
        findsNothing,
      );
      expect(find.text('Fixture text of the worksheet'), findsNWidgets(2));
      // Its label drawn above it, never inside it (decision D72 (b)).
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text(_en.runCellValue('1', 'Fixture typed two')),
            matching: find.byType(RunNumberField),
          ),
          matching: find.byType(TextField),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a value typed in a worksheet is saved on the row that fills '
        'its column, about its cell', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _type(
        tester,
        _field(_en.runCellValue('2', 'Fixture typed one')),
        '10,5',
      );
      expect(
        runs.calls.single,
        _numberCall(
          'fixture.R11',
          'fixture.C1',
          const AboutCell(102),
          ExactDecimal.parse('10.5'),
          null,
          _millivolts,
        ),
      );
    });

    testWidgets('a timed step: the duration in words read from the timer '
        'the view carries (the shipped negative check, built by the timer '
        'model from the generated file), whether the test may go on, and '
        '"time the test yourself"; a duration not decided says its '
        'question; one this version cannot time says so', (tester) async {
      final timer = rowTimerOf(
        rowOf(shippedSidewinder(), 'sidewinder.R35'),
        shippedCellTypes(),
      );
      expect(timer, isA<TimedRow>());
      final duration = (timer as TimedRow).duration;
      final runs = fakeRunsWith(
        sidewinderShapedView(
          r35Timer: RunTimedView(timer: timer, record: TimerRecord.none),
        ),
      );
      await pumpRunScreen(tester, runs);
      final context = tester.element(find.byType(RunTimerFallback).first);
      expect(find.text(durationText(context, duration)), findsOneWidget);
      expect(find.text(keepGoingText(_en, duration)), findsOneWidget);
      expect(find.text(_en.runTimerYourself), findsOneWidget);
      expect(find.text(_en.runTimerNotSupported), findsOneWidget);
      expect(
        find.text(_en.runPrinted('fixture printed duration')),
        findsOneWidget,
      );
      await showRead(tester, runs, sidewinderShapedView());
      expect(find.text(_en.runTimerNotDecided('fixture.Q7')), findsOneWidget);
      expect(runs.calls, isEmpty, reason: 'no timer is saved here');
    });

    testWidgets('a timed step shows the time held that the view stores, and '
        'the judgement of the timer', (tester) async {
      final record = TimerRecord(
        startedAt: DateTime.utc(2026, 12, 6, 8, 30),
        held: const Duration(minutes: 1, seconds: 5),
      );
      final runs = fakeRunsWith(
        sidewinderShapedView(
          r35Timer: RunTimedView(
            timer: const TimerNotDecided(WaitsFor('fixture.Q7')),
            record: record,
            judgements: [
              RunWarningAt(
                fixtureWarning(
                  WarningLevel.warning,
                  stepKey: 'fixture.R35',
                  cause: WarningCause.timedTestStopped,
                ),
              ),
            ],
          ),
        ),
      );
      await pumpRunScreen(tester, runs);
      expect(find.text(_en.runTimerHeld('1:05')), findsOneWidget);
      expect(
        find.text(
          _en.warningLine(
            _en.warningLevelWarning,
            _en.runWarningTimedTestStopped,
          ),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('a write held by the queue: the text typed while it waits is '
      'kept, and a read meanwhile does not replace it', (tester) async {
    final runs = fakeRunsWith(sidewinderShapedView())
      ..holdWrites = Completer<void>();
    await pumpRunScreen(tester, runs);
    final field = _numberField('fixture.V8');
    await _type(tester, field, '4');
    await _leave(tester);
    await showRead(tester, runs, sidewinderShapedView());
    expect(tester.widget<TextField>(field).controller!.text, '4');
    runs.holdWrites!.complete();
    await tester.pumpAndSettle();
  });
}
