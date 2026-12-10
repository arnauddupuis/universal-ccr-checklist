// The offer to redo the positive check on the run screen (decision D86 (b)),
// on the REAL shipped Sidewinder list as the real runs repository gives it
// (test/ui/run/real_sidewinder_reads.dart), with a controlled clock: the
// clock the screen gives its timers (RunScreen.now), which the route passes
// on (RunRoutes.runScreenOf).
//
// REQUIREMENTS.md, line 169: "When a checklist is reopened after a long
// pause, the earlier ticks stay as they are, and it reopens where it was
// left. We can offer to redo the positive check (the negative one is going
// to be false, because the unit is still full of oxygen). The offer appears
// after 6 hours by default (or else we might bug the cave divers, who often
// have a long walk to their dive site), on every checklist that has a
// positive check." The plan, P29: "The 6 hours of the offer to redo the
// positive check count from the last change made in the checklist."
//
// The positive check of the shipped list is its row R37
// (docs/content/sidewinder.md: "Text: "Perform positive check. Check that
// cells maintain above 1.00"", "Role: positive check"). The delay is read
// from the shipped cell types file (general rule GR3), never written here.
//
// Decision D87 (1): whatever makes the box go, what is on the screen stays
// where it is (a row touched, a field typed in), to the pixel; while a field
// of the run has the focus, a change typed there leaves the box until the
// field loses the focus. D87 (2): "Go to the positive check" brings the
// WHOLE row into view (its text, its box, its timer and its button), or, for
// a row taller than the list, its top at the top of the list.
//
// TEST FIXTURES, INVENTED: the instants of the clock (the last change of
// the run plus or minus a second), the name and the reading typed, the
// INVENTED list with no positive check (test/ui/run/run_fixtures.dart), the
// distance of the scroll, and what real_sidewinder_reads.dart names as
// invented.
import 'dart:async';

import 'package:flutter/rendering.dart'
    show DebugSemanticsDumpOrder, SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart' show RunRow;
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../data/repositories/runs_repository_support.dart'
    show RunsFixture, r35, rowOf;
import '../../rules/support/shipped.dart';
import '../../support/fake_runs_repository.dart';
import '../run_closing/closing_fixtures.dart';
import 'join_fixtures.dart' show comeBack, goAway;
import 'real_sidewinder_reads.dart';

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp, with a navigation bar of 48.
const Size _phone = Size(412, 915);
const double _bar = 48;

/// The row of the positive check of the shipped Sidewinder list.
const String _r37 = 'sidewinder.R37';

final Finder _box = find.byKey(const Key('redoOffer'));
final Finder _go = find.byKey(const Key('redoGo'));
final Finder _notNow = find.byKey(const Key('redoNotNow'));

/// The delay of the shipped cell types file, as the rule reads it.
RedoDelay _shippedDelay() =>
    (readRedoOfferDelay(shippedCellTypes()) as RuleUsable<RedoDelay>).value;

/// The sentence of the box, in English, with the delay of the shipped file.
String _sentence(AppLocalizations texts) =>
    texts.redoOffer(texts.redoHours(_shippedDelay().number.toString()));

final Finder _list = find.byKey(const Key('runList'));

/// The whole row [key] of the list: its text, its box, its parts.
Finder _row(String key) =>
    find.byWidgetPredicate((w) => w is RunRow && w.row.key == key);

/// The widget [widgetKey] in the row [key].
Finder _inRow(String key, Key widgetKey) =>
    find.descendant(of: _row(key), matching: find.byKey(widgetKey));

/// The band that a box gone left at the top of the list (decision D87 (1)
/// (iii)).
final Finder _band = find.byKey(const Key('runOfferBand'));

/// [actual] is where [expected] was, to the pixel.
void _samePlace(Rect actual, Rect expected, String what) {
  expect(
    actual.top,
    moreOrLessEquals(expected.top, epsilon: 0.01),
    reason: '$what: $actual, was $expected',
  );
  expect(
    actual.left,
    moreOrLessEquals(expected.left, epsilon: 0.01),
    reason: '$what: $actual, was $expected',
  );
}

