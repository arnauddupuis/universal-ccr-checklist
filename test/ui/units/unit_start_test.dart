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

// The entry points of a checklist on the screen of a unit (task E of the
// trip build), on INVENTED data held in memory (test/support/: the fake of
// the runs, the invented units of units_fixtures.dart): the section
// "Checklists" with a row "Start" per list, "Continue" for the run of this
// unit, the sentence for the run of another unit, every refusal said in
// place with what to do, the row "Past checklists", and what wakes the
// section. The same on the shipped files and a real database:
// test/completion/one_at_a_time_test.dart. The themes and the largest text:
// test/ui/screens_test.dart (test/ui/screen_cases/units_cases.dart).
//
// TEST FIXTURES, INVENTED: the units, the lists, the runs, the dates, the
// numbers of the units, the lists and the runs, the moment of the clock.
import 'dart:async';

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show UnitDetail;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/navigation/run_openings.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../rules/support/trial.dart' show expectQuoted;
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CHK-04. REQUIREMENTS.md, line 167.
const String chk04 =
    'L167: "start a checklist process (process can be started for any units '
    'defined, but uses the `default` one by default)"';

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
/// day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

/// TEST FIXTURE: the unit of these tests.
const int _unitId = 3;

/// The units of the fake: the unit [_unitId] (a draft, so that its notice
/// shows), or [detail].
RecordingUnits _units({UnitDetail? detail}) => RecordingUnits()
  ..units = {
    _unitId:
        detail ??
        fixtureUnitDetail(
          fixtureUnitWith(
            id: _unitId,
            name: 'Fixture unit three',
            showsDraftNotice: true,
          ),
        ),
  };

/// The runs of the fake: [lists] can be started on the unit [_unitId].
FakeRunsRepository _runs({List<StartableList>? lists}) =>
    FakeRunsRepository()
      ..startable = {
        _unitId: lists ?? [fixtureStartable()],
      };

/// Starts the application, then opens the screen of the unit [_unitId]; a
/// run set in progress by [before] is set after the start of the process,
/// so that the home screen does not open it at start.
Future<(RecordingUnits, FakeRunsRepository)> _open(
  WidgetTester tester, {
  RecordingUnits? units,
  FakeRunsRepository? runs,
  FakeDiverSettingsRepository? settings,
  void Function(FakeRunsRepository runs)? before,
  RecordingLog? log,
}) async {
  final u = units ?? _units();
  final r = runs ?? _runs();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: FixedApplicationData(
      catalogue: FixedCatalogue(fixtureUnitModels()),
      units: u,
      runs: r,
      diverSettings: settings ?? fixtureSettingsWith(MeasurementSystem.metric),
    ),
    clock: _now,
    log: log,
  );
  before?.call(r);
  unawaited(
    AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), _unitId),
  );
  await tester.pumpAndSettle();
  expect(find.byType(UnitScreen), findsOneWidget);
  return (u, r);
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

/// What a screen reader reads on the screen of the unit, in its order,
/// each node with what it merged.
List<String> _spoken(WidgetTester tester) => [
  for (final SemanticsNode n in readNodes(
    tester,
    find.byKey(const Key('unitChecklists')),
  ))
    if (n.getSemanticsData().label.isNotEmpty) n.getSemanticsData().label,
];

/// A run of the unit [_unitId] in progress.
RunHead _runningHere() =>
    fixtureRunning(unitId: _unitId, unitName: 'Fixture unit three');

/// A run of another unit in progress.
RunHead _runningElsewhere() =>
    fixtureRunning(runId: 78, unitId: 9, unitName: 'Fixture unit nine');

void _setRunning(FakeRunsRepository runs, RunHead head) => runs
  ..running = head
  ..runs[head.runId] = RunUnreadable(head);

