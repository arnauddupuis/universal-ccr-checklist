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

// The seeding of the shipped content (docs/step-7/seeding.md), on database
// files of this machine, with the invented files of
// test/data/format/fixtures.dart. Every number and text here is an invented
// TEST FIXTURE: none is a limit, a level or a text of a real rebreather.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart' hide seed;
import 'support.dart';

/// Decodes [files] and seeds them into [db].
Future<(ShippedContent, ShippedWriteReport)> seedFiles(
  LocalDatabase db,
  List<ShippedFile> files,
) async {
  final content = decodeShippedFiles(files);
  return (content, await seedShippedContent(db, content));
}

/// The stored model of [key].
Future<ModelRow> modelOf(LocalDatabase db, String key) async =>
    (await db.models()).singleWhere((m) => m.modelKey == key);

/// The stored definitions of the model [key], by list and version.
Future<Map<(String, String), DefinitionRow>> definitionsOfModel(
  LocalDatabase db,
  String key,
) async => {
  for (final d in await db.definitionsOf((await modelOf(db, key)).id))
    (d.definitionKey, d.version): d,
};

/// The stored level [key].
Future<CellTypeLevel> levelOf(LocalDatabase db, String key) async =>
    (await db.levels()).singleWhere((l) => l.levelKey == key);

