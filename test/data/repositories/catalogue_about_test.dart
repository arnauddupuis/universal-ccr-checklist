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

// What the catalogue gives for the "About" tab of a list
// (`CatalogueRepository.about`, decision D86 (c)), read from a database
// seeded with the shipped files: our own version of the list, and each
// document it was made from with its revision, or none printed, or left
// open by its sheet. On the INVENTED files of test/data/format/fixtures.dart
// (TEST FIXTURES) and on the SHIPPED Sidewinder list, whose expectation is
// read from assets/checklists/sidewinder.json by a reader of its own
// (test/ui/about/about_fixtures.dart), never by the code of the application.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../../ui/about/about_fixtures.dart';
import '../db/support.dart' hide seed;
import '../seeding/support.dart';

/// PRE-22b, REQUIREMENTS.md line 223.
const String _pre22b =
    'PRE-22b, REQUIREMENTS.md line 223: "The version is only shown in an '
    '"About" or "Info" tab of the checklist."';

/// PRE-23, REQUIREMENTS.md line 223.
const String _pre23 =
    'PRE-23, REQUIREMENTS.md line 223: "That tab also names the '
    'manufacturer\'s document and revision the checklist was made from."';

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

/// The stored number of the list [listKey] of the model [modelKey].
Future<int> _definitionOf(
  LocalDatabase db,
  String modelKey,
  String listKey,
) async {
  final model = (await db.models()).singleWhere((m) => m.modelKey == modelKey);
  return (await db.definitionsOf(model.id))
      .lastWhere((d) => d.definitionKey == listKey && !d.retired)
      .id;
}

