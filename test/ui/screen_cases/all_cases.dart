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

// Every case of every area (test/ui/screen_cases/screen_case.dart says what
// a case is), and how a case is opened: what test/ui/screens_test.dart and
// test/ui/screens_room_test.dart both run.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_fixtures.dart';
import 'about_cases.dart';
import 'cells_answers_cases.dart';
import 'history_cases.dart';
import 'reminder_list_cases.dart';
import 'run_cases.dart';
import 'run_closing_cases.dart';
import 'run_parts_cases.dart';
import 'screen_case.dart';
import 'settings_cases.dart';
import 'shell_cases.dart';
import 'sub_step_cases.dart';
import 'units_cases.dart';

/// Every case of every area.
final List<ScreenCase> allScreenCases = [
  ...shellCases,
  ...settingsCases,
  ...unitsCases,
  ...runCases,
  ...runPartsCases,
  ...historyCases,
  ...runClosingCases,
  ...subStepCases,
  ...aboutCases,
  ...reminderListCases,
  ...cellsAnswersCases,
];

/// A small phone, 360x640 dp (rule R8.13 of docs/step-5/research/uiux.md:
/// "widget tests on a small phone size (for example 360x640 dp)"), with the
/// text at [scale] times its size.
void smallPhoneAt(WidgetTester tester, double scale) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Starts the application in [screenCase] and brings its screen up. With
/// no [locale], the phone is in the language of the case.
Future<void> openScreenCase(
  WidgetTester tester,
  ScreenCase screenCase, {
  Locale? locale,
}) async {
  final phone = screenCase.phoneLanguage;
  if (locale == null && phone != null) {
    tester.platformDispatcher.localesTestValue = [phone];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }
  await startApp(
    tester,
    screenCase.store(),
    data: screenCase.data(),
    locale: locale,
    clock: screenCase.clock,
    settle: screenCase.settle,
    reminders: screenCase.reminders?.call(),
    timerAlerts: screenCase.timerAlerts?.call(),
  );
  final open = screenCase.open;
  if (open != null) await open(tester);
  expect(find.byType(screenCase.screen), findsOneWidget);
}
