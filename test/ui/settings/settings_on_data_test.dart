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

// The settings screen on a real database in a temporary folder of this
// machine, with the shipped files: what the diver types or chooses is kept
// by the database and shown again after a new start of the application.
// TEST FIXTURES, INVENTED: the diver's name, the names of the units.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RadioGroup, TextField;
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_view_model.dart';

import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;

const _sentence =
    'REQUIREMENTS.md, line 165: "Settings with the user\'s name, its owned '
    'CCR units and default one (if only one unit is owned it is the default '
    'one), the possibility to select dark/light/system mode, the units '
    '(Metric / Imperial) and the language."';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

List<ShippedFile> _shipped() {
  final files = [
    for (final f in Directory('assets/checklists').listSync())
      if (f is File && f.path.endsWith('.json'))
        ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ];
  expect(files, isNotEmpty, reason: 'run tools/check.sh first');
  return files;
}

/// One start of the application on [location], the settings open.
Future<DatabaseApplicationData> _start(
  WidgetTester tester,
  TemporaryDatabaseLocation location,
) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = await startOnData(tester, location, _shipped());
  await tester.tap(find.byKey(const Key('openSettings')));
  await _settle(tester);
  expect(find.byType(SettingsScreen), findsOneWidget);
  return data;
}

Future<void> _settle(WidgetTester tester) => settleOnData(
  tester,
  until: () {
    final screen = find.byType(SettingsScreen).evaluate();
    if (screen.isEmpty) return false;
    final model = screen.single.read<SettingsViewModel>();
    return !model.reading &&
        !model.isWriting(SettingsWrite.name) &&
        !model.isWriting(SettingsWrite.measurement) &&
        !model.isWriting(SettingsWrite.defaultUnit) &&
        find.byKey(const Key('settingsName')).evaluate().isNotEmpty;
  },
);

/// Ends a start: the screens go first, then the database closes.
Future<void> _stop(WidgetTester tester, DatabaseApplicationData data) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.runAsync(data.close);
}

