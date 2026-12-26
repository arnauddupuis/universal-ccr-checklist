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

// The entry points of a checklist on the home screen (task E of the trip
// build), on INVENTED data held in memory (test/support/: the fake of the
// runs, the invented units of home_fixtures.dart): the starts under the
// card of the default unit, every refusal of a start said in place with
// what to do, the choice of Metric or Imperial before the first start, the
// checklist in progress at the top and opened once at the start of the
// process, and what wakes the screen. The same on the shipped files and a
// real database: test/completion/one_at_a_time_test.dart. The themes and
// the largest text: test/ui/screens_test.dart (test/ui/screen_cases/
// shell_cases.dart).
//
// TEST FIXTURES, INVENTED: the units, the lists, the runs, the dates, the
// numbers of the lists and of the runs, the moment of the clock.
import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_view_model.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/start_system_choice.dart'
    show StartSystemChoice;
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../rules/support/trial.dart' show expectQuoted;
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart'
    show readNodes, scrollTo, tapScrolled;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// What a screen reader reads on the screen, in its order: each node that
/// is not merged into its parent, with what it merged (a box said in place
/// is one node whose text is merged up into it).
List<String> _spoken(WidgetTester tester) => [
  for (final SemanticsNode n in readNodes(tester, find.byType(ListView)))
    if (n.getSemanticsData().label.isNotEmpty) n.getSemanticsData().label,
];

/// CHK-04. REQUIREMENTS.md, line 167.
const String chk04 =
    'L167: "start a checklist process (process can be started for any units '
    'defined, but uses the `default` one by default)"';

/// CHK-05. REQUIREMENTS.md, line 167.
const String chk05 = 'L167: "pre-fill user data (name, date, time)"';

/// CHK-09. REQUIREMENTS.md, line 168.
const String chk09 =
    'L168: "there is never more than one checklist in progress."';

/// CHK-21. REQUIREMENTS.md, line 168.
const String chk21 =
    'L168: "A checklist in progress must be completed, aborted or cancelled '
    'before another one is started."';

/// CHK-27. REQUIREMENTS.md, line 169.
const String chk27 = 'L169: "and it reopens where it was left."';

/// TEST FIXTURE: the moment of the clock of the application, an invented
/// day that is not today, so that a date taken from the phone fails.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

/// Starts the application on [data] (the home screen of [fixtureHomeUnits]
/// with one list that can be started on its default unit, by default).
Future<FixedApplicationData> _home(
  WidgetTester tester, {
  FixedApplicationData? data,
  InMemorySettingsStore? store,
  RecordingLog? log,
  FakeCellReminders? reminders,
}) async {
  final d = data ?? fixtureHomeRunData();
  await startApp(
    tester,
    store ?? storeWithDisclaimerSkipped(),
    data: d,
    clock: _now,
    log: log,
    reminders: reminders,
  );
  return d;
}

Finder _startOf(int definitionId) =>
    find.byKey(ValueKey('startList:$definitionId'));

final Finder _start = _startOf(fixtureListId);

/// What the box said under the start of [definitionId], or null.
String? _said(WidgetTester tester, [int definitionId = fixtureListId]) {
  final box = find.descendant(
    of: find.byKey(ValueKey('startSaid:$definitionId')),
    matching: find.byType(NoticeBox),
  );
  return box.evaluate().isEmpty ? null : tester.widget<NoticeBox>(box).text;
}

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

/// The settings of the route on top.
RouteSettings _top(WidgetTester tester) {
  Route<dynamic>? top;
  _navigator(tester).popUntil((r) {
    top = r;
    return true;
  });
  return top!.settings;
}

/// How many screens of a run the navigator holds, shown or not.
int _runScreens(WidgetTester tester) =>
    find.byType(RunScreen, skipOffstage: false).evaluate().length;

/// Leaves the screen on top.
Future<void> _back(WidgetTester tester) async {
  _navigator(tester).pop();
  await tester.pumpAndSettle();
}

/// The text of the start of [list] as the screen draws it.
String _startLabel(StartableList list) =>
    _en.runStartList((list.title as Known<LocalizedText>).value.entries['en']!);

