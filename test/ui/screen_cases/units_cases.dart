// The cases of the units and of the cells: task I adds them here
// (test/ui/screen_cases/screen_case.dart says what a case is).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import 'screen_case.dart';

/// The screens of task I, in the states worth trying.
final List<ScreenCase> unitsCases = [
  ScreenCase(
    name: 'creation of a unit (the stub of task G)',
    screen: NewUnitScreen,
    data: FixedApplicationData.new,
    open: (tester) async {
      unawaited(
        AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))),
      );
      await tester.pumpAndSettle();
    },
  ),
  ScreenCase(
    name: 'a unit (the stub of task G)',
    screen: UnitScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureHomeUnits()),
    ),
    open: (tester) async {
      unawaited(
        AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), 2),
      );
      await tester.pumpAndSettle();
    },
  ),
];
