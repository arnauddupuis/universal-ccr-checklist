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

// The runs repository and the layer under it, after the one correction round
// of the trip build (task K1 of wave 4; decisions D65 (n), D68): what the
// reviews of task R found that no test held, on a real database file over
// the SHIPPED files of assets/checklists.
//
// No domain value is typed: every limit, level, duration, text and cell
// type comes from the shipped files, the factor of the pound is read from
// the quote of decision D65 (a), and every expected judgement is what the
// rules give on the same snapshot of the run. TEST FIXTURES, INVENTED (named
// so where they are written): the days, the numbers and texts typed.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart'
    show judgementInputOf;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/rules/completion.dart' show rowsOfList;
import 'package:universal_ccr_checklist/rules/judge_run.dart' show judgeRun;

import '../db/support.dart' show databaseFile;
import 'runs_repository_support.dart';

/// TEST FIXTURE, INVENTED: a number typed in a millivolt field.
final ExactDecimal _mv = ExactDecimal.parse('10.5');

/// REQUIREMENTS.md, line 37 (PLAT-31).
const _plat31 =
    'the Imperial setting only changes depths to feet and weights to pounds '
    '(lb).';

/// The mass of one pound in kilograms, read from the quote of NIST Handbook
/// 44, Appendix C, in decision D65 (a) of docs/step-7/decisions.md ("1
/// avoirdupois pound (lb)" with 0.453 592 37 in the column of the
/// kilograms), never typed here: a unit definition, not a value of a
/// rebreather.
ExactDecimal _poundFromDecisionD65() {
  final row = File('docs/step-7/decisions.md')
      .readAsLinesSync()
      .singleWhere((l) => l.startsWith('| D65 |'));
  final m = RegExp(
    r'"1 avoirdupois pound \(lb\)" with ([0-9][0-9 .]*[0-9]) in the column '
    'of the kilograms',
  ).firstMatch(row);
  expect(m, isNotNull, reason: 'the quote of decision D65 (a)');
  return ExactDecimal.parse(m!.group(1)!.replaceAll(' ', ''));
}

