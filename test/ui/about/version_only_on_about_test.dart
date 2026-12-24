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

// PRE-22b, REQUIREMENTS.md line 223: "The version is only shown in an
// "About" or "Info" tab of the checklist." (decision D86 (c)).
//
// - Every screen case of the application (test/ui/screen_cases/, all the
//   cases), in the five languages, on a surface tall enough to build every
//   line: the version of a list is drawn, and given to a screen reader, on
//   the cases of the "About" tab only. Every catalogue of the cases gives,
//   for every list, the INVENTED version [inventedListVersion] (TEST
//   FIXTURE, test/support/app_fixtures.dart), which no other number of the
//   cases is; and no text anywhere else has the words of the version line
//   followed by a number.
// - A source test: no file of lib/ui outside lib/ui/about reads the version
//   of a list, by the analyzer (a member `version` of a list of the format,
//   of the tab of the catalogue, or of a stored definition; the tab of the
//   catalogue itself; any member whose name holds the word "version" of any
//   class declared under lib/data, such as a version carried by
//   CatalogueList or CatalogueModel, the data of the home screen; any
//   member of an extension, and any top-level function, getter or variable,
//   declared under lib/data whose name holds that word) and by its words;
//   planted faults are found. "Holds the word" is [namesAVersion]: the
//   name still holds "version", in any case, once the words of a short
//   written list of OTHER words ("conversion", "aversion", with their
//   plurals) are taken out of it, each only where it is a word of the name
//   (decision D97 (a), which replaces D95 (c); review of round K11,
//   "Should be corrected" 1; before it, review of task G2, S4, and decision
//   D93, G2 (4)).
// - A structural test: CatalogueList and CatalogueModel, what the home
//   screen reads of the catalogue, have no member whose name holds the word
//   "version".
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart'
    show ExtensionElement, InterfaceElement, LibraryElement;
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/about/about_screen.dart';

import '../../data/repositories/wall.dart' show dartSdkPath;
import '../../support/app_fixtures.dart';
import '../screen_cases/all_cases.dart';

const String _pre22b =
    'PRE-22b, REQUIREMENTS.md line 223: "The version is only shown in an '
    '"About" or "Info" tab of the checklist."';

/// Every text that the screen draws or gives to a screen reader.
List<String> _everyText(WidgetTester tester) {
  final texts = <String>[
    for (final e in find.byType(Text).evaluate()) ...[
      ?(e.widget as Text).data,
      ?(e.widget as Text).textSpan?.toPlainText(),
    ],
    for (final e in find.byType(RichText).evaluate())
      (e.widget as RichText).text.toPlainText(),
    for (final e in find.byType(EditableText).evaluate())
      (e.widget as EditableText).controller.text,
  ];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    texts.addAll([data.label, data.value, data.hint, data.tooltip]);
    node.visitChildren(visit);
    return true;
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return texts;
}

