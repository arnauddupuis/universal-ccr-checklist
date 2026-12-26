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

// FIELD-67 with the unit of each kind of number field that a run has (round
// K of his answers of 2026-12-25; decision D132 (e): the second review of
// round H, docs/step-7/reviews/answers-2026-12-25/round-h2-review.md, "Should
// be corrected (later)", point 1).
//
// The run of the SHIPPED Sidewinder list, as the REAL runs repository gives
// it (a database file in a temporary folder, seeded from the files of
// assets/checklists/, test/data/repositories/runs_repository_support.dart),
// under the Metric and under the Imperial setting; its view is then handed
// to the run screen through the fake runs repository. Which fields hold a
// number and which unit each shows are read from that view and from the
// screen, never typed here: the unit typed after the number is the unit the
// field itself shows beside it. TEST FIXTURES, INVENTED: the number 21 typed
// before the unit, and what the repository's fixture names as invented (the
// unit, its cells, the day).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show FormatUnit, ValueType;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart' show unitText;

import '../../data/repositories/runs_repository_support.dart'
    show RunsFixture, expectQuoted;
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart' show changedAt;

// FIELD-67, REQUIREMENTS.md line 78.
const String _field67 =
    'A number typed with something around it (a space, as in " 10.2", or a '
    'unit, as in "52 mV") is refused and a message is shown.';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE, INVENTED: the number typed before the unit.
const String _number = '21';

/// The run of the shipped Sidewinder list under the setting [system], as
/// the real repository reads it.
Future<RunRead> _run(db.MeasurementSystem system) async {
  final fx = await RunsFixture.open();
  await fx.store.setMeasurementSystem(system);
  final id = await fx.start();
  final view = await fx.view(id);
  expect(await fx.runs.cancel(id), const RunCancelled());
  return RunOpened(view);
}

/// The unit shown beside a field of [unit], when it is a unit a diver could
/// type: a unit of the checklist file or one of the setting. Null for a
/// field with no unit, or whose unit is not decided (a sentence, not a
/// unit).
String? _typable(RunUnit unit) => switch (unit) {
  RunUnitOfFile() || RunUnitBySetting() => unitText(_en, unit),
  _ => null,
};

/// The units of the number fields the diver types in [view]: the values of
/// a number or of a battery, and the columns of a worksheet that the diver
/// fills.
Set<String> _unitsOfTheView(RunView view) => {
  for (final row in [...view.headers, ...view.rows]) ...[
    for (final value in row.values)
      if (value.type.valueOrNull == ValueType.number ||
          value.type.valueOrNull == ValueType.battery)
        ?_typable(value.spec.unit),
    for (final sheet in row.worksheets)
      for (final column in sheet.columns)
        if (column.filledByDiver) ?_typable(column.spec.unit),
  ],
};

void main() {
  for (final system in db.MeasurementSystem.values) {
    testWidgets('FIELD-67, REQUIREMENTS.md line 78: "$_field67": on the run '
        'screen of the shipped Sidewinder list, under the ${system.name} '
        'setting, in one number field of each unit that its fields show, '
        '"$_number" followed by that unit, with a space and with none, is '
        'refused: the field keeps it as typed, only the text is saved (no '
        'number), and once the field is left the message says it is not a '
        'number', (tester) async {
      expectQuoted(_field67);
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final read = (await tester.runAsync(() => _run(system)))!;
      final view = changedAt(read, systemNow());
      final expected = _unitsOfTheView(view);
      expect(expected, isNotEmpty);

      final runs = fakeRunsWith(view);
      await startOnRun(tester, runs);
      expect(find.byType(RunScreen), findsOneWidget);

      // One field of each unit, the first of the screen that shows it.
      final byUnit = <String, RunNumberField>{};
      for (final field in tester.widgetList<RunNumberField>(
        find.byType(RunNumberField, skipOffstage: false),
      )) {
        if (field.readOnly) continue;
        final unit = _typable(field.spec.unit);
        if (unit != null) byUnit.putIfAbsent(unit, () => field);
      }
      // Every unit of the view has a field on the screen, and no other.
      expect(byUnit.keys.toSet(), expected);
      // The unit of a percentage is one of them (the second review of round
      // H, point 1, asked for a "%" typed).
      expect(
        byUnit.keys,
        contains(unitText(_en, const RunUnitOfFile(FormatUnit.percent))),
      );

      for (final MapEntry(key: unit, value: widget) in byUnit.entries) {
        // Found by its slot: the screen builds its fields again after each
        // save.
        final slot = widget.slot;
        final field = find
            .descendant(
              of: find.byWidgetPredicate(
                (w) =>
                    w is RunNumberField &&
                    !w.readOnly &&
                    w.slot.target == slot.target &&
                    w.slot.position == slot.position,
                skipOffstage: false,
              ),
              matching: find.byType(TextField, skipOffstage: false),
            )
            .first;
        for (final typed in ['$_number $unit', '$_number$unit']) {
          runs.calls.clear();
          await tester.ensureVisible(field);
          await tester.pumpAndSettle();
          await tester.enterText(field, typed);
          await tester.pumpAndSettle();
          final reason = '"$typed" in a field of $unit';
          expect(
            tester.widget<TextField>(field).controller!.text,
            typed,
            reason: reason,
          );
          expect(runs.calls, isNotEmpty, reason: reason);
          for (final call in runs.calls) {
            expect(call, contains(', null, $typed, '), reason: reason);
          }
          expect(find.text(_en.runNotANumber), findsNothing, reason: reason);
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          expect(
            tester.widget<TextField>(field).controller!.text,
            typed,
            reason: reason,
          );
          expect(
            find.text(_en.runNotANumber, skipOffstage: false),
            findsOneWidget,
            reason: reason,
          );
          // Emptied, so that the message of the next one is its own.
          await tester.enterText(field, '');
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
        }
      }
    });
  }
}
