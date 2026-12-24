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

// The record of a closed run IS the output of the rules (docs/step-7/rules.md,
// 2.4 and 2.8): every recorded row is compared, field by field, with the
// warning that judgeRun gives for the same run, through a mapping written
// here, not the one of lib/data/repositories/run_closer.dart that wrote the
// rows. The run raises every cause and every form of limit, with a level
// edited by the user and a limit whose edge the sheet has not decided; and
// the causes of decision D39: a timed test stopped before its duration, a
// solid state sensor that reads zero in air, a cell without installation
// date.
//
// TEST FIXTURES, INVENTED: the files are the invented cell types file "F"
// and model file "trial" of docs/step-7/rules.md, section 3
// (test/rules/support/trial.dart), with the changes said below; every
// number, date and text typed here is made up. None is a limit, level or
// text of a real rebreather.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/completion_support.dart';
import '../db/support.dart' show openLocalDatabaseAt, testFolder;
import 'support.dart';
import '../db/support.dart' show shippedAsStored;

const field04 =
    'L87: "**Out of range or failed item:** warn and record. The application '
    'does not block"';

/// The words this test expects in the record, written here.
const _levels = {
  WarningLevel.info: 'info',
  WarningLevel.warning: 'warning',
  WarningLevel.critical: 'critical',
};
const _sides = {LimitSide.low: 'low', LimitSide.high: 'high'};

/// What one recorded row must hold for the warning [w] of the rules, as
/// (field, value) pairs.
Map<String, Object?> _expectedRow(JudgedWarning w) => {
  'level': _levels[w.level],
  'cause': w.cause.name,
  'answer': w.place.answerId,
  'value': w.place.valueId,
  'key': w.limit.key,
  'side': _sides[w.limit.side],
  'unscaled': w.limit.number?.unscaled,
  'scale': w.limit.number?.scale,
  'unit': w.limit.unit?.wire,
  'numberRaises': w.limit.numberRaises,
  'distanceUnscaled': w.limit.distance?.unscaled,
  'distanceScale': w.limit.distance?.scale,
  'distanceRaises': w.limit.distanceRaises,
  'source': w.limit.source?.name,
  'edited': w.limit.editedByUser,
};

/// The same fields, read from a recorded row.
Map<String, Object?> _recordedRow(db.WarningRow r) => {
  'level': r.level.storageName,
  'cause': r.cause,
  'answer': r.answerId,
  'value': r.answerValueId,
  'key': r.limit.limitKey,
  'side': r.limit.side?.storageName,
  'unscaled': r.limit.value?.unscaled,
  'scale': r.limit.value?.scale,
  'unit': r.limit.unit,
  'numberRaises': r.limit.numberRaisesLevel,
  'distanceUnscaled': r.limit.distance?.unscaled,
  'distanceScale': r.limit.distance?.scale,
  'distanceRaises': r.limit.distanceRaisesLevel,
  'source': r.limit.source,
  'edited': r.limit.editedByUser,
};