void main() {
  test('$_pre22b $_pre23 On an INVENTED file: our own version of the list, '
      'and EACH document of its "madeFrom", in that order, with its own '
      'revision: a revision, none printed, or not decided; a document whose '
      'name is not decided; a list that names one document gets that one '
      'only; a list that names none gets none', () async {
    final (db, catalogue) = await _seeded(inventedFiles());
    addTearDown(db.close);

    final l1 = (await catalogue.about(
      await _definitionOf(db, 'trial', 'trial.L1'),
    ))!;
    expect(l1.listKey, 'trial.L1');
    // The key "version" of trial.L1 in the fixture.
    expect(l1.version, 2);
    expect(
      l1.title,
      Known(
        LocalizedText({'en': 'Invented checklist', 'fr': 'Liste inventée'}),
      ),
    );
    expect(l1.kind, const Known(ListKind.checklist));
    expect(l1.defaultLanguage, 'en');
    expect(l1.showsDraftNotice, isTrue);
    expect([for (final s in l1.sources) s.key], ['KEYA', 'KEYB', 'KEYC']);
    expect(
      l1.sources[0].document,
      Known(LocalizedText({'en': 'Invented form A'})),
    );
    expect(
      l1.sources[0].revision,
      Known<LocalizedText?>(LocalizedText({'en': 'Invented revision 7'})),
    );
    expect(l1.sources[1].document, const Undecided<LocalizedText>('trial.Q1'));
    // "nonePrinted": a known null, never an empty text, never undecided.
    expect(l1.sources[1].revision, const Known<LocalizedText?>(null));
    expect(
      l1.sources[2].document,
      Known(LocalizedText({'en': 'Invented manual'})),
    );
    expect(
      l1.sources[2].revision,
      const Undecided<LocalizedText?>('trial.Q15'),
    );

    final l2 = (await catalogue.about(
      await _definitionOf(db, 'trial', 'trial.L2'),
    ))!;
    expect(l2.version, 1);
    expect([for (final s in l2.sources) s.key], ['KEYA']);
    expect(l2.kind, const Known(ListKind.reminder));

    final l3 = (await catalogue.about(
      await _definitionOf(db, 'trial', 'trial.L3'),
    ))!;
    expect(l3.sources, isEmpty);
    expect(l3.title, const Undecided<LocalizedText>('trial.Q22'));

    final mini = (await catalogue.about(
      await _definitionOf(db, 'mini', 'mini.L1'),
    ))!;
    expect([for (final s in mini.sources) s.key], ['MINI']);
  });

  test('$_pre22b The tab is given for a shipped list that is not retired '
      'only, as the home screen lists them: none for a number that is no '
      'list, for an older version, for a retired model, nor for a list of '
      'the user', () async {
    final dir = testFolder();
    final (db, catalogue) = await _seeded(inventedFiles(), folder: dir);
    addTearDown(db.close);
    expect(await catalogue.about(987654), isNull);

    final mini = await _definitionOf(db, 'mini', 'mini.L1');
    expect(await catalogue.about(mini), isNotNull);
    final tool = raw.sqlite3.open(databaseFile(dir).path);
    addTearDown(tool.close);
    tool.execute("UPDATE models SET retired = 1 WHERE model_key = 'mini'");
    expect(await catalogue.about(mini), isNull);

    final older = await _definitionOf(db, 'trial', 'trial.L4');
    await seedShippedContent(
      db,
      decodeShippedFiles(
        inventedFiles(
          models: {
            'trial.json': mutate(fullModelJson(), r'$.lists[3].version', 2),
          },
        ),
      ),
    );
    expect(await catalogue.about(older), isNull);
    final newer = await _definitionOf(db, 'trial', 'trial.L4');
    expect(newer, isNot(older));
    expect((await catalogue.about(newer))!.version, 2);

    final userModel = await db.addModel(
      NewModel(
        modelKey: 'invented-user-model',
        name: 'Invented model of the user',
        origin: Origin.created,
        cellCounts: {3},
      ),
    );
    final user = await db.addDefinition(
      NewDefinition(
        modelId: userModel,
        definitionKey: 'invented-user-model.L1',
        version: '1',
        kind: DefinitionKind.checklist,
        origin: Origin.created,
        bodyJson: (await db.definition(newer))!.bodyJson,
      ),
    );
    expect(await catalogue.about(user), isNull);
  });

  test('a list whose stored body no longer holds it is a failure, never a '
      'tab of another list', () async {
    final (db, catalogue) = await _seeded(inventedFiles());
    addTearDown(db.close);
    final mini = (await db.models()).singleWhere((m) => m.modelKey == 'mini');
    final definition = (await db.definitionsOf(mini.id)).single;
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
      catalogue.about(definition.id),
      throwsA(
        isA<CatalogueException>().having(
          (e) => e.definitionId,
          'definition',
          definition.id,
        ),
      ),
    );
  });

  test('$_pre22b $_pre23 On the SHIPPED Sidewinder list: the version and '
      'each document with its revision, or the mark that it prints none, as '
      'assets/checklists/sidewinder.json holds them (read by a reader of '
      'its own)', () async {
    final expected = readExpectedAbout('sidewinder.json');
    expect(expected, isNotEmpty);
    final (db, catalogue) = await _seeded(shippedFilesOnDisk());
    addTearDown(db.close);
    for (final list in expected) {
      final about = (await catalogue.about(
        await _definitionOf(db, 'sidewinder', list.listId),
      ))!;
      expect(about.listKey, list.listId);
      expect(about.version, list.version, reason: list.listId);
      expect(about.title.valueOrNull?.entries['en'], list.title);
      expect(about.showsDraftNotice, list.draft);
      expect(about.sources, hasLength(list.documents.length));
      for (final (i, document) in list.documents.indexed) {
        final source = about.sources[i];
        expect(source.document.valueOrNull?.entries['en'], document.name);
        if (document.nonePrinted) {
          expect(source.revision, const Known<LocalizedText?>(null));
        } else if (document.revisionUndecided) {
          expect(source.revision, isA<Undecided<LocalizedText?>>());
        } else {
          expect(source.revision.valueOrNull?.entries['en'], document.revision);
        }
      }
    }
  });
}
