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

// The fixtures of the "About" tab of a list (decision D86 (c)): INVENTED
// tabs, the tab of the SHIPPED Sidewinder list as the decoder reads it from
// assets/checklists/, and a reader of its own of that file, which gives what
// a test expects without the code of the application (no decoder, no
// repository, no screen).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/navigation/routes/about_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';

/// TEST FIXTURE, INVENTED: the tab of the list 1 of [inventedCatalogue]: a
/// draft; two documents, one with a revision and one whose revision is
/// "none printed"; then a document whose name and revision are not
/// decided. The long words try the room of the screen.
ListAbout inventedTwoDocumentsAbout({int version = inventedListVersion}) =>
    ListAbout(
      definitionId: 1,
      listKey: 'invented-draft.L1',
      title: Known(
        LocalizedText({'en': 'Invented checklist', 'fr': 'Liste inventée'}),
      ),
      kind: const Known(ListKind.checklist),
      defaultLanguage: 'en',
      showsDraftNotice: true,
      version: version,
      sources: [
        SourceDocument(
          key: 'INVA',
          document: Known(
            LocalizedText({
              'en':
                  'Invented predive checklist of an invented rebreather, '
                  'adapted from an invented instructor',
            }),
          ),
          revision: Known(
            LocalizedText({'en': 'Invented manual revision R.7, 2026-12'}),
          ),
        ),
        SourceDocument(
          key: 'INVB',
          document: Known(LocalizedText({'en': 'Invented assembly form'})),
          revision: const Known(null),
        ),
        const SourceDocument(
          key: 'INVC',
          document: Undecided('invented-draft.Q7'),
          revision: Undecided('invented-draft.Q8'),
        ),
      ],
    );

/// TEST FIXTURE, INVENTED: the tab of the list 3 of [inventedCatalogue]:
/// its title and its kind not decided, not a draft, and no document named
/// ("madeFrom": [], docs/step-7/checklist-format.md, "lists[]").
ListAbout inventedNoDocumentAbout({int version = inventedListVersion}) =>
    ListAbout(
      definitionId: 3,
      listKey: 'invented-draft.L3',
      title: const Undecided('invented-draft.Q1'),
      kind: const Undecided('invented-draft.Q1'),
      defaultLanguage: 'en',
      showsDraftNotice: false,
      version: version,
      sources: const [],
    );

/// TEST FIXTURE: the catalogue of [inventedCatalogue] with the tabs above
/// for its lists 1 and 3 (the others: [inventedAboutOf]).
FixedCatalogue inventedAboutCatalogue() => FixedCatalogue(
  inventedCatalogue(),
  abouts: {1: inventedTwoDocumentsAbout(), 3: inventedNoDocumentAbout()},
);

/// The files of assets/checklists/, as the application ships them.
List<ShippedFile> shippedFilesOnDisk() {
  final files = [
    for (final f in Directory('assets/checklists').listSync())
      if (f is File && f.path.endsWith('.json'))
        ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ]..sort((a, b) => a.name.compareTo(b.name));
  expect(files, isNotEmpty, reason: 'run tools/check.sh first');
  return files;
}

/// The tab of the list [listId] of the SHIPPED model [modelId], as the
/// decoder reads it from assets/checklists/ (a screen case cannot hold a
/// database open across its frames: test/data/repositories/
/// catalogue_about_test.dart proves that the repository gives the same),
/// under the stored number [definitionId].
ListAbout shippedAbout({
  String modelId = 'sidewinder',
  required String listId,
  int definitionId = 1,
}) {
  final content = decodeShippedFiles(shippedFilesOnDisk());
  final file = content.models
      .singleWhere((m) => m.loaded.file.model.id == modelId)
      .loaded
      .file;
  final list = file.lists.singleWhere((l) => l.id == listId);
  return ListAbout(
    definitionId: definitionId,
    listKey: list.id,
    title: list.title,
    kind: list.kind,
    defaultLanguage: file.defaultLanguage,
    showsDraftNotice: showsDraftNoticeOf(
      file,
      content.cellTypes,
      content.appTexts,
    ),
    version: list.version,
    sources: [
      for (final key in list.madeFrom)
        file.sources.singleWhere((s) => s.key == key),
    ],
  );
}

