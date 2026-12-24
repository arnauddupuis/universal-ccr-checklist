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

// The table of the routes (lib/navigation): one route file per area merged
// into one table, a route never built with wrong arguments, back to the
// parent of each screen, and the opening of a unit from a notification,
// always under the one disclaimer gate (decision D9). Engineering of the
// frame; no requirement of REQUIREMENTS.md is proven here.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/about_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/history_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/home_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/reminder_list_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_closing_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_gate.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../support/app_fixtures.dart';

/// TEST FIXTURE: arguments of every kind, to give each route the wrong
/// ones.
const List<Object?> _arguments = [
  null,
  UnitRoute(1),
  CellRoute(1),
  PositionRoute(1, 1),
  LevelsRoute(),
  RunRoute(1),
  RunRecordRoute(1),
  AboutRoute(1),
  ReminderListRoute(1, 1),
  'fixture',
  1,
];

/// The arguments each route of the table takes.
const Map<String, Type> _takes = {
  HomeRoutes.home: Null,
  SettingsRoutes.settings: Null,
  SettingsRoutes.levels: LevelsRoute,
  SettingsRoutes.about: Null,
  UnitsRoutes.newUnit: Null,
  UnitsRoutes.unit: UnitRoute,
  UnitsRoutes.unitEdit: UnitRoute,
  UnitsRoutes.archivedUnits: Null,
  UnitsRoutes.cell: CellRoute,
  UnitsRoutes.newCell: PositionRoute,
  UnitsRoutes.changeCell: PositionRoute,
  UnitsRoutes.cellEdit: CellRoute,
  UnitsRoutes.removeCell: CellRoute,
  RunRoutes.run: RunRoute,
  HistoryRoutes.unitHistory: UnitRoute,
  HistoryRoutes.record: RunRecordRoute,
  RunClosingRoutes.confirm: RunRoute,
  RunClosingRoutes.completed: RunRoute,
  AboutRoutes.about: AboutRoute,
  ReminderListRoutes.reminderList: ReminderListRoute,
};

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

