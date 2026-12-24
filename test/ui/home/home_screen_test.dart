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

// The home screen on INVENTED data held in memory (test/support/: the
// invented catalogue, the fake repositories, the invented units and warnings
// of home_fixtures.dart): its states, its units and their cards, the notice
// on translations, the models that the application ships, and where each
// touch leads. The warnings on the shipped files, with the requirements of
// the age of a cell, are in test/startup/home_cells_test.dart; the themes
// and the largest text are in test/ui/screens_test.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show SheetStatus, WarningLevel;
import 'package:universal_ccr_checklist/data/format/format_values.dart'
    show Undecided;
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/about/about_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/reading_body.dart';
import 'package:universal_ccr_checklist/ui/home/data_failure_view.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;
final Finder _modelNotice = find.byKey(const Key('draftNotice'));
final Finder _unitNotice = find.byKey(const Key('unitDraftNotice'));
final Finder _translationNotice = find.byKey(const Key('translationNotice'));

/// PLAT-21. REQUIREMENTS.md, line 32: "On a unit that I have not validated
/// yet, the application shows a visible notice, for example "Draft, not
/// validated: do not use it for a dive"."
const String _draftSentence =
    'On a unit that I have not validated yet, the application shows a '
    'visible notice, for example "Draft, not validated: do not use it for a '
    'dive".';

/// PLAT-35. REQUIREMENTS.md, line 38: "I validate the English and the
/// French; the other languages are reviewed by independent agents, and the
/// application says in those languages that the translation was not checked
/// by a human diver."
const String _translationSentence =
    'I validate the English and the French; the other languages are reviewed '
    'by independent agents, and the application says in those languages that '
    'the translation was not checked by a human diver.';

/// Starts the application on the home screen, the disclaimer skipped.
Future<FixedApplicationData> _home(
  WidgetTester tester, {
  FixedApplicationData? data,
  HomeUnits? units,
  Locale? locale,
  InMemorySettingsStore? store,
  RecordingLog? log,
  DateTime Function()? clock,
  bool settle = true,
}) async {
  final d =
      data ?? FixedApplicationData(units: FakeUnitsRepository(home: units));
  await startApp(
    tester,
    store ?? storeWithDisclaimerSkipped(),
    data: d,
    locale: locale,
    log: log,
    clock: clock,
    settle: settle,
  );
  return d;
}

