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

// The runs repository (task R of the trip build) at the closing and in the
// history, over the SHIPPED files, on a real database file: a completion
// refused with every reason and nothing written; a completion whose record
// is what the screen showed; two closings at once; an abort, never refused
// for its reason; a cancel; the light list of the runs of a unit; the
// record of a closed run, read from its own frozen copy and its own
// recorded warnings, its values placed by what was stored with them.
//
// No domain value is typed: every limit, level and duration comes from the
// shipped files, and every expected warning is what the rules give. TEST
// FIXTURES, INVENTED (named so where they are written): the readings, the
// texts, the days, the reasons of an abort.
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart'
    show completionInputOf, judgementInputOf, newWarningOf;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/rules/completion.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart' show judgeRun;

import '../db/support.dart' show databaseFile;
import 'runs_repository_support.dart';

const field30 =
    'a checklist cannot be completed while a mandatory value is missing.';
const field19 =
    'for the millivolts of the O2 sensors, in air and in oxygen, a tick is '
    'not enough, the value must be written.';
const field36 =
    'An optional step left unanswered when the checklist is completed is '
    'recorded as skipped.';
const field46 = 'A pre-breathe left unticked appears in the record as skipped';
const chk14 =
    'Once a checklist is marked completed it is immutable: it can be neither '
    'modified nor deleted';
const chk12 =
    'A checklist can also end with an "Aborted / Do not dive" outcome.';
const chk33 = 'The diver can abort at any moment.';
const chk35 = 'a reason can be given (optional)';
const chk37 =
    'An aborted checklist is kept in the history and is immutable like a '
    'completed one.';
const chk22 =
    'It can simply be cancelled, for example when it was started by mistake: '
    'a cancelled checklist is not recorded, and so it is not in the '
    'statistics.';
const chk36 = 'An aborted checklist is kept in the history';
const chk16 =
    'List past checklists: each element of the list is clickable and shows a '
    'read-only representation of the checklist.';

/// TEST FIXTURE, INVENTED: a reading in air.
final ExactDecimal _air = ExactDecimal.parse('10.5');

/// TEST FIXTURE, INVENTED: a reading in oxygen far below what the reading in
/// air gives, so that the rules have a linearity to judge.
final ExactDecimal _oxygen = ExactDecimal.parse('20');

/// TEST FIXTURE, INVENTED: a number typed in every other number field.
final ExactDecimal _number = ExactDecimal.parse('3');

/// The worksheet slots and value slots of [view] that stop a completion,
/// with the unit their field shows.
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

/// Passes every mandatory step of the run [id] and types every value that
/// stops its completion (INVENTED numbers and texts; the readings of C3 are
/// [oxygen]); the optional steps stay unanswered.
Future<RunView> _fill(RunsFixture fx, int id, {ExactDecimal? oxygen}) async {
  var view = await fx.view(id);
  for (final row in view.rows) {
    if (row.step?.tick == const Known(Tick.mandatory)) {
      expect(
        await fx.runs.saveStepState(id, row.key, AnswerState.passed),
        const Saved(),
      );
    }
  }
  view = await fx.view(id);
  for (final (target, unit, text) in _missing(view)) {
    final SaveOutcome outcome;
    if (text) {
      outcome = await fx.runs.saveText(id, target, 'Invented text');
    } else {
      final number = switch (target.valueKey) {
        c1 => _air,
        c3 => oxygen ?? _oxygen,
        _ => _number,
      };
      outcome = await fx.runs.saveNumber(
        id,
        target,
        number: number,
        typedText: null,
        typedIn: unit,
      );
    }
    expect(outcome, const Saved(), reason: '$target');
  }
  view = await fx.view(id);
  expect(view.blockers, isEmpty);
  return view;
}

/// The run [id] with the Metric setting chosen (the weight of R24 is
/// required, and takes a number only once the setting is chosen).
Future<RunsFixture> _metric() async {
  final fx = await RunsFixture.open();
  await fx.store.setMeasurementSystem(db.MeasurementSystem.metric);
  return fx;
}

/// [view] with the targets of its slots left out: what a record and the
/// screen of the run in progress both show.
List<Object?> _shown(RunView view) => [
  for (final row in view.rows) ...[
    row.key,
    row.step?.state,
    row.timed?.record,
    for (final value in row.values)
      for (final slot in value.slots) ...[
        slot.position,
        switch (slot.entry) {
          RunEntryCellAge(:final installationDate, :final age) => (
            installationDate,
            age,
          ),
          final other => other,
        },
      ],
    for (final sheet in row.worksheets)
      for (final line in sheet.lines)
        for (final cell in line.cells)
          switch (cell) {
            RunWorksheetTyped(:final slot) => (slot.position, slot.entry),
            final other => other,
          },
  ],
];

