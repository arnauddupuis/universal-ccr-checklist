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

// R6 of docs/step-7/questions-for-arnaud.md, "An empty mandatory value":
// "On the Sidewinder the millivolts in air are still empty. Can the diver
// tick the steps after them and fill the millivolts later? (The checklist
// cannot be completed without them: that part is decided.)" His word of
// 2026-12-23: "yes".
//
// ONE test, on the REAL generated Sidewinder list (assets/checklists, made by
// tools/check.sh from docs/content/sidewinder.md), through the runs
// repository on a real database file: the millivolts in air are the column
// C1 of the linearity worksheet W1 that row R11 fills ("Fills: W1 C1, C2",
// docs/content/sidewinder.md). It claims nothing for any other value, nor
// for any other unit (docs/step-7/reviews/answers-2026-12-23/
// check-of-the-readings.md, on R6: "The question [...] is about the
// Sidewinder millivolts in air only").
//
// No domain value is typed: which steps are mandatory, which values stop the
// completion and where the millivolts in air are come from the shipped
// file. TEST FIXTURES, INVENTED (named so where they are written): the
// readings, the texts, the days.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import 'runs_repository_support.dart';

// FIELD-61: the sentence of his "all yes" of 2026-12-25 to W20, from his
// answer R6 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W20), written at the end of line 84 of REQUIREMENTS.md by round A. The
// screen half: test/ui/run/millivolts_in_air_later_real_test.dart.
const field61 =
    'On the Sidewinder, while the millivolts in air are empty, the diver can '
    'tick the steps after them and fill the millivolts later.';

// FIELD-30
const field30 =
    'a checklist cannot be completed while a mandatory value is missing.';

/// TEST FIXTURE, INVENTED: a reading in air.
final ExactDecimal _air = ExactDecimal.parse('10.5');

/// TEST FIXTURE, INVENTED: a number typed in every other number field.
final ExactDecimal _number = ExactDecimal.parse('3');

/// The slots of [view] that stop a completion and that the diver types,
/// with the unit their field shows and whether they take a text.
List<(RunValueTarget, RunUnit, bool)> _missing(RunView view) => [
  for (final row in view.rows) ...[
    for (final value in row.values)
      for (final slot in value.slots)
        if (slot.blocksCompletion && slot.target != null)
          (
            slot.target!,
            value.spec.unit,
            value.type == const Known(ValueType.text),
          ),
    for (final sheet in row.worksheets)
      for (final line in sheet.lines)
        for (final (i, cell) in line.cells.indexed)
          if (cell case RunWorksheetTyped(:final slot, atThisRow: true)
              when slot.blocksCompletion && slot.target != null)
            (slot.target!, sheet.columns[i].spec.unit, false),
  ],
];

/// Whether [target] is a millivolt in air: the column C1 at row R11.
bool _inAir(RunValueTarget target) =>
    target.stepKey == r11 && target.valueKey == c1;

void main() {
  test('FIELD-61 L84 "$field61"; R6 (his "yes"), FIELD-30 L84 "$field30": '
      'on the real Sidewinder list, while the millivolts in air (C1 at R11) '
      'are empty, every step after R11 that takes a tick (mandatory and '
      'optional) is ticked and kept; the checklist cannot be '
      'completed without the millivolts in air, at every position; they are '
      'filled later, and the checklist completes', () async {
    expectQuoted(field30);
    expectQuoted(field61);
    final fx = await RunsFixture.open();
    // The weight of R24 is required, and takes a number only once the
    // setting is chosen.
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    final id = await fx.start();

    // The millivolts in air are empty, at every position.
    RunValueSlot inAir(RunView view, int p) =>
        typedSlot(sheetOf(view, r11, w1), c1, p);
    var view = await fx.view(id);
    for (var p = 1; p <= fx.cells.length; p++) {
      expect(inAir(view, p).entry, const RunEntryEmpty(), reason: 'C1 $p');
    }

    // Every step after R11 that takes a tick, mandatory AND optional, in
    // the order of the list: the sentence says "the steps after them"
    // (review 1 of round H, Must 2). A sub-step without a tick of its
    // own (Tick.none) has no box and is never ticked.
    final keys = [for (final r in view.rows) r.key];
    final after = [
      for (final r in view.rows.skip(keys.indexOf(r11) + 1))
        if (r.step?.tick == const Known(Tick.mandatory) ||
            r.step?.tick == const Known(Tick.optional))
          r.key,
    ];
    expect(after, isNotEmpty);
    // The shipped list has optional steps after R11: they are ticked too.
    expect([
      for (final key in after)
        if (rowOf(view, key).step!.tick == const Known(Tick.optional)) key,
    ], isNotEmpty);
    for (final key in after) {
      expect(
        await fx.runs.saveStepState(id, key, AnswerState.passed),
        const Saved(),
        reason: key,
      );
    }
    view = await fx.view(id);
    for (final key in after) {
      expect(rowOf(view, key).step!.state, AnswerState.passed, reason: key);
    }
    for (var p = 1; p <= fx.cells.length; p++) {
      expect(inAir(view, p).entry, const RunEntryEmpty(), reason: 'C1 $p');
    }

    // Everything else the completion asks, the millivolts in air left out.
    for (final row in view.rows) {
      if (row.step?.tick == const Known(Tick.mandatory) &&
          row.step!.state != AnswerState.passed) {
        expect(
          await fx.runs.saveStepState(id, row.key, AnswerState.passed),
          const Saved(),
          reason: row.key,
        );
      }
    }
    view = await fx.view(id);
    for (final (target, unit, text) in _missing(view)) {
      if (_inAir(target)) continue;
      final outcome = text
          ? await fx.runs.saveText(id, target, 'Invented text')
          : await fx.runs.saveNumber(
              id,
              target,
              number: _number,
              typedText: null,
              typedIn: unit,
            );
      expect(outcome, const Saved(), reason: '$target');
    }

    // The completion is refused for the millivolts in air alone, at every
    // position, and writes nothing.
    final before = (await fx.store.run(id))!;
    final refused = await fx.runs.complete(id);
    expect(refused, isA<CompletionRefused>());
    expect((refused as CompletionRefused).blockers, [
      for (var p = 1; p <= fx.cells.length; p++)
        RunBlocker(
          kind: RunBlockerKind.valueMissing,
          stepKey: r11,
          valueKey: c1,
          position: p,
        ),
    ]);
    expect((await fx.store.run(id))!, before, reason: 'nothing written');

    // Filled later.
    view = await fx.view(id);
    for (var p = 1; p <= fx.cells.length; p++) {
      final slot = inAir(view, p);
      expect(
        await fx.runs.saveNumber(
          id,
          slot.target!,
          number: _air,
          typedText: null,
          typedIn: sheetOf(
            view,
            r11,
            w1,
          ).columns.singleWhere((c) => c.columnId == c1).spec.unit,
        ),
        const Saved(),
        reason: 'C1 $p',
      );
    }
    view = await fx.view(id);
    for (var p = 1; p <= fx.cells.length; p++) {
      expect(inAir(view, p).entry, RunEntryNumber(_air), reason: 'C1 $p');
    }
    for (final key in after) {
      expect(rowOf(view, key).step!.state, AnswerState.passed, reason: key);
    }
    expect(view.blockers, isEmpty);
    expect(await fx.runs.complete(id), const RunCompleted());
    expect((await fx.store.run(id))!.status, db.RunStatus.completed);
  });
}
