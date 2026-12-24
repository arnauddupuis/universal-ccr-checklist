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

// The worksheet drawn by the run screen when no part draws it (the
// fallback, RunWorksheetFallback) keeps the state of its fields when a
// computed cell appears above them (task G of the trip build, second part;
// docs/step-7/reviews/m5/wave-2-review-s-state.md, "Should" 1, probes P6
// and P6b): each child is keyed by its position and its column. On the fake
// runs repository with the INVENTED view of run_fixtures.dart, whose
// worksheet has a computed column before the typed column fixture.C3; a
// read that gives a reading of the cell 1 makes a computed cell appear
// above the field of the cell 2.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import '../../support/fake_runs_repository.dart';
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The text field of the cell [cell] of the column [valueKey].
Finder _cellField(String valueKey, int cell) => find.descendant(
  of: find.byWidgetPredicate(
    (w) =>
        w is RunNumberField &&
        w.slot.target?.valueKey == valueKey &&
        w.slot.position?.position == cell,
  ),
  matching: find.byType(TextField),
);

TextField _field(WidgetTester tester, Finder finder) =>
    tester.widget<TextField>(finder);

/// INVENTED: a number typed.
RunEntry _number(String text) => RunEntryNumber(ExactDecimal.parse(text));

Future<void> _done(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the read that makes a computed cell appear above the field '
      'that has the focus keeps the focus in that field (probe P6)', (
    tester,
  ) async {
    final runs = fakeRunsWith(sidewinderShapedView());
    await pumpRunScreen(tester, runs);
    expect(find.byType(RunWorksheetFallback), findsWidgets);
    final cell2 = _cellField('fixture.C3', 2);
    await tester.ensureVisible(cell2);
    await tester.pumpAndSettle();
    await tester.enterText(cell2, '5');
    await tester.pumpAndSettle();
    expect(_field(tester, cell2).focusNode!.hasFocus, isTrue);
    final before = find
        .byKey(const ValueKey('runWorksheet.cell.1.fixture.C4'))
        .evaluate()
        .length;
    await showRead(
      tester,
      runs,
      sidewinderShapedView(
        entries: {'fixture.C3.1': _number('4'), 'fixture.C3.2': _number('5')},
      ),
    );
    // The read did make something appear above the field.
    expect(
      find.byKey(const ValueKey('runWorksheet.cell.1.fixture.C4')).evaluate(),
      hasLength(greaterThan(before)),
    );
    expect(_field(tester, cell2).focusNode!.hasFocus, isTrue);
    expect(_field(tester, cell2).controller!.text, '5');
  });

  testWidgets('a text whose save failed is kept, with its "not saved", when '
      'a read makes a computed cell appear above it (probe P6b)', (
    tester,
  ) async {
    final runs = fakeRunsWith(sidewinderShapedView())
      ..failures[FakeRunWrite.saveNumber] = StateError('INVENTED failure');
    await pumpRunScreen(tester, runs);
    final cell2 = _cellField('fixture.C3', 2);
    await tester.ensureVisible(cell2);
    await tester.pumpAndSettle();
    await tester.enterText(cell2, '5');
    await tester.pumpAndSettle();
    await _done(tester);
    expect(find.text(_en.runNotSaved), findsOneWidget);
    await showRead(
      tester,
      runs,
      sidewinderShapedView(entries: {'fixture.C3.1': _number('4')}),
    );
    expect(_field(tester, _cellField('fixture.C3', 2)).controller!.text, '5');
    expect(find.text(_en.runNotSaved), findsOneWidget);
  });

  testWidgets('every child of the fallback has a key of its own', (
    tester,
  ) async {
    await pumpRunScreen(
      tester,
      fakeRunsWith(
        sidewinderShapedView(
          entries: {
            'fixture.C3.1': _number('4'),
            'fixture.C3.2': _number('5'),
            'fixture.C3.3': _number('6'),
          },
        ),
      ),
    );
    for (final sheet in tester.widgetList<RunWorksheetFallback>(
      find.byType(RunWorksheetFallback, skipOffstage: false),
    )) {
      final column = find.descendant(
        of: find.byWidget(sheet, skipOffstage: false),
        matching: find.byType(Column, skipOffstage: false),
        skipOffstage: false,
      );
      final children = tester.widget<Column>(column.first).children;
      expect(children, isNotEmpty);
      final keys = [for (final child in children) child.key];
      expect(keys, everyElement(isNotNull));
      expect(keys.toSet(), hasLength(keys.length));
    }
  });
}