/// Every text of the screen, read at each step of each of its scrollables
/// from its start to its end, so that a line built only when it comes into
/// view is read too.
Future<List<String>> _textsToTheEnd(
  WidgetTester tester, {
  required bool settle,
}) async {
  Future<void> frames() async {
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final all = _everyText(tester);
  final count = find.byType(Scrollable).evaluate().length;
  for (var i = 0; i < count; i++) {
    final scrollables = find.byType(Scrollable).evaluate().toList();
    if (i >= scrollables.length) break;
    final position =
        (scrollables[i] as StatefulElement).state is ScrollableState
        ? ((scrollables[i] as StatefulElement).state as ScrollableState)
              .position
        : null;
    if (position == null || !position.hasContentDimensions) continue;
    var at = position.minScrollExtent;
    while (at < position.maxScrollExtent) {
      at += position.viewportDimension / 2;
      position.jumpTo(
        at.clamp(position.minScrollExtent, position.maxScrollExtent),
      );
      await frames();
      all.addAll(_everyText(tester));
    }
  }
  return all;
}

/// The names of what the files [paths] (or the [overlay] in their place)
/// read of the version of a list.
Future<List<String>> versionReads(
  List<String> paths, {
  Map<String, String> overlay = const {},
}) async {
  final root = Directory.current.path;
  final provider = OverlayResourceProvider(PhysicalResourceProvider.INSTANCE);
  for (final MapEntry(key: path, value: text) in overlay.entries) {
    provider.setOverlay('$root/$path', content: text, modificationStamp: 0);
  }
  final collection = AnalysisContextCollection(
    includedPaths: ['$root/lib'],
    resourceProvider: provider,
    sdkPath: dartSdkPath(),
  );
  final found = <String>[];
  try {
    for (final path in paths) {
      final session = collection.contextFor('$root/$path').currentSession;
      final result = await session.getResolvedUnit('$root/$path');
      if (result is! ResolvedUnitResult) {
        throw StateError('$path is not read by the analyzer: $result');
      }
      final visitor = _VersionReads(path);
      result.unit.accept(visitor);
      found.addAll(visitor.found);
      for (
        Token? t = result.unit.beginToken;
        t != null && t.type != TokenType.EOF;
        t = t.next
      ) {
        if (t.type == TokenType.IDENTIFIER && _words.contains(t.lexeme)) {
          found.add('$path: the word ${t.lexeme}');
        }
      }
    }
  } finally {
    await collection.dispose();
  }
  return found;
}

/// The classes whose member `version` is the version of a list: a list of
/// the format, the tab of the catalogue, a stored definition.
const Set<String> _listClasses = {
  'ChecklistList',
  'ListAbout',
  'NewDefinition',
  'DefinitionRow',
};

/// The words that read the version of a list or its tab, whatever they
/// belong to.
const Set<String> _words = {'ListAbout', 'aboutVersion', 'AboutViewModel'};

/// The libraries of the data of the application: a class declared there
/// (or one that extends or implements one) may carry the version of a list
/// to a screen, whatever its name.
const String _dataLibraries = 'package:universal_ccr_checklist/data/';

/// The members of the data whose name holds "version" and that are not the
/// version of a list: the version of the text of the disclaimer that the
/// diver chose not to see again (lib/data/settings/settings_repository.dart),
/// which the disclaimer screen reads.
const Set<String> _notAListVersion = {
  'disclaimerDoNotShowForVersion',
  'setDisclaimerDoNotShowForVersion',
};

/// Whether [name] holds the word "version" (decision D97 (a), which
/// replaces D95 (c); review of round K11, "Should be corrected" 1; before
/// it, review of task G2, S4, and decision D93, G2 (4)). THE CONTRACT:
/// [name] is flagged when it still holds "version", in any case, once the
/// OTHER WORDS of [_otherWords] are taken out of it, in one pass from its
/// start; and an other word ("conversion", "aversion", with its plural) is
/// taken out ONLY WHERE IT IS A WORD OF THE NAME:
/// - all in small letters and not right after a letter ("conversion",
///   "unit_conversion", the "aversion" of "aversionVersions");
/// - with its capital letter, wherever it is ("Conversion",
///   "unitConversionOf", "toConversions", "Aversions");
/// - all in capitals and not right after a letter ("CONVERSION",
///   "UNIT_CONVERSION").
/// So the "aVersion" of "dataVersion", "schemaVersion", "metaVersion" and
/// "formulaVersion", and the "conVersion" of "iconVersion", are not other
/// words (their "V" is the capital of the word "Version"): those names ARE
/// flagged. Taking the other words out in any case, or anywhere, let them
/// through (both faults fail the unit test below). A name that runs words
/// together in small letters or in capitals ("unitconversion",
/// "DATAVERSION") is flagged: flagging too much is the safe side of a guard,
/// and a name of lib/data flagged for nothing goes into [_notAListVersion],
/// with its reason. Both lists, name by name, are in the unit test.
bool namesAVersion(String name) => _holdsVersion(name, _otherWords);

/// Whether [name] still holds "version", in any case, once [otherWords] are
/// taken out of it: [namesAVersion] with its own words, and the unit test
/// with the faults it must catch.
bool _holdsVersion(String name, RegExp otherWords) =>
    name.replaceAll(otherWords, '').toLowerCase().contains('version');

/// The OTHER words that hold "version" and never name one, with their
/// plural: "conversion", "aversion", each only where it is a word of the
/// name ([namesAVersion]). Written here, never guessed: a new word is added
/// by hand, in its three forms, with its reason.
final RegExp _otherWords = RegExp(
  r'(?<![A-Za-z])(?:conversions?|aversions?|CONVERSIONS?|AVERSIONS?)'
  r'|Conversions?|Aversions?',
);

class _VersionReads extends RecursiveAstVisitor<void> {
  _VersionReads(this.path);

  final String path;
  final List<String> found = [];

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final element = node.element;
    final owner = element?.enclosingElement;
    if (owner is InterfaceElement) {
      final names = {
        owner.name,
        for (final s in owner.allSupertypes) s.element.name,
      };
      if (element!.name == 'version' && names.any(_listClasses.contains)) {
        found.add('$path: ${owner.name}.version');
      }
      if (element.name == 'about' && names.contains('CatalogueRepository')) {
        found.add('$path: ${owner.name}.about');
      }
      final name = element.name ?? '';
      final ofData = [
        owner,
        for (final s in owner.allSupertypes) s.element,
      ].any((c) => c.library.uri.toString().startsWith(_dataLibraries));
      if (ofData && namesAVersion(name) && !_notAListVersion.contains(name)) {
        found.add('$path: ${owner.name}.$name of lib/data');
      }
    } else if (owner is ExtensionElement || owner is LibraryElement) {
      // A member of an extension, or a top-level function, getter or
      // variable, declared under lib/data.
      final name = element!.name ?? '';
      final ofData =
          element.library?.uri.toString().startsWith(_dataLibraries) ?? false;
      if (ofData && namesAVersion(name) && !_notAListVersion.contains(name)) {
        final where = owner is ExtensionElement
            ? 'extension ${owner.name}.'
            : '';
        found.add('$path: $where$name of lib/data');
      }
    }
    super.visitSimpleIdentifier(node);
  }
}

