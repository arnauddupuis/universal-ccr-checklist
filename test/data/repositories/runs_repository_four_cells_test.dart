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
// blank." (decision D86 (a), task A of wave 1), in the REAL runs repository
// over a database file: the view of a run has one slot per position of the
// unit, 1 to its number of cells; the completion asks the same positions.
// No shipped model allows four cells, so this runs on the INVENTED model
// "nest" (test/ui/screen_cases/sub_step_cases.dart), which allows 3 and 4,
// and its list L2: one step with a reading in millivolts per cell.
//
// TEST FIXTURES, INVENTED: the model, its list, the unit, its cells, the
// days and the readings.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import '../../rules/support/trial.dart' show expectQuoted;
import '../../ui/screen_cases/sub_step_cases.dart';

/// CELL-05c. REQUIREMENTS.md, line 137.
const String cell05c =
    'L137: "The user chooses 3 or 4 cells when creating the unit, and with 4 '
    'the checklist shows a fourth millivolt blank."';

/// The value per cell of the step of list L2 in [view].
RunValueView _reading(RunView view) => view.rows
    .singleWhere((r) => r.key == nestReadingStep)
    .values
    .singleWhere((v) => v.valueKey == nestReading);

/// Types [reading] at [position] of [run].
Future<void> _type(NestRun run, int position, ExactDecimal reading) async {
  final value = _reading(await run.view());
  final slot = value.slots.singleWhere((s) => s.position?.position == position);
  expect(
    await run.runs.saveNumber(
      run.id,
      slot.target!,
      number: reading,
      typedText: null,
      typedIn: value.spec.unit,
    ),
    const Saved(),
  );
}

void main() {
  test('CELL-05c, "$cell05c": a unit of 4 cells gives 4 slots, one per '
      'position, each of the cell installed there; a reading saved at '
      'position 4 is read back there; the completion asks for position 4 '
      'until it is typed, then completes', () async {
    expectQuoted(cell05c);
    final run = await NestRun.open(cells: 4);
    var value = _reading(await run.view());
    expect([for (final s in value.slots) s.position?.position], [1, 2, 3, 4]);
    for (final slot in value.slots) {
      expect(slot.target, isNotNull, reason: '${slot.position}');
      expect(slot.position, isA<RunCellAtPosition>());
      expect(slot.entry, const RunEntryEmpty());
    }
    expect(
      await run.runs.saveStepState(run.id, nestReadingStep, AnswerState.passed),
      const Saved(),
    );
    for (var p = 1; p <= 3; p++) {
      await _type(run, p, nestReadings[p - 1]);
    }
    var view = await run.view();
    expect(view.blockers, [
      const RunBlocker(
        kind: RunBlockerKind.valueMissing,
        stepKey: nestReadingStep,
        valueKey: nestReading,
        position: 4,
      ),
    ]);
    expect(await run.runs.complete(run.id), isA<CompletionRefused>());
    await _type(run, 4, nestReadings[3]);
    view = await run.view();
    value = _reading(view);
    expect(
      value.slots.singleWhere((s) => s.position?.position == 4).entry,
      RunEntryNumber(nestReadings[3]),
    );
    expect(view.blockers, isEmpty);
    expect(await run.runs.complete(run.id), isA<RunCompleted>());
  });

  test('CELL-05c, "$cell05c": the same list on a unit of 3 cells gives 3 '
      'slots and no fourth; with three readings typed the completion asks '
      'for nothing more', () async {
    expectQuoted(cell05c);
    final run = await NestRun.open(cells: 3);
    final value = _reading(await run.view());
    expect([for (final s in value.slots) s.position?.position], [1, 2, 3]);
    expect(
      await run.runs.saveStepState(run.id, nestReadingStep, AnswerState.passed),
      const Saved(),
    );
    for (var p = 1; p <= 3; p++) {
      await _type(run, p, nestReadings[p - 1]);
    }
    expect((await run.view()).blockers, isEmpty);
    expect(await run.runs.complete(run.id), isA<RunCompleted>());
  });
}