/// What the list shows: the list, above the navigation bar.
Rect _shown(WidgetTester tester) {
  final list = tester.getRect(_list);
  final end = _phone.height - _bar;
  return list.bottom <= end
      ? list
      : Rect.fromLTRB(list.left, list.top, list.right, end);
}

/// [inner] is whole inside [outer].
void _inside(Rect inner, Rect outer, String what) {
  expect(inner.top, greaterThanOrEqualTo(outer.top - 0.01), reason: what);
  expect(inner.bottom, lessThanOrEqualTo(outer.bottom + 0.01), reason: what);
}

/// After "Go to the positive check": the WHOLE row [key] is in what the
/// list shows (its text, its box, and its timer part with its [button]),
/// or, when the row is taller than what the list shows, its top is at the
/// top of the list (decision D87 (2)). Returns whether it was whole.
bool _rowBroughtIntoView(WidgetTester tester, String key, Key button) {
  final row = tester.getRect(_row(key));
  final shown = _shown(tester);
  if (row.height <= shown.height) {
    _inside(row, shown, 'the row $key: $row in $shown');
    _inside(
      tester.getRect(find.byKey(ValueKey('runBox.$key'))),
      shown,
      'the box of $key',
    );
    final part = find.descendant(
      of: _row(key),
      matching: find.byType(TimedStepPart),
    );
    expect(part, findsOneWidget);
    _inside(tester.getRect(part), shown, 'the timer part of $key');
    _inside(
      tester.getRect(_inRow(key, button)),
      shown,
      'the button $button of $key',
    );
    return true;
  }
  expect(
    row.top,
    moreOrLessEquals(shown.top, epsilon: 0.01),
    reason: 'the row $key, taller than the list: its top at the top: $row',
  );
  return false;
}

