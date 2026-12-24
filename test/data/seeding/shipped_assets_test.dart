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

// The files that the application ships (assets/checklists/, generated from
// the content sheets by tools/check.sh), read from the assets as the
// application reads them at start, seeded into a database file of this
// machine, and listed by the home screen. These tests assert no value of
// the files: they hold for any content of the sheets.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/asset_shipped_files.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

import '../../support/app_fixtures.dart';
import '../db/support.dart' hide seed;

void main() {
  testWidgets('the asset reader gives every file of assets/checklists/, '
      'byte for byte, and nothing else', (tester) async {
    final files = await AssetShippedFiles(rootBundle).read();
    final onDisk = {
      for (final f in Directory('assets/checklists').listSync())
        if (f is File && f.path.endsWith('.json'))
          f.uri.pathSegments.last: f.readAsBytesSync(),
    };
    expect(onDisk, isNotEmpty, reason: 'run tools/check.sh first');
    expect(files.map((f) => f.name).toList(), onDisk.keys.toList()..sort());
    for (final f in files) {
      expect(f.bytes, onDisk[f.name], reason: f.name);
    }
  });

  testWidgets('the shipped files decode, seed, and the home screen lists '
      'every model and list of them: an undecided name or title as not '
      'decided, and the notice of a draft on every model whose model, cell '
      'types and application texts files are not all sealed', (tester) async {
    final models = await tester.runAsync(() async {
      final content = decodeShippedFiles(
        await AssetShippedFiles(rootBundle).read(),
      );
      final db = await openIn(testFolder());
      try {
        await seedShippedContent(db, content);
        final catalogue = DatabaseCatalogueRepository(
          database: db,
          cellTypes: content.cellTypes,
          appTexts: content.appTexts,
        );
        final listed = await catalogue.shippedModels();
        expect(listed.map((m) => m.modelKey).toSet(), {
          for (final m in content.models) m.loaded.file.model.id,
        });
        for (final m in content.models) {
          final model = listed.singleWhere(
            (l) => l.modelKey == m.loaded.file.model.id,
          );
          expect(
            model.lists.map((l) => l.listKey),
            m.loaded.file.lists.map((l) => l.id),
          );
          expect(model.sheet, m.loaded.sheetStatus);
          expect(
            model.showsDraftNotice,
            [
              m.loaded.sheetStatus,
              content.cellTypes.sheetStatus,
              content.appTexts.sheetStatus,
            ].any((s) => s != SheetStatus.sealed),
          );
        }
        return listed;
      } finally {
        await db.close();
      }
    });
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: FixedApplicationData(catalogue: FixedCatalogue(models!)),
    );
    final en = lookupAppLocalizations(const Locale('en'));
    final drafts = models.where((m) => m.showsDraftNotice).length;
    expect(find.text(en.homeDraftNotice), findsNWidgets(drafts));
    for (final model in models) {
      final name = model.name.valueOrNull?.entries['en'];
      expect(find.text(name ?? en.homeNameNotDecided), findsAtLeastNWidgets(1));
      for (final list in model.lists) {
        final title = list.title.valueOrNull?.entries['en'];
        expect(
          find.text(title ?? en.homeTitleNotDecided),
          findsAtLeastNWidgets(1),
          reason: list.listKey,
        );
      }
    }
  });
}
