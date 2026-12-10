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
//   catalogue itself) and by its words; a planted fault is found.
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart' show InterfaceElement;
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
    for (final path in {...paths, ...overlay.keys}) {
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
}
