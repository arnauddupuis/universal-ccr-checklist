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

// The field of a time of day (the time of a checklist, HH:MM on 24 hours).
// INVENTED times only.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/widgets/date_field/field_message_line.dart';
import 'package:universal_ccr_checklist/widgets/time_field/time_field.dart';

String _message(ClockTimeError error) => 'fixture ${error.name}';

Future<List<TimeFieldResult>> _pump(
  WidgetTester tester, {
  ClockTime? value,
  bool allowEmpty = true,
}) async {
  final results = <TimeFieldResult>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppThemes.light,
      home: Scaffold(
        body: TimeField(
          value: value,
          onChanged: results.add,
          allowEmpty: allowEmpty,
          label: 'Fixture time',
          errorMessage: _message,
          minHeight: 64,
        ),
      ),
    ),
  );
  return results;
}

void main() {
  test('what the field gives for a text', () {
    expect(
      TimeField.resultOf('07:05', allowEmpty: false),
      Parsed<ClockTime?, ClockTimeError>(ClockTime(7, 5)),
    );
    expect(
      TimeField.resultOf('', allowEmpty: true),
      const Parsed<ClockTime?, ClockTimeError>(null),
    );
    expect(
      TimeField.resultOf('', allowEmpty: false),
      const Refused<ClockTime?, ClockTimeError>(ClockTimeError.empty),
    );
    expect(
      TimeField.resultOf('7:5', allowEmpty: false),
      const Refused<ClockTime?, ClockTimeError>(ClockTimeError.wrongShape),
    );
    expect(
      TimeField.resultOf('24:00', allowEmpty: false),
      const Refused<ClockTime?, ClockTimeError>(ClockTimeError.hourOutOfRange),
    );
  });

  testWidgets('it shows its time, gives each change, and keeps a text that '
      'is not a time as typed, with its message once the field is left, in '
      'the neutral line', (tester) async {
    final results = await _pump(tester, value: ClockTime(8, 15));
    final field = find.byType(TextField);
    expect(tester.widget<TextField>(field).controller!.text, '08:15');
    await tester.enterText(field, '09:6');
    await tester.pump();
    expect(results.last, isA<Refused<ClockTime?, ClockTimeError>>());
    expect(find.text('fixture wrongShape'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('fixture wrongShape'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('fixture wrongShape'),
        matching: find.byType(FieldMessageLine),
      ),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(field).controller!.text, '09:6');
    await tester.enterText(field, '09:06');
    await tester.pump();
    expect(results.last, Parsed<ClockTime?, ClockTimeError>(ClockTime(9, 6)));
    expect(find.text('fixture wrongShape'), findsNothing);
  });

  testWidgets('it takes only digits and a colon, and is a target of its '
      'least height', (tester) async {
    await _pump(tester);
    final field = find.byType(TextField);
    await tester.enterText(field, '0a7:3-0');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '07:30');
    expect(tester.getSize(field).height, greaterThanOrEqualTo(64));
  });

  testWidgets('a new time given while the field has the focus does not '
      'replace what is typed; once it is left, it is shown', (tester) async {
    var value = ClockTime(8, 15);
    late StateSetter set;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.light,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return TimeField(
                value: value,
                onChanged: (_) {},
                allowEmpty: true,
                label: 'Fixture time',
                errorMessage: _message,
              );
            },
          ),
        ),
      ),
    );
    final field = find.byType(TextField);
    await tester.enterText(field, '09:00');
    set(() => value = ClockTime(10, 0));
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '09:00');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '10:00');
  });
}