void main() {
  group('CHK-04: the starts of the unit', () {
    testWidgets('CHK-04 (the part "can be started for any units defined"): '
        'under the heading "Checklists", near the draft notice and above the '
        'cells, one row "Start" per list that the repository gives for THIS '
        'unit, of the whole width and the height of a target of a run; one '
        'touch starts the list on this unit, dated the day of the '
        'application, and opens the run at once. $chk04', (tester) async {
      expectQuoted(chk04);
      final lists = [
        fixtureStartable(),
        fixtureStartable(
          definitionId: fixtureSecondListId,
          title: 'Fixture second checklist',
        ),
      ];
      final (_, runs) = await _open(tester, runs: _runs(lists: lists));
      final section = find.byKey(const Key('unitChecklists'));
      expect(
        find.descendant(of: section, matching: find.text(_en.runStartHeader)),
        findsOneWidget,
      );
      final draft = tester.getRect(find.byKey(const Key('unitDraftNotice')));
      final cells = tester.getRect(find.text(_en.unitCellsHeader));
      final first = tester.getRect(_start);
      expect(first.top, greaterThan(draft.bottom));
      expect(tester.getRect(section).bottom, lessThanOrEqualTo(cells.top));
      expect(
        tester.getRect(_startOf(fixtureSecondListId)).top,
        greaterThan(first.top),
      );
      final sizes = AppThemes.light.extension<FieldSizes>()!;
      final button = tester.getRect(
        find.descendant(of: _start, matching: find.byType(FilledButton)),
      );
      expect(button.height, greaterThanOrEqualTo(sizes.runScreenTouchTarget));
      expect(button.width, tester.getRect(find.byType(ListView)).width - 32);

      final before = DateTime.now();
      await tapScrolled(tester, _startOf(fixtureSecondListId));
      final after = DateTime.now();
      expect(
        runs.calls.single,
        anyOf([
          for (final t in [before, after])
            'start($_unitId, $fixtureSecondListId, $_today, '
                '${ClockTime.fromDateTime(t)})',
        ]),
      );
      expect(_runScreens(tester), 1);
      expect(_top(tester).arguments, RunRoute(runs.running!.runId));
    });

    testWidgets('an archived unit, or a model no longer shipped: the '
        'repository gives no list, and the section offers no start', (
      tester,
    ) async {
      final unit = fixtureUnitWith(
        id: _unitId,
        archivedOn: CalendarDate(2026, 11, 30),
      );
      final (_, runs) = await _open(
        tester,
        units: _units(detail: fixtureUnitDetail(unit)),
        runs: _runs(lists: const []),
      );
      expect(find.byKey(const Key('noStart')), findsOneWidget);
      expect(find.text(_en.runStartNone), findsOneWidget);
      expect(find.byKey(const Key('unitStarts')), findsNothing);
      expect(runs.calls, isEmpty);
    });

    testWidgets('a double touch starts once; while it runs, the row says so '
        'and no row starts anything', (tester) async {
      final (_, runs) = await _open(
        tester,
        runs: _runs(
          lists: [
            fixtureStartable(),
            fixtureStartable(
              definitionId: fixtureSecondListId,
              title: 'Fixture second checklist',
            ),
          ],
        ),
      );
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
      hold.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(runs.calls, hasLength(1));
      expect(_runScreens(tester), 1);
    });

    testWidgets('while a write of the screen runs (an archive), no row '
        'starts or opens anything', (tester) async {
      final units = _units()..holdWrites = Completer<void>();
      final (_, runs) = await _open(tester, units: units);
      await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
      await scrollTo(tester, _start);
      await tester.tap(_start, warnIfMissed: false);
      await tester.tap(
        find.byKey(const Key('pastChecklists')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(runs.calls, isEmpty);
      expect(_top(tester).name, isNot(EntryRoutes.unitHistory));
      units.holdWrites!.complete();
      await tester.pumpAndSettle();
    });
  });

  group('the checklist in progress', () {
    testWidgets('CHK-09 and CHK-27 (the part of the entry points: opened with '
        'no row asked, so that the run screen brings back the row left): on '
        'its own unit, one line names it, "Continue the checklist" opens '
        'THAT run, and no row "Start" is offered. $chk09 $chk27', (
      tester,
    ) async {
      expectQuoted(chk09);
      expectQuoted(chk27);
      final head = _runningHere();
      final (_, runs) = await _open(
        tester,
        before: (runs) => _setRunning(runs, head),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('runInProgressHere'))).data,
        _en.runStartInProgressHere(
          'Fixture running checklist',
          head.date.format(),
        ),
      );
      expect(find.byKey(const Key('unitStarts')), findsNothing);
      await tapScrolled(tester, find.byKey(const Key('continueRun')));
      expect(_top(tester).name, RunRoutes.run);
      expect(_top(tester).arguments, RunRoute(head.runId));
      expect(runs.calls, isEmpty);
    });

    testWidgets('CHK-21: on another unit, one sentence names the run and its '
        'unit and says that it must be completed, aborted or cancelled '
        'before another starts; its control opens it; no start is offered. '
        '$chk21', (tester) async {
      expectQuoted(chk21);
      final head = _runningElsewhere();
      final (_, runs) = await _open(
        tester,
        before: (runs) => _setRunning(runs, head),
      );
      final sentence = tester
          .widget<Text>(find.byKey(const Key('runInProgressElsewhere')))
          .data!;
      expect(
        sentence,
        _en.runStartInProgressElsewhere(
          'Fixture unit nine',
          'Fixture running checklist',
          head.date.format(),
        ),
      );
      // Each name in its place, as the English text says it.
      expect(sentence, contains('in progress on Fixture unit nine: '));
      expect(sentence, contains(': Fixture running checklist, '));
      for (final word in ['completed', 'aborted', 'cancelled']) {
        expect(sentence, contains(word));
      }
      expect(find.byKey(const Key('unitStarts')), findsNothing);
      await tapScrolled(tester, find.byKey(const Key('openRunInProgress')));
      expect(_top(tester).arguments, RunRoute(head.runId));
      expect(runs.calls, isEmpty);
    });
  });

  group('every refusal of a start, said under its row', () {
    for (final (name, positions, phrases) in [
      (
        'one position with no cell',
        [const RunNoCellAtPosition(2)],
        [_en.runStartCellNone(2)],
      ),
      (
        'two positions with no cell',
        [const RunNoCellAtPosition(1), const RunNoCellAtPosition(3)],
        [_en.runStartCellNone(1), _en.runStartCellNone(3)],
      ),
    ]) {
      testWidgets('D61 (a), the cells, $name: the sentence names EACH '
          'position and what is wrong there, at the date of the start; '
          '"Show the cells" brings the cells of the unit into view', (
        tester,
      ) async {
        // A long screen on a small phone: the cells are out of view.
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (_, runs) = await _open(tester);
        runs.startOutcome = RefusedCellsAtDate(positions);
        await tapScrolled(tester, _start);
        final said = _said(tester);
        expect(said, _en.runStartRefusedCells('$_today', phrases.join(', ')));
        for (final phrase in phrases) {
          expect(said, contains(phrase));
        }
        expect(_runScreens(tester), 0);
        final list = tester.getRect(find.byType(ListView));
        await tapScrolled(tester, find.byKey(const Key('showCells')));
        // The heading of the cells at the top of the list, then the
        // positions under it.
        final cells = find.text(_en.unitCellsHeader);
        expect(cells, findsOneWidget);
        expect(tester.getRect(cells).top, lessThan(list.center.dy));
        expect(find.byKey(const ValueKey('position:1')), findsOneWidget);
        expect(find.byType(UnitScreen), findsOneWidget);
      });
    }

    for (final area in [DataArea.cells, DataArea.units]) {
      testWidgets('a refusal for the cells is forgotten once a cell or the '
          'unit changes (${area.name}): the cell entered, the refusal is gone '
          'and a start succeeds (review of task E, "Should" 2)', (
        tester,
      ) async {
        final (units, runs) = await _open(tester);
        runs.startOutcome = RefusedCellsAtDate(const [RunNoCellAtPosition(2)]);
        await tapScrolled(tester, _start);
        expect(_said(tester), isNotNull);
        runs.startOutcome = null;
        units.emit(DataChange({area}));
        await tester.pumpAndSettle();
        expect(_said(tester), isNull);
        await tapScrolled(tester, _start);
        expect(_said(tester), isNull);
        expect(_runScreens(tester), 1);
      });
    }

    testWidgets('on a small phone, "Enter the cell" of the position refused '
        'is out of view before "Show the cells", and in view after it '
        '(review of task E, "Should" 3, F12b)', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // TEST FIXTURE, INVENTED: lists enough for the cells to start below
      // the view, as on the real screen of a unit.
      final (_, runs) = await _open(
        tester,
        runs: _runs(
          lists: [
            fixtureStartable(),
            for (var i = 1; i <= 6; i++)
              fixtureStartable(
                definitionId: 900 + i,
                title: 'Fixture checklist $i',
              ),
          ],
        ),
      );
      runs.startOutcome = RefusedCellsAtDate(const [RunNoCellAtPosition(2)]);
      await tapScrolled(tester, _start);
      final enter = find.byKey(const ValueKey('enterCell:2'));
      final list = find.byType(ListView);
      // Whole in the view of the list: built, and inside its rectangle.
      bool inView() {
        if (enter.evaluate().isEmpty) return false;
        final at = tester.getRect(enter);
        final view = tester.getRect(list);
        return at.top >= view.top && at.bottom <= view.bottom;
      }

      final show = find.byKey(const Key('showCells'));
      await tester.ensureVisible(show);
      await tester.pumpAndSettle();
      expect(inView(), isFalse, reason: 'out of view before the touch');
      await tester.tap(show);
      await tester.pumpAndSettle();
      expect(inView(), isTrue, reason: 'in view after the touch');
    });

    testWidgets('a checklist in progress, read after the section drew its '
        'rows: the sentence names it with the three ways to end it, and its '
        'control opens it', (tester) async {
      final (_, runs) = await _open(tester);
      final head = _runningElsewhere();
      _setRunning(runs, head);
      await tapScrolled(tester, _start);
      expect(runs.running, head, reason: 'nothing started');
      expect(
        _said(tester),
        _en.runStartRefusedInProgress(
          'Fixture unit nine',
          'Fixture running checklist',
          head.date.format(),
        ),
      );
      await tapScrolled(tester, find.byKey(const Key('openRunInProgress')));
      expect(_top(tester).arguments, RunRoute(head.runId));
    });

    testWidgets('an archived unit (refused after the rows were drawn): one '
        'sentence', (tester) async {
      final (_, runs) = await _open(tester);
      runs.startOutcome = const StartRefusedUnitArchived();
      await tapScrolled(tester, _start);
      expect(_said(tester), _en.runStartRefusedArchived);
      expect(_runScreens(tester), 0);
    });
  });

  group('the past checklists', () {
    testWidgets('the row "Past checklists" opens the history of THIS unit: '
        'the route of task H, "/unit/history", with the route of the unit '
        '(run against the screen of H at the merge)', (tester) async {
      await _open(tester);
      await tapScrolled(tester, find.byKey(const Key('pastChecklists')));
      expect(_top(tester).name, '/unit/history');
      expect(_top(tester).arguments, const UnitRoute(_unitId));
    });
  });

  group('what wakes the section', () {
    testWidgets('a field saved in a run (DataArea.runContent, at each '
        'keystroke) reads nothing; a run started, closed or cancelled '
        'reads again and shows it (the plan, risk 5)', (tester) async {
      final (units, runs) = await _open(tester);
      final before = (runs.reads, units.unitReads);
      for (var i = 0; i < 5; i++) {
        runs.emit(DataChange(const {DataArea.runContent}));
        units.emit(DataChange(const {DataArea.runContent}));
        await tester.pumpAndSettle();
      }
      expect((runs.reads, units.unitReads), before);
      _setRunning(runs, _runningHere());
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(runs.reads, greaterThan(before.$1));
      expect(find.byKey(const Key('continueRun')), findsOneWidget);
      expect(find.byKey(const Key('unitStarts')), findsNothing);
    });

    testWidgets('a change of the unit (archived, DataArea.units) or of the '
        'shipped catalogue reads again: once the repository gives no list, '
        'no start is offered any more', (tester) async {
      final (units, runs) = await _open(tester);
      expect(_start, findsOneWidget);
      for (final area in [DataArea.units, DataArea.catalogue]) {
        runs.startable = {
          _unitId: [fixtureStartable()],
        };
        runs.emit(DataChange(const {DataArea.runs}));
        await tester.pumpAndSettle();
        expect(_start, findsOneWidget);
        runs.startable = {};
        // What the layer announces on the one signal, which the units
        // repository gives.
        units.emit(DataChange({area}));
        await tester.pumpAndSettle();
        expect(_start, findsNothing, reason: area.name);
        expect(find.byKey(const Key('noStart')), findsOneWidget);
      }
    });

    testWidgets('the runs that cannot be read: the section says so and '
        'offers to try again, the rest of the screen stays', (tester) async {
      final runs = _runs()..readFailure = StateError('fixture: invented');
      await _open(tester, runs: runs);
      expect(find.text(_en.runStartReadFailed), findsOneWidget);
      expect(find.byKey(const Key('unitName')), findsOneWidget);
      runs.readFailure = null;
      await tapScrolled(tester, find.byKey(const Key('unitRunsRetry')));
      expect(_start, findsOneWidget);
    });
  });

  group('what a screen reader reads', () {
    testWidgets('the heading, each start saying on which unit it starts, '
        'the refusal under its row then its control, then "Past '
        'checklists"', (tester) async {
      final semantics = tester.ensureSemantics();
      final (_, runs) = await _open(tester);
      runs.startOutcome = RefusedCellsAtDate(const [RunNoCellAtPosition(2)]);
      await tapScrolled(tester, _start);
      expect(_spoken(tester), [
        _en.runStartHeader,
        _en.runStartListOn('Fixture checklist', 'Fixture unit three'),
        _said(tester),
        _en.runStartShowCells,
        _en.runStartPastChecklists,
      ]);
      semantics.dispose();
    });

    testWidgets('the checklist in progress here: its line, then "Continue '
        'the checklist", then "Past checklists"', (tester) async {
      final semantics = tester.ensureSemantics();
      final head = _runningHere();
      await _open(tester, before: (runs) => _setRunning(runs, head));
      expect(_spoken(tester), [
        _en.runStartHeader,
        _en.runStartInProgressHere(
          'Fixture running checklist',
          head.date.format(),
        ),
        _en.runStartContinue,
        _en.runStartPastChecklists,
      ]);
      semantics.dispose();
    });
  });
}
