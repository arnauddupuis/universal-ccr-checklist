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

// The rows of the run screen as a closed run and a record draw them (task
// K2 of the trip build, wave 4; the history draws its records with these
// rows, read only): the header rows with ONE colon on the real Sidewinder
// labels, the box that takes no touch says no touch, and the ages of the
// cells say where they come from. The labels of the header rows are read
// from the generated Sidewinder file; every other text, date and cell is an
// INVENTED test fixture (run_fixtures.dart).
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart' show RunMessage;
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// Every text drawn on the screen.
List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.byType(Text, skipOffstage: false),
  ))
    ?text.data,
];

/// The labels of every node of the screen, in the order a screen reader
/// goes through them.
List<String> _readingOrder(WidgetTester tester) {
  final out = <String>[];
  void visit(SemanticsNode node) {
    final label = node.getSemanticsData().label;
    if (label.isNotEmpty) out.add(label);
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

void main() {
  group('the header rows: one colon (wave-3-review-h.md, "Should" 2; '
      'wave-3-review-h-domain.md, D3)', () {
    testWidgets('a closed run of the shipped Sidewinder list shows each '
        'header line with the label of the list and ONE colon, never "::"', (
      tester,
    ) async {
      final view = shippedSidewinderView(state: RunState.completed);
      await pumpRunScreen(tester, fakeRunsWith(view));
      String label(HeaderField field) =>
          (view.headers.singleWhere((row) => row.field == field).text.single
                  as Known<LocalizedText>)
              .value['en']!;
      // The labels of the shipped list end with a colon: the case this
      // test is about.
      for (final field in [
        HeaderField.diver,
        HeaderField.date,
        HeaderField.location,
        HeaderField.buddy,
      ]) {
        expect(label(field), endsWith(':'), reason: '$field');
      }
      final head = view.head;
      String withoutColon(String text) => text.substring(0, text.length - 1);
      final fields = [
        HeaderField.diver,
        HeaderField.date,
        HeaderField.location,
        HeaderField.buddy,
      ];
      final values = [
        view.diverName!,
        _en.runDateAndTime(head.date.format(), head.time!.format()),
        _en.runNoValue,
        _en.runNoValue,
      ];
      final texts = _texts(tester);
      for (final (i, field) in fields.indexed) {
        final line = _en.runLabelledValue(
          withoutColon(label(field)),
          values[i],
        );
        expect(texts, contains(line));
        // The label of the list, with its one colon, then the value.
        expect(line, '${label(field)} ${values[i]}');
      }
      expect(texts.where((t) => t.contains('::')), isEmpty);
    });

    testWidgets('a run in progress of the shipped list shows no "::" either', (
      tester,
    ) async {
      await pumpRunScreen(tester, fakeRunsWith(shippedSidewinderView()));
      expect(_texts(tester).where((t) => t.contains('::')), isEmpty);
    });
  });

  group('the box of a step that takes no touch (wave-3-review-h.md, '
      '"Should" 1; wave-3-review-h-domain.md, D2)', () {
    testWidgets('on a closed run, the box of an OPTIONAL step says so to a '
        'screen reader, as the row shows it (docs/step-7/reviews/m5/'
        'wave-4-review-k2.md, "Should" 3, fault M4; decision D69 (d))', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 6000);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            state: RunState.aborted,
            states: {'fixture.R15': AnswerState.skipped},
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('runBox.fixture.R15'))),
        matchesSemantics(
          label: _en.runBoxReadOnly(
            '7',
            _en.runStepStateOptional(_en.runStateSkipped),
          ),
          hasCheckedState: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('on a closed run, a screen reader hears the step and its '
        'state, and no touch: no button, no tap', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 6000);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            state: RunState.aborted,
            states: {
              'fixture.R8': AnswerState.failed,
              'fixture.R9': AnswerState.passed,
            },
          ),
        ),
      );
      final failed = find.byKey(const ValueKey('runBox.fixture.R8'));
      final passed = find.byKey(const ValueKey('runBox.fixture.R9'));
      expect(
        tester.getSemantics(failed),
        matchesSemantics(
          label: _en.runBoxReadOnly('1', _en.runStateFailed),
          hasCheckedState: true,
        ),
      );
      expect(
        tester.getSemantics(passed),
        matchesSemantics(
          label: _en.runBoxReadOnly('2', _en.runStatePassed),
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      final order = _readingOrder(tester);
      expect(
        order.where((said) => said.contains('touch')),
        isEmpty,
        reason: '$order',
      );
      semantics.dispose();
    });
  });

  group('the ages of the cells on a closed run (decision D68 (c))', () {
    testWidgets('a closed run says, under the ages of the cells, that they '
        'are computed from the cells as recorded today; a run in progress '
        'does not', (tester) async {
      await pumpRunScreen(
        tester,
        fakeRunsWith(sidewinderShapedView(state: RunState.completed)),
      );
      final ages = find.byWidgetPredicate(
        (w) => w is RunRow && w.row.key == 'fixture.R10',
      );
      expect(
        find.descendant(
          of: ages,
          matching: find.text(_en.runCellAgesFromToday),
        ),
        findsOneWidget,
      );
      // In the neutral line, never in the colours of a level.
      expect(
        find.ancestor(
          of: find.text(_en.runCellAgesFromToday),
          matching: find.byType(RunMessage),
        ),
        findsOneWidget,
      );
      expect(find.text(_en.runCellAgesFromToday), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
      expect(find.text(_en.runCellAgesFromToday), findsNothing);
    });

    testWidgets('a screen reader reads that line after the ages of the cells, '
        'and before the next step', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 6000);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final view = sidewinderShapedView(state: RunState.completed);
      await pumpRunScreen(tester, fakeRunsWith(view));
      final order = _readingOrder(tester);
      int at(String text) {
        final i = order.indexWhere((said) => said.contains(text));
        expect(i, isNonNegative, reason: '"$text" is not read; read: $order');
        return i;
      }

      final row = view.sections.single.rows.singleWhere(
        (r) => r.key == 'fixture.R10',
      );
      final slots = row.values.single.slots;
      final line = at(_en.runCellAgesFromToday);
      for (final slot in slots) {
        final age = slot.entry as RunEntryCellAge;
        final position = slot.position!.position.toString();
        final words = _en.ageMonths(age.age!.count.toInt());
        expect(
          at(_en.runCellAge(position, words, age.installationDate!.format())),
          lessThan(line),
        );
      }
      final next = view.sections.single.rows.singleWhere(
        (r) => r.key == 'fixture.R11',
      );
      expect(line, lessThan(at(_en.runBoxReadOnly('${next.number}', ''))));
      semantics.dispose();
    });
  });
}
