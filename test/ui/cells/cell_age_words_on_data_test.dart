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

// The words of a cell that nears an age limit (decision D100 (c), round
// K13), on a REAL database in a temporary folder of this machine, seeded
// from the SHIPPED files of assets/checklists/ (generated from the content
// sheets by tools/check.sh), in the five languages of the application: the
// home screen, the screen of the unit, the screen of the cell, and the run
// screen of a checklist started on the unit (decision D101 (a), round K13b:
// the same lines as the home screen).
//
// "Nearing its end of life" is said ONLY of a galvanic cell and its limit
// from the installation date; the limit from the manufacture date and the
// limit of a solid state sensor say "Nearing an age limit", the rest of the
// sentence unchanged. The sources (REQUIREMENTS.md): line 145, "The date of
// installation drives the end of life"; line 147
// calls the limit from the manufacture date "purely argumentative"; line 151
// gives a solid state sensor "a 5 year limit" and says nothing of an end of
// life. The run screen is given the kind of each cell by its view
// (`RunEntryCellAge.kind`, from the run's frozen cell types, decision D101
// (a)), so a checklist in progress says, for each cell, the line that the
// home screen says (line 179: "The warning is shown on the home screen,
// during the checklist and as a notification."). The screen of the unit is
// read by the position of each cell (round-k13-review.md, "Should be
// corrected" 3), so a kind not handed to its widget fails on the words.
//
// No limit, level, cell type or number of cells of a shipped file is typed
// here: the levels are read from the shipped cell types file, the days from
// the rules (`UnitsRepository.cell(...).dates`), each sentence from the
// translation files. TEST FIXTURES, INVENTED: the name of the unit, the day
// of the clock, the day each limit is reached (two weeks after it), and the
// dates of the cells counted back from that day, which the rules then
// confirm are inside the month before each limit.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_view_model.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart' show RunCellAge;
import 'package:universal_ccr_checklist/widgets/cell_age/cell_age_warnings.dart';

import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show runScreenRead, settleOnData, startOnData, temporaryFolder;

/// CHK-19, CHK-45. REQUIREMENTS.md, line 179.
const String _endOfLife =
    'CHK-19, REQUIREMENTS.md line 179: "We need to display a warning when '
    'the cells are nearing their end of life. The warning is shown '
    'on the home screen, during the checklist and as a notification." '
    'CHK-45, line 179: "It applies to the three age limits (installation, '
    'manufacture, solid state)." Decision D100 (c): line 145, "The date of '
    'installation drives the end of life"; line 147 calls the limit from '
    'the manufacture date "purely argumentative"; line 151 gives a solid '
    'state sensor "a 5 year limit".';

/// TEST FIXTURE: the moment the clock gives, invented.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE: today, the day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

/// TEST FIXTURE: the day each limit is reached, invented: two weeks after
/// today. The rules confirm below that today is inside the month before it.
final DateTime _reachedTarget = DateTime(2026, 12, 21);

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

/// The shipped level of the cell type of [kind] that counts [quantity], read
/// from the shipped cell types file: its number and its unit.
({int number, FormatUnit unit}) _shippedLevel(
  CellTypesFile file,
  CellKind kind,
  Quantity quantity,
) {
  final type = file.cellTypes.singleWhere((t) => t.kind.valueOrNull == kind);
  final level = file.levels.singleWhere(
    (l) =>
        l.quantity == quantity &&
        (l.cellType == Known<String?>(type.id) ||
            l.cellType == const Known<String?>(null)),
  );
  final limit = level.limit as BoundLimit;
  final number = limit.number.valueOrNull!;
  expect(number.fitsScaledInt(0), isTrue, reason: level.id);
  return (number: number.toScaledInt(0), unit: limit.unit.valueOrNull!);
}

/// TEST FIXTURE: the day that is [level] before [_reachedTarget], on the
/// calendar; the rules decide whether it is right.
CalendarDate _countedBack(({int number, FormatUnit unit}) level) {
  final months = switch (level.unit) {
    FormatUnit.months => level.number,
    FormatUnit.years => level.number * 12,
    _ => throw StateError('an age limit in ${level.unit}'),
  };
  return CalendarDate.fromDateTime(
    DateTime(
      _reachedTarget.year,
      _reachedTarget.month - months,
      _reachedTarget.day,
    ),
  );
}

