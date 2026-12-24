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

// A value of an optional step that is not passed is not called "Required"
// (decision D73 (d)): on a device, a failed optional step said "Failed
// (optional step)" with "Required" just under its empty field
// (docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG", point 9;
// picture 38-run-step7-failed.png). REQUIREMENTS.md, line 84: "A mandatory
// value of an optional step is needed only when the step is ticked."
//
// The words are chosen in ONE place (requirementText), for the plain field
// of a step, its text field, and the bare field of the worksheet drawn cell
// by cell on a phone. On the INVENTED view of run_fixtures.dart with
// INVENTED rows added at its end (their keys and texts say "fixture").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/parts/m6_run_row_parts.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';

import 'parts/support/parts_fixtures.dart' show FakeTimerAlerts;
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The sentence of REQUIREMENTS.md that the new words come from.
const String _line84 =
    'FIELD-59, REQUIREMENTS.md line 84: "A mandatory value of an optional step is '
    'needed only when the step is ticked."';

/// TEST FIXTURE, INVENTED: a required number value of the row [step].
RunValueView _number(String step) => RunValueView(
  valueKey: '$step.V',
  type: const Known(ValueType.number),
  spec: fixtureSpec(const RunUnitOfFile(FormatUnit.bar)),
  label: Known(LocalizedText.english('Fixture value of $step')),
  slots: [fixtureSlot(step, '$step.V')],
);

/// TEST FIXTURE, INVENTED: a required text value of the row [step].
RunValueView _text(String step) => RunValueView(
  valueKey: '$step.T',
  type: const Known(ValueType.text),
  spec: fixtureSpec(const RunNoUnit()),
  label: Known(LocalizedText.english('Fixture text of $step')),
  slots: [fixtureSlot(step, '$step.T')],
);

/// The INVENTED rows of the cases: key, tick, state, and the words the
/// screen must say under their required values.
final List<(String, Decided<Tick>, AnswerState, bool)> _cases = [
  ('fixture.X1', const Known(Tick.optional), AnswerState.notAnswered, true),
  ('fixture.X2', const Known(Tick.optional), AnswerState.failed, true),
  ('fixture.X3', const Known(Tick.optional), AnswerState.skipped, true),
  ('fixture.X4', const Known(Tick.optional), AnswerState.passed, false),
  ('fixture.X5', const Known(Tick.mandatory), AnswerState.notAnswered, false),
  ('fixture.X6', const Known(Tick.mandatory), AnswerState.failed, false),
  ('fixture.X7', const Undecided('fixture.Q9'), AnswerState.notAnswered, false),
];

/// The worksheet rows: an optional step failed and a mandatory step.
const String _sheetOptional = 'fixture.X8';
const String _sheetMandatory = 'fixture.X9';

RunView _view() => sidewinderShapedView(
  extra: [
    for (final (i, (key, tick, state, _)) in _cases.indexed)
      fixtureStep(
        key,
        101 + i,
        'Fixture step $key',
        decidedTick: tick,
        state: state,
        values: [_number(key), _text(key)],
      ),
    fixtureStep(
      _sheetOptional,
      120,
      'Fixture worksheet step, optional',
      tick: Tick.optional,
      state: AnswerState.failed,
      worksheets: [fixtureWorksheet(stepKey: _sheetOptional, firstHalf: true)],
    ),
    fixtureStep(
      _sheetMandatory,
      121,
      'Fixture worksheet step, mandatory',
      worksheets: [fixtureWorksheet(stepKey: _sheetMandatory, firstHalf: true)],
    ),
  ],
);

/// The number fields of the row [step].
Finder _numberFieldsOf(String step) => find.byWidgetPredicate(
  (w) => w is RunNumberField && w.slot.target?.stepKey == step,
  skipOffstage: false,
);

/// The text field of the row [step].
Finder _textFieldOf(String step) => find.byWidgetPredicate(
  (w) => w is RunTextField && w.label == 'Fixture text of $step',
  skipOffstage: false,
);

/// The words drawn under the field [field].
Finder _drawn(Finder field, String words) => find.descendant(
  of: field,
  matching: find.text(words, skipOffstage: false),
  skipOffstage: false,
);

/// Whether what a screen reader hears of a field under [field] ends with
/// [words].
bool _heard(WidgetTester tester, Finder field, String words) {
  final labels = [
    for (final element
        in find
            .descendant(
              of: field,
              matching: find.byType(Semantics, skipOffstage: false),
              skipOffstage: false,
            )
            .evaluate())
      (element.widget as Semantics).properties.label ?? '',
  ];
  return labels.any((label) => label.endsWith(', $words'));
}

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpRunScreen(
    tester,
    fakeRunsWith(_view()),
    parts: M6RunRowParts(now: fixtureNow, alerts: FakeTimerAlerts()),
  );
}

void main() {
  group('the words, chosen in one place (requirementText)', () {
    test('$_line84: a required value of a step KNOWN optional and not '
        'passed says that it is required only when the step is ticked; '
        'every other required value says "Required"', () {
      for (final (key, tick, state, onceTicked) in _cases) {
        expect(
          requirementText(
            _en,
            const Known(true),
            step: RunStepView(tick: tick, state: state),
          ),
          onceTicked ? _en.runRequiredOnceTicked : _en.runRequired,
          reason: key,
        );
      }
      // A row with no tick (a header).
      expect(requirementText(_en, const Known(true)), _en.runRequired);
      // A value that is not required, or whose requirement is not decided,
      // says so, whatever its step.
      const optionalFailed = RunStepView(
        tick: Known(Tick.optional),
        state: AnswerState.failed,
      );
      expect(
        requirementText(_en, const Known(false), step: optionalFailed),
        _en.runOptional,
      );
      expect(
        requirementText(
          _en,
          const Undecided('fixture.Q8'),
          step: optionalFailed,
        ),
        _en.runRequiredNotDecided('fixture.Q8'),
      );
    });
  });

  group('on the run screen, drawn and heard', () {
    testWidgets('$_line84: under the number field and the text field of each '
        'step; a screen reader hears the same words', (tester) async {
      await _pump(tester);
      for (final (key, _, _, onceTicked) in _cases) {
        final words = onceTicked ? _en.runRequiredOnceTicked : _en.runRequired;
        final other = onceTicked ? _en.runRequired : _en.runRequiredOnceTicked;
        for (final field in [_numberFieldsOf(key), _textFieldOf(key)]) {
          expect(field, findsOneWidget, reason: key);
          expect(_drawn(field, words), findsOneWidget, reason: key);
          expect(_drawn(field, other), findsNothing, reason: key);
          expect(_heard(tester, field, words), isTrue, reason: key);
        }
      }
    });

    testWidgets('$_line84: the bare fields of a worksheet drawn cell by cell '
        'on a phone: "required only when ticked" at an optional step '
        'failed, "Required" at a mandatory step; heard the same', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.byKey(const Key('worksheetCells')), findsWidgets);
      for (final (step, words) in [
        (_sheetOptional, _en.runRequiredOnceTicked),
        (_sheetMandatory, _en.runRequired),
      ]) {
        final fields = _numberFieldsOf(step);
        expect(fields, findsNWidgets(3), reason: step);
        for (var i = 0; i < 3; i++) {
          final field = fields.at(i);
          expect(
            (tester.widget(field) as RunNumberField).bare,
            isTrue,
            reason: step,
          );
          expect(_drawn(field, words), findsOneWidget, reason: step);
          expect(_heard(tester, field, words), isTrue, reason: step);
        }
      }
    });
  });
}
