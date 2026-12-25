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

// CELL-35. REQUIREMENTS.md, line 142: "A diver may not set the levels of
// one reading out of order, for example a warning below 8 mV while the
// critical level is below 9 mV."
//
// The levels of one reading kept in order by the editor of the levels:
// Arnaud's answer R11 (b) (docs/step-7/questions-for-arnaud.md, line 334:
// "b) no he may not", to the question of line 332: "May a diver set the
// levels of one reading out of order, for example a warning below 8 mV while
// the critical level is below 9 mV?"; decision D117 (b), T2). On the invented
// files of test/data/format/fixtures.dart, with two invented levels added to
// a reading of each side. Every number and level here is an INVENTED TEST
// FIXTURE: none is a level of a real cell.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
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
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart' show openIn, shippedAsStored, testFolder;
import '../seeding/seeding_test.dart'
    show definitionsOfModel, levelOf, modelOf, seedFiles;
import '../seeding/support.dart';

/// The answer that every test of this file proves.
const String _r11b =
    'R11 (b), docs/step-7/questions-for-arnaud.md, line 334: "b) no he may '
    'not", to line 332: "May a diver set the levels of one reading out of '
    'order, for example a warning below 8 mV while the critical level is '
    'below 9 mV?"';

/// TEST FIXTURE: an invented bound of the format.
Map<String, Object?> _bound(
  String level,
  String side,
  String number,
  String unit,
) => {
  'level': level,
  'side': side,
  'numberRaises': side == 'high',
  'number': number,
  'unit': unit,
  'sources': src(),
};

/// TEST FIXTURE: the invented cell types file of the fixtures, with two
/// more levels on the reading of its LV1 (the millivolts in air of CT1, an
/// info below 7.5 mV, side low): LV6, a warning below 7 mV, and LV7, a
/// critical level below 6.5 mV; and one more on the reading of its LV2
/// (the age from installation of every cell type, a warning at or above 11
/// months, side high): LV8, an info at or above 10 months.
Map<String, Object?> _cellTypes() {
  // Plain lists and maps, that any value can be put in.
  final json = jsonDecode(jsonEncode(cellTypesJson())) as Map<String, Object?>;
  (json['levels']! as List).addAll([
    {
      'id': 'cell-types.LV6',
      'cellType': 'cell-types.CT1',
      'quantity': 'millivoltsInAir',
      'limit': _bound('warning', 'low', '7', 'mV'),
    },
    {
      'id': 'cell-types.LV7',
      'cellType': 'cell-types.CT1',
      'quantity': 'millivoltsInAir',
      'limit': _bound('critical', 'low', '6.5', 'mV'),
    },
    {
      'id': 'cell-types.LV8',
      'cellType': 'all',
      'quantity': 'ageFromInstallation',
      'limit': _bound('info', 'high', '10', 'months'),
    },
  ]);
  return json;
}

ExactDecimal _n(String text) => ExactDecimal.parse(text);

/// A database seeded with [_cellTypes], a unit of the model `trial` and its
/// list `trial.L1`.
class _Seeded {
  _Seeded(this.db, this.content, this.unit, this.definition);
  final LocalDatabase db;
  final ShippedContent content;
  final int unit;
  final int definition;

  LevelEditor get editor => DatabaseLevelEditor(db, content);

  Future<int> id(String key) async =>
      (await levelOf(db, 'cell-types.$key')).id!;

  /// Edits the level [key] to [number] through the editor.
  Future<void> edit(String key, String number) async =>
      editor.editNumber(await id(key), _n(number));

  /// Stores an edit of the level [key] to [number] through the layer alone,
  /// as an application before this answer could store it: the editor's
  /// refusal is not met.
  Future<void> storeBehindTheEditor(String key, String number) async {
    final level = await levelOf(db, 'cell-types.$key');
    final shipped = await shippedAsStored(db, level.id!);
    final limit = shipped.limit as BoundLevel;
    await db.editLevel(
      level.id!,
      BoundLevel(
        level: limit.level,
        side: limit.side,
        numberRaisesLevel: limit.numberRaisesLevel,
        value: _n(number),
        unit: limit.unit,
      ),
      shipped: shipped,
    );
  }

  Future<EditableLevel> view(String key) async => editor.level(await id(key));

