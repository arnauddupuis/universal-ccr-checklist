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
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart'
    show decodeCellTypesFileText;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart'
    show shippedRowsOf;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart'
    show databaseFile, openIn, shippedAsStored, testFolder;
import '../seeding/seeding_test.dart'
    show definitionsOfModel, levelOf, modelOf, seedFiles;
import '../seeding/support.dart';

/// Throws a [RefusalException] for [refusal].
Matcher _refused(Refusal refusal) => throwsA(
  isA<RefusalException>().having((e) => e.refusal, 'refusal', refusal),
);

/// The invented cell types file with the limit of its level [index] (LV1 is
/// 0, LV5 is 4) changed at [path] to [value]: a TEST FIXTURE.
Map<String, Object?> _changed(int index, String path, Object? value) =>
    mutate(cellTypesJson(), '\$.levels[$index].limit.$path', value);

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
        s.db.editLevel(
          lv1.id!,
          limit,
          shipped: await shippedAsStored(s.db, lv1.id!),
        ),
        throwsArgumentError,
        reason: '$limit',
      );
    }
    // The limit of a part: not edited as a level.
    final lv3 = await levelOf(s.db, 'cell-types.LV3');
    await expectLater(
      s.editor.editNumber(lv3.id!, ExactDecimal.parse('6.25')),
      throwsArgumentError,
    );
    await expectLater(
      s.db.editLevel(
        lv3.id!,
        like(),
        shipped: await shippedAsStored(s.db, lv3.id!),
      ),
      throwsArgumentError,
    );
    // A level that the sheet left undecided: a refusal that a screen can
    // explain (decision D40 (i)).
    final lv4 = await levelOf(s.db, 'cell-types.LV4');
    expect(lv4.limit, const UndecidedLevel());
    await expectLater(
      s.editor.editNumber(lv4.id!, ExactDecimal.parse('6.25')),
      _refused(Refusal.levelNotDecided),
    );
    await expectLater(
      s.db.editLevel(
        lv4.id!,
        like(),
        shipped: await shippedAsStored(s.db, lv4.id!),
      ),
      _refused(Refusal.levelNotDecided),
    );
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

  group('an edit is compared with the SHIPPED level (decision D41 (d))', () {
    /// The level [key] as a run started now would freeze it: the copy that
    /// `RunStarter` builds, read back.
    Future<format.CellLevel> frozenNow(_Seeded s, String key) async {
      final copies = frozenCopiesOf(
        s.content,
        await s.db.currentLevels(),
        await s.db.cellTypes(),
      );
      return decodeCellTypesFileText(copies.cellTypesJson).file!.levels
          .singleWhere((l) => l.id == key);
    }

    bool isTheUsers(format.CellLevel level) =>
        level.limit.sources.length == 1 &&
        level.limit.sources.single.kind == format.SourceKind.user;

    test('a sheet that changes the level word, the side or the edge of an '
        'edited level, or leaves it undecided: the edit is set aside, kept in '
        'its row, and a new run freezes the shipped level; the editor shows '
        'the shipped value, the diver\'s number and that the edit is set '
        'aside; the sheet back as it was: the edit applies again; a run in '
        'progress keeps its own copy through every seeding', () async {
      final s = await _seed();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.25'));
      var view = await s.editor.level(lv1.id!);
      expect(view.edit, LevelEdit.applies);
      expect(view.diversNumber, ExactDecimal.parse('6.25'));
      expect(
        (view.shipped!.limit as BoundLevel).value,
        ExactDecimal.parse('7.5'),
      );
      expect(view.editable, isTrue);
      final run = await s.start();
      final copy = (await s.db.run(run))!.cellTypesJson;
      final edited = (await levelOf(s.db, 'cell-types.LV1')).limit;

      for (final (what, cellTypes) in [
        ('the level word', _changed(0, 'level', 'warning')),
        ('the side', _changed(0, 'side', 'high')),
        ('the edge', _changed(0, 'numberRaises', true)),
        (
          'left undecided',
          mutate(cellTypesJson(), r'$.levels[0].limit', und('cell-types.Q2')),
        ),
      ]) {
        await s.reseed(inventedFiles(cellTypes: cellTypes));
        final stored = await levelOf(s.db, 'cell-types.LV1');
        expect(stored.edited, isTrue, reason: what);
        expect(stored.limit, edited, reason: what);
        view = await s.editor.level(lv1.id!);
        expect(view.edit, LevelEdit.setAside, reason: what);
        expect(view.diversNumber, ExactDecimal.parse('6.25'), reason: what);
        expect(view.shipped, await s.editor.shippedOf(lv1.id!), reason: what);
        final frozen = await frozenNow(s, 'cell-types.LV1');
        expect(isTheUsers(frozen), isFalse, reason: what);
        final shippedNow = s.content.cellTypes.levels.singleWhere(
          (l) => l.id == 'cell-types.LV1',
        );
        expect(frozen.limit, shippedNow.limit, reason: what);
        expect((await s.db.run(run))!.cellTypesJson, copy, reason: what);
      }
      expect(
        (await s.editor.level(lv1.id!)).shipped!.limit,
        const UndecidedLevel(),
      );
      expect((await s.editor.level(lv1.id!)).editable, isFalse);

      // The sheet back as it was when the diver edited the number: the edit
      // was made for exactly that level, and applies again.
      await s.reseed(inventedFiles());
      expect((await s.editor.level(lv1.id!)).edit, LevelEdit.applies);
      final again = await frozenNow(s, 'cell-types.LV1');
      expect(isTheUsers(again), isTrue);
      expect(
        (again.limit as format.BoundLimit).number,
        Known(ExactDecimal.parse('6.25')),
      );

      // The run in progress kept the copy it started with, with the edit.
      await s.db.completeRun(run);
      expect((await s.db.run(run))!.cellTypesJson, copy);
      expect(
        await s.frozenNumber(run, 'cell-types.LV1'),
        Known(ExactDecimal.parse('6.25')),
      );
    });

    test('a sheet that changes the unit of an edited level (years to months, '
        'of the same quantity): the edit is set aside; a new edit takes the '
        'unit of the shipped level and applies', () async {
      final s = await _seed();
      final lv5 = await levelOf(s.db, 'cell-types.LV5');
      await s.editor.editNumber(lv5.id!, ExactDecimal.parse('4'));
      expect((await s.editor.level(lv5.id!)).edit, LevelEdit.applies);
      await s.reseed(inventedFiles(cellTypes: _changed(4, 'unit', 'months')));
      expect((await s.editor.level(lv5.id!)).edit, LevelEdit.setAside);
      final frozen = await frozenNow(s, 'cell-types.LV5');
      expect(isTheUsers(frozen), isFalse);
      expect(
        (frozen.limit as format.BoundLimit).unit,
        const Known(format.FormatUnit.months),
      );
      await s.editor.editNumber(lv5.id!, ExactDecimal.parse('40'));
      final stored = (await levelOf(s.db, 'cell-types.LV5')).limit;
      expect((stored as BoundLevel).unit, 'months');
      expect((await s.editor.level(lv5.id!)).edit, LevelEdit.applies);
      expect(isTheUsers(await frozenNow(s, 'cell-types.LV5')), isTrue);
    });

    test('a new edit takes the level word, the side and the edge of the '
        'shipped level, not those of an edit set aside, and the layer refuses '
        'the old ones (review of what comes next, P9); a new edit of a level '
        'whose shipped limit became undecided is refused, and the edit set '
        'aside stays as it was (P10)', () async {
      final s = await _seed();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.25'));
      final setAside = (await levelOf(s.db, 'cell-types.LV1')).limit;
      await s.reseed(
        inventedFiles(
          cellTypes: mutate(
            _changed(0, 'level', 'warning'),
            r'$.levels[0].limit.side',
            'high',
          ),
        ),
      );
      final shipped = (await s.editor.shippedOf(lv1.id!))!;
      final shippedLimit = shipped.limit as BoundLevel;
      expect(shippedLimit.level, WarningLevel.warning);
      expect(shippedLimit.side, LimitSide.high);
      // The old level word and side, against the shipped level: refused.
      await expectLater(
        s.db.editLevel(lv1.id!, setAside, shipped: shipped),
        throwsArgumentError,
      );
      expect((await levelOf(s.db, 'cell-types.LV1')).limit, setAside);
      await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.5'));
      final now = (await levelOf(s.db, 'cell-types.LV1')).limit as BoundLevel;
      expect(now.level, WarningLevel.warning);
      expect(now.side, LimitSide.high);
      expect(now.value, ExactDecimal.parse('6.5'));
      expect((await s.editor.level(lv1.id!)).edit, LevelEdit.applies);

      await s.reseed(
        inventedFiles(
          cellTypes: mutate(
            cellTypesJson(),
            r'$.levels[0].limit',
            und('cell-types.Q2'),
          ),
        ),
      );
      final before = await s.db.levels();
      await expectLater(
        s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.75')),
        _refused(Refusal.levelNotDecided),
      );
      await expectLater(
        s.db.editLevel(
          lv1.id!,
          now,
          shipped: (await s.editor.shippedOf(lv1.id!))!,
        ),
        _refused(Refusal.levelNotDecided),
      );
      expect(await s.db.levels(), before);
      expect((await s.editor.level(lv1.id!)).edit, LevelEdit.setAside);
    });

    test('the editor lists the levels shipped now, each with its shipped '
        'value and what its edit does; a level no longer shipped has no '
        'shipped value and its edit is set aside', () async {
      final s = await _seed();
      final lv5 = await levelOf(s.db, 'cell-types.LV5');
      await s.editor.editNumber(lv5.id!, ExactDecimal.parse('4'));
      final views = await s.editor.levels();
      expect(
        [for (final v in views) v.stored.levelKey],
        [for (final l in await s.db.currentLevels()) l.levelKey],
      );
      for (final v in views) {
        expect(v.shipped, isNotNull, reason: v.stored.levelKey);
        expect(
          v.edit,
          v.stored.levelKey == 'cell-types.LV5'
              ? LevelEdit.applies
              : LevelEdit.notEdited,
          reason: v.stored.levelKey,
        );
      }
      // A level the diver never edited has no number of the diver: null,
      // not the shipped number (review of the corrections, edits and
      // overlap, S2, fault F12). LV1 is a decided bound.
      final lv1 = views.singleWhere(
        (v) => v.stored.levelKey == 'cell-types.LV1',
      );
      expect(lv1.stored.limit, isA<BoundLevel>());
      expect(lv1.edit, LevelEdit.notEdited);
      expect(lv1.diversNumber, isNull);
      expect(
        views
            .singleWhere((v) => v.stored.levelKey == 'cell-types.LV5')
            .diversNumber,
        ExactDecimal.parse('4'),
      );
      final withoutLv5 = cellTypesJson();
      (withoutLv5['levels']! as List<Object?>).removeAt(4);
      await s.reseed(inventedFiles(cellTypes: withoutLv5));
      final gone = await s.editor.level(lv5.id!);
      expect(gone.shipped, isNull);
      expect(gone.edit, LevelEdit.setAside);
      expect(gone.editable, isFalse);
      expect(await s.editor.shippedOf(lv5.id!), isNull);
      await expectLater(
        s.editor.editNumber(lv5.id!, ExactDecimal.parse('5')),
        _refused(Refusal.notShipped),
      );
      await expectLater(s.editor.level(999), throwsStateError);
    });

    test('a new edit of a level that the sheet moved to another cell type is '
        'written at the shipped place, and applies; the edit set aside at the '
        'old place is replaced (review of the corrections, edits and overlap, '
        'S2, fault F10)', () async {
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
      final ct2 = (await s.db.cellTypes()).singleWhere(
        (t) => t.typeKey == 'cell-types.CT2',
      );
      expect((await levelOf(s.db, 'cell-types.LV1')).cellTypeId, isNot(ct2.id));
      expect((await s.editor.level(lv1.id!)).edit, LevelEdit.setAside);
      await s.editor.editNumber(lv1.id!, ExactDecimal.parse('6.5'));
      final stored = await levelOf(s.db, 'cell-types.LV1');
      expect(stored.id, lv1.id);
      expect(stored.edited, isTrue);
      expect(stored.cellTypeId, ct2.id);
      expect((stored.limit as BoundLevel).value, ExactDecimal.parse('6.5'));
      final view = await s.editor.level(lv1.id!);
      expect(view.edit, LevelEdit.applies);
      expect(view.diversNumber, ExactDecimal.parse('6.5'));
      final frozen = await frozenNow(s, 'cell-types.LV1');
      expect(isTheUsers(frozen), isTrue);
      expect(
        (frozen.limit as format.BoundLimit).number,
        Known(ExactDecimal.parse('6.5')),
      );
    });

    test('a tolerance is the same but the numbers only with the same warning '
        'level, the same edge at the distance and the same unit: an edge '
        'that differs is not (review of the corrections, edits and overlap, '
        'S2, fault F5; no shipped level is a tolerance today)', () {
      // TEST FIXTURE: two invented tolerances, not levels of a real cell.
      ToleranceLevel tolerance({
        WarningLevel level = WarningLevel.warning,
        String centre = '1.5',
        String distance = '0.25',
        bool raises = true,
        String unit = 'invented-unit',
      }) => ToleranceLevel(
        level: level,
        centre: ExactDecimal.parse(centre),
        distance: ExactDecimal.parse(distance),
        distanceRaisesLevel: raises,
        unit: unit,
      );
      final shipped = tolerance();
      expect(
        sameButTheNumbers(shipped, tolerance(centre: '2.5', distance: '0.5')),
        isTrue,
      );
      expect(sameButTheNumbers(shipped, tolerance(raises: false)), isFalse);
      expect(
        sameButTheNumbers(shipped, tolerance(level: WarningLevel.critical)),
        isFalse,
      );
      expect(
        sameButTheNumbers(shipped, tolerance(unit: 'other-invented-unit')),
        isFalse,
      );
    });
  });
}