/// What a test expects of one document, read by [readExpectedAbout].
class ExpectedDocument {
  /// The document [name] (null: not decided), its [revision] (null: none
  /// printed or not decided, said by [nonePrinted] and
  /// [revisionUndecided]).
  const ExpectedDocument({
    required this.name,
    required this.revision,
    required this.nonePrinted,
    required this.revisionUndecided,
  });

  /// Its name in English, or null when it is not decided.
  final String? name;

  /// Its revision in English, or null.
  final String? revision;

  /// Whether the file says that it prints no revision.
  final bool nonePrinted;

  /// Whether its revision is not decided.
  final bool revisionUndecided;
}

/// What a test expects of the tab of one list, read by [readExpectedAbout].
class ExpectedAbout {
  /// The list [listId] of [file].
  const ExpectedAbout({
    required this.listId,
    required this.title,
    required this.version,
    required this.documents,
    required this.draft,
  });

  /// The identifier of the list.
  final String listId;

  /// Its title in English, or null when it is not decided.
  final String? title;

  /// Its version, as the file writes it.
  final int version;

  /// Its documents, in the order of its "madeFrom".
  final List<ExpectedDocument> documents;

  /// Whether one of the model file, the cell types file and the
  /// application texts file is not sealed (the draft notice).
  final bool draft;
}

Map<String, Object?> _json(String name) =>
    jsonDecode(File('assets/checklists/$name').readAsStringSync())
        as Map<String, Object?>;

String? _english(Object? text) => switch (text) {
  {'undecided': _} => null,
  final Map<String, Object?> m => m['en']! as String,
  _ => throw StateError('not a text: $text'),
};

bool _sealed(Map<String, Object?> file) =>
    (file['sheet']! as Map<String, Object?>)['state'] == 'sealed';

/// The tab of every list of the shipped file [fileName], read with
/// dart:convert alone: the keys of docs/step-7/checklist-format.md
/// ("sources[]", "lists[]"), never the code of the application.
List<ExpectedAbout> readExpectedAbout(String fileName) {
  final file = _json(fileName);
  final draft = ![
    file,
    _json('cell-types.json'),
    _json('app-texts.json'),
  ].every(_sealed);
  final sources = {
    for (final s in (file['sources']! as List).cast<Map<String, Object?>>())
      s['key']! as String: s,
  };
  return [
    for (final l in (file['lists']! as List).cast<Map<String, Object?>>())
      ExpectedAbout(
        listId: l['id']! as String,
        title: _english(l['title']),
        version: l['version']! as int,
        draft: draft,
        documents: [
          for (final key in (l['madeFrom']! as List).cast<String>())
            ExpectedDocument(
              name: _english(sources[key]!['document']),
              revision: switch (sources[key]!['revision']) {
                'nonePrinted' => null,
                final Object? r => _english(r),
              },
              nonePrinted: sources[key]!['revision'] == 'nonePrinted',
              revisionUndecided: switch (sources[key]!['revision']) {
                {'undecided': _} => true,
                _ => false,
              },
            ),
        ],
      ),
  ];
}

/// Opens the "About" tab of the stored definition [definitionId] from the
/// home screen, as its row does.
Future<void> openAboutOf(
  WidgetTester tester,
  int definitionId, {
  bool settle = true,
}) async {
  // Not awaited: the route ends when it is popped.
  // ignore: unawaited_futures
  AboutRoutes.openAbout(tester.element(find.byType(HomeScreen)), definitionId);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// The texts of the widgets of the tab, in the order they are drawn.
List<String> aboutTexts(WidgetTester tester) => [
  for (final e
      in find
          .descendant(
            of: find.byKey(const Key('aboutList')),
            matching: find.byType(Text),
          )
          .evaluate())
    (e.widget as Text).data ?? '',
];
