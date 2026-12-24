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

// The catalogue of what the application ships, read from the database
// (docs/step-7/seeding.md, "What the home screen reads"). Every file is an
// invented TEST FIXTURE (test/data/format/fixtures.dart).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart' hide seed;
import '../seeding/support.dart';

Future<(LocalDatabase, CatalogueRepository)> _seeded(
  List<ShippedFile> files, {
  Directory? folder,
}) async {
  final db = await openIn(folder ?? testFolder());
  final content = decodeShippedFiles(files);
  await seedShippedContent(db, content);
  return (
    db,
    DatabaseCatalogueRepository(
      database: db,
      cellTypes: content.cellTypes,
      appTexts: content.appTexts,
    ),
  );
}

void main() {
  test(
    'the notice of a draft unless the model, the cell types and the '
    'application texts files are all sealed (review of part b, start-up 1): '
    'over sealed shared files, a sealed model has none, a model whose own '
    'sheet is a draft has it; over a draft shared file, a sealed model has '
    'it (a shipped file that names no sheet is refused by the decoder)',
    () async {
      Future<bool> notice(
        Map<String, Object?> model, {
        bool cellTypesSealed = true,
        bool textsSealed = true,
      }) async {
        final (db, catalogue) = await _seeded(
          inventedFiles(
            cellTypes: decidedCellTypesJson(sealed: cellTypesSealed),
            appTexts: decidedAppTextsJson(sealed: textsSealed),
            models: {'mini.json': model},
          ),
        );
        final listed = (await catalogue.shippedModels()).single;
        await db.close();
        return listed.showsDraftNotice;
      }

      expect(await notice(sealedModelJson()), isFalse);
      expect(
        await notice(
          mutate(sealedModelJson(), r'$.sheet', draftSheet('mini.md')),
        ),
        isTrue,
      );
      expect(
        () => decodeShippedFiles(
          inventedFiles(
            models: {'mini.json': sealedModelJson()..remove('sheet')},
          ),
        ),
        throwsA(isA<ShippedFilesException>()),
      );
      expect(await notice(sealedModelJson(), cellTypesSealed: false), isTrue);
      expect(await notice(sealedModelJson(), textsSealed: false), isTrue);
    },
  );

  test(
    'MOD-01b "Checklists are attached to a model.": each shipped model, '
    'by its identifier, with its lists in the order of its file, their '
    'titles and kinds as the file gives them, and the state of its sheet',
    () async {
      final (db, catalogue) = await _seeded(inventedFiles());
      final models = await catalogue.shippedModels();
      expect(models.map((m) => m.modelKey), ['mini', 'trial']);
      final mini = models.first;
      expect(mini.sheet, SheetStatus.sealed);
      // A sealed model over a draft cell types file and a draft texts file:
      // not validated (review of part b, start-up 1).
      expect(mini.showsDraftNotice, isTrue);
      expect(mini.defaultLanguage, 'en');
      final trial = models.last;
      expect(trial.sheet, SheetStatus.draft);
      expect(trial.showsDraftNotice, isTrue);
      expect(
        trial.name,
        Known(
          LocalizedText({
            'en': 'Invented rebreather',
            'fr': 'Recycleur inventé',
          }),
        ),
      );
      expect(trial.lists.map((l) => l.listKey), [
        'trial.L1',
        'trial.L2',
        'trial.L3',
        'trial.L4',
      ]);
      expect(trial.lists.first.kind, const Known(ListKind.checklist));
      expect(trial.lists[1].kind, const Known(ListKind.reminder));
      expect(trial.lists[2].title, const Undecided<LocalizedText>('trial.Q22'));
      expect(trial.lists[2].kind, const Undecided<ListKind>('trial.Q22'));
      final stored = {
        for (final d in await db.definitionsOf(
          (await db.models()).singleWhere((m) => m.modelKey == 'trial').id,
        ))
          d.definitionKey: d.id,
      };
      expect(
        trial.lists.map((l) => l.definitionId),
        trial.lists.map((l) => stored[l.listKey]),
      );
      await db.close();
    },
  );

  test('what is retired, an older version, and the models of the user are '
      'not listed', () async {
    final (db, catalogue) = await _seeded(inventedFiles());
    await db.addModel(
      NewModel(
        modelKey: 'invented-user-model',
        name: 'Invented model of the user',
        origin: Origin.created,
        cellCounts: {3},
      ),
    );
    final content = decodeShippedFiles(
      inventedFiles(
        models: {
          'trial.json': mutate(fullModelJson(), r'$.lists[3].version', 2),
        },
      ),
    );
    await seedShippedContent(db, content);
    final models = await catalogue.shippedModels();
    expect(models.map((m) => m.modelKey), ['trial']);
    final lists = models.single.lists;
    expect(lists.map((l) => l.listKey), [
      'trial.L1',
      'trial.L2',
      'trial.L3',
      'trial.L4',
    ]);
    final l4 = (await db.definitionsOf(
      (await db.models()).singleWhere((m) => m.modelKey == 'trial').id,
    )).singleWhere((d) => d.definitionKey == 'trial.L4' && d.version == '2');
    expect(lists.last.definitionId, l4.id);
    await db.close();
  });

  test(
    'a model marked retired is not listed, whatever its lists say',
    () async {
      final dir = testFolder();
      final (db, catalogue) = await _seeded(inventedFiles(), folder: dir);
      final tool = raw.sqlite3.open(databaseFile(dir).path);
      addTearDown(tool.close);
      tool.execute("UPDATE models SET retired = 1 WHERE model_key = 'mini'");
      expect((await catalogue.shippedModels()).map((m) => m.modelKey), [
        'trial',
      ]);
      await db.close();
    },
  );

  test('a stored list that cannot be read back, or that its body does not '
      'hold, is a failure, never a list shown otherwise', () async {
    final (db, catalogue) = await _seeded(inventedFiles());
    final mini = (await db.models()).singleWhere((m) => m.modelKey == 'mini');
    final definition = (await db.definitionsOf(mini.id)).single;
    // The rows only: a body that no longer holds the list.
    final rows = shippedRowsOf(decodeShippedFiles(inventedFiles()));
    await db.writeShippedContent(
      ShippedContentRows(
        models: rows.models,
        definitions: [
          for (final d in rows.definitions)
            d.definitionKey == definition.definitionKey
                ? ShippedDefinitionRow(
                    modelKey: d.modelKey,
                    definitionKey: d.definitionKey,
                    version: d.version,
                    kind: d.kind,
                    bodyJson: fileText(
                      mutate(sealedModelJson(), r'$.lists[0].id', 'mini.L2'),
                    ),
                  )
                : d,
        ],
        cellTypes: rows.cellTypes,
        levels: rows.levels,
      ),
    );
    await expectLater(
      catalogue.shippedModels(),
      throwsA(
        isA<CatalogueException>()
            .having((e) => e.definitionId, 'definition', definition.id)
            .having((e) => '$e', 'text', contains('${definition.id}')),
      ),
    );
    await db.writeShippedContent(
      ShippedContentRows(
        models: rows.models,
        definitions: [
          for (final d in rows.definitions)
            d.definitionKey == definition.definitionKey
                ? ShippedDefinitionRow(
                    modelKey: d.modelKey,
                    definitionKey: d.definitionKey,
                    version: d.version,
                    kind: d.kind,
                    bodyJson: '{"invented": "not a model file"}',
                  )
                : d,
        ],
        cellTypes: rows.cellTypes,
        levels: rows.levels,
      ),
    );
    await expectLater(
      catalogue.shippedModels(),
      throwsA(isA<CatalogueException>()),
    );
    await db.close();
  });
  test('the catalogue carries, for each shipped model, its stored '
      'identifier, the numbers of cells it allows and the one of a new unit, '
      'and its hardware options with their names, in the order of its file: '
      'what the screen that creates a unit needs; a unit created from them '
      'is accepted; a model whose numbers of cells are undecided allows '
      'none', () async {
    final (db, catalogue) = await _seeded(inventedFiles());
    addTearDown(db.close);
    final trial = (await catalogue.shippedModels()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    final stored = (await db.models()).singleWhere(
      (m) => m.modelKey == 'trial',
    );
    expect(trial.modelId, stored.id);
    expect(trial.cellsAllowed, [2, 4]);
    expect(trial.cellsByDefault, 2);
    expect(
      [for (final o in trial.hardwareOptions) o.id],
      ['trial.O1', 'trial.O2'],
    );
    expect(trial.hardwareOptions.first.name, isA<Known<LocalizedText>>());
    expect(trial.hardwareOptions.last.name, isA<Undecided<LocalizedText>>());
    for (final count in trial.cellsAllowed) {
      await db.addUnit(
        NewUnit(
          modelId: trial.modelId!,
          name: 'Invented unit of $count',
          cellCount: count,
          hardwareOptions: {for (final o in trial.hardwareOptions) o.id},
        ),
      );
    }
    expect(await db.units(), hasLength(2));

    final (undecidedDb, undecided) = await _seeded(
      inventedFiles(
        models: {
          'trial.json': mutate(
            fullModelJson(),
            r'$.model.cellsAllowed',
            und('trial.Q31'),
          ),
        },
      ),
    );
    addTearDown(undecidedDb.close);
    expect((await undecided.shippedModels()).single.cellsAllowed, isEmpty);
  });
}
