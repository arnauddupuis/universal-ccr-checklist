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

// The runs repository (task R of the trip build) over the SHIPPED files,
// on a real database file: the start and its refusals, the view of a run in
// progress with its judgement, the saves kept after the file is closed and
// opened again, the cells at the date of the run, the units of a depth, the
// timers, and the change signal.
//
// No domain value is typed: every limit, level, duration, text and cell
// type comes from the shipped files, and every expected judgement is what
// the rules give on the same snapshot of the run. TEST FIXTURES, INVENTED
// (named so where they are written): the diver's name, the days, the time,
// the dates of the cells, the numbers and texts typed.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart'
    show BoundLevel, DatabaseLevelEditor;
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart'
    show completionInputOf, judgementInputOf, runCellOf;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart'
    show ageLimitDates, judgeCellAge;
import 'package:universal_ccr_checklist/rules/completion.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart' show judgeRun;
import 'package:universal_ccr_checklist/rules/run_input.dart' show RunCell;
import 'package:universal_ccr_checklist/rules/timer_model.dart' show rowTimerOf;
import 'package:universal_ccr_checklist/rules/worksheet_table.dart';

import 'runs_repository_support.dart';

const chk04 =
    'start a checklist process (process can be started for any units '
    'defined, but uses the `default` one by default)';
const chk05 = 'pre-fill user data (name, date, time)';
const chk07 =
    'every time a field is changed, we need to save the current state of '
    'the checklist';
const chk08 =
    'The date needs to be changeable by hand (it is a pre-filled editable '
    'field)';
const chk09 = 'there is never more than one checklist in progress.';
const chk21 =
    'A checklist in progress must be completed, aborted or cancelled before '
    'another one is started.';
const chk26 =
    'When a checklist is reopened after a long pause, the earlier ticks stay '
    'as they are';
const chk31 =
    'A checklist dated in the past: its millivolts belong to the cells that '
    'were installed at that date.';
const field32 = 'a step that failed gets a "failed" mark, which is recorded.';
const field33 =
    'A step can also be "skipped / not applicable", a state of its own, '
    'distinct from done.';
const field34 = 'A step that is not optional cannot be skipped.';
const field19 =
    'for the millivolts of the O2 sensors, in air and in oxygen, a tick is '
    'not enough, the value must be written.';
const field22 =
    '"Dive Location" and "Dive Buddy" are optional fields that any checklist '
    'can have.';
const field15 = 'a checklist has a free notes field';
const plat31 =
    'the Imperial setting only changes depths to feet and weights to pounds '
    '(lb).';
const plat30 = 'every pressure is typed and shown in bar, also in Imperial';
const field45 = 'The time a test was really held is recorded.';
const chk19 =
    'The warning is shown on the home screen, during the checklist and as a '
    'notification.';

/// TEST FIXTURE, INVENTED: a number typed in a millivolt field.
final ExactDecimal _mv = ExactDecimal.parse('10.5');

/// TEST FIXTURE: one foot in metres, the definition of the international
/// foot (NIST Handbook 44, Appendix C: "1 foot = 0.3048 meter (exactly)"),
/// to check a depth typed in feet; not a value of a rebreather.
final ExactDecimal _foot = ExactDecimal.parse('0.3048');

/// The day [day] moved by [days].
CalendarDate _shift(CalendarDate day, int days) => CalendarDate.fromDateTime(
  DateTime.utc(day.year, day.month, day.day).add(Duration(days: days)),
);

