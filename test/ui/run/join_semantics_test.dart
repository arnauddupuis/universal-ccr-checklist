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

// What a screen reader reads of a field of a part in the run screen (task G
// of the trip build; docs/step-7/reviews/m5/wave-2-review-s-a11y.md, "FOR THE
// NEXT WAVE", G): the field of a worksheet that the part asks of the screen
// is named by its step first, as the fields that the screen draws itself
// are (`runStepValueSpoken`), so that the same cell and column in two steps
// (R11 and R42 of the Sidewinder list) are told apart. On the INVENTED view
// of run_fixtures.dart, with the parts of M6 in the slot.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';

import 'join_fixtures.dart';
import 'run_fixtures.dart' show fakeRunsWith, sidewinderShapedView;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The labels of every node of the screen.
List<String> _labels(WidgetTester tester) {
  final out = <String>[];
  void visit(SemanticsNode node) {
    final label = node.getSemanticsData().label;
    if (label.isNotEmpty) out.add(label);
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

void main() {
  testWidgets('a field of the worksheet part is named by its step, then its '
      'cell and its column', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 8000);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    final view = sidewinderShapedView();
    final sheetRows = [
      for (final row in view.rows)
        if (row.worksheets.isNotEmpty && row.number != null) row,
    ];
    expect(sheetRows, isNotEmpty);
    await pumpJoinedScreen(
      tester,
      () async => fakeRunsWith(view),
      clock: FixtureClock(t0),
      alerts: FakeTimerAlerts(),
    );
    expect(find.byType(WorksheetPart), findsWidgets);
    final labels = _labels(tester);
    for (final row in sheetRows) {
      // What is read before the label of the column, in the language of the
      // screen: the step, then the cell.
      const cut = '\u0000';
      final said = _en
          .runStepValueSpoken(
            '${row.number}',
            _en.worksheetFieldLabel(_en.worksheetCellName(1), cut),
          )
          .split(cut)
          .first;
      expect(
        labels.where((l) => l.startsWith(said)),
        isNotEmpty,
        reason:
            'no field of step ${row.number} is read as "$said…"; '
            'read: $labels',
      );
    }
    // Every field that a worksheet part asks of the screen is named so.
    for (final row in sheetRows) {
      final part = find.byWidgetPredicate(
        (w) => w is WorksheetPart && w.part.row.key == row.key,
      );
      final fields = tester.widgetList<RunNumberField>(
        find.descendant(of: part, matching: find.byType(RunNumberField)),
      );
      expect(fields, isNotEmpty);
      for (final field in fields) {
        expect(
          field.spokenName,
          _en.runStepValueSpoken('${row.number}', field.label),
        );
      }
    }
    semantics.dispose();
  });

  test('the view of the fixture holds a worksheet with typed cells', () {
    final typed = [
      for (final row in sidewinderShapedView().rows)
        for (final sheet in row.worksheets)
          for (final line in sheet.lines)
            for (final cell in line.cells)
              if (cell is RunWorksheetTyped) cell,
    ];
    expect(typed, isNotEmpty);
  });
}
