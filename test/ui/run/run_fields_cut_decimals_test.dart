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

// The extra decimals of a number typed in a field of a run (round D of his
// answers of 2026-12-25; decision D130 (e), D).
//
// His answer U3 (docs/step-7/questions-for-arnaud.md, the line that starts
// with "**U3."): "Refuse and show a message. The exception is the correclty
// formatted number with 2 decimal, we should just silently drop the extra
// decimal and accept the value." His "yes" to FU9 there: "Example: the
// field takes 2 decimals and you type 10.2399. The application keeps 10.23
// (cut, not rounded) and shows no message." The sentence W27 that he said
// yes to (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md):
// "A number typed with something around it (a space, as in " 10.2", or a
// unit, as in "52 mV") is refused and a message is shown."
//
// On the fake runs repository with the INVENTED view of run_fixtures.dart:
// every number, unit, limit and key here is an INVENTED test fixture, except
// 10.2399 and 10.23, his example.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/rules/limits.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';

import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The text field of the number field of the value [valueKey], at the
/// worksheet position [position] when given.
Finder _numberField(String valueKey, {int? position}) => find.descendant(
  of: find.byWidgetPredicate(
    (w) =>
        w is RunNumberField &&
        w.slot.target?.valueKey == valueKey &&
        (position == null || w.slot.position?.position == position),
  ),
  matching: find.byType(TextField),
);

String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

/// TEST FIXTURE, INVENTED: the view with one more step, of one number value
/// in volts whose checklist file gives [maxDecimals].
RunView _viewWithDecimals(int maxDecimals) => sidewinderShapedView(
  extra: [
    fixtureStep(
      'fixture.R96',
      96,
      'Fixture step of a value with its own decimals',
      values: [
        RunValueView(
          valueKey: 'fixture.V96',
          type: const Known(ValueType.number),
          spec: fixtureSpec(
            const RunUnitOfFile(FormatUnit.volts),
            maxDecimals: maxDecimals,
          ),
          slots: [fixtureSlot('fixture.R96', 'fixture.V96')],
        ),
      ],
    ),
  ],
);

void main() {
  group('FU9: a field that takes 2 decimals cuts the extra decimals of a '
      'correctly formatted number, with no message', () {
    testWidgets('FU9, his example: 10.2399 is kept as 10.23; the field shows '
        '10.23, the number saved is 10.23 with no text, and no message is '
        'shown', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      // The value of percent of the fixture: the view gives no decimals, so
      // the field takes the application's own 2 (decision D21).
      final field = _numberField('fixture.V8');
      await _type(tester, field, '10.2399');
      expect(_text(tester, field), '10.23');
      expect(runs.calls.last, contains(', 10.23, null, '));
      await _leave(tester);
      expect(_text(tester, field), '10.23');
      expect(find.text(_en.runTooManyDecimals('2')), findsNothing);
      expect(find.text(_en.runNotANumber), findsNothing);
      expect(runs.calls.where((c) => c.contains('10.2399')), isEmpty);
    });

    testWidgets('FU9: cut, not rounded: 9.999 is kept as 9.99; with a comma, '
        '9,999 is kept as 9,99', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '9.999');
      expect(_text(tester, field), '9.99');
      expect(runs.calls.last, contains(', 9.99, null, '));
      await _type(tester, field, '9,999');
      expect(_text(tester, field), '9,99');
      expect(runs.calls.last, contains(', 9.99, null, '));
    });

    testWidgets('FU9: a digit typed past the second decimal is dropped as it '
        'is typed: the field never shows a number other than the one saved', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V8');
      await _type(tester, field, '10.23');
      final saves = runs.calls.length;
      await _type(tester, field, '10.239');
      expect(_text(tester, field), '10.23');
      // Nothing changed: nothing more to save.
      expect(runs.calls.length, saves);
      expect(runs.calls.last, contains(', 10.23, null, '));
    });

    testWidgets('FU9, a millivolt field of the worksheet (2 decimals, no '
        'minus sign): 13.004 is kept as 13.00; the number kept is the one '
        'judged, so an INVENTED limit "above 13" is not raised by it, where '
        '13.004 would raise it (the note of check-of-the-readings.md, FU9, '
        'item 4)', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.C1', position: 1);
      await _type(tester, field, '13.004');
      expect(_text(tester, field), '13.00');
      expect(runs.calls.last, contains(', 13.00, null, '));
      // What is saved is what the rules read (no other number is stored):
      // the limit, INVENTED, judged as lib/rules/limits.dart judges a bound.
      final limit = ExactDecimal.parse('13');
      final kept = ExactDecimal.parse('13.00');
      expect(boundRaises(kept, LimitSide.high, limit, false), isFalse);
      expect(
        boundRaises(ExactDecimal.parse('13.004'), LimitSide.high, limit, false),
        isTrue,
      );
    });

    testWidgets('FU9: a checklist file that gives 2 decimals for a value is '
        'a field that takes 2 decimals: it cuts too', (tester) async {
      final runs = fakeRunsWith(_viewWithDecimals(2));
      await pumpRunScreen(tester, runs);
      final field = _numberField('fixture.V96');
      await _type(tester, field, '10.2399');
      expect(_text(tester, field), '10.23');
      expect(runs.calls.last, contains(', 10.23, null, '));
    });
  });

  group('unchanged: what is not a correctly formatted number with extra '
      'decimals', () {
    for (final typed in [' 10.2399', '10.2399 ', '10.2399 mV', '+10.2399']) {
      testWidgets('U3 and W27: "$typed" (something around the number) is '
          'refused: kept as typed, saved with no number, and the field says '
          'it is not a number once left', (tester) async {
        final runs = fakeRunsWith(sidewinderShapedView());
        await pumpRunScreen(tester, runs);
        final field = _numberField('fixture.V8');
        await _type(tester, field, typed);
        expect(_text(tester, field), typed);
        expect(runs.calls.last, contains(', null, $typed, '));
        await _leave(tester);
        expect(find.text(_en.runNotANumber), findsOneWidget);
      });
    }

    for (final (decimals, typed) in [(1, '1.25'), (3, '1.2345'), (0, '1.5')]) {
      testWidgets('a field that takes $decimals decimal(s) (his words name '
          '"2 decimal" only): "$typed" is refused as before, kept as typed, '
          'and says "too many decimals"', (tester) async {
        final runs = fakeRunsWith(_viewWithDecimals(decimals));
        await pumpRunScreen(tester, runs);
        final field = _numberField('fixture.V96');
        await _type(tester, field, typed);
        expect(_text(tester, field), typed);
        expect(runs.calls.last, contains(', null, $typed, '));
        await _leave(tester);
        expect(find.text(_en.runTooManyDecimals('$decimals')), findsOneWidget);
      });
    }
  });
}