/// Where [finder] stands in the list of the home screen, whatever the list
/// is scrolled to.
double _place(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dy +
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;

/// [button] takes the whole width of the list, less the margins of its
/// cards (decision D44 (c)).
void _expectFullWidth(WidgetTester tester, Finder button) {
  final list = tester.getRect(find.byType(ListView));
  final rect = tester.getRect(button);
  expect(rect.left, list.left + 16);
  expect(rect.right, list.right - 16);
}

/// Brings [finder] into view in the list of the home screen.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('its states', () {
    testWidgets('while the data is opened, the screen says so; the '
        'disclaimer does not wait for it', (tester) async {
      final data = FixedApplicationData();
      data.units_.holdReads = Completer<void>();
      await startApp(
        tester,
        InMemorySettingsStore(),
        data: data,
        settle: false,
      );
      expect(find.text(_en.disclaimerAccept), findsOneWidget);
      await tester.tap(find.text(_en.disclaimerAccept));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text(_en.homeLoading), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      data.units_.holdReads!.complete();
      await tester.pumpAndSettle();
      expect(find.text(_en.homeUnitsHeader), findsOneWidget);
    });

    testWidgets('data that cannot be opened: the failure screen stands in '
        'place of the home screen, behind the disclaimer as always, and the '
        'failure is not logged twice', (tester) async {
      final log = RecordingLog();
      await startApp(
        tester,
        InMemorySettingsStore(),
        log: log,
        data: FixedApplicationData(
          failure: const ApplicationDataException(
            DataStage.database,
            'DatabaseFileRefusedException',
          ),
        ),
      );
      expect(find.text(_en.disclaimerAccept), findsOneWidget);
      await tapAccept(tester);
      expect(find.byType(DataFailureView), findsOneWidget);
      expect(find.text(_en.dataFailureTitle), findsOneWidget);
      expect(find.text(_en.dataFailureText), findsOneWidget);
      expect(_modelNotice, findsNothing);
      expect(log.errors, isEmpty);
    });

    testWidgets('data that opened but cannot be read: the screen says so, '
        'logs it with its type, and "Try again" reads again', (tester) async {
      final log = RecordingLog();
      final data = FixedApplicationData(
        units: FakeUnitsRepository(home: fixtureHomeUnits()),
      );
      data.units_.readFailure = StateError('fixture: invented');
      await _home(tester, data: data, log: log);
      expect(find.byType(ReadFailedView), findsOneWidget);
      expect(find.text(_en.homeReadFailed), findsOneWidget);
      expect(find.text('Fixture unit one'), findsNothing);
      expect(log.errors.single.error, isA<StateError>());

      data.units_.readFailure = null;
      await tester.tap(find.text(_en.commonTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(ReadFailedView), findsNothing);
      expect(find.text('Fixture unit two'), findsOneWidget);
    });

    testWidgets('a catalogue that cannot be read is a failed read too, '
        'logged with its type', (tester) async {
      final log = RecordingLog();
      await _home(
        tester,
        log: log,
        data: FixedApplicationData(catalogue: _FailingCatalogue()),
      );
      expect(find.byType(ReadFailedView), findsOneWidget);
      expect(log.errors.single.error, isA<CatalogueException>());
    });

    testWidgets('a read that fails after the units were shown replaces them: '
        'the old warnings are never left on the screen (decision D44 (e))', (
      tester,
    ) async {
      final data = await _home(tester, units: fixtureHomeUnits());
      expect(find.text('Fixture unit two'), findsOneWidget);
      data.units_.readFailure = StateError('fixture: invented');
      data.units_.emit(DataChange({DataArea.cells}, unitId: 1));
      await tester.pumpAndSettle();
      expect(find.text('Fixture unit two'), findsNothing);
      expect(find.byType(NoticeBox), findsNothing);
      expect(find.text(_en.homeReadFailed), findsOneWidget);
    });
  });

  group('the units', () {
    testWidgets('no unit: the screen says so, and the button to add one '
        'opens the creation of a unit', (tester) async {
      await _home(tester);
      expect(find.text(_en.homeUnitsHeader), findsOneWidget);
      expect(find.text(_en.homeNoUnit), findsOneWidget);
      final add = find.widgetWithText(FilledButton, _en.homeAddUnit);
      expect(add, findsOneWidget);
      _expectFullWidth(tester, add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byType(NewUnitScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('the default unit first, with its word, then the others in '
        'the order the repository gives them; the button to add a unit '
        'under them (decisions D44 (c), (i))', (tester) async {
      await _home(tester, units: fixtureHomeUnits());
      expect(find.text(_en.homeNoUnit), findsNothing);
      expect(find.byKey(const Key('defaultUnit')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('unit:2')),
          matching: find.text(_en.homeDefaultUnit),
        ),
        findsOneWidget,
      );
      final two = _place(tester, find.text('Fixture unit two'));
      await _scrollTo(tester, find.text('Fixture unit one'));
      expect(_place(tester, find.text('Fixture unit one')), greaterThan(two));
      await _scrollTo(tester, find.byKey(const Key('addUnit')));
      expect(
        find.widgetWithText(OutlinedButton, _en.homeAddUnit),
        findsOneWidget,
      );
      _expectFullWidth(
        tester,
        find.widgetWithText(OutlinedButton, _en.homeAddUnit),
      );
    });

    testWidgets('the model of a unit: its name, "not decided yet", or that '
        'it cannot be read (decision D43 (t))', (tester) async {
      await _home(
        tester,
        units: HomeUnits([
          fixtureUnitToday(fixtureUnit(id: 1, cellCount: 1), const {}),
          fixtureUnitToday(
            fixtureUnit(
              id: 2,
              cellCount: 1,
              modelName: const Undecided('fixture.Q1'),
            ),
            const {},
          ),
          fixtureUnitToday(
            fixtureUnit(id: 3, cellCount: 1, modelReadable: false),
            const {},
          ),
        ], defaultUnitId: 1),
      );
      expect(find.text('Fixture model'), findsOneWidget);
      expect(find.text(_en.homeNameNotDecided), findsOneWidget);
      await _scrollTo(tester, find.text(_en.homeModelNotReadable));
      expect(find.text(_en.homeModelNotReadable), findsOneWidget);
    });

    testWidgets('PLAT-21: the card of a unit whose model is not validated '
        'carries the draft notice, and the card of a validated one does not. '
        '$_draftSentence', (tester) async {
      await _home(
        tester,
        units: HomeUnits([
          fixtureUnitToday(
            fixtureUnit(id: 1, cellCount: 1, showsDraftNotice: true),
            const {},
          ),
          fixtureUnitToday(
            fixtureUnit(id: 2, cellCount: 1, showsDraftNotice: false),
            const {},
          ),
        ], defaultUnitId: 1),
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('unit:1')),
          matching: _unitNotice,
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('unit:2')),
          matching: _unitNotice,
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: _unitNotice,
          matching: find.text(_en.homeDraftNotice),
        ),
        findsOneWidget,
      );
    });

    testWidgets('under a unit, by position: the warnings of each cell that '
        'has one, under the line of its position and its type; a neutral '
        'line for a position with no cell; nothing for a cell with nothing '
        'to show, and no level that a draft left open', (tester) async {
      await _home(tester, units: fixtureHomeUnits());
      // The default unit (two): a critical warning at 1, nothing at 2, no
      // cell at 3.
      final two = find.byKey(const ValueKey('unit:2'));
      expect(
        find.descendant(
          of: two,
          matching: find.text(_en.homeCellLine(1, 'Fixture cell type')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: two,
          matching: find.text(_en.homeCellLine(2, 'Fixture cell type')),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: two,
          matching: find.text(_en.homeCellNotEntered(3)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: two, matching: find.byType(NoticeBox)),
        findsOneWidget,
      );

      // Unit one: five positions.
      final one = find.byKey(const ValueKey('unit:1'));
      await _scrollTo(tester, find.byKey(const ValueKey('notEntered:5')));
      final texts = [
        for (final box in tester.widgetList<NoticeBox>(
          find.descendant(of: one, matching: find.byType(NoticeBox)),
        ))
          box.text,
      ];
      expect(texts, contains(_en.homeDraftNotice));
      expect(
        texts,
        contains(_en.cellAgeCannotBeJudged(_en.cannotJudgeGeneralRule)),
      );
      expect(texts, contains(_en.cellAgeCannotBeJudgedAll));
      expect(
        texts.where((t) => t.contains('fixture.Q3')),
        isEmpty,
        reason: 'a level left open is on the screen of the cell only',
      );
      expect(
        texts.where((t) => t.startsWith(_en.cellNotDecidedYet(''))),
        isEmpty,
      );
      expect(find.text(_en.homeCellNotEntered(5)), findsOneWidget);
    });

    testWidgets('a cell type that the application no longer ships, or whose '
        'name is not decided, is named so', (tester) async {
      final unit = fixtureUnit(id: 1, cellCount: 2);
      final age = CellAgeJudged(
        cannotJudge: const [
          NotJudged(
            place: RunPlace(cellId: 1),
            what: null,
            why: Because(NotJudgedReason.cellTypeUnknown),
          ),
        ],
      );
      await _home(
        tester,
        units: HomeUnits([
          UnitToday(unit, [
            PositionToday(1, [
              CellToday(
                fixtureCell(id: 1, unitId: 1, position: 1, typeShipped: false),
                age,
                null,
              ),
            ]),
            PositionToday(2, [
              CellToday(
                fixtureCell(
                  id: 2,
                  unitId: 1,
                  position: 2,
                  typeName: const Undecided('fixture.Q1'),
                ),
                age,
                null,
              ),
            ]),
          ]),
        ], defaultUnitId: 1),
      );
      expect(
        find.text(_en.homeCellLine(1, _en.homeCellTypeNotShipped)),
        findsOneWidget,
      );
      expect(
        find.text(_en.homeCellLine(2, _en.homeNameNotDecided)),
        findsOneWidget,
      );
    });

    testWidgets('a touch on a card opens the screen of its unit, and back '
        'comes home', (tester) async {
      await _home(tester, units: fixtureHomeUnits());
      await tester.tap(find.text('Fixture unit two'));
      await tester.pumpAndSettle();
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 2);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('a change of the units, the cells, the levels, the settings '
        'or the catalogue reads again and shows it at once; a field saved in '
        'a run or a change of a notification does not read (a run started or '
        'closed does: test/ui/home/home_run_test.dart)', (tester) async {
      final data = await _home(tester);
      expect(find.text(_en.homeNoUnit), findsOneWidget);
      final asked = data.units_.daysAsked.length;
      data.units_.home = fixtureHomeUnits();
      data.units_.emit(DataChange({DataArea.runContent}));
      data.units_.emit(DataChange({DataArea.cellNotifications}));
      await tester.pumpAndSettle();
      expect(data.units_.daysAsked, hasLength(asked));
      expect(find.text(_en.homeNoUnit), findsOneWidget);
      // What the home screen shows, written here and not read from the view
      // model: the levels too, since it judges with the levels as they are
      // now (decision D40 (h)), and the settings, which hold the default
      // unit (decision D40 (c)).
      const shown = [
        DataArea.units,
        DataArea.cells,
        DataArea.levels,
        DataArea.settings,
        DataArea.catalogue,
      ];
      for (final area in shown) {
        data.units_.emit(DataChange({area}));
        await tester.pumpAndSettle();
      }
      expect(data.units_.daysAsked, hasLength(asked + shown.length));
      expect(find.text('Fixture unit two'), findsOneWidget);
    });

    testWidgets('at midnight the home screen reads on the new day, with no '
        'restart', (tester) async {
      // TEST FIXTURE: an invented moment, a minute before midnight.
      var now = DateTime(2026, 12, 6, 23, 59);
      final data = await _home(tester, clock: () => now);
      expect(data.units_.daysAsked.last, CalendarDate(2026, 12, 6));
      now = DateTime(2026, 12, 7, 0, 0, 2);
      await tester.pump(const Duration(minutes: 1, seconds: 2));
      await tester.pumpAndSettle();
      expect(data.units_.daysAsked.last, CalendarDate(2026, 12, 7));
    });
  });

  group('what a screen reader reads of the card of a unit (decision D51 '
      '(f); rules R3.20, R3.21)', () {
    final months = _en.ageMonths(fixtureMonths);
    final day = fixtureReachedDay.format();
    final info = _en.warningLine(
      _en.warningLevelInfo,
      _en.cellAgeNearingInstallation(months, day),
    );
    final cellLine = _en.homeCellLine(1, 'Fixture cell type');

    /// The card of the unit [id]: one node, a button whose touch says that
    /// it opens the unit, and whose label is [lines] in this order, one
    /// line after the other.
    Future<void> expectCard(
      WidgetTester tester,
      int id,
      List<String> lines,
    ) async {
      final node = tester.getSemantics(
        find.descendant(
          of: find.byKey(ValueKey('unit:$id')),
          matching: find.byType(InkWell),
        ),
      );
      expect(
        node,
        isSemantics(
          label: lines.join('\n'),
          isButton: true,
          hasTapAction: true,
          onTapHint: _en.homeOpenUnit,
        ),
      );
      // Nothing under it is a node of its own: nothing is read twice or
      // apart from its cell.
      expect(node.childrenCount, 0);
    }

    Future<void> showOne(
      WidgetTester tester,
      Map<int, (CellAgeToday, CellDatesToday?)> ages, {
      int cellCount = 2,
      bool draft = false,
      bool isDefault = false,
    }) => _home(
      tester,
      units: HomeUnits([
        fixtureUnitToday(
          fixtureUnit(id: 1, cellCount: cellCount, showsDraftNotice: draft),
          ages,
        ),
      ], defaultUnitId: isDefault ? 1 : null),
    );

    testWidgets('no warning: the unit, then a position with no cell; a cell '
        'with nothing to show says nothing', (tester) async {
      final semantics = tester.ensureSemantics();
      await showOne(tester, {1: (fixtureNothing(), fixtureBothDates())});
      await expectCard(tester, 1, [
        'Fixture unit 1',
        'Fixture model',
        _en.homeCellNotEntered(2),
      ]);
      semantics.dispose();
    });

    testWidgets('an info: the unit, "Default unit", then the cell and its '
        'warning, with the word of its level', (tester) async {
      final semantics = tester.ensureSemantics();
      await showOne(tester, {
        1: (
          CellAgeJudged(
            warnings: [
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.info,
                  cause: WarningCause.cellAgeNearing,
                ),
              ),
            ],
          ),
          fixtureBothDates(),
        ),
      }, isDefault: true);
      await expectCard(tester, 1, [
        'Fixture unit 1',
        'Fixture model',
        _en.homeDefaultUnit,
        cellLine,
        info,
        _en.homeCellNotEntered(2),
      ]);
      semantics.dispose();
    });

    testWidgets('a warning that is "at least" its level: read with its '
        'level and "or higher: not decided yet"', (tester) async {
      final semantics = tester.ensureSemantics();
      await showOne(tester, {
        1: (
          CellAgeJudged(
            warnings: [
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.warning,
                  cause: WarningCause.cellAge,
                ),
                mayBeHigher: const [WaitsFor('fixture.Q2')],
              ),
            ],
          ),
          fixtureBothDates(),
        ),
      }, cellCount: 1);
      await expectCard(tester, 1, [
        'Fixture unit 1',
        'Fixture model',
        cellLine,
        _en.warningAtLeastLine(
          _en.warningLevelWarning,
          _en.cellAgeReachedInstallation(months),
        ),
      ]);
      semantics.dispose();
    });

    testWidgets('"cannot be judged": read with its cell, never as a level', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await showOne(tester, {
        1: (const CellAgeNotJudged(), const CellDatesNotRead()),
        2: (
          CellAgeJudged(
            cannotJudge: const [
              NotJudged(
                place: RunPlace(cellId: 2),
                what: null,
                why: Because(NotJudgedReason.cellTypeUnknown),
              ),
            ],
          ),
          null,
        ),
      });
      await expectCard(tester, 1, [
        'Fixture unit 1',
        'Fixture model',
        cellLine,
        _en.cellAgeCannotBeJudgedAll,
        _en.homeCellLine(2, 'Fixture cell type'),
        _en.cellAgeCannotBeJudged(_en.cannotJudgeCellTypeUnknown),
      ]);
      semantics.dispose();
    });

    testWidgets('the draft notice: read after the unit, before its cells', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await showOne(tester, {
        1: (
          CellAgeJudged(
            warnings: [
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.info,
                  cause: WarningCause.cellAgeNearing,
                ),
              ),
            ],
          ),
          fixtureBothDates(),
        ),
      }, draft: true);
      await expectCard(tester, 1, [
        'Fixture unit 1',
        'Fixture model',
        _en.homeDraftNotice,
        cellLine,
        info,
        _en.homeCellNotEntered(2),
      ]);
      semantics.dispose();
    });

    testWidgets('two cells with one warning each: each warning is read with '
        'its own cell, a position with no cell between them', (tester) async {
      final semantics = tester.ensureSemantics();
      final critical = fixtureWarning(
        level: WarningLevel.critical,
        cause: WarningCause.valueLimit,
        cellId: 3,
      );
      await showOne(tester, {
        1: (
          CellAgeJudged(
            warnings: [
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.info,
                  cause: WarningCause.cellAgeNearing,
                ),
              ),
            ],
          ),
          fixtureBothDates(),
        ),
        3: (CellAgeJudged(warnings: [ShownWarning(critical)]), null),
      }, cellCount: 3);
      await expectCard(tester, 1, [
        'Fixture unit 1',
        'Fixture model',
        cellLine,
        info,
        _en.homeCellNotEntered(2),
        _en.homeCellLine(3, 'Fixture cell type'),
        _en.warningLine(_en.warningLevelCritical, _en.cellWarningOther),
      ]);
      semantics.dispose();
    });
  });

  group('what a screen reader reads of a card is what the card draws, in '
      'the order drawn (decision D53 (j))', () {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('${locale.languageCode}: the long fixture (five positions, '
          'three warnings on one cell, the draft notice)', (tester) async {
        // A view tall enough for every card, so that each text is drawn.
        tester.view.physicalSize = const Size(800, 6000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        final units = fixtureLongHomeUnits();
        await _home(tester, units: units, locale: locale);
        expect(units.units, isNotEmpty);
        for (final unit in units.units) {
          final card = find.byKey(ValueKey('unit:${unit.unit.id}'));
          // Each text of the card, in the order of the page: from the top,
          // then from the start of the line.
          final drawn =
              [
                for (final e
                    in find
                        .descendant(of: card, matching: find.byType(Text))
                        .evaluate())
                  (
                    (e.renderObject! as RenderBox).localToGlobal(Offset.zero),
                    (e.widget as Text).data!,
                  ),
              ]..sort((a, b) {
                final byTop = a.$1.dy.compareTo(b.$1.dy);
                return byTop != 0 ? byTop : a.$1.dx.compareTo(b.$1.dx);
              });
          expect(drawn, hasLength(greaterThan(5)));
          final label = tester
              .getSemantics(
                find.descendant(of: card, matching: find.byType(InkWell)),
              )
              .getSemanticsData()
              .label;
          expect(
            label,
            [for (final (_, text) in drawn) text].join('\n'),
            reason: 'unit ${unit.unit.id}',
          );
        }
        semantics.dispose();
      });
    }
  });

  group('how it is drawn', () {
    testWidgets('the headings are headings for a screen reader: the units, '
        'the checklists, and the name of each model', (tester) async {
      final semantics = tester.ensureSemantics();
      await _home(tester);
      for (final heading in [
        _en.homeUnitsHeader,
        _en.homeChecklistsHeader,
        'Invented draft rebreather',
        _en.homeNameNotDecided,
      ]) {
        await _scrollTo(tester, find.text(heading));
        expect(
          tester.getSemantics(find.text(heading)),
          isSemantics(label: heading, isHeader: true),
          reason: heading,
        );
      }
      semantics.dispose();
    });

    testWidgets('the draft notice, on a unit and on a model, is in the style '
        'of a warning, never of the critical level, which is kept for the '
        'critical warnings (decisions D32, D44 (ad))', (tester) async {
      await _home(
        tester,
        units: HomeUnits([
          fixtureUnitToday(
            fixtureUnit(id: 1, cellCount: 1, showsDraftNotice: true),
            const {},
          ),
        ], defaultUnitId: 1),
      );
      final onUnit = tester.widget<NoticeBox>(
        find.descendant(of: _unitNotice, matching: find.byType(NoticeBox)),
      );
      expect(onUnit.style, same(_colours.warning));
      expect(onUnit.style, isNot(same(_colours.critical)));
      await _scrollTo(tester, _modelNotice);
      final onModel = tester.widget<NoticeBox>(
        find.descendant(of: _modelNotice, matching: find.byType(NoticeBox)),
      );
      expect(onModel.style, same(_colours.warning));
    });
  });

  group('the settings', () {
    testWidgets('the button of the bar opens the settings, and back comes '
        'home', (tester) async {
      await _home(tester);
      await tester.tap(find.byTooltip(_en.homeOpenSettings));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('the notice on translations', () {
    for (final language in ['es', 'de', 'pl']) {
      testWidgets('PLAT-35: $language, the language of the phone: the notice, '
          'first on the screen, in the colours of an info. '
          '$_translationSentence', (tester) async {
        await _home(tester, locale: Locale(language));
        final texts = lookupAppLocalizations(Locale(language));
        expect(_translationNotice, findsOneWidget);
        final box = tester.widget<NoticeBox>(_translationNotice);
        expect(box.text, texts.translationNotice);
        expect(box.style, same(_colours.info));
        expect(
          tester.getTopLeft(_translationNotice).dy,
          lessThan(tester.getTopLeft(find.text(texts.homeUnitsHeader)).dy),
        );
      });
    }

    for (final language in ['en', 'fr']) {
      testWidgets('PLAT-35: $language: no notice (Arnaud validates these '
          'two). $_translationSentence', (tester) async {
        await _home(tester, locale: Locale(language));
        expect(_translationNotice, findsNothing);
      });
    }

    testWidgets('a language that the diver chose in the settings: no notice '
        'on the home screen, the line under the choice says it (decision D44 '
        '(k))', (tester) async {
      await _home(
        tester,
        locale: const Locale('de'),
        store: InMemorySettingsStore({
          ...storeWithDisclaimerSkipped().values,
          SettingKey.language: 'de',
        }),
      );
      expect(_translationNotice, findsNothing);
    });

    testWidgets('PLAT-35: hidden by its button, it is gone at once, also at '
        'the next start and in another of the three languages (decision D40 '
        '(m)). $_translationSentence', (tester) async {
      final store = storeWithDisclaimerSkipped();
      await _home(tester, store: store, locale: const Locale('es'));
      final es = lookupAppLocalizations(const Locale('es'));
      await tester.tap(find.text(es.translationNoticeHide));
      await tester.pump();
      expect(_translationNotice, findsNothing);
      await tester.pumpAndSettle();
      await _home(tester, store: store, locale: const Locale('pl'));
      expect(
        find.text(lookupAppLocalizations(const Locale('pl')).homeUnitsHeader),
        findsOneWidget,
      );
      expect(_translationNotice, findsNothing);
    });

    testWidgets('hidden when the choice cannot be kept: gone until the '
        'application closes, back at the next start (decision D43 (i))', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped();
      await _home(tester, store: store, locale: const Locale('pl'));
      store.failing = true;
      final pl = lookupAppLocalizations(const Locale('pl'));
      await tester.tap(find.text(pl.translationNoticeHide));
      await tester.pumpAndSettle();
      expect(_translationNotice, findsNothing);
      store.failing = false;
      await _home(tester, store: store, locale: const Locale('pl'));
      expect(_translationNotice, findsOneWidget);
    });

    test('its English is the text TX9 of the shipped application texts file, '
        'word for word', () {
      final files = [
        for (final f in Directory('assets/checklists').listSync())
          if (f is File && f.path.endsWith('.json'))
            ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
      ];
      expect(files, isNotEmpty, reason: 'run tools/check.sh first');
      final tx9 = decodeShippedFiles(files).appTexts.texts
          .singleWhere((t) => t.id == 'app-texts.TX9');
      final english = tx9.text.valueOrNull!.entries['en'];
      final arb = jsonDecode(
        File('lib/l10n/app_en.arb').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(arb['translationNotice'], english);
      expect(_en.translationNotice, english);
    });
  });

  group('the checklists of the application, under the units', () {
    testWidgets('each model, and under it its lists by their titles, in the '
        'order of its file, with their kind; touching a list opens its '
        'About tab (decision D86 (c))', (tester) async {
      await _home(tester);
      final names = [
        _en.homeChecklistsHeader,
        'Invented draft rebreather',
        'Invented checklist',
        'Invented reminder',
        _en.homeTitleNotDecided,
        _en.homeNameNotDecided,
        'Invented sealed checklist',
      ];
      var last = double.negativeInfinity;
      for (final name in names) {
        await _scrollTo(tester, find.text(name));
        final top =
            tester.getTopLeft(find.text(name)).dy +
            tester
                .state<ScrollableState>(find.byType(Scrollable).first)
                .position
                .pixels;
        expect(top, greaterThan(last), reason: name);
        last = top;
      }
      await tester.tap(find.text('Invented sealed checklist'));
      await tester.pumpAndSettle();
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('aboutListTitle'))).data,
        'Invented sealed checklist',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the rows of the lists open their About tab (decision D86 '
        '(c), in place of D44 (b)): a touch, and a screen reader activates '
        'it, with its hint; no long press', (tester) async {
      final semantics = tester.ensureSemantics();
      await _home(tester);
      for (final title in [
        'Invented checklist',
        'Invented reminder',
        _en.homeTitleNotDecided,
        'Invented sealed checklist',
      ]) {
        await _scrollTo(tester, find.text(title));
        final tile = tester.widget<ListTile>(
          find.ancestor(of: find.text(title), matching: find.byType(ListTile)),
        );
        expect(tile.onTap, isNotNull, reason: title);
        expect(tile.onLongPress, isNull, reason: title);
        expect(
          tester.getSemantics(find.text(title)),
          isSemantics(
            isButton: true,
            hasTapAction: true,
            onTapHint: _en.aboutOpenHint,
          ),
          reason: title,
        );
        expect(
          tester.getSemantics(find.text(title)),
          isNot(isSemantics(hasLongPressAction: true)),
          reason: title,
        );
      }
      semantics.dispose();
    });

    testWidgets('the draft notice under a model whose sheet is not sealed, '
        'above its lists, and under no other', (tester) async {
      await _home(tester);
      await _scrollTo(tester, find.text('Invented checklist'));
      expect(_modelNotice, findsOneWidget);
      expect(
        tester.getRect(_modelNotice).top,
        greaterThan(
          tester.getRect(find.text('Invented draft rebreather')).bottom,
        ),
      );
      expect(
        tester.getRect(_modelNotice).bottom,
        lessThan(tester.getRect(find.text('Invented checklist')).top),
      );
    });

    testWidgets('the notice is shown exactly where the repository says that '
        'a model needs it, whatever the state of its sheet', (tester) async {
      for (final (sheet, needed) in [
        (SheetStatus.sealed, true),
        (SheetStatus.sealed, false),
        (SheetStatus.draft, true),
        (SheetStatus.none, true),
      ]) {
        final model = inventedCatalogue().last;
        await _home(
          tester,
          data: FixedApplicationData(
            catalogue: FixedCatalogue([
              CatalogueModel(
                modelKey: model.modelKey,
                name: model.name,
                defaultLanguage: model.defaultLanguage,
                sheet: sheet,
                showsDraftNotice: needed,
                lists: model.lists,
              ),
            ]),
          ),
        );
        await _scrollTo(tester, find.text('Invented sealed checklist'));
        expect(_modelNotice, findsNWidgets(needed ? 1 : 0), reason: '$sheet');
      }
    });

    testWidgets('a title in the language of the application when the file '
        'holds it, else in the default language of the file', (tester) async {
      await _home(tester, locale: const Locale('fr'));
      await _scrollTo(tester, find.text('Invented reminder'));
      expect(find.text('Liste inventée'), findsOneWidget);
    });

    testWidgets('no model shipped: the screen says so', (tester) async {
      await _home(
        tester,
        data: FixedApplicationData(catalogue: FixedCatalogue(const [])),
      );
      expect(find.text(_en.homeEmpty), findsOneWidget);
    });
  });
}

/// TEST FIXTURE: a catalogue whose lists cannot be read back.
class _FailingCatalogue implements CatalogueRepository {
  @override
  Future<List<CatalogueModel>> shippedModels() async =>
      throw const CatalogueException(1);

  @override
  Future<ListAbout?> about(int definitionId) async =>
      throw CatalogueException(definitionId);

  @override
  Future<List<ReminderList>?> reminderListsOfUnit(int unitId) async =>
      throw const CatalogueException(1);

  @override
  Future<ReminderList?> reminderListOfUnit(
    int definitionId,
    int unitId,
  ) async => throw CatalogueException(definitionId);

  @override
  Future<List<ReminderList>> remindersAfterCompletion(int runId) async =>
      throw const CatalogueException(1);
}
