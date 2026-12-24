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

// What a screen reader reads of the run screen follows what is drawn
// (rules R3.21 and R8.12 of docs/step-5/research/uiux.md): the order of the
// nodes of a step row (its box, its text and state, its second control) and
// of a value per cell (one field per cell, in the order of the positions,
// each named by its step and its cell). On the INVENTED view of
// run_fixtures.dart.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The labels and tooltips of every node of the screen, in the order a
/// screen reader goes through them.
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

int _indexOf(List<String> order, String text) {
  final at = order.indexWhere((said) => said.contains(text));
  expect(at, isNonNegative, reason: '"$text" is not read; read: $order');
  return at;
}

void main() {
  testWidgets('a step row is read as it is drawn: its box, which names the '
      'step by its number AND its text, then its state, then what a touch '
      'does; then its text, then its second control, then the next step '
      '(docs/step-7/reviews/m5/wave-2-review-s-a11y.md, "Should" 3: the box '
      'was read before its step and without its text)', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 6000);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
    final order = _readingOrder(tester);
    final box = _indexOf(
      order,
      _en.runBoxPass(
        '1',
        'Fixture step with a tick only',
        _en.runStateNotAnswered,
      ),
    );
    final text = _indexOf(
      order,
      _en.runNumbered('1', 'Fixture step with a tick only'),
    );
    final more = _indexOf(order, _en.runOtherAnswers('1'));
    final next = _indexOf(
      order,
      _en.runBoxPass(
        '2',
        'Fixture step at the depth of ____',
        _en.runStateNotAnswered,
      ),
    );
    expect(box, lessThan(text));
    expect(text, lessThan(more));
    expect(more, lessThan(next));
    // The state is read once, with the box, not again with the text.
    expect(order[text], isNot(contains(_en.runStateNotAnswered)));
    // An optional step says so in the label of its box.
    _indexOf(
      order,
      _en.runBoxPass(
        '7',
        'Fixture optional step with a text',
        _en.runStepStateOptional(_en.runStateNotAnswered),
      ),
    );
    semantics.dispose();
  });

  testWidgets('a value per cell is read one field per cell, in the order of '
      'the positions, each named by its step, its cell and its column, with '
      'its unit and whether it is required, before the next step', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 6000);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
    final order = _readingOrder(tester);
    final cells = [
      for (var p = 1; p <= 3; p++)
        _indexOf(
          order,
          _en.runStepValueSpoken(
            '4',
            _en.runCellValue('$p', 'Fixture typed one'),
          ),
        ),
    ];
    expect(cells[0], lessThan(cells[1]));
    expect(cells[1], lessThan(cells[2]));
    expect(order[cells[0]], contains('mV'));
    expect(order[cells[0]], contains(_en.runRequired));
    final step = _indexOf(
      order,
      _en.runNumbered(
        '4',
        'Fixture step that fills the first half of the worksheet',
      ),
    );
    final next = _indexOf(
      order,
      _en.runBoxPass(
        '5',
        'Fixture step with a percent: ____%',
        _en.runStateNotAnswered,
      ),
    );
    expect(step, lessThan(cells[0]));
    expect(cells[2], lessThan(next));
    semantics.dispose();
  });
}
