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

// The cells of a unit by position (lib/widgets/cell_age/unit_positions.dart),
// the part that the card of a unit on the home screen and the screen of a
// unit share (decisions D44 (x), D51 (f)), on INVENTED units and warnings
// (test/support/home_fixtures.dart): what a screen reader reads is what is
// drawn, in the order it is drawn, each warning after its own cell. The
// requirements are named by the tests of the home screen on the shipped
// files; this file proves the presentation.
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/widgets/cell_age/unit_positions.dart';

import '../../support/home_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: a unit of four positions: an info at 1, no cell at 2, a
/// cell with nothing to show at 3, a critical warning and a "cannot be
/// judged" at 4.
UnitToday _unit() => fixtureUnitToday(fixtureUnit(id: 1, cellCount: 4), {
  1: (
    CellAgeJudged(
      warnings: [
        ShownWarning(
          fixtureWarning(
            level: WarningLevel.info,
            cause: WarningCause.cellAgeNearing,
          ),
        ),
      ],
    ),
    fixtureBothDates(),
  ),
  3: (fixtureNothing(), fixtureBothDates()),
  4: (
    CellAgeJudged(
      warnings: [
        ShownWarning(
          fixtureWarning(
            level: WarningLevel.critical,
            cause: WarningCause.valueLimit,
            cellId: 3,
          ),
        ),
      ],
      cannotJudge: const [
        NotJudged(
          place: RunPlace(cellId: 3),
          what: null,
          why: Because(NotJudgedReason.generalRuleMissing),
        ),
      ],
    ),
    null,
  ),
});

void main() {
  testWidgets('drawn on its own (the screen of a unit): each line and each '
      'box is read in the order it is drawn, each warning after its own '
      'cell, and the lines given for one label are the same', (tester) async {
    final semantics = tester.ensureSemantics();
    final unit = _unit();
    late List<String> lines;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: applicationLocalizationsDelegates,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) {
                lines = UnitPositions.lines(context, unit.positions, unit.unit);
                return UnitPositions(
                  positions: unit.positions,
                  unit: unit.unit,
                );
              },
            ),
          ),
        ),
      ),
    );
    final months = _en.ageMonths(fixtureMonths);
    final expected = [
      _en.homeCellLine(1, 'Fixture cell type'),
      _en.warningLine(
        _en.warningLevelInfo,
        _en.cellAgeNearingInstallation(months, fixtureReachedDay.format()),
      ),
      _en.homeCellNotEntered(2),
      _en.homeCellLine(4, 'Fixture cell type'),
      _en.warningLine(_en.warningLevelCritical, _en.cellWarningOther),
      _en.cellAgeCannotBeJudged(_en.cannotJudgeGeneralRule),
    ];
    expect(lines, expected);
    // What is drawn, top to bottom.
    final drawn = [
      for (final element in find.byType(Text).evaluate())
        (element.widget as Text).data!,
    ];
    expect(drawn, expected);
    // What a screen reader reads, in its order.
    final read = <String>[];
    void visit(SemanticsNode node) {
      final label = node.label;
      if (label.isNotEmpty) read.add(label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.getSemantics(find.byType(Scaffold)));
    expect(read, expected);
    semantics.dispose();
  });
}
