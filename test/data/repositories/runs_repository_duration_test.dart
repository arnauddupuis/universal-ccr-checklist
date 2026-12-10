// The hours and minutes of a value (decision D91; task F of wave 2): row R22
// of the shipped Sidewinder list, "Note surface interval before this dive:
// {V15}", whose value V15 is "hours and minutes, none, optional"
// (docs/content/sidewinder.md, R22; Arnaud's answer Q19: "a) duration in
// hours and minutes."), over the SHIPPED files, on a real database file.
//
// What a run stores for it enters the hash of a closed run and can never be
// changed (decision D91 (a) to (d)): a duration is its whole number of
// minutes in the number columns, at scale 0, with no text; a duration not
// complete yet is its text as typed, with no number; anything else reads as
// "cannot be read", never as a duration.
//
// No domain value is typed: the rows, their steps and their values come from
// the shipped files. TEST FIXTURES, INVENTED (named so where they are
// written): the hours and minutes typed, the numbers and texts typed in the
// other fields to reach a completion.
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import '../db/support.dart' show databaseFile;
import 'runs_repository_support.dart';

/// The row and the value of the surface interval in the shipped file
/// (identifiers of the sheet, not values).
const r22 = 'sidewinder.R22', v15 = 'sidewinder.V15';

/// FIELD-01, REQUIREMENTS.md lines 74 and 78 ("Every field has: ...").
const field01 = 'an **answer**, which has a type.';

/// The columns of the value V15 of the run [id], as stored, read behind the
/// layer: (number_unscaled, number_scale, text_value); null when no row.
(int?, int?, String?)? storedColumns(RunsFixture fx, int id) {
  final tool = raw.sqlite3.open(databaseFile(fx.dir).path);
  try {
    final rows = tool.select(
      'SELECT number_unscaled, number_scale, text_value FROM answer_values '
      'WHERE run_id = ? AND value_key = ?',
      [id, v15],
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (
      row['number_unscaled'] as int?,
      row['number_scale'] as int?,
      row['text_value'] as String?,
    );
  } finally {
    tool.close();
  }
}

/// Passes every mandatory step of the run [id] and types every value that
/// stops its completion (INVENTED numbers and texts); the optional steps
/// stay unanswered.
Future<void> fillToComplete(RunsFixture fx, int id) async {
  var view = await fx.view(id);
  for (final row in view.rows) {
    if (row.step?.tick == const Known(Tick.mandatory)) {
      await fx.runs.saveStepState(id, row.key, AnswerState.passed);
    }
  }
  view = await fx.view(id);
  for (final row in view.rows) {
    for (final value in row.values) {
      for (final slot in value.slots) {
        if (!slot.blocksCompletion || slot.target == null) continue;
        if (value.type == const Known(ValueType.text)) {
          await fx.runs.saveText(id, slot.target!, 'Invented text');
        } else {
          await fx.runs.saveNumber(
            id,
            slot.target!,
            number: ExactDecimal.parse('3'),
            typedText: null,
            typedIn: value.spec.unit,
          );
        }
      }
    }
    for (final sheet in row.worksheets) {
      for (final line in sheet.lines) {
        for (final (i, cell) in line.cells.indexed) {
          if (cell case RunWorksheetTyped(:final slot, atThisRow: true)
              when slot.blocksCompletion && slot.target != null) {
            await fx.runs.saveNumber(
              id,
              slot.target!,
              number: ExactDecimal.parse('10.5'),
              typedText: null,
              typedIn: sheet.columns[i].spec.unit,
            );
          }
        }
      }
    }
  }
  expect((await fx.view(id)).blockers, isEmpty);
}

void main() {
  test('THE PREMISE OF DECISION D91, through the layer as it was before the '
      'task: a value of the type hours and minutes (V15 of row R22, sheet '
      'R22, Q19 a) saved as the number 90 at scale 0 with no text reads back '
      'as 90 / 0 / NULL; the run is completed; its hash holds (FIELD-01 '
      '"$field01")', () async {
    expectQuoted(field01);
    final fx = await RunsFixture.open();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    final id = await fx.start();
    final view = await fx.view(id);
    expect(
      valueOf(view, r22, v15).type,
      const Known(ValueType.hoursAndMinutes),
    );
    // INVENTED: 1 h 30, as its whole number of minutes.
    await fx.store.saveValue(id, r22, v15, number: ExactDecimal.parse('90'));
    expect(storedColumns(fx, id), (90, 0, null));
    await fillToComplete(fx, id);
    expect(await fx.runs.complete(id), const RunCompleted());
    expect(storedColumns(fx, id), (90, 0, null));
    expect(await fx.store.verifyRunHash(id), isNull);
  });
}
