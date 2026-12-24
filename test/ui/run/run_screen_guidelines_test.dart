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

// The gate of M5 for the run screen (docs/step-7/reviews/m5/map-m5.md, C.2,
// "run_screen_guidelines_test.dart"): the text holds a contrast of 7:1 in
// the four themes (default P14 of the plan; rule R2.2 of
// docs/step-5/research/uiux.md), every target of the list is 64 dp at
// least (default P15; rule R1.2), and each row kind is scrolled into view
// on a small phone and checked there (rule R8.11). On the INVENTED view of
// run_fixtures.dart, which has every row kind of the Sidewinder list, with
// a warning of each level, an "at least" and a "not judged" placed on it.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import 'run_fixtures.dart';

final Map<String, ThemeData> _themes = {
  'light': AppThemes.light,
  'dark': AppThemes.dark,
  'light high contrast': AppThemes.lightHighContrast,
  'dark high contrast': AppThemes.darkHighContrast,
};

/// TEST FIXTURE: the view with a judgement of every way it reads.
RunView _judgedView() {
  RunJudgementView at(WarningLevel level) =>
      RunWarningAt(fixtureWarning(level, stepKey: 'fixture.R8'));
  return sidewinderShapedView(
    states: {
      'fixture.R8': AnswerState.failed,
      'fixture.R9': AnswerState.passed,
      'fixture.R15': AnswerState.skipped,
      'fixture.R13': AnswerState.passed,
    },
    blocks: {'fixture.V8': true},
    entries: {'fixture.V9': const RunEntryText('Fixture')},
    judged: {
      'fixture.R8': [
        at(WarningLevel.info),
        at(WarningLevel.warning),
        at(WarningLevel.critical),
        RunWarningAtLeast(
          fixtureWarning(WarningLevel.warning),
          mayBeHigher: const [WaitsFor('fixture.Q1')],
        ),
        const RunNotJudged(
          NotJudged(
            place: RunPlace(stepKey: 'fixture.R8'),
            what: null,
            why: WaitsFor('fixture.Q2'),
          ),
        ),
      ],
    },
  );
}

/// The rows of the view that stand for each row kind of the Sidewinder
/// list.
const Map<String, String> _kinds = {
  'header of the diver': 'fixture.H1',
  'header of the date': 'fixture.H2',
  'header of a value': 'fixture.H4',
  'step with a tick only': 'fixture.R8',
  'step with a placeholder': 'fixture.R9',
  'step with the ages of the cells': 'fixture.R10',
  'step with a worksheet': 'fixture.R11',
  'child note': 'fixture.R50',
  'step with a number': 'fixture.R13',
  'step with a text': 'fixture.R14',
  'optional step': 'fixture.R15',
  'step with a battery': 'fixture.R20',
  'step in hours and minutes': 'fixture.R22',
  'step whose unit is not decided': 'fixture.R24',
  'note': 'fixture.R32',
  'timed step': 'fixture.R35',
  'step with the second half of the worksheet': 'fixture.R42',
  'reminder': 'fixture.R47',
};

/// Every node of the semantics tree under [node] that a finger can touch,
/// with its rectangle on the screen.
void _touchable(
  SemanticsNode node,
  Matrix4 transform,
  List<(String, Rect)> out,
) {
  final matrix = transform.clone();
  final own = node.transform;
  if (own != null) matrix.multiply(own);
  final data = node.getSemanticsData();
  if (data.hasAction(SemanticsAction.tap) && !node.isMergedIntoParent) {
    out.add((data.label, MatrixUtils.transformRect(matrix, node.rect)));
  }
  node.visitChildren((child) {
    _touchable(child, matrix, out);
    return true;
  });
}

/// The touchable nodes of the list of the run that are on the screen: a
/// node cut by an edge of the list (scrolled half out of it) is left out,
/// its size there is not its size.
List<(String, Rect)> _targetsOnScreen(WidgetTester tester) {
  final out = <(String, Rect)>[];
  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) _touchable(root, Matrix4.identity(), out);
  }
  final list = tester.getRect(find.byKey(const Key('runList')));
  return [
    for (final target in out)
      if (list.contains(target.$2.center) &&
          target.$2.top > list.top + 0.5 &&
          target.$2.bottom < list.bottom - 0.5)
        target,
  ];
}

