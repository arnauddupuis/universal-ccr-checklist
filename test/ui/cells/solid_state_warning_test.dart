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

// The warning of a solid state sensor on a model that does not officially
// support them: Arnaud's answer R9 (docs/step-7/questions-for-arnaud.md,
// line 326: "a) yes. b) a warning.", to the question of line 324; decision
// D117 (b), T2), on INVENTED units, cells and cell types held in memory
// (test/support/units_fixtures.dart). Every place that shows it: the form of
// a cell, the change of a cell, the screen of a cell, its line on the screen
// of the unit and on the home screen; at 100% and 200% text size.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/solid_state_support.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/widgets/cell_age/unit_cell_notices.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// CELL-06, REQUIREMENTS.md, line 138, and the answer that decides what the
/// application does with it.
const String _cell06 =
    'CELL-06, REQUIREMENTS.md, line 138: "The only CCR model on our list '
    'that officially supports solid state sensors is the Halcyon Symbios. '
    'Mixing them on a rEvo (2 solid state sensors and 3 galvanic) is an '
    'unsupported modification of the rEvo." Answer R9 (b), '
    'docs/step-7/questions-for-arnaud.md, line 326: "b) a warning."';

/// The text of the warning, as every place shows it.
final String _warning = _en.warningLine(
  _en.warningLevelWarning,
  _en.cellSolidStateNotSupported,
);

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The invented unit 5, of 3 cells; [positions] when given.
UnitSummary _unit({CalendarDate? archivedOn}) =>
    fixtureUnitWith(id: 5, name: 'Fixture unit five', archivedOn: archivedOn);

/// TEST FIXTURE: the cell 51 at position 1 of the unit 5: of the invented
/// solid state type when [solid], of the invented galvanic one otherwise.
CellView _cell({required bool solid}) => solid
    ? fixtureSolidCell(
        id: 51,
        unitId: 5,
        position: 1,
        installationDate: CalendarDate(2025, 6, 1),
      )
    : fixtureCellWith(
        id: 51,
        unitId: 5,
        position: 1,
        installationDate: CalendarDate(2025, 6, 1),
      );

/// The unit 5 with the cell 51 at its position 1 ([_cell]).
UnitDetail _unitWith({required bool solid, CalendarDate? archivedOn}) =>
    fixtureUnitDetail(
      _unit(archivedOn: archivedOn),
      positions: [
        PositionToday(1, [
          CellToday(_cell(solid: solid), fixtureNothing(), fixtureBothDates()),
        ]),
        PositionToday(2, const []),
        PositionToday(3, const []),
      ],
    );

/// The boxes of the warning drawn.
Finder get _boxes =>
    find.byWidgetPredicate((w) => w is NoticeBox && w.text == _warning);

/// Starts the application on [units] (and [home] on the home screen), then
/// opens [open] when given.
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

/// The one box of the warning is drawn, in the colours and with the icon of
/// the level warning (REQUIREMENTS.md, line 89: "warning (in orange)").
Future<void> _expectWarning(WidgetTester tester) async {
  await scrollTo(tester, _boxes);
  expect(_boxes, findsOneWidget);
  final box = tester.widget<NoticeBox>(_boxes);
  expect(box.style, _colours.warning);
  expect(
    find.descendant(of: _boxes, matching: find.byIcon(_colours.warning.icon)),
    findsOneWidget,
  );
}