/// A run of the shipped list with readings around the limits of the file
/// (INVENTED readings, chosen so that the rules have something to say: a
/// reading of C1 one millivolt above the highest number of the limits of
/// the column, a battery one volt below its limit, readings of C3 equal to
/// those of C1, R35 failed), and its view.
Future<(int, RunView)> _judgedRun(RunsFixture fx) async {
  final id = await fx.start();
  var view = await fx.view(id);
  final frozen = decodeFrozenRun((await fx.store.run(id))!);
  final column = frozen.model.file.worksheets
      .singleWhere((w) => w.id == w1)
      .columns
      .singleWhere((c) => c.id == c1);
  final high = (column.limits.single as BoundLimit).number.valueOrNull!;
  final battery =
      (rowsOfList(frozen.list)
                  .singleWhere((r) => r.id == r20)
                  .values!
                  .valueOrNull!
                  .single
                  .limits
                  .single
              as BoundLimit)
          .number
          .valueOrNull!;
  final one = ExactDecimal.parse('1');
  for (var p = 1; p <= fx.cells.length; p++) {
    final reading = p == 1 ? high + one : _mv;
    await fx.runs.saveNumber(
      id,
      typedSlot(sheetOf(view, r11, w1), c1, p).target!,
      number: reading,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    await fx.runs.saveNumber(
      id,
      typedSlot(sheetOf(view, r42, w1), c3, p).target!,
      number: reading,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
  }
  await fx.runs.saveNumber(
    id,
    valueOf(view, r20, v14).slots.single.target!,
    number: battery - one,
    typedText: null,
    typedIn: const RunUnitOfFile(FormatUnit.volts),
  );
  await fx.runs.saveStepState(id, r11, AnswerState.passed);
  await fx.runs.saveStepState(id, r35, AnswerState.failed);
  view = await fx.view(id);
  return (id, view);
}

/// Every judgement of [view] where it is PLACED: the run, each row, each
/// timer, each value slot, and each typed cell of a worksheet at the row
/// that fills its column ([RunWorksheetTyped.atThisRow]) only; the same
/// cell shown read-only at another row is a copy of it, not a placement.
List<RunJudgementView> _placed(RunView view) => [
  ...view.unplaced,
  for (final row in view.rows) ...[
    ...row.judgements,
    ...?row.timed?.judgements,
    for (final value in row.values)
      for (final slot in value.slots) ...slot.judgements,
    for (final sheet in row.worksheets)
      for (final line in sheet.lines)
        for (final cell in line.cells)
          if (cell case RunWorksheetTyped(:final slot, atThisRow: true))
            ...slot.judgements,
  ],
];

/// The day [day] moved by [days].
CalendarDate _shift(CalendarDate day, int days) => CalendarDate.fromDateTime(
  DateTime.utc(day.year, day.month, day.day).add(Duration(days: days)),
);

/// Corrects the installation date of [cellId] in [fx] to [day], its type,
/// its position and its manufacture date kept.
Future<void> _correctInstallation(
  RunsFixture fx,
  int cellId,
  CalendarDate day,
) async {
  final cell = (await fx.store.cell(cellId))!;
  await fx.store.correctCell(
    cellId,
    cellTypeId: cell.cellTypeId,
    position: cell.position,
    manufactureDate: cell.manufactureDate,
    installationDate: day,
  );
}

void main() {
  test('decision D68 (d) (review of task R, data, S1): while a run is in '
      'progress, a correction of the installation date of a cell that would '
      'change which cell is installed at the date of the run is refused with '
      'runInProgress, the cell row is unchanged and the reading typed keeps '
      'its position and its target; a correction that changes nothing at '
      'that date, and the same correction with no run in progress, are '
      'accepted', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    var view = await fx.view(id);
    final first = fx.cells.first;
    final slot = typedSlot(sheetOf(view, r11, w1), c1, 1);
    expect(slot.target!.subject, AboutCell(first));
    await fx.runs.saveNumber(
      id,
      slot.target!,
      number: _mv,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    final before = await fx.store.cell(first);

    // After the date of the run: the cell would no longer be installed then.
    await expectLater(
      _correctInstallation(fx, first, _shift(runDay, 1)),
      throwsA(
        isA<db.RefusalException>().having(
          (e) => e.refusal,
          'refusal',
          db.Refusal.runInProgress,
        ),
      ),
    );
    expect(await fx.store.cell(first), before, reason: 'nothing written');
    view = await fx.view(id);
    final kept = typedSlot(sheetOf(view, r11, w1), c1, 1);
    expect(kept.position, RunCellAtPosition(1, cellId: first));
    expect(kept.entry, RunEntryNumber(_mv));
    expect(kept.target, slot.target);

    // A day earlier still installs the cell before the run: nothing moves.
    final earlier = _shift(installedDay, -1);
    await _correctInstallation(fx, first, earlier);
    expect((await fx.store.cell(first))!.installationDate, earlier);
    expect(
      typedSlot(sheetOf(await fx.view(id), r11, w1), c1, 1).entry,
      RunEntryNumber(_mv),
    );
    // The day of the run itself still installs it then.
    await _correctInstallation(fx, first, runDay);
    expect((await fx.store.cell(first))!.installationDate, runDay);

    // With no run in progress on the unit, the same correction is accepted.
    await fx.runs.cancel(id);
    final after = _shift(runDay, 1);
    await _correctInstallation(fx, first, after);
    expect((await fx.store.cell(first))!.installationDate, after);
  });

  test('decision D68 (d), its unit filter (review of wave 4, task K1, '
      '"Should" 1; decision D69 (d)): a run in progress on ANOTHER unit '
      'refuses no correction of the installation date of a cell', () async {
    final fx = await RunsFixture.open();
    await fx.start();
    // INVENTED: a second unit of the same model, its cells installed on the
    // same day as those of the first.
    final other = await fx.store.addUnit(
      db.NewUnit(
        modelId: fx.modelId,
        name: 'Invented other unit',
        cellCount: fx.cells.length,
      ),
    );
    final cell = await fx.store.addCell(
      db.NewCell(
        unitId: other,
        cellTypeId: fx.typeIds[fx.galvanic]!,
        position: 1,
        installationDate: installedDay,
      ),
    );
    // After the date of the run on the first unit: refused on that unit
    // (the test above), accepted on this one.
    final after = _shift(runDay, 1);
    await _correctInstallation(fx, cell, after);
    expect((await fx.store.cell(cell))!.installationDate, after);
  });

  test(
    'decision D68 (d), the edge of the removal date (review of wave 4, '
    'task K1, "Should" 1; decision D69 (d)): a cell removed ON the date of '
    'the run in progress is not installed at that date, so a correction '
    'of its installation date changes nothing at that date and is not '
    'refused with runInProgress (it is refused only because the '
    'installation would come after the removal, the check that follows)',
    () async {
      final fx = await RunsFixture.open();
      final first = fx.cells.first;
      // Before the run: a removal date is never changed during one. The
      // position takes, on that day, the cell that replaces it (INVENTED).
      await fx.store.setCellRemovalDate(first, runDay);
      final replacing = await fx.store.addCell(
        db.NewCell(
          unitId: fx.unitId,
          cellTypeId: fx.typeIds[fx.galvanic]!,
          position: 1,
          installationDate: runDay,
        ),
      );
      final id = await fx.start();
      expect(
        typedSlot(sheetOf(await fx.view(id), r11, w1), c1, 1).position,
        RunCellAtPosition(1, cellId: replacing),
        reason: 'the cell removed on the run day is not the one of the run',
      );
      await expectLater(
        _correctInstallation(fx, first, _shift(runDay, 1)),
        throwsA(
          isA<db.RefusalException>().having(
            (e) => e.refusal,
            'refusal',
            db.Refusal.removalBeforeInstallation,
          ),
        ),
      );
      expect((await fx.store.cell(first))!.installationDate, installedDay);
    },
  );

  test(
    'decision D68 (d): a removal date of a cell is never changed while a '
    'run is in progress on its unit (decision D41 (a), already so)',
    () async {
      final fx = await RunsFixture.open();
      await fx.start();
      await expectLater(
        fx.store.setCellRemovalDate(fx.cells.first, _shift(runDay, -1)),
        throwsA(
          isA<db.RefusalException>().having(
            (e) => e.refusal,
            'refusal',
            db.Refusal.runInProgress,
          ),
        ),
      );
      expect((await fx.store.cell(fx.cells.first))!.removalDate, isNull);
    },
  );

  test('decision D68 (c), present behaviour that the seam now says: in a '
      'record, the typed values, the recorded warnings and the fingerprint '
      'are what the run stored, while the installation date and the age of a '
      'cell at row R10 follow the cell as it is recorded today', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final view = await fx.view(id);
    await fx.runs.saveNumber(
      id,
      typedSlot(sheetOf(view, r11, w1), c1, 1).target!,
      number: _mv,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    await fx.runs.saveStepState(id, r35, AnswerState.failed);
    await fx.runs.abort(id);
    final before = (await fx.runs.record(id) as RecordOpened).record;
    final first = fx.cells.first;
    // INVENTED: the installation date corrected after the closing.
    final corrected = CalendarDate(2020, 1, 15);
    await _correctInstallation(fx, first, corrected);
    final after = (await fx.runs.record(id) as RecordOpened).record;
    expect(after.hash, RunHashCheck.matches);
    expect(warningsOf(after.view), warningsOf(before.view));
    expect(
      typedSlot(sheetOf(after.view, r11, w1), c1, 1).entry,
      RunEntryNumber(_mv),
    );
    RunEntryCellAge age(RunRecord r) =>
        valueOf(r.view, r10, v5).slots.first.entry as RunEntryCellAge;
    expect(age(before).installationDate, installedDay);
    expect(age(after).installationDate, corrected);
    expect(age(after).age, isNot(age(before).age));
    expect(age(after).judged, isNull);
  });

  test(
    'an unreadable run in progress takes an abort and a cancel, never a '
    'completion; a closed run that reads as unreadable takes nothing '
    '(RunUnreadable, decision D65 (b); review of the seams, fault R5)',
    () async {
      final fx = await RunsFixture.open();
      var id = await fx.start();
      fx.judge = (_) => throw StateError('INVENTED failure of the rules');
      expect(await fx.runs.run(id), isA<RunUnreadable>());
      expect(await fx.runs.complete(id), isNot(isA<RunCompleted>()));
      expect(await fx.runs.cancel(id), const RunCancelled());
      id = await fx.start();
      expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
      final read = await fx.runs.run(id);
      expect(read, isA<RunUnreadable>());
      expect((read as RunUnreadable).head.state, RunState.aborted);
      const closed = RunAlreadyClosed(RunState.aborted);
      expect(await fx.runs.abort(id), closed);
      expect(await fx.runs.complete(id), closed);
      expect(await fx.runs.cancel(id), closed);
    },
  );

  test('PLAT-31 "$_plat31" (the part on weights; the repository part): the '
      'weight of row R24 (V17) is in kilograms under Metric and in pounds '
      'under Imperial; a weight typed in pounds is stored in kilograms by '
      'the factor that decision D65 (a) quotes from NIST Handbook 44, and '
      'shown back in pounds', () async {
    expectQuoted(_plat31);
    final pound = _poundFromDecisionD65();
    final fx = await RunsFixture.open();
    final id = await fx.start();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    var view = await fx.view(id);
    const kilograms = RunUnitBySetting(UnitBySetting.weight, RunSystem.metric);
    const pounds = RunUnitBySetting(UnitBySetting.weight, RunSystem.imperial);
    expect(valueOf(view, r24, v17).spec.unit, kilograms);
    await fx.store.setMeasurementSystem(db.MeasurementSystem.imperial);
    view = await fx.view(id);
    expect(valueOf(view, r24, v17).spec.unit, pounds);
    // INVENTED weight, in pounds.
    final typed = ExactDecimal.parse('10');
    expect(
      await fx.runs.saveNumber(
        id,
        valueOf(view, r24, v17).slots.single.target!,
        number: typed,
        typedText: null,
        typedIn: pounds,
      ),
      const Saved(),
    );
    final stored = (await fx.store.valuesOf(id))
        .singleWhere((v) => v.valueKey == v17);
    expect(stored.number, typed * pound, reason: 'stored in kilograms');
    view = await fx.view(id);
    expect(valueOf(view, r24, v17).slots.single.entry, RunEntryNumber(typed));
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    view = await fx.view(id);
    expect(
      valueOf(view, r24, v17).slots.single.entry,
      RunEntryNumber(typed * pound),
    );
  });

  test('an emptied text clears its value: saveText with an empty text, or '
      'with none, leaves no text stored and an empty entry (review of task '
      'R, data, S5, fault G9)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final target = valueOf(await fx.view(id), r15, v10).slots.single.target!;
    for (final cleared in <String?>['', null]) {
      // INVENTED text.
      await fx.runs.saveText(id, target, 'Invented mix');
      expect(
        valueOf(await fx.view(id), r15, v10).slots.single.entry,
        const RunEntryText('Invented mix'),
      );
      expect(await fx.runs.saveText(id, target, cleared), const Saved());
      expect(
        valueOf(await fx.view(id), r15, v10).slots.single.entry,
        const RunEntryEmpty(),
      );
      for (final v in await fx.store.valuesOf(id)) {
        if (v.valueKey == v10) expect(v.text, isNull, reason: '"$cleared"');
      }
    }
  });

  test(
    'a blocker marks only its own position: R11 passed with C1 typed at '
    'position 1 only marks positions 2 and 3 as missing, never position 1 '
    '(review of task R, data, S5, fault G17; judgement, fault F15)',
    () async {
      final fx = await RunsFixture.open();
      final id = await fx.start();
      var view = await fx.view(id);
      await fx.runs.saveNumber(
        id,
        typedSlot(sheetOf(view, r11, w1), c1, 1).target!,
        number: _mv,
        typedText: null,
        typedIn: const RunUnitOfFile(FormatUnit.millivolts),
      );
      await fx.runs.saveStepState(id, r11, AnswerState.passed);
      view = await fx.view(id);
      final missing = [
        for (final b in view.blockers)
          if (b.stepKey == r11 && b.valueKey == c1) b.position,
      ];
      expect(missing, [for (var p = 2; p <= fx.cells.length; p++) p]);
      for (var p = 1; p <= fx.cells.length; p++) {
        expect(
          typedSlot(sheetOf(view, r11, w1), c1, p).blocksCompletion,
          p != 1,
          reason: 'position $p',
        );
      }
    },
  );

  test('the count of the judgements: the warnings placed in a view (the '
      'worksheet counted at the row that fills each column only) are those '
      'of judgeRun on the snapshot of the run, one for one, and no '
      'judgement is placed twice; the worksheet shown at its other row '
      'repeats the same judgements, read-only (review of task R, judgement, '
      '"should" 1 and 2, fault F2)', () async {
    final fx = await RunsFixture.open();
    final (id, view) = await _judgedRun(fx);
    final snapshot = (await fx.store.runSnapshot(id))!;
    final expected = judgeRun(
      judgementInputOf(snapshot.atClosing, decodeFrozenRun(snapshot.run)),
    );
    expect(expected.warnings, isNotEmpty);
    final placed = _placed(view);
    final warnings = [
      for (final j in placed)
        if (j
            case RunWarningAt(:final warning) ||
                RunWarningAtLeast(:final warning))
          warning,
    ];
    expect(warnings, unorderedEquals(expected.warnings));
    expect(warnings, hasLength(expected.warnings.length));
    expect(placed.toSet(), hasLength(placed.length), reason: 'none twice');
    // The read-only copy at another row holds what its filling row holds.
    final byCell = <(String, int), RunValueSlot>{};
    for (final row in view.rows) {
      for (final sheet in row.worksheets) {
        for (final line in sheet.lines) {
          for (final (i, cell) in line.cells.indexed) {
            if (cell case RunWorksheetTyped(:final slot, atThisRow: true)) {
              byCell[(sheet.columns[i].columnId, line.position.position)] =
                  slot;
            }
          }
        }
      }
    }
    for (final row in view.rows) {
      for (final sheet in row.worksheets) {
        for (final line in sheet.lines) {
          for (final (i, cell) in line.cells.indexed) {
            if (cell case RunWorksheetTyped(:final slot, atThisRow: false)) {
              final filling =
                  byCell[(sheet.columns[i].columnId, line.position.position)];
              expect(filling, isNotNull);
              expect(slot.judgements, filling!.judgements);
            }
          }
        }
      }
    }
  });

  test('a position with two cells at the date of the run (written behind '
      'the layer, which refuses it) takes no save: its slots have no target, '
      'and which cell was read is never guessed (review of task R, '
      'judgement, fault F23)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final type = fx.typeIds[fx.galvanic]!;
    final tool = raw.sqlite3.open(databaseFile(fx.dir).path);
    addTearDown(tool.close);
    // A second cell at position 1, with no installation date and removed
    // after the day of the run (INVENTED day): installed at that date too.
    tool.execute(
      'INSERT INTO cells (unit_id, cell_type_id, position, removal_date) '
      'VALUES (?, ?, 1, ?)',
      [fx.unitId, type, _shift(runDay, 30).format()],
    );
    final atOne = [
      for (final c in await fx.store.cellsInstalledAt(fx.unitId, runDay))
        if (c.position == 1) c.id,
    ];
    expect(atOne, hasLength(2));
    final view = await fx.view(id);
    for (final (row, column) in [(r11, c1), (r42, c3)]) {
      final slot = typedSlot(sheetOf(view, row, w1), column, 1);
      expect(slot.position, RunCellsAtPosition(1, cellIds: atOne));
      expect(slot.target, isNull, reason: '$row $column');
      expect(
        typedSlot(sheetOf(view, row, w1), column, 2).target,
        isNotNull,
        reason: 'the other positions take their saves',
      );
    }
  });

  test('a completion and an abort at once: one closes the run, the other '
      'finds it closed (RunAlreadyClosed, with the state the first gave), '
      'and the run is closed once (review of the layer, closing, "Should" '
      '3)', () async {
    final fx = await RunsFixture.open();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    final id = await fx.start();
    // Every mandatory step passed and every value that stops the
    // completion typed (INVENTED numbers and texts).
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
                number: _mv,
                typedText: null,
                typedIn: sheet.columns[i].spec.unit,
              );
            }
          }
        }
      }
    }
    expect((await fx.view(id)).blockers, isEmpty);
    final outcomes = await Future.wait<Object>([
      fx.runs.complete(id),
      fx.runs.abort(id),
    ]);
    final status = (await fx.store.run(id))!.status;
    if (status == db.RunStatus.completed) {
      expect(outcomes, [
        const RunCompleted(),
        const RunAlreadyClosed(RunState.completed),
      ]);
    } else {
      expect(status, db.RunStatus.aborted);
      expect(outcomes, [
        const RunAlreadyClosed(RunState.aborted),
        const RunAborted(reasonKept: true),
      ]);
    }
  });

  test('the tie order of the runs of a unit: on one day, a run with a time '
      'first, then the runs with no time, the latest started first (the '
      'layer, runSummariesOf: "then the latest started"; review of the '
      'layer, closing, "Should" 4)', () async {
    final fx = await RunsFixture.open();
    // INVENTED: three runs on the same day; the first keeps its time, the
    // other two have none.
    final timed = await fx.start();
    await fx.runs.abort(timed);
    final first = await fx.start();
    await fx.runs.saveDateTime(first, runDay, null);
    await fx.runs.abort(first);
    final second = await fx.start();
    await fx.runs.saveDateTime(second, runDay, null);
    expect(
      [for (final e in (await fx.runs.summaries(fx.unitId))!) e.head.runId],
      [timed, second, first],
    );
  });

  test('the record of a run aborted while the rules could not judge it '
      'gives the recorded row "not judged at the closing", never drops it: '
      'in the run placed nowhere when the record reads, in the recorded '
      'rows when it cannot (review of task R, judgement, "should" 2, fault '
      'F3; domain, S2)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    fx.judge = (_) => throw StateError('INVENTED failure of the rules');
    expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
    bool notJudgedAtClosing(RunJudgementView j) => switch (j) {
      RunWarningAt(:final warning) =>
        warning.cause == WarningCause.notJudgedAtClosing,
      _ => false,
    };
    // The rules still fail: the record cannot judge its "at least".
    final unreadable = await fx.runs.record(id);
    switch (unreadable) {
      case RecordUnreadable(:final recorded):
        expect(recorded.where(notJudgedAtClosing), hasLength(1));
      case RecordOpened(:final record):
        expect(record.view.unplaced.where(notJudgedAtClosing), hasLength(1));
      default:
        fail('$unreadable');
    }
    // The rules judge again: the record reads, the row is in the run.
    fx.judge = judgeRun;
    final read = await fx.runs.record(id);
    expect(read, isA<RecordOpened>());
    final record = (read as RecordOpened).record;
    expect(record.view.head.state, RunState.aborted);
    expect(record.view.unplaced.where(notJudgedAtClosing), hasLength(1));
  });
}
