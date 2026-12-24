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

// The route of a touch on a notification of the reminders of the age of the
// cells (decisions D40 (l): "A touch on a notification opens the unit of the
// cell"; D59 (e): the screen of the unit ON TOP of what is shown, nothing
// when that unit is already on top; D44 (z), D58 (d): a form or a dialog
// under it keeps what was typed and the outcome of a save that runs). The
// runner of the frame (lib/ui/common/cell_reminders_runner.dart) listens to
// the units touched of a fake of the interface of the frame
// (FakeCellReminders) and opens them through the navigator of the
// application (AppNavigator.openUnitFromNotification). The touch as the
// phone gives it, through the start-up, is in
// test/startup/cell_reminders_wiring_test.dart. Engineering of the frame;
// no requirement of REQUIREMENTS.md is proven here. Every value is a TEST
// FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/shell_settings.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders_runner.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/level_dialog.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';
import '../levels/level_fixtures.dart' as levels;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the data of the units 5 and 6; any other number is a unit
/// that is not there.
RecordingUnits _units() => RecordingUnits()
  ..units = {
    for (final id in [5, 6])
      id: fixtureUnitDetail(fixtureUnitWith(id: id, name: 'Fixture unit $id')),
  };

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

UnitScreen _top(WidgetTester tester) =>
    tester.widget<UnitScreen>(find.byType(UnitScreen).last);

int _unitScreens(WidgetTester tester) =>
    find.byType(UnitScreen, skipOffstage: false).evaluate().length;