void main() {
  test('FIELD-04 $field04 Every recorded row of a closed run is the warning '
      'that judgeRun gives, field by field: every cause and every form of '
      'limit, an edited level, a cell past and a cell near its age limit, a '
      'cell without manufacture date and without installation date, a timed '
      'test stopped before its duration, a solid state sensor that reads zero '
      'in air, and a limit whose edge the sheet has not decided; read again '
      'from the reopened file, the hash matches', () async {
    trial.expectQuoted(field04);
    // The invented files, V3's limit with its edge left undecided.
    final files = trial.Trial()
      ..v3Limits = [
        BoundLimit(
          level: const Known(WarningLevel.warning),
          side: const Known(LimitSide.low),
          numberRaises: const Undecided('trial.Q61'),
          number: Known(trial.n('6.35')),
          unit: const Known(FormatUnit.volts),
          printed: '(>6.35V)',
          sources: trial.src(SourceKind.printed),
        ),
      ];
    final dir = testFolder();
    var now = DateTime.utc(2026, 3, 4, 5, 6, 7);
    DateTime clock() => now = now.add(const Duration(seconds: 1));
    var store = await openLocalDatabaseAt(dir, clock);
    addTearDown(() => store.close());
    final content = decodeShippedFiles(trialFiles(files));
    await seedShippedContent(store, content);
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 4),
    );
    final list = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1')
        .id;
    final types = {for (final t in await store.cellTypes()) t.typeKey: t.id};
    Future<int> cell(
      String type,
      int position,
      CalendarDate? installed,
      ManufactureDate? made,
    ) => store.addCell(
      db.NewCell(
        unitId: unit,
        cellTypeId: types['cell-types.$type']!,
        position: position,
        installationDate: installed,
        manufactureDate: made,
      ),
    );
    // Cell 1 is past its age from installation at the date of the run;
    // cell 2 is near its own, and past its age from manufacture; cell 3 has
    // neither a manufacture date nor an installation date; cell 4 is
    // new.
    final c1 = await cell(
      'CT21',
      1,
      CalendarDate(2023, 1, 1),
      ManufactureDate.day(CalendarDate(2022, 12, 5)),
    );
    final c2 = await cell(
      'CT22',
      2,
      CalendarDate(2021, 7, 1),
      ManufactureDate.day(CalendarDate(2021, 6, 10)),
    );
    final c3 = await cell('CT21', 3, null, null);
    final c4 = await cell(
      'CT21',
      4,
      CalendarDate(2024, 6, 1),
      ManufactureDate.day(CalendarDate(2024, 5, 10)),
    );
    // The info level of the reading in air, edited by the user with a
    // number typed with a trailing zero.
    final edited = (await store.levels()).singleWhere(
      (l) => l.levelKey == 'cell-types.LV23',
    );
    await store.editLevel(
      edited.id!,
      db.BoundLevel(
        level: db.WarningLevel.info,
        side: db.LimitSide.low,
        numberRaisesLevel: false,
        value: ExactDecimal.parse('41.30'),
        unit: 'mV',
      ),
      shipped: await shippedAsStored(store, edited.id!),
    );

    final run = await RunStarter(database: store, content: content).start(
      unitId: unit,
      definitionId: list,
      date: CalendarDate(2024, 6, 15),
      origin: db.RunOrigin.app,
    );
    Future<void> value(String row, String key, String number, {int? about}) =>
        store.saveValue(
          run,
          'trial.$row',
          'trial.$key',
          subject: about == null ? const db.NoSubject() : db.CellSubject(about),
          number: ExactDecimal.parse(number),
        );
    await value('R1', 'V1', '30.0', about: c1); // a critical level
    await value('R1', 'V1', '53.1', about: c2); // the printed high end
    await value('R1', 'V1', '45', about: c3); // nothing
    await value('R1', 'V1', '40', about: c4); // the edited level
    await store.saveValue(
      run,
      'trial.R3',
      'trial.V3',
      subject: const db.BatterySubject('trial.B1'),
      number: ExactDecimal.parse('6.0'), // the undecided edge
    );
    await value('R4', 'V4', '8.7'); // a tolerance
    await value('R5', 'V5', '9');
    await value('R6', 'V6', '8.5'); // a comparison
    await value('R8', 'C1', '20.66', about: c4);
    await value('R9', 'C3', '34.34', about: c4); // the linearity
    await value('R9', 'C5', '10', about: c1);
    await value('R9', 'C6', '12', about: c1); // a tolerance between answers
    await store.saveStepState(run, 'trial.R7', db.StepState.failed);
    await store.saveStepState(run, 'trial.R10', db.StepState.failed);
    // The positive check, passed, held below its duration.
    await store.saveStepState(run, 'trial.R11', db.StepState.passed);
    await store.saveStepTimer(
      run,
      'trial.R11',
      startedAt: DateTime.utc(2024, 6, 15, 8),
      held: const Duration(seconds: 30),
    );
    // A solid state sensor that reads zero in air.
    await value('R8', 'C1', '0', about: c2);

    // What the rules give for the run, as the closing reads it.
    // RunCloser refuses a run that the completion rules refuse (task L of
    // the trip build): what they still ask is answered, with invented
    // numbers; the record is still compared with what the rules give.
    await answerWhatCompletionAsks(
      store,
      run,
      numberOf: (step, key, position) =>
          trialNumbersInsideTheLimits[key] ?? fail(key),
    );
    final row = (await store.run(run))!;
    final atClosing = db.RunAtClosing(
      run: row,
      answers: await store.answersOf(run),
      values: await store.valuesOf(run),
      cells: await store.cellsOf(row.unitId),
    );
    final frozen = decodeFrozenRun(row);
    final judged = judgeRun(judgementInputOf(atClosing, frozen)).warnings;

    await RunCloser(database: store).complete(run);

    Future<void> compare() async {
      final recorded = await store.warningsOf(run);
      expect(
        [for (final r in recorded) _recordedRow(r)],
        [for (final w in judged) _expectedRow(w)],
      );
      expect(await store.verifyRunHash(run), isNull);
    }

    await compare();
    await store.close();
    store = await openLocalDatabaseAt(dir, clock);
    await compare();

    // Not a narrow fixture: every cause, every form.
    expect({
      for (final w in judged) w.cause,
    }, WarningCause.values.toSet()..remove(WarningCause.notJudgedAtClosing));
    expect({for (final w in judged) w.limit.form}, LimitForm.values.toSet());
    // The edge that the sheet has not decided is recorded empty, on a bound
    // whose side, number and level are decided.
    final undecided = judged.singleWhere(
      (w) => w.limit.key == 'trial.V3#limits[0]',
    );
    expect(undecided.limit.side, LimitSide.low);
    expect(undecided.limit.numberRaises, isNull);
    // The edited level: source user, and its number as the frozen copy of
    // the run writes it, the trailing zero typed in the edit not kept.
    final level = judged.singleWhere((w) => w.limit.key == 'cell-types.LV23');
    expect(level.limit.source, SourceKind.user);
    expect(level.limit.editedByUser, isTrue);
    final copy = frozen.cellTypes.levels.singleWhere(
      (l) => l.id == 'cell-types.LV23',
    );
    final copied = (copy.limit as BoundLimit).number.valueOrNull!;
    expect(level.limit.number!.scale, copied.scale);
    expect('${level.limit.number}', '$copied');
    expect('$copied', '41.3');
    // The causes of decision D39, each recorded once, of the form none,
    // keyed by its general rule (rules.md, 2.4.4).
    for (final (cause, key, about) in [
      (WarningCause.timedTestStopped, 'cell-types.GR11', null),
      (WarningCause.solidStateReadsZero, 'cell-types.GR13', c2),
      (WarningCause.cellInstallationDateMissing, 'cell-types.GR12', c3),
    ]) {
      final w = judged.singleWhere((w) => w.cause == cause);
      expect(w.limit.key, key);
      expect(w.limit.form, LimitForm.none);
      expect(w.place.cellId, about);
      expect(w.place.answerId, isNotNull);
      expect(w.place.valueId == null, about == null);
    }
  });

  test('FIELD-04 $field04 A limit that the sheet decided only in part is '
      'recorded as the rules give it (decision D37): an open level at the '
      'lowest level that every answer raises, an open side as an empty side '
      'beside its number, an age on its limit day with an open edge as the '
      'time before with an empty edge; read again from the reopened file, '
      'the record is the output of the rules and the hash matches', () async {
    trial.expectQuoted(field04);
    final files = trial.Trial()
      // V1's low end with its side left open, its number raising.
      ..v1Limits = [
        BoundLimit(
          level: const Known(WarningLevel.warning),
          side: const Undecided('trial.Q71'),
          numberRaises: const Known(true),
          number: Known(trial.n('30.55')),
          unit: const Known(FormatUnit.millivolts),
          printed: '(30.55 to 52.6 mV)',
          sources: trial.src(SourceKind.printed),
        ),
      ]
      // V3's limit with its level left open.
      ..v3Limits = [
        BoundLimit(
          level: const Undecided('trial.Q72'),
          side: const Known(LimitSide.low),
          numberRaises: const Known(false),
          number: Known(trial.n('6.35')),
          unit: const Known(FormatUnit.volts),
          printed: '(>6.35V)',
          sources: trial.src(SourceKind.printed),
        ),
      ]
      // LV21 with its edge left open.
      ..levelLimit(
        'LV21',
        BoundLimit(
          level: const Known(WarningLevel.critical),
          side: const Known(LimitSide.high),
          numberRaises: const Undecided('cell-types.Q73'),
          number: Known(trial.n('7')),
          unit: const Known(FormatUnit.months),
          sources: trial.src(SourceKind.requirements),
        ),
      );
    final dir = testFolder();
    var now = DateTime.utc(2026, 3, 4, 5, 6, 7);
    DateTime clock() => now = now.add(const Duration(seconds: 1));
    var store = await openLocalDatabaseAt(dir, clock);
    addTearDown(() => store.close());
    final content = decodeShippedFiles(trialFiles(files));
    await seedShippedContent(store, content);
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 2),
    );
    final list = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1')
        .id;
    final types = {for (final t in await store.cellTypes()) t.typeKey: t.id};
    // Cell 1 reaches its age from installation on the date of the run:
    // installed 7 months before it. Cell 2 is new.
    final c1 = await store.addCell(
      db.NewCell(
        unitId: unit,
        cellTypeId: types['cell-types.CT21']!,
        position: 1,
        installationDate: CalendarDate(2023, 11, 15),
        manufactureDate: ManufactureDate.day(CalendarDate(2023, 10, 5)),
      ),
    );
    final c2 = await store.addCell(
      db.NewCell(
        unitId: unit,
        cellTypeId: types['cell-types.CT22']!,
        position: 2,
        installationDate: CalendarDate(2024, 6, 1),
        manufactureDate: ManufactureDate.day(CalendarDate(2024, 5, 10)),
      ),
    );
    final run = await RunStarter(database: store, content: content).start(
      unitId: unit,
      definitionId: list,
      date: CalendarDate(2024, 6, 15),
      origin: db.RunOrigin.app,
    );
    Future<void> value(String row, String key, String number, int about) =>
        store.saveValue(
          run,
          'trial.$row',
          'trial.$key',
          subject: db.CellSubject(about),
          number: ExactDecimal.parse(number),
        );
    await value('R1', 'V1', '45', c1); // nothing; its cell is judged
    await value('R1', 'V1', '30.55', c2); // on the number: the open side
    await store.saveValue(
      run,
      'trial.R3',
      'trial.V3',
      subject: const db.BatterySubject('trial.B1'),
      number: ExactDecimal.parse('6.0'), // below: the open level
    );

    // RunCloser refuses a run that the completion rules refuse (task L of
    // the trip build): what they still ask is answered, with invented
    // numbers; the record is still compared with what the rules give.
    await answerWhatCompletionAsks(
      store,
      run,
      numberOf: (step, key, position) =>
          trialNumbersInsideTheLimits[key] ?? fail(key),
    );
    final row = (await store.run(run))!;
    final atClosing = db.RunAtClosing(
      run: row,
      answers: await store.answersOf(run),
      values: await store.valuesOf(run),
      cells: await store.cellsOf(row.unitId),
    );
    final frozen = decodeFrozenRun(row);
    final judgement = judgeRun(judgementInputOf(atClosing, frozen));
    final judged = judgement.warnings;

    await RunCloser(database: store).complete(run);

    Future<void> compare() async {
      final recorded = await store.warningsOf(run);
      expect(
        [for (final r in recorded) _recordedRow(r)],
        [for (final w in judged) _expectedRow(w)],
      );
      expect(await store.verifyRunHash(run), isNull);
    }

    await compare();
    await store.close();
    store = await openLocalDatabaseAt(dir, clock);
    await compare();

    // Each shape of D37 is in the record, as 2.4.4 of rules.md says.
    String key(JudgedWarning w) => w.limit.key;
    expect(
      [for (final w in judged) key(w)],
      ['cell-types.LV21', 'trial.V1#limits[0]', 'trial.V3#limits[0]'],
    );
    final recorded = {
      for (final r in await store.warningsOf(run)) r.limit.limitKey: r,
    };
    // The age on its limit day, its edge open: the time before, recorded
    // with an empty edge; "not judged" says that the limit may be reached.
    final age = recorded['cell-types.LV21']!;
    expect(age.cause, 'cellAgeNearing');
    expect(age.limit.side, db.LimitSide.high);
    expect(age.limit.numberRaisesLevel, isNull);
    // The open side: an empty side beside its number.
    final side = recorded['trial.V1#limits[0]']!;
    expect(side.level, db.WarningLevel.warning);
    expect(side.limit.side, isNull);
    expect(side.limit.value, ExactDecimal.parse('30.55'));
    expect(side.limit.numberRaisesLevel, isTrue);
    expect(side.limit.distance, isNull);
    // The open level: the lowest level, and the frozen copy shows it open.
    final level = recorded['trial.V3#limits[0]']!;
    expect(level.level, db.WarningLevel.info);
    expect(level.limit.side, db.LimitSide.low);
    final v3 = frozen.list.sections
        .expand((s) => s.rows)
        .singleWhere((r) => r.id == 'trial.R3')
        .values!
        .valueOrNull!
        .single;
    expect((v3.limits.single as BoundLimit).level, isA<Undecided<Object?>>());
    final lv21 = frozen.cellTypes.levels.singleWhere(
      (l) => l.id == 'cell-types.LV21',
    );
    expect((lv21.limit as BoundLimit).numberRaises, isA<Undecided<Object?>>());
    // What is left of the two rows recorded at the lowest level.
    expect(
      {
        for (final n in judgement.notJudged)
          if (n.wouldRaise) (n.what, n.question),
      },
      {
        ('cell-types.LV21', 'cell-types.Q73'),
        ('trial.V3#limits[0]', 'trial.Q72'),
      },
    );
  });
}