void main() {
  test('CELL-06: no shipped model officially supports solid state sensors '
      'today, so the warning is decided for every model; it is told by the '
      'kind that the cell types file gives, never by a name: a galvanic '
      'kind, a kind left open and a type no longer shipped warn nothing. '
      '$_cell06', () {
    final unit = _unit();
    expect(modelOfficiallySupportsSolidStateSensors(unit), isFalse);
    expect(
      solidStateSensorWarns(const Known(CellKind.solidState), unit),
      isTrue,
    );
    expect(
      solidStateSensorWarns(const Known(CellKind.galvanic), unit),
      isFalse,
    );
    expect(solidStateSensorWarns(const Undecided('fixture.Q6'), unit), isFalse);
    expect(solidStateSensorWarns(null, unit), isFalse);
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

      testWidgets('CELL-06: the form of a new cell offers every cell type '
          '(R9 (a): "a) yes") and shows the warning as soon as a solid state '
          'sensor is chosen, and not for a galvanic one or a type whose kind '
          'is open; it blocks nothing: the cell is saved. $_cell06', (
        tester,
      ) async {
        await big(tester);
        final units = fixtureCellUnits(units: [_unitWith(solid: false)]);
        await _start(
          tester,
          units,
          open: (c) => UnitsRoutes.openNewCell(c, 5, 2),
        );
        final shown = [
          for (final tile in tester.widgetList<RadioListTile<int>>(
            find.byType(RadioListTile<int>),
          ))
            tile.value,
        ];
        expect(shown, [for (final t in fixtureCellTypes()) t.id]);
        expect(_boxes, findsNothing);
        await tapScrolled(
          tester,
          find.byKey(const ValueKey('type:fixture.CT')),
        );
        expect(_boxes, findsNothing);
        await tapScrolled(
          tester,
          find.byKey(const ValueKey('type:fixture.CT-open')),
        );
        expect(_boxes, findsNothing);
        await tapScrolled(
          tester,
          find.byKey(const ValueKey('type:fixture.CT-solid')),
        );
        await _expectWarning(tester);
        expect(tester.takeException(), isNull);
        await tapScrolled(tester, find.byKey(const Key('saveCell')));
        expect(units.addedCells.single.cellTypeId, 2);
      });

      testWidgets('CELL-06: the correction of a solid state sensor, also on '
          'an archived unit where only its dates change, shows the warning; '
          'chosen galvanic, it goes. $_cell06', (tester) async {
        await big(tester);
        final solid = fixtureCellDetail(_cell(solid: true), unit: _unit());
        await _start(
          tester,
          fixtureCellUnits(cells: [solid]),
          open: (c) => UnitsRoutes.openCellEdit(c, 51),
        );
        await _expectWarning(tester);
        await tapScrolled(
          tester,
          find.byKey(const ValueKey('type:fixture.CT')),
        );
        expect(_boxes, findsNothing);
      });

      testWidgets('CELL-06: on an archived unit, the type of a solid state '
          'sensor is not changed, and the warning is shown beside it. '
          '$_cell06', (tester) async {
        await big(tester);
        final solid = fixtureCellDetail(
          _cell(solid: true),
          unit: _unit(archivedOn: CalendarDate(2026, 11, 2)),
        );
        await _start(
          tester,
          fixtureCellUnits(cells: [solid]),
          open: (c) => UnitsRoutes.openCellEdit(c, 51),
        );
        expect(find.byType(RadioListTile<int>), findsNothing);
        await _expectWarning(tester);
      });

      testWidgets('CELL-06: the change of a cell shows the warning for a '
          'solid state sensor chosen as the new cell, and not for a galvanic '
          'one. $_cell06', (tester) async {
        await big(tester);
        await _start(
          tester,
          fixtureCellUnits(units: [_unitWith(solid: false)]),
          open: (c) => UnitsRoutes.openChangeCell(c, 5, 1),
        );
        expect(_boxes, findsNothing);
        await tapScrolled(
          tester,
          find.byKey(const ValueKey('type:fixture.CT-solid')),
        );
        await _expectWarning(tester);
        await tapScrolled(
          tester,
          find.byKey(const ValueKey('type:fixture.CT')),
        );
        expect(_boxes, findsNothing);
      });

      testWidgets('CELL-06: the screen of an installed solid state sensor '
          'shows the warning; that of a galvanic cell does not. $_cell06', (
        tester,
      ) async {
        await big(tester);
        final units = fixtureCellUnits(
          cells: [
            fixtureCellDetail(_cell(solid: true), unit: _unit()),
            fixtureCellDetail(
              fixtureCellWith(id: 52, unitId: 5, position: 2),
              unit: _unit(),
            ),
          ],
        );
        await _start(tester, units, open: (c) => UnitsRoutes.openCell(c, 51));
        await _expectWarning(tester);
        Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
        await tester.pumpAndSettle();
        unawaited(
          UnitsRoutes.openCell(tester.element(find.byType(HomeScreen)), 52),
        );
        await tester.pumpAndSettle();
        expect(_boxes, findsNothing);
      });

      testWidgets('CELL-06: on the screen of its unit, the solid state sensor '
          'shows the warning under its row, and no other cell does. '
          '$_cell06', (tester) async {
        await big(tester);
        await _start(
          tester,
          fixtureCellUnits(units: [_unitWith(solid: true)]),
          open: (c) => AppNavigation.openUnit(c, 5),
        );
        await _expectWarning(tester);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('position:1')),
            matching: _boxes,
          ),
          findsOneWidget,
        );
      });

      testWidgets('CELL-06: on the home screen, the card of the unit gives the '
          'line of the solid state sensor and the warning under it, and its '
          'one label reads it with the word of its level; a galvanic cell '
          'with nothing to say draws nothing. $_cell06', (tester) async {
        final semantics = tester.ensureSemantics();
        await big(tester);
        final solid = _unitWith(solid: true).today;
        await _start(
          tester,
          fixtureCellUnits()..home = HomeUnits([solid], defaultUnitId: null),
        );
        await _expectWarning(tester);
        expect(
          find.text(_en.homeCellLine(1, 'Fixture solid type')),
          findsOneWidget,
        );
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
        expect(tester.takeException(), isNull);
        semantics.dispose();
      });

      testWidgets('a galvanic cell with nothing to say on the home screen '
          'still draws nothing (decision D44 (f))', (tester) async {
        await big(tester);
        final galvanic = _unitWith(solid: false).today;
        await _start(
          tester,
          fixtureCellUnits()..home = HomeUnits([galvanic], defaultUnitId: null),
        );
        expect(_boxes, findsNothing);
        expect(
          find.text(_en.homeCellLine(1, 'Fixture cell type')),
          findsNothing,
        );
      });
    });
  }
}
