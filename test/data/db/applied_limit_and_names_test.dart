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

// A recorded warning keeps the limit that was applied, a bound or a centre
// and a tolerance (the plan, "Data model": "Recorded warning: ... the limit
// applied"; review of part b of the second wave, database, S5); and no text
// that is a name or a unit is empty (review of part b, database, R1).
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import '../immutability_test.dart' show rawOpen;
import 'support.dart';

Matcher _refusedBy(ConstraintKind kind) => throwsA(
  isA<ConstraintViolationException>().having((e) => e.kind, 'kind', kind),
);

/// An invented tolerance as the limit applied.
AppliedLimit _tolerance({
  ExactDecimal? centre,
  LimitSide? side,
  bool? numberRaisesLevel,
}) => AppliedLimit(
  limitKey: 'invented-tolerance',
  value: centre ?? ExactDecimal.parse('10.00'),
  unit: 'mV',
  side: side,
  numberRaisesLevel: numberRaisesLevel,
  distance: ExactDecimal.parse('0.50'),
  distanceRaisesLevel: true,
  source: 'printed',
);

void main() {
  test('CHK-37 a warning whose limit is a centre and a tolerance keeps the '
      'distance, its scale and whether a value exactly at the distance raises '
      'the level; the closed run matches its hash, which reads them '
      '"An aborted checklist is kept in the history and is immutable like a '
      'completed one."', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    final run = await startInventedRun(db, s);
    final limit = _tolerance();
    final id = await db.recordWarning(
      NewWarning(
        runId: run,
        level: WarningLevel.warning,
        cause: 'invented-cause',
        limit: limit,
      ),
    );
    final row = (await db.warningsOf(run)).single;
    expect(row.id, id);
    expect(row.limit, limit);
    expect(row.limit.distance!.scale, 2);
    expect(row.limit.distanceRaisesLevel, isTrue);
    expect(row.limit.side, isNull);
    // 0.50 and 0.5 are kept apart, as every number.
    expect(
      row.limit,
      isNot(
        AppliedLimit(
          limitKey: limit.limitKey,
          value: limit.value,
          unit: limit.unit,
          distance: ExactDecimal.parse('0.5'),
          distanceRaisesLevel: true,
          source: limit.source,
        ),
      ),
    );
    await db.abortRun(run, reason: null);
    expect(await db.verifyRunHash(run), isNull);
    // The database refuses a change of the tolerance of a warning of the
    // aborted run, on any connection: the distance, its scale, and whether
    // a value exactly at the distance raises the level.
    final tool = rawOpen(dir);
    for (final change in [
      'limit_distance_unscaled = 75',
      'limit_distance_scale = 1',
      'limit_distance_raises_level = 0',
    ]) {
      expect(
        () =>
            tool.execute('UPDATE recorded_warnings SET $change WHERE id = $id'),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.extendedResultCode,
            'code',
            raw.SqlExtendedError.SQLITE_CONSTRAINT_TRIGGER,
          ),
        ),
        reason: change,
      );
    }
    expect((await db.warningsOf(run)).single, row);
    expect(await db.verifyRunHash(run), isNull);
    // The distance is in the canonical form: changed behind the triggers,
    // the run no longer matches.
    tool
      ..execute('DROP TRIGGER recorded_warnings_closed_no_update')
      ..execute(
        'UPDATE recorded_warnings SET limit_distance_raises_level = 0 '
        'WHERE id = $id',
      );
    expect(await db.verifyRunHash(run), isNotNull);
    await db.close();
  });

  test('a bound and a tolerance are kept apart: a distance beside a side or '
      'beside whether the bound itself raises the level, a distance without '
      'its centre, and whether a distance raises the level without the '
      'distance are refused', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    final run = await startInventedRun(db, s);
    Future<int> record(AppliedLimit limit) => db.recordWarning(
      NewWarning(
        runId: run,
        level: WarningLevel.info,
        cause: 'invented-cause',
        limit: limit,
      ),
    );
    final before = await db.warningsOf(run);
    for (final limit in [
      _tolerance(side: LimitSide.low),
      _tolerance(numberRaisesLevel: false),
      AppliedLimit(distance: ExactDecimal.parse('0.5')),
      const AppliedLimit(distanceRaisesLevel: false),
    ]) {
      await expectLater(record(limit), _refusedBy(ConstraintKind.check));
    }
    expect(await db.warningsOf(run), before);
    // Raw: a distance without its scale.
    expect(
      () => rawOpen(dir).execute(
        'INSERT INTO recorded_warnings (run_id, level, cause, limit_unscaled, '
        'limit_scale, limit_distance_unscaled, limit_edited_by_user) VALUES '
        "($run, 'info', 'invented', 1000, 2, 5, 0)",
      ),
      throwsA(isA<raw.SqliteException>()),
    );
    // A bound alone, a tolerance alone, and a limit of which every part is
    // unknown, are kept.
    await record(
      AppliedLimit(
        side: LimitSide.high,
        value: ExactDecimal.parse('1.5'),
        numberRaisesLevel: true,
        unit: 'V',
      ),
    );
    await record(_tolerance());
    await record(const AppliedLimit());
    expect(await db.warningsOf(run), hasLength(3));
    await db.close();
  });

  test('no name and no unit is an empty text: the name of a model, of a '
      'unit, of the diver, of the buddy and of the place, the unit of a level '
      'and of the limit of a warning, the key and the source of that limit '
      '(free notes, a reason and the text of a value may be empty)', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    final check = _refusedBy(ConstraintKind.check);
    await expectLater(
      db.addModel(
        NewModel(
          modelKey: 'invented-empty',
          name: '',
          origin: Origin.created,
          cellCounts: {3},
        ),
      ),
      check,
    );
    await expectLater(
      db.addUnit(NewUnit(modelId: s.modelId, name: '', cellCount: 3)),
      check,
    );
    await expectLater(
      db.addCellType(
        typeKey: 'invented-empty-unit',
        technology: CellTechnology.galvanic,
        levels: [
          CellTypeLevel(
            levelKey: 'invented-empty-unit.LV1',
            scope: LevelScope.type,
            quantity: 'millivoltsInAir',
            limit: BoundLevel(
              level: WarningLevel.info,
              side: LimitSide.low,
              numberRaisesLevel: false,
              value: ExactDecimal.parse('1'),
              unit: '',
            ),
          ),
        ],
      ),
      check,
    );
    expect(await db.cellTypes(), hasLength(1));
    final run = await startInventedRun(db, s);
    // The schema refuses an empty name of the diver, buddy or place; the
    // layer stores one as nothing (the test below).
    for (final column in ['diver_name', 'buddy', 'location']) {
      expect(
        () =>
            rawOpen(dir)
                .execute("UPDATE runs SET $column = '' WHERE id = $run"),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.extendedResultCode,
            'code',
            raw.SqlExtendedError.SQLITE_CONSTRAINT_CHECK,
          ),
        ),
        reason: column,
      );
    }
    for (final limit in [
      const AppliedLimit(unit: ''),
      const AppliedLimit(limitKey: ''),
      const AppliedLimit(source: ''),
    ]) {
      await expectLater(
        db.recordWarning(
          NewWarning(
            runId: run,
            level: WarningLevel.info,
            cause: 'invented-cause',
            limit: limit,
          ),
        ),
        check,
      );
    }
    await db.saveRunText(run, RunTextField.notes, '');
    await db.saveValue(run, 'invented.R1', 'invented-value', text: '');
    await db.abortRun(run, reason: '');
    expect((await db.run(run))!.abortReason, '');
    expect(await db.models(), hasLength(1));
    expect(await db.units(), hasLength(1));
    expect(await db.warningsOf(run), isEmpty);
    // Raw, on any connection: the same CHECKs.
    final tool = rawOpen(dir);
    for (final statement in [
      "UPDATE models SET name = '' WHERE id = ${s.modelId}",
      "UPDATE units SET name = '' WHERE id = ${s.unitId}",
      "UPDATE cell_type_levels SET unit = ''",
    ]) {
      expect(
        () => tool.execute(statement),
        throwsA(isA<raw.SqliteException>()),
        reason: statement,
      );
    }
    await db.close();
  });

  test('an empty text given for the name of the diver, the location or the '
      'buddy is stored as nothing (NULL), so that a screen that clears the '
      'field is never refused (review of the correction round of part b, '
      'database R-a)', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    final run = await db.startRun(
      NewRun(
        unitId: s.unitId,
        definitionId: s.definitionId,
        date: CalendarDate(2026, 1, 2),
        origin: RunOrigin.app,
        diverName: '',
        cellTypesJson: inventedCellTypesJson,
        appTextsJson: inventedAppTextsJson,
      ),
    );
    expect((await db.run(run))!.diverName, isNull);
    final fields = {
      RunTextField.diverName: (RunRow r) => r.diverName,
      RunTextField.location: (RunRow r) => r.location,
      RunTextField.buddy: (RunRow r) => r.buddy,
    };
    for (final MapEntry(key: field, value: read) in fields.entries) {
      await db.saveRunText(run, field, 'Invented text');
      expect(read((await db.run(run))!), 'Invented text', reason: '$field');
      await db.saveRunText(run, field, '');
      expect(read((await db.run(run))!), isNull, reason: '$field');
    }
    // The notes keep an empty text as it is given.
    await db.saveRunText(run, RunTextField.notes, '');
    expect((await db.run(run))!.notes, '');
    await db.close();
  });
}