void main() {
  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    testWidgets('PLAT-08, "It must be readable in sunlight", and PLAT-09, '
        '"usable with wet hands (large touch targets)": in the $name theme, '
        'every text of the whole run screen holds 7:1 and every target of '
        'its list is 64 dp at least', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await pumpRunScreen(tester, fakeRunsWith(_judgedView()), theme: theme);
      // A view tall enough for the whole list.
      final scrollable = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const Key('runList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final hidden = scrollable.position.maxScrollExtent;
      tester.view.physicalSize = Size(800, 600 + hidden + 8);
      await tester.pumpAndSettle();
      await expectLater(
        tester,
        meetsGuideline(
          CustomMinimumContrastGuideline(
            finder: find.byType(Text),
            minimumRatio: 7,
          ),
        ),
      );
      final target = theme.extension<FieldSizes>()!.runScreenTouchTarget;
      final targets = _targetsOnScreen(tester);
      expect(targets.length, greaterThan(20));
      for (final (label, rect) in targets) {
        expect(
          math.min(rect.width, rect.height),
          greaterThanOrEqualTo(target),
          reason: '"$label" is ${rect.size}',
        );
      }
      semantics.dispose();
    });
  }

  testWidgets('PLAT-09, as above, on a small phone: each row kind of the '
      'Sidewinder list scrolled into view has its targets of 64 dp, and its '
      'text holds 7:1', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await pumpRunScreen(tester, fakeRunsWith(_judgedView()));
    for (final MapEntry(key: kind, value: key) in _kinds.entries) {
      final row = find.byWidgetPredicate(
        (w) => w is RunRow && w.row.key == key,
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: kind);
      for (final (label, rect) in _targetsOnScreen(tester)) {
        expect(
          math.min(rect.width, rect.height),
          greaterThanOrEqualTo(64),
          reason: '$kind: "$label" is ${rect.size}',
        );
      }
      await expectLater(
        tester,
        meetsGuideline(
          CustomMinimumContrastGuideline(
            finder: find.descendant(of: row, matching: find.byType(Text)),
            minimumRatio: 7,
          ),
        ),
        reason: kind,
      );
    }
    semantics.dispose();
  });

  testWidgets('PLAT-09, "usable with wet hands (large touch targets)": at '
      '200% text size on a small phone, in the five languages of the '
      'application, each row kind scrolled into view has its targets of 64 '
      'dp at least (docs/step-7/reviews/m5/wave-2-review-s-a11y.md, "Should" '
      '5: the check above runs in English at 100% only)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    final target = AppThemes.light
        .extension<FieldSizes>()!
        .runScreenTouchTarget;
    for (final language in ['en', 'fr', 'es', 'de', 'pl']) {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpRunScreen(
        tester,
        fakeRunsWith(_judgedView()),
        locale: Locale(language),
      );
      var checked = 0;
      for (final MapEntry(key: kind, value: key) in _kinds.entries) {
        final row = find.byWidgetPredicate(
          (w) => w is RunRow && w.row.key == key,
        );
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$language, $kind');
        for (final (label, rect) in _targetsOnScreen(tester)) {
          checked++;
          expect(
            math.min(rect.width, rect.height),
            greaterThanOrEqualTo(target),
            reason: '$language, $kind: "$label" is ${rect.size}',
          );
        }
      }
      expect(checked, greaterThan(_kinds.length), reason: language);
    }
    semantics.dispose();
  });

  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    testWidgets('PLAT-08, "It must be readable in sunlight": in the $name '
        'theme, what is TYPED in the fields (drawn by EditableText, not Text) '
        'holds 7:1 (docs/step-7/reviews/m5/wave-2-review-s-a11y.md, "Should" '
        '5)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 600);
      addTearDown(tester.view.reset);
      // INVENTED: a value typed in each kind of field.
      final view = sidewinderShapedView(
        entries: {
          'fixture.V1': RunEntryNumber(ExactDecimal.parse('12')),
          'fixture.V8': RunEntryNumber(ExactDecimal.parse('95')),
          'fixture.V9': const RunEntryText('Fixture'),
          'fixture.C1.1': RunEntryNumber(ExactDecimal.parse('10')),
        },
        notes: 'Fixture notes',
      );
      await pumpRunScreen(tester, fakeRunsWith(view), theme: theme);
      final scrollable = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byKey(const Key('runList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final hidden = scrollable.position.maxScrollExtent;
      tester.view.physicalSize = Size(800, 600 + hidden + 8);
      await tester.pumpAndSettle();
      final typed = find.byWidgetPredicate(
        (w) => w is EditableText && w.controller.text.isNotEmpty,
      );
      expect(typed, findsAtLeastNWidgets(5));
      await expectLater(
        tester,
        meetsGuideline(
          CustomMinimumContrastGuideline(finder: typed, minimumRatio: 7),
        ),
      );
    });

    testWidgets('PLAT-08 and PLAT-09, as above, on the sheet of the other '
        'answers of a step, opened: in the $name theme its texts hold 7:1 and '
        'its choices are 64 dp high at least (docs/step-7/reviews/m5/'
        'wave-2-review-s-a11y.md, "Should" 5)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      await pumpRunScreen(
        tester,
        // The optional step R15, passed: the sheet offers its three choices.
        fakeRunsWith(
          sidewinderShapedView(states: {'fixture.R15': AnswerState.passed}),
        ),
        theme: theme,
      );
      final more = find.byKey(const ValueKey('runMore.fixture.R15'));
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(sheet, findsOneWidget);
      final tiles = find.descendant(of: sheet, matching: find.byType(ListTile));
      expect(tiles, findsNWidgets(3));
      final target = theme.extension<FieldSizes>()!.runScreenTouchTarget;
      for (final tile in tiles.evaluate()) {
        final size = (tile.renderObject! as RenderBox).size;
        expect(size.height, greaterThanOrEqualTo(target));
      }
      await expectLater(
        tester,
        meetsGuideline(
          CustomMinimumContrastGuideline(
            finder: find.descendant(of: sheet, matching: find.byType(Text)),
            minimumRatio: 7,
          ),
        ),
      );
    });
  }
}
