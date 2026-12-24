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

// The lines "heading: value" of the worksheet drawn cell by cell, on the
// REAL shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart) on
// a phone of 412 x 915 dp, with the real routes and parts of the
// application.
//
// Decision D76 (c): a line does not repeat the sign of its unit. On a
// device the line of the linearity read "%: 95.55%" (docs/step-7/
// trip-release-package-2.md, "WHAT STILL LOOKS WRONG", 2): where the heading
// of a column, trimmed, is exactly the symbol of the unit of its value, the
// value is drawn without it; every other line keeps its unit; a screen
// reader hears the unit once.
//
// Decision D76 (g): a screen reader hears an empty cell. The empty value of
// a line ("/ .21", "Actual", "%" before their values exist) put its spoken
// label on a box with no height, which Flutter drops from the semantics
// tree (docs/step-7/reviews/m5/round-k5-review.md, "Should" 1 and 3); and
// each line was two or three nodes. Each line is now ONE node that says the
// cell, the column and the value, or that nothing is entered yet, once.
// These tests read the semantics TREE (find.bySemanticsLabel under
// ensureSemantics).
//
// No value of the domain is typed here: the values shown are those that the
// real repository computed from the INVENTED readings of
// real_sidewinder_reads.dart.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/parts/part_texts.dart';

import '../../../data/repositories/runs_repository_support.dart';
import '../../run_closing/closing_fixtures.dart';
import '../real_sidewinder_reads.dart';

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The part of the worksheet at the row [rowKey].
Finder _part(String rowKey) =>
    find.byKey(ValueKey('worksheet:$rowKey:$w1'), skipOffstage: false);

/// The nodes of the semantics TREE, in the part of the row [rowKey], whose
/// label is [label]: the worksheet is drawn twice, at the readings in air
/// and at the readings in oxygen, with the same cells and columns. A node
/// that Flutter dropped from the tree (a node with no size, not merged into
/// its parent) is not counted: only the nodes reached from the root of the
/// tree are.
Iterable<SemanticsNode> _heardIn(
  WidgetTester tester,
  String rowKey,
  String label,
) {
  final inTree = <SemanticsNode>{};
  void visit(SemanticsNode node) {
    inTree.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return {
    for (final element
        in find
            .descendant(
              of: _part(rowKey),
              matching: find.bySemanticsLabel(label, skipOffstage: false),
              skipOffstage: false,
            )
            .evaluate())
      ?element.renderObject?.debugSemantics,
  }.where(inTree.contains);
}

/// The label of the cell at [position] in the column [heading], as the part
/// names it.
String _label(int position, String heading) =>
    en.worksheetFieldLabel(en.worksheetCellName(position), heading);

/// The heading of the column [columnId] of [sheet], in English.
String _heading(RunWorksheetView sheet, String columnId) =>
    switch (sheet.columns.singleWhere((c) => c.columnId == columnId).label) {
      Known(value: final LocalizedText text) => text.entries['en']!,
      _ => throw StateError('no heading for $columnId'),
    };

/// The view of [state], the run opened on it, the part of [rowKey] in view.
Future<RunView> _open(
  WidgetTester tester,
  RealRunState state,
  String rowKey,
) async {
  _phone(tester);
  final reads = await realSidewinderReads(tester);
  final view = changedAt(reads[state]!, systemNow());
  await startOnRun(tester, fakeRunsWith(view));
  expect(
    find.descendant(
      of: _part(rowKey),
      matching: find.byKey(const Key('worksheetCells'), skipOffstage: false),
      skipOffstage: false,
    ),
    findsOneWidget,
    reason: 'drawn cell by cell on a phone',
  );
  return view;
}

/// A widget test with the semantics tree built, as a screen reader reads it.
void _withSemantics(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  final semantics = tester.ensureSemantics();
  await body(tester);
  semantics.dispose();
});

