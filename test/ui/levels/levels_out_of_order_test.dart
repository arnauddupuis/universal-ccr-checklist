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

// The editor of the levels and the order of the levels of one reading:
// Arnaud's answer R11 (b) (docs/step-7/questions-for-arnaud.md, line 334:
// "b) no he may not", to line 332: "May a diver set the levels of one
// reading out of order, for example a warning below 8 mV while the critical
// level is below 9 mV?"; decision D117 (b), T2). On INVENTED levels
// (level_fixtures.dart): the refusal said in the dialog, and an edit set
// aside out of order said on its row, at 100% and 200% text size. The rule
// itself is proven on a database: test/data/repositories/level_order_test.dart.
// Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/level_dialog.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart' show scrollTo;
import 'level_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const String _r11b =
    'R11 (b), docs/step-7/questions-for-arnaud.md, line 334: "b) no he may '
    'not"';

/// TEST FIXTURE: the levels of every state, with the level 10, whose edit
/// (7.75 mV) is set aside out of order, shipped 8.75 mV.
List<EditableLevel> _levels() => [
  ...fixtureLevels(),
  EditableLevel(
    stored: CellTypeLevel(
      id: 10,
      levelKey: 'fixture.LV10',
      scope: LevelScope.type,
      cellTypeId: 1,
      quantity: 'millivoltsInAir',
      limit: fixtureBound(WarningLevel.warning, LimitSide.low, '7.75', 'mV'),
      edited: true,
    ),
    shipped: ShippedLevelRow(
      levelKey: 'fixture.LV10',
      scope: LevelScope.type,
      cellTypeKey: fixtureTypeA,
      quantity: 'millivoltsInAir',
      limit: fixtureBound(WarningLevel.warning, LimitSide.low, '8.75', 'mV'),
    ),
    edit: LevelEdit.setAside,
    outOfOrder: true,
  ),
];

Future<FakeLevelEditor> _open(WidgetTester tester, {int? levelId}) async {
  final editor = FakeLevelEditor()
    ..all = _levels()
    ..partLimits = {8: fixturePartLimits()};
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: FixedApplicationData(
      units: FakeUnitsRepository()..cellTypes = fixtureCellTypes(),
      levelEditor: editor,
    ),
  );
  unawaited(
    SettingsRoutes.openLevels(
      tester.element(find.byType(HomeScreen)),
      levelId: levelId,
    ),
  );
  await tester.pumpAndSettle();
  return editor;
}

List<String> _boxes(WidgetTester tester, int id) => [
  for (final box in tester.widgetList<NoticeBox>(
    find.descendant(
      of: find.byKey(ValueKey('level:$id')),
      matching: find.byType(NoticeBox),
    ),
  ))
    box.text,
];

void main() {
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

      testWidgets('R11 (b): a number that the editor refuses because the '
          'levels of its reading would be out of order is said in the '
          'dialog, which stays open with the number typed. $_r11b', (
        tester,
      ) async {
        await big(tester);
        final editor = await _open(tester);
        editor.writeFailure = const DiverRefusedException(
          DiverRefusal.levelsOutOfOrder,
        );
        final change = find.descendant(
          of: find.byKey(const ValueKey('level:2')),
          matching: find.byKey(const Key('levelChange')),
        );
        await scrollTo(tester, change);
        await tester.ensureVisible(change);
        await tester.pumpAndSettle();
        await tester.tap(change);
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('levelNumber')), '9.5');
        await tester.tap(find.byKey(const Key('levelSave')));
        await tester.pumpAndSettle();
        expect(find.byType(LevelDialog), findsOneWidget);
        expect(
          tester
              .widget<NoticeBox>(find.byKey(const Key('levelDialogMessage')))
              .text,
          _en.refusalLevelsOutOfOrder,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('R11 (b): an edit set aside because the levels of its '
          'reading would be out of order says so on its row, with the '
          'diver\'s number; the shipped value applies, and the diver can put '
          'it back or change it. $_r11b', (tester) async {
        await big(tester);
        await _open(tester);
        final row = find.byKey(const ValueKey('level:10'));
        await scrollTo(tester, row);
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        expect(_boxes(tester, 10), [
          _en.warningLine(
            _en.warningLevelWarning,
            _en.levelsBelow(_en.levelsValueMillivolts('8.75')),
          ),
          _en.levelsSetAsideOutOfOrder(_en.levelsValueMillivolts('7.75')),
        ]);
        expect(
          find.descendant(of: row, matching: find.text(_en.levelsChanged)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.byKey(const Key('levelBackToShipped')),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.byKey(const Key('levelChange')),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('an edit set aside because the sheet changed still says '
          'that the level changed in the application, not that it is out '
          'of order (decision D41 (d))', (tester) async {
        await big(tester);
        await _open(tester);
        await scrollTo(tester, find.byKey(const ValueKey('level:3')));
        expect(
          _boxes(tester, 3).last,
          _en.levelsSetAside(_en.levelsValueMillivolts('31')),
        );
      });
    });
  }
}
