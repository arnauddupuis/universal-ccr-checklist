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

// CELL-05c, REQUIREMENTS.md line 137: "The user chooses 3 or 4 cells when
// creating the unit, and with 4 the checklist shows a fourth millivolt
// blank." (decision D86 (a), task A of wave 1). No shipped model allows four
// cells, so this runs on the INVENTED model "nest"
// (test/ui/screen_cases/sub_step_cases.dart), which allows 3 and 4, and its
// list L2: one step with a reading in millivolts per cell. The run is
// started and read by the REAL runs repository, and the run screen is
// opened by its route (test/ui/run/sub_steps_test.dart says how).
//
// TEST FIXTURES, INVENTED: the model, its list, its texts, the unit, its
// cells, the days, the moment of the clock, and the readings typed.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

import '../../rules/support/trial.dart' show expectQuoted;
import '../../startup/start_up_data_test.dart' show settleOnData;
import '../screen_cases/sub_step_cases.dart';
import '../screens_room_test.dart' show loadRoboto;
import '../text_room.dart';
import 'sub_steps_test.dart' show box, openNest, phoneAt, see, shows, touch;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CELL-05c. REQUIREMENTS.md, line 137.
const String cell05c =
    'L137: "The user chooses 3 or 4 cells when creating the unit, and with 4 '
    'the checklist shows a fourth millivolt blank."';

/// The millivolt field of the cell at [position] of the step of list L2.
Finder _field(int position) => find.widgetWithText(
  TextField,
  _en.runCellValue('$position', _en.runValueLabel),
);

/// The slots of the reading of the step of list L2 in [view].
List<RunValueSlot> _slots(RunView view) => view.rows
    .singleWhere((r) => r.key == nestReadingStep)
    .values
    .singleWhere((v) => v.valueKey == nestReading)
    .slots;

void main() {
  setUpAll(loadRoboto);

  testWidgets('CELL-05c, "$cell05c": on a unit of 4 cells the run screen '
      'draws a fourth millivolt field; a reading typed in it is saved for '
      'the cell at position 4, and the completion asks for it until it is '
      'typed', (tester) async {
    expectQuoted(cell05c);
    phoneAt(tester, 1);
    final run = await openNest(tester, cells: 4, list: nestCells);
    var view = await run.view(tester);
    expect([for (final s in _slots(view)) s.position?.position], [1, 2, 3, 4]);
    for (var p = 1; p <= 4; p++) {
      await see(tester, _field(p));
      expect(_field(p), findsOneWidget, reason: 'cell $p');
    }
    expect(_field(5), findsNothing);
    await touch(tester, box(nestReadingStep));
    await shows(tester, nestReadingStep, AnswerState.passed);
    for (var p = 1; p <= 3; p++) {
      await see(tester, _field(p));
      await tester.enterText(_field(p), nestReadings[p - 1].toString());
      await settleOnData(tester);
    }
    // The fourth reading is missing: the completion asks for it.
    view = await run.view(tester);
    expect(view.blockers, [
      const RunBlocker(
        kind: RunBlockerKind.valueMissing,
        stepKey: nestReadingStep,
        valueKey: nestReading,
        position: 4,
      ),
    ]);
    await see(tester, _field(4));
    await tester.enterText(_field(4), nestReadings[3].toString());
    await settleOnData(tester);
    view = await run.view(tester);
    final fourth = _slots(view).singleWhere((s) => s.position?.position == 4);
    expect(fourth.entry, RunEntryNumber(nestReadings[3]));
    // The reading of the fourth field is saved for position 4 and nothing
    // else: each of the four positions holds the reading typed in its own
    // field (docs/step-7/reviews/m5/wave-1b-review-a.md, "Should" 4).
    expect(
      [for (final s in _slots(view)) (s.position?.position, s.entry)],
      [for (var p = 1; p <= 4; p++) (p, RunEntryNumber(nestReadings[p - 1]))],
    );
    expect(view.blockers, isEmpty);
  });

  testWidgets('CELL-05c, "$cell05c": the same list on a unit of 3 cells has '
      'three millivolt fields and no fourth', (tester) async {
    expectQuoted(cell05c);
    phoneAt(tester, 1);
    final run = await openNest(tester, cells: 3, list: nestCells);
    final view = await run.view(tester);
    expect([for (final s in _slots(view)) s.position?.position], [1, 2, 3]);
    for (var p = 1; p <= 3; p++) {
      await see(tester, _field(p));
      expect(_field(p), findsOneWidget, reason: 'cell $p');
    }
    expect(_field(4), findsNothing);
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('CELL-05c, "$cell05c": at ${(scale * 100).round()}% text on '
        'a phone of 412 x 915, the four millivolt fields have room for a '
        'value with its unit (decision D72 (c))', (tester) async {
      expectQuoted(cell05c);
      phoneAt(tester, scale);
      await openNest(tester, cells: 4, list: nestCells);
      for (var p = 1; p <= 4; p++) {
        await see(tester, _field(p));
        expect(tester.takeException(), isNull, reason: 'cell $p');
        expectTextsHaveRoom(tester, where: 'cell $p');
        expectFieldsHaveRoom(tester, where: 'cell $p');
      }
    });
  }
}