  /// The number of the level [key] that a run started now freezes.
  Future<Object> frozenNumber(String key) async {
    final run = await RunStarter(database: db, content: content).start(
      unitId: unit,
      definitionId: definition,
      date: CalendarDate(2026, 1, 2),
      origin: RunOrigin.app,
    );
    final frozen = decodeFrozenRun((await db.run(run))!);
    await db.cancelRun(run);
    final level = frozen.cellTypes.levels.singleWhere(
      (l) => l.id == 'cell-types.$key',
    );
    return (level.limit as format.BoundLimit).number;
  }
}

Future<_Seeded> _seed() async {
  final dir = testFolder();
  final db = await openIn(dir);
  addTearDown(db.close);
  final (content, _) = await seedFiles(
    db,
    inventedFiles(cellTypes: _cellTypes()),
  );
  final trial = await modelOf(db, 'trial');
  final unit = await db.addUnit(
    NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
  );
  final definition = (await definitionsOfModel(
    db,
    'trial',
  ))[('trial.L1', '2')]!;
  return _Seeded(db, content, unit, definition.id);
}

Matcher get _outOfOrder =>
    throwsA(const DiverRefusedException(DiverRefusal.levelsOutOfOrder));

void main() {
  group('an edit that would put the levels of one reading strictly out of '
      'order is refused, nothing written. $_r11b', () {
    test('R11 (b), the example of the question on the side "below": a '
        'warning set below the critical level is refused', () async {
      final s = await _seed();
      final before = await s.db.levels();
      await expectLater(s.edit('LV6', '6'), _outOfOrder);
      expect(await s.db.levels(), before);
    });

    test('R11 (b), side "below": a critical level set above the warning, and '
        'an info set below the warning, are refused', () async {
      final s = await _seed();
      final before = await s.db.levels();
      await expectLater(s.edit('LV7', '7.25'), _outOfOrder);
      await expectLater(s.edit('LV1', '6.75'), _outOfOrder);
      // Beyond a level that is not its neighbour: a critical level above
      // the info.
      await expectLater(s.edit('LV7', '8'), _outOfOrder);
      expect(await s.db.levels(), before);
    });

    test('R11 (b), side "at or above" (an age): an info set above the '
        'warning, and a warning set below the info, are refused', () async {
      final s = await _seed();
      final before = await s.db.levels();
      await expectLater(s.edit('LV8', '12'), _outOfOrder);
      await expectLater(s.edit('LV2', '9'), _outOfOrder);
      expect(await s.db.levels(), before);
    });

    test(
      'R11 (b): an edit in order is kept and applies, and the order is '
      'judged on the numbers that apply, the diver\'s edits included',
      () async {
        final s = await _seed();
        await s.edit('LV6', '6.75');
        expect((await s.view('LV6')).edit, LevelEdit.applies);
        await s.edit('LV7', '5');
        await s.edit('LV6', '5.5');
        expect((await s.view('LV6')).diversNumber, _n('5.5'));
        expect((await s.view('LV6')).edit, LevelEdit.applies);
        // Below the critical level as the diver set it: refused.
        await expectLater(s.edit('LV6', '4.5'), _outOfOrder);
        expect((await s.view('LV6')).diversNumber, _n('5.5'));
        await s.edit('LV2', '13');
        expect((await s.view('LV2')).edit, LevelEdit.applies);
      },
    );

    test('levels of two readings are never compared: another quantity, or '
        'another cell type, takes any number', () async {
      final s = await _seed();
      // LV5 is the age from manufacture of CT1, in years: no other level of
      // its reading.
      await s.edit('LV5', '1');
      expect((await s.view('LV5')).edit, LevelEdit.applies);
      await s.edit('LV5', '40');
      expect((await s.view('LV5')).edit, LevelEdit.applies);
    });
  });

  test('FU4 (3) is open: two levels of one reading with the SAME number are '
      'not refused (docs/step-7/questions-for-arnaud.md, FU4 (3): "May two '
      'levels of one reading have the same number, for example a warning '
      'below 9 mV and a critical level below 9 mV?"; decision D117 (b): '
      '"equal numbers wait for FU4 and are not refused")', () async {
    final s = await _seed();
    await s.edit('LV6', '6.5');
    expect((await s.view('LV6')).edit, LevelEdit.applies);
    await s.edit('LV1', '6.5');
    expect((await s.view('LV1')).edit, LevelEdit.applies);
    await s.edit('LV8', '11');
    expect((await s.view('LV8')).edit, LevelEdit.applies);
  });

  group('an edit already stored out of order (before this answer) is set '
      'aside as decision D41 (d) sets aside an edit that no longer matches '
      'the sheet: kept, never applied, the shipped level applies and is what '
      'a run freezes, and the editor says why. $_r11b', () {
    test('R11 (b): set aside, said out of order, frozen as shipped', () async {
      final s = await _seed();
      final shipped = await s.frozenNumber('LV6');
      await s.storeBehindTheEditor('LV6', '6');
      final view = await s.view('LV6');
      expect(view.edit, LevelEdit.setAside);
      expect(view.outOfOrder, isTrue);
      expect(view.diversNumber, _n('6'));
      expect((await levelOf(s.db, 'cell-types.LV6')).edited, isTrue);
      expect(await s.frozenNumber('LV6'), shipped);
      expect(shipped, Known(_n('7')));
      // The levels it was out of order with were not edited: they are not
      // set aside, and the list says the same as each level.
      expect((await s.view('LV7')).edit, LevelEdit.notEdited);
      final listed = (await s.editor.levels()).singleWhere(
        (l) => l.stored.levelKey == 'cell-types.LV6',
      );
      expect(listed, view);
    });

    test('R11 (b): two edits out of order with each other are both set '
        'aside; an edit in order beside them still applies', () async {
      final s = await _seed();
      await s.storeBehindTheEditor('LV6', '5');
      await s.storeBehindTheEditor('LV7', '6');
      await s.edit('LV2', '13');
      expect((await s.view('LV6')).outOfOrder, isTrue);
      expect((await s.view('LV7')).outOfOrder, isTrue);
      expect((await s.view('LV2')).edit, LevelEdit.applies);
      expect((await s.view('LV2')).outOfOrder, isFalse);
      expect(await s.frozenNumber('LV7'), Known(_n('6.5')));
      expect(await s.frozenNumber('LV2'), Known(_n('13')));
    });

    test('R11 (b): once the reading is in order again, the edit set aside '
        'applies again, as an edit set aside by D41 (d) does when the sheet '
        'ships its level again', () async {
      final s = await _seed();
      await s.storeBehindTheEditor('LV6', '6');
      expect((await s.view('LV6')).edit, LevelEdit.setAside);
      // The critical level set below it: the reading is in order with the
      // edit set aside, so the new edit is accepted and both apply.
      await s.edit('LV7', '5.5');
      expect((await s.view('LV6')).edit, LevelEdit.applies);
      expect((await s.view('LV7')).edit, LevelEdit.applies);
      expect(await s.frozenNumber('LV6'), Known(_n('6')));
    });

    test('R11 (b): an edit that the reading would set aside at once, beside '
        'an edit set aside that it brings back, is refused', () async {
      final s = await _seed();
      await s.storeBehindTheEditor('LV6', '6');
      // 6.25 is in order with the shipped warning (7), but the stored
      // warning edit (6) would come back below it.
      await expectLater(s.edit('LV7', '6.25'), _outOfOrder);
      expect((await s.view('LV7')).edit, LevelEdit.notEdited);
    });

    test('putting a level back to its shipped value is never refused: an '
        'edit that its shipped value puts out of order is then set aside, '
        'and the editor says so', () async {
      final s = await _seed();
      await s.edit('LV7', '5');
      await s.edit('LV6', '5.5');
      await s.editor.backToShipped(await s.id('LV7'));
      // The shipped critical level (6.5) stands above the warning (5.5).
      final view = await s.view('LV6');
      expect(view.edit, LevelEdit.setAside);
      expect(view.outOfOrder, isTrue);
    });
  });

  test('an edit set aside because the sheet changed is not said out of '
      'order (decision D41 (d), the reason of its own)', () async {
    final s = await _seed();
    await s.edit('LV6', '6.75');
    final changed = _cellTypes();
    ((changed['levels']! as List)[5] as Map)['limit'] = _bound(
      'info',
      'low',
      '7',
      'mV',
    );
    final (content, _) = await seedFiles(
      s.db,
      inventedFiles(cellTypes: changed),
    );
    final view = await DatabaseLevelEditor(
      s.db,
      content,
    ).level(await s.id('LV6'));
    expect(view.edit, LevelEdit.setAside);
    expect(view.outOfOrder, isFalse);
  });
}