void main() {
  _withSemantics('decision D76 (c): in the row of the readings in air, with '
      'values typed, the line of the column "%" draws its value without the '
      'sign of its unit; a screen reader hears it with its unit, once', (
    tester,
  ) async {
    final view = await _open(tester, RealRunState.running, r11);
    final sheet = sheetOf(view, r11, w1);
    final percent = _heading(sheet, c4);
    final index = sheet.columns.indexWhere((c) => c.columnId == c4);
    var seen = 0;
    for (final line in sheet.lines) {
      final p = line.position.position;
      final cell = line.cells[index];
      if (cell case RunWorksheetComputed(
        computation: ShownNumber(:final value),
      )) {
        seen++;
        final number = partNumber(value, '.');
        final shown = find.descendant(
          of: _part(r11),
          matching: find.byKey(
            ValueKey('worksheetShown:$p:$c4'),
            skipOffstage: false,
          ),
          skipOffstage: false,
        );
        expect(tester.widget<Text>(shown).data, number, reason: 'cell $p');
        expect(tester.widget<Text>(shown).data, isNot(contains('%')));
        final heard = en.worksheetValueLabel(
          _label(p, percent),
          en.worksheetValuePercent(number),
        );
        expect(_heardIn(tester, r11, heard), hasLength(1), reason: heard);
      }
    }
    expect(seen, greaterThan(0), reason: 'the view computes the linearity');
  });

  _withSemantics('decision D76 (c): every other line keeps its unit: in the '
      'row of the readings in oxygen, the readings in air are drawn with '
      '"mV" in the line "MV:"', (tester) async {
    final view = await _open(tester, RealRunState.running, r42);
    final sheet = sheetOf(view, r42, w1);
    final mv = _heading(sheet, c1);
    final values = find.descendant(
      of: _part(r42),
      matching: find.byKey(
        const Key('runNumberFieldValue'),
        skipOffstage: false,
      ),
      skipOffstage: false,
    );
    expect(values, findsNWidgets(sheet.lines.length));
    for (final element in values.evaluate()) {
      expect((element.widget as Text).data, endsWith(' mV'));
    }
    // The heading is not the unit: the rule leaves it as it is.
    expect(mv.trim(), isNot('mV'));
  });

  _withSemantics('decision D76 (g): in the row of the readings in air, '
      'before any value exists, each empty line "/ .21", "Actual" and "%" '
      'is ONE node of the semantics tree that says the cell, the column, '
      'and that nothing is entered yet', (tester) async {
    final view = await _open(tester, RealRunState.ready, r11);
    final sheet = sheetOf(view, r11, w1);
    final ratio = _heading(sheet, c2);
    final actual = _heading(sheet, c3);
    final percent = _heading(sheet, c4);
    for (final line in sheet.lines) {
      final p = line.position.position;
      for (final heard in [
        en.worksheetEmptyLabel(_label(p, ratio)),
        en.runLabelledValue(_label(p, actual), en.runNoValue),
        en.worksheetEmptyLabel(_label(p, percent)),
      ]) {
        expect(_heardIn(tester, r11, heard), hasLength(1), reason: heard);
        // The node of the whole line: its value, its heading and an
        // empty box are merged into it, never nodes of their own.
        expect(
          _heardIn(tester, r11, heard).single.mergeAllDescendantsIntoThisNode,
          isTrue,
          reason: heard,
        );
      }
    }
  });

  _withSemantics('decision D76 (g): a line with a value is one node too: '
      'the heading is not a node of its own, and the value is heard once', (
    tester,
  ) async {
    final view = await _open(tester, RealRunState.running, r42);
    final sheet = sheetOf(view, r42, w1);
    final mv = _heading(sheet, c1);
    // The heading of a line, "MV:", is never a node of its own.
    expect(_heardIn(tester, r42, en.worksheetColumnHeading(mv)), isEmpty);
    // Each reading in air of the row of oxygen: one node with the cell, the
    // column and the value.
    final index = sheet.columns.indexWhere((c) => c.columnId == c1);
    for (final line in sheet.lines) {
      final p = line.position.position;
      final cell = line.cells[index];
      if (cell case RunWorksheetTyped(
        slot: RunValueSlot(entry: RunEntryNumber(:final number)),
      )) {
        final heard = en.runLabelledValue(
          _label(p, mv),
          en.worksheetValueMillivolts(partNumber(number, '.')),
        );
        expect(_heardIn(tester, r42, heard), hasLength(1), reason: heard);
        // The node of the whole line: its value, its heading and an
        // empty box are merged into it, never nodes of their own.
        expect(
          _heardIn(tester, r42, heard).single.mergeAllDescendantsIntoThisNode,
          isTrue,
          reason: heard,
        );
      }
    }
  });
}
