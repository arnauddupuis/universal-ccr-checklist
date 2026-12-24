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

/// The target of the value V15 of the run [id].
Future<RunValueTarget> v15Target(RunsFixture fx, int id) async =>
    valueOf(await fx.view(id), r22, v15).slots.single.target!;

/// What the view of the run [id] shows for V15.
Future<RunEntry> v15Entry(RunsFixture fx, int id) async =>
    valueOf(await fx.view(id), r22, v15).slots.single.entry;

/// Writes the columns of the value V15 of the run [id] by hand, behind the
/// layer: what a later version, or a hand, could leave there.
void writeByHand(
  RunsFixture fx,
  int id, {
  required int? unscaled,
  required int? scale,
  required String? text,
}) {
  final tool = raw.sqlite3.open(databaseFile(fx.dir).path);
  try {
    tool.execute(
      'UPDATE answer_values SET number_unscaled = ?, number_scale = ?, '
      'text_value = ? WHERE run_id = ? AND value_key = ?',
      [unscaled, scale, text, id, v15],
    );
    expect(tool.updatedRows, 1);
  } finally {
    tool.close();
  }
}

/// The stored forms that decision D91 (d) says cannot be read, each with
/// what it is (TEST FIXTURES, INVENTED: the numbers and the text).
const List<(String, int?, int?, String?)> unreadableForms = [
  ('a scale of 1 (1.5)', 15, 1, null),
  ('a negative number', -90, 0, null),
  ('the text "soon"', null, null, 'soon'),
  ('a number with a text', 90, 0, '1:30'),
  ('more digits of hours than the field takes', null, null, '1234:75'),
];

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

  test('decision D91 (a): a duration is saved as its whole number of '
      'minutes at scale 0 with no text (1 h 30 stores 90 / 0 / NULL) and '
      'reads back as a duration, never as a bare number (sheet R22, Q19 a; '
      'FIELD-01 "$field01")', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final target = await v15Target(fx, id);
    // INVENTED: 1 h 30.
    expect(
      await fx.runs.saveHoursAndMinutes(
        id,
        target,
        minutes: 90,
        typedText: null,
      ),
      const Saved(),
    );
    expect(storedColumns(fx, id), (90, 0, null));
    expect(await v15Entry(fx, id), const RunEntryHoursAndMinutes(90));
  });

  test('decision D91 (a), each line with its example: "2" and nothing is '
      '120, nothing and "45" is 45, "0" and "0" is 0 (a value), "01" and '
      '"05" is 65; each stored as that many minutes at scale 0', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final target = await v15Target(fx, id);
    // The whole numbers of minutes of the examples of decision D91 (a); the
    // field gives them from what is typed (test/ui/run/
    // run_duration_field_test.dart).
    for (final minutes in [120, 45, 0, 65]) {
      await fx.runs.saveHoursAndMinutes(
        id,
        target,
        minutes: minutes,
        typedText: null,
      );
      expect(storedColumns(fx, id), (minutes, 0, null), reason: '$minutes');
      expect(
        await v15Entry(fx, id),
        RunEntryHoursAndMinutes(minutes),
        reason: '$minutes',
      );
    }
  });

  test('decision D91 (b): "1" and "75" is not a duration yet: stored as the '
      'text "1:75" with no number, and read back as typed; hours empty: '
      '":75"; it never blocks the completion of the optional V15 ("Value '
      'V15: hours and minutes, none, optional", docs/content/sidewinder.md, '
      'R22)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final target = await v15Target(fx, id);
    for (final typed in ['1:75', ':75']) {
      expect(
        await fx.runs.saveHoursAndMinutes(
          id,
          target,
          minutes: null,
          typedText: typed,
        ),
        const Saved(),
      );
      expect(storedColumns(fx, id), (null, null, typed));
      expect(await v15Entry(fx, id), RunEntryTyping(typed));
      final view = await fx.view(id);
      expect(
        view.blockers.where((b) => b.valueKey == v15),
        isEmpty,
        reason: 'optional',
      );
    }
  });

  test(
    'decision D91 (c): both fields empty clears the value, as an emptied '
    'number field is cleared (saveNumber with no number and no text)',
    () async {
      final fx = await RunsFixture.open();
      final id = await fx.start();
      final target = await v15Target(fx, id);
      await fx.runs.saveHoursAndMinutes(
        id,
        target,
        minutes: 90,
        typedText: null,
      );
      expect(
        await fx.runs.saveHoursAndMinutes(
          id,
          target,
          minutes: null,
          typedText: null,
        ),
        const Saved(),
      );
      expect(storedColumns(fx, id), (null, null, null));
      expect(await v15Entry(fx, id), const RunEntryEmpty());
    },
  );

  test('a closed run refuses the save as it refuses a number: '
      'RunAlreadyClosed, and nothing written', () async {
    final fx = await RunsFixture.open();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    final id = await fx.start();
    final target = await v15Target(fx, id);
    await fx.runs.saveHoursAndMinutes(id, target, minutes: 90, typedText: null);
    await fillToComplete(fx, id);
    expect(await fx.runs.complete(id), const RunCompleted());
    const closed = RunAlreadyClosed(RunState.completed);
    expect(
      await fx.runs.saveHoursAndMinutes(
        id,
        target,
        minutes: 45,
        typedText: null,
      ),
      closed,
    );
    expect(
      await fx.runs.saveNumber(
        id,
        target,
        number: ExactDecimal.parse('45'),
        typedText: null,
        typedIn: const RunNoUnit(),
      ),
      closed,
      reason: 'the same refusal as a number',
    );
    expect(storedColumns(fx, id), (90, 0, null));
  });

  test('the record of a completed run gives the duration, 90 minutes, and '
      'its hash verifies (decision D91; FIELD-01 "$field01")', () async {
    final fx = await RunsFixture.open();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    final id = await fx.start();
    await fx.runs.saveHoursAndMinutes(
      id,
      await v15Target(fx, id),
      minutes: 90,
      typedText: null,
    );
    await fillToComplete(fx, id);
    expect(await fx.runs.complete(id), const RunCompleted());
    final record = (await fx.runs.record(id) as RecordOpened).record;
    expect(record.hash, RunHashCheck.matches);
    expect(
      valueOf(record.view, r22, v15).slots.single.entry,
      const RunEntryHoursAndMinutes(90),
    );
    expect(await fx.store.verifyRunHash(id), isNull);
  });

  for (final (what, unscaled, scale, text) in unreadableForms) {
    test('decision D91 (d): a value in hours and minutes stored by hand as '
        '$what reads as "cannot be read" (RunEntryUnreadable), never as a '
        'duration', () async {
      final fx = await RunsFixture.open();
      final id = await fx.start();
      await fx.runs.saveHoursAndMinutes(
        id,
        await v15Target(fx, id),
        minutes: 90,
        typedText: null,
      );
      writeByHand(fx, id, unscaled: unscaled, scale: scale, text: text);
      expect(storedColumns(fx, id), (unscaled, scale, text));
      expect(await v15Entry(fx, id), const RunEntryUnreadable());
    });
  }

  test('decision D91 (d), in a record: a scale of 1 stored by hand before '
      'the completion reads as "cannot be read" in the record of the run, '
      'whose hash verifies', () async {
    final fx = await RunsFixture.open();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    final id = await fx.start();
    await fx.runs.saveHoursAndMinutes(
      id,
      await v15Target(fx, id),
      minutes: 90,
      typedText: null,
    );
    // INVENTED: 1.5, a scale of 1.
    writeByHand(fx, id, unscaled: 15, scale: 1, text: null);
    await fillToComplete(fx, id);
    expect(await fx.runs.complete(id), const RunCompleted());
    final record = (await fx.runs.record(id) as RecordOpened).record;
    expect(record.hash, RunHashCheck.matches);
    expect(
      valueOf(record.view, r22, v15).slots.single.entry,
      const RunEntryUnreadable(),
    );
  });

  test('a negative number of minutes, minutes with a text, and a text that '
      'is not the hours, a colon and the minutes are programming errors: '
      'each throws an ArgumentError and writes nothing', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final target = await v15Target(fx, id);
    for (final (minutes, typed) in <(int?, String?)>[
      (-1, null),
      (90, '1:30'),
      (null, 'soon'),
      (null, '1:300'),
    ]) {
      expect(
        () => fx.runs.saveHoursAndMinutes(
          id,
          target,
          minutes: minutes,
          typedText: typed,
        ),
        throwsArgumentError,
        reason: '$minutes $typed',
      );
    }
    expect(storedColumns(fx, id), isNull, reason: 'nothing written');
  });

  test('decision D93 (2): a text is saved only while the value is not a '
      'duration yet, its minutes 60 or more; each text that the field never '
      'writes (":", "1:", "1:30", "000:5", "1:59", "") throws an ArgumentError '
      'and writes nothing, also over a duration already stored', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final target = await v15Target(fx, id);
    for (final text in [':', '1:', '1:30', '000:5', '1:59', '']) {
      expect(
        () => fx.runs.saveHoursAndMinutes(
          id,
          target,
          minutes: null,
          typedText: text,
        ),
        throwsArgumentError,
        reason: text,
      );
    }
    expect(storedColumns(fx, id), isNull, reason: 'nothing written');
    expect(
      await fx.runs.saveHoursAndMinutes(
        id,
        target,
        minutes: 90,
        typedText: null,
      ),
      const Saved(),
    );
    expect(
      () => fx.runs.saveHoursAndMinutes(
        id,
        target,
        minutes: null,
        typedText: '1:30',
      ),
      throwsArgumentError,
    );
    expect(storedColumns(fx, id), (90, 0, null), reason: 'kept as it was');
    for (final text in [':60', '000:99']) {
      expect(
        await fx.runs.saveHoursAndMinutes(
          id,
          target,
          minutes: null,
          typedText: text,
        ),
        const Saved(),
        reason: text,
      );
      expect(storedColumns(fx, id), (null, null, text));
    }
  });
}
