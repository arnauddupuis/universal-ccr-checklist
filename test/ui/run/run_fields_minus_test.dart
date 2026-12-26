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

// The minus sign in a number field of a run (round K of his answers of
// 2026-12-25; decision D132 (e): the review of round D,
// docs/step-7/reviews/answers-2026-12-25/round-d-review.md, "Should be
// corrected (later)", S1, S2 and S3).
//
// - S2: a text PASTED with a minus into a field that takes no negative
//   number (a millivolt field, decision D61 (c)) is refused: the field keeps
//   it as pasted, says it is not a number once left, and nothing but the
//   text is saved (no number). Before, the minus was dropped and the rest
//   saved as a positive number, with nothing said.
// - A minus TYPED key by key in such a field is dropped as it is typed, as
//   decision D61 (c) has done since the trip build: the key saves nothing,
//   and never turns a text kept as typed into a number.
// - S1: the minus and the cut of the extra decimals are one formatter of the
//   field, so no order of two formatters can change what a text becomes;
//   "-13.004" pasted is held here.
// - S3: in a field that takes negative numbers, a number cut to a negative
//   zero ("-0.009") is shown as the number stored, with no minus.
//
// On the fake runs repository with the INVENTED view of run_fixtures.dart:
// every number, key and text typed here is an INVENTED test fixture. A field
// of the worksheet of the fixture is a millivolt field (fixture.C1); the
// value fixture.V8 is a field of a percentage, which takes negative numbers.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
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

/// The millivolt field of the worksheet of the fixture, at position 1.
Finder get _millivolts => _numberField('fixture.C1', position: 1);

/// The field of a percentage of the fixture (it takes negative numbers).
Finder get _percent => _numberField('fixture.V8');