void main() {
  testWidgets('a touch opens the screen of its unit on top of the home '
      'screen; back comes home', (tester) async {
    final reminders = FakeCellReminders();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: _units()),
      reminders: reminders,
    );
    reminders.touch(5);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 5);
    expect(find.text('Fixture unit 5'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_navigator(tester).canPop(), isFalse);
  });

  testWidgets('a touch opens its unit ON TOP of what is shown, which stays '
      'under it (decision D59 (e)): back comes back to it, screen by screen', (
    tester,
  ) async {
    final reminders = FakeCellReminders();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: _units()),
      reminders: reminders,
    );
    final home = tester.element(find.byType(HomeScreen));
    unawaited(AppNavigation.openSettings(home));
    await tester.pumpAndSettle();
    unawaited(AppNavigation.openUnit(home, 6));
    await tester.pumpAndSettle();
    reminders.touch(5);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 5);
    expect(_unitScreens(tester), 2);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 6);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(_en.settingsTitle), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_navigator(tester).canPop(), isFalse);
  });

  testWidgets('a touch of the unit already on top opens nothing more; a '
      'touch of another unit, then of the first again, opens each on top', (
    tester,
  ) async {
    final reminders = FakeCellReminders();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: _units()),
      reminders: reminders,
    );
    reminders.touch(5);
    await tester.pumpAndSettle();
    reminders
      ..touch(5)
      ..touch(5);
    await tester.pumpAndSettle();
    expect(_unitScreens(tester), 1);
    expect(_top(tester).unitId, 5);
    // The unit opened from the home screen is on top too: nothing more.
    unawaited(_navigator(tester).maybePop());
    await tester.pumpAndSettle();
    unawaited(
      AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), 5),
    );
    await tester.pumpAndSettle();
    reminders.touch(5);
    await tester.pumpAndSettle();
    expect(_unitScreens(tester), 1);
    reminders
      ..touch(6)
      ..touch(5);
    await tester.pumpAndSettle();
    expect(_unitScreens(tester), 3);
    expect(_top(tester).unitId, 5);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 6);
  });

  testWidgets('a touch while a form holds what the diver typed: the unit is '
      'on top, no question is asked, and back comes back to the form with '
      'what was typed (decision D44 (z))', (tester) async {
    final reminders = FakeCellReminders();
    final units = _units();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: units),
      reminders: reminders,
    );
    final home = tester.element(find.byType(HomeScreen));
    unawaited(AppNavigation.openUnit(home, 6));
    await tester.pumpAndSettle();
    unawaited(UnitsRoutes.openUnitEdit(home, 6));
    await tester.pumpAndSettle();
    final name = find.byKey(const Key('unitName'));
    await typeScrolled(tester, name, 'Typed by the diver');
    reminders.touch(5);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 5);
    expect(find.byKey(const Key('formLeave')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(UnitEditScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(name).controller!.text,
      'Typed by the diver',
    );
    expect(units.corrections, isEmpty);
  });

  testWidgets('a touch while the creation of a unit holds a name: the same', (
    tester,
  ) async {
    final reminders = FakeCellReminders();
    final units = _units();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: units),
      reminders: reminders,
    );
    unawaited(
      AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))),
    );
    await tester.pumpAndSettle();
    final name = find.byKey(const Key('unitName'));
    await typeScrolled(tester, name, 'A new unit');
    reminders.touch(6);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 6);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(NewUnitScreen), findsOneWidget);
    expect(tester.widget<TextField>(name).controller!.text, 'A new unit');
    expect(units.added, isEmpty);
  });

  testWidgets('a touch while the save of the dialog of a level runs: the '
      'unit is on top, and the failure of that save is still said in the '
      'dialog, with the number typed, when the diver comes back (decision '
      'D58 (d))', (tester) async {
    final reminders = FakeCellReminders();
    final editor = _HeldEditor()
      ..all = levels.fixtureLevels()
      ..partLimits = {8: levels.fixturePartLimits()};
    final units = _units()..cellTypes = levels.fixtureCellTypes();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: FixedApplicationData(units: units, levelEditor: editor),
      reminders: reminders,
    );
    unawaited(
      SettingsRoutes.openLevels(tester.element(find.byType(HomeScreen))),
    );
    await tester.pumpAndSettle();
    final change = find.descendant(
      of: find.byKey(const ValueKey('level:1')),
      matching: find.byKey(const Key('levelChange')),
    );
    await tester.ensureVisible(change);
    await tester.pumpAndSettle();
    await tester.tap(change);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('levelNumber')), '5');
    await tester.pump();
    editor
      ..held = Completer<void>()
      ..writeFailure = StateError('fixture: the save fails');
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pump();
    expect(editor.started, 1);

    reminders.touch(5);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 5);
    // The save fails while the unit is shown.
    editor.held!.complete();
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 5);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(LevelDialog), findsOneWidget);
    expect(find.byType(LevelsScreen), findsOneWidget);
    expect(
      tester
          .widget<NoticeBox>(find.byKey(const Key('levelDialogMessage')))
          .text,
      _en.commonWriteFailed,
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('levelNumber')))
          .controller!
          .text,
      '5',
    );
    expect(editor.started, 1);
  });

  testWidgets('a touch of a unit that is not there opens its screen, which '
      'says that the unit is gone (decision D53 (h))', (tester) async {
    final reminders = FakeCellReminders();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: _units()),
      reminders: reminders,
    );
    reminders.touch(404);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 404);
    expect(find.text(_en.commonGoneUnit), findsOneWidget);
  });

  testWidgets('a touch while the disclaimer is shown: the unit waits behind '
      'it, and is seen after "Accept" (decision D9)', (tester) async {
    final reminders = FakeCellReminders();
    await startApp(
      tester,
      InMemorySettingsStore(),
      data: fixtureUnitsData(units: _units()),
      reminders: reminders,
    );
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    reminders.touch(5);
    await tester.pumpAndSettle();
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    expect(find.byType(UnitScreen), findsNothing);
    await tapAccept(tester);
    expect(_top(tester).unitId, 5);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the touch that launched the application is opened AFTER the '
      'first frame, though the navigator is built before it: before the '
      'first frame the home screen is alone, and the unit is on top after '
      'it', (tester) async {
    final reminders = FakeCellReminders()
      // Before any listener: the touch that launched the application, kept
      // for the runner.
      ..touch(5);
    await tester.pumpWidget(const SizedBox.shrink());
    // As runApp does at its first attach: the whole tree is built at once,
    // outside a frame; the touch kept for the runner reaches it in the
    // microtasks that follow, before the first frame.
    tester.binding.attachRootWidget(
      tester.binding.wrapWithDefaultView(
        UniversalCcrChecklistApp(
          settings: storeWithDisclaimerSkipped(),
          data: fixtureUnitsData(units: _units()),
          log: RecordingLog(),
          reminders: reminders,
        ),
      ),
    );
    tester.binding.buildOwner!.buildScope(tester.binding.rootElement!);
    await tester.idle();
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator, skipOffstage: false),
    );
    expect(navigator.canPop(), isFalse);
    await tester.pumpAndSettle();
    expect(_top(tester).unitId, 5);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a touch given while the runner starts listening, before the '
      'navigator is built, is not lost: the unit is opened once there is a '
      'navigator', (tester) async {
    final reminders = _AtOnce(5);
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: _units()),
      reminders: reminders,
    );
    expect(reminders.given, isTrue);
    expect(_top(tester).unitId, 5);
  });

  testWidgets('a touch while there is no navigator yet is opened after the '
      'first frame that has one', (tester) async {
    final reminders = FakeCellReminders();
    final navigator = AppNavigator();
    final shown = ValueNotifier<bool>(false);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ShellSettings>(
            create: (_) => ShellSettings(
              settings: SettingsRepository(
                store: storeWithDisclaimerSkipped(),
                log: RecordingLog(),
              ),
            ),
          ),
          Provider<CellReminders>.value(value: reminders),
          Provider<AppNavigator>.value(value: navigator),
        ],
        child: MaterialApp(
          navigatorKey: navigator.key,
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => Text('${settings.name} ${settings.arguments}'),
          ),
          // The navigator is left out of the tree until [shown].
          builder: (context, child) => CellRemindersRunner(
            child: ValueListenableBuilder<bool>(
              valueListenable: shown,
              builder: (_, on, _) => on ? child! : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    expect(navigator.key.currentState, isNull);
    reminders.touch(5);
    for (var i = 0; i < 3; i++) {
      await tester.pump();
    }
    expect(navigator.key.currentState, isNull);
    shown.value = true;
    await tester.pumpAndSettle();
    expect(
      find.text('${UnitsRoutes.unit} ${const UnitRoute(5)}'),
      findsOneWidget,
    );
  });

  test('the navigator of the application, with no navigator yet, says so '
      'and opens nothing', () {
    expect(AppNavigator().openUnitFromNotification(5), isFalse);
  });
}

/// TEST FIXTURE: an editor whose next write of a number waits for [held],
/// then fails with [writeFailure]; [started] counts the writes asked.
class _HeldEditor extends FakeLevelEditor {
  Completer<void>? held;
  int started = 0;

  @override
  Future<void> editNumber(int levelId, ExactDecimal number) async {
    started++;
    final hold = held;
    if (hold != null) await hold.future;
    return super.editNumber(levelId, number);
  }
}

/// TEST FIXTURE: reminders that give the touch of [unitId] at once, inside
/// the call that listens to the units touched (the runner listens while the
/// tree above the navigator is built).
class _AtOnce extends FakeCellReminders {
  _AtOnce(this.unitId);

  final int unitId;
  bool given = false;

  @override
  Stream<int> get unitsTouched {
    late final StreamController<int> out;
    out = StreamController<int>(
      sync: true,
      onListen: () {
        given = true;
        out.add(unitId);
      },
    );
    return out.stream;
  }
}
