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

// The buttons of a timed step take no press for ONE second after the button
// drawn at the first place becomes another button (decision D95 (a)). Since
// decision D93 (4) every button of a timer is drawn at the same place, so a
// second touch, or a touch decided just before the end, lands on the button
// that took the place of the first: (1) a double touch on "Stop" ran the
// test again and overwrote the time held (decision D61 (h)); (2) a touch on
// "Stop" just as R35 ends did the same through "Run again"; (3) at the end
// of R37 and R46 it chose "Keep going"; (4) a double touch on "Keep going"
// stopped the timer; (5) a double touch on "Start timer" or "Run again"
// stopped the timer just started.
//
// FIELD-45, REQUIREMENTS.md line 92: "The time a test was really held is
// recorded." A press that the wait refuses records nothing and changes
// nothing that is drawn; the same press after the wait does what its button
// says.
//
// On the run screen of the REAL shipped Sidewinder list as the real runs
// repository gives it (test/ui/run/real_sidewinder_reads.dart), opened by
// its route with a clock that the test moves, on Arnaud's phone (412 x 915,
// decision D86), at 100% and 200% text, as
// test/ui/run/parts/timer_button_place_test.dart does. Every duration is the
// timer's of the view; the wait is the part's own constant
// (TimedStepPart.noPressAfterChange).
//
// TEST FIXTURES, INVENTED: the instants of the clock, the times past a start
// or an end (a third of the duration, three seconds of a slow write, five
// seconds in the background), the failure of the write of an end, and what
// real_sidewinder_reads.dart names as invented.
import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../../data/repositories/runs_repository_support.dart'
    show r35, r37, r46, rowOf;
import '../../../support/fake_runs_repository.dart';
import '../../run_closing/closing_fixtures.dart';
import '../../screen_cases/screen_case.dart' show screenCaseNow;
import '../real_sidewinder_reads.dart';

/// FIELD-45, the sentence these tests hold to.
const String _field45 =
    'FIELD-45, REQUIREMENTS.md line 92: "The time a test was really held is '
    'recorded."';

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp, with a navigation bar of 48.
const Size _phone = Size(412, 915);
const double _bar = 48;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The wait of decision D95 (a), the part's own constant.
const Duration _wait = TimedStepPart.noPressAfterChange;

/// The part of the timer of the row [key].
Finder _part(String key) =>
    find.byWidgetPredicate((w) => w is TimedStepPart && w.part.row.key == key);

/// The widget [widgetKey] in the timer of the row [key].
Finder _inPart(String key, String widgetKey) =>
    find.descendant(of: _part(key), matching: find.byKey(Key(widgetKey)));