void main() {
  test('CHK-04 "$chk04": the run starts on the unit and the list given '
      '(the default unit is the screens\'); CHK-05 "$chk05": the name of '
      'the settings, the date and the time given are the run\'s; the lists '
      'of the model are offered in the order of its file', () async {
    expectQuoted(chk04);
    expectQuoted(chk05);
    final fx = await RunsFixture.open();
    final lists = await fx.runs.startableLists(fx.unitId);
    final file = fx.content.models
        .singleWhere((m) => m.loaded.file.model.id == sidewinder)
        .loaded
        .file;
    expect(lists, [
      for (final l in file.lists)
        if (l.kind == const Known(ListKind.checklist))
          StartableList(
            definitionId: fx.definitionId,
            title: l.title,
            listLanguage: file.defaultLanguage,
          ),
    ]);
    expect(await fx.runs.inProgress(), isNull);
    final id = await fx.start();
    final view = await fx.view(id);
    expect(view.diverName, diverName);
    expect(view.head.date, runDay);
    expect(view.head.time, runTime);
    expect(view.head.state, RunState.inProgress);
    expect(view.head.unitId, fx.unitId);
    expect(view.head.unitName, 'Invented unit');
    expect(view.head.listTitle, file.lists.first.title);
    expect(await fx.runs.inProgress(), view.head);
    final row = (await fx.store.run(id))!;
    expect(row.origin, db.RunOrigin.app);
    expect(row.diverName, diverName);
  });

  test(
    'CHK-09 "$chk09" and CHK-21 "$chk21": a second start is refused with '
    'the run in progress, and writes nothing; a unit or a list that is not '
    'there is gone; an archived unit is refused and offers no list',
    () async {
      expectQuoted(chk09);
      expectQuoted(chk21);
      final fx = await RunsFixture.open();
      final id = await fx.start();
      final head = (await fx.view(id)).head;
      final second = await fx.runs.start(
        unitId: fx.unitId,
        definitionId: fx.definitionId,
        date: runDay,
        time: runTime,
      );
      expect(second, StartRefusedRunInProgress(head));
      expect((await fx.store.runsOf(fx.unitId)).length, 1);
      expect(await fx.runs.cancel(id), const RunCancelled());

      // INVENTED identifiers that the database does not hold.
      expect(
        await fx.runs.start(
          unitId: fx.unitId + 1000,
          definitionId: fx.definitionId,
          date: runDay,
          time: runTime,
        ),
        const RunGone(),
      );
      expect(
        await fx.runs.start(
          unitId: fx.unitId,
          definitionId: fx.definitionId + 1000,
          date: runDay,
          time: runTime,
        ),
        const RunGone(),
      );
      await fx.store.archiveUnit(fx.unitId, runDay);
      expect(
        await fx.runs.start(
          unitId: fx.unitId,
          definitionId: fx.definitionId,
          date: runDay,
          time: runTime,
        ),
        const StartRefusedUnitArchived(),
      );
      expect(await fx.runs.startableLists(fx.unitId), isEmpty);
      expect(await fx.runs.inProgress(), isNull);
    },
  );

  test('decision D61 (a): a start is refused, with the positions and '
      'nothing written, when a position holds no cell or two cells at the '
      'date of the run', () async {
    final fx = await RunsFixture.open();
    // Before the cells were installed: no cell at any position.
    final before = _shift(installedDay, -1);
    expect(
      await fx.runs.start(
        unitId: fx.unitId,
        definitionId: fx.definitionId,
        date: before,
        time: runTime,
      ),
      RefusedCellsAtDate([
        for (var p = 1; p <= fx.cells.length; p++) RunNoCellAtPosition(p),
      ]),
    );
    // A second unit with a cell at position 1 only.
    final other = await fx.store.addUnit(
      db.NewUnit(modelId: fx.modelId, name: 'Invented unit 2', cellCount: 3),
    );
    final type = fx.typeIds[fx.galvanic]!;
    final first = await fx.store.addCell(
      db.NewCell(unitId: other, cellTypeId: type, position: 1),
    );
    expect(
      await fx.runs.start(
        unitId: other,
        definitionId: fx.definitionId,
        date: runDay,
        time: runTime,
      ),
      RefusedCellsAtDate([RunNoCellAtPosition(2), RunNoCellAtPosition(3)]),
    );
    // Position 1: a cell with no installation date, removed after the
    // day of the run, beside a cell installed before it: two cells.
    await fx.store.setCellRemovalDate(first, _shift(runDay, 30));
    await fx.store.addCell(
      db.NewCell(
        unitId: other,
        cellTypeId: type,
        position: 1,
        installationDate: installedDay,
      ),
    );
    for (final p in [2, 3]) {
      await fx.store.addCell(
        db.NewCell(
          unitId: other,
          cellTypeId: type,
          position: p,
          installationDate: installedDay,
        ),
      );
    }
    final atOne = [
      for (final c in await fx.store.cellsInstalledAt(other, runDay))
        if (c.position == 1) c.id,
    ];
    expect(atOne, hasLength(2));
    expect(
      await fx.runs.start(
        unitId: other,
        definitionId: fx.definitionId,
        date: runDay,
        time: runTime,
      ),
      RefusedCellsAtDate([RunCellsAtPosition(1, cellIds: atOne)]),
    );
    expect(await fx.store.runInProgress(), isNull);
  });

  test(
    'the view of a run in progress: every row of the frozen list in '
    'order, numbered among its steps and reminders, a tick on each step '
    'and none on a reminder or a note, the timer of each timed row built '
    'by the model on the frozen row, the application texts of the frozen '
    'copy, one slot per position for a value per cell; FIELD-34 '
    '"$field34": a skip is offered only on a step known to be optional',
    () async {
      expectQuoted(field34);
      final fx = await RunsFixture.open();
      final id = await fx.start();
      final view = await fx.view(id);
      final frozen = decodeFrozenRun((await fx.store.run(id))!);
      final rows = rowsOfList(frozen.list);
      expect([for (final r in view.rows) r.key], [for (final r in rows) r.id]);
      var number = 0;
      for (final r in rows) {
        final shown = rowOf(view, r.id);
        final kind = r.kind.valueOrNull;
        final numbered = kind == RowKind.step || kind == RowKind.reminder;
        expect(shown.number, numbered ? ++number : null, reason: r.id);
        expect(shown.kind, r.kind, reason: r.id);
        expect(shown.text, r.text, reason: r.id);
        expect(shown.parentKey, r.parent, reason: r.id);
        if (kind == RowKind.step) {
          expect(shown.step, isNotNull, reason: r.id);
          expect(shown.step!.tick, r.tick, reason: r.id);
          expect(shown.step!.state, AnswerState.notAnswered, reason: r.id);
          expect(
            shown.step!.maySkip,
            r.tick == const Known(Tick.optional),
            reason: r.id,
          );
        } else {
          expect(shown.step, isNull, reason: r.id);
        }
        final timer = rowTimerOf(r, frozen.cellTypes);
        if (timer is NoTimer) {
          expect(shown.timed, isNull, reason: r.id);
        } else {
          expect(shown.timed!.timer, timer, reason: r.id);
          expect(shown.timed!.record, TimerRecord.none, reason: r.id);
        }
        expect(shown.printedDurations, r.printedDurations, reason: r.id);
        expect([for (final t in shown.shows) t.id], r.shows, reason: r.id);
      }
      expect(rowOf(view, r47).step, isNull);
      expect(rowOf(view, r46).step!.maySkip, isTrue);
      expect(rowOf(view, r8).step!.maySkip, isFalse);
      // The three timed rows of the shipped list.
      for (final key in [r35, r37, r46]) {
        expect(rowOf(view, key).timed?.timer, isA<TimedRow>(), reason: key);
      }
      // R10: one age per position, at the date of the run.
      final ages = valueOf(view, r10, v5).slots;
      expect(
        [for (final s in ages) s.position],
        [
          for (var p = 1; p <= fx.cells.length; p++)
            RunCellAtPosition(p, cellId: fx.cells[p - 1]),
        ],
      );
      // R11 fills C1 (typed) and C2 (computed) of W1; C3 and C4 are shown.
      final sheet = sheetOf(view, r11, w1);
      expect(sheet.columns.map((c) => c.columnId), [c1, c2, c3, c4]);
      expect(sheet.columns.map((c) => c.filledHere), [
        true,
        true,
        false,
        false,
      ]);
      expect(sheet.columns.map((c) => c.filledByDiver), [
        true,
        false,
        true,
        false,
      ]);
      final atOne = typedSlot(sheet, c1, 1);
      expect(atOne.entry, const RunEntryEmpty());
      expect(
        atOne.target,
        RunValueTarget(
          stepKey: r11,
          valueKey: c1,
          subject: AboutCell(fx.cells.first),
        ),
      );
      expect((cellOf(sheet, c3, 1) as RunWorksheetTyped).atThisRow, isFalse);
      expect(
        cellOf(sheet, c2, 1),
        RunWorksheetComputed(const ComputationMissing()),
      );
      expect(
        [for (final t in sheet.shows) t.id],
        [...frozen.model.file.worksheets.singleWhere((w) => w.id == w1).shows],
      );
      for (final t in sheet.shows) {
        expect(
          t.text,
          frozen.appTexts.texts.singleWhere((x) => x.id == t.id).text,
        );
      }
      // The battery value is saved under the identifier of the battery of
      // the file, never a translated name.
      final battery = frozen.model.file.model.batteries.single.id;
      expect(
        valueOf(view, r20, v14).slots.single.target,
        RunValueTarget(
          stepKey: r20,
          valueKey: v14,
          subject: AboutBattery(battery),
        ),
      );
    },
  );

  test('the judgement of a view is judgeRun on the snapshot of the run, '
      'with its frozen copies and at its date: every warning of the rules '
      'is drawn, each on its value, and nothing else; what stops a '
      'completion is what the completion rules give', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    var view = await fx.view(id);
    // INVENTED readings, chosen around the limits of the file so that the
    // rules have something to say: a reading of C1 one millivolt above
    // the highest number of the limits of the column, a battery one volt
    // below its limit, and readings of C3 far below those of C1.
    final frozen = decodeFrozenRun((await fx.store.run(id))!);
    final column = frozen.model.file.worksheets
        .singleWhere((w) => w.id == w1)
        .columns
        .singleWhere((c) => c.id == c1);
    final high = (column.limits.single as BoundLimit).number.valueOrNull!;
    final batteryLimit =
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
    final sheet = sheetOf(view, r11, w1);
    final readings = <int, ExactDecimal>{};
    for (var p = 1; p <= fx.cells.length; p++) {
      readings[p] = p == 1 ? high + one : _mv;
      expect(
        await fx.runs.saveNumber(
          id,
          typedSlot(sheet, c1, p).target!,
          number: readings[p],
          typedText: null,
          typedIn: const RunUnitOfFile(FormatUnit.millivolts),
        ),
        const Saved(),
      );
      expect(
        await fx.runs.saveNumber(
          id,
          typedSlot(sheetOf(view, r42, w1), c3, p).target!,
          number: readings[p],
          typedText: null,
          typedIn: const RunUnitOfFile(FormatUnit.millivolts),
        ),
        const Saved(),
      );
    }
    await fx.runs.saveNumber(
      id,
      valueOf(view, r20, v14).slots.single.target!,
      number: batteryLimit - one,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.volts),
    );
    await fx.runs.saveStepState(id, r11, AnswerState.passed);
    await fx.runs.saveStepState(id, r35, AnswerState.failed);
    view = await fx.view(id);

    final snapshot = (await fx.store.runSnapshot(id))!;
    final input = judgementInputOf(snapshot.atClosing, frozen);
    final expected = judgeRun(input);
    expect(expected.warnings, isNotEmpty);
    expect(warningsOf(view), expected.warnings.toSet());
    // Each warning of a value is on the slot of that value.
    for (final w in expected.warnings) {
      final drawnAt = {
        for (final (at, j) in judgementsOf(view))
          if (j case RunWarningAt(:final warning) when warning == w) at,
      };
      expect(drawnAt, isNotEmpty, reason: '$w');
    }
    final c1Slot = typedSlot(sheetOf(view, r11, w1), c1, 1);
    expect(
      c1Slot.judgements.whereType<RunWarningAt>().map((j) => j.warning.level),
      contains(WarningLevel.critical),
    );
    expect(view.hasCriticalWarning, isTrue);
    // Every entry the rules could not judge is drawn, or said in the
    // warning it would raise.
    final drawnNotJudged = [
      for (final (_, j) in judgementsOf(view))
        if (j case RunNotJudged(:final entry)) entry,
    ];
    for (final n in expected.notJudged) {
      final inWarning = judgementsOf(view).any(
        (x) => switch (x.$2) {
          RunWarningAtLeast(:final warning, :final mayBeHigher) =>
            warning.place == n.place && mayBeHigher.contains(n.why),
          _ => false,
        },
      );
      expect(drawnNotJudged.contains(n) || inWarning, isTrue, reason: '$n');
    }
    final check = checkCompletion(
      completionInputOf(snapshot.atClosing, frozen),
    );
    expect(
      [for (final b in view.blockers) (b.stepKey, b.valueKey, b.position)],
      [for (final b in check.blockers) (b.stepKey, b.valueKey, b.position)],
    );
    expect(view.skippedAtCompletion, isEmpty);
  });

  test('CHK-19 "$chk19" (during the checklist: the repository part): the '
      'age of each cell at row R10 is judged at the DATE OF THE RUN, never '
      'today, with the FROZEN cell types, never the levels of today, and '
      'counted in whole months from its installation', () async {
    expectQuoted(chk19);
    final fx = await RunsFixture.open();
    // INVENTED: the cells were installed long ago; a run dated a few days
    // after their installation.
    final long = CalendarDate(2020, 1, 15);
    for (final cell in fx.cells) {
      await fx.store.correctCell(
        cell,
        cellTypeId: fx.typeIds[fx.galvanic]!,
        position: (await fx.store.cell(cell))!.position,
        manufactureDate: ManufactureDate.day(long),
        installationDate: long,
      );
    }
    final early = _shift(long, 10);
    var id = await fx.start(day: early);
    var view = await fx.view(id);
    final cellRow = (await fx.store.cell(fx.cells.first))!;
    final unitRow = (await fx.store.unit(fx.unitId))!;
    CellAgeToday judged(CellTypesFile file, CalendarDate day) =>
        classifyCellAge(
          judgeCellAge(
            runCellOf(cellRow),
            fx.galvanic,
            file,
            day,
            hardwareOptions: unitRow.hardwareOptions,
          ),
        );
    var frozen = decodeFrozenRun((await fx.store.run(id))!);
    var age = valueOf(view, r10, v5).slots.first.entry as RunEntryCellAge;
    expect(age.judged, judged(frozen.cellTypes, early));
    expect(
      age.judged,
      isNot(
        judged(frozen.cellTypes, CalendarDate.fromDateTime(DateTime.now())),
      ),
      reason: 'a judgement at today\'s date differs',
    );
    expect(age.installationDate, long);
    expect(age.age, CalendarCount(BigInt.zero, years: false));
    expect(
      age.dates,
      CellDatesRead(
        ageLimitDates(
          runCellOf(cellRow),
          fx.galvanic,
          frozen.cellTypes,
          hardwareOptions: unitRow.hardwareOptions,
        ),
      ),
    );
    expect(await fx.runs.cancel(id), const RunCancelled());

    // A level of an age from installation edited before the run: the run
    // freezes the edit; the shipped file does not hold it.
    final editor = DatabaseLevelEditor(fx.store, fx.content);
    final edited = (await editor.levels()).firstWhere(
      (l) =>
          l.editable && l.stored.quantity == Quantity.ageFromInstallation.wire,
    );
    await editor.editNumber(
      edited.stored.id!,
      (edited.shipped!.limit as BoundLevel).value + ExactDecimal.parse('1'),
    );
    // The day the shipped level is reached for these cells.
    final limit = ageLimitDates(
      runCellOf(cellRow),
      fx.galvanic,
      fx.content.cellTypes,
    ).limits.firstWhere((l) => l.levelKey == edited.stored.levelKey).schedule;
    final day = (limit as AgeDated).limitDate;
    id = await fx.start(day: day);
    view = await fx.view(id);
    frozen = decodeFrozenRun((await fx.store.run(id))!);
    age = valueOf(view, r10, v5).slots.first.entry as RunEntryCellAge;
    expect(
      judged(frozen.cellTypes, day),
      isNot(judged(fx.content.cellTypes, day)),
      reason: 'the edit changes the judgement on that day',
    );
    expect(age.judged, judged(frozen.cellTypes, day));
  });

  test('the age of a cell at R10 is the whole count of months from its '
      'installation to the date of the run', () async {
    final fx = await RunsFixture.open();
    // INVENTED: installed on 2026-11-02; on 2026-12-01 not a month yet, on
    // 2026-12-02 one month.
    var id = await fx.start(day: CalendarDate(2026, 12, 1));
    var age =
        valueOf(await fx.view(id), r10, v5).slots.first.entry
            as RunEntryCellAge;
    expect(age.age, CalendarCount(BigInt.zero, years: false));
    await fx.runs.cancel(id);
    id = await fx.start(day: CalendarDate(2026, 12, 2));
    age =
        valueOf(await fx.view(id), r10, v5).slots.first.entry
            as RunEntryCellAge;
    expect(age.age, CalendarCount(BigInt.one, years: false));
  });

  test('CHK-07 "$chk07" and CHK-26 "$chk26": every save is one kept write, '
      'and the run read after the file is closed and opened again is the '
      'same run; FIELD-32 "$field32" and FIELD-33 "$field33": the states are '
      'stored apart; FIELD-22 "$field22" and FIELD-15 "$field15": the texts '
      'of the run are kept; a number half typed is kept as typed and judged '
      'as missing (decision D61 (b))', () async {
    for (final q in [chk07, chk26, field32, field33, field22, field15]) {
      expectQuoted(q);
    }
    final fx = await RunsFixture.open();
    final id = await fx.start();
    var view = await fx.view(id);
    // INVENTED texts and numbers.
    expect(
      await fx.runs.saveRunText(id, RunText.location, 'Invented reef'),
      const Saved(),
    );
    await fx.runs.saveRunText(id, RunText.buddy, 'Invented buddy');
    await fx.runs.saveRunText(id, RunText.notes, 'Invented notes');
    await fx.runs.saveStepState(id, r8, AnswerState.passed);
    await fx.runs.saveStepState(id, r35, AnswerState.failed);
    await fx.runs.saveStepState(id, r46, AnswerState.skipped);
    await fx.runs.saveNumber(
      id,
      valueOf(view, r40, v18).slots.single.target!,
      number: ExactDecimal.parse('200'),
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.bar),
    );
    await fx.runs.saveNumber(
      id,
      typedSlot(sheetOf(view, r11, w1), c1, 2).target!,
      number: null,
      typedText: '9.',
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    await fx.runs.saveStepState(id, r11, AnswerState.passed);
    await fx.runs.saveText(
      id,
      valueOf(view, r15, v10).slots.single.target!,
      'Invented mix',
    );
    view = await fx.view(id);
    expect(view.location, 'Invented reef');
    expect(view.buddy, 'Invented buddy');
    expect(view.notes, 'Invented notes');
    expect(rowOf(view, r8).step!.state, AnswerState.passed);
    expect(rowOf(view, r35).step!.state, AnswerState.failed);
    expect(rowOf(view, r46).step!.state, AnswerState.skipped);
    expect(
      valueOf(view, r40, v18).slots.single.entry,
      RunEntryNumber(ExactDecimal.parse('200')),
    );
    final half = typedSlot(sheetOf(view, r11, w1), c1, 2);
    expect(half.entry, const RunEntryTyping('9.'));
    expect(half.blocksCompletion, isTrue, reason: 'judged as missing');
    final stored = (await fx.store.valuesOf(id))
        .singleWhere((v) => v.valueKey == c1);
    expect(stored.number, isNull, reason: '"9." is never stored as 9');
    expect(stored.text, '9.');
    expect(
      valueOf(view, r15, v10).slots.single.entry,
      const RunEntryText('Invented mix'),
    );
    // The first value of a failed step is recorded as failed.
    expect(
      (await fx.store.answersOf(id)).singleWhere((a) => a.stepKey == r35).state,
      db.StepState.failed,
    );

    final decoded = fx.decodes;
    await fx.reopen();
    expect(await fx.view(id), view);
    expect(
      fx.decodes,
      decoded + 1,
      reason: 'the new repository decoded the run once',
    );
  });

  test(
    'the frozen copies of a run are decoded once for every read and every '
    'save; a field save wakes only the readers of what a run holds',
    () async {
      final fx = await RunsFixture.open();
      final changes = <db.DataChange>[];
      final sub = fx.runs.changes().listen(changes.add);
      addTearDown(sub.cancel);
      final id = await fx.start();
      await pumpEventQueue();
      expect(changes.last.areas, {DataArea.runs});
      final view = await fx.view(id);
      changes.clear();
      final target = typedSlot(sheetOf(view, r11, w1), c1, 1).target!;
      // Ten keystrokes, INVENTED: "1", "10", "10.", "10.5"...
      for (final typed in ['1', '10', '10.', '10.5', '10.55']) {
        final number = typed.endsWith('.') ? null : ExactDecimal.parse(typed);
        await fx.runs.saveNumber(
          id,
          target,
          number: number,
          typedText: number == null ? typed : null,
          typedIn: const RunUnitOfFile(FormatUnit.millivolts),
        );
        await fx.runs.run(id);
      }
      await fx.runs.saveStepState(id, r8, AnswerState.passed);
      await fx.runs.saveRunText(id, RunText.notes, 'Invented');
      await pumpEventQueue();
      expect(changes, hasLength(7));
      for (final c in changes) {
        expect(
          c.areas,
          {DataArea.runContent},
          reason:
              'never units, cells, '
              'runs or settings: the home screen and the unit screen sleep',
        );
      }
      expect(fx.decodes, 1);
      changes.clear();
      await fx.runs.saveDateTime(id, runDay, runTime);
      await pumpEventQueue();
      expect(changes.single.areas, {DataArea.runs, DataArea.runContent});
    },
  );

  test('CHK-08 "$chk08" (the repository part) and decision D61 (a): the '
      'date and the time change; a date at which a position would hold no '
      'cell, or another cell than the one its values point to, is refused, '
      'and nothing moves', () async {
    expectQuoted(chk08);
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
    final valuesBefore = await fx.store.valuesOf(id);
    final runBefore = (await fx.store.run(id))!;
    expect(
      await fx.runs.saveDateTime(id, _shift(installedDay, -1), null),
      RefusedCellsAtDate([
        for (var p = 1; p <= fx.cells.length; p++) RunNoCellAtPosition(p),
      ]),
    );
    expect(await fx.store.valuesOf(id), valuesBefore);
    expect((await fx.store.run(id))!.date, runBefore.date);
    expect((await fx.store.run(id))!.lastChangedAt, runBefore.lastChangedAt);
    final other = _shift(runDay, -1);
    // INVENTED: another time.
    final time = ClockTime(6, 5);
    expect(await fx.runs.saveDateTime(id, other, time), const Saved());
    final head = (await fx.view(id)).head;
    expect(head.date, other);
    expect(head.time, time);
  });

  test('CHK-31 "$chk31": on a unit whose cell was changed, a run dated '
      'before the change points each position to the cell installed at its '
      'date and saves the millivolts on it; a date across the change is '
      'refused once a value points to a cell', () async {
    expectQuoted(chk31);
    final fx = await RunsFixture.open();
    // INVENTED: the cell of position 1 changed a week before the run day.
    final changed = _shift(runDay, -7);
    final fresh = await fx.store.changeCell(
      fx.unitId,
      1,
      cellTypeId: fx.typeIds[fx.galvanic]!,
      date: changed,
    );
    final before = _shift(changed, -1);
    var id = await fx.start(day: before);
    var view = await fx.view(id);
    final slot = typedSlot(sheetOf(view, r11, w1), c1, 1);
    expect(slot.position, RunCellAtPosition(1, cellId: fx.cells.first));
    expect(slot.target!.subject, AboutCell(fx.cells.first));
    await fx.runs.saveNumber(
      id,
      slot.target!,
      number: _mv,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    final stored = (await fx.store.valuesOf(id)).single;
    expect(stored.subject, db.CellSubject(fx.cells.first));
    expect(stored.cellAtWriting!.position, 1);
    // The change of date to after the change would move the value.
    expect(
      await fx.runs.saveDateTime(id, runDay, runTime),
      RefusedCellsAtDate([RunCellAtPosition(1, cellId: fresh)]),
    );
    expect((await fx.store.run(id))!.date, before);
    await fx.runs.cancel(id);
    id = await fx.start();
    view = await fx.view(id);
    expect(
      typedSlot(sheetOf(view, r11, w1), c1, 1).position,
      RunCellAtPosition(1, cellId: fresh),
    );
    expect(
      (valueOf(view, r10, v5).slots.first.entry as RunEntryCellAge)
          .installationDate,
      changed,
    );
  });

  test('PLAT-31 "$plat31" (the repository part) and decision D61 (c): a '
      'depth typed in feet is stored in metres with the exact conversion '
      'and shown back in feet, and in metres under Metric; PLAT-30 '
      '"$plat30": a pressure stays in bar under Imperial; while the setting '
      'is not chosen, a depth takes no unit and is kept as typed', () async {
    expectQuoted(plat31);
    expectQuoted(plat30);
    final fx = await RunsFixture.open();
    final id = await fx.start();
    var view = await fx.view(id);
    expect(valueOf(view, r4, v1).spec.unit, unitsSettingNotChosen);
    expect(valueOf(view, r24, v17).spec.unit, unitsSettingNotChosen);
    // INVENTED depths.
    await fx.runs.saveNumber(
      id,
      valueOf(view, r4, v1).slots.single.target!,
      number: ExactDecimal.parse('30'),
      typedText: null,
      typedIn: unitsSettingNotChosen,
    );
    view = await fx.view(id);
    expect(
      valueOf(view, r4, v1).slots.single.entry,
      const RunEntryTyping('30'),
      reason: 'no number stored in a unit nobody chose',
    );

    await fx.store.setMeasurementSystem(db.MeasurementSystem.imperial);
    view = await fx.view(id);
    const feet = RunUnitBySetting(UnitBySetting.depth, RunSystem.imperial);
    expect(valueOf(view, r4, v1).spec.unit, feet);
    expect(
      valueOf(view, r40, v18).spec.unit,
      const RunUnitOfFile(FormatUnit.bar),
    );
    final hundred = ExactDecimal.parse('100');
    await fx.runs.saveNumber(
      id,
      valueOf(view, r4, v1).slots.single.target!,
      number: hundred,
      typedText: null,
      typedIn: feet,
    );
    final stored = (await fx.store.valuesOf(id))
        .singleWhere((v) => v.valueKey == v1);
    expect(stored.number, hundred * _foot, reason: 'stored in metres');
    view = await fx.view(id);
    expect(valueOf(view, r4, v1).slots.single.entry, RunEntryNumber(hundred));
    await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
    view = await fx.view(id);
    expect(
      valueOf(view, r4, v1).spec.unit,
      const RunUnitBySetting(UnitBySetting.depth, RunSystem.metric),
    );
    expect(
      valueOf(view, r4, v1).slots.single.entry,
      RunEntryNumber(hundred * _foot),
    );
    // A depth typed in metres reads in feet, rounded at two decimals.
    await fx.runs.saveNumber(
      id,
      valueOf(view, r4, v1).slots.single.target!,
      number: ExactDecimal.parse('10'),
      typedText: null,
      typedIn: const RunUnitBySetting(UnitBySetting.depth, RunSystem.metric),
    );
    await fx.store.setMeasurementSystem(db.MeasurementSystem.imperial);
    final shown =
        valueOf(await fx.view(id), r4, v1).slots.single.entry as RunEntryNumber;
    expect(shown.number.scale, 2);
    expect(
      (shown.number * _foot - ExactDecimal.parse('10')).abs() <=
          ExactDecimal.parse('0.005') * _foot,
      isTrue,
      reason: '${shown.number}',
    );
  });

  test('PLAT-30 "$plat30" (the repository part; review of the gate of M4, '
      'review-a.md, finding 2): under the Imperial setting, EVERY value whose '
      'unit is a pressure in every shipped checklist file is typed in bar, '
      'stored in bar as typed and shown back in bar', () async {
    expectQuoted(plat30);
    // The pressures of the shipped checklist files, read from the files
    // themselves: every value whose unit is bar, the one pressure unit of
    // the file format (FormatUnit: mV, V, bar, %, s, min, h, months,
    // years).
    final pressures = <String>{};
    void walk(Object? node) {
      switch (node) {
        case {'id': final String id, 'unit': final Object unit}
            when unit == FormatUnit.bar.wire:
          pressures.add(id);
          for (final child in node.values) {
            walk(child);
          }
        case Map<String, Object?>():
          for (final child in node.values) {
            walk(child);
          }
        case List<Object?>():
          for (final child in node) {
            walk(child);
          }
      }
    }

    var models = 0;
    for (final file in shippedFiles()) {
      final json = jsonDecode(utf8.decode(file.bytes));
      if (json case {'kind': 'model'}) {
        models++;
        walk(json);
      }
    }
    expect(models, greaterThan(0));
    expect(pressures, isNotEmpty);

    final fx = await RunsFixture.open();
    await fx.store.setMeasurementSystem(db.MeasurementSystem.imperial);
    final id = await fx.start();
    var view = await fx.view(id);
    final found = <String, RunValueView>{
      for (final row in view.rows)
        for (final value in row.values)
          if (pressures.contains(value.valueKey)) value.valueKey: value,
    };
    // Every pressure of the shipped files is in the run the fixture starts
    // (the shipped files hold one model; a new one needs its own run here).
    expect(found.keys.toSet(), pressures);
    const bar = RunUnitOfFile(FormatUnit.bar);
    // TEST FIXTURE, INVENTED: a pressure typed in each, each different.
    final typed = <String, ExactDecimal>{};
    for (final (i, key) in found.keys.indexed) {
      final value = found[key]!;
      expect(value.spec.unit, bar, reason: '$key typed in bar');
      typed[key] = ExactDecimal.parse('${180 + i}.5');
      expect(
        await fx.runs.saveNumber(
          id,
          value.slots.single.target!,
          number: typed[key]!,
          typedText: null,
          typedIn: bar,
        ),
        const Saved(),
        reason: key,
      );
    }
    final stored = await fx.store.valuesOf(id);
    view = await fx.view(id);
    for (final key in found.keys) {
      expect(
        stored.singleWhere((v) => v.valueKey == key).number,
        typed[key],
        reason: '$key stored in bar, as typed',
      );
      final shown = [
        for (final row in view.rows)
          for (final value in row.values)
            if (value.valueKey == key) value,
      ].single;
      expect(shown.spec.unit, bar, reason: '$key shown in bar');
      expect(
        shown.slots.single.entry,
        RunEntryNumber(typed[key]!),
        reason: key,
      );
    }
  });

  test('FIELD-45 "$field45" (the repository part): the three timed rows of '
      'the shipped list run through the timer model, their times held are '
      'saved and carried by the view, and judgeRun judges them on the '
      'snapshot; a time held below the duration is a warning on the timer; '
      'a negative time held is refused', () async {
    expectQuoted(field45);
    final fx = await RunsFixture.open();
    final id = await fx.start();
    var view = await fx.view(id);
    // INVENTED instant of the starts.
    final t0 = DateTime.utc(2026, 12, 6, 7, 50);
    for (final key in [r35, r37, r46]) {
      final timed = rowOf(view, key).timed!;
      final started = startTimer(timed.timer as TimedRow, timed.record, t0)!;
      expect(
        await fx.runs.saveTimer(
          id,
          key,
          startedAt: started.startedAt!,
          held: null,
        ),
        const Saved(),
      );
    }
    view = await fx.view(id);
    // R35 to its end, settled at the duration; R37 stopped half way; R46
    // left running.
    final r35timed = rowOf(view, r35).timed!;
    final r35timer = r35timed.timer as TimedRow;
    final settled = settleTimer(
      r35timer,
      r35timed.record,
      t0.add(r35timer.length * 2),
    )!;
    expect(settled.held, r35timer.length);
    final r37timed = rowOf(view, r37).timed!;
    final r37timer = r37timed.timer as TimedRow;
    final stopped = stopTimer(
      r37timer,
      r37timed.record,
      t0.add(r37timer.length ~/ 2),
    )!;
    expect(stopped.held, lessThan(r37timer.length));
    for (final (key, record) in [(r35, settled), (r37, stopped)]) {
      await fx.runs.saveTimer(
        id,
        key,
        startedAt: record.startedAt!,
        held: record.held,
      );
    }
    view = await fx.view(id);
    expect(rowOf(view, r35).timed!.record, settled);
    expect(rowOf(view, r37).timed!.record, stopped);
    expect(rowOf(view, r46).timed!.record.held, isNull);
    final snapshot = (await fx.store.runSnapshot(id))!;
    final frozen = decodeFrozenRun(snapshot.run);
    final judged = judgeRun(judgementInputOf(snapshot.atClosing, frozen));
    final onTimers = [
      for (final w in judged.warnings)
        if (w.cause == WarningCause.timedTestStopped) w,
    ];
    expect(onTimers.map((w) => w.place.stepKey), [r37]);
    expect([
      for (final j in rowOf(view, r37).timed!.judgements)
        if (j case RunWarningAt(:final warning)) warning,
    ], onTimers);
    expect(rowOf(view, r35).timed!.judgements, isEmpty);
    expect(
      () => fx.runs.saveTimer(
        id,
        r37,
        startedAt: t0,
        held: const Duration(milliseconds: -1),
      ),
      throwsArgumentError,
    );
  });

  test('a run the rules cannot judge reads as unreadable, never as a view '
      'without its judgement; its completion is not recorded, its abort is '
      'kept with the warning that it was not judged', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    fx.judge = (_) => throw StateError('INVENTED failure of the rules');
    final read = await fx.runs.run(id);
    expect(read, isA<RunUnreadable>());
    expect((read as RunUnreadable).head.state, RunState.inProgress);
    // What stops a completion is said first (the closing checks it before
    // it judges): never a completion recorded.
    expect(await fx.runs.complete(id), isA<CompletionRefused>());
    expect((await fx.store.run(id))!.status, db.RunStatus.inProgress);
    expect(await fx.runs.abort(id), const RunAborted(reasonKept: true));
    expect(
      (await fx.store.warningsOf(id)).single.cause,
      WarningCause.notJudgedAtClosing.wire,
    );
  });

  test('the worksheet of a view is the worksheet table of the rules, never '
      'a second computation: a column the diver types holds its slot, a '
      'computed column what the table shows, nothing while a reading is '
      'missing or half typed, the reason of the table when it is not done '
      '(the second column shown: answer F19)', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    var view = await fx.view(id);
    // INVENTED readings: C1 and C3 at position 1, C1 half typed at 2.
    final sheet = sheetOf(view, r11, w1);
    await fx.runs.saveNumber(
      id,
      typedSlot(sheet, c1, 1).target!,
      number: _mv,
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    await fx.runs.saveNumber(
      id,
      typedSlot(sheet, c1, 2).target!,
      number: null,
      typedText: '9,',
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    await fx.runs.saveNumber(
      id,
      typedSlot(sheetOf(view, r42, w1), c3, 1).target!,
      number: ExactDecimal.parse('45.2'),
      typedText: null,
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    );
    view = await fx.view(id);
    final snapshot = (await fx.store.runSnapshot(id))!;
    final frozen = decodeFrozenRun(snapshot.run);
    final table = worksheetTable(
      judgementInputOf(snapshot.atClosing, frozen),
      w1,
      positions: [for (var p = 1; p <= fx.cells.length; p++) p],
      cells: [
        for (final c in snapshot.cellsAtRunDate)
          RunCell(cellId: c.id, position: c.position),
      ],
    );
    for (final key in [r11, r42]) {
      final shown = sheetOf(view, key, w1);
      for (final line in table.rows) {
        for (final column in table.columns) {
          final cell = cellOf(shown, column.id, line.position);
          final entry = line.entries[column.id]!;
          final reason = '$key ${column.id} ${line.position}';
          switch (entry) {
            case EntryTyped(:final number):
              expect(
                (cell as RunWorksheetTyped).slot.entry,
                RunEntryNumber(number),
                reason: reason,
              );
            case EntryComputed(:final shown):
              expect(
                cell,
                RunWorksheetComputed(ShownNumber(shown)),
                reason: reason,
              );
            case EntryNotShown(:final why):
              expect(
                cell,
                RunWorksheetComputed(ComputationNotDone(why)),
                reason: reason,
              );
            case EntryEmpty():
              if (cell case RunWorksheetTyped(:final slot)) {
                expect(slot.entry, isNot(isA<RunEntryNumber>()));
              } else {
                expect(
                  cell,
                  RunWorksheetComputed(const ComputationMissing()),
                  reason: reason,
                );
              }
            case EntryPrinted(:final content):
              expect(cell, RunWorksheetPrinted(content), reason: reason);
          }
        }
      }
    }
    final atR42 = sheetOf(view, r42, w1);
    expect(cellOf(atR42, c2, 1), isA<RunWorksheetComputed>());
    // The second column is shown once its reading is typed: how, Arnaud's
    // answer F19 (docs/step-7/questions-for-arnaud.md, line 372), "same =>
    // 2 decimals cut", is proven by test/rules/shipped_levels_test.dart
    // (LIN-03) and test/ui/run/parts/worksheet_part_test.dart.
    expect(
      (cellOf(atR42, c2, 1) as RunWorksheetComputed).computation,
      isA<ShownNumber>(),
      reason: 'the second column, once its reading is typed',
    );
    expect(
      cellOf(atR42, c2, 2),
      RunWorksheetComputed(const ComputationMissing()),
      reason: 'a reading half typed counts as missing',
    );
    expect(
      (cellOf(atR42, c4, 1) as RunWorksheetComputed).computation,
      isA<ShownNumber>(),
    );
    expect(typedSlot(atR42, c1, 2).entry, const RunEntryTyping('9,'));
  });

  test('a save of a run cancelled meanwhile is gone, of a closed run is '
      'refused as closed; a text the database cannot store is refused with '
      'nothing written', () async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    // INVENTED: half of a character.
    expect(
      await fx.runs.saveRunText(id, RunText.notes, 'x\uD800'),
      const SaveRefusedNotStorable(),
    );
    expect((await fx.store.run(id))!.notes, isNull);
    await fx.runs.abort(id);
    expect(
      await fx.runs.saveStepState(id, r8, AnswerState.passed),
      const RunAlreadyClosed(RunState.aborted),
    );
    final other = await fx.start();
    await fx.runs.cancel(other);
    expect(
      await fx.runs.saveStepState(other, r8, AnswerState.passed),
      const RunGone(),
    );
    expect(await fx.runs.run(other), const RunGone());
  });
}
