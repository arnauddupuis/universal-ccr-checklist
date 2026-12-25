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

// The editor of the levels of the cell types (decision D40 (h) and (i)), on
// the invented files of test/data/format/fixtures.dart, seeded into a file
// of this machine. Every number is an invented TEST FIXTURE: none is a level
// of a real cell.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format;
import 'package:universal_ccr_checklist/data/format/format_encoder.dart'
    show formatJsonText;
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
import 'package:universal_ccr_checklist/rules/calendar.dart' show CalendarCount;
import 'package:universal_ccr_checklist/rules/cell_age.dart'
    show AgeDated, ageLimitDates, isNotWholeCalendarCount, judgeCellAge;
import 'package:universal_ccr_checklist/rules/judgement.dart'
    show Because, NotJudgedReason;
import 'package:universal_ccr_checklist/rules/run_input.dart'
    show MonthDate, RunCell;

import '../db/support.dart'
    show databaseFile, openIn, shippedAsStored, testFolder;
import '../seeding/seeding_test.dart'
    show definitionsOfModel, levelOf, modelOf, seedFiles;
import '../seeding/support.dart';

/// Throws a [RefusalException] of the layer for [refusal].
Matcher _refused(Refusal refusal) => throwsA(
  isA<RefusalException>().having((e) => e.refusal, 'refusal', refusal),
);

/// Throws the refusal of the editor [refusal], the one type that a screen
/// meets (decision D45 (e)).
Matcher _diverRefused(DiverRefusal refusal) =>
    throwsA(DiverRefusedException(refusal));

/// Throws that the level [id] is gone (decision D45 (f)).
Matcher _gone(int id) => throwsA(DiverRowGoneException(DiverRowKind.level, id));

/// The invented cell types file with the limit of its level [index] (LV1 is
/// 0, LV5 is 4) changed at [path] to [value]: a TEST FIXTURE.
Map<String, Object?> _changed(int index, String path, Object? value) =>
    mutate(cellTypesJson(), '\$.levels[$index].limit.$path', value);