/// The buttons of the timer of the row [key], in the order drawn.
Finder _buttons(String key) => find.descendant(
  of: _part(key),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

/// The run screen of the shipped list opened on the timer of one row.
final class _Screen {
  _Screen(this.tester, this.key, this.runs, this.alerts, this.timer);

  final WidgetTester tester;
  final String key;
  final FakeRunsRepository runs;
  final FakeTimerAlerts alerts;
  final TimedRow timer;

  /// The clock the screen is given.
  DateTime clock = screenCaseNow();

  /// The place of the first button, when the row was brought into view.
  late Rect place;

  /// A point inside every button drawn at the first place (each is at
  /// least a touch target high and wide, from the same top left).
  Offset get point => place.topLeft + const Offset(24, 24);

  /// Lets the part draw again, as its ticker does.
  Future<void> frames() async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(TimedStepPart.redrawEvery);
    }
  }

  /// Moves the clock by [by] and lets the part draw again.
  Future<void> advance(Duration by) async {
    clock = clock.add(by);
    await frames();
  }

  /// A touch at the place of the first button.
  Future<void> pressFirst() async {
    await tester.tapAt(point);
    await frames();
  }

  /// What the part draws of its buttons and its status: each button's key,
  /// label, place and whether it takes a press; the status line.
  String drawn() => [
    for (final e in _buttons(key).evaluate())
      '${e.widget.key} '
          '"${[for (final t in find.descendant(of: find.byWidget(e.widget), matching: find.byType(Text)).evaluate()) (t.widget as Text).data].join()}" '
          '${(e.renderObject! as RenderBox).localToGlobal(Offset.zero)} '
          '${(e.renderObject! as RenderBox).size} '
          'pressable ${(e.widget as ButtonStyleButton).onPressed != null}',
    for (final e in _inPart(key, 'timerStatus').evaluate())
      'status "${(e.widget as Text).data}"',
  ].join('\n');

  /// The calls of the runs repository and of the alerts, and what is drawn.
  (List<String>, List<String>, String) get state =>
      ([...runs.calls], [...alerts.calls], drawn());

  /// Nothing happened since [before]: the same calls, the same drawing.
  void unchanged((List<String>, List<String>, String) before, String what) {
    final (runCalls, alertCalls, drawing) = state;
    expect(runCalls, before.$1, reason: '$what: the writes');
    expect(alertCalls, before.$2, reason: '$what: the alerts');
    expect(drawing, before.$3, reason: '$what: what is drawn');
  }

  /// The saves of the timer, in order.
  List<String> get saves => [
    for (final c in runs.calls)
      if (c.startsWith('saveTimer(')) c,
  ];

  /// The first button of the part.
  Finder get first => _buttons(key).first;

  /// The key of the first button.
  Key? get firstKey => tester.widget(first).key;

  /// The first button is at [place], to the pixel (top and left).
  void atPlace(String what) {
    final at = tester.getRect(first);
    expect(at.top, moreOrLessEquals(place.top, epsilon: 0.01), reason: what);
    expect(at.left, moreOrLessEquals(place.left, epsilon: 0.01), reason: what);
  }
}

/// TEST FIXTURE: [base] with its row [key] as [from] reads it; every other
/// field and row is [base]'s.
RunView _withRowOf(RunView base, RunView from, String key) {
  final row = rowOf(from, key);
  final mixed = RunView(
    head: base.head,
    diverName: base.diverName,
    location: base.location,
    buddy: base.buddy,
    notes: base.notes,
    unitCellCount: base.unitCellCount,
    appTextsLanguage: base.appTextsLanguage,
    headers: base.headers,
    sections: [
      for (final s in base.sections)
        RunSectionView(
          id: s.id,
          title: s.title,
          rows: [for (final r in s.rows) r.key == key ? row : r],
        ),
    ],
    unplaced: base.unplaced,
    blockers: base.blockers,
    skippedAtCompletion: base.skippedAtCompletion,
    positiveChecks: base.positiveChecks,
  );
  expect(rowOf(mixed, key), same(row), reason: 'the row $key is replaced');
  return mixed;
}