/// Every file of lib/ui outside lib/ui/about.
List<String> _uiOutsideAbout() => [
  for (final f in Directory('lib/ui').listSync(recursive: true))
    if (f is File &&
        f.path.endsWith('.dart') &&
        !f.path.replaceAll(r'\', '/').startsWith('lib/ui/about/'))
      f.path.replaceAll(r'\', '/'),
]..sort();

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    final texts = lookupAppLocalizations(locale);
    // The words of the version line, followed by a number.
    final versionLine = RegExp(
      '${RegExp.escape(texts.aboutVersion('\u0000').split('\u0000').first)}'
      r'\d',
    );
    for (final screenCase in allScreenCases) {
      final about = screenCase.screen == AboutScreen;
      testWidgets('$_pre22b ${screenCase.name}, ${locale.languageCode}: the '
          'version of a list is ${about ? 'shown only here, on the About '
                    'tab' : 'not shown'}', (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        await openScreenCase(tester, screenCase, locale: locale);
        final all = await _textsToTheEnd(tester, settle: screenCase.settle);
        final marked = [
          for (final t in all)
            if (t.contains('$inventedListVersion') || versionLine.hasMatch(t))
              t,
        ];
        if (!about) {
          expect(marked, isEmpty, reason: screenCase.name);
        } else if (find.byKey(const Key('aboutList')).evaluate().isNotEmpty) {
          // The search can find it: the line of the tab, drawn and heard.
          expect(marked, isNotEmpty, reason: screenCase.name);
          expect(
            marked.every(
              (t) => t.contains(
                tester
                    .widget<Text>(
                      find.descendant(
                        of: find.byKey(const Key('aboutVersion')),
                        matching: find.byType(Text),
                      ),
                    )
                    .data!,
              ),
            ),
            isTrue,
            reason: '$marked',
          );
        }
        semantics.dispose();
      });
    }
  }

  test('$_pre22b No file of lib/ui outside lib/ui/about reads the version of '
      'a list, nor the tab of the catalogue that carries it', () async {
    final files = _uiOutsideAbout();
    expect(files, contains('lib/ui/home/home_screen.dart'));
    expect(await versionReads(files), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the source test finds a planted read of the version (the check can '
      'fail): the home screen that reads the tab and shows its version', () async {
    const path = 'lib/ui/home/home_screen.dart';
    final text = File(path).readAsStringSync();
    const anchor = 'class _ListRow extends StatelessWidget {';
    expect(text, contains(anchor));
    // A fault planted in a copy read by the analyzer, never on disk.
    final planted = text.replaceFirst(
      anchor,
      'Future<String> plantedVersion(CatalogueRepository c, int id) async =>\n'
      "    '\${(await c.about(id))?.version}';\n\n$anchor",
    );
    final found = await versionReads([path], overlay: {path: planted});
    expect(found, contains('$path: ListAbout.version'));
    expect(found, contains('$path: CatalogueRepository.about'));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the source test finds a planted read of the version (the check can '
      'fail): a version carried by CatalogueList, the data of the home '
      'screen, and shown on its row', () async {
    const catalogue = 'lib/data/repositories/catalogue_repository.dart';
    const home = 'lib/ui/home/home_screen.dart';
    final catalogueText = File(catalogue).readAsStringSync();
    final homeText = File(home).readAsStringSync();
    const field = '  /// The stored definition.\n  final int definitionId;';
    const row = 'class _ListRow extends StatelessWidget {';
    expect(catalogueText, contains(field));
    expect(homeText, contains(row));
    // Faults planted in copies read by the analyzer, never on disk: an
    // optional version on CatalogueList, and the home screen that shows it.
    final found = await versionReads(
      [home],
      overlay: {
        catalogue: catalogueText.replaceFirst(
          field,
          '$field\n\n  int? get version => 1;',
        ),
        home: homeText.replaceFirst(
          row,
          "String plantedVersion(CatalogueList l) => '\${l.version}';\n\n$row",
        ),
      },
    );
    expect(found, contains('$home: CatalogueList.version of lib/data'));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the source test finds a planted read of the version (the check can '
      'fail): a member of an EXTENSION declared in lib/data, and a TOP-LEVEL '
      'function of lib/data whose name is in camel case, shown on the home '
      'row (decision D93, G2 (4); review of the correction round of task D, '
      '"Should" 1 and 2)', () async {
    const catalogue = 'lib/data/repositories/catalogue_repository.dart';
    const home = 'lib/ui/home/home_screen.dart';
    final catalogueText = File(catalogue).readAsStringSync();
    final homeText = File(home).readAsStringSync();
    const row = 'class _ListRow extends StatelessWidget {';
    expect(homeText, contains(row));
    // Faults planted in copies read by the analyzer, never on disk.
    final found = await versionReads(
      [home],
      overlay: {
        catalogue:
            '$catalogueText\n'
            'extension PlantedListVersion on CatalogueList {\n'
            '  int get version => 1;\n'
            '}\n\n'
            'int listVersionOf(CatalogueList l) => 1;\n',
        home: homeText.replaceFirst(
          row,
          'String plantedVersion(CatalogueList l) =>\n'
          "    '\${l.version} \${listVersionOf(l)}';\n\n$row",
        ),
      },
    );
    expect(
      found,
      containsAll([
        '$home: extension PlantedListVersion.version of lib/data',
        '$home: listVersionOf of lib/data',
      ]),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the source test finds a member of a class of lib/data whose name '
      'holds "version" in camel case, and takes no "conversion" for a '
      'version (decision D93, G2 (4); review of the correction round of task '
      'D, "Should" 2 and 3)', () async {
    const catalogue = 'lib/data/repositories/catalogue_repository.dart';
    const home = 'lib/ui/home/home_screen.dart';
    final catalogueText = File(catalogue).readAsStringSync();
    final homeText = File(home).readAsStringSync();
    const field = '  /// The stored definition.\n  final int definitionId;';
    const row = 'class _ListRow extends StatelessWidget {';
    expect(catalogueText, contains(field));
    expect(homeText, contains(row));
    // Faults planted in copies read by the analyzer, never on disk: a
    // version in camel case, and three names that hold "conversion".
    final found = await versionReads(
      [home],
      overlay: {
        catalogue:
            '${catalogueText.replaceFirst(field, '$field\n\n'
            '  int get listVersion => 1;\n\n'
            '  int get unitConversion => 1;')}\n'
            'extension PlantedConversion on CatalogueList {\n'
            '  int get conversion => 1;\n'
            '}\n\n'
            'int conversionOf(CatalogueList l) => 1;\n',
        home: homeText.replaceFirst(
          row,
          'String planted(CatalogueList l) =>\n'
          "    '\${l.listVersion} \${l.unitConversion} \${l.conversion} '\n"
          "    '\${conversionOf(l)}';\n\n$row",
        ),
      },
    );
    expect(found, ['$home: CatalogueList.listVersion of lib/data']);
  }, timeout: const Timeout(Duration(minutes: 3)));

  // The names of decision D97 (a), name by name, and those the guard flagged
  // before it. Flagged: the name holds "version" once the other words are
  // taken out where they are words of the name.
  const flagged = [
    'version',
    'listVersion',
    'versionOf',
    'ListVersions',
    'LIST_VERSION',
    'VERSION',
    'versioned',
    'versionedAt',
    'listversion',
    'docVersioning',
    'conversionVersion',
    'CONVERSION_VERSION',
    'aversionVersions',
    // The "aVersion" and the "conVersion" that the pattern of decision D95
    // (c), taken out in any case, let through (review of round K11,
    // "Should be corrected" 1).
    'dataVersion',
    'schemaVersion',
    'metaVersion',
    'formulaVersion',
    'iconVersion',
    'currentSchemaVersion',
    // Words run together, all in capitals or all in small letters: the
    // other word is not a word of the name there.
    'DATAVERSION',
    'dataversion',
    // Flagged for NOTHING: "unit" and "conversion" run together in small
    // letters cannot be told from a word that ends in "...version" (as
    // "dataversion"). The safe side of a guard (decision D97 (a)).
    'unitconversion',
    // Those the guard flagged before.
    'versions',
    'aboutVersion',
    '_version',
    'version2',
  ];
  // Not flagged: every "version" of the name is in an other word that is a
  // word of the name.
  const notFlagged = [
    'conversion',
    'Conversion',
    'conversions',
    'Conversions',
    'unitConversion',
    'unitConversionOf',
    'conversionOf',
    'toConversions',
    'CONVERSION',
    'UNIT_CONVERSION',
    'unit_conversion',
    'aversion',
    'Aversions',
    'AVERSION',
    // A name that holds no "version" at all.
    'definitionId',
  ];

  /// The names of the two lists that [otherWords] answers wrongly.
  List<String> wrongWith(RegExp otherWords) => [
    for (final name in flagged)
      if (!_holdsVersion(name, otherWords)) name,
    for (final name in notFlagged)
      if (_holdsVersion(name, otherWords)) name,
  ];

  test('what "holds the word version" means (decision D97 (a)): "version" '
      'in any case, once the written list of other words (conversion, '
      'aversion, with their plurals) is taken out where each is a word of '
      'the name: in small letters and not right after a letter, with its '
      'capital letter, or in capitals and not right after a letter', () {
    for (final name in flagged) {
      expect(namesAVersion(name), isTrue, reason: name);
    }
    for (final name in notFlagged) {
      expect(namesAVersion(name), isFalse, reason: name);
    }
    expect(wrongWith(_otherWords), isEmpty);
  });

  test('the meaning of "holds the word version" can fail (decision D97 (a)): '
      'the other words taken out in any case (the pattern of decision D95 '
      '(c)), or taken out anywhere in the name, let names that hold '
      '"version" through', () {
    // FAULT 1: the pattern of decision D95 (c), case ignored.
    expect(
      wrongWith(RegExp(r'conversions?|aversions?', caseSensitive: false)),
      [
        'dataVersion',
        'schemaVersion',
        'metaVersion',
        'formulaVersion',
        'iconVersion',
        'currentSchemaVersion',
        'DATAVERSION',
        'dataversion',
        'unitconversion',
      ],
    );
    // FAULT 2: the three forms of the other words, taken out anywhere (not
    // only where each is a word of the name).
    expect(
      wrongWith(
        RegExp(
          r'conversions?|aversions?|CONVERSIONS?|AVERSIONS?'
          r'|Conversions?|Aversions?',
        ),
      ),
      ['DATAVERSION', 'dataversion', 'unitconversion'],
    );
  });

  test('$_pre22b CatalogueList and CatalogueModel, what the home screen '
      'reads of the catalogue, carry no version', () async {
    expect(await homeDataVersions(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the structural test can fail: a version planted on CatalogueList, '
      'or on CatalogueModel, is found', () async {
    const catalogue = 'lib/data/repositories/catalogue_repository.dart';
    final text = File(catalogue).readAsStringSync();
    const list = '  /// The stored definition.\n  final int definitionId;';
    const model =
        '  /// The identifier of the model in its file.\n'
        '  final String modelKey;';
    expect(text, contains(list));
    expect(text, contains(model));
    // Faults planted in a copy read by the analyzer, never on disk.
    final found = await homeDataVersions(
      overlay: text
          .replaceFirst(list, '$list\n\n  int? get version => 1;')
          .replaceFirst(model, '$model\n\n  final int listVersion = 1;'),
    );
    expect(
      found,
      containsAll(['CatalogueList.version', 'CatalogueModel.listVersion']),
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}

/// The members of CatalogueList and CatalogueModel (lib/data/repositories/
/// catalogue_repository.dart, or the [overlay] in its place), with those of
/// their supertypes, whose name holds the word "version" ([namesAVersion]).
Future<List<String>> homeDataVersions({String? overlay}) async {
  final root = Directory.current.path;
  const path = 'lib/data/repositories/catalogue_repository.dart';
  final provider = OverlayResourceProvider(PhysicalResourceProvider.INSTANCE);
  if (overlay != null) {
    provider.setOverlay('$root/$path', content: overlay, modificationStamp: 0);
  }
  final collection = AnalysisContextCollection(
    includedPaths: ['$root/lib'],
    resourceProvider: provider,
    sdkPath: dartSdkPath(),
  );
  try {
    final session = collection.contextFor('$root/$path').currentSession;
    final result = await session.getResolvedLibrary('$root/$path');
    if (result is! ResolvedLibraryResult) {
      throw StateError('$path is not read by the analyzer: $result');
    }
    // A field is also its getter: each name once.
    final found = <String>{};
    for (final name in ['CatalogueList', 'CatalogueModel']) {
      final c = result.element.getClass(name);
      if (c == null) throw StateError('$name is not in $path');
      for (final type in [c, for (final s in c.allSupertypes) s.element]) {
        for (final member in [
          ...type.fields,
          ...type.getters,
          ...type.methods,
        ]) {
          final n = member.name ?? '';
          if (namesAVersion(n)) found.add('$name.$n');
        }
      }
    }
    return found.toList();
  } finally {
    await collection.dispose();
  }
}
