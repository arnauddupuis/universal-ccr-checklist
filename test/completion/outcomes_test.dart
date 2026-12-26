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

// THE GATE TEST OF M7 for the closing of a run (task C of the trip build;
// docs/step-7/reviews/m5/map-m7.md, W4): the three outcomes of a checklist,
// completed, aborted and cancelled, driven through the screens of the
// application (the run screen opened by RunRoutes.openRun, its big button,
// the final confirmation, the menu of the bar and its dialogs) on the REAL
// runs repository over a database file seeded from the SHIPPED files of
// assets/checklists/ (the fixture of the tests of the runs repository,
// test/data/repositories/runs_repository_support.dart). A Sidewinder run is
// built answer by answer through the repository; what each outcome left is
// read back through the repository and the layer.
//
// No limit, level, duration or text of a sheet is typed here: whether a
// view has a critical warning, what stops a completion and what a closing
// records are read from the repository; the texts are the keys of the
// application, whose English the tests of task C hold against the shipped
// application texts (test/ui/run_closing/closing_texts_test.dart).
//
// TEST FIXTURES, INVENTED (named so where they are written): the readings
// and texts typed, the reasons, the starts of a timer; and what
// runs_repository_support.dart names as invented (the unit, its cells, the
// day of the run). One part runs on the INVENTED views of
// test/ui/run/run_fixtures.dart, because no shipped file has a limit
// decided in part (test/data/repositories/runs_repository_at_least_test.dart
// says so): an "at least" below critical.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show MeasurementSystem;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_view_model.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart'
    show RunDateTime, RunRow;
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart'
    show judgementBox;
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/cancel_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../data/repositories/runs_repository_support.dart';
import '../support/app_fixtures.dart';
import '../support/home_fixtures.dart' show fixtureSettingsWith;
import '../ui/run/real_sidewinder_reads.dart' show changedAt;
import '../ui/run_closing/closing_fixtures.dart'
    show
        FakeTimerAlerts,
        completableView,
        en,
        fakeRunsWith,
        fixtureWarning,
        startOnRun,
        touchBigButton;

// ------------------------------------------- the sentences of REQUIREMENTS.md

/// CHK-10, REQUIREMENTS.md line 171.
const String chk10 =
    'When the diver is done, before marking the checklist as complete, we '
    'need to have a big button that forces the question "Are you certain '
    'that you correctly checked everything (need I remind you that your life '
    'depends on it)?". A first touch on it opens the final confirmation; a '
    'second touch marks the checklist as completed.';

/// CHK-11, REQUIREMENTS.md line 172.
const String chk11 =
    'When the checklist is validated, we show these 2 lines, for every CCR: '
    '"Always perform a bubble check." and "Always know your PO2!".';

/// CHK-47, REQUIREMENTS.md line 172. When a checklist is "a past
/// checklist typed by hand": follow-up FU8 of
/// docs/step-7/questions-for-arnaud.md (line 83), "a) as soon as you change
/// its date to an earlier day"; his words, line 85: "a"; decision D131 (c)
/// of docs/step-7/decisions.md: while its date is an earlier day than the
/// day it was started (the day of the start read from the run, so that the
/// tests hold in every time zone of the machine).
const String chk47 =
    'They are not shown when a scanned sheet or a past checklist typed by '
    'hand is validated: it is a past sheet.';

/// CHK-12, REQUIREMENTS.md line 173.
const String chk12 =
    'A checklist can also end with an "Aborted / Do not dive" outcome.';

/// CHK-33, line 173.
const String chk33 = 'The diver can abort at any moment.';

/// CHK-34, line 173.
const String chk34 =
    'A second confirmation is a must have, to avoid aborting by mistake';

/// CHK-35, line 173.
const String chk35 = 'a reason can be given (optional).';

/// CHK-39, line 173.
const String chk39 = 'The two lines above are not shown after an abort.';

/// CHK-13, line 174.
const String chk13 =
    'When a checklist has a critical warning, the final confirmation says so '
    'and offers "Aborted / Do not dive" first. The application still never '
    'blocks: the diver can complete the checklist.';

/// FIELD-07, line 89.
const String field07 =
    'When a checklist has a critical warning, the final confirmation says so '
    'and offers "Aborted / Do not dive" first';

/// CHK-22, line 168.
const String chk22 =
    'It can simply be cancelled, for example when it was started by mistake';

/// CHK-23, line 168.
const String chk23 =
    'a cancelled checklist is not recorded, and so it is not in the '
    'statistics.';

/// CHK-24, line 168.
const String chk24 = 'Cancelling asks for a confirmation';

/// CHK-25, line 168.
const String chk25 =
    'is possible at any moment before the checklist is completed.';

/// FIELD-30, line 84.
const String field30 =
    'a checklist cannot be completed while a mandatory value is missing.';

/// FIELD-59, line 84 (the part these screens prove: an optional step left
/// unticked with its mandatory value empty does not stop the completion).
const String field59 =
    'A mandatory value of an optional step is needed only when the step is '
    'ticked.';

/// FIELD-36, line 86.
const String field36 =
    'An optional step left unanswered when the checklist is completed is '
    'recorded as skipped.';

/// FIELD-46, line 93.
const String field46 =
    'A pre-breathe left unticked appears in the record as skipped';

/// FIELD-45, line 92.
const String field45 = 'The time a test was really held is recorded.';

/// Arnaud's answer to Q24 of docs/content/app-texts.md, which fixes the two
/// touches: the first opens the final confirmation, the second completes.
const String answerQ24 = '- Arnaud: "Yes." (chat, 2026-12-05)';

// ------------------------------------------------------------ the harness

/// The data of the application with the REAL runs repository [real].
final class _RealData extends FixedApplicationData {
  _RealData(this.real);

  final RunsRepository real;

  @override
  Future<RunsRepository> runs() async => real;
}

/// The diver's data of a start from the home screen: the REAL runs
/// repository [real], the Metric setting chosen (so that nothing is asked
/// before the start).
final class _RealDiver extends FixedApplicationData {
  _RealDiver(this.real)
    : super(diverSettings: fixtureSettingsWith(MeasurementSystem.metric));

  final RunsRepository real;

  @override
  Future<RunsRepository> runs() async => real;
}

/// The real repository of [fx], counting its completions.
///
/// The screens are opened by the routes of the application, which give the
/// run screen the clock of the phone (`RunRoutes.runScreenOf`, `systemNow`),
/// not the clock of [startApp]; the database of [RunsFixture] dates its
/// changes on its own INVENTED clock. So each run it gives the screens is
/// last changed at the instant of the clock of the phone ([changedAt]): no
/// time has passed since, and no box of the offer to redo the positive check
/// shows, whatever the date of the machine
/// (docs/step-7/reviews/m5/wave-1b-correction-review-b.md, "Should be
/// corrected" 3). Every other field of the view is the repository's, and
/// the checks of this file read the run through [RunsFixture.runs], not
/// through this repository.
final class _Counting extends DatabaseRunsRepository {
  _Counting(RunsFixture fx) : super(database: fx.store, content: fx.content);

  int completions = 0;

  /// While it is set, an abort throws it before it reaches the database
  /// (TEST FIXTURE: a write that fails).
  Object? abortFailure;

  /// Every save of a timer WITH a time held that reached the repository:
  /// its step and its time held.
  final List<(String, Duration)> heldSaves = [];

  /// While it is set, a save of a timer START (no time held) waits for it
  /// before it reaches the database: a start still in the queue of writes
  /// of the run screen (the review of the corrections of the texts wave,
  /// M1, probe A).
  Completer<void>? holdStarts;

  /// How many saves of a timer start reached the repository.
  int startsAsked = 0;

  /// The calls of the alerts of the phone (set by the test), and what they
  /// were when each abort was asked.
  List<String>? alertCalls;
  final List<List<String>> alertsAtAbort = [];

  @override
  Future<AbortOutcome> abort(int runId, {String? reason}) {
    alertsAtAbort.add(List.of(alertCalls ?? const <String>[]));
    final failure = abortFailure;
    if (failure != null) return Future.error(failure);
    return super.abort(runId, reason: reason);
  }