void main() {
  test('the table is the union of the eight route files, each name once', () {
    final files = [
      ...HomeRoutes.screens.keys,
      ...SettingsRoutes.screens.keys,
      ...UnitsRoutes.screens.keys,
      ...RunRoutes.screens.keys,
      ...HistoryRoutes.screens.keys,
      ...RunClosingRoutes.screens.keys,
      ...AboutRoutes.screens.keys,
      ...ReminderListRoutes.screens.keys,
    ];
    expect(files.toSet(), hasLength(files.length));
    expect(AppNavigation.screens.keys.toSet(), files.toSet());
    expect(AppNavigation.screens.keys.toSet(), _takes.keys.toSet());
    expect(AppRoutes.home, HomeRoutes.home);
  });

  test('a name that is not a screen gives no route', () {
    // Test fixture: a name no screen has.
    expect(
      AppNavigation.onGenerateRoute(const RouteSettings(name: '/fixture')),
      isNull,
    );
  });

  for (final MapEntry(key: name, value: type) in _takes.entries) {
    test('$name is built with arguments of its type only, never with others: '
        'no route, no exception', () {
      for (final arguments in _arguments) {
        final route = AppNavigation.onGenerateRoute(
          RouteSettings(name: name, arguments: arguments),
        );
        expect(
          route != null,
          arguments.runtimeType == type,
          reason: '$name with $arguments',
        );
      }
    });
  }

  test('the application starts on the home screen alone, whatever the '
      'platform asks: a name that is no screen, or one that is', () {
    // Test fixture: a route a platform could ask for, and the screens of the
    // table.
    for (final asked in [
      '/fixture/deep/link',
      SettingsRoutes.settings,
      SettingsRoutes.levels,
      UnitsRoutes.newUnit,
      UnitsRoutes.unit,
    ]) {
      final routes = AppNavigation.onGenerateInitialRoutes(asked);
      expect(routes, hasLength(1), reason: asked);
      expect(routes.single.settings.name, AppRoutes.home, reason: asked);
    }
  });

  testWidgets('a route opened with wrong arguments, or a name that is no '
      'screen, is harmless: the home screen, no exception at the caller, '
      'and back comes back; ONE fixed warning is logged with the name of the '
      'route, never its arguments (decision D53 (i))', (tester) async {
    final log = RecordingLog();
    await startApp(tester, storeWithDisclaimerSkipped(), log: log);
    final navigator = _navigator(tester);
    // Test fixture: wrong arguments, and a name no screen has.
    for (final (name, arguments) in <(String, Object?)>[
      (UnitsRoutes.unit, 'argument-of-the-fixture'),
      (UnitsRoutes.unit, null),
      (SettingsRoutes.settings, const UnitRoute(987)),
      ('/fixture/no/such/screen', null),
    ]) {
      log.entries.clear();
      unawaited(navigator.pushNamed<void>(name, arguments: arguments));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$name $arguments');
      expect(
        [for (final e in log.entries) '${e.level.name} ${e.message}'],
        ['warning ${AppNavigation.unknownRouteWarning} $name'],
        reason: '$name $arguments',
      );
      expect(log.entries.single.fields, isEmpty);
      expect(log.entries.single.error, isNull);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(UnitScreen, skipOffstage: false), findsNothing);
      expect(find.byType(SettingsScreen, skipOffstage: false), findsNothing);
      expect(navigator.canPop(), isTrue);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(navigator.canPop(), isFalse);
      // Built again, it is not logged again.
      expect(log.entries, hasLength(1));
    }
  });

  test(
    'the name of a route is logged as it is when it is a name of the '
    'route files; anything else in it is replaced, and a long name is cut',
    () {
      for (final name in AppNavigation.screens.keys) {
        expect(AppNavigation.loggedRouteName(name), name);
      }
      expect(AppNavigation.loggedRouteName(null), '(none)');
      // Test fixture: a name with spaces, a line break and a quote.
      expect(AppNavigation.loggedRouteName('/a b\n"c'), '/a_b__c');
      final long = AppNavigation.loggedRouteName('/${'x' * 200}');
      expect(long, '/${'x' * 79}...');
    },
  );

  testWidgets('the whole navigator is behind the one disclaimer gate', (
    tester,
  ) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(Navigator),
        matching: find.byType(DisclaimerGate),
      ),
      findsOneWidget,
    );
    // A screen opened by name, or a route pushed directly, is under the
    // same gate, with no gate of its own.
    final navigator = _navigator(tester);
    unawaited(navigator.pushNamed(AppRoutes.home));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (context) => const HomeScreen()),
      ),
    );
    unawaited(navigator.pushNamed(SettingsRoutes.settings));
    unawaited(
      navigator.pushNamed(UnitsRoutes.unit, arguments: const UnitRoute(4)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen, skipOffstage: false), findsNWidgets(3));
    expect(find.byType(DisclaimerGate, skipOffstage: false), findsOneWidget);
  });

  testWidgets('back on the home screen leaves the application to the system', (
    tester,
  ) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    expect(_navigator(tester).canPop(), isFalse);
  });

  for (final (name, open, screen)
      in <(String, Future<void> Function(BuildContext), Type)>[
        ('the settings', AppNavigation.openSettings, SettingsScreen),
        ('the creation of a unit', AppNavigation.openNewUnit, NewUnitScreen),
        ('a unit', (c) => AppNavigation.openUnit(c, 5), UnitScreen),
      ]) {
    testWidgets('$name opens above the home screen, and back comes home', (
      tester,
    ) async {
      await startApp(tester, storeWithDisclaimerSkipped());
      unawaited(open(tester.element(find.byType(HomeScreen))));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_navigator(tester).canPop(), isFalse);
    });
  }

  testWidgets('the editor of the levels opens from the settings with the '
      'helper of its route file, logs no warning, and back comes back to the '
      'settings, then home', (tester) async {
    final log = RecordingLog();
    await startApp(tester, storeWithDisclaimerSkipped(), log: log);
    unawaited(
      AppNavigation.openSettings(tester.element(find.byType(HomeScreen))),
    );
    await tester.pumpAndSettle();
    unawaited(
      SettingsRoutes.openLevels(
        tester.element(find.byType(SettingsScreen)),
        levelId: 3,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<LevelsScreen>(find.byType(LevelsScreen)).levelId, 3);
    expect(log.entries, isEmpty);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(_navigator(tester).canPop(), isFalse);
  });

  testWidgets('a unit opened by its number is the screen of that unit', (
    tester,
  ) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    unawaited(
      AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), 5),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 5);
  });

  group('the opening of a unit from a notification (decision D59 (e))', () {
    testWidgets('from any screen, the unit is put ON TOP of what is shown, '
        'which stays under it: back comes back to it, screen by screen', (
      tester,
    ) async {
      await startApp(tester, storeWithDisclaimerSkipped());
      final context = tester.element(find.byType(HomeScreen));
      unawaited(AppNavigation.openSettings(context));
      await tester.pumpAndSettle();
      unawaited(AppNavigation.openUnit(context, 1));
      await tester.pumpAndSettle();
      final opened = context.read<AppNavigator>().openUnitFromNotification(7);
      expect(opened, isTrue);
      await tester.pumpAndSettle();
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 7);
      expect(find.byType(SettingsScreen, skipOffstage: false), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 1);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(_navigator(tester).canPop(), isFalse);
    });

    testWidgets('the unit already on top: nothing is opened again; another '
        'unit on top of it is', (tester) async {
      await startApp(tester, storeWithDisclaimerSkipped());
      final navigator = tester
          .element(find.byType(HomeScreen))
          .read<AppNavigator>();
      expect(navigator.openUnitFromNotification(7), isTrue);
      await tester.pumpAndSettle();
      expect(navigator.openUnitFromNotification(7), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen, skipOffstage: false), findsOneWidget);
      expect(navigator.openUnitFromNotification(8), isTrue);
      expect(navigator.openUnitFromNotification(8), isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen, skipOffstage: false), findsNWidgets(2));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 7);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('before "Accept", the unit waits behind the disclaimer, '
        'under the same gate', (tester) async {
      await startApp(tester, InMemorySettingsStore());
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      final navigator = tester.element(find.byType(DisclaimerGate));
      expect(
        navigator.read<AppNavigator>().openUnitFromNotification(7),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      expect(find.byType(UnitScreen), findsNothing);
      await tapAccept(tester);
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 7);
      expect(find.byType(DisclaimerGate, skipOffstage: false), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    test('with no navigator yet, it says so and opens nothing', () {
      expect(AppNavigator().openUnitFromNotification(7), isFalse);
    });
  });
}
