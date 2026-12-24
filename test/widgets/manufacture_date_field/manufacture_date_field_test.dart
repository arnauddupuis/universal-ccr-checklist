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

// The field of the manufacture date of a cell: a month with or without a
// day, no day or month after its latest date. Every date, label and message
// here is a TEST FIXTURE: the field takes all its texts from its caller.
//
// CELL-22. REQUIREMENTS.md, line 135: "On my cells the manufacture date is
// just a year and a month, with no day (for example `2026-08`)."
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate, ManufactureDate;
import 'package:universal_ccr_checklist/widgets/manufacture_date_field/manufacture_date_field.dart';

/// CELL-22, the sentence of REQUIREMENTS.md, line 135.
const String _monthOnly =
    'REQUIREMENTS.md, line 135: "On my cells the manufacture date is just a '
    'year and a month, with no day (for example `2026-08`)."';

/// TEST FIXTURE: the latest date the field accepts.
final CalendarDate _latest = CalendarDate(2026, 12, 7);

String _error(ManufactureDateError e) => 'error-fixture-${e.name}';

/// What the field reported, and what its parent holds.
class _Host {
  final List<ManufactureDateResult> results = [];
  ManufactureDate? value;
  CalendarDate? latest;
  late StateSetter setState;
}

Widget _harness(_Host host, {bool allowEmpty = true}) => MaterialApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: StatefulBuilder(
        builder: (context, setState) {
          host.setState = setState;
          return Column(
            children: [
              ManufactureDateField(
                value: host.value,
                onChanged: (r) {
                  host.results.add(r);
                  setState(() {
                    if (r case Parsed(:final value)) host.value = value;
                  });
                },
                allowEmpty: allowEmpty,
                hint: 'hint-fixture',
                errorMessage: _error,
                calendarButtonLabel: 'calendar-fixture',
                latest: host.latest,
              ),
              const TextField(key: Key('other')),
            ],
          );
        },
      ),
    ),
  ),
);

Finder get _field => find.byType(TextField).first;