String _text(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

/// Puts [text] in [field] in one edit, in place of all it holds: what a
/// paste does (and what `enterText` does).
Future<void> _paste(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// Types the one key [key] into [field], at [offset] of what it holds (at
/// its end when null): the edit of one key at the cursor, as a keyboard
/// sends it.
Future<void> _typeKey(
  WidgetTester tester,
  Finder field,
  String key, {
  int? offset,
}) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.showKeyboard(field);
  final controller = tester.widget<TextField>(field).controller!;
  final before = controller.text;
  final at = offset ?? before.length;
  // The cursor where the key goes, as the diver placed it.
  controller.selection = TextSelection.collapsed(offset: at);
  await tester.pump();
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: before.substring(0, at) + key + before.substring(at),
      selection: TextSelection.collapsed(offset: at + key.length),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

/// The saves of a number of the fake whose number is not null.
List<String> _numbersSaved(List<String> calls) => [
  for (final call in calls)
    if (call.startsWith('saveNumber(') && !call.contains(', null, ')) call,
];

void main() {
  group('S2: a text pasted with a minus into a millivolt field (no negative '
      'number, decision D61 (c)) is refused, never saved as a positive '
      'number', () {
    for (final (pasted, which) in [
      ('-13.00', 'a negative number'),
      ('-13.004', 'a negative number with extra decimals'),
      ('-9', 'a negative whole number'),
      ('13-5', 'a minus inside the number'),
      ('-0.009', 'a negative number that the cut would make zero'),
    ]) {
      testWidgets('"$pasted", $which, pasted: the field keeps it as pasted, '
          'only the text is saved (no number), and once the field is left it '
          'says the line of a text that is not a number', (tester) async {
        final runs = fakeRunsWith(sidewinderShapedView());
        await pumpRunScreen(tester, runs);
        await _paste(tester, _millivolts, pasted);
        expect(_text(tester, _millivolts), pasted);
        expect(runs.calls, isNotEmpty);
        expect(runs.calls.last, contains(', null, $pasted, '));
        expect(_numbersSaved(runs.calls), isEmpty);
        expect(find.text(_en.runNotANumber), findsNothing);
        await _leave(tester);
        expect(_text(tester, _millivolts), pasted);
        expect(find.text(_en.runNotANumber), findsOneWidget);
        // Not "too many decimals": cutting the decimals would not make it a
        // number this field takes.
        expect(find.text(_en.runTooManyDecimals('2')), findsNothing);
      });
    }

    testWidgets('"-13.00" pasted over the whole of a number already saved '
        '(13.00): the field keeps "-13.00", saves it as a text with no '
        'number, and says it is not a number', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _paste(tester, _millivolts, '13.00');
      expect(runs.calls.last, contains(', 13.00, null, '));
      runs.calls.clear();
      // The whole text selected, as before a paste over it.
      final controller = tester.widget<TextField>(_millivolts).controller!;
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.pump();
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '-13.00',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );
      await tester.pumpAndSettle();
      expect(_text(tester, _millivolts), '-13.00');
      expect(runs.calls.single, contains(', null, -13.00, '));
      await _leave(tester);
      expect(find.text(_en.runNotANumber), findsOneWidget);
    });

    testWidgets('a text with a minus kept from a checklist in progress '
        '("-13.004", stored as typed): the field shows it and says it is '
        'not a number, not "too many decimals"', (tester) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          entries: {'fixture.C1.1': const RunEntryTyping('-13.004')},
        ),
      );
      await pumpRunScreen(tester, runs);
      expect(_text(tester, _millivolts), '-13.004');
      expect(find.text(_en.runNotANumber), findsOneWidget);
      expect(find.text(_en.runTooManyDecimals('2')), findsNothing);
    });
  });

  group('a minus TYPED key by key into a millivolt field: dropped as it is '
      'typed, as since decision D61 (c); the key saves nothing', () {
    testWidgets('into an empty field: the field stays empty and nothing is '
        'saved; the digits typed after it are what the field shows and '
        'saves', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _typeKey(tester, _millivolts, '-');
      expect(_text(tester, _millivolts), '');
      expect(runs.calls, isEmpty);
      await _typeKey(tester, _millivolts, '9');
      expect(_text(tester, _millivolts), '9');
      expect(runs.calls.single, contains(', 9, null, '));
    });

    testWidgets('in front of a number saved (13.00): the field keeps 13.00 '
        'and nothing more is saved', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _paste(tester, _millivolts, '13.00');
      runs.calls.clear();
      await _typeKey(tester, _millivolts, '-', offset: 0);
      expect(_text(tester, _millivolts), '13.00');
      expect(runs.calls, isEmpty);
    });

    testWidgets('in front of a pasted text that is refused ("-13.00"): the '
        'typed minus is dropped, the text keeps its own minus, and it stays '
        'refused: a typed key never makes it a number', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _paste(tester, _millivolts, '-13.00');
      runs.calls.clear();
      await _typeKey(tester, _millivolts, '-', offset: 0);
      expect(_text(tester, _millivolts), '-13.00');
      expect(runs.calls, isEmpty);
      // A digit typed at its end: still a text, saved as typed.
      await _typeKey(tester, _millivolts, '5');
      expect(_text(tester, _millivolts), '-13.005');
      expect(runs.calls.single, contains(', null, -13.005, '));
      expect(_numbersSaved(runs.calls), isEmpty);
    });
  });

  group('S1: the minus and the cut of the extra decimals in one field', () {
    testWidgets('in a millivolt field, "-13.004" pasted stays "-13.004", '
        'refused; "13.004" pasted is cut to 13.00 (FU9), with no message', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _paste(tester, _millivolts, '-13.004');
      expect(_text(tester, _millivolts), '-13.004');
      expect(runs.calls.last, contains(', null, -13.004, '));
      await _paste(tester, _millivolts, '13.004');
      expect(_text(tester, _millivolts), '13.00');
      expect(runs.calls.last, contains(', 13.00, null, '));
      await _leave(tester);
      expect(find.text(_en.runNotANumber), findsNothing);
      expect(find.text(_en.runTooManyDecimals('2')), findsNothing);
    });
  });

  group('a field that takes negative numbers: unchanged', () {
    testWidgets('"-13.00" pasted in a field of a percentage is saved as the '
        'number -13.00; "-9.999" is cut to -9.99 (FU9)', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _paste(tester, _percent, '-13.00');
      expect(_text(tester, _percent), '-13.00');
      expect(runs.calls.last, contains(', -13.00, null, '));
      await _paste(tester, _percent, '-9.999');
      expect(_text(tester, _percent), '-9.99');
      expect(runs.calls.last, contains(', -9.99, null, '));
      await _typeKey(tester, _percent, '-', offset: 0);
      expect(_text(tester, _percent), '--9.99');
      expect(runs.calls.last, contains(', null, --9.99, '));
    });
  });

  group('S3: a number cut to a negative zero, in a field that takes negative '
      'numbers, is shown as the number stored', () {
    for (final (typed, shown) in [('-0.009', '0.00'), ('-0,009', '0,00')]) {
      testWidgets('"$typed" is cut and shown as "$shown", the number saved '
          '(0.00), also once the field is left', (tester) async {
        final runs = fakeRunsWith(sidewinderShapedView());
        await pumpRunScreen(tester, runs);
        await _paste(tester, _percent, typed);
        expect(_text(tester, _percent), shown);
        expect(runs.calls.last, contains(', 0.00, null, '));
        await _leave(tester);
        expect(_text(tester, _percent), shown);
        expect(find.text(_en.runNotANumber), findsNothing);
      });
    }

    testWidgets('typed key by key, the last digit past the second decimal '
        'makes it "0.00", with the cursor at its end', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      for (final key in ['-', '0', '.', '0', '0', '9']) {
        await _typeKey(tester, _percent, key);
      }
      expect(_text(tester, _percent), '0.00');
      final selection = tester
          .widget<TextField>(_percent)
          .controller!
          .selection;
      expect(selection, const TextSelection.collapsed(offset: 4));
      expect(runs.calls.last, contains(', 0.00, null, '));
    });

    testWidgets('a negative number that the cut leaves negative keeps its '
        'minus: "-0.019" is shown as -0.01', (tester) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      await _paste(tester, _percent, '-0.019');
      expect(_text(tester, _percent), '-0.01');
      expect(runs.calls.last, contains(', -0.01, null, '));
    });
  });
}
