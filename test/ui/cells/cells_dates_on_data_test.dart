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

// The days of the age limits that the screen of a cell shows, on a REAL
// database seeded from the SHIPPED files of assets/checklists/ (generated
// from the content sheets by tools/check.sh; decision D56 (i), the review
// wave-3-review-hi-domain.md, S3). No day, limit, level or number of months
// is typed here: each expected day is read from the repository, which
// counts it with the rules and the shipped cell types, and each sentence is
// built from the translation files. TEST FIXTURES, INVENTED: the name of
// the unit, the dates of the cells and the day of the clock.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, Quantity;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_view_model.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart'
    show levelWord;

import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CELL-23. REQUIREMENTS.md, line 135.
const String _fromThe28 =
    'REQUIREMENTS.md, line 135: "When the date has no day, the limit counts '
    'from the 28 of that month."';

/// The day of the month that REQUIREMENTS.md, line 135, gives to a
/// manufacture date with no day: "When the date has no day, the limit
/// counts from the 28 of that month."
const int _dayOfAMonthAlone = 28;

/// TEST FIXTURE: the moment the clock gives, invented.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE: today, the day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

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

/// The application on a new database seeded from the shipped files, with
/// a unit of the first shipped model whose number of cells the sheet gives.
Future<(DatabaseApplicationData, UnitsRepository, int)> _start(
  WidgetTester tester,
) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    _shipped(),
    clock: _now,
  );
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(data.close);
  });
  final units = (await tester.runAsync(data.units))!;
  final model = (await tester.runAsync(
    () async => (await data.catalogue()).shippedModels(),
  ))!.firstWhere((m) => m.modelId != null && m.cellsByDefault != null);
  final unitId = (await tester.runAsync(
    () => units.addUnit(
      modelId: model.modelId!,
      name: 'Fixture unit',
      cellCount: model.cellsByDefault!,
    ),
  ))!;
  return (data, units, unitId);
}

/// The first shipped cell type of [kind], as its file says.
Future<CellTypeChoice> _typeOf(
  WidgetTester tester,
  UnitsRepository units,
  CellKind kind,
) async =>
    (await tester.runAsync(units.cellTypesOffered))!
        .firstWhere((t) => t.kind.valueOrNull == kind);

/// A cell of [type] at [position] of [unitId], written by the repository.
Future<int> _cell(
  WidgetTester tester,
  UnitsRepository units,
  int unitId,
  CellTypeChoice type, {
  required int position,
  ManufactureDate? made,
  CalendarDate? installed,
}) async => (await tester.runAsync(
  () => units.addCell(
    NewCell(
      unitId: unitId,
      cellTypeId: type.id,
      position: position,
      manufactureDate: made,
      installationDate: installed,
    ),
  ),
))!;

/// The limits of [cellId] as the repository counts them today.
Future<List<AgeLimitDates>> _limits(
  WidgetTester tester,
  UnitsRepository units,
  int cellId,
) async {
  final detail = (await tester.runAsync(() => units.cell(cellId, _today)))!;
  final dates = detail.dates;
  expect(dates, isA<CellDatesRead>());
  return (dates! as CellDatesRead).dates.limits;
}

/// Opens the screen of [cellId] from the home screen.
Future<void> _openCell(WidgetTester tester, int cellId) async {
  final home = find.byType(HomeScreen);
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.popUntil((route) => route.isFirst);
  await tester.pumpAndSettle();
  unawaited(UnitsRoutes.openCell(tester.element(home), cellId));
  await settleOnData(
    tester,
    until: () {
      final title = find.byKey(const Key('cellTitle'));
      if (title.evaluate().isEmpty) return false;
      return !tester.element(title).read<CellViewModel>().reading &&
          find.byKey(const Key('cellName')).evaluate().isNotEmpty;
    },
  );
}

/// The lines that the screen shows for the limit [levelKey].
List<String> _shown(WidgetTester tester, String levelKey) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(
      of: find.byKey(ValueKey('ageLimit:$levelKey')),
      matching: find.byType(Text),
    ),
  ))
    text.data!,
];