void main() {
  group('CHK-04: the start under the default unit', () {
    testWidgets('CHK-04 (the part "uses the `default` one by default"): with '
        'no checklist in progress, one button "Start" per list that the '
        'repository gives, under the card of the default unit only, in its '
        'order, each a target of the height of a run screen; the card stays '
        'one target. $chk04', (tester) async {
      expectQuoted(chk04);
      final lists = [
        fixtureStartable(),
        fixtureStartable(
          definitionId: fixtureSecondListId,
          title: 'Fixture second checklist',
        ),
      ];
      await _home(
        tester,
        data: fixtureHomeRunData(runs: fixtureHomeRuns(lists: lists)),
      );
      final starts = find.byKey(const Key('homeStarts'));
      expect(starts, findsOneWidget);
      for (final list in lists) {
        expect(
          find.descendant(of: starts, matching: find.text(_startLabel(list))),
          findsOneWidget,
        );
      }
      // Under the card of the default unit (2), above the other unit (1).
      final defaultCard = find.byKey(const ValueKey('unit:2'));
      final otherCard = find.byKey(const ValueKey('unit:1'));
      final firstStart = tester.getRect(_start);
      expect(
        firstStart.top,
        greaterThanOrEqualTo(tester.getRect(defaultCard).bottom),
      );
      expect(firstStart.bottom, lessThan(tester.getRect(otherCard).top));
      expect(
        tester.getRect(_startOf(fixtureSecondListId)).top,
        greaterThanOrEqualTo(firstStart.bottom),
      );
      // Each a target of the height of a run screen, of the whole width.
      for (final id in [fixtureListId, fixtureSecondListId]) {
        final button = tester.getRect(
          find.descendant(
            of: _startOf(id),
            matching: find.byType(FilledButton),
          ),
        );
        expect(button.height, greaterThanOrEqualTo(_runTarget()));
        // The margins of the cards (decision D44 (c)).
        expect(button.width, tester.getRect(find.byType(ListView)).width - 32);
      }
      // The card is still one target, which does not read the starts.
      final semantics = tester.ensureSemantics();
      final card = tester.getSemantics(
        find.descendant(of: defaultCard, matching: find.byType(InkWell)),
      );
      expect(card.label, isNot(contains(_startLabel(lists.first))));
      semantics.dispose();
    });

    testWidgets('CHK-04: one touch starts the list on the DEFAULT unit, dated '
        'the day and the time of ONE reading of the clock of the application '
        '(also the moment of the start: review of round B of his answers of '
        '2026-12-25, S1), and opens the new run at once, with no screen of '
        'its own (CHK-05: the name is the repository\'s, from the settings: '
        'one_at_a_time_test.dart). $chk04 $chk05', (tester) async {
      expectQuoted(chk04);
      expectQuoted(chk05);
      final data = await _home(tester);
      final runs = data.runs_;
      final firstId = runs.nextId;
      await tapScrolled(tester, _start);
      expect(runs.calls, hasLength(1));
      expect(
        runs.calls.single,
        'start(2, $fixtureListId, $_today, ${ClockTime.fromDateTime(_now())})',
      );
      expect(runs.startedAts, [_now()]);
      expect(_runScreens(tester), 1);
      expect(_top(tester).name, RunRoutes.run);
      expect(_top(tester).arguments, RunRoute(firstId));
    });

    testWidgets('the starts are under the default unit ONLY: scrolled to the '
        'other unit, no start is under its card (review of task E, '
        '"Should" 3, F16)', (tester) async {
      await _home(tester);
      final other = find.byKey(const ValueKey('unit:1'));
      await scrollTo(tester, other);
      await tester.ensureVisible(other);
      await tester.pumpAndSettle();
      final below = tester.getRect(other).bottom;
      final starts = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('startList:'),
        skipOffstage: false,
      );
      expect(starts, findsWidgets);
      for (final start in starts.evaluate()) {
        expect(
          tester.getRect(find.byWidget(start.widget, skipOffstage: false)).top,
          lessThan(below),
          reason: 'a start under the card of a unit that is not the default',
        );
      }
      expect(
        find.byKey(const Key('homeStarts'), skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('with two lists, a refusal is said under the list touched '
        'only (review of task E, "Should" 3, F3)', (tester) async {
      final data = await _home(
        tester,
        data: fixtureHomeRunData(
          runs: fixtureHomeRuns(
            lists: [
              fixtureStartable(),
              fixtureStartable(
                definitionId: fixtureSecondListId,
                title: 'Fixture second checklist',
              ),
            ],
          ),
        ),
      );
      data.runs_.startOutcome = const StartRefusedUnitArchived();
      await tapScrolled(tester, _startOf(fixtureSecondListId));
      expect(_said(tester, fixtureSecondListId), _en.runStartRefusedArchived);
      expect(_said(tester, fixtureListId), isNull);
      expect(
        find.byKey(const ValueKey('startSaid:$fixtureListId')),
        findsNothing,
      );
    });

    testWidgets('no start on home with no default unit, nor when the '
        'repository gives no list for it', (tester) async {
      await _home(
        tester,
        data: fixtureHomeRunData(runs: fixtureHomeRuns(lists: const [])),
      );
      expect(find.byKey(const Key('homeStarts')), findsNothing);
      await _home(
        tester,
        data: FixedApplicationData(
          runs: FakeRunsRepository()
            ..startable = {
              2: [fixtureStartable()],
            },
        ),
      );
      expect(find.byKey(const Key('homeStarts')), findsNothing);
      expect(find.text(_en.homeNoUnit), findsOneWidget);
    });

    testWidgets('a double touch starts once: while the start runs its button '
        'says so, is disabled and read so by a screen reader, and no other '
        'start is offered', (tester) async {
      final data = await _home(
        tester,
        data: fixtureHomeRunData(
          runs: fixtureHomeRuns(
            lists: [
              fixtureStartable(),
              fixtureStartable(
                definitionId: fixtureSecondListId,
                title: 'Fixture second checklist',
              ),
            ],
          ),
        ),
      );
      final runs = data.runs_;
      final hold = runs.holdWrites = Completer<void>();
      await scrollTo(tester, _start);
      await tester.tap(_start);
      await tester.pump();
      await tester.tap(_start, warnIfMissed: false);
      await tester.tap(_startOf(fixtureSecondListId), warnIfMissed: false);
      await tester.pump();
      expect(runs.calls, hasLength(1));
      expect(
        find.descendant(of: _start, matching: find.text(_en.runStartStarting)),
        findsOneWidget,
      );
      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text(_en.runStartStarting)).label,
        _en.runStartStarting,
      );
      semantics.dispose();
      hold.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(runs.calls, hasLength(1));
      expect(_runScreens(tester), 1);
    });

    testWidgets('two starts asked at once write once: the view model keeps '
        'its own guard, under the disabled buttons', (tester) async {
      final data = await _home(tester);
      final runs = data.runs_;
      final hold = runs.holdWrites = Completer<void>();
      final model = tester
          .element(find.byType(HomeScreen))
          .read<HomeViewModel>();
      Future<StartSystemChoice?> none() async => null;
      unawaited(
        model.startList(
          unitId: 2,
          definitionId: fixtureListId,
          chooseSystem: none,
        ),
      );
      unawaited(
        model.startList(
          unitId: 2,
          definitionId: fixtureSecondListId,
          chooseSystem: none,
        ),
      );
      await tester.pump();
      hold.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(runs.calls, hasLength(1));
    });

    testWidgets('a screen opened on top while the start runs (a touch on a '
        'notification, decision D62 (e)) does not lose the start: the run '
        'opens once it is kept, and nothing is sent twice', (tester) async {
      final reminders = FakeCellReminders();
      final data = await _home(tester, reminders: reminders);
      final runs = data.runs_;
      final hold = runs.holdWrites = Completer<void>();
      await scrollTo(tester, _start);
      await tester.tap(_start);
      await tester.pump();
      reminders.touch(2);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);
      hold.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(runs.calls, hasLength(1));
      expect(_runScreens(tester), 1);
      await _back(tester);
      await _back(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
      // Not "Starting…" any more: the run is in progress for the fake.
      expect(find.text(_en.runStartStarting), findsNothing);
    });
  });

  group('one clock for the date and the time of a start (review of task E, '
      '"Should" 4)', () {
    /// Starts the list on the default unit with the view model alone: the
    /// day of the application from [appClock] (read once, when the day is
    /// made: it has not turned at midnight yet), the time of the start
    /// from [clock], which gives the next of its instants at each reading.
    Future<String> startWith(
      DateTime Function() appClock,
      List<DateTime> clock,
    ) async {
      final data = fixtureHomeRunData();
      final day = AppDay(now: appClock);
      addTearDown(day.dispose);
      var readings = 0;
      final model = HomeViewModel(
        diver: data,
        data: data,
        day: day,
        log: RecordingLog(),
        now: () => clock[readings++],
      );
      addTearDown(model.dispose);
      final id = await model.startList(
        unitId: 2,
        definitionId: fixtureListId,
        chooseSystem: () async => null,
      );
      expect(id, isNotNull);
      expect(readings, 1, reason: 'the clock of the start is read once');
      return data.runs_.calls.single;
    }

    test('a clock that crosses midnight between two readings: the date and '
        'the time come from ONE instant, the first', () async {
      // TEST FIXTURES, INVENTED: one millisecond before midnight, then
      // after it.
      final call = await startWith(() => DateTime(2026, 12, 7, 23, 59, 59), [
        DateTime(2026, 12, 7, 23, 59, 59, 999),
        DateTime(2026, 12, 8, 0, 0, 0, 1),
      ]);
      expect(
        call,
        'start(2, $fixtureListId, ${CalendarDate(2026, 12, 7)}, '
        '${ClockTime.fromDateTime(DateTime(2026, 12, 7, 23, 59))})',
      );
    });

    test(
      'a start in the margin after midnight in which the day of the '
      'application has not turned yet (AppDay.afterMidnight): dated the '
      'day of the instant at its time, never the day before at 00:00',
      () async {
        final instant = DateTime(2026, 12, 8).add(AppDay.afterMidnight ~/ 2);
        final call = await startWith(() => DateTime(2026, 12, 7, 23, 59, 59), [
          instant,
        ]);
        expect(
          call,
          'start(2, $fixtureListId, ${CalendarDate.fromDateTime(instant)}, '
          '${ClockTime.fromDateTime(instant)})',
        );
      },
    );

    test('the day of the application LAGGING hours behind the clock of the '
        'start (a home screen left open across midnight, a change of time '
        'zone while the application stays in front): the run is dated the '
        'day of the instant of its start at its time, never the day of the '
        'application, and that same instant is given as the moment of the '
        'start (review of round B of his answers of 2026-12-25, S1: a run '
        'dated the day before its start would become a past checklist typed '
        'by hand, REQUIREMENTS.md line 172)', () async {
      // TEST FIXTURES, INVENTED: the day of the application made at 23:00,
      // the start at 08:00 two days later.
      final instant = DateTime(2026, 12, 9, 8);
      final data = fixtureHomeRunData();
      final day = AppDay(now: () => DateTime(2026, 12, 7, 23));
      addTearDown(day.dispose);
      expect(day.today, CalendarDate(2026, 12, 7));
      final model = HomeViewModel(
        diver: data,
        data: data,
        day: day,
        log: RecordingLog(),
        now: () => instant,
      );
      addTearDown(model.dispose);
      expect(
        await model.startList(
          unitId: 2,
          definitionId: fixtureListId,
          chooseSystem: () async => null,
        ),
        isNotNull,
      );
      expect(data.runs_.calls, [
        'start(2, $fixtureListId, ${CalendarDate(2026, 12, 9)}, '
            '${ClockTime.fromDateTime(instant)})',
      ]);
      expect(data.runs_.startedAts, [instant]);
    });
  });

  group('D65 (f): Metric or Imperial before the first start', () {
    testWidgets('while the setting is not chosen, a touch on "Start" first '
        'shows the two choices in the words of the settings under one '
        'sentence; leaving the choice starts and saves nothing; a choice is '
        'saved through the settings of the diver, then the run starts', (
      tester,
    ) async {
      final settings = fixtureSettingsWith(null);
      final data = await _home(
        tester,
        data: fixtureHomeRunData(settings: settings),
      );
      final runs = data.runs_;
      await tapScrolled(tester, _start);
      final dialog = find.byKey(const Key('startSystemDialog'));
      expect(dialog, findsOneWidget);
      expect(
        find.descendant(of: dialog, matching: find.text(_en.runStartUnitsWhy)),
        findsOneWidget,
      );
      for (final words in [_en.settingsMetric, _en.settingsImperial]) {
        expect(
          find.descendant(of: dialog, matching: find.text(words)),
          findsOneWidget,
        );
      }
      // Leaving the choice.
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
      expect(settings.calls, isEmpty);
      expect(runs.calls, isEmpty);
      expect(_runScreens(tester), 0);
      expect(find.text(_en.runStartStarting), findsNothing);
      // Choosing Imperial.
      await tapScrolled(tester, _start);
      await tester.tap(
        find.byKey(ValueKey('startSystem:${MeasurementSystem.imperial.name}')),
      );
      await tester.pumpAndSettle();
      expect(settings.calls, ['setMeasurementSystem(imperial)']);
      expect(runs.calls, hasLength(1));
      expect(_runScreens(tester), 1);
    });

    testWidgets('a choice that cannot be saved starts nothing and says so '
        'under the button', (tester) async {
      final settings = fixtureSettingsWith(null)
        ..writeFailure = StateError('fixture: invented');
      final log = RecordingLog();
      final data = await _home(
        tester,
        data: fixtureHomeRunData(settings: settings),
        log: log,
      );
      await tapScrolled(tester, _start);
      await tester.tap(
        find.byKey(ValueKey('startSystem:${MeasurementSystem.metric.name}')),
      );
      await tester.pumpAndSettle();
      expect(settings.calls, ['setMeasurementSystem(metric)']);
      expect(data.runs_.calls, isEmpty);
      expect(_said(tester), _en.commonWriteFailed);
      expect(log.errors, isNotEmpty);
    });

    testWidgets('with the setting chosen, nothing is asked', (tester) async {
      final settings = fixtureSettingsWith(MeasurementSystem.imperial);
      final data = await _home(
        tester,
        data: fixtureHomeRunData(settings: settings),
      );
      await tapScrolled(tester, _start);
      expect(find.byKey(const Key('startSystemDialog')), findsNothing);
      expect(settings.calls, isEmpty);
      expect(data.runs_.calls, hasLength(1));
    });
  });

  group('every refusal of a start, said under its button', () {
    testWidgets('CHK-21: a checklist in progress (read after the screen '
        'drew the start): nothing starts, the sentence names it and says '
        'that it must be completed, aborted or cancelled, and the control '
        'opens it. $chk21', (tester) async {
      expectQuoted(chk21);
      final data = await _home(tester);
      final runs = data.runs_;
      final running = fixtureRunning(unitId: 1, unitName: 'Fixture unit one');
      // The run started elsewhere, the screen not read again yet.
      runs
        ..running = running
        ..runs[running.runId] = RunUnreadable(running);
      await tapScrolled(tester, _start);
      expect(runs.calls, hasLength(1), reason: 'asked, refused');
      expect(runs.running, running, reason: 'nothing started');
      final said = _said(tester);
      expect(
        said,
        _en.runStartRefusedInProgress(
          'Fixture unit one',
          'Fixture running checklist',
          running.date.format(),
        ),
      );
      // Each name in its place, as the English text says it.
      expect(said, contains('in progress on Fixture unit one: '));
      expect(said, contains(': Fixture running checklist, '));
      for (final word in ['completed', 'aborted', 'cancelled']) {
        expect(said, contains(word));
      }
      expect(_runScreens(tester), 0);
      await tapScrolled(tester, find.byKey(const Key('openRunInProgress')));
      expect(_top(tester).arguments, RunRoute(running.runId));
    });

    for (final (name, positions, phrases) in [
      (
        'one position with no cell',
        [const RunNoCellAtPosition(2)],
        [_en.runStartCellNone(2)],
      ),
      (
        'two positions: one with no cell, one with two cells',
        [
          const RunNoCellAtPosition(1),
          RunCellsAtPosition(3, cellIds: const [31, 32]),
        ],
        [_en.runStartCellNone(1), _en.runStartCellSeveral(3, 2)],
      ),
    ]) {
      testWidgets('D61 (a), the cells, $name: the sentence names EACH '
          'position the refusal gives and what is wrong there, at the date '
          'of the start, and says to enter the cells first; the control '
          'opens the unit, where "Enter the cell" is', (tester) async {
        final data = await _home(tester);
        data.runs_.startOutcome = RefusedCellsAtDate(positions);
        await tapScrolled(tester, _start);
        final said = _said(tester);
        expect(said, _en.runStartRefusedCells('$_today', phrases.join(', ')));
        for (final phrase in phrases) {
          expect(said, contains(phrase));
        }
        expect(_runScreens(tester), 0);
        await tapScrolled(tester, find.byKey(const Key('showCells')));
        expect(find.byType(UnitScreen), findsOneWidget);
        expect(_top(tester).arguments, const UnitRoute(2));
      });
    }

    for (final area in [DataArea.cells, DataArea.units]) {
      testWidgets('a refusal for the cells is forgotten once a cell or a '
          'unit changes (${area.name}): the cell entered, the refusal is gone '
          'and a start succeeds (review of task E, "Should" 2)', (
        tester,
      ) async {
        final data = await _home(tester);
        final runs = data.runs_;
        runs.startOutcome = RefusedCellsAtDate(const [RunNoCellAtPosition(2)]);
        await tapScrolled(tester, _start);
        expect(_said(tester), isNotNull);
        expect(_runScreens(tester), 0);
        // The diver enters the missing cell: the units repository says so.
        runs.startOutcome = null;
        data.units_.emit(DataChange({area}));
        await tester.pumpAndSettle();
        expect(_said(tester), isNull);
        await tapScrolled(tester, _start);
        expect(_said(tester), isNull);
        expect(_runScreens(tester), 1);
      });
    }

    for (final (name, outcome, text) in <(String, StartOutcome, String)>[
      (
        'an archived unit',
        const StartRefusedUnitArchived(),
        _en.runStartRefusedArchived,
      ),
      (
        'a list no longer shipped',
        const StartRefusedListRetired(),
        _en.runStartRefusedRetired,
      ),
      ('a unit or a list gone', const RunGone(), _en.runStartRefusedGone),
    ]) {
      testWidgets('$name: one sentence, and nothing opens', (tester) async {
        final data = await _home(tester);
        data.runs_.startOutcome = outcome;
        await tapScrolled(tester, _start);
        expect(_said(tester), text);
        expect(_runScreens(tester), 0);
        expect(find.byKey(const Key('openRunInProgress')), findsNothing);
        expect(find.byKey(const Key('showCells')), findsNothing);
      });
    }

    testWidgets('a start that fails says that it could not be saved, logged '
        'once; a run started, closed or cancelled forgets what was said', (
      tester,
    ) async {
      final log = RecordingLog();
      final data = await _home(tester, log: log);
      data.runs_.failures[FakeRunWrite.start] = StateError('fixture');
      await tapScrolled(tester, _start);
      expect(_said(tester), _en.commonWriteFailed);
      expect(log.errors, hasLength(1));
      data.runs_.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(_said(tester), isNull);
    });
  });

  group('the checklist in progress', () {
    testWidgets('CHK-09 and CHK-27 (the part of the entry points: it is '
        'opened with no row asked, so the run screen brings back the row '
        'left): at the top, one line names it (title, unit, date) and '
        '"Continue the checklist" opens THAT run; no start is offered. '
        '$chk09 $chk27', (tester) async {
      expectQuoted(chk09);
      expectQuoted(chk27);
      final running = fixtureRunning();
      final data = await _home(
        tester,
        data: fixtureHomeRunData(
          runs: fixtureHomeRuns(running: running)..nextId = 900,
        ),
      );
      // Opened at the start of the process; back to home.
      expect(_runScreens(tester), 1);
      await _back(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('runInProgressLine'))).data,
        _en.runStartInProgress(
          'Fixture running checklist',
          'Fixture unit two',
          running.date.format(),
        ),
      );
      expect(
        find.text(
          'Checklist in progress: Fixture running checklist, Fixture unit '
          'two, ${running.date.format()}',
        ),
        findsOneWidget,
        reason: 'each name in its place, as the English text says it',
      );
      expect(find.byKey(const Key('homeStarts')), findsNothing);
      expect(find.textContaining(_en.runStartList('')), findsNothing);
      // At the top: above the first header.
      expect(
        tester.getRect(find.byKey(const Key('runInProgress'))).bottom,
        lessThanOrEqualTo(tester.getRect(find.text(_en.homeUnitsHeader)).top),
      );
      await tapScrolled(tester, find.byKey(const Key('continueRun')));
      expect(_top(tester).name, RunRoutes.run);
      expect(_top(tester).arguments, RunRoute(running.runId));
      expect(data.runs_.calls, isEmpty, reason: 'nothing written');
    });

    testWidgets('opened ONCE at the first read after the start of the '
        'process: not again when the home screen reads again, and again at '
        'the next start of the process', (tester) async {
      final running = fixtureRunning();
      final runs = fixtureHomeRuns(running: running);
      final data = fixtureHomeRunData(runs: runs);
      await _home(tester, data: data);
      expect(_runScreens(tester), 1);
      expect(_top(tester).arguments, RunRoute(running.runId));
      await _back(tester);
      runs.emit(DataChange(const {DataArea.runs}));
      data.units_.emit(DataChange(const {DataArea.units}));
      await tester.pumpAndSettle();
      expect(_runScreens(tester), 0);
      // A new start of the process.
      await _home(tester, data: fixtureHomeRunData(runs: runs));
      expect(_runScreens(tester), 1);
    });

    testWidgets('never under the disclaimer: opened once it is accepted', (
      tester,
    ) async {
      final running = fixtureRunning();
      await _home(
        tester,
        data: fixtureHomeRunData(runs: fixtureHomeRuns(running: running)),
        store: InMemorySettingsStore(),
      );
      expect(_runScreens(tester), 0);
      await tapAccept(tester);
      expect(_runScreens(tester), 1);
      expect(_top(tester).arguments, RunRoute(running.runId));
    });

    testWidgets('with no run in progress, nothing opens at start', (
      tester,
    ) async {
      await _home(tester);
      expect(_runScreens(tester), 0);
      expect(find.byKey(const Key('runInProgress')), findsNothing);
    });
  });

  group('what wakes the home screen', () {
    testWidgets('a field saved in a run (DataArea.runContent, at each '
        'keystroke) reads nothing; a run started, closed or cancelled '
        '(DataArea.runs) reads again and shows it (the plan, risk 5)', (
      tester,
    ) async {
      final data = await _home(tester);
      final runs = data.runs_;
      final readsBefore = (runs.reads, data.units_.reads);
      for (var i = 0; i < 5; i++) {
        // What the layer announces at each save of a field: on the one
        // signal, which both repositories give.
        runs.emit(DataChange(const {DataArea.runContent}));
        data.units_.emit(DataChange(const {DataArea.runContent}));
        await tester.pumpAndSettle();
      }
      expect((runs.reads, data.units_.reads), readsBefore);
      final running = fixtureRunning();
      runs
        ..running = running
        ..runs[running.runId] = RunUnreadable(running);
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(runs.reads, greaterThan(readsBefore.$1));
      expect(find.byKey(const Key('runInProgress')), findsOneWidget);
      expect(find.byKey(const Key('homeStarts')), findsNothing);
      // Read after the first ready read: not opened by itself.
      expect(_runScreens(tester), 0);
    });
  });

  group('the choice of Metric or Imperial, on the choice alone (the '
      'barrier under it dims the screen on purpose: what '
      'test/ui/screens_test.dart does for a screen)', () {
    Future<void> openChoice(WidgetTester tester, {Locale? locale}) async {
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: fixtureHomeRunData(settings: fixtureSettingsWith(null)),
        clock: _now,
        locale: locale,
      );
      await tapScrolled(tester, _start);
      expect(find.byKey(const Key('startSystemDialog')), findsOneWidget);
    }

    final dialog = find.byKey(const Key('startSystemDialog'));
    for (final (name, brightness, highContrast, theme) in [
      ('light', Brightness.light, false, AppThemes.light),
      ('dark', Brightness.dark, false, AppThemes.dark),
      (
        'light high contrast',
        Brightness.light,
        true,
        AppThemes.lightHighContrast,
      ),
      ('dark high contrast', Brightness.dark, true, AppThemes.darkHighContrast),
    ]) {
      testWidgets('$name theme: the guidelines are met, every text of the '
          'choice has a contrast of 7:1 (a screen of a run, at the water: '
          'uiux R2.2), and each choice is a target of a run screen', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(highContrast: highContrast);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final semantics = tester.ensureSemantics();
        await openChoice(tester);
        expect(Theme.of(tester.element(dialog)).colorScheme, theme.colorScheme);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            CustomMinimumContrastGuideline(
              finder: find.descendant(of: dialog, matching: find.byType(Text)),
              minimumRatio: 7,
            ),
          ),
        );
        for (final system in MeasurementSystem.values) {
          expect(
            tester
                .getRect(find.byKey(ValueKey('startSystem:${system.name}')))
                .height,
            greaterThanOrEqualTo(_runTarget()),
          );
        }
        semantics.dispose();
      });
    }

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('${locale.languageCode}: at 200% text size on a small '
          'phone, nothing overflows and no text of the choice is cut, from '
          'its top to its end', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await openChoice(tester, locale: locale);
        final scrollable = find
            .descendant(of: dialog, matching: find.byType(Scrollable))
            .first;
        for (var step = 0; step < 40; step++) {
          expect(tester.takeException(), isNull);
          for (final element
              in find
                  .descendant(of: dialog, matching: find.byType(RichText))
                  .evaluate()) {
            final paragraph = element.renderObject! as RenderParagraph;
            final text = paragraph.text.toPlainText();
            expect(paragraph.didExceedMaxLines, isFalse, reason: text);
            expect(
              paragraph.size.height,
              greaterThanOrEqualTo(
                paragraph.getMinIntrinsicHeight(paragraph.size.width) - 0.5,
              ),
              reason: '"$text" is cut in height',
            );
          }
          final position = tester.state<ScrollableState>(scrollable).position;
          if (position.pixels >= position.maxScrollExtent) break;
          position.jumpTo(
            (position.pixels + 200).clamp(0, position.maxScrollExtent),
          );
          await tester.pumpAndSettle();
        }
      });
    }
  });

  group('what a screen reader reads', () {
    testWidgets('the card of the default unit, then each start in the order '
        'drawn, each saying on which unit it starts', (tester) async {
      final semantics = tester.ensureSemantics();
      await _home(
        tester,
        data: fixtureHomeRunData(
          runs: fixtureHomeRuns(
            lists: [
              fixtureStartable(),
              fixtureStartable(
                definitionId: fixtureSecondListId,
                title: 'Fixture second checklist',
              ),
            ],
          ),
        ),
      );
      final labels = _spoken(tester);
      final card = labels.indexWhere((l) => l.startsWith('Fixture unit two'));
      final first = labels.indexOf(
        _en.runStartListOn('Fixture checklist', 'Fixture unit two'),
      );
      final second = labels.indexOf(
        _en.runStartListOn('Fixture second checklist', 'Fixture unit two'),
      );
      final otherCard = labels.indexWhere(
        (l) => l.startsWith('Fixture unit one'),
      );
      expect(card, greaterThanOrEqualTo(0));
      expect([
        card,
        first,
        second,
        otherCard,
      ], orderedEquals([card, card + 1, card + 2, card + 3]));
      semantics.dispose();
    });

    testWidgets('the checklist in progress: its line, then "Continue the '
        'checklist", before the units', (tester) async {
      final semantics = tester.ensureSemantics();
      final running = fixtureRunning();
      await _home(
        tester,
        data: fixtureHomeRunData(runs: fixtureHomeRuns(running: running)),
      );
      await _back(tester);
      final labels = _spoken(tester);
      final line = labels.indexOf(
        _en.runStartInProgress(
          'Fixture running checklist',
          'Fixture unit two',
          running.date.format(),
        ),
      );
      // First in the list, under the title of the bar.
      expect(line, 1);
      expect(labels[0], _en.homeTitle);
      expect(labels[line + 1], _en.runStartContinue);
      expect(labels[line + 2], _en.homeUnitsHeader);
      semantics.dispose();
    });

    testWidgets('the refusal is read under the button that caused it, then '
        'its control', (tester) async {
      final semantics = tester.ensureSemantics();
      final data = await _home(tester);
      data.runs_.startOutcome = RefusedCellsAtDate(const [
        RunNoCellAtPosition(2),
      ]);
      await tapScrolled(tester, _start);
      final labels = _spoken(tester);
      final button = labels.indexOf(
        _en.runStartListOn('Fixture checklist', 'Fixture unit two'),
      );
      expect(labels[button + 1], _said(tester));
      expect(labels[button + 2], _en.runStartOpenUnit);
      semantics.dispose();
    });
  });
}

/// The height of a target of the screens of a run (64 dp).
double _runTarget() =>
    AppThemes.light.extension<FieldSizes>()!.runScreenTouchTarget;