  @override
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) async {
    if (held != null) heldSaves.add((stepKey, held));
    if (held == null) startsAsked++;
    final hold = holdStarts;
    if (held == null && hold != null) await hold.future;
    return super.saveTimer(runId, stepKey, startedAt: startedAt, held: held);
  }

  @override
  Future<RunRead> run(int runId) async {
    final read = await super.run(runId);
    return read is RunOpened ? RunOpened(changedAt(read, systemNow())) : read;
  }

  @override
  Future<CompleteOutcome> complete(int runId) {
    completions++;
    return super.complete(runId);
  }
}

/// Lets the database answer: real time passes between the frames until
/// [until] holds (or for a number of frames).
Future<void> _settle(WidgetTester tester, {bool Function()? until}) async {
  for (var i = 0; i < 300; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (until == null ? i >= 15 : until()) return;
  }
}

/// Touches [finder], brought into view first, and lets the database answer
/// until [until] holds.
Future<void> _touch(
  WidgetTester tester,
  Finder finder, {
  bool Function()? until,
}) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester, until: until);
}

/// Opens the menu of the bar of the run screen, and waits until its item
/// [item] is shown (the menu reads the run first, through the database).
Future<void> _openMenu(WidgetTester tester, Key item) async {
  await tester.tap(find.byKey(const Key('closingMenu')));
  await tester.pump();
  await _settle(tester, until: () => find.byKey(item).evaluate().isNotEmpty);
  expect(find.byKey(item), findsOneWidget);
  // The menu opens with an animation: its items take a touch once it ends.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

bool _shown(Type type) => find.byType(type).evaluate().isNotEmpty;

/// The list of the run screen.
Finder get _list => find
    .descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byType(Scrollable),
    )
    .first;

/// Touches "Start" of the timer of the row [key] on the run screen (or the
/// button [button], "Run again" for a timer stopped) while [runs] holds the
/// save of a timer start: once the save has reached the repository, it is
/// still in the queue of writes of the screen. Returns the hold, which the
/// test releases.
Future<Completer<void>> _startInQueue(
  WidgetTester tester,
  _Counting runs,
  String key, {
  Key button = const Key('timerStart'),
}) async {
  final hold = runs.holdStarts = Completer<void>();
  final asked = runs.startsAsked;
  final start = find.descendant(
    of: find.byWidgetPredicate((w) => w is RunRow && w.row.key == key),
    matching: find.byKey(button),
  );
  await tester.scrollUntilVisible(start, 200, scrollable: _list);
  await _touch(tester, start, until: () => runs.startsAsked > asked);
  expect(runs.startsAsked, asked + 1, reason: 'the start of $key is held');
  return hold;
}

/// Confirms the abort from the menu of the bar while the start held by
/// [hold] is still in the queue: the dialog reads the run and waits for the
/// queue (nothing is aborted yet); then the start is released, and the
/// closing runs until [until] holds.
Future<void> _abortWithStartInQueue(
  WidgetTester tester,
  _Counting runs,
  Completer<void> hold, {
  required bool Function() until,
}) async {
  await _openMenu(tester, const Key('closingMenuAbort'));
  await _touch(
    tester,
    find.byKey(const Key('closingMenuAbort')),
    until: () => _shown(AbortDialog),
  );
  await _touch(tester, find.byKey(const Key('closingAbortConfirm')));
  expect(runs.alertsAtAbort, isEmpty, reason: 'the queue holds the start');
  expect(runs.heldSaves, isEmpty, reason: 'no timer stopped yet');
  hold.complete();
  runs.holdStarts = null;
  await _settle(tester, until: until);
}

/// The alerts of the phone in [calls]: the alert of a timer was asked, and
/// the alert of every slot asked was taken off after it was last asked: by
/// the cancel of its own slot (a timer that `beforeClosing` stopped before
/// its end: the review of round K21b, S2) or by a cancel of every alert.
void _alertsOffAfterTheLastAsked(List<String> calls) {
  final asked = calls.lastIndexWhere((c) => c.startsWith('scheduleEnd('));
  expect(asked, isNot(-1), reason: 'the start asked its alert: $calls');
  final slots = {
    for (final c in calls)
      if (c.startsWith('scheduleEnd('))
        c.substring('scheduleEnd('.length, c.indexOf(',')),
  };
  for (final slot in slots) {
    final last = calls.lastIndexWhere(
      (c) => c.startsWith('scheduleEnd($slot,'),
    );
    final off = [
      calls.lastIndexOf('cancel($slot)'),
      calls.lastIndexOf('cancelAll'),
    ].reduce((a, b) => a > b ? a : b);
    expect(off, greaterThan(last), reason: 'slot $slot: $calls');
  }
}

/// The slot of the alert of the timer of the row [key] of [view]: the
/// number of its row.
int _slotOf(RunView view, String key) =>
    view.rows.singleWhere((r) => r.key == key).number!;

/// A database seeded from the shipped files, the Metric setting chosen
/// (the weight of R24 is a required value: decision D65 (f)), a Sidewinder
/// run started on it; the application started on the real repository,
/// with its run screen opened through RunRoutes.openRun. [start] starts
/// the run in place of [RunsFixture.start] when it is given.
Future<(RunsFixture, _Counting, int, FakeTimerAlerts)> _run(
  WidgetTester tester, {
  Future<void> Function(RunsFixture fx, int id)? answer,
  Future<int> Function(RunsFixture fx)? start,
}) async {
  final fx = (await tester.runAsync(RunsFixture.open))!;
  await tester.runAsync(
    () => fx.store.setMeasurementSystem(db.MeasurementSystem.metric),
  );
  final id = (await tester.runAsync(
    () => start == null ? fx.start() : start(fx),
  ))!;
  if (answer != null) await tester.runAsync(() => answer(fx, id));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    // The reads that the screens taken off had asked end before the
    // database closes ("This database has already been closed" otherwise).
    await _settle(tester);
    await tester.runAsync(fx.store.close);
  });
  final runs = _Counting(fx);
  final alerts = FakeTimerAlerts();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: _RealData(runs),
    clock: () => DateTime(2026, 12, 7, 10),
    timerAlerts: alerts,
    settle: false,
  );
  unawaited(
    RunRoutes.openRun(
      tester.element(find.byType(HomeScreen, skipOffstage: false)),
      id,
    ),
  );
  await _settle(
    tester,
    until: () => find.byKey(const Key('closingComplete')).evaluate().isNotEmpty,
  );
  expect(find.byKey(const Key('redoOffer')), findsNothing);
  return (fx, runs, id, alerts);
}

/// What [ask] gives, asked in the zone of the test while the database
/// answers between the frames (a read of the real zone would wait behind
/// the reads of the screens: test/ui/run/run_join_on_data_test.dart).
Future<T> _ask<T>(WidgetTester tester, Future<T> Function() ask) async {
  T? got;
  var done = false;
  unawaited(
    ask().then((value) {
      got = value;
      done = true;
    }),
  );
  await _settle(tester, until: () => done);
  expect(done, isTrue);
  return got as T;
}

/// The run [id], read through the repository.
Future<RunRead> _read(WidgetTester tester, RunsFixture fx, int id) =>
    _ask(tester, () => fx.runs.run(id));

/// The day [days] days after [day] (negative: before).
CalendarDate _shift(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + days));

/// The day the run [id] was started, as the phone reads it (local time).
Future<CalendarDate> _startDay(RunsFixture fx, int id) async =>
    CalendarDate.fromDateTime((await fx.store.run(id))!.startedAt.toLocal());

Future<RunView> _view(WidgetTester tester, RunsFixture fx, int id) async =>
    ((await _read(tester, fx, id)) as RunOpened).view;

/// The state of the run [id] as the repository reads it.
Future<RunState> _state(WidgetTester tester, RunsFixture fx, int id) async =>
    switch (await _read(tester, fx, id)) {
      RunOpened(:final view) => view.head.state,
      final other => fail('not opened: $other'),
    };

/// TEST FIXTURE, INVENTED: a reading in air.
final ExactDecimal _air = ExactDecimal.parse('10.5');

/// TEST FIXTURE, INVENTED: a reading in oxygen.
final ExactDecimal _oxygen = ExactDecimal.parse('47.2');

/// TEST FIXTURE, INVENTED: a number typed in every other number field.
final ExactDecimal _number = ExactDecimal.parse('3');

