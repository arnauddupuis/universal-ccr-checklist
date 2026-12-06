// The record of a closed run IS the output of the rules (docs/step-7/rules.md,
// 2.4 and 2.8): every recorded row is compared, field by field, with the
// warning that judgeRun gives for the same run, through a mapping written
// here, not the one of lib/data/repositories/run_closer.dart that wrote the
// rows. The run raises every cause and every form of limit, with a level
// edited by the user and a limit whose edge the sheet has not decided.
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
import '../db/support.dart' show openLocalDatabaseAt, testFolder;
import 'support.dart';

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
  test(
    'FIELD-04 $field04 Every recorded row of a closed run is the warning '
    'that judgeRun gives, field by field: every cause and every form of '
    'limit, an edited level, a cell past and a cell near its age limit, a '
    'cell without manufacture date, and a limit whose edge the sheet has '
    'not decided; read again from the reopened file, the hash matches',
    () async {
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
        CalendarDate installed,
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
      // no manufacture date; cell 4 is new.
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
      final c3 = await cell('CT21', 3, CalendarDate(2024, 6, 1), null);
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
            subject: about == null
                ? const db.NoSubject()
                : db.CellSubject(about),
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

      // What the rules give for the run, as the closing reads it.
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
    },
  );
}
