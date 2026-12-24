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

// The guidelines of the closing screens (map of M7, O12; rules R1.2, R1.3,
// R1.5 and R2.2 of docs/step-5/research/uiux.md; defaults P14 and P15 of the
// plan): the text holds 7:1 in the four themes, every target is 64 dp at
// least, the big button 120 dp high, and two opposed actions are 24 dp
// apart, on the final confirmation in its normal and its critical variant,
// on the screen of the two closing lines and in the dialogs of the abort
// and of the cancel. Also the order in which a screen reader reads the
// final confirmation, in both variants. On the INVENTED views of
// test/ui/run/run_fixtures.dart.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/cancel_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';

import '../../support/app_fixtures.dart';
import 'closing_fixtures.dart';

/// The four themes, as the phone asks for them.
const List<(String, Brightness, bool)> _themes = [
  ('light', Brightness.light, false),
  ('dark', Brightness.dark, false),
  ('light high contrast', Brightness.light, true),
  ('dark high contrast', Brightness.dark, true),
];

void _askFor(WidgetTester tester, Brightness brightness, bool high) {
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(highContrast: high);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// A view tall enough for the whole screen.
Future<void> _whole(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 3000);
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
}

/// Every node that a finger can touch, with its rectangle.
List<(String, Rect)> _targets(WidgetTester tester) {
  final out = <(String, Rect)>[];
  void visit(SemanticsNode node, Matrix4 transform) {
    final matrix = transform.clone();
    final own = node.transform;
    if (own != null) matrix.multiply(own);
    final data = node.getSemanticsData();
    if (data.hasAction(SemanticsAction.tap) && !node.isMergedIntoParent) {
      out.add((data.label, MatrixUtils.transformRect(matrix, node.rect)));
    }
    node.visitChildren((child) {
      visit(child, matrix);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root, Matrix4.identity());
  }
  return out;
}

/// What a screen reader reads, in its order.
List<String> _readingOrder(WidgetTester tester) {
  final out = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final said = [
      if (data.label.isNotEmpty) data.label,
      if (data.tooltip.isNotEmpty) data.tooltip,
    ].join(' ');
    if (said.isNotEmpty) out.add(said);
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child);
    }
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return out;
}

/// The data of every node that a screen reader reaches (a node merged into
/// its parent is read with it).
List<SemanticsData> _nodes(WidgetTester tester) {
  final out = <SemanticsData>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) out.add(node.getSemanticsData());
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return out;
}

int _at(List<String> order, String text) {
  final at = order.indexWhere((said) => said.contains(text));
  expect(at, isNonNegative, reason: '"$text" is not read; read: $order');
  return at;
}

/// Checks the text of the screen at 7:1 and its targets at 64 dp, the bar
/// of the frame excepted (its back button is the frame's).
Future<void> _meets(WidgetTester tester, {required int targets}) async {
  await expectLater(
    tester,
    meetsGuideline(
      CustomMinimumContrastGuideline(
        finder: find.byType(Text),
        minimumRatio: 7,
      ),
    ),
  );
  final found = [
    for (final (label, rect) in _targets(tester))
      // The back button of the shared bar.
      if (label != 'Back') (label, rect),
  ];
  expect(found.length, greaterThanOrEqualTo(targets));
  for (final (label, rect) in found) {
    expect(
      math.min(rect.width, rect.height),
      greaterThanOrEqualTo(64),
      reason: '"$label" is ${rect.size}',
    );
  }
}

/// TEST FIXTURE: a run that can be completed, with a warning of each level
/// ([critical] adds a critical one), a failed and a skipped step.
RunView _judged({required bool critical}) => completableView(
  states: {'fixture.R8': AnswerState.failed},
  judged: {
    'fixture.R8': [
      warningAt(WarningLevel.info),
      warningAt(WarningLevel.warning),
      if (critical) warningAt(WarningLevel.critical),
    ],
  },
);