void main() {
  group('what a text stands for', () {
    test('CELL-22: "2026-08" is a month with no day, never a day of it. '
        '$_monthOnly', () {
      expect(
        ManufactureDateField.evaluate('2026-08', allowEmpty: true),
        Parsed<ManufactureDate?, ManufactureDateError>(
          ManufactureDate.month(2026, 8),
        ),
      );
      final month = ManufactureDate.tryParse('2026-08')!;
      expect(month.day, isNull);
      expect(month.format(), '2026-08');
    });

    test('a day when it is known; empty is no date only when allowed', () {
      expect(
        ManufactureDateField.evaluate('2026-08-14', allowEmpty: true),
        Parsed<ManufactureDate?, ManufactureDateError>(
          ManufactureDate.day(CalendarDate(2026, 8, 14)),
        ),
      );
      expect(
        ManufactureDateField.evaluate('', allowEmpty: true),
        const Parsed<ManufactureDate?, ManufactureDateError>(null),
      );
      expect(
        ManufactureDateField.evaluate('', allowEmpty: false),
        const Refused<ManufactureDate?, ManufactureDateError>(
          ManufactureDateError.empty,
        ),
      );
    });

    test(
      'a text that is not YYYY-MM or YYYY-MM-DD is refused for its form',
      () {
        for (final text in ['2026', '2026-8', '08-2026']) {
          expect(
            ManufactureDateField.evaluate(text, allowEmpty: true),
            const Refused<ManufactureDate?, ManufactureDateError>(
              ManufactureDateError.wrongShape,
            ),
            reason: text,
          );
        }
      },
    );

    test('no day after the latest date, no month after its month; the month '
        'of the latest date and the latest day are accepted (decision D43 '
        '(s))', () {
      ManufactureDateResult at(String text) => ManufactureDateField.evaluate(
        text,
        allowEmpty: true,
        latest: _latest,
      );
      const after = Refused<ManufactureDate?, ManufactureDateError>(
        ManufactureDateError.afterLatest,
      );
      expect(at('2026-12-08'), after);
      expect(at('2027-01'), after);
      expect(at('2027-01-01'), after);
      expect(
        at('2026-12'),
        isA<Parsed<ManufactureDate?, ManufactureDateError>>(),
      );
      expect(
        at('2026-12-07'),
        isA<Parsed<ManufactureDate?, ManufactureDateError>>(),
      );
      expect(
        at('2025-12'),
        isA<Parsed<ManufactureDate?, ManufactureDateError>>(),
      );
    });

    test('isAfter: a month alone is never after a day of its own month', () {
      expect(
        ManufactureDateField.isAfter(ManufactureDate.month(2026, 12), _latest),
        isFalse,
      );
      expect(
        ManufactureDateField.isAfter(ManufactureDate.month(2027, 1), _latest),
        isTrue,
      );
      expect(
        ManufactureDateField.isAfter(
          ManufactureDate.day(CalendarDate(2026, 12, 8)),
          _latest,
        ),
        isTrue,
      );
    });
  });

  group('the field', () {
    testWidgets('CELL-22: typing "2026-08" reports the month, kept as '
        'typed. $_monthOnly', (tester) async {
      final host = _Host();
      await tester.pumpWidget(_harness(host));
      await tester.enterText(_field, '2026-08');
      await tester.pump();
      expect(host.value, ManufactureDate.month(2026, 8));
      expect(find.text('2026-08'), findsOneWidget);
    });

    testWidgets('shows the date the caller gives, a month or a day', (
      tester,
    ) async {
      final host = _Host()..value = ManufactureDate.month(2019, 8);
      await tester.pumpWidget(_harness(host));
      expect(find.text('2019-08'), findsOneWidget);
      host.setState(
        () => host.value = ManufactureDate.day(CalendarDate(2019, 8, 3)),
      );
      await tester.pump();
      expect(find.text('2019-08-03'), findsOneWidget);
    });

    testWidgets('a refused text is told at once, shown only when the field '
        'is left (rule R3.18), and never becomes a date', (tester) async {
      final host = _Host()
        ..value = ManufactureDate.month(2019, 8)
        ..latest = _latest;
      await tester.pumpWidget(_harness(host));
      await tester.enterText(_field, '2027-01');
      await tester.pump();
      expect(
        host.results.last,
        const Refused<ManufactureDate?, ManufactureDateError>(
          ManufactureDateError.afterLatest,
        ),
      );
      expect(host.value, ManufactureDate.month(2019, 8));
      expect(find.text('error-fixture-afterLatest'), findsNothing);
      await tester.tap(find.byKey(const Key('other')));
      await tester.pump();
      expect(find.text('error-fixture-afterLatest'), findsOneWidget);
      expect(find.text('2027-01'), findsOneWidget);
    });

    testWidgets('the action key shows the error of the text', (tester) async {
      final host = _Host();
      await tester.pumpWidget(_harness(host));
      await tester.enterText(_field, '2026-1');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.text('error-fixture-wrongShape'), findsOneWidget);
    });

    testWidgets('an empty field may be no date, with no error', (tester) async {
      final host = _Host()..value = ManufactureDate.month(2019, 8);
      await tester.pumpWidget(_harness(host));
      await tester.enterText(_field, '');
      await tester.pump();
      expect(host.value, isNull);
      await tester.tap(find.byKey(const Key('other')));
      await tester.pump();
      expect(find.textContaining('error-fixture'), findsNothing);
    });

    testWidgets('a field that may not be empty refuses it, and says so when '
        'left', (tester) async {
      final host = _Host()..value = ManufactureDate.month(2019, 8);
      await tester.pumpWidget(_harness(host, allowEmpty: false));
      await tester.enterText(_field, '');
      await tester.pump();
      expect(
        host.results.last,
        const Refused<ManufactureDate?, ManufactureDateError>(
          ManufactureDateError.empty,
        ),
      );
      await tester.tap(find.byKey(const Key('other')));
      await tester.pump();
      expect(find.text('error-fixture-empty'), findsOneWidget);
    });

    testWidgets('a latest date narrowed under the text refuses it and tells '
        'the caller after the frame', (tester) async {
      final host = _Host()..value = ManufactureDate.month(2026, 12);
      await tester.pumpWidget(_harness(host));
      host.setState(() => host.latest = CalendarDate(2026, 11, 30));
      await tester.pump();
      await tester.pump();
      expect(
        host.results.last,
        const Refused<ManufactureDate?, ManufactureDateError>(
          ManufactureDateError.afterLatest,
        ),
      );
      expect(find.text('error-fixture-afterLatest'), findsOneWidget);
    });

    testWidgets('the calendar offers no day after the latest date (decision '
        'D43 (s)), opens on it, and a picked day is a whole day', (
      tester,
    ) async {
      final host = _Host()..latest = _latest;
      await tester.pumpWidget(_harness(host));
      await tester.tap(find.byTooltip('calendar-fixture'));
      await tester.pumpAndSettle();
      final picker = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(CalendarDate.fromDateTime(picker.lastDate), _latest);
      expect(CalendarDate.fromDateTime(picker.initialDate!), _latest);
      await tester.tap(find.text('3'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(host.value, ManufactureDate.day(CalendarDate(2026, 12, 3)));
      expect(find.text('2026-12-03'), findsOneWidget);
    });

    testWidgets('the calendar opens on the first day of a typed month', (
      tester,
    ) async {
      final host = _Host()
        ..value = ManufactureDate.month(2019, 8)
        ..latest = _latest;
      await tester.pumpWidget(_harness(host));
      await tester.tap(find.byTooltip('calendar-fixture'));
      await tester.pumpAndSettle();
      final picker = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(
        CalendarDate.fromDateTime(picker.initialDate!),
        CalendarDate(2019, 8, 1),
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(host.value, ManufactureDate.month(2019, 8));
    });

    testWidgets('keeps digits and hyphens only', (tester) async {
      final host = _Host();
      await tester.pumpWidget(_harness(host));
      await tester.enterText(_field, '2026/08a');
      await tester.pump();
      expect(find.text('202608'), findsOneWidget);
    });

    testWidgets('meets the tap target, label and contrast guidelines', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_harness(_Host()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  });
}
