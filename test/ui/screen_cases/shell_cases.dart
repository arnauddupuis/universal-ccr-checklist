// The cases of the shell (the disclaimer) and of the home screen (task G).
// The data is INVENTED (test/support/).
import 'dart:async';

import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import 'screen_case.dart';

/// The disclaimer and the home screen in each of its states.
final List<ScreenCase> shellCases = [
  ScreenCase(
    name: 'disclaimer',
    screen: DisclaimerScreen,
    data: FixedApplicationData.new,
    store: InMemorySettingsStore.new,
  ),
  ScreenCase(
    name: 'home, no unit',
    screen: HomeScreen,
    data: FixedApplicationData.new,
  ),
  ScreenCase(
    name: 'home, two units and every kind of box',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureHomeUnits()),
    ),
  ),
  ScreenCase(
    name: 'home, the phone in German: the notice on translations',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureHomeUnits()),
    ),
    phoneLanguage: const Locale('de'),
  ),
  ScreenCase(
    name: 'home, long names, five positions and three warnings on one cell',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureLongHomeUnits()),
    ),
  ),
  ScreenCase(
    name: 'home, opening',
    screen: HomeScreen,
    data: () {
      final data = FixedApplicationData();
      data.units_.holdReads = Completer<void>();
      return data;
    },
    settle: false,
  ),
  ScreenCase(
    name: 'home, data that cannot be opened',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      failure: const ApplicationDataException(
        DataStage.database,
        'DatabaseFileRefusedException',
      ),
    ),
  ),
  ScreenCase(
    name: 'home, data that cannot be read',
    screen: HomeScreen,
    data: () {
      final data = FixedApplicationData();
      data.units_.readFailure = StateError('fixture: invented');
      return data;
    },
  ),
];
