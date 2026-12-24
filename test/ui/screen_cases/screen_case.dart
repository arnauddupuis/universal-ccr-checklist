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

// What test/ui/screens_test.dart runs on every screen of the application:
// one case per screen and per state worth trying (the longest content, a
// failure, a notice). Each area adds its cases to its own file: shell and
// home (task G), settings (task H), units and cells (task I).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';

import '../../support/app_fixtures.dart';

/// TEST FIXTURE: the moment of the clock of every case that gives none, an
/// invented day, so that no case runs on the real day.
DateTime screenCaseNow() => DateTime(2026, 12, 7, 10);

/// One screen in one state, and how to reach it.
class ScreenCase {
  /// The case [name]: the application started on [store] and [data], with
  /// the phone in [phoneLanguage] (none: English) and its clock at [clock],
  /// then [open] brings [screen] up.
  const ScreenCase({
    required this.name,
    required this.screen,
    required this.data,
    this.store = storeWithDisclaimerSkipped,
    this.open,
    this.settle = true,
    this.clock = screenCaseNow,
    this.phoneLanguage,
    this.reminders,
    this.timerAlerts,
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

  /// The clock of the day of the screens ([screenCaseNow] by default): a
  /// case that shows a date never runs on the real day.
  final DateTime Function() clock;

  /// The language of the phone in the tests of the themes, which follow
  /// the phone (the notice on translations shows in German, Spanish and
  /// Polish); null for English. The tests of the largest text set the
  /// language of the application in each of the five.
  final Locale? phoneLanguage;

  /// The reminders of the age of the cells that the screens get, made again
  /// for each test (a `FakeCellReminders` in the state worth trying); null
  /// for `NoCellReminders`, whose status is not known.
  final CellReminders Function()? reminders;

  /// The alerts of the end of a timer that the screens get, made again for
  /// each test (the alerts of the start-up over a fake phone, in the state
  /// worth trying); null for `NoTimerAlerts`.
  final TimerAlerts Function()? timerAlerts;
}
