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

// The "About" tab of a list (task D of wave 1, decision D86 (c)), reached by
// a touch on the row of the list on the home screen: the title and the kind
// of the list, our own version of it, each document it was made from with
// its revision or the line that it prints none, the draft notice; nothing
// that can be changed; what a screen reader hears; the way back. On the
// SHIPPED Sidewinder list as the REAL catalogue gives it (the expectation
// read from assets/checklists/sidewinder.json by a reader of its own,
// test/ui/about/about_fixtures.dart) and on INVENTED tabs (TEST FIXTURES).
// The room of the tab at 200% in the five languages is held by
// test/ui/screens_room_test.dart and test/ui/screens_test.dart on the cases
// of test/ui/screen_cases/about_cases.dart.
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/about/about_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../data/db/support.dart' hide seed;
import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart' show FailingCatalogue;
import 'about_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// PRE-22b, REQUIREMENTS.md line 223.
const String _pre22b =
    'PRE-22b, REQUIREMENTS.md line 223: "The version is only shown in an '
    '"About" or "Info" tab of the checklist."';

/// PRE-23, REQUIREMENTS.md line 223.
const String _pre23 =
    'PRE-23, REQUIREMENTS.md line 223: "That tab also names the '
    'manufacturer\'s document and revision the checklist was made from."';

/// The tab of every list of the SHIPPED Sidewinder file as the REAL
/// catalogue gives it, by list: a database seeded from assets/checklists/,
/// read once, then closed (a test cannot hold a database open across its
/// frames).
Future<Map<String, ListAbout>> _realSidewinder(WidgetTester tester) async =>
    (await tester.runAsync(() async {
      final content = decodeShippedFiles(shippedFilesOnDisk());
      final db = await openIn(testFolder());
      try {
        await seedShippedContent(db, content);
        final catalogue = DatabaseCatalogueRepository(
          database: db,
          cellTypes: content.cellTypes,
          appTexts: content.appTexts,
        );
        final model = (await catalogue.shippedModels()).singleWhere(
          (m) => m.modelKey == 'sidewinder',
        );
        return {
          for (final list in model.lists)
            list.listKey: (await catalogue.about(list.definitionId))!,
        };
      } finally {
        await db.close();
      }
    }))!;

Future<void> _start(WidgetTester tester, FixedCatalogue catalogue) => startApp(
  tester,
  storeWithDisclaimerSkipped(),
  data: FixedApplicationData(catalogue: catalogue),
);

/// The text of the widget keyed [key] inside [of].
String _textIn(Finder of, Key key) =>
    (find.descendant(of: of, matching: find.byKey(key)).evaluate().single.widget
            as Text)
        .data!;

Finder _source(int index) => find.byKey(ValueKey('aboutSource.$index'));

/// The name of the document [index]: its node is the one line of the
/// document.
Finder _documentOf(int index) => find.descendant(
  of: _source(index),
  matching: find.byKey(const Key('aboutDocument')),
);

Finder get _sources => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('aboutSource.'),
);

/// Every node of the semantics tree, in the order of its traversal.
List<SemanticsNode> _nodes(WidgetTester tester) {
  final all = <SemanticsNode>[];
  bool visit(SemanticsNode node) {
    all.add(node);
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return all;
}

/// Whether [node], or a node under it, gives a screen reader something to
/// say.
bool _saysSomething(SemanticsNode node) {
  final data = node.getSemanticsData();
  if ([
    data.label,
    data.value,
    data.hint,
    data.tooltip,
  ].any((t) => t.isNotEmpty)) {
    return true;
  }
  var found = false;
  node.visitChildren((child) {
    found = _saysSomething(child);
    return !found;
  });
  return found;
}

/// The tab of the list [definitionId] of [inventedCatalogue], with the
/// version [version] (INVENTED), to tell the lists apart.
ListAbout _numbered(int definitionId, int version) {
  final models = inventedCatalogue();
  for (final model in models) {
    for (final list in model.lists) {
      if (list.definitionId == definitionId) {
        final about = inventedAboutOf(model, list);
        return ListAbout(
          definitionId: about.definitionId,
          listKey: about.listKey,
          title: about.title,
          kind: about.kind,
          defaultLanguage: about.defaultLanguage,
          showsDraftNotice: about.showsDraftNotice,
          version: version,
          sources: about.sources,
        );
      }
    }
  }
  throw StateError('no list $definitionId');
}

Future<void> _scrollHomeTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );

void main() {
  testWidgets('$_pre22b $_pre23 The SHIPPED Sidewinder list, as the real '
      'catalogue gives it: its title, its kind, our own version and each '
      'document it was made from with its revision, or the line that it '
      'prints none, as assets/checklists/sidewinder.json holds them; the '
      'draft notice when one of its files is not sealed', (tester) async {
    final real = await _realSidewinder(tester);
    final expected = readExpectedAbout('sidewinder.json');
    expect(expected.map((l) => l.listId), real.keys);
    for (final list in expected) {
      await _start(
        tester,
        FixedCatalogue(inventedCatalogue(), abouts: {1: real[list.listId]!}),
      );
      await openAboutOf(tester, 1);
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('aboutListTitle'))).data,
        list.title ?? _en.homeTitleNotDecided,
      );
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(const Key('aboutVersion')),
                matching: find.byType(Text),
              ),
            )
            .data,
        _en.aboutVersion('${list.version}'),
      );
      expect(
        find.byKey(const Key('aboutDraftNotice')),
        list.draft ? findsOneWidget : findsNothing,
      );
      // Every document, none left out, none added.
      expect(_sources, findsNWidgets(list.documents.length));
      for (final (i, document) in list.documents.indexed) {
        expect(
          _textIn(_source(i), const Key('aboutDocument')),
          document.name ?? _en.aboutDocumentNotDecided,
        );
        expect(
          _textIn(_source(i), const Key('aboutRevision')),
          document.nonePrinted
              ? _en.aboutNoRevision
              : document.revisionUndecided
              ? _en.aboutRevisionNotDecided
              : _en.aboutRevision(document.revision!),
          reason: '${list.listId} document $i',
        );
      }
    }
  });

  testWidgets('$_pre23 An INVENTED list: each document under its own name '
      'with its OWN revision, a document that prints none says so in a line '
      'of its own (never an empty line), a name or a revision that its sheet '
      'leaves open is "not decided yet"; in the order of the list', (
    tester,
  ) async {
    await _start(tester, inventedAboutCatalogue());
    await openAboutOf(tester, 1);
    expect(_sources, findsNWidgets(3));
    expect(
      _textIn(_source(0), const Key('aboutDocument')),
      'Invented predive checklist of an invented rebreather, adapted from an '
      'invented instructor',
    );
    expect(
      _textIn(_source(0), const Key('aboutRevision')),
      _en.aboutRevision('Invented manual revision R.7, 2026-12'),
    );
    expect(
      _textIn(_source(1), const Key('aboutDocument')),
      'Invented assembly form',
    );
    final none = _textIn(_source(1), const Key('aboutRevision'));
    expect(none, _en.aboutNoRevision);
    expect(none.trim(), isNotEmpty);
    expect(
      _textIn(_source(2), const Key('aboutDocument')),
      _en.aboutDocumentNotDecided,
    );
    expect(
      _textIn(_source(2), const Key('aboutRevision')),
      _en.aboutRevisionNotDecided,
    );
    // Each revision once: never the revision of another document.
    expect(
      find.text(_en.aboutRevision('Invented manual revision R.7, 2026-12')),
      findsOneWidget,
    );
    expect(find.text(_en.aboutNoRevision), findsOneWidget);
    expect(
      tester.getTopLeft(_source(0)).dy,
      lessThan(tester.getTopLeft(_source(1)).dy),
    );
    expect(
      tester.getTopLeft(_source(1)).dy,
      lessThan(tester.getTopLeft(_source(2)).dy),
    );
    expect(find.byKey(const Key('aboutDraftNotice')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('aboutDraftNotice')),
        matching: find.text(_en.homeDraftNotice),
      ),
      findsOneWidget,
    );
    expect(find.text(_en.aboutVersion('$inventedListVersion')), findsOneWidget);
    expect(find.text(_en.homeKindChecklist), findsOneWidget);
  });

  testWidgets('$_pre23 A list that names no document says so; its title and '
      'its kind not decided are said "not decided yet"; no draft notice on a '
      'validated list', (tester) async {
    await _start(tester, inventedAboutCatalogue());
    await openAboutOf(tester, 3);
    expect(_sources, findsNothing);
    expect(find.text(_en.aboutNoDocument), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('aboutListTitle'))).data,
      _en.homeTitleNotDecided,
    );
    expect(find.text(_en.homeKindNotDecided), findsOneWidget);
    expect(find.byKey(const Key('aboutDraftNotice')), findsNothing);
    expect(find.byType(NoticeBox), findsNothing);
  });

  testWidgets('$_pre22b A touch on the row of a list on the home screen opens '
      'the tab of THAT list, and back comes back to the home screen', (
    tester,
  ) async {
    // INVENTED versions, one per list, to tell the tabs apart.
    const versions = {1: 801, 2: 802, 3: 803, 4: 804};
    await _start(
      tester,
      FixedCatalogue(
        inventedCatalogue(),
        abouts: {
          for (final MapEntry(:key, :value) in versions.entries)
            key: _numbered(key, value),
        },
      ),
    );
    for (final (id, title) in [
      (1, 'Invented checklist'),
      (2, 'Invented reminder'),
      (3, _en.homeTitleNotDecided),
      (4, 'Invented sealed checklist'),
    ]) {
      final row = find.byKey(ValueKey('listRow:$id'));
      await _scrollHomeTo(tester, row);
      expect(
        find.descendant(of: row, matching: find.text(title)),
        findsOneWidget,
      );
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget, reason: '$id');
      expect(
        tester.widget<Text>(find.byKey(const Key('aboutListTitle'))).data,
        title,
      );
      expect(
        find.text(_en.aboutVersion('${versions[id]}')),
        findsOneWidget,
        reason: '$id',
      );
      for (final other in versions.entries.where((e) => e.key != id)) {
        expect(find.text(_en.aboutVersion('${other.value}')), findsNothing);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('$_pre22b $_pre23 What a screen reader hears: the title of the '
      'screen and the title of the list as headings, the kind, the draft '
      'notice, the version, the heading of the documents, then each '
      'document with its revision as ONE line; each line once; no empty '
      'node; nothing on the tab can be touched but the way back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _start(tester, inventedAboutCatalogue());
    await openAboutOf(tester, 1);
    expect(
      tester.getSemantics(find.byKey(const Key('aboutTitle'))),
      isSemantics(label: _en.aboutTitle, isHeader: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('aboutListTitle'))),
      isSemantics(label: 'Invented checklist', isHeader: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('aboutMadeFromHeader'))),
      isSemantics(label: _en.aboutMadeFromHeader, isHeader: true),
    );
    expect(
      tester.getSemantics(_documentOf(0)),
      isSemantics(
        label:
            'Invented predive checklist of an invented rebreather, adapted '
            'from an invented instructor\n'
            '${_en.aboutRevision('Invented manual revision R.7, 2026-12')}',
      ),
    );
    expect(
      tester.getSemantics(_documentOf(1)),
      isSemantics(label: 'Invented assembly form\n${_en.aboutNoRevision}'),
    );
    expect(
      tester.getSemantics(_documentOf(2)),
      isSemantics(
        label: '${_en.aboutDocumentNotDecided}\n${_en.aboutRevisionNotDecided}',
      ),
    );
    final lines = [
      'Invented checklist',
      _en.homeKindChecklist,
      _en.homeDraftNotice,
      _en.aboutVersion('$inventedListVersion'),
      _en.aboutMadeFromHeader,
      'Invented predive checklist of an invented rebreather, adapted from '
          'an invented instructor\n'
          '${_en.aboutRevision('Invented manual revision R.7, 2026-12')}',
      'Invented assembly form\n${_en.aboutNoRevision}',
      '${_en.aboutDocumentNotDecided}\n${_en.aboutRevisionNotDecided}',
    ];
    final nodes = _nodes(tester);
    // No empty node: every node of the screen, in the order of the
    // traversal, says something (a label, a value, a hint or a tooltip) or
    // holds a node that does; a space between two lines is never a node of
    // its own that a screen reader stops on with nothing to say.
    expect(
      [
        for (final n in nodes)
          if (!_saysSomething(n)) '#${n.id} at ${n.rect} in ${n.parent?.id}',
      ],
      isEmpty,
      reason: [
        for (final n in nodes)
          '#${n.id} "${n.label}" ${n.rect} (in ${n.parent?.id})',
      ].join('; '),
    );
    final labels = [for (final n in nodes) n.label];
    // Each line is the label of one node, once, and the lines come in the
    // order of the screen.
    var last = -1;
    for (final line in lines) {
      expect(labels.where((l) => l == line), hasLength(1), reason: line);
      final at = labels.indexOf(line);
      expect(at, greaterThan(last), reason: line);
      last = at;
    }
    // No other node repeats a line.
    for (final line in lines) {
      expect(
        labels.where((l) => l != line && l.contains(line)),
        isEmpty,
        reason: line,
      );
    }
    // Nothing to touch but the way back.
    final touchable = [
      for (final n in nodes)
        if (n.getSemanticsData().hasAction(SemanticsAction.tap) ||
            n.getSemanticsData().hasAction(SemanticsAction.longPress) ||
            n.getSemanticsData().hasAction(SemanticsAction.setText))
          n.getSemanticsData().tooltip.isNotEmpty
              ? n.getSemanticsData().tooltip
              : n.label,
    ];
    expect(touchable, [
      MaterialLocalizations.of(tester.element(find.byType(AboutScreen)))
          .backButtonTooltip,
    ]);
    semantics.dispose();
  });

  testWidgets('$_pre23 The tab of the SHIPPED Sidewinder list, as the real '
      'catalogue gives it, for a screen reader: no empty node, scrolled to '
      'its end at 100% and 200% text; each document is ONE node that holds '
      'its name and its revision, because its lines are merged (review of '
      'the correction round of task D, "Should" 5; first review, "Should" '
      '3); and the gaps between the lines as drawn: the kind 4 px under the '
      'title, the version 8 px under the line above it, the draft notice '
      'while the list is a draft ("Should" 4; review of task G2, S6)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final real = await _realSidewinder(tester);
    final expected = readExpectedAbout('sidewinder.json');
    for (final scale in [1.0, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      for (final list in expected) {
        final semantics = tester.ensureSemantics();
        await _start(
          tester,
          FixedCatalogue(inventedCatalogue(), abouts: {1: real[list.listId]!}),
        );
        await openAboutOf(tester, 1);
        final reason = '${list.listId} at $scale';

        // The gaps, at the top of the tab.
        final title = tester.getRect(find.byKey(const Key('aboutListTitle')));
        Rect textOf(Key key) => tester.getRect(
          find.descendant(of: find.byKey(key), matching: find.byType(Text)),
        );
        expect(textOf(const Key('aboutKind')).top - title.bottom, 4);
        // The version 8 px under the line above it, whichever it is: the
        // draft notice while the list is a draft, another line the day its
        // sheet is sealed (review of task G2, S6; decision D97 (d)).
        final lines =
            (tester
                        .widget<ListView>(find.byKey(const Key('aboutList')))
                        .childrenDelegate
                    as SliverChildListDelegate)
                .children;
        final at = lines.indexWhere((l) => l.key == const Key('aboutVersion'));
        expect(at, isPositive, reason: '$reason: a line above the version');
        final above = lines[at - 1].key;
        expect(above, isNotNull, reason: '$reason: the line above is found');
        if (list.draft) {
          expect(above, const Key('aboutDraftNotice'), reason: reason);
          // The rect of the notice holds its margin: measured from its
          // VISIBLE box too, so that a change of its lower margin is seen
          // (review of round K12, "Should be corrected" 3; decision D98 (b)
          // (3)). As drawn today: its lower margin of 8, then the 8 of the
          // version.
          final box = tester.getRect(
            find
                .descendant(
                  of: find.byKey(const Key('aboutDraftNotice')),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          expect(
            textOf(const Key('aboutVersion')).top - box.bottom,
            16,
            reason: '$reason, under the visible box of the draft notice',
          );
        }
        expect(
          textOf(const Key('aboutVersion')).top -
              tester.getRect(find.byKey(above!)).bottom,
          8,
          reason: '$reason, under $above',
        );

        // Each document: one node with its name and its revision, its
        // lines merged into it.
        for (final (i, document) in list.documents.indexed) {
          await tester.ensureVisible(_source(i));
          await tester.pumpAndSettle();
          expect(
            find.ancestor(
              of: _documentOf(i),
              matching: find.byType(MergeSemantics),
            ),
            findsOneWidget,
            reason: '$reason document $i',
          );
          expect(
            tester.getSemantics(_documentOf(i)).label,
            '${_textIn(_source(i), const Key('aboutDocument'))}\n'
            '${_textIn(_source(i), const Key('aboutRevision'))}',
            reason: '$reason document $i',
          );
          expect(
            _textIn(_source(i), const Key('aboutDocument')),
            document.name ?? _en.aboutDocumentNotDecided,
          );
        }

        // No empty node, at each step of the list to its end.
        final position = tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byKey(const Key('aboutList')),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        position.jumpTo(0);
        await tester.pumpAndSettle();
        while (true) {
          final nodes = _nodes(tester);
          expect(
            [
              for (final n in nodes)
                if (!_saysSomething(n))
                  '#${n.id} at ${n.rect} in ${n.parent?.id}',
            ],
            isEmpty,
            reason: '$reason at ${position.pixels}',
          );
          if (position.pixels >= position.maxScrollExtent) break;
          position.jumpTo(
            (position.pixels + position.viewportDimension / 2).clamp(
              0,
              position.maxScrollExtent,
            ),
          );
          await tester.pumpAndSettle();
        }
        semantics.dispose();
      }
    }
  });

  testWidgets('Nothing on the tab can be changed: no field, no box, no '
      'button in its list', (tester) async {
    await _start(tester, inventedAboutCatalogue());
    await openAboutOf(tester, 1);
    final list = find.byKey(const Key('aboutList'));
    for (final type in [
      EditableText,
      Checkbox,
      Switch,
      InkWell,
      ButtonStyleButton,
      IconButton,
    ]) {
      expect(
        find.descendant(of: list, matching: find.byType(type)),
        findsNothing,
        reason: '$type',
      );
    }
  });

  testWidgets('a list no longer shipped: the tab says so, and nothing else', (
    tester,
  ) async {
    await _start(tester, inventedAboutCatalogue());
    await openAboutOf(tester, 99);
    expect(find.text(_en.aboutGone), findsOneWidget);
    expect(find.byKey(const Key('aboutList')), findsNothing);
  });

  testWidgets('a tab that cannot be read says so, and "Try again" reads it '
      'again', (tester) async {
    final catalogue = _Flaky();
    await _start(tester, catalogue);
    await openAboutOf(tester, 1);
    expect(find.text(_en.aboutReadFailed), findsOneWidget);
    catalogue.fails = false;
    await tester.tap(find.text(_en.commonTryAgain));
    await tester.pumpAndSettle();
    expect(find.text(_en.aboutReadFailed), findsNothing);
    expect(find.byKey(const Key('aboutList')), findsOneWidget);
    // A catalogue that always fails: the same line.
    await _start(tester, FailingCatalogueAsFixed());
    await openAboutOf(tester, 1);
    expect(find.text(_en.aboutReadFailed), findsOneWidget);
  });
}

/// TEST FIXTURE: the invented catalogue whose tab fails until [fails] is
/// false.
class _Flaky extends FixedCatalogue {
  _Flaky() : super(inventedCatalogue());

  bool fails = true;

  @override
  Future<ListAbout?> about(int definitionId) async {
    if (fails) throw StateError('fixture: a tab that cannot be read');
    return super.about(definitionId);
  }
}

/// TEST FIXTURE: [FailingCatalogue] for the tab, the invented models for
/// the home screen.
class FailingCatalogueAsFixed extends FixedCatalogue {
  /// The catalogue.
  FailingCatalogueAsFixed() : super(inventedCatalogue());

  @override
  Future<ListAbout?> about(int definitionId) =>
      FailingCatalogue().about(definitionId);
}