/// The words of a shipped limit, in [texts].
String _count(AppLocalizations texts, ({int number, FormatUnit unit}) level) =>
    switch (level.unit) {
      FormatUnit.months => texts.ageMonths(level.number),
      FormatUnit.years => texts.ageYears(level.number),
      _ => throw StateError('an age limit in ${level.unit}'),
    };

CalendarDate _given(AgeDay? day) => (day! as AgeDayGiven).day!;

/// One cell of the scene: what it is and the day its limit is reached.
typedef _Cell = ({
  String name,
  CellKind kind,
  Quantity quantity,
  ({int number, FormatUnit unit}) level,
  int id,
  int position,
  CalendarDate reached,
});

/// The texts of the boxes under [of].
List<String> _boxesUnder(Finder of) => [
  for (final e
      in find.descendant(of: of, matching: find.byType(NoticeBox)).evaluate())
    (e.widget as NoticeBox).text,
];

void main() {
  late CellTypesFile cellTypes;

  setUpAll(() {
    cellTypes = decodeShippedFiles(_shipped()).cellTypes;
  });

  for (final locale in AppLocalizations.supportedLocales) {
    final code = locale.languageCode;
    testWidgets('$code: $_endOfLife A unit with a galvanic cell inside the '
        'month before its limit from installation ("Nearing its end of '
        'life"), a galvanic cell inside the month before its limit from '
        'manufacture and a solid state sensor inside the month before its '
        'limit from installation ("Nearing an age limit"): the home screen, '
        'the screen of the unit and the screen of each cell say so; the run '
        'screen of a checklist in progress says, for each cell, the line of '
        'the home screen (decision D101 (a))', (tester) async {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      // TEST FIXTURE: a phone 412 dp wide, tall enough that every line of
      // the three cells is built on each screen (the lists build only what
      // is in view); the look at 412 x 915 is in the pictures of the round.
      tester.view.physicalSize = const Size(412, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final texts = lookupAppLocalizations(locale);
      final data = await startOnData(
        tester,
        TemporaryDatabaseLocation(temporaryFolder()),
        _shipped(),
        clock: _now,
      );
      addTearDown(() async {
        // The screens go first, so that no read runs on a closed database.
        await tester.pumpWidget(const SizedBox.shrink());
        // The run screen reads the run once more as it goes
        // (`_forgetPlaceIfClosed`, lib/ui/run/run_screen.dart), in one
        // transaction: a read of ours, started after it, waits behind it.
        // The database closed before that read ends printed "This database
        // has already been closed" (decision D98 (b) (4)).
        var ended = false;
        unawaited(
          data
              .units()
              .then((units) => units.currentUnits())
              .whenComplete(() => ended = true),
        );
        await settleOnData(tester, until: () => ended);
        expect(ended, isTrue, reason: 'the reads of the screen ended');
        await tester.runAsync(data.close);
      });
      final units = (await tester.runAsync(data.units))!;
      final (unitId, cells) = (await tester.runAsync(() async {
        final model = (await (await data.catalogue()).shippedModels())
            .firstWhere((m) => m.modelId != null && m.cellsByDefault != null);
        expect(model.cellsByDefault, greaterThanOrEqualTo(3));
        final unitId = await units.addUnit(
          modelId: model.modelId!,
          name: 'Fixture unit',
          cellCount: model.cellsByDefault!,
        );
        final typeIds = {
          for (final t in await units.cellTypesOffered())
            t.kind.valueOrNull!: t.id,
        };
        final cases = [
          (
            'galvanic, installation',
            CellKind.galvanic,
            Quantity.ageFromInstallation,
          ),
          (
            'galvanic, manufacture',
            CellKind.galvanic,
            Quantity.ageFromManufacture,
          ),
          (
            'solid state, installation',
            CellKind.solidState,
            Quantity.ageFromInstallation,
          ),
        ];
        final cells = <_Cell>[];
        for (final (i, (name, kind, quantity)) in cases.indexed) {
          final level = _shippedLevel(cellTypes, kind, quantity);
          final back = _countedBack(level);
          // The other limit of the cell is kept out of the way: for the
          // limit from installation, made the day it is installed; for the
          // limit from manufacture, installed a month before today.
          final installed = quantity == Quantity.ageFromInstallation
              ? back
              : CalendarDate(2026, 11, 7);
          final made = back;
          final id = await units.addCell(
            NewCell(
              unitId: unitId,
              cellTypeId: typeIds[kind]!,
              position: i + 1,
              manufactureDate: ManufactureDate.day(made),
              installationDate: installed,
            ),
          );
          final dates =
              ((await units.cell(id, _today))!.dates! as CellDatesRead).dates;
          final limits = dates.limits.where((l) => l.quantity == quantity);
          final schedule = limits.single.schedule as AgeDated;
          final nearing = _given(schedule.nearingFrom);
          final reached = _given(schedule.reachedFrom);
          // The rules say that today is inside the month before the limit.
          expect(
            !nearing.isAfter(_today) && _today.isBefore(reached),
            isTrue,
            reason: '$name: from $nearing, reached $reached',
          );
          // And that no other limit of the cell is near or reached.
          for (final other in dates.limits.where(
            (l) => l.quantity != quantity,
          )) {
            if (other.schedule case AgeDated(:final nearingFrom?)) {
              if (nearingFrom case AgeDayGiven(:final day?)) {
                expect(day.isAfter(_today), isTrue, reason: '$name: $other');
              }
            }
          }
          cells.add((
            name: name,
            kind: kind,
            quantity: quantity,
            level: level,
            id: id,
            position: i + 1,
            reached: reached,
          ));
        }
        return (unitId, cells);
      }))!;
      // The change signal brings the read of the home screen: wait until
      // it shows the unit, with no read running.
      await settleOnData(
        tester,
        until: () =>
            find.text('Fixture unit').evaluate().isNotEmpty &&
            !tester
                .element(find.byType(HomeScreen))
                .read<HomeViewModel>()
                .reading,
      );

      String line(String sentence) =>
          texts.warningLine(texts.warningLevelInfo, sentence);
      final endOfLife = texts.cellAgeNearingNoLimit.replaceAll('.', '');
      final [galvanicInstalled, galvanicMade, solidInstalled] = cells;
      final expected = {
        galvanicInstalled.id: line(
          texts.cellAgeNearingInstallation(
            _count(texts, galvanicInstalled.level),
            galvanicInstalled.reached.format(),
          ),
        ),
        galvanicMade.id: line(
          texts.cellAgeNearingLimitManufacture(
            _count(texts, galvanicMade.level),
            galvanicMade.reached.format(),
          ),
        ),
        solidInstalled.id: line(
          texts.cellAgeNearingLimitInstallation(
            _count(texts, solidInstalled.level),
            solidInstalled.reached.format(),
          ),
        ),
      };
      // The placeholders of each sentence are filled in this language.
      for (final cell in cells) {
        expect(expected[cell.id], contains(cell.reached.format()));
        expect(expected[cell.id], contains(_count(texts, cell.level)));
      }
      expect(expected[galvanicInstalled.id], contains(endOfLife));
      expect(expected[galvanicMade.id], isNot(contains(endOfLife)));
      expect(expected[solidInstalled.id], isNot(contains(endOfLife)));

      // The home screen: each cell with its line.
      final home = find.byType(HomeScreen);
      expect(home, findsOneWidget);
      final onHome = _boxesUnder(home);
      for (final cell in cells) {
        expect(
          onHome.where((t) => t == expected[cell.id]),
          hasLength(1),
          reason: '$code, home, ${cell.name}: $onHome',
        );
      }
      // The lines of the cell ages of the home screen, in the order of the
      // positions, for the run screen below.
      final homeLines = _boxesUnder(
        find.descendant(of: home, matching: find.byType(CellAgeWarnings)),
      );
      expect(homeLines, [for (final cell in cells) expected[cell.id]]);

      // The screen of the unit.
      unawaited(AppNavigation.openUnit(tester.element(home), unitId));
      await settleOnData(
        tester,
        until: () =>
            find.byKey(const Key('unitName')).evaluate().isNotEmpty &&
            find.byType(CircularProgressIndicator).evaluate().isEmpty,
      );
      // Each cell by its position on the screen (round-k13-review.md,
      // "Should be corrected" 3): never through the kind its widget is given.
      for (final cell in cells) {
        final onUnit = _boxesUnder(
          find.byKey(ValueKey('position:${cell.position}')),
        );
        expect(onUnit, [
          expected[cell.id],
          // Under the solid state sensor, after its age, the warning of a
          // solid state sensor on a model that does not officially support
          // them (Arnaud's answer R9; test/ui/cells/
          // solid_state_warning_test.dart): no shipped model does.
          if (cell == solidInstalled)
            texts.warningLine(
              texts.warningLevelWarning,
              texts.cellSolidStateNotSupported,
            ),
        ], reason: '$code, unit, ${cell.name}: $onUnit');
      }

      // The screen of each cell.
      for (final cell in cells) {
        unawaited(
          UnitsRoutes.openCell(
            tester.element(find.byType(HomeScreen, skipOffstage: false)),
            cell.id,
          ),
        );
        await settleOnData(
          tester,
          until: () =>
              find.byKey(const Key('cellWarnings')).evaluate().isNotEmpty &&
              find.byType(CircularProgressIndicator).evaluate().isEmpty,
        );
        final onCell = _boxesUnder(find.byKey(const Key('cellWarnings')));
        expect(
          onCell.where((t) => t == expected[cell.id]),
          hasLength(1),
          reason: '$code, cell, ${cell.name}: $onCell',
        );
        expect(
          [
            for (final t in onCell)
              if (t.contains(endOfLife)) t,
          ],
          cell == galvanicInstalled ? [expected[cell.id]] : isEmpty,
          reason: '$code, cell, ${cell.name}: $onCell',
        );
        Navigator.of(tester.element(find.byKey(const Key('cellWarnings'))))
            .pop();
        await tester.pumpAndSettle();
      }

      // A checklist started on the unit, on the day of the home screen: the
      // row of the age of the cells says, for each cell, the line of the
      // home screen (decision D101 (a)).
      final runId = (await tester.runAsync(() async {
        final runs = await data.runs();
        final startable = (await runs.startableLists(unitId)).first;
        final started = await runs.start(
          unitId: unitId,
          definitionId: startable.definitionId,
          date: _today,
          time: ClockTime(8, 0),
        );
        return (started as RunStarted).runId;
      }))!;
      unawaited(
        RunRoutes.openRun(
          tester.element(find.byType(HomeScreen, skipOffstage: false)),
          runId,
        ),
      );
      await settleOnData(tester, until: runScreenRead);
      await tester.scrollUntilVisible(
        find.byType(RunCellAge).first,
        300,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('runList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      // The boxes of each position of the row, by the position of its slot.
      final byPosition = <int, List<String>>{
        for (final e in find.byType(RunCellAge).evaluate())
          (e.widget as RunCellAge).slot.position!.position: _boxesUnder(
            find.descendant(
              of: find.byWidget(e.widget),
              matching: find.byType(CellAgeWarnings),
            ),
          ),
      };
      // A warning line starts with the word of its level; the run screen
      // draws the widget as the screen of a cell does, which may add the
      // note of a question under the line (not a warning, not on the home
      // screen).
      final levelWords = [
        texts.warningLevelInfo,
        texts.warningLevelWarning,
        texts.warningLevelCritical,
      ];
      bool isWarningLine(String t) =>
          levelWords.any((w) => t.startsWith(texts.warningLine(w, '')));
      for (final cell in cells) {
        expect(byPosition[cell.position]?.where(isWarningLine), [
          expected[cell.id],
        ], reason: '$code, run, ${cell.name}: $byPosition');
      }
      // Line by line, the run screen and the home screen say the same.
      final runLines = [
        for (final cell in cells)
          ...?byPosition[cell.position]?.where(isWarningLine),
      ];
      expect(homeLines.every(isWarningLine), isTrue, reason: '$homeLines');
      expect(runLines, homeLines, reason: '$code, run against home');
      expect(
        [
          for (final t in runLines)
            if (t.contains(endOfLife)) t,
        ],
        [expected[galvanicInstalled.id]],
        reason: '$code, run: $runLines',
      );
    });
  }
}