/// Frames a tenth of a second apart: a running timer redraws for ever.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The frames until a change of the focus is applied (in a microtask) and
/// what the screen does on it is drawn.
Future<void> _focusApplied(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

/// The frames until the screen has read the run again after a change of
/// the data (the read is asynchronous), with no frame of time in between:
/// a running timer redraws for ever.
Future<void> _readAgain(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
}

/// The text at [scale] for the rest of the test.
void _textAt(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The run screen of the run [fixtureRunId] on the clock [now], as the
/// route builds it.
class _Harness {
  _Harness(this.tester, this.runs, this.now);

  final WidgetTester tester;
  final FakeRunsRepository runs;
  final DateTime Function() now;

  Future<void> open() async {
    unawaited(
      Navigator.of(homeOf(tester)).push<void>(
        MaterialPageRoute<void>(
          builder: (context) => RunRoutes.runScreenOf(
            context,
            const RunRoute(fixtureRunId),
            now: now,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsOneWidget);
  }

  /// Leaves the screen of the run, back to the home screen.
  Future<void> leave() async {
    Navigator.of(tester.element(find.byType(RunScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsNothing);
  }
}

void main() {
  late RunView view;
  late FakeRunsRepository runs;
  late DateTime clock;
  late Duration delay;

  DateTime now() => clock;

  Future<_Harness> start(
    WidgetTester tester, {
    RealRunState state = RealRunState.ready,
    RunView? given,
  }) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: _bar);
    tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
    addTearDown(tester.view.reset);
    final reads = await realSidewinderReads(tester);
    view = given ?? (reads[state]! as RunOpened).view;
    runs = fakeRunsWith(view);
    delay = _shippedDelay().length;
    await startClosing(tester, runs);
    return _Harness(tester, runs, now);
  }

  testWidgets('CHK-30: the real repository gives the view of the shipped '
      'list its one row of the positive check, R37, with the delay of the '
      'shipped cell types file ("on every checklist that has a positive '
      'check", REQUIREMENTS.md, line 169)', (tester) async {
    await start(tester);
    expect(view.positiveChecks, [
      PositiveCheckRow(
        stepKey: _r37,
        delay: readRedoOfferDelay(shippedCellTypes()),
      ),
    ]);
  });

  testWidgets('CHK-29 "The offer appears after 6 hours by default": opened '
      'one second under the delay after the last change, no box', (
    tester,
  ) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(delay - const Duration(seconds: 1));
    await h.open();
    expect(_box, findsNothing);
  });

  testWidgets('CHK-28 "We can offer to redo the positive check" and CHK-29: '
      'opened at the delay exactly, the box, its sentence with the delay of '
      'the file and its two buttons, at the top of the list, in view', (
    tester,
  ) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(delay);
    await h.open();
    expect(_box, findsOneWidget);
    expect(find.text(_sentence(en)), findsOneWidget);
    expect(
      find.descendant(of: _box, matching: find.text(en.redoGoToCheck)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _box, matching: find.text(en.redoNotNow)),
      findsOneWidget,
    );
    // Above the list, under the progress: in view whatever the place the
    // run reopens at.
    final box = tester.getRect(_box);
    final list = tester.getRect(find.byKey(const Key('runList')));
    expect(box.bottom, lessThanOrEqualTo(list.top));
    expect(
      box.top,
      greaterThanOrEqualTo(
        tester.getRect(find.byKey(const Key('runProgress'))).bottom,
      ),
    );
    // Nothing was saved by the offer.
    expect(runs.calls, isEmpty);
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('decision D87 (2), text at ${(scale * 100).round()}%: "Go '
        'to the positive check" brings the WHOLE row R37 into view (its '
        'text, its box, its timer part and its "Start timer"), or its top at '
        'the top of the list when it is taller than the list; the box goes, '
        'and nothing was saved: no tick, no state, no value, no time held '
        '(line 169: "the earlier ticks stay as they are")', (tester) async {
      _textAt(tester, scale);
      final h = await start(tester);
      clock = view.head.lastChangedAt.add(delay * 2);
      await h.open();
      expect(_box, findsOneWidget);
      await tester.tap(_go);
      await tester.pumpAndSettle();
      final whole = _rowBroughtIntoView(tester, _r37, const Key('timerStart'));
      // At 100% the row fits in the list, so the whole row is what is
      // proven; at 200% on this phone it is taller than the list.
      expect(whole, scale == 1.0, reason: 'the branch this scale proves');
      expect(_box, findsNothing);
      expect(runs.calls, isEmpty);
    });
  }

  testWidgets('decision D61 (h), "running a timer again overwrites its time '
      'held": the row of the positive check, already PASSED and its timer run '
      'to its end, is brought into view by "Go to the positive check" with '
      '"Run again" offered; nothing is saved', (tester) async {
    // The run read by the REAL repository: R37 passed, its timer started
    // twice its duration before its end was written (INVENTED instants).
    final read = (await tester.runAsync(() async {
      final fx = await RunsFixture.open();
      final id = await fx.start();
      final timer = rowOf(await fx.view(id), _r37).timed!.timer as TimedRow;
      final started = DateTime.utc(2026, 12, 6, 7);
      final ended = settleTimer(
        timer,
        startTimer(timer, TimerRecord.none, started)!,
        started.add(timer.length * 2),
      )!;
      expect(
        await fx.runs.saveTimer(
          id,
          _r37,
          startedAt: ended.startedAt!,
          held: ended.held,
        ),
        const Saved(),
      );
      expect(
        await fx.runs.saveStepState(id, _r37, AnswerState.passed),
        const Saved(),
      );
      return RunOpened(await fx.view(id));
    }))!;
    final passed = read.view;
    expect(rowOf(passed, _r37).step!.state, AnswerState.passed);
    expect(rowOf(passed, _r37).timed!.record.held, isNotNull);
    final h = await start(tester, given: passed);
    clock = passed.head.lastChangedAt.add(delay);
    await h.open();
    await tester.tap(_go);
    await tester.pumpAndSettle();
    expect(_rowBroughtIntoView(tester, _r37, const Key('timerRunAgain')), true);
    final part = find.byWidgetPredicate(
      (w) => w is TimedStepPart && w.part.row.key == _r37,
    );
    expect(part, findsOneWidget);
    expect(
      find.descendant(
        of: part,
        matching: find.byKey(const Key('timerRunAgain')),
      ),
      findsOneWidget,
    );
    expect(runs.calls, isEmpty);
  });

  testWidgets('"Not now": the box goes, nothing is saved, and it is back '
      'when the screen of the run is opened again', (tester) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(delay);
    await h.open();
    await tester.tap(_notNow);
    await tester.pumpAndSettle();
    expect(_box, findsNothing);
    expect(runs.calls, isEmpty);
    // Not by a return of the application to the front.
    await goAway(tester);
    await comeBack(tester);
    await tester.pumpAndSettle();
    expect(_box, findsNothing);
    await h.leave();
    await h.open();
    expect(_box, findsOneWidget);
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('decision D87 (1), text at ${(scale * 100).round()}%: a '
        'tick of the first step with the box shown: the box goes at once '
        '(a change of the checklist) and the row of the tick stays at the '
        'same place, to the pixel', (tester) async {
      _textAt(tester, scale);
      final h = await start(tester);
      clock = view.head.lastChangedAt.add(delay);
      await h.open();
      expect(_box, findsOneWidget);
      // The first step of the list: its box passes it.
      final first = view.rows.firstWhere((r) => r.step != null).key;
      final tick = find.byKey(ValueKey('runBox.$first'));
      await tester.ensureVisible(tick);
      await tester.pumpAndSettle();
      expect(_box, findsOneWidget);
      final before = tester.getRect(_row(first));
      await tester.tap(tick);
      await tester.pump();
      expect(runs.calls, isNotEmpty);
      expect(_box, findsNothing);
      _samePlace(tester.getRect(_row(first)), before, 'the row ticked');
      await tester.pumpAndSettle();
      _samePlace(tester.getRect(_row(first)), before, 'the row ticked');
    });

    testWidgets('decision D87 (1), text at ${(scale * 100).round()}%: the '
        'timer of R35 started with the box shown: the box goes at once, and '
        'the row of the timer and its "Stop" stay at the same place, to the '
        'pixel', (tester) async {
      _textAt(tester, scale);
      // The run as the REAL repository reads it, before and after its
      // timer is started at the instant of the screen.
      late RunsFixture fx;
      late int id;
      final ready = (await tester.runAsync(() async {
        fx = await RunsFixture.open();
        id = await fx.start();
        return fx.view(id);
      }))!;
      final h = await start(tester, given: ready);
      clock = ready.head.lastChangedAt.add(delay);
      await h.open();
      expect(_box, findsOneWidget);
      final startButton = _inRow(r35, const Key('timerStart'));
      await tester.ensureVisible(startButton);
      await tester.pumpAndSettle();
      expect(_box, findsOneWidget);
      final row = tester.getRect(_row(r35));
      await tester.tap(startButton);
      await _frames(tester);
      expect(runs.calls.where((c) => c.startsWith('saveTimer(')), hasLength(1));
      final stop = _inRow(r35, const Key('timerStop'));
      expect(stop, findsOneWidget);
      final stopAt = tester.getRect(stop);
      // The save comes back as a read of the run with the timer started.
      final started = (await tester.runAsync(() async {
        final timer = rowOf(ready, r35).timed!.timer as TimedRow;
        final record = startTimer(timer, TimerRecord.none, clock)!;
        expect(
          await fx.runs.saveTimer(
            id,
            r35,
            startedAt: record.startedAt!,
            held: record.held,
          ),
          const Saved(),
        );
        return fx.view(id);
      }))!;
      runs.runs[fixtureRunId] = RunOpened(started);
      runs.emit(DataChange(const {DataArea.runs}));
      await _readAgain(tester);
      expect(_box, findsNothing);
      _samePlace(tester.getRect(_row(r35)), row, 'the row of the timer');
      _samePlace(tester.getRect(stop), stopAt, 'its "Stop"');
      await _frames(tester);
      _samePlace(tester.getRect(_row(r35)), row, 'the row of the timer');
      _samePlace(tester.getRect(stop), stopAt, 'its "Stop"');
    });

    testWidgets('decision D87 (1) (ii) and (iii), text at '
        '${(scale * 100).round()}%: typed in the first field of the header, '
        'at the top of the list, with the box shown: while the field has '
        'the focus, the box stays and the field does not move; when the '
        'focus leaves, the box goes and the field is at the same place (a '
        'band holds the place the list cannot scroll back); a scroll of the '
        'diver then takes the band back without moving anything', (
      tester,
    ) async {
      _textAt(tester, scale);
      final h = await start(tester);
      clock = view.head.lastChangedAt.add(delay);
      await h.open();
      expect(_box, findsOneWidget);
      final field = find
          .descendant(of: _list, matching: find.byType(TextField))
          .first;
      await tester.tap(field);
      await tester.pumpAndSettle();
      final at = tester.getRect(field);
      expect(at.top, lessThan(_shown(tester).bottom), reason: 'in view');
      await tester.enterText(field, 'Invented A');
      await tester.pump();
      expect(_box, findsOneWidget);
      _samePlace(tester.getRect(field), at, 'the field typed in');
      await tester.enterText(field, 'Invented AB');
      await tester.pumpAndSettle();
      expect(runs.calls, isNotEmpty, reason: 'every change is saved');
      expect(_box, findsOneWidget);
      _samePlace(tester.getRect(field), at, 'the field typed in');
      // The focus leaves the field.
      FocusManager.instance.primaryFocus!.unfocus();
      await _focusApplied(tester);
      expect(_box, findsNothing);
      _samePlace(tester.getRect(field), at, 'the field left');
      expect(_band, findsOneWidget, reason: 'the list was at its top');
      await tester.pumpAndSettle();
      _samePlace(tester.getRect(field), at, 'the field left');
      // A slow scroll of the diver, with no fling: when it ends, the band
      // is taken back by what it scrolled, and nothing moves then.
      final band = tester.getSize(_band).height;
      final gesture = await tester.startGesture(tester.getCenter(_list));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump(const Duration(milliseconds: 500));
      final scrolled = tester.getRect(field);
      expect(scrolled.top, lessThan(at.top), reason: 'the list scrolled');
      await gesture.up();
      await tester.pumpAndSettle();
      _samePlace(tester.getRect(field), scrolled, 'the field after the scroll');
      final left = _band.evaluate().isEmpty
          ? 0.0
          : tester.getSize(_band).height;
      expect(left, lessThan(band), reason: 'the band was taken back');
    });

    testWidgets('decision D87 (1), text at ${(scale * 100).round()}%: a '
        'value typed in the header, then a tick while that field still has '
        'the focus: the tick is a touch, and the box goes at once, the row '
        'ticked at the same place', (tester) async {
      _textAt(tester, scale);
      final h = await start(tester);
      clock = view.head.lastChangedAt.add(delay);
      await h.open();
      final field = find
          .descendant(of: _list, matching: find.byType(TextField))
          .first;
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, 'Invented name');
      await tester.pumpAndSettle();
      expect(_box, findsOneWidget);
      final first = view.rows.firstWhere((r) => r.step != null).key;
      final tick = find.byKey(ValueKey('runBox.$first'));
      await tester.ensureVisible(tick);
      await tester.pumpAndSettle();
      expect(_box, findsOneWidget);
      final before = tester.getRect(_row(first));
      await tester.tap(tick);
      await tester.pump();
      expect(
        runs.calls.where((c) => c.startsWith('saveStepState(')),
        hasLength(1),
      );
      expect(_box, findsNothing);
      _samePlace(tester.getRect(_row(first)), before, 'the row ticked');
    });

    testWidgets('text at ${(scale * 100).round()}%: a reading typed in the '
        'worksheet far down the list: the box stays while the field has the '
        'focus, then goes when the focus leaves, and the field the diver '
        'typed in does not move on the screen (decision D87 (1) (ii))', (
      tester,
    ) async {
      _textAt(tester, scale);
      final h = await start(tester);
      clock = view.head.lastChangedAt.add(delay);
      await h.open();
      expect(_box, findsOneWidget);
      final sheet = find.byKey(
        const ValueKey('worksheet:sidewinder.R42:sidewinder.W1'),
      );
      final field = find
          .descendant(of: sheet, matching: find.byType(TextField))
          .first;
      await tester.scrollUntilVisible(
        field,
        300,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('runList')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      final before = tester.getRect(field);
      expect(_box, findsOneWidget);
      await tester.enterText(field, '47');
      await tester.pumpAndSettle();
      expect(runs.calls, isNotEmpty);
      expect(_box, findsOneWidget);
      _samePlace(tester.getRect(field), before, 'the field typed in');
      FocusManager.instance.primaryFocus!.unfocus();
      await _focusApplied(tester);
      expect(_box, findsNothing);
      _samePlace(tester.getRect(field), before, 'the field left');
      await tester.pumpAndSettle();
      _samePlace(tester.getRect(field), before, 'the field left');
    });
  }

  testWidgets('a timer started (the run read again with the timers '
      'running): the box goes', (tester) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(delay);
    await h.open();
    expect(_box, findsOneWidget);
    final reads = await realSidewinderReads(tester);
    runs.runs[fixtureRunId] = reads[RealRunState.running]!;
    runs.emit(DataChange(const {DataArea.runs}));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_box, findsNothing);
  });

  testWidgets('the application left and brought back after the delay, with '
      'the screen open: the box', (tester) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(const Duration(seconds: 1));
    await h.open();
    expect(_box, findsNothing);
    await goAway(tester);
    clock = view.head.lastChangedAt.add(delay);
    await comeBack(tester);
    await tester.pumpAndSettle();
    expect(_box, findsOneWidget);
    expect(runs.calls, isEmpty);
  });

  testWidgets('brought back under the delay: no box', (tester) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt;
    await h.open();
    await goAway(tester);
    clock = view.head.lastChangedAt.add(delay - const Duration(seconds: 1));
    await comeBack(tester);
    await tester.pumpAndSettle();
    expect(_box, findsNothing);
  });

  testWidgets('the screen left open across the delay, with no return to the '
      'front: no box appears by itself', (tester) async {
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(const Duration(seconds: 1));
    await h.open();
    clock = view.head.lastChangedAt.add(delay * 2);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    // A read of the run that comes back (a change elsewhere) asks nothing.
    runs.emit(DataChange(const {DataArea.runs}));
    await tester.pumpAndSettle();
    expect(_box, findsNothing);
  });

  testWidgets('CHK-30, an INVENTED list with no positive check: never a box, '
      'long after the delay', (tester) async {
    final invented = sidewinderShapedView();
    expect(invented.positiveChecks, isEmpty);
    final h = await start(tester, given: invented);
    clock = invented.head.lastChangedAt.add(const Duration(days: 400));
    await h.open();
    expect(_box, findsNothing);
    await goAway(tester);
    await comeBack(tester);
    await tester.pumpAndSettle();
    expect(_box, findsNothing);
  });

  testWidgets('in a record (a closed run, read only): never a box', (
    tester,
  ) async {
    final h = await start(tester);
    expect(await runs.abort(fixtureRunId, reason: null), isA<RunAborted>());
    runs.calls.clear();
    final closed = (runs.runs[fixtureRunId]! as RunOpened).view;
    expect(closed.head.state, RunState.aborted);
    expect(closed.positiveChecks, view.positiveChecks);
    clock = view.head.lastChangedAt.add(delay * 2);
    await h.open();
    expect(find.text(en.runClosedAborted), findsOneWidget);
    expect(_box, findsNothing);
  });

  testWidgets('what a screen reader hears: the sentence once, as the box '
      'appears (a live region), then its two buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    final h = await start(tester);
    clock = view.head.lastChangedAt.add(delay);
    await h.open();
    final node = tester.getSemantics(_box);
    expect(node, isSemantics(isLiveRegion: true));
    final heard = <SemanticsNode>[];
    void visit(SemanticsNode n) {
      if (n.getSemanticsData().label.isNotEmpty) heard.add(n);
      for (final child in n.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      )) {
        visit(child);
      }
    }

    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child);
    }
    expect(heard.map((n) => n.getSemanticsData().label), [
      _sentence(en),
      en.redoGoToCheck,
      en.redoNotNow,
    ]);
    expect(heard[0], isNot(isSemantics(isButton: true)));
    expect(heard[1], isSemantics(isButton: true, hasTapAction: true));
    expect(heard[2], isSemantics(isButton: true, hasTapAction: true));
    // The sentence is said once in the whole screen.
    expect(find.bySemanticsLabel(_sentence(en)), findsOneWidget);
    semantics.dispose();
  });
}
