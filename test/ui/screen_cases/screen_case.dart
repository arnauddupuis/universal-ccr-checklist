// What test/ui/screens_test.dart runs on every screen of the application:
// one case per screen and per state worth trying (the longest content, a
// failure, a notice). Each area adds its cases to its own file: shell and
// home (task G), settings (task H), units and cells (task I).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';

import '../../support/app_fixtures.dart';

/// One screen in one state, and how to reach it.
class ScreenCase {
  /// The case [name]: the application started on [store] and [data], then
  /// [open] brings [screen] up.
  const ScreenCase({
    required this.name,
    required this.screen,
    required this.data,
    this.store = storeWithDisclaimerSkipped,
    this.open,
    this.settle = true,
  });

  /// What the case is, in the names of the tests.
  final String name;

  /// The widget of the screen, found once [open] ends.
  final Type screen;

  /// The data of the application, made again for each test (it must also
  /// be the `DiverData`: `FixedApplicationData` is).
  final ApplicationData Function() data;

  /// The settings of the shell at start.
  final InMemorySettingsStore Function() store;

  /// What brings the screen up once the application started on the home
  /// screen (or on the disclaimer): a tap, a route pushed; null for the
  /// screen of the start.
  final Future<void> Function(WidgetTester tester)? open;

  /// False for a screen whose spinner turns for ever: its frames are pumped,
  /// never settled.
  final bool settle;
}