/// What the screen must say for [limit], read from what the rules give:
/// which date it counts from, then each day the rules give, with the word
/// of its level; a level or a day that the rules leave open, by its
/// question.
List<String> _expected(AgeLimitDates limit) {
  final fromManufacture = limit.quantity == Quantity.ageFromManufacture;
  final schedule = limit.schedule;
  final edited = schedule is AgeDated && schedule.editedByUser;
  final heading = switch ((fromManufacture, edited)) {
    (true, true) => _en.cellDatesFromManufactureEdited,
    (true, false) => _en.cellDatesFromManufacture,
    (false, true) => _en.cellDatesFromInstallationEdited,
    (false, false) => _en.cellDatesFromInstallation,
  };
  String why(Why why) => switch (why) {
    WaitsFor(:final question) => _en.cellNotDecidedYet(question),
    Because() => fail('a limit that cannot be judged: $why'),
  };
  String day(AgeLevel? level, AgeDay at) => switch ((level, at)) {
    (
      AgeWarningLevel(:final level, :final mayBeHigher),
      AgeDayGiven(:final day?),
    ) =>
      mayBeHigher.isEmpty
          ? _en.cellDatesFrom(levelWord(_en, level), day.format())
          : _en.cellDatesAtLeastFrom(levelWord(_en, level), day.format()),
    (AgeLevelNotDecided() || null, AgeDayGiven(:final day?)) =>
      _en.cellDatesLevelNotDecided(day.format()),
    (AgeLevelNotDecided(why: final w), _) => why(w),
    (_, AgeDayNotDecided(why: final w)) when level is! AgeWarningLevel => why(
      w,
    ),
    (AgeWarningLevel(:final level), AgeDayNotDecided()) =>
      _en.cellDatesDayNotDecided(levelWord(_en, level)),
    (_, AgeDayGiven(day: null)) => _en.cellDatesNoDay,
    _ => fail('a day the screen does not say: $level $at'),
  };
  return [
    heading,
    ...switch (schedule) {
      AgeDated(
        :final nearingFrom,
        :final nearingLevel,
        :final reachedFrom,
        :final reachedLevel,
      ) =>
        [
          if (nearingFrom != null) day(nearingLevel, nearingFrom),
          day(reachedLevel, reachedFrom),
        ],
      AgeNoDate() => [
        fromManufacture
            ? _en.cellDatesNoManufacture
            : _en.cellDatesNoInstallation,
      ],
      AgeNotDated(why: final w) => [why(w)],
      _ => fail('a schedule the shipped files do not give today: $schedule'),
    },
  ];
}

void main() {
  testWidgets('CELL-23 on the shipped files: a galvanic cell made in a month '
      'with no day counts its limit from the manufacture date from the 28 '
      'of that month, and the screen of the cell shows the days of its '
      'limits as the rules give them: the same days as a cell made on the '
      '28 of that month. $_fromThe28', (tester) async {
    final (_, units, unitId) = await _start(tester);
    final galvanic = await _typeOf(tester, units, CellKind.galvanic);
    // TEST FIXTURES: invented dates.
    final installed = CalendarDate(2026, 3, 31);
    final monthAlone = await _cell(
      tester,
      units,
      unitId,
      galvanic,
      position: 1,
      made: ManufactureDate.month(2025, 6),
      installed: installed,
    );
    final onThe28 = await _cell(
      tester,
      units,
      unitId,
      galvanic,
      position: 2,
      made: ManufactureDate.day(CalendarDate(2025, 6, _dayOfAMonthAlone)),
      installed: installed,
    );
    final limits = await _limits(tester, units, monthAlone);
    final fromManufacture = limits
        .where((l) => l.quantity == Quantity.ageFromManufacture)
        .toList();
    expect(fromManufacture, isNotEmpty, reason: 'the shipped galvanic type');
    for (final limit in fromManufacture) {
      final schedule = limit.schedule;
      expect(schedule, isA<AgeDated>(), reason: limit.levelKey);
      expect(
        (schedule as AgeDated).from,
        CalendarDate(2025, 6, _dayOfAMonthAlone),
        reason: limit.levelKey,
      );
    }
    // The same days as a cell made on the 28.
    final day28 = await _limits(tester, units, onThe28);
    for (final limit in fromManufacture) {
      expect(
        _expected(day28.singleWhere((l) => l.levelKey == limit.levelKey)),
        _expected(limit),
        reason: limit.levelKey,
      );
    }

    await _openCell(tester, monthAlone);
    expect(find.text(_en.cellMadeOn('2025-06')), findsOneWidget);
    for (final limit in limits) {
      expect(
        _shown(tester, limit.levelKey),
        _expected(limit),
        reason: limit.levelKey,
      );
    }
    final shownMonthAlone = {
      for (final limit in fromManufacture)
        limit.levelKey: _shown(tester, limit.levelKey),
    };
    await _openCell(tester, onThe28);
    expect(find.text(_en.cellMadeOnDay('2025-06-28')), findsOneWidget);
    for (final limit in fromManufacture) {
      expect(
        _shown(tester, limit.levelKey),
        shownMonthAlone[limit.levelKey],
        reason: limit.levelKey,
      );
    }
  });

  testWidgets('present behaviour, not decided (Q2, Q4): a solid state '
      'sensor of the shipped files, with and without a manufacture date: '
      'the screen of the cell shows, for each limit, what the rules give, a '
      'limit left open by its question', (tester) async {
    final (_, units, unitId) = await _start(tester);
    final solid = await _typeOf(tester, units, CellKind.solidState);
    // TEST FIXTURES: invented dates.
    final cells = [
      await _cell(
        tester,
        units,
        unitId,
        solid,
        position: 1,
        made: ManufactureDate.month(2024, 2),
        installed: CalendarDate(2024, 6, 1),
      ),
      await _cell(
        tester,
        units,
        unitId,
        solid,
        position: 2,
        installed: CalendarDate(2024, 6, 1),
      ),
    ];
    for (final cellId in cells) {
      final limits = await _limits(tester, units, cellId);
      expect(limits, isNotEmpty);
      await _openCell(tester, cellId);
      for (final limit in limits) {
        expect(
          _shown(tester, limit.levelKey),
          _expected(limit),
          reason: '$cellId ${limit.levelKey}',
        );
      }
    }
  });
}
