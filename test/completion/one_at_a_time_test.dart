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

// One checklist at a time (map of M7, W9; task E of the trip build), and
// the start of the shipped Sidewinder list, through the screens:
//
// - on the fake of the runs: with a checklist in progress, the home screen
//   and the screen of a unit offer to open it, never to start another, and
//   name the three ways to end it (complete, abort, cancel);
// - on the REAL repository over a database file seeded from the SHIPPED
//   files of assets/checklists (generated from the content sheets by
//   tools/check.sh): the start from home asks Metric or Imperial first, then
//   gives a run with the name of the settings, the day of the application
//   and the units of the choice; a second start writes nothing; and a unit
//   with a position without a cell refuses the Sidewinder, with the
//   position named.
//
// No domain value is typed: the model, its list, its number of cells and
// its cell types are read from the shipped files; every sentence is built
// from the translation files. TEST FIXTURES, INVENTED: the diver's name, the
// names of the units, the dates of the cells, the moment of the clock.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, UnitBySetting;
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show NewCell;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../rules/support/trial.dart' show expectQuoted;
import '../startup/application_data_test.dart' show TemporaryDatabaseLocation;
import '../startup/start_up_data_test.dart'
    show runScreenRead, settleOnData, startOnData, temporaryFolder;
import '../support/app_fixtures.dart';
import '../support/home_fixtures.dart';
import '../support/units_fixtures.dart'
    show fixtureUnitDetail, fixtureUnitWith, scrollTo, tapScrolled;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CHK-05. REQUIREMENTS.md, line 167.
const String chk05 = 'L167: "pre-fill user data (name, date, time)"';

/// CHK-09. REQUIREMENTS.md, line 168.
const String chk09 =
    'L168: "there is never more than one checklist in progress."';

/// CHK-21. REQUIREMENTS.md, line 168.
const String chk21 =
    'L168: "A checklist in progress must be completed, aborted or cancelled '
    'before another one is started."';

/// REQUIREMENTS.md, line 37, the setting asked before the first start
/// (decision D65 (f)); no requirement is named for it: the units of a run
/// under each setting are proven by the tests of the runs repository.
const String unitsSetting = 'L37: "a setting, Metric or Imperial."';

/// TEST FIXTURE: the moment of the clock of the application, an invented
/// day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

/// TEST FIXTURE, INVENTED: the day the cells were installed.
final CalendarDate _installed = CalendarDate(2026, 11, 2);

/// TEST FIXTURE, INVENTED: the diver's name in the settings.
const String _diver = 'Invented Diver';

/// The files of assets/checklists/, as the application ships them.
List<ShippedFile> _shipped() {
  final files = [
    for (final f in Directory('assets/checklists').listSync())
      if (f is File && f.path.endsWith('.json'))
        ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ];
  expect(files, isNotEmpty, reason: 'run tools/check.sh first');
  return files;
}

/// Runs [call] on the database, in the real zone.
Future<T> _run<T>(WidgetTester tester, Future<T> Function() call) async =>
    (await tester.runAsync(call)) as T;

/// The application on a new database seeded from the shipped files.
Future<DatabaseApplicationData> _start(WidgetTester tester) async {
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    _shipped(),
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database; a
    // screen of a run taken off reads its run once more (to forget where it
    // was left when it is closed): real time lets that read end.
    await tester.pumpWidget(const SizedBox.shrink());
    await settleOnData(tester);
    await tester.runAsync(data.close);
  });
  return data;
}

/// A Sidewinder unit named [name], with a galvanic cell of the shipped
/// cell types at each position but those of [without]; its number.
Future<int> _sidewinder(
  WidgetTester tester,
  DatabaseApplicationData data,
  String name, {
  Set<int> without = const {},
}) async {
  final models = await _run(
    tester,
    () async => (await data.catalogue()).shippedModels(),
  );
  final model = models.singleWhere((m) => m.modelKey == 'sidewinder');
  final count = model.cellsAllowed.toSet().single;
  final units = await _run(tester, data.units);
  final unitId = await _run(
    tester,
    () => units.addUnit(modelId: model.modelId!, name: name, cellCount: count),
  );
  final galvanic = (await _run(
    tester,
    units.cellTypesOffered,
  )).firstWhere((t) => t.kind.valueOrNull == CellKind.galvanic);
  for (var p = 1; p <= count; p++) {
    if (without.contains(p)) continue;
    await _run(
      tester,
      () => units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: galvanic.id,
          position: p,
          installationDate: _installed,
        ),
      ),
    );
  }
  return unitId;
}

