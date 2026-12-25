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

// CELL-37. REQUIREMENTS.md, line 137: "When none of the cells of a unit are
// entered, the application warns that cells of the unit are not entered: it
// is a critical warning (red)."
//
// The critical warning of a unit with none of its cells entered: Arnaud's
// answer R10 (docs/step-7/questions-for-arnaud.md, line 330: "a) yes. b)
// critical.", to the question of line 328; decision D117 (b), T2), on
// INVENTED units held in memory (test/support/units_fixtures.dart): on the
// home screen (the card of the unit) and on the screen of the unit, in place
// of the neutral lines of its positions; a unit with SOME of its positions
// entered keeps its neutral lines (its level is follow-up FU3); at 100% and
// 200% text size.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/widgets/cell_age/unit_cell_notices.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// The answer that the tests prove. No sentence of REQUIREMENTS.md says it
/// yet (decision D117 (b), T4 proposes one for his yes).
const String _r10 =
    'R10, docs/step-7/questions-for-arnaud.md, line 328: "(a) Does the '
    'application warn that cells of the unit are not entered? (b) If yes, '
    'at which level, and is it the same for a unit with only some of its '
    'positions entered?"; line 330: "a) yes. b) critical."';

/// The text of the warning.
final String _warning = _en.warningLine(
  _en.warningLevelCritical,
  _en.homeCellsNotEntered,
);

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE: the invented unit 5 of 3 cells, the cells of [entered]
/// positions installed.
UnitDetail _unit(Set<int> entered, {CalendarDate? archivedOn}) =>
    fixtureUnitDetail(
      fixtureUnitWith(id: 5, name: 'Fixture unit five', archivedOn: archivedOn),
      positions: [
        for (var p = 1; p <= 3; p++)
          PositionToday(p, [
            if (entered.contains(p))
              CellToday(
                fixtureCellWith(id: 50 + p, unitId: 5, position: p),
                fixtureNothing(),
                fixtureBothDates(),
              ),
          ]),
      ],
    );

Finder get _boxes =>
    find.byWidgetPredicate((w) => w is NoticeBox && w.text == _warning);

Future<void> _start(
  WidgetTester tester,
  RecordingUnits units, {
  Future<void> Function(BuildContext context)? open,
}) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  if (open != null) {
    unawaited(open(tester.element(find.byType(HomeScreen))));
    await tester.pumpAndSettle();
  }
}

RecordingUnits _home(UnitDetail unit) =>
    fixtureCellUnits(units: [unit])
      ..home = HomeUnits([unit.today], defaultUnitId: null);