void main() {
  testWidgets('CHK-01a, "the user\'s name": the name typed is kept, and shown '
      'again after a new start; spaces only are no name. $_sentence', (
    tester,
  ) async {
    final location = TemporaryDatabaseLocation(temporaryFolder());
    var data = await _start(tester, location);
    await tester.enterText(
      find.byKey(const Key('settingsName')),
      'Fixture diver',
    );
    await _settle(tester);
    await _stop(tester, data);

    data = await _start(tester, location);
    String field() => tester
        .widget<TextField>(find.byKey(const Key('settingsName')))
        .controller!
        .text;
    expect(field(), 'Fixture diver');
    await tester.enterText(find.byKey(const Key('settingsName')), '   ');
    await _settle(tester);
    expect(
      (await tester.runAsync(() async {
        return (await data.diverSettings()).read();
      }))!.name,
      isNull,
    );
    await _stop(tester, data);

    data = await _start(tester, location);
    expect(field(), '');
    await _stop(tester, data);
  });

  testWidgets('CHK-01e and PLAT-11, "the units (Metric / Imperial)": not '
      'chosen at first; Metric, Imperial and Metric again are each kept and '
      'shown again after a new start. $_sentence PLAT-11: REQUIREMENTS.md, '
      'line 37: "Units: a setting, Metric or Imperial."', (tester) async {
    final location = TemporaryDatabaseLocation(temporaryFolder());
    MeasurementSystem? shown() => tester
        .widget<RadioGroup<MeasurementSystem>>(
          find.byType(RadioGroup<MeasurementSystem>),
        )
        .groupValue;
    var data = await _start(tester, location);
    expect(shown(), isNull);
    expect(find.text(_en.settingsMeasurementNotChosen), findsOneWidget);
    for (final system in [
      MeasurementSystem.metric,
      MeasurementSystem.imperial,
      MeasurementSystem.metric,
    ]) {
      await tester.tap(find.byKey(ValueKey('measurement:${system.name}')));
      await _settle(tester);
      expect(shown(), system);
      await _stop(tester, data);
      data = await _start(tester, location);
      expect(shown(), system, reason: 'after a new start');
      expect(find.text(_en.settingsMeasurementNotChosen), findsNothing);
    }
    await _stop(tester, data);
  });

  testWidgets('CHK-01b and CHK-01c, the settings part: the units created are '
      'listed; with two, the one chosen is kept as the default one. '
      '$_sentence', (tester) async {
    final location = TemporaryDatabaseLocation(temporaryFolder());
    var data = await _start(tester, location);
    final ids = await tester.runAsync(() async {
      final units = await data.units();
      final models = await (await data.catalogue()).shippedModels();
      final model = models.firstWhere((m) => m.cellsByDefault != null);
      return [
        for (final name in ['Fixture unit one', 'Fixture unit two'])
          await units.addUnit(
            modelId: model.modelId!,
            name: name,
            cellCount: model.cellsByDefault!,
          ),
      ];
    });
    await _settle(tester);
    expect(find.text('Fixture unit one'), findsWidgets);
    expect(find.text('Fixture unit two'), findsWidgets);
    expect(find.byKey(const Key('settingsDefaultNoneChosen')), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('settingsDefault:${ids![1]}')));
    await _settle(tester);
    expect(
      tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
      ids[1],
    );
    await _stop(tester, data);

    data = await _start(tester, location);
    expect(
      tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
      ids[1],
    );
    expect(find.byKey(const Key('settingsDefaultNoneChosen')), findsNothing);
    expect(find.byType(HomeScreen, skipOffstage: false), findsOneWidget);
    await _stop(tester, data);
  });

  testWidgets('CHK-01b, "its owned CCR units": the row of the archived units '
      'follows each archive and each bring back, with no row when none is '
      'archived (decision D44 (j)). $_sentence', (tester) async {
    final location = TemporaryDatabaseLocation(temporaryFolder());
    final data = await _start(tester, location);
    final units = (await tester.runAsync(data.units))!;
    final ids = await tester.runAsync(() async {
      final models = await (await data.catalogue()).shippedModels();
      final model = models.firstWhere((m) => m.cellsByDefault != null);
      return [
        for (final name in ['Fixture unit one', 'Fixture unit two'])
          await units.addUnit(
            modelId: model.modelId!,
            name: name,
            cellCount: model.cellsByDefault!,
          ),
      ];
    });
    await _settle(tester);
    final row = find.byKey(const Key('settingsArchivedUnits'));

    /// The words of the row of the archived units, or null when it is not
    /// shown.
    String? rowText() => row.evaluate().isEmpty
        ? null
        : tester
              .widget<Text>(
                find.descendant(of: row, matching: find.byType(Text)),
              )
              .data;

    /// Runs [write] on the database, then lets the settings read again.
    Future<void> step(Future<void> Function() write) async {
      await tester.runAsync(write);
      await _settle(tester);
      await settleOnData(tester);
    }

    expect(rowText(), isNull);
    // TEST FIXTURE: the day of the archive.
    final day = CalendarDate(2026, 1, 2);
    await step(() => units.archiveUnit(ids![0], day));
    expect(rowText(), _en.settingsArchivedUnits(1));
    expect(find.byKey(ValueKey('settingsUnit:${ids![0]}')), findsNothing);
    await step(() => units.archiveUnit(ids[1], day));
    expect(rowText(), _en.settingsArchivedUnits(2));
    await step(() => units.unarchiveUnit(ids[0]));
    expect(rowText(), _en.settingsArchivedUnits(1));
    expect(find.byKey(ValueKey('settingsUnit:${ids[0]}')), findsOneWidget);
    await step(() => units.unarchiveUnit(ids[1]));
    expect(rowText(), isNull);
    expect(find.byKey(ValueKey('settingsUnit:${ids[1]}')), findsOneWidget);
    await _stop(tester, data);
  });
}