/// Opens the run screen on [state] of the shipped list, the timer of [key]
/// in view, text at [scale]. With [onlyThisRunning], the run is the one of
/// [RealRunState.ready] with the row [key] of [RealRunState.running]: its
/// timer started a second before the clock of the screen, the others never
/// run (the fake keeps no write, so a start pressed on it is drawn only
/// until a write fails).
Future<_Screen> _open(
  WidgetTester tester,
  String key, {
  double scale = 1,
  RealRunState state = RealRunState.ready,
  bool onlyThisRunning = false,
}) async {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: _bar);
  tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final reads = await realSidewinderReads(tester);
  final read = onlyThisRunning
      ? RunOpened(
          _withRowOf(
            (reads[RealRunState.ready]! as RunOpened).view,
            (reads[RealRunState.running]! as RunOpened).view,
            key,
          ),
        )
      : reads[state]!;
  final view = changedAt(read, screenCaseNow());
  final timer = rowOf(view, key).timed!.timer as TimedRow;
  final runs = FakeRunsRepository()..runs[fixtureRunId] = RunOpened(view);
  final alerts = await startClosing(tester, runs);
  final screen = _Screen(tester, key, runs, alerts, timer);
  unawaited(
    Navigator.of(homeOf(tester)).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => RunRoutes.runScreenOf(
          context,
          const RunRoute(fixtureRunId),
          now: () => screen.clock,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(RunScreen), findsOneWidget);
  await tester.scrollUntilVisible(
    screen.first,
    200,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('runList')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  screen.place = tester.getRect(screen.first);
  return screen;
}

void main() {
  test('the wait of decision D95 (a) is one second', () {
    expect(_wait, const Duration(seconds: 1));
  });

  for (final scale in const [1.0, 2.0]) {
    final pct = (scale * 100).round();
    for (final key in [r35, r37, r46]) {
      testWidgets('$_field45 Decision D95 (a), text at $pct%, the timer of '
          '$key on the real shipped list: after each change of the button '
          'at the first place, a press at that place within one second '
          'writes nothing, asks no alert and changes nothing drawn; the same '
          'press after the second does what the button says. The changes: '
          '(5) "Start timer" to "Stop"; (1) "Stop" to "Run again" by a '
          'touch; (5) "Run again" to "Stop"; at the end, the write of the '
          'end held open (the "saving" button at its place, disabled, '
          'decision D95 (d)), the wait counted from the end of the write: '
          '(2) "Stop" to "Run again" (R35), or (3) "Stop" to "Keep going", '
          '"Run again" held too, then (4) "Keep going" to "Stop" at the same '
          'top (R37, R46)', (tester) async {
        final s = await _open(tester, key, scale: scale);
        expect(s.firstKey, const Key('timerStart'));

        // Drawn for the first time: "Start timer" takes a press at once.
        await s.pressFirst();
        expect(s.saves, hasLength(1));
        expect(s.saves.last, endsWith(', null)'));
        expect(s.alerts.calls.where((c) => c.startsWith('scheduleEnd')), [
          isNotEmpty,
        ]);

        // (5) "Start timer" to "Stop": within the second, nothing.
        expect(s.firstKey, const Key('timerStop'));
        s.atPlace('Stop');
        var before = s.state;
        await s.pressFirst();
        s.unchanged(before, '(5) Start timer to Stop, within the second');
        // A third of the duration later: the press stops it.
        await s.advance(s.timer.length ~/ 3);
        await s.pressFirst();
        expect(s.saves, hasLength(2));
        expect(s.saves.last, isNot(endsWith(', null)')), reason: 'the stop');
        expect(s.alerts.calls.last, startsWith('cancel('));
        final stopSave = s.saves.last;

        // (1) "Stop" to "Run again" by a touch: within the second, the time
        // held is kept.
        expect(s.firstKey, const Key('timerRunAgain'));
        s.atPlace('Run again, after a stop');
        before = s.state;
        await s.pressFirst();
        s.unchanged(before, '(1) Stop to Run again, within the second');
        expect(s.saves.last, stopSave);
        await s.advance(_wait);
        await s.pressFirst();
        expect(s.saves, hasLength(3));
        expect(s.saves.last, endsWith(', null)'), reason: 'run again');

        // (5) "Run again" to "Stop": within the second, nothing.
        expect(s.firstKey, const Key('timerStop'));
        before = s.state;
        await s.pressFirst();
        s.unchanged(before, '(5) Run again to Stop, within the second');

        // The end, its write held open.
        s.runs.holdWrites = Completer<void>();
        await s.advance(s.timer.length);
        expect(s.saves, hasLength(4), reason: 'the end, asked');
        expect(s.saves.last, isNot(endsWith(', null)')));
        final endSave = s.saves.last;
        // Decision D95 (d), review of task G1, "Should" 2: the button is at
        // its place, takes no press, and says that it saves.
        s.atPlace('the saving button');
        expect(tester.widget<ButtonStyleButton>(s.first).onPressed, isNull);
        expect(
          find.descendant(of: s.first, matching: find.text(_en.timerSaving)),
          findsOneWidget,
        );
        before = s.state;
        await s.pressFirst();
        s.unchanged(before, 'while the end is written');
        // A slow write: three seconds, more than the wait.
        await s.advance(const Duration(seconds: 3));
        s.runs.holdWrites!.complete();
        s.runs.holdWrites = null;
        await s.frames();
        if (!s.timer.keepGoingOffered) {
          // (2) "Stop" to "Run again" at the end (R35): right after the
          // write, nothing; the time held is the end.
          expect(s.firstKey, const Key('timerRunAgain'));
          s.atPlace('Run again, at the end');
          before = s.state;
          await s.pressFirst();
          s.unchanged(before, '(2) Stop to Run again at the end');
          expect(s.saves.last, endSave);
          await s.advance(_wait);
          await s.pressFirst();
          expect(s.saves, hasLength(5));
          expect(s.saves.last, endsWith(', null)'), reason: 'a new run');
          return;
        }
        // (3) "Stop" to "Keep going" at the end (R37, R46): right after the
        // write, nothing, on "Keep going" nor on "Run again".
        expect(s.firstKey, const Key('timerKeepGoing'));
        s.atPlace('Keep going, at the end');
        final again = _inPart(key, 'timerRunAgain');
        expect(again, findsOneWidget);
        before = s.state;
        await s.pressFirst();
        s.unchanged(before, '(3) Stop to Keep going at the end');
        await tester.tapAt(tester.getRect(again).center);
        await s.frames();
        s.unchanged(before, '(3) Run again beside Keep going, at the end');
        expect(s.saves.last, endSave);
        await s.advance(_wait);
        await s.pressFirst();
        // "Keep going" chosen: nothing written, "Stop" at the same top.
        expect(s.saves, hasLength(4));
        expect(s.firstKey, const Key('timerStop'));
        s.atPlace('Stop, keeping going (review of task G1, "Should" 1)');
        expect(
          s.drawn(),
          contains(_en.timerKeepingGoing('').trimRight()),
          reason: 'keeping going',
        );
        // (4) "Keep going" to "Stop": within the second, nothing.
        before = s.state;
        await s.pressFirst();
        s.unchanged(before, '(4) Keep going to Stop, within the second');
        await s.advance(_wait);
        await s.pressFirst();
        expect(s.saves, hasLength(5));
        expect(s.saves.last, isNot(endsWith(', null)')), reason: 'the stop');
        expect(s.alerts.calls.last, startsWith('cancel('));
        expect(s.firstKey, const Key('timerRunAgain'));
      });
    }
  }

  for (final key in [r35, r37, r46]) {
    testWidgets('Decision D95 (a), the timer of $key: within the second a '
        'press through the action of a screen reader, or through the '
        'keyboard, does nothing; what a screen reader hears of the button is '
        'the same within the second and after it', (tester) async {
      final handle = tester.ensureSemantics();
      final s = await _open(tester, key);
      await s.pressFirst();
      await s.advance(s.timer.length ~/ 3);
      await s.pressFirst();
      // "Run again" in place of "Stop", within the second.
      expect(s.firstKey, const Key('timerRunAgain'));
      final within = tester.getSemantics(s.first).getSemanticsData();
      final before = s.state;
      tester.semantics.tap(
        find.semantics.byLabel(_en.timerRunAgainOf(_numberOf(tester, key))),
      );
      await s.frames();
      s.unchanged(before, 'the action of a screen reader');
      final focus = Focus.of(
        tester.element(
          find.descendant(of: s.first, matching: find.byType(Text)).first,
        ),
      )..requestFocus();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await s.frames();
      final (calls, alerts, _) = s.state;
      expect(calls, before.$1, reason: 'the keyboard: the writes');
      expect(alerts, before.$2, reason: 'the keyboard: the alerts');
      // After the second: heard the same, and the keyboard runs it again.
      await s.advance(_wait);
      final after = tester.getSemantics(s.first).getSemanticsData();
      expect(within.label, after.label);
      expect(_heard(within), _heard(after));
      expect(within.hasAction(SemanticsAction.tap), isTrue);
      expect(after.hasAction(SemanticsAction.tap), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await s.frames();
      expect(s.saves, hasLength(3));
      expect(s.saves.last, endsWith(', null)'), reason: 'run again');
      // And the action of a screen reader reaches the button after the
      // second: "Stop" stops the timer run again.
      await s.advance(s.timer.length ~/ 3);
      tester.semantics.tap(
        find.semantics.byLabel(_en.timerStopOf(_numberOf(tester, key))),
      );
      await s.frames();
      expect(s.saves, hasLength(4));
      expect(s.saves.last, isNot(endsWith(', null)')), reason: 'the stop');
      handle.dispose();
    });

    for (final state in [RealRunState.stoppedShort, RealRunState.reached]) {
      testWidgets('Decision D95 (a), the timer of $key: a part drawn for the '
          'first time on a timer that is ${state.name} (the run opened, the '
          'row scrolled into view) has no wait: its first button takes a '
          'press at once', (tester) async {
        final s = await _open(tester, key, state: state);
        final first = s.firstKey;
        expect(
          first,
          state == RealRunState.reached && s.timer.keepGoingOffered
              ? const Key('timerKeepGoing')
              : const Key('timerRunAgain'),
        );
        await s.pressFirst();
        if (first == const Key('timerKeepGoing')) {
          expect(s.firstKey, const Key('timerStop'), reason: 'kept going');
          expect(s.saves, isEmpty);
        } else {
          expect(s.saves, hasLength(1));
          expect(s.saves.last, endsWith(', null)'), reason: 'run again');
        }
      });
    }

    testWidgets('Decision D95 (a), the timer of $key: a clock that moves BACK '
        'during the wait ends it: the button takes a press', (tester) async {
      final s = await _open(tester, key);
      await s.pressFirst();
      await s.advance(s.timer.length ~/ 3);
      await s.pressFirst();
      expect(s.firstKey, const Key('timerRunAgain'));
      expect(s.saves, hasLength(2));
      // INVENTED: the clock set back two seconds.
      s.clock = s.clock.subtract(const Duration(seconds: 2));
      await s.pressFirst();
      expect(s.saves, hasLength(3));
      expect(s.saves.last, endsWith(', null)'), reason: 'run again');
    });

    testWidgets('Decision D95 (a), the timer of $key: brought back to the '
        'front after the timer ended in the background, the button that '
        'changed meanwhile waits its second from the return', (tester) async {
      final s = await _open(tester, key);
      await s.pressFirst();
      await s.advance(_wait);
      expect(s.firstKey, const Key('timerStop'));
      for (final away in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(away);
      }
      await tester.pump();
      // INVENTED: five seconds past the end, in the background.
      s.clock = s.clock.add(s.timer.length + const Duration(seconds: 5));
      await tester.pump(s.timer.length);
      for (final back in const [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(back);
      }
      await s.frames();
      expect(s.saves, hasLength(2), reason: 'the end, written');
      final endSave = s.saves.last;
      expect(
        s.firstKey,
        s.timer.keepGoingOffered
            ? const Key('timerKeepGoing')
            : const Key('timerRunAgain'),
      );
      final before = s.state;
      await s.pressFirst();
      s.unchanged(before, 'back in front, within the second');
      expect(s.saves.last, endSave);
      await s.advance(_wait);
      await s.pressFirst();
      if (s.timer.keepGoingOffered) {
        expect(s.firstKey, const Key('timerStop'), reason: 'kept going');
      } else {
        expect(s.saves, hasLength(3));
        expect(s.saves.last, endsWith(', null)'), reason: 'run again');
      }
    });

    testWidgets('Decision D95 (d) (review of task G1, "Should" 2): the end '
        'reached while the write of the start still runs: the button is at '
        'its place, takes no press and says that it saves; the line of the '
        'end never takes its place', (tester) async {
      final s = await _open(tester, key);
      s.runs.holdWrites = Completer<void>();
      await s.pressFirst();
      expect(s.saves, hasLength(1));
      await s.advance(s.timer.length + const Duration(seconds: 1));
      // While its write runs the part does not tick: a new read of the run
      // (a change elsewhere in it) draws it again, past its end.
      s.runs.emit(DataChange({DataArea.runContent}));
      await s.frames();
      expect(s.saves, hasLength(1), reason: 'the start still written');
      expect(
        tester.widget<Text>(_inPart(key, 'timerStatus')).data,
        _en.timerReached(_clockOf(s.timer.length)),
        reason: 'drawn past its end',
      );
      s.atPlace('the saving button, at the end');
      expect(tester.widget<ButtonStyleButton>(s.first).onPressed, isNull);
      expect(
        find.descendant(of: s.first, matching: find.text(_en.timerSaving)),
        findsOneWidget,
      );
      expect(
        tester.getRect(_inPart(key, 'timerStatus')).top,
        greaterThan(s.place.bottom - 0.01),
        reason: 'the line of the end under the button',
      );
      s.runs.holdWrites!.complete();
      s.runs.holdWrites = null;
      await s.frames();
    });

    testWidgets('$_field45 Decision D97 (b) (review of round K11, "Should be '
        'corrected" 2), the timer of $key: the write of its END fails; "Run '
        'again" takes the place of "Stop", drawn as usual; a press at that '
        'place within the second writes nothing, asks no alert and changes '
        'nothing drawn, also one redraw before the second ends; the same '
        'press at the end of the second starts the test again (decision D98 '
        '(b) (1): the length of the wait)', (tester) async {
      // The timer of the row running as the real repository reads it: the
      // fake keeps no write, so a start pressed here would be drawn only
      // until the write of the end fails, then as the view's "not run".
      final s = await _open(tester, key, onlyThisRunning: true);
      expect(s.firstKey, const Key('timerStop'));
      await s.advance(_wait);
      // INVENTED: the save of the end fails.
      s.runs.failures[FakeRunWrite.saveTimer] = StateError(
        'INVENTED: the write of the end fails',
      );
      await s.advance(s.timer.length);
      expect(s.saves, hasLength(1), reason: 'the end, asked once');
      expect(s.saves.last, contains(key));
      expect(s.saves.last, isNot(endsWith(', null)')), reason: 'the end');
      final endSave = s.saves.last;
      expect(_inPart(key, 'timerWriteFailed'), findsOneWidget);
      expect(s.firstKey, const Key('timerRunAgain'));
      s.atPlace('Run again, after a failed end');
      expect(
        tester.widget<ButtonStyleButton>(s.first).onPressed,
        isNotNull,
        reason: 'drawn as usual during the wait (decision D95 (a))',
      );
      // The failure clears: what a press does is then kept.
      s.runs.failures.remove(FakeRunWrite.saveTimer);
      final before = s.state;
      await s.pressFirst();
      s.unchanged(before, 'Stop to Run again after a failed end');
      expect(s.saves.last, endSave);
      // THE LENGTH of the wait (decision D98 (b) (1); review of round K12,
      // "Should be corrected" 1): one redraw before the second ends, still
      // inside it, a press does nothing; at the second itself it is taken.
      await s.advance(_wait - TimedStepPart.redrawEvery);
      await s.pressFirst();
      s.unchanged(before, 'one redraw before the second ends');
      expect(s.saves.last, endSave);
      await s.advance(TimedStepPart.redrawEvery);
      await s.pressFirst();
      expect(s.saves, hasLength(2));
      expect(s.saves.last, contains(key));
      expect(s.saves.last, endsWith(', null)'), reason: 'a new run');
      expect(s.firstKey, const Key('timerStop'));
    });
  }
}

/// What a screen reader is told of a button, its focus aside: its label,
/// whether it is a button, enabled, and takes a touch.
String _heard(SemanticsData data) =>
    '${data.label} '
    // ignore: deprecated_member_use
    'button ${data.hasFlag(SemanticsFlag.isButton)} '
    // ignore: deprecated_member_use
    'enabled ${data.hasFlag(SemanticsFlag.hasEnabledState)} '
    // ignore: deprecated_member_use
    '${data.hasFlag(SemanticsFlag.isEnabled)} '
    'tap ${data.hasAction(SemanticsAction.tap)}';

/// [time] as the timer writes it, "m:ss" (every shipped duration is under
/// an hour).
String _clockOf(Duration time) =>
    '${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}';

/// The number of the row [key] as the screen shows it.
int _numberOf(WidgetTester tester, String key) =>
    tester.widget<TimedStepPart>(_part(key)).part.row.number!;