void main() {
  test('R10: a unit is "none entered" when it has positions and no cell is '
      'installed at any; one cell entered, or every cell, is not. $_r10', () {
    expect(noCellEntered(_unit({}).today.positions), isTrue);
    expect(noCellEntered(_unit({2}).today.positions), isFalse);
    expect(noCellEntered(_unit({1, 2, 3}).today.positions), isFalse);
    expect(noCellEntered(const []), isFalse);
  });

  for (final scale in [1.0, 2.0]) {
    final size = '${(scale * 100).round()}% text size';
    group('at $size', () {
      // A small phone, 360x640 dp (rule R8.13 of
      // docs/step-5/research/uiux.md), with the text at [scale].
      Future<void> big(WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }

      testWidgets('R10: on the home screen, the card of a unit with none of '
          'its cells entered shows ONE critical warning, red with its icon, '
          'in place of the neutral lines of its positions; its one label '
          'reads it. $_r10', (tester) async {
        final semantics = tester.ensureSemantics();
        await big(tester);
        await _start(tester, _home(_unit({})));
        await scrollTo(tester, _boxes);
        expect(_boxes, findsOneWidget);
        final box = tester.widget<NoticeBox>(_boxes);
        expect(box.style, _colours.critical);
        expect(
          find.descendant(
            of: _boxes,
            matching: find.byIcon(_colours.critical.icon),
          ),
          findsOneWidget,
        );
        for (var p = 1; p <= 3; p++) {
          expect(find.text(_en.homeCellNotEntered(p)), findsNothing);
        }
        // The one node of the card (home_screen_test.dart reads it so).
        final label = tester
            .getSemantics(
              find.descendant(
                of: find.byKey(const ValueKey('unit:5')),
                matching: find.byType(InkWell),
              ),
            )
            .label;
        expect(label, contains(_warning));
        expect(label, isNot(contains(_en.homeCellNotEntered(1))));
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });

      testWidgets('R10: on the screen of a unit with none of its cells '
          'entered, ONE critical warning in place of the neutral lines, and '
          'each position keeps its button, which says its position and opens '
          'the form of a new cell there. $_r10', (tester) async {
        await big(tester);
        await _start(
          tester,
          fixtureCellUnits(units: [_unit({})]),
          open: (c) => AppNavigation.openUnit(c, 5),
        );
        await scrollTo(tester, _boxes);
        expect(_boxes, findsOneWidget);
        expect(tester.widget<NoticeBox>(_boxes).style, _colours.critical);
        for (var p = 1; p <= 3; p++) {
          expect(find.text(_en.homeCellNotEntered(p)), findsNothing);
          final button = find.byKey(ValueKey('enterCell:$p'));
          await scrollTo(tester, button);
          expect(
            find.descendant(
              of: button,
              matching: find.text(_en.unitEnterCellAt(p)),
            ),
            findsOneWidget,
          );
        }
        await tapScrolled(tester, find.byKey(const ValueKey('enterCell:2')));
        final opened = tester.widget<CellFormScreen>(
          find.byType(CellFormScreen),
        );
        expect((opened.unitId, opened.position), (5, 2));
        expect(tester.takeException(), isNull);
      });

      testWidgets('FU3 is open: a unit with SOME of its positions entered '
          'gets no critical warning in this round; its empty positions keep '
          'their neutral line, on the home screen and on its screen '
          '(decision D117 (b): "the unit with some cells entered waits for '
          'FU3")', (tester) async {
        await big(tester);
        final some = _unit({2});
        await _start(tester, _home(some));
        expect(_boxes, findsNothing);
        await scrollTo(tester, find.text(_en.homeCellNotEntered(1)));
        expect(find.text(_en.homeCellNotEntered(1)), findsOneWidget);
        expect(find.text(_en.homeCellNotEntered(3)), findsOneWidget);
        unawaited(
          AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), 5),
        );
        await tester.pumpAndSettle();
        expect(_boxes, findsNothing);
        for (final p in [1, 3]) {
          final line = find.text(_en.homeCellNotEntered(p));
          await scrollTo(tester, line);
          expect(line, findsOneWidget);
          final button = find.byKey(ValueKey('enterCell:$p'));
          await scrollTo(tester, button);
          expect(
            find.descendant(of: button, matching: find.text(_en.unitEnterCell)),
            findsOneWidget,
          );
        }
      });

      testWidgets('R10: a unit with every cell entered gets no such warning', (
        tester,
      ) async {
        await big(tester);
        await _start(tester, _home(_unit({1, 2, 3})));
        expect(_boxes, findsNothing);
      });

      testWidgets('an archived unit, where no cell is entered (decision D44 '
          '(w)), gets no such warning: its positions keep their neutral line', (
        tester,
      ) async {
        await big(tester);
        await _start(
          tester,
          fixtureCellUnits(
            units: [_unit({}, archivedOn: CalendarDate(2026, 11, 2))],
          ),
          open: (c) => AppNavigation.openUnit(c, 5),
        );
        expect(_boxes, findsNothing);
        final line = find.text(_en.homeCellNotEntered(1));
        await scrollTo(tester, line);
        expect(line, findsOneWidget);
      });
    });
  }
}