/// The number of cells of the shipped Sidewinder.
Future<int> _sidewinderCells(
  WidgetTester tester,
  DatabaseApplicationData data,
) async {
  final models = await _run(
    tester,
    () async => (await data.catalogue()).shippedModels(),
  );
  return models
      .singleWhere((m) => m.modelKey == 'sidewinder')
      .cellsAllowed
      .toSet()
      .single;
}

/// No spinner turns: no screen waits for the database.
bool _noSpinner() => find.byType(CircularProgressIndicator).evaluate().isEmpty;

/// The first start under [section], drawn in view or not.
Finder _firstStart(Key section) => find
    .descendant(
      of: find.byKey(section, skipOffstage: false),
      matching: find.byType(FilledButton, skipOffstage: false),
      skipOffstage: false,
    )
    .first;

/// Whether [section] is built, in view or not.
bool _built(Key section) =>
    find.byKey(section, skipOffstage: false).evaluate().isNotEmpty;

void main() {
  group('on the fake of the runs', () {
    testWidgets('CHK-09 and CHK-21: with a checklist in progress, the home '
        'screen and the screen of another unit offer to open it and no '
        'start; they name the three ways to end it, and nothing is written. '
        '$chk09 $chk21', (tester) async {
      expectQuoted(chk09);
      expectQuoted(chk21);
      final running = fixtureRunning(unitId: 1, unitName: 'Fixture unit one');
      final runs = fixtureHomeRuns(running: running);
      final data = fixtureHomeRunData(runs: runs);
      data.units_.units = {
        2: fixtureUnitDetail(fixtureUnitWith(id: 2, name: 'Fixture unit two')),
      };
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: data,
        clock: _now,
      );
      // The home screen opened it at the start of the process: back home.
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('runInProgress')), findsOneWidget);
      expect(find.byKey(const Key('homeStarts')), findsNothing);
      // The screen of the default unit, 2, another unit than the run's.
      unawaited(
        AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), 2),
      );
      await tester.pumpAndSettle();
      final sentence = tester
          .widget<Text>(find.byKey(const Key('runInProgressElsewhere')))
          .data!;
      for (final word in ['completed', 'aborted', 'cancelled']) {
        expect(sentence, contains(word));
      }
      expect(find.byKey(const Key('unitStarts')), findsNothing);
      await tapScrolled(tester, find.byKey(const Key('openRunInProgress')));
      final top = tester.widget<RunScreen>(find.byType(RunScreen).last);
      expect(top.runId, running.runId);
      expect(runs.calls, isEmpty, reason: 'nothing written');
    });
  });

  group('on the shipped files and a real database', () {
    testWidgets('CHK-05, and the setting asked before the first start '
        '(decision D65 (f)): from home, "Start" asks Metric or Imperial '
        'first; once Metric is chosen, the Sidewinder starts on the default '
        'unit with the name of the settings, the day of the application and '
        'the time of the clock, and its depths and weights are given in the '
        'units of the choice. $chk05 $unitsSetting', (tester) async {
      expectQuoted(chk05);
      expectQuoted(unitsSetting);
      final data = await _start(tester);
      final unitId = await _sidewinder(tester, data, 'Invented unit');
      final settings = await _run(tester, data.diverSettings);
      await _run(tester, () => settings.setName(_diver));
      await settleOnData(tester, until: () => _built(const Key('homeStarts')));
      final runs = await _run(tester, data.runs);
      // Before the choice: the setting is not chosen.
      expect((await _run(tester, settings.read)).measurementSystem, isNull);
      await scrollTo(tester, _firstStart(const Key('homeStarts')));
      final before = DateTime.now();
      await tester.tap(_firstStart(const Key('homeStarts')));
      await settleOnData(
        tester,
        until: () =>
            find.byKey(const Key('startSystemDialog')).evaluate().isNotEmpty,
      );
      await tester.tap(
        find.byKey(ValueKey('startSystem:${MeasurementSystem.metric.name}')),
      );
      // The run screen reads the run from the database: real time passes
      // until that read has ended.
      await settleOnData(tester, until: runScreenRead);
      final after = DateTime.now();
      expect(
        (await _run(tester, settings.read)).measurementSystem,
        MeasurementSystem.metric,
      );
      final head = (await _run(tester, runs.inProgress))!;
      expect(head.unitId, unitId);
      expect(head.date, _today);
      expect(
        head.time,
        anyOf([
          for (final t in [before, after]) ClockTime.fromDateTime(t),
        ]),
      );
      final top = tester.widget<RunScreen>(find.byType(RunScreen));
      expect(top.runId, head.runId);
      final read = await _run(tester, () => runs.run(head.runId));
      expect(read, isA<RunOpened>());
      final view = (read as RunOpened).view;
      expect(view.diverName, _diver);
      final bySetting = {
        for (final row in [
          ...view.headers,
          for (final s in view.sections) ...s.rows,
        ])
          for (final value in row.values)
            if (value.spec.unit case final RunUnitBySetting unit) unit,
      };
      expect(
        {for (final u in bySetting) u.quantity},
        {UnitBySetting.depth, UnitBySetting.weight},
      );
      expect({for (final u in bySetting) u.system}, {RunSystem.metric});
    });

    testWidgets('CHK-09 and CHK-21: with the Sidewinder in progress on one '
        'unit, the screen of another unit offers no start and names the '
        'three ways to end it; a second start writes nothing and gives the '
        'run in progress. $chk09 $chk21', (tester) async {
      expectQuoted(chk09);
      expectQuoted(chk21);
      final data = await _start(tester);
      final first = await _sidewinder(tester, data, 'Invented unit one');
      final second = await _sidewinder(tester, data, 'Invented unit two');
      final settings = await _run(tester, data.diverSettings);
      await _run(
        tester,
        () => settings.setMeasurementSystem(MeasurementSystem.metric),
      );
      final runs = await _run(tester, data.runs);
      final list = (await _run(
        tester,
        () => runs.startableLists(first),
      )).single;
      final started = await _run(
        tester,
        () => runs.start(
          unitId: first,
          definitionId: list.definitionId,
          date: _today,
          time: ClockTime(9, 0),
        ),
      );
      expect(started, isA<RunStarted>());
      final head = (await _run(tester, runs.inProgress))!;

      unawaited(
        AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), second),
      );
      await settleOnData(
        tester,
        until: () => find
            .byKey(const Key('runInProgressElsewhere'))
            .evaluate()
            .isNotEmpty,
      );
      final sentence = tester
          .widget<Text>(find.byKey(const Key('runInProgressElsewhere')))
          .data!;
      expect(sentence, contains('Invented unit one'));
      for (final word in ['completed', 'aborted', 'cancelled']) {
        expect(sentence, contains(word));
      }
      expect(find.byKey(const Key('unitStarts')), findsNothing);

      final again = await _run(
        tester,
        () => runs.start(
          unitId: second,
          definitionId: list.definitionId,
          date: _today,
          time: ClockTime(9, 5),
        ),
      );
      expect(again, StartRefusedRunInProgress(head));
      expect(await _run(tester, runs.inProgress), head);
      expect(await _run(tester, () => runs.summaries(second)), isEmpty);
      expect(await _run(tester, () => runs.summaries(first)), hasLength(1));
    });

    testWidgets('D61 (a): a unit with a position without a cell refuses the '
        'Sidewinder from its screen, with that position named; nothing '
        'starts', (tester) async {
      final data = await _start(tester);
      final count = await _sidewinderCells(tester, data);
      final missing = count;
      final unitId = await _sidewinder(
        tester,
        data,
        'Invented unit',
        without: {missing},
      );
      final settings = await _run(tester, data.diverSettings);
      await _run(
        tester,
        () => settings.setMeasurementSystem(MeasurementSystem.metric),
      );
      unawaited(
        AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
      );
      await settleOnData(tester, until: () => _built(const Key('unitStarts')));
      final start = _firstStart(const Key('unitStarts'));
      await scrollTo(tester, start);
      await tester.tap(start);
      await settleOnData(
        tester,
        until: () => find.byKey(const Key('showCells')).evaluate().isNotEmpty,
      );
      expect(
        find.text(
          _en.runStartRefusedCells('$_today', _en.runStartCellNone(missing)),
        ),
        findsOneWidget,
      );
      final runs = await _run(tester, data.runs);
      expect(await _run(tester, runs.inProgress), isNull);
      expect(find.byType(RunScreen), findsNothing);
      expect(find.byType(UnitScreen), findsOneWidget);
      await settleOnData(tester, until: _noSpinner);
    });
  });
}
