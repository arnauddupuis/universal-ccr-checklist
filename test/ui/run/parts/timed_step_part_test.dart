// The timer of a timed step (lib/ui/run/parts/timed_step_part.dart), drawn
// alone in a run screen in miniature (PartHost) over the fake of the runs
// repository, with a clock that the test advances.
//
// The three timed rows of the shipped Sidewinder list (R35, the negative
// check, a maximum; R37, the positive check, the default with "keep going";
// R46, the pre-breathe, a minimum with "keep going"), each as the view
// carries it: the timer built by the model's own function on the shipped
// row (`rowTimerOf`), the judgement given by the rules (`judgeRun`). Every
// duration, kind and time held expected here is read from that timer or
// computed by the model's functions; the instants and the times past a start
// are INVENTED fixtures. The Sidewinder sheet is a DRAFT, not validated.
//
// The timer model is proven by test/timers/ (as model logic); what is proven
// HERE is what the screen does with it: it shows the duration and offers a
// button (FIELD-09), never offers "keep going" on a maximum (FIELD-41),
// records the time held at a stop and at the end through the saves of the
// run (FIELD-45), keeps the timer of the pre-breathe (FIELD-11), and shows
// the end (FIELD-42, its first part).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/numbers/decimal_formatter.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show DurationKind, DurationUnit;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../support/fake_runs_repository.dart';
import '../../../support/units_fixtures.dart' show readLabels;
import 'support/parts_fixtures.dart';

// FIELD-09
final field09 = quoteOf(
  'L91: "the application shows the duration of the test and offers a button '
  'to run a timer if the user wants to."',
);
// FIELD-41
final field41 = quoteOf(
  'L91: "Where a duration is a maximum, the possibility to keep going is not '
  'offered."',
);
// FIELD-45
final field45 = quoteOf('L92: "The time a test was really held is recorded."');
// FIELD-42, its first part only: the application shows the end. The
// vibration and the sound are the alerts of the phone (task A).
final field42 = quoteOf('L92: "the application shows it"');
// FIELD-11
final field11 = quoteOf('L93: "the step and its timer are kept."');
// Not a requirement of M6: why the end of a timer never ticks the step
// (map of M6, P16).
final everyStepIsATick = quoteOf(
  'L98: "No one checks if you wrongfully tick a box on a paper checklist '
  'either: that is the diver\'s responsibility."',
);

/// TEST FIXTURE, INVENTED: a time past the start, below every shipped
/// duration.
const Duration _partWay = Duration(seconds: 23, milliseconds: 457);

/// TEST FIXTURE, INVENTED: how long the diver keeps going past the end.
const Duration _keptPast = Duration(seconds: 9, milliseconds: 120);

/// TEST FIXTURE, INVENTED: a time past the end before the diver looks.
const Duration _pastTheEnd = Duration(seconds: 4);

/// One timed row of the shipped list, under test.
final class _Row {
  _Row(this.shipped, this.id)
    : timer = shipped.timerOf(id) as TimedRow,
      number = shipped.numberOf(id);

  final Shipped shipped;
  final String id;
  final TimedRow timer;
  final int number;

  final FakeRunsRepository repository = FakeRunsRepository();
  late final RepositoryWrites writes = RepositoryWrites(repository);
  final FixtureClock clock = FixtureClock(t0);
  FakeTimerAlerts alerts = FakeTimerAlerts();
  final RunKeepGoing keepGoing = RunKeepGoing();
  final FixtureNumberField field = FixtureNumberField();
  bool readOnly = false;

  /// The run reads with the timer of this row holding [record].
  void view(TimerRecord record) {
    repository.runs[fixtureRunId] = RunOpened(
      shipped.runView([
        shipped.rowView(id, timed: shipped.timedView(id, record)),
      ]),
    );
  }

  /// The view carries the last save, as the database would once it is
  /// kept, and the screen reads it again.
  Future<void> playBack(WidgetTester tester) async {
    view(writes.asked.last.$2);
    repository.emit(DataChange({DataArea.runContent}));
    await tester.pump();
    await tester.pump();
  }

