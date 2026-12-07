// The editor of the levels of the cell types (decision D40 (h) and (i)), on
// the invented files of test/data/format/fixtures.dart, seeded into a file
// of this machine. Every number is an invented TEST FIXTURE: none is a level
// of a real cell.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format;
import 'package:universal_ccr_checklist/data/format/format_values.dart'
    show Known;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart'
    show shippedRowsOf;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart' show databaseFile, openIn, testFolder;
import '../seeding/seeding_test.dart'
    show definitionsOfModel, levelOf, modelOf, seedFiles;
import '../seeding/support.dart';

/// A database seeded with the invented files, a unit of the model `trial`
/// and its list `trial.L1`.
class _Seeded {
  _Seeded(this.db, this.content, this.unit, this.definition, this.dir);
  final LocalDatabase db;
  ShippedContent content;
  final int unit;
  final int definition;
  final Directory dir;

  LevelEditor get editor => LevelEditor(database: db, content: content);

  Future<void> reseed(List<ShippedFile> files) async {
    final (seeded, _) = await seedFiles(db, files);
    content = seeded;
  }

  /// Starts a run through the one way the application starts one.
  Future<int> start() => RunStarter(database: db, content: content).start(
    unitId: unit,
    definitionId: definition,
    date: CalendarDate(2026, 1, 2),
    origin: RunOrigin.app,
  );

  /// The number of the level [key], a bound, that the run [runId] froze.
  Future<Object> frozenNumber(int runId, String key) async {
    final frozen = decodeFrozenRun((await db.run(runId))!);
    final level = frozen.cellTypes.levels.singleWhere((l) => l.id == key);
    return (level.limit as format.BoundLimit).number;
  }
}

Future<_Seeded> _seed() async {
  final dir = testFolder();
  final db = await openIn(dir);
  addTearDown(db.close);
  final (content, _) = await seedFiles(db, inventedFiles());
  final trial = await modelOf(db, 'trial');
  final unit = await db.addUnit(
    NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
  );
  final definition = (await definitionsOfModel(
    db,
    'trial',
  ))[('trial.L1', '2')]!;
  return _Seeded(db, content, unit, definition.id, dir);
}