void main() {
  test('FIELD-30 "$field30" and FIELD-19 "$field19": a completion with a '
      'reading missing is refused with every reason and its place, the '
      'same as the view says, and writes nothing; the millivolts in air '
      '(C1, at R11) and in oxygen (C3, at R42) are each refused missing at '
      'every position once their step is ticked', () async {
    expectQuoted(field30);
    expectQuoted(field19);
    final fx = await _metric();
    final id = await fx.start();
    await fx.runs.saveStepState(id, r11, AnswerState.passed);
    await fx.runs.saveStepState(id, r42, AnswerState.passed);
    final view = await fx.view(id);
    final before = (await fx.store.run(id))!;
    final answers = await fx.store.answersOf(id);
    final outcome = await fx.runs.complete(id);
    expect(outcome, CompletionRefused(view.blockers));
    final blockers = (outcome as CompletionRefused).blockers;
    for (final (step, column) in [(r11, c1), (r42, c3)]) {
      for (var p = 1; p <= fx.cells.length; p++) {
        expect(
          blockers,
          contains(
            RunBlocker(
              kind: RunBlockerKind.valueMissing,
              stepKey: step,
              valueKey: column,
              position: p,
            ),
          ),
          reason: '$step $column $p',
        );
      }
    }
    expect((await fx.store.run(id))!, before, reason: 'nothing written');
    expect(await fx.store.answersOf(id), answers);
    expect(await fx.store.warningsOf(id), isEmpty);
  });

  test('THE JUDGEMENT OF THE SCREEN IS WHAT THE CLOSING RECORDS: the '
      'warnings of the view before the completion are the recorded rows, in '
      'the order of the rules, and the record shows them at the same places '
      'with the same entries; FIELD-36 "$field36" and FIELD-46 "$field46": '
      'the optional steps the view lists are those recorded as skipped; '
      'CHK-14 "$chk14": nothing is saved, closed again or cancelled after; '
      'the fingerprint matches', () async {
    for (final q in [field36, field46, chk14]) {
      expectQuoted(q);
    }
    final fx = await _metric();
    final id = await fx.start();
    final before = await _fill(fx, id);
    expect(before.hasCriticalWarning, isTrue, reason: 'invented readings');
    final snapshot = (await fx.store.runSnapshot(id))!;
    final frozen = decodeFrozenRun(snapshot.run);
    final judged = judgeRun(judgementInputOf(snapshot.atClosing, frozen));
    final check = checkCompletion(
      completionInputOf(snapshot.atClosing, frozen),
    );
    expect(before.skippedAtCompletion, check.skippedAtCompletion);
    expect(before.skippedAtCompletion, contains(r46));
    expect(warningsOf(before), judged.warnings.toSet());

    expect(await fx.runs.complete(id), const RunCompleted());
    final recorded = await fx.store.warningsOf(id);
    expect(
      [
        for (final w in recorded)
          db.NewWarning(
            runId: w.runId,
            level: w.level,
            cause: w.cause,
            answerId: w.answerId,
            answerValueId: w.answerValueId,
            limit: w.limit,
          ),
      ],
      [for (final w in judged.warnings) newWarningOf(id, w)],
    );
    final answers = await fx.store.answersOf(id);
    for (final key in before.skippedAtCompletion) {
      expect(
        answers.singleWhere((a) => a.stepKey == key).state,
        db.StepState.skipped,
        reason: key,
      );
    }

    final read = await fx.runs.record(id);
    expect(read, isA<RecordOpened>());
    final record = (read as RecordOpened).record;
    expect(record.hash, RunHashCheck.matches);
    expect(record.showsDraftNotice, isTrue, reason: 'the sheets are drafts');
    expect(record.view.head.state, RunState.completed);
    expect(record.view.blockers, isEmpty);
    expect(record.view.skippedAtCompletion, isEmpty);
    expect(judgementsOf(record.view), judgementsOf(before));
    expect(_shown(record.view)..removeWhere((x) => x is AnswerState), [
      for (final x in _shown(before))
        if (x is! AnswerState) x,
    ]);
    expect(rowOf(record.view, r46).step!.state, AnswerState.skipped);
    expect(await fx.runs.run(id), RunOpened(record.view));
    for (final row in record.view.rows) {
      for (final value in row.values) {
        for (final slot in value.slots) {
          expect(slot.target, isNull, reason: 'read-only');
          if (slot.entry case RunEntryCellAge(:final judged)) {
            expect(judged, isNull, reason: 'a record judges no age again');
          }
        }
      }
    }

    const closed = RunAlreadyClosed(RunState.completed);
    expect(await fx.runs.saveStepState(id, r8, AnswerState.failed), closed);
    expect(await fx.runs.saveRunText(id, RunText.notes, 'Invented'), closed);
    expect(await fx.runs.saveDateTime(id, runDay, null), closed);
    expect(await fx.runs.complete(id), closed);
    expect(await fx.runs.abort(id), closed);
    expect(await fx.runs.cancel(id), closed);
    expect((await fx.runs.record(id) as RecordOpened).record, record);
  });

  test('two completions at once: one completes, the other finds the run '
      'closed', () async {
    final fx = await _metric();
    final id = await fx.start();
    await _fill(fx, id);
    final outcomes = await Future.wait([
      fx.runs.complete(id),
      fx.runs.complete(id),
    ]);
    expect(
      outcomes,
      unorderedEquals([
        const RunCompleted(),
        const RunAlreadyClosed(RunState.completed),
      ]),
    );
  });

  test('a run that could be completed but that the rules cannot judge is not '
      'completed, and stays in progress with nothing written (abort or '
      'cancel is the only way out: his answer "b" to FU10 of '
      'docs/step-7/questions-for-arnaud.md, line 93)', () async {
    final fx = await _metric();
    final id = await fx.start();
    await _fill(fx, id);
    final before = (await fx.store.run(id))!;
    fx.judge = (_) => throw StateError('INVENTED failure of the rules');
    expect(await fx.runs.complete(id), const CompletionNotJudged());
    expect((await fx.store.run(id))!, before);
    expect(await fx.store.warningsOf(id), isEmpty);
  });

  test('CHK-12 "$chk12", CHK-33 "$chk33" and CHK-35 "$chk35": a run with '
      'everything missing is aborted with its reason, its unanswered steps '
      'stay unanswered and its warnings are recorded; a reason the database '
      'cannot store is left out and the run is aborted all the same; CHK-37 '
      '"$chk37"', () async {
    for (final q in [chk12, chk33, chk35, chk37]) {
      expectQuoted(q);
    }
    final fx = await _metric();
    var id = await fx.start();
    await fx.runs.saveStepState(id, r35, AnswerState.failed);
    final view = await fx.view(id);
    expect(view.blockers, isNotEmpty);
    // INVENTED reason.
    expect(
      await fx.runs.abort(id, reason: 'Invented reason'),
      const RunAborted(reasonKept: true),
    );
    final record = (await fx.runs.record(id) as RecordOpened).record;
    expect(record.view.head.state, RunState.aborted);
    expect(record.view.head.abortReason, 'Invented reason');
    expect(rowOf(record.view, r46).step!.state, AnswerState.notAnswered);
    expect(warningsOf(record.view), warningsOf(view));
    expect(
      await fx.runs.saveStepState(id, r8, AnswerState.passed),
      const RunAlreadyClosed(RunState.aborted),
    );

    id = await fx.start();
    // INVENTED: half of a character, which the database refuses.
    expect(
      await fx.runs.abort(id, reason: 'x\uD800'),
      const RunAborted(reasonKept: false),
    );
    final row = (await fx.store.run(id))!;
    expect(row.status, db.RunStatus.aborted);
    expect(row.abortReason, isNull);

    // An empty reason is no reason given.
    id = await fx.start();
    expect(
      await fx.runs.abort(id, reason: ''),
      const RunAborted(reasonKept: true),
    );
    expect((await fx.store.run(id))!.abortReason, isNull);
  });

  test(
    'CHK-22 and CHK-23 "$chk22": a cancelled run is deleted, gone from every read '
    'and from the history, and the unit is free for a new run',
    () async {
      expectQuoted(chk22);
      final fx = await _metric();
      final id = await fx.start();
      await fx.runs.saveStepState(id, r8, AnswerState.passed);
      expect(await fx.runs.cancel(id), const RunCancelled());
      expect(await fx.runs.run(id), const RunGone());
      expect(await fx.runs.record(id), const RunGone());
      expect(await fx.runs.inProgress(), isNull);
      expect(await fx.runs.summaries(fx.unitId), isEmpty);
      expect(await fx.runs.cancel(id), const RunGone());
      final again = await fx.start();
      expect((await fx.view(again)).rows.map((r) => r.step?.state).nonNulls, [
        for (final r in (await fx.view(again)).rows)
          if (r.step != null) AnswerState.notAnswered,
      ]);
    },
  );

  test('CHK-16 "$chk16" and CHK-36 "$chk36" (the repository part): '
      'the runs of a '
      'unit, newest first, completed, aborted and in progress, each with '
      'the count of its recorded warnings per level; the record of each '
      'closed run reads, the run in progress has none', () async {
    expectQuoted(chk16);
    expectQuoted(chk36);
    final fx = await _metric();
    // INVENTED days, the newest first: completed, then aborted, then the
    // one in progress.
    final completed = await fx.start(day: CalendarDate(2026, 12, 6));
    await _fill(fx, completed);
    await fx.runs.complete(completed);
    final aborted = await fx.start(day: CalendarDate(2026, 12, 5));
    await fx.runs.saveStepState(aborted, r35, AnswerState.failed);
    await fx.runs.abort(aborted);
    final running = await fx.start(day: CalendarDate(2026, 12, 4));
    final entries = (await fx.runs.summaries(fx.unitId))!;
    expect(
      [for (final e in entries) e.head.runId],
      [completed, aborted, running],
    );
    expect(
      [for (final e in entries) e.head.state],
      [RunState.completed, RunState.aborted, RunState.inProgress],
    );
    for (final e in entries) {
      final rows = await fx.store.warningsOf(e.head.runId);
      final counts = <WarningLevel, int>{};
      for (final w in rows) {
        final level = WarningLevel.values.singleWhere(
          (l) => l.wire == w.level.storageName,
        );
        counts[level] = (counts[level] ?? 0) + 1;
      }
      expect(e.recordedWarnings, counts, reason: '${e.head.runId}');
      final head = switch (await fx.runs.run(e.head.runId)) {
        RunOpened(:final view) => view.head,
        final other => fail('$other'),
      };
      expect(e.head, head);
    }
    expect(entries.first.recordedWarnings, isNotEmpty);
    expect(entries.last.recordedWarnings, isEmpty);
    expect(await fx.runs.record(running), RecordInProgress(entries.last.head));
    expect(await fx.runs.summaries(fx.unitId + 1000), isNull);
  });

  test('decision D63 (c): the record of a closed run places each value by '
      'the cell and the position stored with it, never by the cells of '
      'today, shows only the warnings its closing recorded, never a fresh '
      'judgement, and no fresh judgement of the age of a cell', () async {
    final fx = await _metric();
    final id = await fx.start();
    await _fill(fx, id);
    await fx.runs.complete(id);
    final before = (await fx.runs.record(id) as RecordOpened).record;
    final recorded = warningsOf(before.view);
    // After the closing: the cell of position 1 is changed on a day before
    // the run, and the installation date of the cell the run read is moved
    // long before (INVENTED days), so that the cells of the run day and a
    // judgement made today would differ.
    final changed = CalendarDate(2026, 11, 20);
    final fresh = await fx.store.changeCell(
      fx.unitId,
      1,
      cellTypeId: fx.typeIds[fx.galvanic]!,
      date: changed,
    );
    await fx.store.correctCell(
      fx.cells.first,
      cellTypeId: fx.typeIds[fx.galvanic]!,
      position: 1,
      manufactureDate: null,
      installationDate: CalendarDate(2020, 1, 15),
    );
    final today = [
      for (final c in await fx.store.cellsInstalledAt(fx.unitId, runDay))
        if (c.position == 1) c.id,
    ];
    expect(today, [fresh]);
    final snapshot = (await fx.store.runSnapshot(id))!;
    final again = judgeRun(
      judgementInputOf(snapshot.atClosing, decodeFrozenRun(snapshot.run)),
    );
    expect(
      again.warnings.toSet().difference(recorded),
      isNotEmpty,
      reason: 'a fresh judgement would show more',
    );

    final after = (await fx.runs.record(id) as RecordOpened).record;
    expect(warningsOf(after.view), recorded);
    final slot = typedSlot(sheetOf(after.view, r11, w1), c1, 1);
    expect(slot.position, RunCellAtPosition(1, cellId: fx.cells.first));
    expect(slot.entry, RunEntryNumber(_air));
    final age = valueOf(after.view, r10, v5).slots.first;
    expect(age.position, RunCellAtPosition(1, cellId: fx.cells.first));
    expect((age.entry as RunEntryCellAge).judged, isNull);
  });

  test('the fingerprint of a record changed behind the layer differs, and '
      'the record is still shown', () async {
    final fx = await _metric();
    final id = await fx.start();
    await _fill(fx, id);
    await fx.runs.complete(id);
    final tool = raw.sqlite3.open(databaseFile(fx.dir).path);
    addTearDown(tool.close);
    tool
      ..execute('DROP TRIGGER answer_values_closed_no_update')
      ..execute(
        'UPDATE answer_values SET number_unscaled = number_unscaled + 1 '
        'WHERE run_id = ? AND cell_id IS NOT NULL',
        [id],
      );
    final read = await fx.runs.record(id);
    expect((read as RecordOpened).record.hash, RunHashCheck.differs);
  });
}
