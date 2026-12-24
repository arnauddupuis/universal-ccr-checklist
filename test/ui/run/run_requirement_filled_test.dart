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

// "Required" is said only while the value is missing (decision D76 (b)): on
// a device, "Required" stayed under a field that held a value (pictures
// docs/step-7/trip-device-run/pictures-f6f3943/08-ws-air-typed-1.png and
// 16-ws-oxygen-typed-2.png). Under a field that holds a value (a number, a
// text) the line of its requirement ("Required", "Required only when the
// step is ticked", "Optional") is neither drawn nor read by a screen
// reader; it comes back when the field is emptied. A text that is not yet a
// number is NOT a value: it keeps the line of the requirement, and its own
// line "not a number yet". The ONE place that chooses the words
// (requirementText) decides it for the plain number field, the text field
// and the bare field of the worksheet alike.
//
// On the INVENTED view of run_fixtures.dart with INVENTED rows added at its
// end (their keys and texts say "fixture"). TEST FIXTURES, INVENTED: every
// number and text typed here.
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

/// TEST FIXTURE, INVENTED: a mandatory step with a required number value
/// and a required text value.
const String _step = 'fixture.Y1';

/// TEST FIXTURE, INVENTED: an optional step, not answered, with the same
/// values ("Required only when the step is ticked").
const String _optionalStep = 'fixture.Y2';

/// TEST FIXTURE, INVENTED: a mandatory step with a worksheet whose first
/// half it fills.
const String _sheetStep = 'fixture.Y3';

/// TEST FIXTURE, INVENTED: a number that is a value.
const String _aNumber = '12.5';

/// TEST FIXTURE, INVENTED: a text that is not yet a number.
const String _notANumber = '12.5.';

/// TEST FIXTURE, INVENTED: a text value.
const String _aText = 'Invented text';

RunValueView _number(String step) => RunValueView(
  valueKey: '$step.V',
  type: const Known(ValueType.number),
  spec: fixtureSpec(const RunUnitOfFile(FormatUnit.bar)),
  label: Known(LocalizedText.english('Fixture value of $step')),
  slots: [fixtureSlot(step, '$step.V')],
);

RunValueView _text(String step) => RunValueView(
  valueKey: '$step.T',
  type: const Known(ValueType.text),
  spec: fixtureSpec(const RunNoUnit()),
  label: Known(LocalizedText.english('Fixture text of $step')),
  slots: [fixtureSlot(step, '$step.T')],
);

RunView _view() => sidewinderShapedView(
  extra: [
    fixtureStep(
      _step,
      101,
      'Fixture step $_step',
      values: [_number(_step), _text(_step)],
    ),
    fixtureStep(
      _optionalStep,
      102,
      'Fixture step $_optionalStep',
      tick: Tick.optional,
      values: [_number(_optionalStep), _text(_optionalStep)],
    ),
    fixtureStep(
      _sheetStep,
      103,
      'Fixture worksheet step',
      worksheets: [fixtureWorksheet(stepKey: _sheetStep, firstHalf: true)],
    ),
  ],
);

Finder _numberFieldOf(String step) => find.byWidgetPredicate(
  (w) => w is RunNumberField && w.slot.target?.stepKey == step,
  skipOffstage: false,
);

Finder _textFieldOf(String step) => find.byWidgetPredicate(
  (w) => w is RunTextField && w.label == 'Fixture text of $step',
  skipOffstage: false,
);

/// The text field of the location of the header ("Optional").
Finder _location() => find.byWidgetPredicate(
  (w) => w is RunTextField && w.requirement == const Known<bool>(false),
  skipOffstage: false,
);

/// The input of [field].
Finder _input(Finder field) => find.descendant(
  of: field,
  matching: find.byType(TextField, skipOffstage: false),
  skipOffstage: false,
);

/// How many times [words] are drawn under [field].
int _drawn(Finder field, String words) => find
    .descendant(
      of: field,
      matching: find.text(words, skipOffstage: false),
      skipOffstage: false,
    )
    .evaluate()
    .length;

/// What a screen reader hears of the input of [field]: the label of its
/// node in the semantics tree.
String _heard(WidgetTester tester, Finder field) =>
    tester.getSemantics(_input(field)).label;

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

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  final input = _input(field);
  await tester.ensureVisible(input);
  await tester.pumpAndSettle();
  await tester.enterText(input, text);
  await tester.pumpAndSettle();
}

/// The requirement [words] of [field]: drawn once and heard when [said],
/// neither drawn nor heard otherwise.
void _expectSaid(
  WidgetTester tester,
  Finder field,
  String words, {
  required bool said,
  required String reason,
}) {
  expect(_drawn(field, words), said ? 1 : 0, reason: reason);
  expect(
    _heard(tester, field).contains(', $words'),
    said,
    reason: '$reason: ${_heard(tester, field)}',
  );
}