/// [json] with plain lists and maps, that any value can be put in.
Map<String, Object?> _plain(Map<String, Object?> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, Object?>;

/// A database seeded with the invented files, a unit of the model `trial`
/// and its list `trial.L1`.
class _Seeded {
  _Seeded(this.db, this.content, this.unit, this.definition, this.dir);
  final LocalDatabase db;
  ShippedContent content;
  final int unit;
  final int definition;
  final Directory dir;

  LevelEditor get editor => DatabaseLevelEditor(db, content);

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
      _diverRefused(DiverRefusal.levelNotDecided),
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
      _gone(999),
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
      _diverRefused(DiverRefusal.levelNotShipped),
    );
    await expectLater(s.editor.backToShipped(999), _gone(999));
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
        _diverRefused(DiverRefusal.levelNotDecided),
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
        {for (final v in views) v.stored.levelKey},
        {for (final l in await s.db.currentLevels()) l.levelKey},
      );
      expect(views, hasLength((await s.db.currentLevels()).length));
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
        _diverRefused(DiverRefusal.levelNotShipped),
      );
      await expectLater(s.editor.level(999), _gone(999));
      await expectLater(s.editor.shippedOf(999), _gone(999));
      await expectLater(s.editor.partLimitsOf(999), _gone(999));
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

  group('the editor for the screens of wave 3 (decision D45)', () {
    test(
      'every refusal that the input or the data can cause is one typed '
      'refusal of the repositories: a number that the format cannot write '
      'is refused before the layer, and nothing is written (D45 (e))',
      () async {
        final s = await _seed();
        final lv1 = await levelOf(s.db, 'cell-types.LV1');
        final before = await s.db.levels();
        // TEST FIXTURES: a sign, and more digits than the format allows.
        for (final number in [
          ExactDecimal.parse('-1'),
          ExactDecimal.parse('1${'0' * 40}'),
        ]) {
          await expectLater(
            s.editor.editNumber(lv1.id!, number),
            _diverRefused(DiverRefusal.numberNotStorable),
            reason: '$number',
          );
        }
        expect(await s.db.levels(), before);
      },
    );

    test('the change signal of the editor gives the changes of the levels, '
        'and no other (D45 (g))', () async {
      final s = await _seed();
      final editor = s.editor;
      final got = <DataChange>[];
      final subscription = editor.changes().listen(got.add);
      addTearDown(subscription.cancel);
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await editor.editNumber(lv1.id!, ExactDecimal.parse('6.25'));
      // A write of the units: not a change of the levels.
      await s.db.archiveUnit(s.unit, CalendarDate(2026, 1, 3));
      await editor.backToShipped(lv1.id!);
      await s.reseed(inventedFiles());
      await pumpEventQueue();
      expect(got, hasLength(3));
      for (final change in got) {
        expect(change.areas, contains(DataArea.levels));
      }
      expect(got.last.areas, contains(DataArea.catalogue));
    });

    test('the levels come in the order of the shipped cell types file: by '
        'cell type, in the order of its cell types, then by level in the '
        'order of its levels; then the levels of every cell type, then those '
        'of an undecided cell type; also when the identifiers of the '
        'database are in another order (D45 (g))', () async {
      final s = await _seed();
      // The invented file lists LV1 (CT1), LV2 (all), LV3 (CT2), LV4 (an
      // undecided type), LV5 (CT1).
      expect(
        [for (final l in await s.editor.levels()) l.stored.levelKey],
        [
          'cell-types.LV1',
          'cell-types.LV5',
          'cell-types.LV3',
          'cell-types.LV2',
          'cell-types.LV4',
        ],
      );
      // A later file lists CT2 before CT1, and ships a new level of CT2,
      // LV6, first of its levels: its identifier in the database is the
      // last one.
      final later = _plain(cellTypesJson());
      final types = later['cellTypes']! as List<Object?>;
      types.insert(0, types.removeAt(1));
      final levels = later['levels']! as List<Object?>;
      final lv6 = jsonDecode(jsonEncode(levels[0])) as Map<String, Object?>
        ..['id'] = 'cell-types.LV6'
        ..['cellType'] = 'cell-types.CT2';
      levels.insert(0, lv6);
      await s.reseed(inventedFiles(cellTypes: later));
      final stored = await s.db.currentLevels();
      expect(
        [for (final l in stored) l.levelKey].last,
        'cell-types.LV6',
        reason: 'the identifiers are in another order than the file',
      );
      final listed = [
        for (final l in await s.editor.levels()) l.stored.levelKey,
      ];
      expect(listed, [
        'cell-types.LV6',
        'cell-types.LV3',
        'cell-types.LV1',
        'cell-types.LV5',
        'cell-types.LV2',
        'cell-types.LV4',
      ]);
      // The same order, computed from the file itself.
      final typeOrder = [for (final t in types) (t! as Map)['id']];
      int group(Map<Object?, Object?> l) => switch (l['cellType']) {
        final String key when key != 'all' => typeOrder.indexOf(key),
        'all' => typeOrder.length,
        _ => typeOrder.length + 1,
      };
      final fromFile = [for (final l in levels) l! as Map<Object?, Object?>];
      final sorted = [...fromFile]
        ..sort((a, b) {
          final byGroup = group(a).compareTo(group(b));
          return byGroup != 0
              ? byGroup
              : fromFile.indexOf(a).compareTo(fromFile.indexOf(b));
        });
      expect(listed, [for (final l in sorted) l['id']]);
    });

    // CELL-36. REQUIREMENTS.md, line 142: "The age limits are counted in
    // whole months or whole years."
    test('a number of months or years that is not whole is refused, by the '
        'test of the rules, and nothing is written; a whole number, written '
        'with or without zero decimals, is taken; a level in millivolts '
        'takes decimals (D45 (g), D44 (m))', () async {
      final s = await _seed();
      // LV2 is counted in months, LV5 in years, LV1 in millivolts (the
      // invented file).
      final lv2 = await levelOf(s.db, 'cell-types.LV2');
      final lv5 = await levelOf(s.db, 'cell-types.LV5');
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      expect((lv2.limit as BoundLevel).unit, format.FormatUnit.months.wire);
      expect((lv5.limit as BoundLevel).unit, format.FormatUnit.years.wire);
      final before = await s.db.levels();
      // TEST FIXTURES: invented numbers.
      for (final (level, number) in [
        (lv2, '12.5'),
        (lv2, '12.05'),
        (lv5, '3.5'),
      ]) {
        await expectLater(
          s.editor.editNumber(level.id!, ExactDecimal.parse(number)),
          _diverRefused(DiverRefusal.notWholeCount),
          reason: '${level.levelKey} $number',
        );
      }
      expect(await s.db.levels(), before);

      // The editor and the rules agree, number by number: the editor takes
      // exactly what the rules can count.
      for (final number in ['12', '12.0', '12.00', '12.5']) {
        final value = ExactDecimal.parse(number);
        final counted = !isNotWholeCalendarCount(
          format.Quantity.ageFromInstallation,
          format.FormatUnit.months,
          value,
        );
        final edit = s.editor.editNumber(lv2.id!, value);
        if (counted) {
          await edit;
          expect(
            ((await levelOf(s.db, 'cell-types.LV2')).limit as BoundLevel).value,
            value,
          );
        } else {
          await expectLater(edit, _diverRefused(DiverRefusal.notWholeCount));
        }
        expect(counted, number != '12.5', reason: number);
      }

      // 12.0 is counted as 12 months by the rules (`wholeNumber` cuts the
      // zero decimals): a run freezes it, and the rules count it as 12.
      await s.editor.editNumber(lv2.id!, ExactDecimal.parse('12.0'));
      final run = await s.start();
      final frozen = decodeFrozenRun((await s.db.run(run))!).cellTypes.levels
          .singleWhere((l) => l.id == 'cell-types.LV2');
      final bound = frozen.limit as format.BoundLimit;
      expect(bound.number, Known(ExactDecimal.parse('12.0')));
      expect(
        CalendarCount.of(ExactDecimal.parse('12.0'), format.FormatUnit.months),
        CalendarCount.of(ExactDecimal.parse('12'), format.FormatUnit.months),
      );
      await s.db.cancelRun(run);

      // Millivolts are not counted on the calendar.
      await s.editor.editNumber(lv1.id!, ExactDecimal.parse('9.5'));
      expect(
        ((await levelOf(s.db, 'cell-types.LV1')).limit as BoundLevel).value,
        ExactDecimal.parse('9.5'),
      );
    });

    test(
      'a level of 12.0 months and of 1.0 year is judged and dated by the '
      'rules exactly as 12 and 1, never "not a whole count": the rules and '
      'the editor use one test of a whole count (decision D48 (c))',
      () async {
        final s = await _seed();
        // LV2 is counted in months from the installation on every cell type,
        // LV5 in years from the manufacture on CT1 (the invented file).
        final lv2 = await levelOf(s.db, 'cell-types.LV2');
        final lv5 = await levelOf(s.db, 'cell-types.LV5');
        expect((lv2.limit as BoundLevel).unit, format.FormatUnit.months.wire);
        expect((lv5.limit as BoundLevel).unit, format.FormatUnit.years.wire);

        /// The text of the cell types file that a run freezes once the editor
        /// took [months] for LV2 and [years] for LV5.
        Future<String> frozenWith(String months, String years) async {
          await s.editor.editNumber(lv2.id!, ExactDecimal.parse(months));
          await s.editor.editNumber(lv5.id!, ExactDecimal.parse(years));
          final run = await s.start();
          final text = (await s.db.run(run))!.cellTypesJson;
          await s.db.cancelRun(run);
          return text;
        }

        // TEST FIXTURES: invented numbers, written with and without a zero
        // decimal. The editor takes 12.0 and 1.0, and a run freezes them as
        // the file writes a number, without the zero decimal: the copy is the
        // copy of 12 and 1.
        final frozenText = await frozenWith('12.0', '1.0');
        expect(await frozenWith('12', '1'), frozenText);
        final whole = decodeCellTypesFileText(frozenText).file!;

        // The rules are given the levels with the zero decimal, as the format
        // model holds them in memory.
        format.CellTypesFile withNumbers(Map<String, String> numbers) =>
            format.CellTypesFile(
              defaultLanguage: whole.defaultLanguage,
              sheet: whole.sheet,
              version: whole.version,
              cellTypes: whole.cellTypes,
              definitions: whole.definitions,
              generalRules: whole.generalRules,
              levels: [
                for (final l in whole.levels)
                  if ((numbers[l.id], l.limit) case (
                    final String n,
                    final format.BoundLimit b,
                  ))
                    format.CellLevel(
                      id: l.id,
                      cellType: l.cellType,
                      quantity: l.quantity,
                      questions: l.questions,
                      limit: format.BoundLimit(
                        level: b.level,
                        side: b.side,
                        numberRaises: b.numberRaises,
                        number: Known(ExactDecimal.parse(n)),
                        unit: b.unit,
                        printed: b.printed,
                        hardware: b.hardware,
                        sources: b.sources,
                      ),
                    )
                  else
                    l,
              ],
            );
        final decimals = withNumbers({
          'cell-types.LV2': '12.0',
          'cell-types.LV5': '1.0',
        });
        for (final (key, number) in [
          ('cell-types.LV2', '12.0'),
          ('cell-types.LV5', '1.0'),
        ]) {
          final bound =
              decimals.levels.singleWhere((l) => l.id == key).limit
                  as format.BoundLimit;
          expect(
            (bound.number as Known<ExactDecimal>).value.toString(),
            number,
          );
        }

        // TEST FIXTURES: an invented cell of the type CT1, and invented days
        // on each side of its limits.
        final cell = RunCell(
          cellId: 1,
          position: 1,
          installationDate: CalendarDate(2024, 1, 15),
          manufacture: MonthDate(2023, 6),
        );
        const typeKey = 'cell-types.CT1';
        const notWhole = Because(NotJudgedReason.notWholeCalendarCount);
        var warned = 0;
        for (final day in [
          CalendarDate(2024, 2, 1),
          CalendarDate(2024, 7, 1),
          CalendarDate(2025, 1, 14),
          CalendarDate(2025, 1, 15),
          CalendarDate(2025, 1, 16),
          CalendarDate(2025, 8, 1),
        ]) {
          final judged = judgeCellAge(cell, typeKey, decimals, day);
          expect(
            judged,
            judgeCellAge(cell, typeKey, whole, day),
            reason: '$day',
          );
          expect(
            [for (final n in judged.notJudged) n.why],
            isNot(contains(notWhole)),
            reason: '$day',
          );
          warned += judged.warnings.length;
        }
        // The levels are reached on some of these days: the comparison is not
        // between two empty judgements.
        expect(warned, greaterThan(0));

        final dates = ageLimitDates(cell, typeKey, decimals);
        expect(dates, ageLimitDates(cell, typeKey, whole));
        expect(dates.notDated, isNull);
        expect({
          for (final l in dates.limits)
            if (l.schedule is AgeDated) l.levelKey,
        }, containsAll(['cell-types.LV2', 'cell-types.LV5']));
      },
    );

    test('a quantity or a unit word that the editor does not know is an '
        'error of the program, never a refusal, and never a reason to skip '
        'the test of a whole count (decision D48 (c))', () {
      expect(
        knownQuantityAndUnit(
          format.Quantity.ageFromInstallation.wire,
          format.FormatUnit.months.wire,
        ),
        (format.Quantity.ageFromInstallation, format.FormatUnit.months),
      );
      // TEST FIXTURES: invented words.
      for (final (quantity, unit) in [
        ('inventedQuantity', format.FormatUnit.months.wire),
        (format.Quantity.ageFromInstallation.wire, 'inventedUnit'),
      ]) {
        expect(
          () => knownQuantityAndUnit(quantity, unit),
          throwsStateError,
          reason: '$quantity $unit',
        );
      }
    });

    test('the limit of a part (the linearity) is given as the shipped file '
        'decides it, never edited; "not decided" with the question it waits '
        'for; no other level has one (D45 (g), D44 (s))', () async {
      final s = await _seed();
      final lv3 = await levelOf(s.db, 'cell-types.LV3');
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      expect(lv3.limit, isA<PartLevel>());
      expect((await s.editor.level(lv3.id!)).editable, isFalse);
      expect(await s.editor.partLimitsOf(lv1.id!), isNull);

      /// The limits of the part WP4 in [json], as the file holds them.
      List<Object?> wp4Limits(Map<String, Object?> json) {
        for (final d in json['worksheetDefinitions']! as List<Object?>) {
          for (final p in (d! as Map)['parts'] as List<Object?>) {
            final part = p! as Map;
            if (part['id'] == 'cell-types.WP4') {
              return part['limits'] as List<Object?>;
            }
          }
        }
        throw StateError('no WP4');
      }

      final limit = wp4Limits(cellTypesJson()).single! as Map;
      expect(await s.editor.partLimitsOf(lv3.id!), [
        PartBoundDecided(
          BoundLevel(
            level: WarningLevel.values.singleWhere(
              (w) => w.storageName == limit['level'],
            ),
            side: LimitSide.values.singleWhere(
              (w) => w.storageName == limit['side'],
            ),
            numberRaisesLevel: limit['numberRaises']! as bool,
            value: ExactDecimal.parse(limit['number']! as String),
            unit: limit['unit']! as String,
          ),
        ),
      ]);

      // Its number left open, then the whole limit, then a tolerance.
      final open = _plain(cellTypesJson());
      (wp4Limits(open).single! as Map)['number'] = und('cell-types.Q3');
      await s.reseed(inventedFiles(cellTypes: open));
      expect(await s.editor.partLimitsOf(lv3.id!), [
        const PartLimitNotDecided('cell-types.Q3'),
      ]);
      final undecided = _plain(cellTypesJson());
      wp4Limits(undecided)[0] = und('cell-types.Q2');
      await s.reseed(inventedFiles(cellTypes: undecided));
      expect(await s.editor.partLimitsOf(lv3.id!), [
        const PartLimitNotDecided('cell-types.Q2'),
      ]);
      final tolerance = _plain(cellTypesJson());
      wp4Limits(tolerance)[0] = {
        'level': 'info',
        'centre': '20',
        'distance': '1.5',
        'distanceRaises': false,
        'unit': '%',
        'sources': src(),
      };
      await s.reseed(inventedFiles(cellTypes: tolerance));
      expect(await s.editor.partLimitsOf(lv3.id!), [
        const PartLimitNotABound(),
      ]);
    });

    test('a level whose cell type the sheet leaves undecided is not edited, '
        'also when its limit is decided; an edit made there by an earlier '
        'build is set aside and no new run freezes it, while a run in '
        'progress keeps its copy byte for byte; the cell type decided later: '
        'the edit stays set aside until the diver types a new number or '
        'goes back to the shipped value (D45 (h), D44 (l))', () async {
      final s = await _seed();
      // LV4 with an invented decided bound; its cell type stays undecided.
      final decided = mutate(cellTypesJson(), r'$.levels[3].limit', {
        'level': 'info',
        'side': 'low',
        'numberRaises': false,
        'number': '30',
        'unit': 'mV',
        'sources': src(),
      });
      await s.reseed(inventedFiles(cellTypes: decided));
      final lv4 = await levelOf(s.db, 'cell-types.LV4');
      expect(lv4.scope, LevelScope.undecided);
      var view = await s.editor.level(lv4.id!);
      expect(view.shipped!.limit, isA<BoundLevel>());
      expect(view.editable, isFalse);
      expect(view.edit, LevelEdit.notEdited);
      final before = await s.db.levels();
      await expectLater(
        s.editor.editNumber(lv4.id!, ExactDecimal.parse('28.25')),
        _diverRefused(DiverRefusal.levelNotDecided),
      );
      await expectLater(
        s.db.editLevel(
          lv4.id!,
          BoundLevel(
            level: (lv4.limit as BoundLevel).level,
            side: (lv4.limit as BoundLevel).side,
            numberRaisesLevel: (lv4.limit as BoundLevel).numberRaisesLevel,
            value: ExactDecimal.parse('28.25'),
            unit: (lv4.limit as BoundLevel).unit,
          ),
          shipped: await shippedAsStored(s.db, lv4.id!),
        ),
        _refused(Refusal.levelNotDecided),
      );
      expect(await s.db.levels(), before);
      final shippedCopies = frozenCopiesOf(
        s.content,
        await s.db.currentLevels(),
        await s.db.cellTypes(),
      );

      // An edit that an earlier build took there (TEST FIXTURE: 28.25 mV),
      // written in the file as that build wrote it.
      final file = raw.sqlite3.open(databaseFile(s.dir).path);
      addTearDown(file.close);
      file.execute(
        'UPDATE cell_type_levels SET edited = 1, value_unscaled = 2825, '
        'value_scale = 2 WHERE id = ?',
        [lv4.id],
      );
      expect((await levelOf(s.db, 'cell-types.LV4')).edited, isTrue);

      // The edit changes nothing of what a new run freezes: the shipped
      // file, without the edit.
      final copies = frozenCopiesOf(
        s.content,
        await s.db.currentLevels(),
        await s.db.cellTypes(),
      );
      expect(copies.cellTypesJson, shippedCopies.cellTypesJson);

      // Set aside, shown with the diver's number.
      view = await s.editor.level(lv4.id!);
      expect(view.edit, LevelEdit.setAside);
      expect(view.diversNumber, ExactDecimal.parse('28.25'));
      expect(view.editable, isFalse);
      final shippedLv4 = s.content.cellTypes.levels.singleWhere(
        (l) => l.id == 'cell-types.LV4',
      );
      expect(
        editApplies(shippedLv4, await levelOf(s.db, 'cell-types.LV4'), {
          for (final t in await s.db.cellTypes()) t.id: t.typeKey,
        }),
        isFalse,
      );

      // A run in progress that the earlier build started with the edit in
      // its copy keeps that copy byte for byte, through a seeding and a
      // refused edit, and completes with it.
      final old = jsonDecode(copies.cellTypesJson) as Map<String, Object?>;
      final oldLv4 = (old['levels']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .singleWhere((l) => l['id'] == 'cell-types.LV4');
      oldLv4['limit'] = {
        ...oldLv4['limit']! as Map<String, Object?>,
        'number': '28.25',
        'sources': [
          {'kind': 'user'},
        ],
      };
      final inProgress = await s.db.startRun(
        NewRun(
          unitId: s.unit,
          definitionId: s.definition,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: formatJsonText(old),
          appTextsJson: copies.appTextsJson,
        ),
      );
      final kept = (await s.db.run(inProgress))!.cellTypesJson;
      Future<format.CellLevel> frozenOf(int run) async =>
          decodeFrozenRun((await s.db.run(run))!).cellTypes.levels
              .singleWhere((l) => l.id == 'cell-types.LV4');
      await s.reseed(inventedFiles(cellTypes: decided));
      await expectLater(
        s.editor.editNumber(lv4.id!, ExactDecimal.parse('29.5')),
        _diverRefused(DiverRefusal.levelNotDecided),
      );
      expect((await s.db.run(inProgress))!.cellTypesJson, kept);
      await s.db.completeRun(inProgress);
      expect((await s.db.run(inProgress))!.cellTypesJson, kept);
      expect(
        ((await frozenOf(inProgress)).limit as format.BoundLimit).number,
        Known(ExactDecimal.parse('28.25')),
      );

      // A new run freezes the shipped level.
      final next = await s.start();
      expect((await frozenOf(next)).limit, shippedLv4.limit);
      await s.db.cancelRun(next);

      // The sheet decides the cell type later: the edit, made for an
      // undecided cell type, stays set aside; the level can be edited, and a
      // new number is written at the decided place and applies.
      await s.reseed(
        inventedFiles(
          cellTypes: mutate(decided, r'$.levels[3].cellType', 'cell-types.CT1'),
        ),
      );
      view = await s.editor.level(lv4.id!);
      expect(view.edit, LevelEdit.setAside);
      expect(view.diversNumber, ExactDecimal.parse('28.25'));
      expect(view.editable, isTrue);
      final decidedRun = await s.start();
      expect(
        (await frozenOf(decidedRun)).limit.sources.map((x) => x.kind),
        isNot(contains(format.SourceKind.user)),
      );
      await s.db.cancelRun(decidedRun);
      await s.editor.editNumber(lv4.id!, ExactDecimal.parse('29.5'));
      view = await s.editor.level(lv4.id!);
      expect(view.edit, LevelEdit.applies);
      expect(view.diversNumber, ExactDecimal.parse('29.5'));
      expect(view.stored.scope, LevelScope.type);
    });
  });
}
