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

/// Helpers of the tests of the seeding. Every file here is a TEST FIXTURE,
/// invented: the invented files of test/data/format/fixtures.dart, whose
/// numbers and texts are none of a real rebreather, cell or checklist.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../format/fixtures.dart';

export '../format/fixtures.dart';

/// The text of an invented file, written as the generator writes one: two
/// spaces of indent, a line feed at the end.
String fileText(Map<String, Object?> json) =>
    '${const JsonEncoder.withIndent('  ').convert(json)}\n';

/// The invented shipped files: the cell types file, the application texts
/// file and [models], by file name.
List<ShippedFile> inventedFiles({
  Map<String, Object?>? cellTypes,
  Map<String, Object?>? appTexts,
  Map<String, Map<String, Object?>>? models,
}) => [
  ShippedFile(
    cellTypesFileName,
    utf8.encode(fileText(cellTypes ?? cellTypesJson())),
  ),
  ShippedFile(
    appTextsFileName,
    utf8.encode(fileText(appTexts ?? appTextsJson())),
  ),
  for (final MapEntry(:key, :value)
      in (models ??
              {'trial.json': fullModelJson(), 'mini.json': sealedModelJson()})
          .entries)
    ShippedFile(key, utf8.encode(fileText(value))),
];

/// A cell types file with nothing undecided, INVENTED, in the state
/// [sealed] or draft: one cell type, no level, no worksheet definition, no
/// general rule.
Map<String, Object?> decidedCellTypesJson({required bool sealed}) => {
  ...head(
    'cellTypes',
    sheet: sealed ? sealedSheet('cell-types.md') : draftSheet('cell-types.md'),
  ),
  'version': 1,
  'cellTypes': [
    {
      'id': 'cell-types.CT1',
      'name': txt('Invented galvanic type'),
      'kind': 'galvanic',
    },
  ],
  'levels': <Object?>[],
  'worksheetDefinitions': <Object?>[],
  'generalRules': <Object?>[],
};

/// An application texts file with nothing undecided, INVENTED, in the state
/// [sealed] or draft.
Map<String, Object?> decidedAppTextsJson({required bool sealed}) => {
  ...head(
    'appTexts',
    sheet: sealed ? sealedSheet('app-texts.md') : draftSheet('app-texts.md'),
  ),
  'version': 1,
  'texts': [
    {'id': 'app-texts.TX1', 'text': txt('Invented notice.')},
  ],
};

/// Shipped files read from a list given by the test.
class GivenShippedFiles implements ShippedFileSource {
  /// The files [files].
  GivenShippedFiles(this.files);

  /// The files it gives.
  List<ShippedFile> files;

  @override
  Future<List<ShippedFile>> read() async => files;
}

/// A raw connection to the database file of [dir], closed when the test
/// ends.
raw.Database rawDatabase(Directory dir) {
  final db = raw.sqlite3.open('${dir.path}/$databaseFileName');
  addTearDown(db.close);
  return db;
}

/// Every row of every table of [db], in the order of the rows, as text: two
/// equal dumps hold the same rows with the same identifiers.
String dumpOf(raw.Database db) => [
  for (final t in [
    for (final r in db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    ))
      r['name'] as String,
  ])
    ...db.select('SELECT * FROM "$t" ORDER BY rowid').map((r) => '$t $r'),
].join('\n');