void main() {
  test('only the number of a level is edited: its warning level, its side, '
      'its edge and its unit stay those of the shipped level, and the level '
      'is marked as edited (decision D40 (i))', () async {
    final s = await _seed();
    final before = await levelOf(s.db, 'cell-types.LV1');
    final shipped = before.limit as BoundLevel;
    await s.editor.editNumber(before.id!, ExactDecimal.parse('6.25'));
    final after = await levelOf(s.db, 'cell-types.LV1');
    final edited = after.limit as BoundLevel;
    expect(after.edited, isTrue);
    expect(edited.value, ExactDecimal.parse('6.25'));
    expect(edited.level, shipped.level);
    expect(edited.side, shipped.side);
    expect(edited.numberRaisesLevel, shipped.numberRaisesLevel);
    expect(edited.unit, shipped.unit);
  });

  test('a level whose warning level, side, edge or unit would change is '
      'refused by the layer, and so are a level that the sheet left '
      'undecided and the limit of a part (the linearity, question F14 (a)): '
      'nothing is written', () async {
    final s = await _seed();
    final lv1 = await levelOf(s.db, 'cell-types.LV1');
    final shipped = lv1.limit as BoundLevel;
    final before = await s.db.levels();
    BoundLevel like({
      WarningLevel? level,
      LimitSide? side,
      bool? raises,
      String? unit,
    }) => BoundLevel(
      level: level ?? shipped.level,
      side: side ?? shipped.side,
      numberRaisesLevel: raises ?? shipped.numberRaisesLevel,
      value: ExactDecimal.parse('6.25'),
      unit: unit ?? shipped.unit,
    );
    for (final limit in [
      like(level: WarningLevel.critical),
      like(
        side: shipped.side == LimitSide.low ? LimitSide.high : LimitSide.low,
      ),
      like(raises: !shipped.numberRaisesLevel),
      ToleranceLevel(
        level: shipped.level,
        centre: ExactDecimal.parse('6.25'),
        distance: ExactDecimal.parse('1'),
        distanceRaisesLevel: true,
        unit: shipped.unit,
      ),
    ]) {
      await expectLater(
        s.db.editLevel(lv1.id!, limit),
        throwsArgumentError,
        reason: '$limit',
      );
    }
    final lv3 = await levelOf(s.db, 'cell-types.LV3');
    final lv4 = await levelOf(s.db, 'cell-types.LV4');
    expect(lv4.limit, const UndecidedLevel());
    for (final id in [lv3.id!, lv4.id!]) {
      await expectLater(
        s.editor.editNumber(id, ExactDecimal.parse('6.25')),
        throwsArgumentError,
      );
      await expectLater(s.db.editLevel(id, like()), throwsArgumentError);
    }
    expect(await s.db.levels(), before);
    await expectLater(
      s.editor.editNumber(999, ExactDecimal.parse('1')),
      throwsStateError,
    );
  });

  test('an edit made while a checklist is in progress changes nothing of the '
      'frozen copy of that run: it keeps the levels it started with, and the '
      'edit applies from the next run (decision D40 (h))', () async {
    final s = await _seed();
    final lv1 = await levelOf(s.db, 'cell-types.LV1');
    final run = await s.start();
    final copy = (await s.db.run(run))!.cellTypesJson;
    final shippedNumber = await s.frozenNumber(run, 'cell-types.LV1');
    await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.25'));
    expect((await s.db.run(run))!.cellTypesJson, copy);
    expect(await s.frozenNumber(run, 'cell-types.LV1'), shippedNumber);
    await s.db.completeRun(run);
    expect((await s.db.run(run))!.cellTypesJson, copy);
    final next = await s.start();
    expect(
      await s.frozenNumber(next, 'cell-types.LV1'),
      Known(ExactDecimal.parse('6.25')),
    );
    // On any connection: the database itself keeps the copy of a run in
    // progress.
    final file = raw.sqlite3.open(databaseFile(s.dir).path);
    addTearDown(file.close);
    expect(
      () => file.execute(
        "UPDATE runs SET cell_types_json = '[]' WHERE id = ?",
        [next],
      ),
      throwsA(isA<raw.SqliteException>()),
    );
  });

  test('an edited level goes back to its shipped value, not edited: the '
      'seeding then treats it as never edited and writes the next shipped '
      'value over it', () async {
    final s = await _seed();
    final lv1 = await levelOf(s.db, 'cell-types.LV1');
    final shipped = lv1.limit;
    await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.25'));
    await s.editor.backToShipped(lv1.id!);
    final back = await levelOf(s.db, 'cell-types.LV1');
    expect(back.edited, isFalse);
    expect(back.limit, shipped);
    expect(back.id, lv1.id);
    await s.reseed(
      inventedFiles(
        cellTypes: mutate(cellTypesJson(), r'$.levels[0].limit.number', '7.75'),
      ),
    );
    expect(
      ((await levelOf(s.db, 'cell-types.LV1')).limit as BoundLevel).value,
      ExactDecimal.parse('7.75'),
    );
  });

  test('an edit left aside at the place a later version no longer ships '
      'goes back to the shipped level at its new place', () async {
    final s = await _seed();
    final lv1 = await levelOf(s.db, 'cell-types.LV1');
    await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.25'));
    await s.reseed(
      inventedFiles(
        cellTypes: mutate(
          cellTypesJson(),
          r'$.levels[0].cellType',
          'cell-types.CT2',
        ),
      ),
    );
    final aside = await levelOf(s.db, 'cell-types.LV1');
    expect(aside.edited, isTrue);
    final ct2 = (await s.db.cellTypes()).singleWhere(
      (t) => t.typeKey == 'cell-types.CT2',
    );
    expect(aside.cellTypeId, isNot(ct2.id));
    await s.editor.backToShipped(lv1.id!);
    final moved = await levelOf(s.db, 'cell-types.LV1');
    expect(moved.edited, isFalse);
    expect(moved.cellTypeId, ct2.id);
  });

  test('a level that the installed application no longer ships has no '
      'shipped value to go back to; resetLevel refuses the shipped value of '
      'another level', () async {
    final s = await _seed();
    final lv5 = await levelOf(s.db, 'cell-types.LV5');
    final lv1 = await levelOf(s.db, 'cell-types.LV1');
    final withoutLv5 = cellTypesJson();
    (withoutLv5['levels']! as List<Object?>).removeAt(4);
    await s.reseed(inventedFiles(cellTypes: withoutLv5));
    expect((await levelOf(s.db, 'cell-types.LV5')).retired, isTrue);
    await expectLater(
      s.editor.backToShipped(lv5.id!),
      throwsA(
        isA<RefusalException>().having(
          (e) => e.refusal,
          'refusal',
          Refusal.notShipped,
        ),
      ),
    );
    await expectLater(s.editor.backToShipped(999), throwsStateError);
    final shippedLv1 = shippedRowsOf(s.content).levels
        .singleWhere((l) => l.levelKey == 'cell-types.LV1');
    await expectLater(
      s.db.resetLevel(lv5.id!, shippedLv1),
      throwsArgumentError,
    );
    await expectLater(s.db.resetLevel(999, shippedLv1), throwsStateError);
    expect((await levelOf(s.db, 'cell-types.LV1')).id, lv1.id);
  });
}