/// Passes every mandatory step of the run [id] but those of [fail] (failed
/// instead), and types every value that then stops its completion
/// (INVENTED numbers and texts); the optional steps stay unanswered.
Future<void> _fill(
  RunsFixture fx,
  int id, {
  Set<String> fail = const {},
}) async {
  var view = await fx.view(id);
  for (final row in view.rows) {
    if (row.step?.tick == const Known(Tick.mandatory)) {
      final state = fail.contains(row.key)
          ? AnswerState.failed
          : AnswerState.passed;
      expect(await fx.runs.saveStepState(id, row.key, state), const Saved());
    }
  }
  view = await fx.view(id);
  for (final row in view.rows) {
    final missing = [
      for (final value in row.values)
        for (final slot in value.slots)
          if (slot.blocksCompletion && slot.target != null)
            (slot.target!, value.spec.unit, value.type),
      for (final sheet in row.worksheets)
        for (final line in sheet.lines)
          for (final (i, cell) in line.cells.indexed)
            if (cell case RunWorksheetTyped(:final slot, atThisRow: true)
                when slot.blocksCompletion && slot.target != null)
              (slot.target!, sheet.columns[i].spec.unit, null),
    ];
    for (final (target, unit, type) in missing) {
      final SaveOutcome saved;
      if (type == const Known(ValueType.text)) {
        saved = await fx.runs.saveText(id, target, 'Invented text');
      } else {
        saved = await fx.runs.saveNumber(
          id,
          target,
          number: switch (target.valueKey) {
            c1 => _air,
            c3 => _oxygen,
            _ => _number,
          },
          typedText: null,
          typedIn: unit,
        );
      }
      expect(saved, const Saved(), reason: '$target');
    }
  }
  expect((await fx.view(id)).blockers, isEmpty);
}

/// The warnings that the final confirmation draws: a warning at its level
/// or "at least" it (a "not judged" is not recorded), each once, in the
/// order of the list.
List<RunJudgementView> _judgementsShown(RunView view) => [
  for (final j in [
    ...view.unplaced,
    for (final row in view.rows) ...[
      ...row.judgements,
      ...?row.timed?.judgements,
      for (final value in row.values)
        for (final slot in value.slots) ...slot.judgements,
      for (final sheet in row.worksheets)
        for (final line in sheet.lines)
          for (final cell in line.cells)
            if (cell case RunWorksheetTyped(:final slot, atThisRow: true))
              ...slot.judgements,
    ],
  ])
    if (j is! RunNotJudged) j,
];

/// The warning of each of [_judgementsShown].
List<JudgedWarning> _warningsShown(RunView view) => [
  for (final j in _judgementsShown(view))
    switch (j) {
      RunWarningAt(:final warning) ||
      RunWarningAtLeast(:final warning) => warning,
      RunNotJudged() => throw StateError('not judged: never shown here'),
    },
];

/// The number of the warning boxes that the final confirmation draws.
int _warningBoxes(RunView view) => _warningsShown(view).length;

/// A warning by its row and what it is: the answer of its row and the value
/// of that answer it is about, its level, its cause and the key of the
/// limit applied, as the closing records them (lib/data/repositories/
/// run_closer.dart, newWarningOf); compared pair by pair with the rows that
/// the completion recorded (review of task C, outcomes, "Should" 4).
String _pairOf(JudgedWarning w) =>
    'answer ${w.place.answerId}, value ${w.place.valueId}: '
    '${w.level.name} ${w.cause.wire} ${w.limit.key}';

/// The same for a recorded row.
String _recordedPair(db.WarningRow r) =>
    'answer ${r.answerId}, value ${r.answerValueId}: '
    '${r.level.name} ${r.cause} ${r.limit.limitKey}';

/// The row R13 of the shipped Sidewinder list (an identifier of the sheet,
/// docs/step-7/views/sidewinder.view.md: a mandatory step with a required
/// value, V8).
const String r13 = 'sidewinder.R13';

const Key _big = Key('closingCompleteConfirm');
const Key _abortOpen = Key('closingAbortOpen');