/// A widget test with the semantics tree built, as a screen reader reads it.
void _withSemantics(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  final semantics = tester.ensureSemantics();
  await body(tester);
  semantics.dispose();
});

void main() {
  test('requirementText says nothing for a field that holds a value, and '
      'its words for a field that does not', () {
    const optional = RunStepView(
      tick: Known(Tick.optional),
      state: AnswerState.notAnswered,
    );
    for (final (Decided<bool> required, RunStepView? step, String words) in [
      (const Known(true), null, _en.runRequired),
      (const Known(true), optional, _en.runRequiredOnceTicked),
      (const Known(false), null, _en.runOptional),
      (
        const Undecided('fixture.Q1'),
        null,
        _en.runRequiredNotDecided('fixture.Q1'),
      ),
    ]) {
      expect(requirementText(_en, required, step: step), words);
      expect(
        requirementText(_en, required, step: step, holdsValue: true),
        isNull,
      );
    }
  });

  _withSemantics('the plain number field: "Required" while empty, nothing '
      'under a number, back under a text that is not a number yet (with '
      '"not a number yet"), back once emptied; heard the same', (tester) async {
    await _pump(tester);
    final field = _numberFieldOf(_step);
    expect(field, findsOneWidget);
    final words = _en.runRequired;
    _expectSaid(tester, field, words, said: true, reason: 'empty');
    await _type(tester, field, _aNumber);
    _expectSaid(tester, field, words, said: false, reason: 'a number');
    await _type(tester, field, _notANumber);
    // The field keeps the focus: "not a number yet" shows once it leaves.
    _expectSaid(tester, field, words, said: true, reason: 'not a number');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(_drawn(field, _en.runNotANumber), 1);
    _expectSaid(tester, field, words, said: true, reason: 'not a number');
    await _type(tester, field, '');
    _expectSaid(tester, field, words, said: true, reason: 'emptied');
  });

  _withSemantics('the number field and the text field of an optional step not '
      'answered: "Required only when the step is ticked" while empty, '
      'nothing once filled', (tester) async {
    await _pump(tester);
    final words = _en.runRequiredOnceTicked;
    for (final (field, typed) in [
      (_numberFieldOf(_optionalStep), _aNumber),
      (_textFieldOf(_optionalStep), _aText),
    ]) {
      expect(field, findsOneWidget);
      _expectSaid(tester, field, words, said: true, reason: 'empty');
      await _type(tester, field, typed);
      _expectSaid(tester, field, words, said: false, reason: typed);
      await _type(tester, field, '');
      _expectSaid(tester, field, words, said: true, reason: 'emptied');
    }
  });

  _withSemantics('the text field of a step: "Required" while empty or spaces '
      'only (missing, as the rules count it), nothing under a text, back '
      'once emptied; heard the same', (tester) async {
    await _pump(tester);
    final field = _textFieldOf(_step);
    expect(field, findsOneWidget);
    final words = _en.runRequired;
    _expectSaid(tester, field, words, said: true, reason: 'empty');
    await _type(tester, field, _aText);
    _expectSaid(tester, field, words, said: false, reason: 'a text');
    await _type(tester, field, '   ');
    _expectSaid(tester, field, words, said: true, reason: 'spaces');
    await _type(tester, field, '');
    _expectSaid(tester, field, words, said: true, reason: 'emptied');
  });

  _withSemantics('the location of the header: "Optional" while empty, nothing '
      'under a text, back once emptied; heard the same', (tester) async {
    await _pump(tester);
    final field = _location().first;
    final words = _en.runOptional;
    _expectSaid(tester, field, words, said: true, reason: 'empty');
    await _type(tester, field, _aText);
    _expectSaid(tester, field, words, said: false, reason: 'a text');
    await _type(tester, field, '');
    _expectSaid(tester, field, words, said: true, reason: 'emptied');
  });

  _withSemantics('the bare field of a worksheet drawn cell by cell: "Required" '
      'while empty, nothing under a number, back once emptied; heard the '
      'same', (tester) async {
    await _pump(tester);
    expect(find.byKey(const Key('worksheetCells')), findsWidgets);
    final fields = _numberFieldOf(_sheetStep);
    expect(fields, findsNWidgets(3));
    final field = fields.first;
    expect((tester.widget(field) as RunNumberField).bare, isTrue);
    final words = _en.runRequired;
    _expectSaid(tester, field, words, said: true, reason: 'empty');
    await _type(tester, field, _aNumber);
    _expectSaid(tester, field, words, said: false, reason: 'a number');
    // The other fields of the worksheet, still empty, keep their words.
    _expectSaid(tester, fields.at(1), words, said: true, reason: 'other');
    await _type(tester, field, '');
    _expectSaid(tester, field, words, said: true, reason: 'emptied');
  });
}