  Future<void> open(WidgetTester tester, {TimerRecord? record}) async {
    view(record ?? TimerRecord.none);
    await tester.pumpWidget(
      inApp(
        PartHost(
          repository: repository,
          rowKey: id,
          build: (context, run, row) => TimedStepPart(
            part: RunPartContext(
              run: run,
              row: row,
              writes: writes,
              numberField: field.build,
              readOnly: readOnly,
              keepGoing: keepGoing,
            ),
            timed: row.timed!,
            now: clock.now,
            alerts: alerts,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  /// Moves the clock by [by] and lets the part draw again.
  Future<void> advance(WidgetTester tester, Duration by) async {
    clock.advance(by);
    await tester.pump(TimedStepPart.redrawEvery);
    await tester.pump();
  }

  /// Touches the button [key] and lets its write end.
  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pump();
    await tester.pump();
  }

  /// The duration of the timer in words, from the model's timer.
  String get durationWords {
    final n = formatDecimal(
      timer.duration.number,
      decimalMark: '.',
      decimals: timer.duration.number.scale,
      display: DecimalDisplay.exact,
    );
    return switch (timer.duration.unit) {
      DurationUnit.seconds => en.timerSeconds(n),
      DurationUnit.minutes => en.timerMinutes(n),
    };
  }

  /// The duration and its kind, as the part must say it.
  String get durationLine => timer.duration.kind == DurationKind.maximum
      ? en.timerDurationMaximum(durationWords)
      : en.timerDurationMinimum(durationWords);

  /// The records saved with a time held.
  List<TimerRecord> get helds => [
    for (final (_, r) in writes.asked)
      if (r.held != null) r,
  ];

  /// The first start saved.
  DateTime get started => writes.asked.first.$2.startedAt!;
}

String _status(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('timerStatus'))).data!;

void main() {
  final shipped = Shipped.read();
  const rows = ['sidewinder.R35', 'sidewinder.R37', 'sidewinder.R46'];

  test('the shipped list still has its three timed rows, each a timer that '
      'runs; the pre-breathe R46 keeps its timer (FIELD-11: "$field11")', () {
    for (final id in rows) {
      expect(shipped.timerOf(id), isA<TimedRow>(), reason: id);
    }
  });

  for (final id in rows) {
    group('$id: ', () {
      testWidgets('FIELD-09, "$field09": before a start, the duration and '
          'its kind in words, and "Start timer" at the size of the run '
          'screen; nothing is written', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        expect(find.text(row.durationLine), findsOneWidget);
        final start = find.byKey(const Key('timerStart'));
        expect(start, findsOneWidget);
        expect(find.text(en.timerStart), findsOneWidget);
        expect(tester.getSize(start).height, greaterThanOrEqualTo(64));
        await row.advance(tester, row.timer.length * 2);
        expect(row.writes.asked, isEmpty);
        expect(row.repository.calls, isEmpty);
      });

      testWidgets('FIELD-45, "$field45": a start saves the instant at the '
          'touch and no time held; the alert of the end is scheduled at the '
          'end the model gives, named by the number of the row; while it '
          'runs, the time left never reads 0 while time remains, and the bar '
          'fills', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        expect(row.writes.asked, [(id, TimerRecord(startedAt: t0))]);
        final running = timerPhase(
          row.timer,
          row.writes.asked.single.$2,
          t0,
        ) as TimerRunning;
        expect(row.alerts.scheduled.single.slot, row.number);
        expect(row.alerts.scheduled.single.endsAt, running.endsAt);
        expect(row.alerts.scheduled.single.title, en.timerEndTitle);
        await row.playBack(tester);

        await row.advance(tester, _partWay);
        final now = timerPhase(
          row.timer,
          row.writes.asked.single.$2,
          row.clock.at,
        ) as TimerRunning;
        expect(
          _status(tester),
          en.timerLeft(
            '${now.shownRemaining.inMinutes}:'
            '${(now.shownRemaining.inSeconds % 60).toString().padLeft(2, '0')}',
          ),
        );
        final bar = tester.widget<LinearProgressIndicator>(
          find.byKey(const Key('timerBar')),
        );
        expect(
          bar.value,
          closeTo(
            _partWay.inMicroseconds / row.timer.length.inMicroseconds,
            1e-9,
          ),
        );

        // One millisecond before the end: the time left reads one second,
        // never 0.
        row.clock.at = t0.add(
          row.timer.length - const Duration(milliseconds: 1),
        );
        await tester.pump(TimedStepPart.redrawEvery);
        expect(_status(tester), en.timerLeft('0:01'));
        expect(row.helds, isEmpty);
      });

      testWidgets('FIELD-45, "$field45": a stop before the end saves the '
          'time since the start, cut to the millisecond, cancels the alert, '
          'shows the time held as recorded with the warning that the rules '
          'give, and offers "Run again"', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, _partWay);
        await row.tap(tester, 'timerStop');
        final expected = stopTimer(
          row.timer,
          row.writes.asked.first.$2,
          row.clock.at,
        )!;
        expect(row.writes.asked.last, (id, expected));
        expect(expected.held, Duration(milliseconds: _partWay.inMilliseconds));
        expect(row.alerts.calls.last, 'cancel(${row.number})');
        await row.playBack(tester);
        expect(
          _status(tester),
          en.timerHeldOf(
            '0:${_partWay.inSeconds.toString().padLeft(2, '0')}',
            row.durationWords,
          ),
        );
        final judged = shipped.timedView(id, expected).judgements;
        expect(judged, isNotEmpty);
        final warning = (judged.single as RunWarningAt).warning;
        expect(
          find.text(
            en.warningLine(levelWord(en, warning.level), en.timerStoppedEarly),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('timerRunAgain')), findsOneWidget);
        expect(find.byKey(const Key('timerKeepGoing')), findsNothing);
      });

      testWidgets('FIELD-45, "$field45": the end the model reports is saved '
          'at once and once, equal to the duration exactly, never the time to '
          'the instant it is seen; "keep going" is never offered before the '
          'end is recorded; the step is never ticked', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        // The save of the end is held: the end is not recorded yet.
        row.repository.holdWrites = Completer<void>();
        await row.advance(tester, row.timer.length + _pastTheEnd);
        expect(row.helds, [
          TimerRecord(startedAt: row.started, held: row.timer.length),
        ]);
        expect(find.byKey(const Key('timerKeepGoing')), findsNothing);
        expect(find.text(en.timerSaving), findsOneWidget);
        await row.advance(tester, _partWay);
        expect(row.helds, hasLength(1));
        row.repository.holdWrites!.complete();
        await tester.pump();
        await tester.pump();
        await row.playBack(tester);
        await row.advance(tester, _partWay);
        expect(row.helds, hasLength(1));
        expect(
          row.repository.calls.where((c) => !c.startsWith('saveTimer(')),
          isEmpty,
          reason: everyStepIsATick,
        );
      });

      testWidgets('FIELD-41, "$field41": at the end, a maximum stops by '
          'itself and never offers "keep going"; a duration that offers it '
          'offers it once its end is recorded', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, row.timer.length);
        await row.playBack(tester);
        expect(
          _status(tester),
          en.timerReached(
            '${row.timer.length.inMinutes}:'
            '${(row.timer.length.inSeconds % 60).toString().padLeft(2, '0')}',
          ),
        );
        final keepGoing = find.byKey(const Key('timerKeepGoing'));
        if (row.timer.duration.kind == DurationKind.maximum) {
          expect(row.timer.keepGoingOffered, isFalse);
          expect(keepGoing, findsNothing);
        } else {
          expect(
            keepGoing,
            row.timer.keepGoingOffered ? findsOneWidget : findsNothing,
          );
        }
        expect(find.byKey(const Key('timerStop')), findsNothing);
        expect(find.byKey(const Key('timerRunAgain')), findsOneWidget);
      });

      testWidgets('run again overwrites: a new start, no time held, and the '
          '"keep going" of the step forgotten (decision D61 (h))', (
        tester,
      ) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, row.timer.length);
        await row.playBack(tester);
        if (row.timer.keepGoingOffered) {
          await row.tap(tester, 'timerKeepGoing');
          expect(row.keepGoing.of(id), isNotNull);
          await row.tap(tester, 'timerStop');
          await row.playBack(tester);
        }
        await row.advance(tester, _partWay);
        await row.tap(tester, 'timerRunAgain');
        expect(row.writes.asked.last, (
          id,
          TimerRecord(startedAt: row.clock.at, held: null),
        ));
        expect(row.keepGoing.of(id), isNull);
        expect(row.alerts.scheduled, hasLength(2));
      });

      testWidgets('the order a screen reader reads a running timer: the '
          'duration, the time left, "Stop" with its step, then the line on '
          'the alerts; the button says which step it acts on', (tester) async {
        final semantics = tester.ensureSemantics();
        final row = _Row(shipped, id);
        row.alerts = FakeTimerAlerts(reach: TimerAlertReach.notAvailable);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, _partWay);
        final order = readLabels(tester, find.byType(TimedStepPart));
        final indices = [
          order.indexOf(row.durationLine),
          order.indexWhere((l) => l == _status(tester)),
          order.indexOf(en.timerStopOf(row.number)),
          order.indexOf(en.timerReachNotAvailable),
        ];
        expect(
          indices,
          everyElement(greaterThanOrEqualTo(0)),
          reason: '$order',
        );
        expect([...indices]..sort(), indices, reason: '$order');
        semantics.dispose();
      });
    });
  }

  group('keep going (the shipped rows that offer it): ', () {
    for (final id in rows) {
      final timer = shipped.timerOf(id) as TimedRow;
      if (!timer.keepGoingOffered) continue;
      testWidgets('$id: FIELD-45, "$field45": kept going, then stopped, the '
          'time really held is saved; the choice is held by the run screen '
          '(RunKeepGoing), not by the part', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, row.timer.length);
        await row.playBack(tester);
        await row.tap(tester, 'timerKeepGoing');
        expect(row.keepGoing.of(id), isNotNull);
        expect(row.writes.asked, hasLength(2));
        await row.advance(tester, _keptPast);
        expect(
          _status(tester),
          startsWith(en.timerKeepingGoing('').trimRight()),
        );
        await row.tap(tester, 'timerStop');
        expect(row.writes.asked.last, (
          id,
          TimerRecord(
            startedAt: row.started,
            held:
                row.timer.length +
                Duration(milliseconds: _keptPast.inMilliseconds),
          ),
        ));
      });
    }
  });

  group('the alerts of the phone: ', () {
    const id = 'sidewinder.R35';

    testWidgets('FIELD-42, "$field42": an end seen with the screen in front '
        'is shown in a live region, and the phone is asked to show it now '
        'when its alert could not be scheduled', (tester) async {
      final semantics = tester.ensureSemantics();
      final row = _Row(shipped, id);
      row.alerts = FakeTimerAlerts(
        reach: TimerAlertReach.exactAlarmsRefused,
        scheduledAnswer: TimerAlertScheduled.notScheduled,
      );
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      await row.advance(tester, row.timer.length);
      expect(row.alerts.shown.single.slot, row.number);
      await row.playBack(tester);
      final status = find.byKey(const Key('timerStatus'));
      expect(tester.getSemantics(status), isSemantics(isLiveRegion: true));
      semantics.dispose();
    });

    testWidgets('an alert scheduled at the exact time: the phone shows the '
        'end itself, nothing is shown twice', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      await row.advance(tester, row.timer.length);
      expect(row.alerts.shown, isEmpty);
    });

    testWidgets('a row with no number gets no alert', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      // The view of a row with no number: the same timer.
      final view = shipped.runView([
        RunRowView(
          key: id,
          kind: shipped.rowView(id).kind,
          text: shipped.rowView(id).text,
          step: shipped.rowView(id).step,
          timed: shipped.timedView(id, TimerRecord.none),
        ),
      ]);
      row.repository.runs[fixtureRunId] = RunOpened(view);
      row.repository.emit(DataChange({DataArea.runContent}));
      await tester.pump();
      await tester.pump();
      await row.tap(tester, 'timerStart');
      expect(row.writes.asked, hasLength(1));
      expect(row.alerts.calls, isEmpty);
      expect(find.text(en.timerStart), findsNothing);
    });

    for (final reach in TimerAlertReach.values) {
      testWidgets('the line that says when the phone will NOT alert, always, '
          'for $reach (decision D63 (f))', (tester) async {
        final row = _Row(shipped, id);
        row.alerts = FakeTimerAlerts(reach: reach);
        await row.open(tester);
        final said = switch (reach) {
          TimerAlertReach.notAvailable => en.timerReachNotAvailable,
          TimerAlertReach.notificationsRefused =>
            en.timerReachNotificationsRefused,
          TimerAlertReach.exactAlarmsRefused => en.timerReachExactAlarmsRefused,
          TimerAlertReach.alertsWhenLocked => null,
        };
        if (said == null) {
          expect(find.byKey(const Key('timerReach')), findsNothing);
          return;
        }
        expect(find.text(said), findsOneWidget);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        expect(find.text(said), findsOneWidget);
        final action = switch (reach) {
          TimerAlertReach.notificationsRefused => en.timerAllowNotifications,
          TimerAlertReach.exactAlarmsRefused => en.timerAllowExactAlarms,
          _ => null,
        };
        if (action != null) {
          await tester.tap(find.text(action));
          await tester.pump();
          expect(
            row.alerts.calls.last,
            reach == TimerAlertReach.notificationsRefused
                ? 'askNotifications'
                : 'openExactAlarmSettings',
          );
        }
        row.alerts.reachNow = TimerAlertReach.alertsWhenLocked;
        await tester.pump();
        expect(find.text(said), findsNothing);
      });
    }
  });

  group('the saves: ', () {
    const id = 'sidewinder.R46';

    testWidgets('the save of an end that fails is asked once for that start, '
        'not again at every redraw, and the part says that it could not be '
        'saved', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      row.repository.writeFailure = StateError('fixture');
      await row.advance(tester, row.timer.length);
      for (var i = 0; i < 5; i++) {
        await row.advance(tester, TimedStepPart.redrawEvery);
      }
      expect(row.helds, [
        TimerRecord(startedAt: row.started, held: row.timer.length),
      ]);
      expect(find.text(en.commonWriteFailed), findsOneWidget);
    });

    testWidgets('run again forgets the "keep going" of its step, also a '
        'choice the holder still keeps from an earlier start', (tester) async {
      final row = _Row(shipped, id);
      // TEST FIXTURE, INVENTED: an earlier start, kept going.
      final earlier = t0.subtract(row.timer.length * 3);
      final earlierChoice = chooseKeepGoing(
        row.timer,
        TimerRecord(startedAt: earlier),
        earlier.add(row.timer.length),
      )!;
      row.keepGoing.choose(id, earlierChoice);
      row.clock.at = t0.add(row.timer.length + _pastTheEnd);
      await row.open(
        tester,
        record: TimerRecord(startedAt: t0, held: row.timer.length),
      );
      expect(row.keepGoing.of(id), earlierChoice);
      await row.tap(tester, 'timerRunAgain');
      expect(row.writes.asked.single.$2.held, isNull);
      expect(row.keepGoing.of(id), isNull);
    });

    testWidgets('while a save runs the button says so and a second touch '
        'sends nothing', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      row.repository.holdWrites = Completer<void>();
      await tester.tap(find.byKey(const Key('timerStart')));
      await tester.pump();
      expect(find.text(en.timerSaving), findsOneWidget);
      await tester.tap(find.byKey(const Key('timerStop')), warnIfMissed: false);
      await tester.pump();
      expect(row.writes.asked, hasLength(1));
      row.repository.holdWrites!.complete();
      await tester.pump();
      await tester.pump();
    });

    testWidgets('a save that fails says so, and the timer shows what is '
        'stored', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      row.repository.writeFailure = StateError('fixture');
      await row.tap(tester, 'timerStart');
      expect(find.text(en.commonWriteFailed), findsOneWidget);
      expect(find.byKey(const Key('timerStart')), findsOneWidget);
      expect(row.alerts.scheduled, isEmpty);
    });

    testWidgets('a timer never run writes nothing, however long the screen '
        'stays open: never a time held of 0', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      for (var i = 0; i < 5; i++) {
        await row.advance(tester, row.timer.length);
      }
      expect(row.writes.asked, isEmpty);
    });

    testWidgets('a timer opened after its end (the screen was away) is '
        'settled at its duration, and the phone is not asked to show an end '
        'it did not see', (tester) async {
      final row = _Row(shipped, id);
      row.alerts = FakeTimerAlerts(
        reach: TimerAlertReach.exactAlarmsRefused,
        scheduledAnswer: TimerAlertScheduled.notScheduled,
      );
      row.clock.at = t0.add(row.timer.length * 3);
      await row.open(tester, record: TimerRecord(startedAt: t0));
      expect(row.helds, [TimerRecord(startedAt: t0, held: row.timer.length)]);
      expect(row.alerts.shown, isEmpty);
    });
  });

  group('a closed run or a record: ', () {
    const id = 'sidewinder.R37';
    testWidgets('what is stored, with no control, no clock and no write', (
      tester,
    ) async {
      final row = _Row(shipped, id)..readOnly = true;
      await row.open(
        tester,
        record: TimerRecord(startedAt: t0, held: _partWay),
      );
      expect(
        _status(tester),
        en.timerHeldOf(
          '0:${_partWay.inSeconds.toString().padLeft(2, '0')}',
          row.durationWords,
        ),
      );
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byKey(const Key('timerReach')), findsNothing);
      await row.advance(tester, row.timer.length);
      expect(row.writes.asked, isEmpty);
    });

    testWidgets('a timer never run reads as such', (tester) async {
      final row = _Row(shipped, id)..readOnly = true;
      await row.open(tester);
      expect(_status(tester), en.timerNotRun);
    });
  });

  group('a timer that cannot run: ', () {
    const id = 'sidewinder.R35';
    for (final (name, timer, said) in [
      (
        'its duration not decided',
        // TEST FIXTURE, INVENTED: a question of no sheet.
        const TimerNotDecided(WaitsFor('invented.Q1')),
        en.timerNotDecided('invented.Q1'),
      ),
      (
        'several roles',
        const TimerNotSupported(TimerUnsupported.severalRoles),
        en.timerNotSupportedRoles,
      ),
    ]) {
      testWidgets('$name: the line that says so, and no button', (
        tester,
      ) async {
        final row = _Row(shipped, id);
        final view = shipped.runView([
          shipped.rowView(
            id,
            timed: RunTimedView(timer: timer, record: TimerRecord.none),
          ),
        ]);
        row.repository.runs[fixtureRunId] = RunOpened(view);
        await tester.pumpWidget(
          inApp(
            PartHost(
              repository: row.repository,
              rowKey: id,
              build: (context, run, r) => TimedStepPart(
                part: RunPartContext(
                  run: run,
                  row: r,
                  writes: row.writes,
                  numberField: row.field.build,
                  readOnly: false,
                  keepGoing: row.keepGoing,
                ),
                timed: r.timed!,
                now: row.clock.now,
                alerts: row.alerts,
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text(said), findsOneWidget);
        expect(find.byType(FilledButton), findsNothing);
        expect(find.byType(NoticeBox), findsOneWidget);
      });
    }
  });
}
