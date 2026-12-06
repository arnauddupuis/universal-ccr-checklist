// The notice of a draft on the home screen, on the data the application opens
// at start (temporary folders of this machine, never those of the
// application installed on it):
//
// - it is shown unless the model file, the cell types file and the
//   application texts file are all sealed, as the repository computes it
//   (review of part b of the second wave, start-up 1);
// - on the real shipped content (the files of assets/checklists/, generated
//   from the content sheets by tools/check.sh), at 200% text, in the four
//   themes (start-up 5);
// - its English words are the text TX8 of the shipped application texts
//   file (start-up 6).
//
// REQUIREMENTS.md, "Platform and distribution": "On a unit that I have not
// validated yet, the application shows a visible notice, for example "Draft,
// not validated: do not use it for a dive"". The invented files are TEST
// FIXTURES.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show SheetStatus;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../data/seeding/support.dart';
import 'application_data_test.dart' show TemporaryDatabaseLocation;
import 'start_up_data_test.dart' show startOnData, temporaryFolder;

final Finder _notice = find.byKey(const Key('draftNotice'));

/// A cell types file with nothing undecided, INVENTED, in the state
/// [sealed] or draft.
Map<String, Object?> _decidedCellTypes({required bool sealed}) => {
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
Map<String, Object?> _decidedTexts({required bool sealed}) => {
  ...head(
    'appTexts',
    sheet: sealed ? sealedSheet('app-texts.md') : draftSheet('app-texts.md'),
  ),
  'version': 1,
  'texts': [
    {'id': 'app-texts.TX1', 'text': txt('Invented notice.')},
  ],
};

/// The files of assets/checklists/, as the application ships them.
List<ShippedFile> _shippedOnDisk() {
  final files = [
    for (final f in Directory('assets/checklists').listSync())
      if (f is File && f.path.endsWith('.json'))
        ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ];
  expect(files, isNotEmpty, reason: 'run tools/check.sh first');
  return files;
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  for (final (cellTypesSealed, textsSealed) in [
    (false, true),
    (true, false),
    (true, true),
  ]) {
    testWidgets('a sealed model whose cell types file is '
        '${cellTypesSealed ? 'sealed' : 'a draft'} and whose application '
        'texts file is ${textsSealed ? 'sealed' : 'a draft'}: '
        '${cellTypesSealed && textsSealed ? 'no notice' : 'the notice'}', (
      tester,
    ) async {
      final location = TemporaryDatabaseLocation(temporaryFolder());
      final data = await startOnData(
        tester,
        location,
        inventedFiles(
          cellTypes: _decidedCellTypes(sealed: cellTypesSealed),
          appTexts: _decidedTexts(sealed: textsSealed),
          models: {'mini.json': sealedModelJson()},
        ),
      );
      try {
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.text('Invented small rebreather'), findsOneWidget);
        expect(_notice, findsNWidgets(cellTypesSealed && textsSealed ? 0 : 1));
      } finally {
        await tester.runAsync(data.close);
      }
    });
  }

  final themes = <String, (Brightness, bool, ThemeData)>{
    'light': (Brightness.light, false, AppThemes.light),
    'dark': (Brightness.dark, false, AppThemes.dark),
    'light high contrast': (
      Brightness.light,
      true,
      AppThemes.lightHighContrast,
    ),
    'dark high contrast': (Brightness.dark, true, AppThemes.darkHighContrast),
  };
  for (final MapEntry(key: name, value: (brightness, contrast, theme))
      in themes.entries) {
    testWidgets('$name theme, at 200% text on a small phone: the real shipped '
        'content, seeded into a temporary database, shows the notice under '
        'every model whose three files are not all sealed, an undecided name '
        'or title as not decided, and no text holds a question marker or '
        '"null"', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(highContrast: contrast);
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final files = _shippedOnDisk();
      final content = decodeShippedFiles(files);
      final location = TemporaryDatabaseLocation(temporaryFolder());
      final data = await startOnData(tester, location, files);
      try {
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(
          Theme.of(tester.element(find.byType(HomeScreen))).colorScheme,
          theme.colorScheme,
        );
        expect(tester.takeException(), isNull);
        // Computed here from the files, apart from the repository.
        final drafts = content.models.where(
          (m) => [
            m.loaded.sheetStatus,
            content.cellTypes.sheetStatus,
            content.appTexts.sheetStatus,
          ].any((s) => s != SheetStatus.sealed),
        );
        // Every shipped sheet is a draft today (no sheet is sealed yet).
        expect(drafts, isNotEmpty);
        final undecidedTitles = [
          for (final m in content.models)
            for (final l in m.loaded.file.lists)
              if (l.title.valueOrNull == null) l.id,
        ];
        final undecidedNames = [
          for (final m in content.models)
            if (m.loaded.file.model.name.valueOrNull == null) m.fileName,
        ];
        // Every text of the screen, scrolled to its end.
        final seen = <String>[];
        void collect() => seen.addAll([
          for (final t in tester.widgetList<Text>(find.byType(Text)))
            t.data ?? t.textSpan?.toPlainText() ?? '',
        ]);
        collect();
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          for (var i = 0; i < 50; i++) {
            await tester.drag(scrollable.first, const Offset(0, -200));
            await tester.pumpAndSettle();
            collect();
          }
        }
        expect(tester.takeException(), isNull);
        expect(seen.where((t) => t == en.homeDraftNotice).toSet(), {
          en.homeDraftNotice,
        });
        if (undecidedTitles.isNotEmpty) {
          expect(seen, contains(en.homeTitleNotDecided));
        }
        if (undecidedNames.isNotEmpty) {
          expect(seen, contains(en.homeNameNotDecided));
        }
        for (final text in seen) {
          expect(text.trim(), isNotEmpty);
          expect(text, isNot(contains('? (Q')));
          expect(text, isNot(contains('null')));
        }
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        await tester.runAsync(data.close);
      }
    });
  }

  test('the English notice is the text TX8 of the shipped application texts '
      'file, word for word, so that the two never drift apart', () {
    final shipped = decodeShippedFiles(_shippedOnDisk()).appTexts;
    final tx8 = shipped.texts.singleWhere((t) => t.id == 'app-texts.TX8');
    final english = tx8.text.valueOrNull!.entries['en'];
    final arb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(arb['homeDraftNotice'], english);
    expect(en.homeDraftNotice, english);
  });
}
