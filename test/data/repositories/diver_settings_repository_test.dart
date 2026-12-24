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

// The settings of the diver's data as the screens read and write them
// (decisions D40 (b) and (c), D43 (q)), on a real database in a temporary
// folder, opened again where the test says so.
//
// TEST FIXTURES, INVENTED: the files of docs/step-7/rules.md, section 3, and
// every name typed here are made up.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart' show openIn, testFolder;
import 'support.dart';

/// The settings repository over the database of [dir], seeded with the
/// invented files; the database is closed by [close], or when the test
/// ends.
class _Opened {
  _Opened(this.database, this.content)
    : units = DatabaseUnitsRepository(
        database: database,
        content: content,
        cellTypes: DatabaseCurrentCellTypes(
          database: database,
          content: content,
        ),
      );

  final db.LocalDatabase database;
  final ShippedContent content;
  final DatabaseUnitsRepository units;

  DiverSettingsRepository get settings =>
      DatabaseDiverSettingsRepository(database: database, units: units);

  Future<int> unit(String name) async => units.addUnit(
    modelId: (await database.models())
        .singleWhere((m) => m.modelKey == 'trial')
        .id,
    name: name,
    cellCount: 2,
  );
}

Future<_Opened> _open(Directory dir) async {
  final database = await openIn(dir);
  addTearDown(database.close);
  final content = decodeShippedFiles(trialFiles());
  await seedShippedContent(database, content);
  return _Opened(database, content);
}

void main() {
  test(
    'CHK-01e "Settings with the user\'s name, its owned CCR units and default '
    'one (if only one unit is owned it is the default one), the possibility '
    'to select dark/light/system mode, the units (Metric / Imperial) and the '
    'language.": Metric or Imperial is "not chosen" on a new file, and each '
    'choice is kept and read back after the file is opened again',
    () async {
      final dir = testFolder();
      var opened = await _open(dir);
      expect((await opened.settings.read()).measurementSystem, isNull);
      for (final system in [
        MeasurementSystem.metric,
        MeasurementSystem.imperial,
        MeasurementSystem.metric,
      ]) {
        await opened.settings.setMeasurementSystem(system);
        expect((await opened.settings.read()).measurementSystem, system);
        await opened.database.close();
        opened = await _open(dir);
        expect(
          (await opened.settings.read()).measurementSystem,
          system,
          reason: 'read back after the file is opened again',
        );
      }
    },
  );

  test('the diver\'s name: kept as typed, read back after the file is opened '
      'again; empty once its spaces are cut, or null, it is "no name" '
      '(decision D43 (q)); a name the database cannot store is refused with '
      'nothing written', () async {
    final dir = testFolder();
    var opened = await _open(dir);
    expect((await opened.settings.read()).name, isNull);
    await opened.settings.setName(' Invented diver ');
    expect((await opened.settings.read()).name, ' Invented diver ');
    await opened.database.close();
    opened = await _open(dir);
    expect((await opened.settings.read()).name, ' Invented diver ');
    for (final blank in ['', '   ', '\t \n', null]) {
      await opened.settings.setName('Invented diver');
      await opened.settings.setName(blank);
      expect((await opened.settings.read()).name, isNull, reason: '$blank');
    }
    await opened.settings.setName('Invented diver');
    for (final unstorable in ['\uD800', '﻿x']) {
      await expectLater(
        opened.settings.setName(unstorable),
        throwsA(const DiverRefusedException(DiverRefusal.textNotStorable)),
      );
      expect((await opened.settings.read()).name, 'Invented diver');
    }
  });

  test('the default unit: with one unit, that one; with two, the one chosen; '
      'an archived unit cannot be chosen; a chosen unit that is archived '
      'gives the unit created first; the units that may be chosen are those '
      'that are not archived', () async {
    final opened = await _open(testFolder());
    final settings = opened.settings;
    var read = await settings.read();
    expect(read.defaultUnit, isNull);
    expect(read.choosableUnits, isEmpty);
    expect(read.chosenDefaultUnitId, isNull);

    final first = await opened.unit('Invented first');
    read = await settings.read();
    expect(read.defaultUnit?.id, first);
    expect(read.defaultUnit?.name, 'Invented first');

    final second = await opened.unit('Invented second');
    await settings.chooseDefaultUnit(second);
    read = await settings.read();
    expect(read.chosenDefaultUnitId, second);
    expect(read.defaultUnit?.id, second);
    expect(read.choosableUnits.map((u) => u.id), [first, second]);
    expect(read.choosableUnits, await opened.units.currentUnits());

    final third = await opened.unit('Invented third');
    await opened.units.archiveUnit(third, CalendarDate(2024, 6, 1));
    final before = await opened.database.diverSettings();
    await expectLater(
      settings.chooseDefaultUnit(third),
      throwsA(const DiverRefusedException(DiverRefusal.archivedUnit)),
    );
    expect(await opened.database.diverSettings(), before);
    expect((await settings.read()).choosableUnits.map((u) => u.id), [
      first,
      second,
    ]);

    await opened.units.archiveUnit(second, CalendarDate(2024, 6, 1));
    read = await settings.read();
    expect(read.defaultUnit?.id, first);
    expect(read.defaultUnit?.id, (await opened.database.defaultUnit())?.id);

    await settings.chooseDefaultUnit(null);
    expect((await settings.read()).chosenDefaultUnitId, isNull);
    // A unit that is gone (deleted meanwhile) is a typed exception, not an
    // Error (decision D45 (f)); nothing is written.
    final kept = await opened.database.diverSettings();
    await expectLater(
      settings.chooseDefaultUnit(9999),
      throwsA(const DiverRowGoneException(DiverRowKind.unit, 9999)),
    );
    expect(await opened.database.diverSettings(), kept);
  });

  test('the change signal of the layer: a setting written, one change of the '
      'settings', () async {
    final opened = await _open(testFolder());
    final changes = <DataChange>[];
    final subscription = opened.settings.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    await opened.settings.setMeasurementSystem(MeasurementSystem.imperial);
    await pumpEventQueue();
    expect(changes, hasLength(1));
    expect(changes.single.areas, {DataArea.settings});
  });
}