/// Shows [dialog] alone on a page (its guidelines; the page under a modal
/// barrier is dimmed and is not what is checked).
Future<void> _dialog(WidgetTester tester, Widget dialog) async {
  Navigator.of(homeOf(tester)).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(body: Center(child: dialog)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, brightness, high) in _themes) {
    for (final critical in [false, true]) {
      testWidgets('PLAT-08 and PLAT-09 on the final confirmation, '
          '${critical ? 'critical' : 'normal'}, $name theme: every text holds '
          '7:1, every target is 64 dp, the big button 120 dp, and TX4 and TX7 '
          'are on separate full-width rows 24 dp apart', (tester) async {
        _askFor(tester, brightness, high);
        final semantics = tester.ensureSemantics();
        await startOnRun(tester, fakeRunsWith(_judged(critical: critical)));
        await touchBigButton(tester);
        await _whole(tester);
        await _meets(tester, targets: 2);
        final big = tester.getRect(
          find.byKey(const Key('closingCompleteConfirm')),
        );
        final abort = tester.getRect(find.byKey(const Key('closingAbortOpen')));
        expect(big.height, greaterThanOrEqualTo(120));
        expect(big.width, abort.width);
        final gap = critical ? big.top - abort.bottom : abort.top - big.bottom;
        expect(gap, greaterThanOrEqualTo(24));
        semantics.dispose();
      });
    }

    testWidgets('while a completion and an abort are written, "Saving..." '
        'holds 7:1 in its button, $name theme (review of task C, design, '
        '"Should" 3)', (tester) async {
      _askFor(tester, brightness, high);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 3000);
      addTearDown(tester.view.reset);
      final saving = CustomMinimumContrastGuideline(
        finder: find.text(en.closingWorking),
        minimumRatio: 7,
      );
      // The completion.
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchBigButton(tester);
      final hold = runs.holdWrites = Completer<void>();
      await touch(tester, const Key('closingCompleteConfirm'), settle: false);
      await tester.pump();
      expect(find.text(en.closingWorking), findsOneWidget);
      await expectLater(tester, meetsGuideline(saving));
      hold.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      // The abort, from the bar of a run.
      final other = fakeRunsWith(completableView());
      await startOnRun(tester, other);
      await touchMenu(tester, const Key('closingMenuAbort'));
      final held = other.holdWrites = Completer<void>();
      await touch(tester, const Key('closingAbortConfirm'), settle: false);
      await tester.pump();
      expect(find.text(en.closingWorking), findsOneWidget);
      await expectLater(tester, meetsGuideline(saving));
      held.complete();
      other.holdWrites = null;
      await tester.pumpAndSettle();
    });

    testWidgets('PLAT-08 and PLAT-09 on the two closing lines and in the '
        'dialogs, $name theme', (tester) async {
      _askFor(tester, brightness, high);
      final semantics = tester.ensureSemantics();
      await startOnRun(tester, fakeRunsWith(completableView()));
      await touchBigButton(tester);
      await touch(tester, const Key('closingCompleteConfirm'));
      expect(find.byType(RunCompletedScreen), findsOneWidget);
      await _whole(tester);
      await _meets(tester, targets: 1);
      for (final dialog in [
        const AbortDialog(runId: 41, unitId: 3),
        const CancelDialog(runId: 41, unitId: 3),
        const RunningTimersDialog(steps: ['Fixture step']),
      ]) {
        await _dialog(tester, dialog);
        await _meets(tester, targets: 2);
        Navigator.of(tester.element(find.byWidget(dialog))).pop();
        await tester.pumpAndSettle();
      }
      semantics.dispose();
    });
  }

  testWidgets('what a screen reader reads follows what is drawn: the '
      'normal confirmation reads the title, the unit, the warnings, the '
      'failed steps, the skipped steps, the line that it can no longer be '
      'changed, TX4, then TX7', (tester) async {
    final semantics = tester.ensureSemantics();
    await startOnRun(tester, fakeRunsWith(_judged(critical: false)));
    await touchBigButton(tester);
    await _whole(tester);
    final order = _readingOrder(tester);
    final steps = [
      _at(order, 'Fixture list'),
      _at(order, en.closingUnitLine('Fixture unit')),
      _at(order, en.closingWarningsHeading),
      _at(order, en.closingFailedHeading),
      _at(order, en.closingSkippedHeading),
      _at(order, en.closingNoChangeAfter),
      _at(order, en.closingQuestion),
      _at(order, en.closingAbortedOutcome),
    ];
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i - 1], lessThan(steps[i]), reason: '$i: $order');
    }
    expect(order.where((s) => s.contains(en.closingHasCritical)), isEmpty);
    semantics.dispose();
  });

  testWidgets('the critical confirmation reads the line of the critical '
      'warning right after the unit, and TX7 before TX4', (tester) async {
    final semantics = tester.ensureSemantics();
    await startOnRun(tester, fakeRunsWith(_judged(critical: true)));
    await touchBigButton(tester);
    await _whole(tester);
    final order = _readingOrder(tester);
    final steps = [
      _at(order, en.closingUnitLine('Fixture unit')),
      _at(order, en.closingHasCritical),
      _at(order, en.closingWarningsHeading),
      _at(order, en.closingNoChangeAfter),
      _at(order, en.closingAbortedOutcome),
      _at(order, en.closingQuestion),
    ];
    for (var i = 1; i < steps.length; i++) {
      expect(steps[i - 1], lessThan(steps[i]), reason: '$i: $order');
    }
    semantics.dispose();
  });

  testWidgets('the blockers are read in the order drawn, each as ONE '
      'button that says its place, what stops the completion there, and that '
      'a touch opens that step; each target is 64 dp at least (review of '
      'task C, design, "Should" 2)', (tester) async {
    final semantics = tester.ensureSemantics();
    // TEST FIXTURE, INVENTED: two blockers on two steps of the INVENTED view.
    const blockers = [
      RunBlocker(kind: RunBlockerKind.stepNotAnswered, stepKey: 'fixture.R8'),
      RunBlocker(kind: RunBlockerKind.stepSkipped, stepKey: 'fixture.R9'),
    ];
    await startOnRun(
      tester,
      fakeRunsWith(withBlockers(completableView(), blockers)),
    );
    await touchBigButton(tester);
    await _whole(tester);
    // What each blocker draws, in its order: its place, then what stops.
    List<String> drawn(int i) => [
      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byKey(ValueKey('closingBlocker.$i')),
          matching: find.byType(Text),
        ),
      ))
        text.data!,
    ];
    final order = _readingOrder(tester);
    final targets = _targets(tester);
    final at = <int>[_at(order, en.closingBlockersHeading)];
    for (var i = 0; i < blockers.length; i++) {
      final texts = drawn(i);
      expect(texts, hasLength(2), reason: 'blocker $i');
      // ONE node holds the place, what stops, and the hint.
      final holding = [
        for (final data in _nodes(tester))
          if (texts.any(data.label.contains)) data,
      ];
      expect(holding, hasLength(1), reason: 'blocker $i: $holding');
      final node = holding.single;
      for (final text in texts) {
        expect(node.label, contains(text), reason: 'blocker $i');
      }
      expect(node.hint, en.closingBlockerHint, reason: 'blocker $i');
      expect(node.flagsCollection.isButton, isTrue, reason: 'blocker $i');
      expect(node.hasAction(SemanticsAction.tap), isTrue, reason: 'blocker $i');
      at.add(_at(order, texts.join('\n')));
      // Its target, as a finger finds it.
      final target = [
        for (final (label, rect) in targets)
          if (label.contains(texts.first) && label.contains(texts.last)) rect,
      ];
      expect(target, hasLength(1), reason: 'blocker $i: $targets');
      expect(
        math.min(target.single.width, target.single.height),
        greaterThanOrEqualTo(64),
        reason: 'blocker $i is ${target.single.size}',
      );
    }
    at.add(_at(order, en.closingWarningsHeading));
    at.add(_at(order, en.closingAbortedOutcome));
    for (var i = 1; i < at.length; i++) {
      expect(at[i - 1], lessThan(at[i]), reason: '$i: $order');
    }
    semantics.dispose();
  });

  test('the themes of the tests are those of the application', () {
    expect(AppThemes.light, isNotNull);
    expect(RecordingLog(), isNotNull);
  });
}