void main() {
  group('what each key of the files becomes', () {
    test('MOD-01a MOD-01b MOD-03 "A CCR model is a type of rebreather", '
        '"Checklists are attached to a model.", "A model can have several '
        'checklists": one model per model file, one definition per list of '
        'it, with its key, version and kind, and the text of its file as '
        'its body', () async {
      final db = await openIn(testFolder());
      final files = inventedFiles();
      final (content, report) = await seedFiles(db, files);
      expect(report.inserted, greaterThan(0));
      expect(report.updated, 0);
      expect(report.deleted, 0);

      final models = await db.models();
      expect(models.map((m) => m.modelKey), ['mini', 'trial']);
      final trial = await modelOf(db, 'trial');
      expect(trial.origin, Origin.shipped);
      expect(trial.retired, isFalse);
      // The name in the default language of the file.
      expect(trial.name, 'Invented rebreather');
      expect(trial.cellCounts, {2, 4});
      expect(trial.hardwareOptions, {'trial.O1', 'trial.O2'});

      final trialText = utf8.decode(
        files.singleWhere((f) => f.name == 'trial.json').bytes,
      );
      final definitions = await definitionsOfModel(db, 'trial');
      expect(definitions.keys, {
        ('trial.L1', '2'),
        ('trial.L2', '1'),
        ('trial.L3', '1'),
        ('trial.L4', '1'),
      });
      expect(definitions[('trial.L1', '2')]!.kind, DefinitionKind.checklist);
      expect(definitions[('trial.L2', '1')]!.kind, DefinitionKind.reminder);
      // A kind that the sheet leaves undecided is stored as not decided.
      expect(definitions[('trial.L3', '1')]!.kind, isNull);
      for (final d in definitions.values) {
        expect(d.origin, Origin.shipped);
        expect(d.altered, isFalse);
        expect(d.retired, isFalse);
        expect(d.copiedFromId, isNull);
        expect(d.bodyJson, trialText);
      }
      expect(content.models.map((m) => m.fileName), [
        'mini.json',
        'trial.json',
      ]);
      await db.close();
    });

    test('a model whose name and numbers of cells are undecided is stored '
        'with no name and no number of cells', () async {
      final db = await openIn(testFolder());
      var model = mutate(fullModelJson(), r'$.model.name', und('trial.Q30'));
      model = mutate(model, r'$.model.cellsAllowed', und('trial.Q31'));
      model = mutate(model, r'$.model.cellsByDefault', und('trial.Q31'));
      await seedFiles(db, inventedFiles(models: {'trial.json': model}));
      final trial = await modelOf(db, 'trial');
      expect(trial.name, isNull);
      expect(trial.cellCounts, isEmpty);
      await db.close();
    });

    test('the cell types and their levels as the file gives them: a level of '
        'one type, of every type, of an undecided type; a bound, the limit '
        'of a part (no number copied), an undecided limit (no number at '
        'all), and a tolerance', () async {
      final db = await openIn(testFolder());
      // A tolerance, invented, in place of the bound of LV5.
      final cellTypes = mutate(cellTypesJson(), r'$.levels[4].limit', {
        'level': 'warning',
        'centre': '20',
        'distance': '1.5',
        'distanceRaises': false,
        'unit': 'years',
        'sources': src(),
      });
      await seedFiles(db, inventedFiles(cellTypes: cellTypes));
      final types = {for (final t in await db.cellTypes()) t.typeKey: t};
      expect(types.keys, [
        'cell-types.CT1',
        'cell-types.CT2',
        'cell-types.CT3',
      ]);
      expect(types['cell-types.CT1']!.technology, CellTechnology.galvanic);
      expect(types['cell-types.CT2']!.technology, CellTechnology.solidState);
      // A kind that the sheet leaves undecided.
      expect(types['cell-types.CT3']!.technology, isNull);
      final levels = {for (final l in await db.levels()) l.levelKey: l};
      expect(levels.keys, [
        'cell-types.LV1',
        'cell-types.LV2',
        'cell-types.LV3',
        'cell-types.LV4',
        'cell-types.LV5',
      ]);
      final lv1 = levels['cell-types.LV1']!;
      expect(lv1.scope, LevelScope.type);
      expect(lv1.cellTypeId, types['cell-types.CT1']!.id);
      expect(lv1.quantity, 'millivoltsInAir');
      expect(
        lv1.limit,
        BoundLevel(
          level: WarningLevel.info,
          side: LimitSide.low,
          numberRaisesLevel: false,
          value: ExactDecimal.parse('7.5'),
          unit: 'mV',
        ),
      );
      expect(lv1.edited, isFalse);
      expect(levels['cell-types.LV2']!.scope, LevelScope.all);
      expect(levels['cell-types.LV2']!.cellTypeId, isNull);
      expect(
        levels['cell-types.LV3']!.limit,
        const PartLevel('cell-types.WP4'),
      );
      expect(levels['cell-types.LV4']!.scope, LevelScope.undecided);
      expect(levels['cell-types.LV4']!.limit, const UndecidedLevel());
      expect(
        levels['cell-types.LV5']!.limit,
        ToleranceLevel(
          level: WarningLevel.warning,
          centre: ExactDecimal.parse('20'),
          distance: ExactDecimal.parse('1.5'),
          distanceRaisesLevel: false,
          unit: 'years',
        ),
      );
      expect(types['cell-types.CT1']!.levels, [lv1, levels['cell-types.LV5']]);
      await db.close();
    });

    test('a bound with one part undecided is stored as undecided: no '
        'number of it', () async {
      final db = await openIn(testFolder());
      final cellTypes = mutate(
        cellTypesJson(),
        r'$.levels[0].limit.side',
        und('cell-types.Q7'),
      );
      await seedFiles(db, inventedFiles(cellTypes: cellTypes));
      expect(
        (await levelOf(db, 'cell-types.LV1')).limit,
        const UndecidedLevel(),
      );
      await db.close();
    });
  });

  group('a second start', () {
    test('with the same files writes nothing: every row of every table, '
        'and its identifier, is as it was', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      await seedFiles(db, inventedFiles());
      final before = dumpOf(rawDatabase(dir));
      final (_, report) = await seedFiles(db, inventedFiles());
      expect(report.isEmpty, isTrue);
      expect(dumpOf(rawDatabase(dir)), before);
      await db.close();
      // Also after the file was closed and opened again.
      final again = await openIn(dir);
      final (_, third) = await seedFiles(again, inventedFiles());
      expect(third.isEmpty, isTrue);
      expect(dumpOf(rawDatabase(dir)), before);
      await again.close();
    });
  });

  group('what a new version of the application changes', () {
    test('the same version of a list with another body is written over in '
        'place; a new version is a new row beside the old one, which is '
        'kept and marked retired', () async {
      final db = await openIn(testFolder());
      await seedFiles(db, inventedFiles());
      final first = await definitionsOfModel(db, 'trial');

      final otherBody = mutate(
        fullModelJson(),
        r'$.lists[3].title',
        txt('Invented second checklist, other words'),
      );
      final (_, sameVersion) = await seedFiles(
        db,
        inventedFiles(
          models: {'trial.json': otherBody, 'mini.json': sealedModelJson()},
        ),
      );
      final second = await definitionsOfModel(db, 'trial');
      expect(second.keys, first.keys);
      for (final key in first.keys) {
        // In place: the same row.
        expect(second[key]!.id, first[key]!.id);
        expect(second[key]!.bodyJson, fileText(otherBody));
      }
      expect(sameVersion.inserted, 0);
      expect(sameVersion.updated, first.length);

      final newVersion = mutate(otherBody, r'$.lists[3].version', 2);
      await seedFiles(
        db,
        inventedFiles(
          models: {'trial.json': newVersion, 'mini.json': sealedModelJson()},
        ),
      );
      final third = await definitionsOfModel(db, 'trial');
      expect(third.keys, {...first.keys, ('trial.L4', '2')});
      final old = third[('trial.L4', '1')]!;
      expect(old.id, first[('trial.L4', '1')]!.id);
      expect(old.retired, isTrue);
      // The old version keeps the body it had.
      expect(old.bodyJson, fileText(otherBody));
      expect(third[('trial.L4', '2')]!.retired, isFalse);
      expect(third[('trial.L4', '2')]!.bodyJson, fileText(newVersion));
      await db.close();
    });

    test('a run in progress keeps the copy it started with when the same '
        'version of its list gets another body (default P26 of the plan: "a '
        'run in progress finishes on the version it started with"); it '
        'completes and matches its hash', () async {
      final db = await openIn(testFolder());
      final (content, _) = await seedFiles(db, inventedFiles());
      final trial = await modelOf(db, 'trial');
      final unit = await db.addUnit(
        NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
      );
      final definition = (await definitionsOfModel(
        db,
        'trial',
      ))[('trial.L1', '2')]!;
      final copies = frozenCopiesOf(
        content,
        await db.levels(),
        await db.cellTypes(),
      );
      final runId = await db.startRun(
        NewRun(
          unitId: unit,
          definitionId: definition.id,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: copies.cellTypesJson,
          appTextsJson: copies.appTextsJson,
        ),
      );
      final started = (await db.run(runId))!;
      final otherBody = mutate(
        fullModelJson(),
        r'$.lists[0].title',
        txt('Invented checklist, other words'),
      );
      await seedFiles(
        db,
        inventedFiles(
          models: {'trial.json': otherBody, 'mini.json': sealedModelJson()},
        ),
      );
      expect(
        (await db.definition(definition.id))!.bodyJson,
        fileText(otherBody),
      );
      final now = (await db.run(runId))!;
      expect(now.definitionJson, started.definitionJson);
      expect(now.definitionJson, definition.bodyJson);
      expect(
        decodeFrozenRun(now).model,
        content.models.singleWhere((m) => m.fileName == 'trial.json').loaded,
      );
      await db.saveStepState(runId, 'trial.R6', StepState.passed);
      await db.completeRun(runId);
      expect(await db.verifyRunHash(runId), isNull);
      await db.close();
    });

    test(
      'a model that the application no longer ships is kept, marked '
      'retired, with its lists; shipped again, it is current again',
      () async {
        final db = await openIn(testFolder());
        await seedFiles(db, inventedFiles());
        final mini = await modelOf(db, 'mini');
        await seedFiles(
          db,
          inventedFiles(models: {'trial.json': fullModelJson()}),
        );
        expect((await modelOf(db, 'mini')).retired, isTrue);
        expect(
          (await db.definitionsOf(mini.id)).every((d) => d.retired),
          isTrue,
        );
        await seedFiles(db, inventedFiles());
        expect((await modelOf(db, 'mini')).retired, isFalse);
        expect((await modelOf(db, 'mini')).id, mini.id);
        expect(
          (await db.definitionsOf(mini.id)).every((d) => !d.retired),
          isTrue,
        );
        await db.close();
      },
    );

    test('a number of cells or a hardware option that the model no longer '
        'allows is deleted when no unit uses it, and kept when a unit '
        'does', () async {
      final db = await openIn(testFolder());
      await seedFiles(db, inventedFiles());
      final trial = await modelOf(db, 'trial');
      await db.addUnit(
        NewUnit(
          modelId: trial.id,
          name: 'Invented unit',
          cellCount: 4,
          hardwareOptions: const {'trial.O2'},
        ),
      );
      // Written as rows: what the database does with them.
      final rows = shippedRowsOf(decodeShippedFiles(inventedFiles()));
      final changed = ShippedContentRows(
        models: [
          for (final m in rows.models)
            m.modelKey == 'trial'
                ? ShippedModelRow(
                    modelKey: m.modelKey,
                    name: m.name,
                    cellCounts: {3},
                    hardwareOptions: {'trial.O3'},
                  )
                : m,
        ],
        definitions: rows.definitions,
        cellTypes: rows.cellTypes,
        levels: rows.levels,
      );
      final report = await db.writeShippedContent(changed);
      final after = await modelOf(db, 'trial');
      // 2 and O1: no unit uses them, deleted. 4 and O2: a unit uses them.
      expect(after.cellCounts, {3, 4});
      expect(after.hardwareOptions, {'trial.O2', 'trial.O3'});
      expect(report.deleted, 2);
      expect(report.inserted, 2);
      await db.close();
    });

    test('a shipped level is written over unless the user edited it; an '
        'edited level keeps its edit; a level no longer shipped is kept, '
        'retired, with its edit', () async {
      final db = await openIn(testFolder());
      await seedFiles(db, inventedFiles());
      final lv5 = await levelOf(db, 'cell-types.LV5');
      final edit = BoundLevel(
        level: WarningLevel.info,
        side: LimitSide.high,
        numberRaisesLevel: true,
        value: ExactDecimal.parse('2.5'),
        unit: 'years',
      );
      await db.editLevel(
        lv5.id!,
        edit,
        shipped: await shippedAsStored(db, lv5.id!),
      );
      var cellTypes = mutate(
        cellTypesJson(),
        r'$.levels[0].limit.number',
        '6.5',
      );
      cellTypes = mutate(cellTypes, r'$.levels[4].limit.number', '4');
      await seedFiles(db, inventedFiles(cellTypes: cellTypes));
      expect(
        ((await levelOf(db, 'cell-types.LV1')).limit as BoundLevel).value,
        ExactDecimal.parse('6.5'),
      );
      final kept = await levelOf(db, 'cell-types.LV5');
      expect(kept.edited, isTrue);
      expect(kept.limit, edit);
      expect(kept.id, lv5.id);

      // LV5 no longer shipped: kept with its edit, retired.
      final withoutLv5 = mutate(cellTypesJson(), r'$.levels', [
        for (final l in (cellTypesJson()['levels']! as List).take(4)) l,
      ]);
      await seedFiles(db, inventedFiles(cellTypes: withoutLv5));
      final retired = await levelOf(db, 'cell-types.LV5');
      expect(retired.retired, isTrue);
      expect(retired.edited, isTrue);
      expect(retired.limit, edit);
      await db.close();
    });
  });

  group('one transaction', () {
    test('a seeding that fails half way keeps nothing of itself', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      await seedFiles(db, inventedFiles());
      final before = dumpOf(rawDatabase(dir));
      final rows = shippedRowsOf(
        decodeShippedFiles(
          inventedFiles(
            cellTypes: mutate(cellTypesJson(), r'$.version', 9),
            models: {
              'trial.json': mutate(fullModelJson(), r'$.lists[0].version', 7),
            },
          ),
        ),
      );
      // A level of a cell type that is not shipped, written last: the
      // models, the lists and the cell types are written first.
      final broken = ShippedContentRows(
        models: rows.models,
        definitions: rows.definitions,
        cellTypes: rows.cellTypes,
        levels: [
          ...rows.levels,
          const ShippedLevelRow(
            levelKey: 'cell-types.LV9',
            scope: LevelScope.type,
            cellTypeKey: 'cell-types.CT9',
            quantity: 'millivoltsInAir',
            limit: UndecidedLevel(),
          ),
        ],
      );
      await expectLater(db.writeShippedContent(broken), throwsArgumentError);
      expect(dumpOf(rawDatabase(dir)), before);
      await db.close();
    });

    test('a model of the user that holds the key of a shipped model stops '
        'the seeding, and nothing is written', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      await db.addModel(
        NewModel(
          modelKey: 'trial',
          name: 'Invented model of the user',
          origin: Origin.created,
          cellCounts: {3},
        ),
      );
      final before = dumpOf(rawDatabase(dir));
      await expectLater(seedFiles(db, inventedFiles()), throwsStateError);
      expect(dumpOf(rawDatabase(dir)), before);
      await db.close();
    });

    test('a list that a run points to cannot change its kind without a new '
        'version: the seeding is refused whole', () async {
      final dir = testFolder();
      final db = await openIn(dir);
      final (content, _) = await seedFiles(db, inventedFiles());
      final trial = await modelOf(db, 'trial');
      final unit = await db.addUnit(
        NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
      );
      final copies = frozenCopiesOf(
        content,
        await db.levels(),
        await db.cellTypes(),
      );
      await db.startRun(
        NewRun(
          unitId: unit,
          definitionId: (await definitionsOfModel(
            db,
            'trial',
          ))[('trial.L4', '1')]!.id,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: copies.cellTypesJson,
          appTextsJson: copies.appTextsJson,
        ),
      );
      final before = dumpOf(rawDatabase(dir));
      final reminder = mutate(fullModelJson(), r'$.lists[3]', {
        ...(fullModelJson()['lists']! as List)[3] as Map<String, Object?>,
        'kind': 'reminder',
        'shownAfter': ['trial.L1'],
      });
      // The rows only: whether the invented file is a valid reminder is not
      // the question here.
      final rows = shippedRowsOf(decodeShippedFiles(inventedFiles()));
      final changed = ShippedContentRows(
        models: rows.models,
        definitions: [
          for (final d in rows.definitions)
            d.definitionKey == 'trial.L4'
                ? ShippedDefinitionRow(
                    modelKey: d.modelKey,
                    definitionKey: d.definitionKey,
                    version: d.version,
                    kind: DefinitionKind.reminder,
                    bodyJson: fileText(reminder),
                  )
                : d,
        ],
        cellTypes: rows.cellTypes,
        levels: rows.levels,
      );
      await expectLater(
        db.writeShippedContent(changed),
        throwsA(
          isA<ConstraintViolationException>().having(
            (e) => e.kind,
            'kind',
            ConstraintKind.rule,
          ),
        ),
      );
      expect(dumpOf(rawDatabase(dir)), before);
      await db.close();
    });
  });

  group('the shipped files', () {
    test('a file that the decoder refuses stops the seeding with a failure '
        'that names the file and its first errors', () {
      final broken = mutate(fullModelJson(), r'$.lists[0].version', '2');
      expect(
        () => decodeShippedFiles(inventedFiles(models: {'trial.json': broken})),
        throwsA(
          isA<ShippedFilesException>()
              .having((e) => e.problem, 'problem', ShippedFilesProblem.refused)
              .having((e) => e.fileName, 'file', 'trial.json')
              .having((e) => e.errors, 'errors', isNotEmpty)
              .having((e) => e.errors.first.path, 'path', r'$.lists[0].version')
              .having((e) => '$e', 'text', contains('trial.json')),
        ),
      );
    });

    test('the cell types file, the application texts file, what one names '
        'in the other, a file that is not UTF-8, one that starts with a '
        'byte order mark, and two files of one model', () {
      ShippedFilesException failure(List<ShippedFile> files) {
        try {
          decodeShippedFiles(files);
        } on ShippedFilesException catch (e) {
          return e;
        }
        fail('accepted');
      }

      final files = inventedFiles();
      expect(
        failure(files.where((f) => f.name != cellTypesFileName).toList())
            .problem,
        ShippedFilesProblem.noCellTypesFile,
      );
      expect(
        failure(files.where((f) => f.name != appTextsFileName).toList())
            .problem,
        ShippedFilesProblem.noApplicationTextsFile,
      );
      final refusedCellTypes = failure(
        inventedFiles(cellTypes: mutate(cellTypesJson(), r'$.version', '1')),
      );
      expect(refusedCellTypes.fileName, cellTypesFileName);
      expect(refusedCellTypes.problem, ShippedFilesProblem.refused);
      final refusedTexts = failure(
        inventedFiles(appTexts: mutate(appTextsJson(), r'$.version', '1')),
      );
      expect(refusedTexts.fileName, appTextsFileName);
      // The worksheet definition shows a text the texts file does not hold.
      final missingText = failure(
        inventedFiles(
          appTexts: mutate(appTextsJson(), r'$.texts', [
            (appTextsJson()['texts']! as List)[1],
            (appTextsJson()['texts']! as List)[2],
          ]),
        ),
      );
      expect(missingText.fileName, cellTypesFileName);
      expect(missingText.errors, isNotEmpty);
      final notUtf8 = failure([
        ...files,
        const ShippedFile('bad.json', [0xC3, 0x28]),
      ]);
      expect(notUtf8.problem, ShippedFilesProblem.notUtf8);
      expect(notUtf8.fileName, 'bad.json');
      final marked = failure([
        ...files.where((f) => f.name != 'mini.json'),
        ShippedFile('mini.json', [
          0xEF,
          0xBB,
          0xBF,
          ...files.singleWhere((f) => f.name == 'mini.json').bytes,
        ]),
      ]);
      expect(marked.problem, ShippedFilesProblem.refused);
      expect(marked.fileName, 'mini.json');
      final twice = failure([
        ...files,
        ShippedFile('trial-copy.json', files.last.bytes),
      ]);
      expect(twice.problem, ShippedFilesProblem.sameModelTwice);
      expect(
        ShippedFilesException(
          ShippedFilesProblem.refused,
          errors: List.filled(9, refusedCellTypes.errors.first),
        ).errors,
        hasLength(keptErrors),
      );
    });
  });

  test('CHK-37 "An aborted checklist is kept in the history and is immutable '
      'like a completed one." A closed run is read from its own row: after '
      'every shipped file changed, the database was seeded again and a '
      'level was edited, it decodes through the one entry point to the '
      'model, the levels and the texts it started with, and matches its '
      'hash', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final (content, _) = await seedFiles(db, inventedFiles());
    // A level edited by the user before the run starts: the run is judged
    // with it.
    final lv1 = await levelOf(db, 'cell-types.LV1');
    // Only its number changes (decision D40 (i)): the warning level, the side
    // and the edge are those of the invented LV1.
    await db.editLevel(
      lv1.id!,
      BoundLevel(
        level: WarningLevel.info,
        side: LimitSide.low,
        numberRaisesLevel: false,
        value: ExactDecimal.parse('8.25'),
        unit: 'mV',
      ),
      shipped: await shippedAsStored(db, lv1.id!),
    );
    final trial = await modelOf(db, 'trial');
    final unit = await db.addUnit(
      NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
    );
    final definition = (await definitionsOfModel(
      db,
      'trial',
    ))[('trial.L1', '2')]!;
    final copies = frozenCopiesOf(
      content,
      await db.currentLevels(),
      await db.cellTypes(),
    );
    final starter = RunStarter(database: db, content: content);
    final runIds = <int>[];
    for (final aborted in [false, true]) {
      // The one way the application starts a run.
      final runId = await starter.start(
        unitId: unit,
        definitionId: definition.id,
        date: CalendarDate(2026, 1, 2),
        origin: RunOrigin.app,
      );
      expect((await db.run(runId))!.cellTypesJson, copies.cellTypesJson);
      await db.saveStepState(runId, 'trial.R6', StepState.passed);
      await db.saveValue(
        runId,
        'trial.R6',
        'trial.V2',
        number: ExactDecimal.parse('3.75'),
      );
      if (aborted) {
        await db.abortRun(runId, reason: 'Invented reason');
      } else {
        await db.completeRun(runId);
      }
      runIds.add(runId);
    }
    // What the runs started with.
    final startedModel = content.models
        .singleWhere((m) => m.fileName == 'trial.json')
        .loaded;
    final startedCellTypes = decodeCellTypesFileText(copies.cellTypesJson)
        .file!;
    final startedLevel = startedCellTypes.levels.first;
    expect(startedLevel.id, 'cell-types.LV1');
    final startedLimit = startedLevel.limit as format.BoundLimit;
    // The edit is in the copy, and marked as the user's.
    expect(startedLimit.number, Known(ExactDecimal.parse('8.25')));
    expect(startedLimit.sources, const [
      format.SourceRef(format.SourceKind.user),
    ]);
    expect(startedCellTypes.levels.skip(1), content.cellTypes.levels.skip(1));
    final startedRows = [for (final id in runIds) (await db.run(id))!];

    // Every shipped file changes: another body for the same list...
    var model = mutate(
      fullModelJson(),
      r'$.lists[0].title',
      txt('Invented checklist, other words'),
    );
    var cellTypes = mutate(cellTypesJson(), r'$.levels[0].limit.number', '6.5');
    cellTypes = mutate(cellTypes, r'$.generalRules[0].value.number', '19');
    cellTypes = mutate(cellTypes, r'$.version', 4);
    final appTexts = mutate(
      mutate(
        appTextsJson(),
        r'$.texts[0].text',
        txt('Other invented warning at {limit}.'),
      ),
      r'$.version',
      5,
    );
    await seedFiles(
      db,
      inventedFiles(
        cellTypes: cellTypes,
        appTexts: appTexts,
        models: {'trial.json': model, 'mini.json': sealedModelJson()},
      ),
    );
    expect((await db.definition(definition.id))!.bodyJson, fileText(model));
    // ... then a new version of it.
    model = mutate(model, r'$.lists[0].version', 3);
    await seedFiles(
      db,
      inventedFiles(
        cellTypes: cellTypes,
        appTexts: appTexts,
        models: {'trial.json': model, 'mini.json': sealedModelJson()},
      ),
    );
    // Then the list of the runs is no longer shipped (with the reminder
    // shown after it and the worksheets its rows fill), then their model,
    // then the worksheet definition changes (review of part b, seeding, R1).
    final withoutTheList = mutate(
      mutate(model, r'$.lists', (model['lists']! as List).skip(2).toList()),
      r'$.worksheets',
      <Object?>[],
    );
    await seedFiles(
      db,
      inventedFiles(
        cellTypes: cellTypes,
        appTexts: appTexts,
        models: {'trial.json': withoutTheList, 'mini.json': sealedModelJson()},
      ),
    );
    expect((await db.definition(definition.id))!.retired, isTrue);
    await seedFiles(
      db,
      inventedFiles(
        cellTypes: cellTypes,
        appTexts: appTexts,
        models: {'mini.json': sealedModelJson()},
      ),
    );
    expect((await modelOf(db, 'trial')).retired, isTrue);
    cellTypes = mutate(
      cellTypes,
      r'$.worksheetDefinitions[0].parts[1].shown.decimals',
      2,
    );
    final (latest, _) = await seedFiles(
      db,
      inventedFiles(
        cellTypes: cellTypes,
        appTexts: appTexts,
        models: {'mini.json': sealedModelJson()},
      ),
    );
    expect(latest.cellTypes.definitions, isNot(content.cellTypes.definitions));
    // And the user edits another level.
    final lv5 = await levelOf(db, 'cell-types.LV5');
    await db.editLevel(
      lv5.id!,
      BoundLevel(
        level: WarningLevel.info,
        side: LimitSide.high,
        numberRaisesLevel: true,
        value: ExactDecimal.parse('1'),
        unit: 'years',
      ),
      shipped: await shippedAsStored(db, lv5.id!),
    );

    for (final (i, id) in runIds.indexed) {
      final row = (await db.run(id))!;
      expect(row, startedRows[i]);
      final frozen = decodeFrozenRun(row);
      expect(frozen.model, startedModel);
      expect(frozen.list, startedModel.file.lists.first);
      expect(frozen.cellTypes, startedCellTypes);
      expect(frozen.appTexts, content.appTexts);
      expect(await db.verifyRunHash(id), isNull);
    }
    final report = await db.verifyClosedRunHashes();
    expect(report.checkedRuns, 2);
    expect(report.mismatches, isEmpty);
    await db.close();
  });

  test('a run whose frozen copies cannot be read is reported, never read '
      'otherwise', () async {
    final db = await openIn(testFolder());
    final (content, _) = await seedFiles(db, inventedFiles());
    final trial = await modelOf(db, 'trial');
    final unit = await db.addUnit(
      NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
    );
    final definition = (await definitionsOfModel(
      db,
      'trial',
    ))[('trial.L1', '2')]!;
    Future<RunRow> started(String cellTypes, String appTexts) async {
      final open = await db.runInProgress();
      if (open != null) await db.cancelRun(open.id);
      final id = await db.startRun(
        NewRun(
          unitId: unit,
          definitionId: definition.id,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
          cellTypesJson: cellTypes,
          appTextsJson: appTexts,
        ),
      );
      return (await db.run(id))!;
    }

    final copies = frozenCopiesOf(
      content,
      await db.levels(),
      await db.cellTypes(),
    );
    for (final (cellTypes, appTexts) in [
      ('[]', copies.appTextsJson),
      (copies.cellTypesJson, '[]'),
      // A cell types file whose worksheet shows a text that the frozen
      // texts file does not hold.
      (
        copies.cellTypesJson,
        fileText(
          mutate(appTextsJson(), r'$.texts', [
            (appTextsJson()['texts']! as List)[1],
          ]),
        ),
      ),
      // A texts file that the model file names texts of, missing them.
      (
        fileText(
          mutate(cellTypesJson(), r'$.worksheetDefinitions[0].shows', [
            'app-texts.TX2',
          ]),
        ),
        fileText(
          mutate(appTextsJson(), r'$.texts', [
            (appTextsJson()['texts']! as List)[1],
          ]),
        ),
      ),
    ]) {
      final run = await started(cellTypes, appTexts);
      expect(
        () => decodeFrozenRun(run),
        throwsA(
          isA<FrozenRunException>()
              .having((e) => e.runId, 'run', run.id)
              .having((e) => '$e', 'text', contains('${run.id}')),
        ),
      );
    }
    await db.close();
  });

  test('seeding the invented files over a copy of the kept file of version '
      '1 keeps every closed run of it matching its '
      'hash, and keeps what it does not ship', () async {
    final dir = testFolder();
    File('test/data/db/kept/closed_runs_v1.sqlite')
        .copySync('${dir.path}/universal_ccr_checklist.sqlite');
    final db = await openIn(dir);
    final before = await db.verifyClosedRunHashes();
    expect(before.checkedRuns, 4);
    expect(before.mismatches, isEmpty);
    final oldModels = await db.models();
    await seedFiles(db, inventedFiles());
    final after = await db.verifyClosedRunHashes();
    expect(after.checkedRuns, 4);
    expect(after.mismatches, isEmpty);
    // The shipped model of the kept file is not shipped by these files: it
    // is kept, retired, with its definition that the run in progress runs.
    for (final old in oldModels) {
      final now = await db.model(old.id);
      expect(now, isNotNull);
      expect(now!.retired, old.origin == Origin.shipped);
    }
    final open = await db.runInProgress();
    expect(open, isNotNull);
    expect((await db.definition(open!.definitionId))!.retired, isTrue);
    await db.completeRun(open.id);
    expect((await db.verifyClosedRunHashes()).mismatches, isEmpty);
    await db.close();
  });
}