void main() {
  test('the sentences quoted here are in REQUIREMENTS.md and in the sheet of '
      "the application's texts, word for word; W8 (line 171 still says one "
      'click) is open', () {
    for (final sentence in [
      chk10,
      chk11,
      chk47,
      chk12,
      chk33,
      chk34,
      chk35,
      chk39,
      chk13,
      field07,
      chk22,
      chk23,
      chk24,
      chk25,
      field30,
      field59,
      field36,
      field46,
    ]) {
      expectQuoted(sentence);
    }
    expect(
      File('docs/content/app-texts.md').readAsStringSync(),
      contains('### Q24'),
    );
    expect(
      File('docs/content/app-texts.md').readAsStringSync(),
      contains(answerQ24),
    );
    expect(
      File('docs/step-7/questions-for-arnaud.md').readAsStringSync(),
      contains('**W8. Line 171 of REQUIREMENTS.md and the two touches.**'),
    );
  });

  testWidgets('CHK-10, REQUIREMENTS.md line 171: "$chk10" Built as '
      'Arnaud\'s "Yes." to Q24 (docs/content/app-texts.md): TWO touches, never '
      'one; W8 is open (line 171 still says one click). The first touch '
      'opens the final confirmation and records nothing; the second '
      'completes, ONCE for a double touch. CHK-11, line 172: "$chk11" shown '
      'after the completion. FIELD-36, line 86: "$field36", FIELD-46, line '
      '93: "$field46", and FIELD-59 (the part of the screens), line 84: '
      '"$field59": the optional steps left unanswered, R15 with its mandatory '
      'value empty and the pre-breathe R46 among them, are listed as skipped '
      'and recorded as skipped. The warnings listed are counted once and are '
      'the rows the completion records', (tester) async {
    final (fx, runs, id, alerts) = await _run(tester, answer: _fill);
    final before = await _view(tester, fx, id);
    expect(before.hasCriticalWarning, isFalse, reason: 'the normal variant');
    expect(before.skippedAtCompletion, containsAll([r15, r46]));

    // The first touch: the confirmation, nothing recorded.
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => find.byKey(_big).evaluate().isNotEmpty,
    );
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    expect(await _state(tester, fx, id), RunState.inProgress);
    expect(runs.completions, 0);
    // No alert is taken off before the completion is written (the review of
    // round K21b, S2): the diver may still go back from the confirmation.
    expect(alerts.calls, isNot(contains('cancelAll')));
    expect(find.byKey(const Key('closingCritical')), findsNothing);
    for (final key in before.skippedAtCompletion) {
      expect(find.byKey(ValueKey('closingSkipped.$key')), findsOneWidget);
    }
    final shownWarnings = find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('closingWarning.'),
        )
        .evaluate()
        .length;
    expect(shownWarnings, _warningBoxes(before));
    // Each box drawn says its warning, in the order of the list.
    final context = tester.element(find.byType(RunConfirmationScreen));
    for (final (i, j) in _judgementsShown(before).indexed) {
      final box = tester.widget<NoticeBox>(
        find.byKey(ValueKey('closingWarning.$i')),
      );
      expect(box.text, contains(judgementBox(context, j).$1), reason: '$j');
    }

    // The second touch, twice at once: one completion.
    final big = find.byKey(_big);
    await tester.ensureVisible(big);
    await tester.pump();
    await tester.tap(big);
    await tester.pump();
    await tester.tap(big, warnIfMissed: false);
    await _settle(
      tester,
      until: () => find.text(en.closingBubbleCheck).evaluate().isNotEmpty,
    );
    expect(runs.completions, 1);
    expect(find.text(en.closingBubbleCheck), findsOneWidget);
    expect(find.text(en.closingKnowYourPo2), findsOneWidget);
    // Once the completion is written, every alert of the timers goes.
    expect(alerts.calls, contains('cancelAll'));

    final record = switch (await _ask(tester, () => fx.runs.record(id))) {
      RecordOpened(:final record) => record,
      final other => fail('$other'),
    };
    expect(record.view.head.state, RunState.completed);
    for (final key in before.skippedAtCompletion) {
      expect(
        record.view.rows.singleWhere((r) => r.key == key).step!.state,
        AnswerState.skipped,
        reason: key,
      );
    }
    final recorded = await _ask(tester, () => fx.store.warningsOf(id));
    expect(recorded.length, shownWarnings);
    // Which warnings: the (row, warning) pairs shown are the pairs recorded.
    expect(
      [for (final r in recorded) _recordedPair(r)]..sort(),
      [for (final w in _warningsShown(before)) _pairOf(w)]..sort(),
    );
  });

  testWidgets('CHK-47, line 172: "$chk47" A run whose date is an earlier day '
      'than the day it was started (his "a" to FU8; decision D131 (c)), '
      'filled and completed through the screens on the real repository: the '
      'screen after the completion shows neither of the two closing lines, '
      'and "Done"; the run is recorded typed by hand, its fingerprint '
      'matches', (tester) async {
    late CalendarDate earlier;
    final (fx, runs, id, _) = await _run(
      tester,
      answer: (fx, id) async {
        earlier = _shift(await _startDay(fx, id), -1);
        expect(earlier.isAfter(installedDay), isTrue);
        expect(await fx.runs.saveDateTime(id, earlier, runTime), const Saved());
        await _fill(fx, id);
      },
    );
    expect(
      (await _view(tester, fx, id)).head.howEntered,
      HowEntered.typedByHand,
    );
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => find.byKey(_big).evaluate().isNotEmpty,
    );
    await _touch(
      tester,
      find.byKey(_big),
      until: () => find.byKey(const Key('closingDone')).evaluate().isNotEmpty,
    );
    expect(runs.completions, 1);
    expect(find.byType(RunCompletedScreen), findsOneWidget);
    expect(find.byKey(const Key('closingDone')), findsOneWidget);
    expect(find.text(en.closingBubbleCheck), findsNothing);
    expect(find.text(en.closingKnowYourPo2), findsNothing);
    final record = switch (await _ask(tester, () => fx.runs.record(id))) {
      RecordOpened(:final record) => record,
      final other => fail('$other'),
    };
    expect(record.view.head.state, RunState.completed);
    expect(record.view.head.howEntered, HowEntered.typedByHand);
    expect(record.hash, RunHashCheck.matches);
    final row = await _ask(tester, () => fx.store.run(id));
    expect(row!.origin, db.RunOrigin.typed);
    expect(row.date, earlier);
  });

  testWidgets('CHK-11, line 172: "$chk11" and CHK-47 (its other side, FU8): '
      'a run whose date is never moved to an earlier day is not a past '
      'checklist typed by hand, also when it was started one evening and is '
      'completed the next morning: dated the day of the run at 21:00 '
      '(INVENTED), completed with the clock of the phone at 10:00 the next '
      'day, it shows the two lines and is recorded as made in the '
      'application', (tester) async {
    final (fx, runs, id, _) = await _run(
      tester,
      answer: (fx, id) async {
        // INVENTED: the evening of the day of the run.
        expect(
          await fx.runs.saveDateTime(id, runDay, ClockTime(21, 0)),
          const Saved(),
        );
        await _fill(fx, id);
      },
    );
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => find.byKey(_big).evaluate().isNotEmpty,
    );
    await _touch(
      tester,
      find.byKey(_big),
      until: () => find.text(en.closingBubbleCheck).evaluate().isNotEmpty,
    );
    expect(runs.completions, 1);
    expect(find.text(en.closingBubbleCheck), findsOneWidget);
    expect(find.text(en.closingKnowYourPo2), findsOneWidget);
    final row = await _ask(tester, () => fx.store.run(id));
    expect(row!.status, db.RunStatus.completed);
    expect(row.origin, db.RunOrigin.app);
    expect(row.date, runDay);
    expect(row.time, ClockTime(21, 0));
  });

  group('CHK-47 on the run screen: the origin follows the date last saved '
      '(decision D131 (c); the reviews 1 and 2 of round B of his answers of '
      '2026-12-25)', () {
    /// The date of the run on the run screen: the field that shows the day
    /// of the run when the screen opens, found by its element, which stays
    /// while its text changes.
    Finder date() {
      final element = find
          .byWidgetPredicate(
            (w) => w is TextField && w.controller?.text == runDay.format(),
          )
          .evaluate()
          .single;
      return find.byElementPredicate((e) => e == element);
    }

    /// The date the run screen holds, as its last read gave it.
    String held(WidgetTester tester) => tester
        .widget<RunDateTime>(find.byType(RunDateTime))
        .rows
        .view
        .head
        .date
        .format();

    /// Types [texts] one after the other in the date field, each a valid
    /// date, the database answering after each: every date the text passes
    /// through is saved (decision D34) and read back.
    Future<void> type(
      WidgetTester tester,
      List<CalendarDate> dates, {
      Finder? into,
    }) async {
      final field = into ?? date();
      await tester.ensureVisible(field);
      await tester.pump();
      for (final d in dates) {
        final text = d.format();
        await tester.enterText(field, text);
        await _settle(
          tester,
          until: () =>
              held(tester) == text &&
              tester.widget<TextField>(field).controller!.text == text,
        );
        expect(held(tester), text);
      }
    }

    /// Completes the run with the two touches.
    Future<void> complete(WidgetTester tester, Finder after) async {
      await _touch(
        tester,
        find.byKey(const Key('closingComplete')),
        until: () => find.byKey(_big).evaluate().isNotEmpty,
      );
      await _touch(
        tester,
        find.byKey(_big),
        until: () => after.evaluate().isNotEmpty,
      );
    }

    /// Completes the run and checks what the diver sees and what is
    /// recorded: the two lines when [typed] is false, neither when it is
    /// true; the run stored on [on] with its origin.
    Future<void> completeAndCheck(
      WidgetTester tester,
      RunsFixture fx,
      _Counting runs,
      int id, {
      required bool typed,
      required CalendarDate on,
    }) async {
      await complete(
        tester,
        typed
            ? find.byKey(const Key('closingDone'))
            : find.text(en.closingBubbleCheck),
      );
      expect(runs.completions, 1);
      expect(find.byType(RunCompletedScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), typed ? findsNothing : findsOne);
      expect(find.text(en.closingKnowYourPo2), typed ? findsNothing : findsOne);
      final row = await _ask(tester, () => fx.store.run(id));
      expect(row!.status, db.RunStatus.completed);
      expect(row.date, on);
      expect(row.origin, typed ? db.RunOrigin.typed : db.RunOrigin.app);
    }

    testWidgets('CHK-47, line 172: "$chk47" An earlier day than the day of '
        'the start typed, and the run completed with the field still in '
        'hand: neither line, recorded typed by hand on that day', (
      tester,
    ) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final earlier = _shift(await _ask(tester, () => _startDay(fx, id)), -1);
      await type(tester, [earlier]);
      await completeAndCheck(tester, fx, runs, id, typed: true, on: earlier);
    });

    testWidgets('CHK-11, line 172: "$chk11" and CHK-47, line 172: "$chk47" '
        'An earlier day typed, then brought back to the day of the start: '
        'run in the application again, the two lines shown (FU18 (a) not '
        'answered: the safe side)', (tester) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final started = await _ask(tester, () => _startDay(fx, id));
      await type(tester, [_shift(started, -1), started]);
      await completeAndCheck(tester, fx, runs, id, typed: false, on: started);
    });

    testWidgets('CHK-11 and CHK-47, line 172: "$chk47" An earlier day typed, '
        'then a later day than the day of the start: run in the '
        'application, the two lines shown', (tester) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final started = await _ask(tester, () => _startDay(fx, id));
      await type(tester, [_shift(started, -1), _shift(started, 1)]);
      await completeAndCheck(
        tester,
        fx,
        runs,
        id,
        typed: false,
        on: _shift(started, 1),
      );
    });

    testWidgets('CHK-11 and CHK-47, line 172: "$chk47" An earlier TIME of the '
        'day of the start is not an earlier day: the two lines shown', (
      tester,
    ) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final started = await _ask(tester, () => _startDay(fx, id));
      await type(tester, [started]);
      final time = find.widgetWithText(TextField, en.runTimeLabel);
      await tester.ensureVisible(time);
      await tester.pump();
      // INVENTED: five past midnight.
      await tester.enterText(time, '00:05');
      await _settle(
        tester,
        until: () =>
            tester
                .widget<RunDateTime>(find.byType(RunDateTime))
                .rows
                .view
                .head
                .time ==
            ClockTime(0, 5),
      );
      await completeAndCheck(tester, fx, runs, id, typed: false, on: started);
      final row = await _ask(tester, () => fx.store.run(id));
      expect(row!.time, ClockTime(0, 5));
    });

    testWidgets('CHK-11 and CHK-47, line 172: "$chk47" A date typed digit by '
        'digit that passes through earlier days and ends on the day of the '
        'start (the review 1, M1: a date corrected through the first of the '
        'month): the two lines shown, recorded on that day', (tester) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final started = await _ask(tester, () => _startDay(fx, id));
      // The first of the month, after the cells were installed (a day with
      // no cell is refused, decision D61 (a)).
      final first = CalendarDate(started.year, started.month, 1);
      expect(first.isBefore(_shift(started, -1)), isTrue);
      expect(first.isAfter(installedDay), isTrue);
      await type(tester, [_shift(started, -1), first, started]);
      await completeAndCheck(tester, fx, runs, id, typed: false, on: started);
    });

    testWidgets('CHK-47, line 172: "$chk47" A date typed that passes through '
        'a later day and ends on an earlier day: neither line, typed by '
        'hand', (tester) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final started = await _ask(tester, () => _startDay(fx, id));
      await type(tester, [_shift(started, 1), _shift(started, -1)]);
      await completeAndCheck(
        tester,
        fx,
        runs,
        id,
        typed: true,
        on: _shift(started, -1),
      );
    });

    testWidgets('CHK-11 and CHK-47, line 172: "$chk47" An earlier day typed, '
        'then the calendar opened and a later day picked (the review 2, '
        'probe PA): the two lines shown', (tester) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final started = await _ask(tester, () => _startDay(fx, id));
      final later = _shift(started, 1);
      await type(tester, [_shift(started, -1)]);
      await _touch(
        tester,
        find.byTooltip(en.runDateCalendar),
        until: () => find.byType(Dialog).evaluate().isNotEmpty,
      );
      final dialog = find.byType(Dialog);
      final strings = MaterialLocalizations.of(tester.element(dialog));
      await tester.tap(
        find.descendant(of: dialog, matching: find.text('${later.day}')),
      );
      await tester.pump();
      await _touch(
        tester,
        find.text(strings.okButtonLabel),
        until: () => held(tester) == later.format(),
      );
      expect(held(tester), later.format());
      await completeAndCheck(tester, fx, runs, id, typed: false, on: later);
    });

    testWidgets('CHK-47, line 172: "$chk47" An earlier day typed, the field '
        'still in hand, then the application sent to the background and '
        'ended (the review 2, M2, probe PC): opened again, the run is a past '
        'checklist typed by hand with nothing more to do', (tester) async {
      final (fx, _, id, _) = await _run(tester, answer: _fill);
      final earlier = _shift(await _ask(tester, () => _startDay(fx, id)), -1);
      await type(tester, [earlier]);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      // The application ends: its screens go, the file is closed and opened
      // again.
      await tester.pumpWidget(const SizedBox.shrink());
      await _settle(tester);
      // The lifecycle as the next test expects it.
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.runAsync(fx.reopen);
      final row = await _ask(tester, () => fx.store.run(id));
      expect(row!.date, earlier);
      expect(row.origin, db.RunOrigin.typed);
      final head = (await _view(tester, fx, id)).head;
      expect(head.howEntered, HowEntered.typedByHand);
      expect(closingLinesShownFor(head), isFalse);
    });

    testWidgets('CHK-47, line 172: "$chk47" An earlier day typed, then a '
        'text that is not a date left in the field (the review 2, S-a): the '
        'date last saved decides, it is the date the run shows when it is '
        'read again, and neither line is shown', (tester) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final earlier = _shift(await _ask(tester, () => _startDay(fx, id)), -1);
      final field = date();
      await type(tester, [earlier], into: field);
      final refused = earlier.format().substring(0, 9);
      await tester.enterText(field, refused);
      await _settle(tester);
      expect(tester.widget<TextField>(field).controller!.text, refused);
      expect(held(tester), earlier.format());
      expect(
        (await _view(tester, fx, id)).head.date,
        earlier,
        reason: 'the run read again',
      );
      await completeAndCheck(tester, fx, runs, id, typed: true, on: earlier);
    });

    /// Types [time] in the time field of the run screen, the date left as
    /// it is, and waits until the run screen holds it.
    Future<void> typeTime(WidgetTester tester, ClockTime time) async {
      final field = find.widgetWithText(TextField, en.runTimeLabel);
      await tester.ensureVisible(field);
      await tester.pump();
      await tester.enterText(field, time.format());
      await _settle(
        tester,
        until: () =>
            tester
                .widget<RunDateTime>(find.byType(RunDateTime))
                .rows
                .view
                .head
                .time ==
            time,
      );
      expect(
        tester
            .widget<RunDateTime>(find.byType(RunDateTime))
            .rows
            .view
            .head
            .time,
        time,
      );
    }

    testWidgets('CHK-11, line 172: "$chk11" and CHK-47, line 172: "$chk47" '
        'A run started from the home screen while the day of the application '
        'LAGS hours behind the clock (a home screen left open across '
        'midnight; the review of round B of his answers of 2026-12-25, S1), '
        'on the real database: dated the day of the instant of its start, '
        'that instant written as its start, run in the application; its '
        'time then changed on the run screen, completed: the two lines', (
      tester,
    ) async {
      // INVENTED: the day of the application read at 23:00 of the day of
      // the fixture, the start at 08:15 the next day.
      var clock = DateTime(runDay.year, runDay.month, runDay.day, 23);
      final instant = DateTime(
        runDay.year,
        runDay.month,
        runDay.day + 1,
        8,
        15,
      );
      final dayOfStart = CalendarDate.fromDateTime(instant);
      final (fx, runs, id, _) = await _run(
        tester,
        start: (fx) async {
          final day = AppDay(now: () => clock);
          addTearDown(day.dispose);
          clock = instant;
          expect(day.today, runDay, reason: 'the day of the application lags');
          final model = HomeViewModel(
            diver: _RealDiver(fx.runs),
            data: _RealDiver(fx.runs),
            day: day,
            log: RecordingLog(),
          );
          addTearDown(model.dispose);
          final id = await model.startList(
            unitId: fx.unitId,
            definitionId: fx.definitionId,
            chooseSystem: () async => null,
          );
          expect(id, isNotNull, reason: '${model.said}');
          return id!;
        },
        answer: _fill,
      );
      final row = await _ask(tester, () => fx.store.run(id));
      expect(row!.date, dayOfStart);
      expect(row.time, ClockTime.fromDateTime(instant));
      expect(row.startedAt.isAtSameMomentAs(instant), isTrue);
      expect(row.origin, db.RunOrigin.app);
      expect(held(tester), dayOfStart.format());
      // INVENTED: a later time of the day of the start.
      await typeTime(tester, ClockTime(9, 30));
      await completeAndCheck(
        tester,
        fx,
        runs,
        id,
        typed: false,
        on: dayOfStart,
      );
    });

    for (final (story, why) in [
      (
        'after a move of time zone further EAST',
        'a run started late in the evening, whose day of the start the '
            'phone now reads one day later',
      ),
      (
        'after a change of the clock of the phone',
        'a run started by the version before this round while the clock had '
            'just been set forward, dated from the day of the application '
            'that had not followed it',
      ),
    ]) {
      testWidgets('CHK-11, line 172: "$chk11" and CHK-47, line 172: "$chk47" '
          '$story ($why): a run dated an earlier day than the day of its '
          'start as the phone reads it now, its date NEVER changed by the '
          'diver; only its time changed on the run screen: run in the '
          'application, the two lines shown (the review of round B of his '
          'answers of 2026-12-25, S2)', (tester) async {
        late CalendarDate dated;
        final (fx, runs, id, _) = await _run(
          tester,
          // The process cannot change its time zone or its clock: the run
          // is written as those give it, dated the day before the day of
          // the moment the database writes as its start (the clock of the
          // fixture, INVENTED).
          start: (fx) async {
            final startDay = CalendarDate.fromDateTime(fx.clock().toLocal());
            dated = _shift(startDay, -1);
            expect(dated.isAfter(installedDay), isTrue);
            final outcome = await fx.runs.start(
              unitId: fx.unitId,
              definitionId: fx.definitionId,
              date: dated,
              time: runTime,
            );
            return (outcome as RunStarted).runId;
          },
          answer: _fill,
        );
        expect(
          (await _ask(tester, () => _startDay(fx, id))).isAfter(dated),
          isTrue,
          reason: 'the fixture: the date is an earlier day than the start',
        );
        expect(
          (await _ask(tester, () => fx.store.run(id)))!.origin,
          db.RunOrigin.app,
        );
        // INVENTED: another time of the same date.
        await typeTime(tester, ClockTime(6, 7));
        await completeAndCheck(tester, fx, runs, id, typed: false, on: dated);
        final row = await _ask(tester, () => fx.store.run(id));
        expect(row!.time, ClockTime(6, 7));
      });
    }

    testWidgets('CHK-47, line 172: "$chk47" An earlier day typed, then ONLY '
        'the time changed: still a past checklist typed by hand, neither '
        'line (the review of round B of his answers of 2026-12-25, S2)', (
      tester,
    ) async {
      final (fx, runs, id, _) = await _run(tester, answer: _fill);
      final earlier = _shift(await _ask(tester, () => _startDay(fx, id)), -1);
      await type(tester, [earlier]);
      // INVENTED: another time of the earlier day.
      await typeTime(tester, ClockTime(6, 7));
      await completeAndCheck(tester, fx, runs, id, typed: true, on: earlier);
      final row = await _ask(tester, () => fx.store.run(id));
      expect(row!.time, ClockTime(6, 7));
    });
  });

  testWidgets('CHK-13, line 174: "$chk13" and FIELD-07, line 89: '
      '"$field07": a failed mandatory step (a critical warning that the '
      'completion records, as the view says): the confirmation says so, '
      'TX7 first and prominent, the big button second; and the completion '
      'is still possible', (tester) async {
    final (fx, runs, id, _) = await _run(
      tester,
      answer: (fx, id) => _fill(fx, id, fail: {r8}),
    );
    expect((await _view(tester, fx, id)).hasCriticalWarning, isTrue);
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => find.byKey(_big).evaluate().isNotEmpty,
    );
    expect(find.byKey(const Key('closingCritical')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(_abortOpen)).dy,
      lessThan(tester.getTopLeft(find.byKey(_big)).dy),
    );
    expect(
      find.descendant(
        of: find.byKey(_abortOpen),
        matching: find.byType(FilledButton),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(_big),
        matching: find.byType(FilledButton),
      ),
      findsNothing,
    );
    await _touch(
      tester,
      find.byKey(_big),
      until: () => _shown(RunCompletedScreen),
    );
    expect(runs.completions, 1);
    expect(await _state(tester, fx, id), RunState.completed);
  });

  testWidgets('FIELD-07 and CHK-13 (their other half, on the INVENTED views): '
      'an "at least" below critical does not put TX7 first', (tester) async {
    await startOnRun(
      tester,
      fakeRunsWith(
        completableView(
          judged: {
            'fixture.R8': [
              RunWarningAtLeast(
                fixtureWarning(WarningLevel.warning),
                mayBeHigher: const [WaitsFor('fixture.Q1')],
              ),
            ],
          },
        ),
      ),
    );
    await touchBigButton(tester);
    expect(find.byKey(const Key('closingCritical')), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(_big)).dy,
      lessThan(tester.getTopLeft(find.byKey(_abortOpen)).dy),
    );
  });

  testWidgets('FIELD-30 (the part of the screens), line 84: "$field30" and '
      'decision D63 (a): a failed MANDATORY step whose mandatory value is '
      'missing stops the completion; every blocker is listed with its place, '
      'the big button is replaced by one sentence, nothing is written', (
    tester,
  ) async {
    final (fx, runs, id, _) = await _run(
      tester,
      answer: (fx, id) async {
        await fx.runs.saveStepState(id, r13, AnswerState.failed);
      },
    );
    final view = await _view(tester, fx, id);
    expect(
      view.blockers,
      contains(
        isA<RunBlocker>()
            .having((b) => b.stepKey, 'step', r13)
            .having((b) => b.kind, 'kind', RunBlockerKind.valueMissing),
      ),
    );
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => _shown(RunConfirmationScreen),
    );
    await _settle(tester);
    for (var i = 0; i < view.blockers.length; i++) {
      expect(
        find.byKey(ValueKey('closingBlocker.$i'), skipOffstage: false),
        findsOneWidget,
      );
    }
    final r13Row = view.rows.singleWhere((r) => r.key == r13);
    expect(
      find.textContaining(
        en.closingStepLine('${r13Row.number}', ''),
        skipOffstage: false,
      ),
      findsWidgets,
    );
    expect(find.byKey(_big), findsNothing);
    expect(find.text(en.closingBlockersSentence), findsOneWidget);
    expect(runs.completions, 0);
    expect(await _state(tester, fx, id), RunState.inProgress);
  });

  testWidgets('CHK-12, line 173: "$chk12"; CHK-33: "$chk33" (on a run just '
      'started, nothing answered); CHK-34: "$chk34" (from the bar, TX14 then '
      'TX18); CHK-35: "$chk35" (with a reason, kept); CHK-39: "$chk39". The '
      'abort is written after beforeClosing: a timer running at the abort is '
      'recorded while the run is in progress, then the alerts are taken '
      'off', (tester) async {
    final (fx, _, id, alerts) = await _run(
      tester,
      answer: (fx, id) async {
        // INVENTED: the timer of R35 started five seconds ago.
        await fx.runs.saveTimer(
          id,
          r35,
          startedAt: DateTime.now().toUtc().subtract(
            const Duration(seconds: 5),
          ),
          held: null,
        );
      },
    );
    await _openMenu(tester, const Key('closingMenuAbort'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
    // INVENTED: the reason.
    const reason = 'Invented reason: a hose is cut';
    await tester.enterText(find.byKey(const Key('closingAbortReason')), reason);
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () => _shown(UnitScreen),
    );
    final read = await _read(tester, fx, id);
    final view = (read as RunOpened).view;
    expect(view.head.state, RunState.aborted);
    expect(view.head.abortReason, reason);
    expect(
      view.rows.singleWhere((r) => r.key == r35).timed!.record.held,
      isNotNull,
      reason: 'the timer was saved before the abort closed the run',
    );
    expect(alerts.calls.last, 'cancelAll');
    expect(find.text(en.closingBubbleCheck), findsNothing);
    expect(find.text(en.closingKnowYourPo2), findsNothing);
  });

  // The review of the texts wave, domain:outcome, item 1: before an abort
  // that fails, the timers that ran were stopped and their alerts taken off,
  // and the dialog said "Nothing changed" (TX607).
  testWidgets('an abort that fails with no timer running: TX607 is true, '
      'nothing is written and no alert is taken off', (tester) async {
    final (fx, runs, id, alerts) = await _run(tester);
    runs.abortFailure = StateError('INVENTED failure');
    alerts.calls.clear();
    await _openMenu(tester, const Key('closingMenuAbort'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () => find.text(en.closingNotSaved).evaluate().isNotEmpty,
    );
    expect(find.text(en.closingNotSaved), findsOneWidget);
    expect(find.text(en.closingNotSavedTimersStopped), findsNothing);
    expect(await _state(tester, fx, id), RunState.inProgress);
    expect(runs.heldSaves, isEmpty);
    expect(alerts.calls, isNot(contains('cancelAll')));
  });

  testWidgets('FIELD-45, line 92: "$field45" A timer running at an abort '
      'that fails: TX686 says it is stopped (not TX607); its time held is '
      'saved once and the checklist is still in progress, where the diver '
      'finds the timer stopped; a second touch aborts with that one time '
      'held', (tester) async {
    final (fx, runs, id, alerts) = await _run(
      tester,
      answer: (fx, id) async {
        // INVENTED: the timer of R35 started five seconds ago.
        await fx.runs.saveTimer(
          id,
          r35,
          startedAt: DateTime.now().toUtc().subtract(
            const Duration(seconds: 5),
          ),
          held: null,
        );
      },
    );
    runs.abortFailure = StateError('INVENTED failure');
    alerts.calls.clear();
    await _openMenu(tester, const Key('closingMenuAbort'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () =>
          find.text(en.closingNotSavedTimersStopped).evaluate().isNotEmpty,
    );
    expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
    expect(find.text(en.closingNotSaved), findsNothing);
    final stopped = await _view(tester, fx, id);
    // The alert of the timer stopped before its end, and only it, was taken
    // off (the review of round K21b, S2: every alert goes once the abort is
    // written).
    expect(alerts.calls, ['cancel(${_slotOf(stopped, r35)})']);
    expect(stopped.head.state, RunState.inProgress);
    final held = stopped.rows.singleWhere((r) => r.key == r35).timed!.record;
    expect(held.held, isNotNull, reason: 'the timer is stopped and saved');
    expect(runs.heldSaves, [(r35, held.held!)]);
    // Back to the checklist: the run screen, the run in progress, the timer
    // stopped (its record holds its time held).
    await _touch(
      tester,
      find.byKey(const Key('closingAbortBack')),
      until: () => !_shown(AbortDialog),
    );
    expect(find.byType(RunScreen), findsOneWidget);
    // The second attempt is written: one time held, the one of the first.
    runs.abortFailure = null;
    await _openMenu(tester, const Key('closingMenuAbort'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () => _shown(UnitScreen),
    );
    final aborted = await _view(tester, fx, id);
    expect(aborted.head.state, RunState.aborted);
    expect(aborted.rows.singleWhere((r) => r.key == r35).timed!.record, held);
    expect(runs.heldSaves, [(r35, held.held!)]);
    expect(alerts.calls.last, 'cancelAll');
  });

  // The review of the corrections of the texts wave, M1 (its probe A): a
  // timer START still in the queue of writes of the screen when the abort is
  // confirmed is stopped by the closing; it counts as a timer stopped.
  group('a timer started but not yet saved at the abort', () {
    testWidgets('FIELD-45, line 92: "$field45" The abort fails: TX686 (not '
        'TX607), the alerts taken off before the abort was asked, the time '
        'held saved once, the checklist still in progress', (tester) async {
      final (fx, runs, id, alerts) = await _run(tester);
      runs.alertCalls = alerts.calls;
      runs.abortFailure = StateError('INVENTED failure');
      final hold = await _startInQueue(tester, runs, r35);
      await _abortWithStartInQueue(
        tester,
        runs,
        hold,
        until: () =>
            find.text(en.closingNotSavedTimersStopped).evaluate().isNotEmpty,
      );
      expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(runs.alertsAtAbort, hasLength(1));
      _alertsOffAfterTheLastAsked(runs.alertsAtAbort.single);
      final view = await _view(tester, fx, id);
      expect(runs.alertsAtAbort.single.last, 'cancel(${_slotOf(view, r35)})');
      expect(runs.alertsAtAbort.single, isNot(contains('cancelAll')));
      _alertsOffAfterTheLastAsked(alerts.calls);
      expect(view.head.state, RunState.inProgress);
      final record = view.rows.singleWhere((r) => r.key == r35).timed!.record;
      expect(record.held, isNotNull, reason: 'the timer is stopped and saved');
      expect(runs.heldSaves, [(r35, record.held!)]);
    });

    testWidgets('FIELD-45, line 92: "$field45" The abort is written: one '
        'record, the time held saved once, no alert left', (tester) async {
      final (fx, runs, id, alerts) = await _run(tester);
      runs.alertCalls = alerts.calls;
      final hold = await _startInQueue(tester, runs, r35);
      await _abortWithStartInQueue(
        tester,
        runs,
        hold,
        until: () => _shown(UnitScreen),
      );
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(runs.alertsAtAbort, hasLength(1));
      final view = await _view(tester, fx, id);
      expect(runs.alertsAtAbort.single.last, 'cancel(${_slotOf(view, r35)})');
      _alertsOffAfterTheLastAsked(runs.alertsAtAbort.single);
      _alertsOffAfterTheLastAsked(alerts.calls);
      // The abort is written: every alert of the timers goes.
      expect(alerts.calls.last, 'cancelAll');
      expect(view.head.state, RunState.aborted);
      final record = view.rows.singleWhere((r) => r.key == r35).timed!.record;
      expect(record.held, isNotNull);
      expect(runs.heldSaves, [(r35, record.held!)]);
      final summaries = await _ask(tester, () => fx.runs.summaries(fx.unitId));
      expect(summaries!.where((s) => s.head.runId == id), hasLength(1));
    });

    testWidgets('FIELD-45, line 92: "$field45" Two timers, one saved and one '
        'still in the queue; the abort fails: TX686, each time held saved '
        'once, the alerts taken off before the abort', (tester) async {
      final (fx, runs, id, alerts) = await _run(
        tester,
        answer: (fx, id) async {
          // INVENTED: the timer of R35 started five seconds ago.
          await fx.runs.saveTimer(
            id,
            r35,
            startedAt: DateTime.now().toUtc().subtract(
              const Duration(seconds: 5),
            ),
            held: null,
          );
        },
      );
      runs.alertCalls = alerts.calls;
      runs.abortFailure = StateError('INVENTED failure');
      final hold = await _startInQueue(tester, runs, r37);
      await _abortWithStartInQueue(
        tester,
        runs,
        hold,
        until: () =>
            find.text(en.closingNotSavedTimersStopped).evaluate().isNotEmpty,
      );
      expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
      expect(find.text(en.closingNotSaved), findsNothing);
      expect(runs.alertsAtAbort, hasLength(1));
      final view = await _view(tester, fx, id);
      // The alerts of the two timers stopped before their end, each by its
      // slot, before the abort (the review of round K21b, S2).
      final atAbort = runs.alertsAtAbort.single;
      expect(
        atAbort.sublist(atAbort.length - 2),
        unorderedEquals([
          'cancel(${_slotOf(view, r35)})',
          'cancel(${_slotOf(view, r37)})',
        ]),
      );
      expect(atAbort, isNot(contains('cancelAll')));
      _alertsOffAfterTheLastAsked(atAbort);
      _alertsOffAfterTheLastAsked(alerts.calls);
      expect(view.head.state, RunState.inProgress);
      Duration held(String key) =>
          view.rows.singleWhere((r) => r.key == key).timed!.record.held!;
      expect(
        runs.heldSaves,
        unorderedEquals([(r35, held(r35)), (r37, held(r37))]),
      );
    });
  });

  // The review of the corrections of the texts wave continued, S-a (its
  // probe P2): a "Run again" of a timer stopped, still in the queue of writes
  // of the screen at the abort, counts as a timer stopped by the closing. A
  // fault that counted only a timer never started before was caught by no
  // test: the dialog then said TX607 "Nothing changed" and the alert of the
  // timer stopped by the closing stayed pending.
  testWidgets('FIELD-45, line 92: "$field45" A "Run again" of a timer '
      'stopped, still in the queue at the abort; the abort fails: TX686 (not '
      'TX607), the alerts taken off after its alert was asked and before the '
      'abort, the time held saved once; then "Back to the checklist": the '
      'timer is shown stopped, with "Run again", and no alert is asked '
      'again', (tester) async {
    final (fx, runs, id, alerts) = await _run(
      tester,
      answer: (fx, id) async {
        // INVENTED: the timer of R35 run ten seconds ago and stopped after
        // two seconds.
        await fx.runs.saveTimer(
          id,
          r35,
          startedAt: DateTime.now().toUtc().subtract(
            const Duration(seconds: 10),
          ),
          held: const Duration(seconds: 2),
        );
      },
    );
    runs.alertCalls = alerts.calls;
    runs.abortFailure = StateError('INVENTED failure');
    final hold = await _startInQueue(
      tester,
      runs,
      r35,
      button: const Key('timerRunAgain'),
    );
    await _abortWithStartInQueue(
      tester,
      runs,
      hold,
      until: () =>
          find.text(en.closingNotSavedTimersStopped).evaluate().isNotEmpty,
    );
    expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
    expect(find.text(en.closingNotSaved), findsNothing);
    expect(runs.alertsAtAbort, hasLength(1));
    _alertsOffAfterTheLastAsked(runs.alertsAtAbort.single);
    final view = await _view(tester, fx, id);
    expect(runs.alertsAtAbort.single.last, 'cancel(${_slotOf(view, r35)})');
    expect(runs.alertsAtAbort.single, isNot(contains('cancelAll')));
    expect(view.head.state, RunState.inProgress);
    final record = view.rows.singleWhere((r) => r.key == r35).timed!.record;
    expect(record.held, isNotNull, reason: 'the timer is stopped and saved');
    expect(record.held, isNot(const Duration(seconds: 2)));
    expect(runs.heldSaves, [(r35, record.held!)]);
    // The abort touched again, failing again: TX686 again, nothing saved
    // again, the alerts not taken off a second time.
    final cancels = alerts.calls.where((c) => c.startsWith('cancel')).length;
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () => runs.alertsAtAbort.length == 2,
    );
    await _settle(tester);
    expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
    expect(runs.heldSaves, [(r35, record.held!)]);
    expect(
      alerts.calls.where((c) => c.startsWith('cancel')),
      hasLength(cancels),
    );
    final callsAfterTheAbort = List.of(alerts.calls);
    // Back to the checklist.
    await _touch(
      tester,
      find.byKey(const Key('closingAbortBack')),
      until: () => !_shown(AbortDialog),
    );
    await _settle(tester);
    final row = find.byWidgetPredicate((w) => w is RunRow && w.row.key == r35);
    await tester.scrollUntilVisible(row, 200, scrollable: _list);
    await tester.pump();
    expect(
      find.descendant(
        of: row,
        matching: find.byKey(const Key('timerRunAgain')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.byKey(const Key('timerStop'))),
      findsNothing,
    );
    expect(
      alerts.calls
          .sublist(callsAfterTheAbort.length)
          .where((c) => c.startsWith('scheduleEnd(')),
      isEmpty,
      reason: 'no alert asked again: ${alerts.calls}',
    );
  });

  testWidgets('CHK-12 and CHK-34 from the final confirmation (TX7 opens the '
      'same second confirmation, present behaviour, not decided (Q26)); '
      'CHK-35: "$chk35" with no reason given, none is stored; CHK-39: '
      '"$chk39"', (tester) async {
    final (fx, _, id, _) = await _run(tester);
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => find.byKey(_abortOpen).evaluate().isNotEmpty,
    );
    await _touch(
      tester,
      find.byKey(_abortOpen),
      until: () => _shown(AbortDialog),
    );
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () => _shown(UnitScreen),
    );
    final view = await _view(tester, fx, id);
    expect(view.head.state, RunState.aborted);
    expect(view.head.abortReason, isNull);
    expect(find.text(en.closingBubbleCheck), findsNothing);
  });

  testWidgets('CHK-35 (an abort is never stopped by its reason: '
      'docs/HANDOFF.md, "Kept for later from M2"): a reason the database '
      'cannot store is left out, the run IS aborted, and the dialog says '
      'both', (tester) async {
    final (fx, _, id, _) = await _run(tester);
    await _openMenu(tester, const Key('closingMenuAbort'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
    // INVENTED: a reason that starts with a byte order mark, U+FEFF,
    // which the database cannot store as typed (lib/data/db/
    // drift_local_database.dart; a text with half of a character cannot
    // even be drawn by the field).
    await tester.enterText(
      find.byKey(const Key('closingAbortReason')),
      '\uFEFFInvented reason',
    );
    await _touch(
      tester,
      find.byKey(const Key('closingAbortConfirm')),
      until: () =>
          find.text(en.closingAbortedReasonNotKept).evaluate().isNotEmpty,
    );
    expect(find.text(en.closingAbortedReasonNotKept), findsOneWidget);
    final view = await _view(tester, fx, id);
    expect(view.head.state, RunState.aborted);
    expect(view.head.abortReason, isNull);
  });

  testWidgets('back, a touch outside and the done key complete and abort '
      'nothing (rules R4.5, R4.8)', (tester) async {
    final (fx, runs, id, _) = await _run(tester, answer: _fill);
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => find.byKey(_big).evaluate().isNotEmpty,
    );
    await tester.binding.handlePopRoute();
    await _settle(tester, until: () => !_shown(RunConfirmationScreen));
    expect(find.byType(RunScreen), findsOneWidget);
    await _openMenu(tester, const Key('closingMenuAbort'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuAbort')),
      until: () => _shown(AbortDialog),
    );
    await tester.tapAt(const Offset(4, 4));
    await _settle(tester);
    await tester.enterText(
      find.byKey(const Key('closingAbortReason')),
      'Invented reason',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await _settle(tester);
    expect(find.byType(AbortDialog), findsOneWidget);
    expect(runs.completions, 0);
    expect(await _state(tester, fx, id), RunState.inProgress);
  });

  testWidgets('beforeClosing is awaited before the confirmation reads the '
      'run (decision D66 (a)): a timer running at the first touch is named; '
      '"Stop the timer and continue" saves its time held, and the '
      'confirmation then shows what the rules say of it; the alerts are '
      'taken off after', (tester) async {
    final (fx, _, id, alerts) = await _run(
      tester,
      answer: (fx, id) async {
        // INVENTED: the timer of R35 started five seconds ago.
        await fx.runs.saveTimer(
          id,
          r35,
          startedAt: DateTime.now().toUtc().subtract(
            const Duration(seconds: 5),
          ),
          held: null,
        );
      },
    );
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => _shown(RunningTimersDialog),
    );
    expect(
      (await _view(
        tester,
        fx,
        id,
      )).rows.singleWhere((r) => r.key == r35).timed!.record.held,
      isNull,
      reason: 'nothing is stopped before the choice',
    );
    alerts.calls.clear();
    await _touch(
      tester,
      find.byKey(const Key('closingTimersStop')),
      until: () => _shown(RunConfirmationScreen),
    );
    await _settle(tester);
    final view = await _view(tester, fx, id);
    final timed = view.rows.singleWhere((r) => r.key == r35).timed!;
    expect(timed.record.held, isNotNull);
    // The alert of the timer stopped before its end, and only it, goes
    // before the confirmation; every alert goes once the completion is
    // written (the review of round K21b, S2).
    expect(alerts.calls, ['cancel(${_slotOf(view, r35)})']);
    // What the rules say of the timer stopped short is on the confirmation.
    for (var i = 0; i < timed.judgements.length; i++) {
      expect(
        find.byKey(ValueKey('closingWarning.$i'), skipOffstage: false),
        findsOneWidget,
      );
    }
    expect(timed.judgements, isNotEmpty);
  });

  testWidgets('CHK-22, line 168: "$chk22"; CHK-24: "$chk24"; CHK-23: '
      '"$chk23"; CHK-25: "$chk25" (here after answers and after the final '
      'confirmation was opened and left): the run is gone and absent from '
      'the summaries of its unit; the alerts taken off; the home screen', (
    tester,
  ) async {
    final (fx, _, id, alerts) = await _run(
      tester,
      answer: (fx, id) async {
        await fx.runs.saveStepState(id, r8, AnswerState.passed);
      },
    );
    await _touch(
      tester,
      find.byKey(const Key('closingComplete')),
      until: () => _shown(RunConfirmationScreen),
    );
    await tester.binding.handlePopRoute();
    await _settle(tester, until: () => !_shown(RunConfirmationScreen));
    await _openMenu(tester, const Key('closingMenuCancel'));
    await _touch(
      tester,
      find.byKey(const Key('closingMenuCancel')),
      until: () => _shown(CancelDialog),
    );
    expect(find.text(en.closingCancelTitle), findsOneWidget);
    expect(await _read(tester, fx, id), isA<RunOpened>());
    alerts.calls.clear();
    await _touch(
      tester,
      find.byKey(const Key('closingCancelConfirm')),
      until: () => !_shown(RunScreen),
    );
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(await _read(tester, fx, id), const RunGone());
    final summaries = await _ask(tester, () => fx.runs.summaries(fx.unitId));
    expect(summaries, isNotNull);
    expect(summaries!.where((s) => s.head.runId == id), isEmpty);
    expect(alerts.calls, ['cancelAll']);
  });
}
