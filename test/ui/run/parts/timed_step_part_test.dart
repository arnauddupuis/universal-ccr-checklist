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
// run (FIELD-45), keeps the timer of the pre-breathe (FIELD-11), shows
// the end (FIELD-42, its first part), and, the application left for a long
// time past the end of a running timer, offers "keep going" on the way back
// and records the whole time since the start at a stop (FIELD-63).
import 'dart:async';
import 'dart:io';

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
// FIELD-63: the sentence of his "all yes" of 2026-12-25 to W23, from his
// answer R15 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W23), written on line 92 of REQUIREMENTS.md by round A. The model half:
// test/timers/keep_going_test.dart; the closing of the run screen:
// test/ui/run/run_join_test.dart.
final field63 = quoteOf(
  'L92: "When a timer is left running, the application is left for a long '
  'time and "keep going" is chosen on the way back, the whole time since '
  'the start is the time held."',
);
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

/// TEST FIXTURE, INVENTED: how long the application is left after the end
/// of a timer (question R15: "the application is left for a long time"),
/// the same as in test/timers/keep_going_test.dart.
const Duration _longAbsence = Duration(hours: 3);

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

  Widget _host() => inApp(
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
  );

  Future<void> open(WidgetTester tester, {TimerRecord? record}) async {
    view(record ?? TimerRecord.none);
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pump();
  }

  /// The parent of the part built again with the SAME view (no new read of
  /// the run): "a rebuild of the run screen that keeps the same view"
  /// (docs/step-7/reviews/m5/wave-4-review-k3.md, S2). The part is given
  /// the very same timed view.
  Future<void> rebuild(WidgetTester tester) async {
    final before = tester.widget<TimedStepPart>(find.byType(TimedStepPart));
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pump();
    final after = tester.widget<TimedStepPart>(find.byType(TimedStepPart));
    expect(after, isNot(same(before)), reason: 'the part is built again');
    expect(after.timed, same(before.timed), reason: 'with the same view');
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
          // Past the wait after each change of the button (decision D95 (a)).
          await row.advance(tester, TimedStepPart.noPressAfterChange);
          await row.tap(tester, 'timerKeepGoing');
          expect(row.keepGoing.of(id), isNotNull);
          await row.advance(tester, TimedStepPart.noPressAfterChange);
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
          'duration, "Stop" with its step, the time left (the button drawn '
          'above the lines that change, decision D93 (4)), then the line on '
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
          order.indexOf(en.timerStopOf(row.number)),
          order.indexWhere((l) => l == _status(tester)),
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

  group('the words a diver reads, for each timed row of the shipped list, '
      'from its sheet line (docs/step-7/reviews/m5/wave-2-review-p-domain.md, '
      '"Should" 1 and 2): ', () {
    // Each expected word is read out of a line quoted from a content sheet
    // (checked here to stand in that sheet, word for word), and the
    // duration is checked against the sentence of REQUIREMENTS.md it comes
    // from. Nothing is read from the timer of the model: if the generated
    // file changed, these tests would fail.
    final sheetDuration = RegExp(
      r'^- Duration: (\d+) (s|min), (minimum|maximum), keep going (yes|no)$',
    );
    final sheetDefault = RegExp(r'^- Duration: default, keep going (yes|no)$');
    for (final (id, sheetLine, rule, requirement, requirementPattern)
        in <(String, String, List<String>?, String, String)>[
          (
            'sidewinder.R35',
            // docs/content/sidewinder.md, row R35.
            '- Duration: 60 s, maximum, keep going no',
            null,
            'L219: "Its timer stops at 60 seconds, with no possibility to '
                'keep going"',
            r'stops at (\d+) (seconds)',
          ),
          (
            'sidewinder.R37',
            // docs/content/sidewinder.md, row R37; its duration is the
            // general rule GR2 of docs/content/cell-types.md.
            '- Duration: default, keep going yes',
            ['- Value: 3 min', '- Kind: minimum'],
            'L219: "For the positive test the manual gives no number (the '
                'counterlungs must stay firm "for several minutes"): we '
                'default to 3 minutes."',
            r'default to (\d+) (minutes)',
          ),
          (
            'sidewinder.R46',
            // docs/content/sidewinder.md, row R46.
            '- Duration: 5 min, minimum, keep going yes',
            null,
            'L93: "it is a full 5 minutes of breathing and monitoring just '
                'before entering the water"',
            r'a full (\d+) (minutes)',
          ),
        ]) {
      testWidgets('$id: the duration with its unit and its kind, the line of '
          'the default duration only where the sheet says "default", and '
          '"keep going" at the end as the sheet says; read from "$sheetLine"'
          '${rule == null ? '' : ' and ${rule.join(', ')} (GR2)'}; '
          'REQUIREMENTS.md "$requirement"', (tester) async {
        final sidewinder = File('docs/content/sidewinder.md').readAsLinesSync();
        expect(sidewinder, contains(sheetLine), reason: 'the sheet line');
        final String number;
        final String unit;
        final String kind;
        final bool keepGoing;
        final isDefault = sheetDefault.firstMatch(sheetLine);
        if (isDefault != null) {
          final cellTypes = File('docs/content/cell-types.md')
              .readAsStringSync();
          final gr2 = cellTypes.substring(
            cellTypes.indexOf('### General rule GR2'),
            cellTypes.indexOf('### General rule GR3'),
          );
          for (final line in rule!) {
            expect(gr2.split('\n'), contains(line), reason: 'GR2');
          }
          final value = RegExp(r'^- Value: (\d+) (s|min)$')
              .firstMatch(rule[0])!;
          number = value.group(1)!;
          unit = value.group(2)!;
          kind = RegExp(r'^- Kind: (\w+)$').firstMatch(rule[1])!.group(1)!;
          keepGoing = isDefault.group(1) == 'yes';
        } else {
          final m = sheetDuration.firstMatch(sheetLine)!;
          number = m.group(1)!;
          unit = m.group(2)!;
          kind = m.group(3)!;
          keepGoing = m.group(4) == 'yes';
        }
        // The sheet and REQUIREMENTS.md say the same duration.
        expect(
          Duration(
            seconds: unit == 's' ? int.parse(number) : 0,
            minutes: unit == 'min' ? int.parse(number) : 0,
          ),
          durationReadFrom(requirement, requirementPattern),
        );
        final words = unit == 's'
            ? en.timerSeconds(number)
            : en.timerMinutes(number);
        final line = kind == 'maximum'
            ? en.timerDurationMaximum(words)
            : en.timerDurationMinimum(words);

        final row = _Row(shipped, id);
        await row.open(tester);
        expect(
          tester.widget<Text>(find.byKey(const Key('timerDuration'))).data,
          line,
        );
        expect(
          find.text(en.timerDurationDefault),
          isDefault != null ? findsOneWidget : findsNothing,
          reason: 'the line of the default duration',
        );
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, row.timer.length);
        await row.playBack(tester);
        expect(
          find.byKey(const Key('timerKeepGoing')),
          keepGoing ? findsOneWidget : findsNothing,
          reason: 'keep going ${keepGoing ? 'yes' : 'no'}',
        );
        expect(find.byKey(const Key('timerRunAgain')), findsOneWidget);
      });
    }
  });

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
        // Past the wait after "Keep going" replaced "Stop" (decision D95
        // (a)): the diver keeps going from that instant on.
        await row.advance(tester, TimedStepPart.noPressAfterChange);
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
                TimedStepPart.noPressAfterChange +
                Duration(milliseconds: _keptPast.inMilliseconds),
          ),
        ));
      });
    }
  });

  // R15 of docs/step-7/questions-for-arnaud.md (line 27), his words of
  // 2026-12-23: "Yes it is"; the sentence W23 he said yes to on 2026-12-25,
  // FIELD-63 on line 92. These tests run that one case on the screen the
  // diver uses (review 1 of round H, Must 1): the timer left running, the
  // application left for a long time, so that its end is written while
  // away, "keep going" chosen on the way back. They claim nothing for any
  // other case.
  group('FIELD-63, keep going after a long absence (the shipped rows that '
      'offer it): ', () {
    const toBackground = [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ];
    const toFront = [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ];
    void cycle(WidgetTester tester, List<AppLifecycleState> states) {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    /// "Keep going" is offered, is touched, and a stop a little later
    /// saves as the time held the whole time since the start.
    Future<void> keepGoingThenStop(WidgetTester tester, _Row row) async {
      final keepGoing = find.byKey(const Key('timerKeepGoing'));
      expect(keepGoing, findsOneWidget, reason: '"keep going" is offered');
      // Past the wait after "Keep going" took the place of the button
      // (decision D95 (a)).
      await row.advance(tester, TimedStepPart.noPressAfterChange);
      await row.tap(tester, 'timerKeepGoing');
      expect(row.keepGoing.of(row.id), isNotNull);
      expect(_status(tester), startsWith(en.timerKeepingGoing('').trimRight()));
      await row.advance(tester, _keptPast);
      await row.tap(tester, 'timerStop');
      final whole = row.clock.at.difference(row.started);
      expect(whole, greaterThan(row.timer.length + _longAbsence));
      expect(row.writes.asked.last, (
        row.id,
        TimerRecord(startedAt: row.started, held: whole),
      ));
    }

    for (final id in rows) {
      final timer = shipped.timerOf(id) as TimedRow;
      if (!timer.keepGoingOffered) continue;
      testWidgets('$id: FIELD-63 "$field63"; FIELD-45 "$field45": the timer '
          'left running, the application in the background for a long time '
          '(its end written while away, at the duration), "keep going" '
          'chosen back in front, then a stop: the time held saved is the '
          'whole time since the start', (tester) async {
        addTearDown(
          () => tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          ),
        );
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        cycle(tester, toBackground);
        await tester.pump();
        // Left for a long time: the clock and the time of the test move on
        // together, past the end; the part wakes once, at the end.
        row.clock.advance(row.timer.length + _longAbsence);
        await tester.pump(row.timer.length + _longAbsence);
        await tester.pump();
        expect(row.helds, [
          TimerRecord(startedAt: row.started, held: row.timer.length),
        ]);
        await row.playBack(tester);
        cycle(tester, toFront);
        await tester.pump();
        await keepGoingThenStop(tester, row);
      });

      testWidgets('$id: FIELD-63 "$field63"; FIELD-45 "$field45": the timer '
          'left running, the run screen gone for a long time and opened '
          'again (its end written on the way back, at the duration), "keep '
          'going" chosen, then a stop: the time held saved is the whole time '
          'since the start', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        final started = row.writes.asked.last.$2;
        await tester.pumpWidget(const SizedBox.shrink());
        row.clock.advance(row.timer.length + _longAbsence);
        await row.open(tester, record: started);
        expect(row.helds, [
          TimerRecord(startedAt: row.started, held: row.timer.length),
        ]);
        await row.playBack(tester);
        await keepGoingThenStop(tester, row);
      });
    }
  });

  group('a stop while keeping going (the note of timerPhase; docs/step-7/'
      'reviews/m5/wave-2-report-p.md, "Changes needed" 2): ', () {
    for (final id in rows) {
      final timer = shipped.timerOf(id) as TimedRow;
      if (!timer.keepGoingOffered) continue;
      testWidgets('$id: stopped exactly at the end, the duration is saved, '
          'the choice is forgotten, and the timer reads as reached, never as '
          'still keeping going', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, row.timer.length);
        await row.playBack(tester);
        // Since decision D95 (a) this state is reached ONLY by a clock that
        // moves back, never by touches alone: "Keep going" is drawn at the
        // end or later, and the "Stop" that replaces it takes a press only
        // one second after it is drawn, so a stop by touches on a clock
        // that only moves on is always a second or more past the end.
        // Here: past the wait after "Keep going" replaced "Stop"; then the
        // clock set back to the very end, which ends the wait after "Stop"
        // replaced "Keep going" (a clock moved back ends the wait): the
        // stop is exactly at the end. The test still proves what such a
        // stop saves (the duration) and forgets (the choice of keeping
        // going), whatever brings it (review of round K11, "Should be
        // corrected" 3).
        await row.advance(tester, TimedStepPart.noPressAfterChange);
        await row.tap(tester, 'timerKeepGoing');
        expect(row.keepGoing.of(id), isNotNull);
        row.clock.at = row.started.add(row.timer.length);
        await row.tap(tester, 'timerStop');
        expect(row.writes.asked.last, (
          id,
          TimerRecord(startedAt: row.started, held: row.timer.length),
        ));
        expect(row.keepGoing.of(id), isNull);
        await row.playBack(tester);
        expect(
          _status(tester),
          en.timerReached(
            '${row.timer.length.inMinutes}:'
            '${(row.timer.length.inSeconds % 60).toString().padLeft(2, '0')}',
          ),
        );
        expect(find.byKey(const Key('timerStop')), findsNothing);
      });

      testWidgets('$id: a stop whose save ends after the part is gone (its '
          'row scrolled away) still forgets the choice and cancels the '
          'alert', (tester) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        await row.tap(tester, 'timerStart');
        await row.playBack(tester);
        await row.advance(tester, row.timer.length);
        await row.playBack(tester);
        // Past the wait after each change of the button (decision D95 (a)).
        await row.advance(tester, TimedStepPart.noPressAfterChange);
        await row.tap(tester, 'timerKeepGoing');
        await row.advance(tester, TimedStepPart.noPressAfterChange);
        row.repository.holdWrites = Completer<void>();
        await tester.tap(find.byKey(const Key('timerStop')));
        await tester.pump();
        await tester.pumpWidget(const SizedBox.shrink());
        row.repository.holdWrites!.complete();
        await tester.pump();
        await tester.pump();
        expect(row.writes.asked.last.$2.held, isNotNull);
        expect(row.keepGoing.of(id), isNull);
        expect(row.alerts.calls.last, 'cancel(${row.number})');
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
          // Decision D76 (e): the phone that alerts also locked is said too.
          TimerAlertReach.alertsWhenLocked => en.timerReachAlertsWhenLocked,
        };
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
        if (reach == TimerAlertReach.alertsWhenLocked) return;
        row.alerts.reachNow = TimerAlertReach.alertsWhenLocked;
        await tester.pump();
        expect(find.text(said), findsNothing);
        // Decision D76 (e): in its place, the line that says it will alert.
        expect(find.text(en.timerReachAlertsWhenLocked), findsOneWidget);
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

    testWidgets('the save of an end that failed is not asked again when the '
        'part is built again with the SAME view (its parent rebuilt, no new '
        'read of the run); only a new read asks it again (docs/step-7/'
        'reviews/m5/wave-4-review-k3.md, S2; decision D69 (d))', (
      tester,
    ) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      row.repository.writeFailure = StateError('fixture');
      await row.advance(tester, row.timer.length);
      final end = TimerRecord(startedAt: row.started, held: row.timer.length);
      expect(row.helds, [end]);
      for (var i = 0; i < 3; i++) {
        await row.rebuild(tester);
      }
      expect(row.helds, [end], reason: 'not asked again at a rebuild');
      expect(find.byKey(const Key('timerRunAgain')), findsOneWidget);
      // A new read of the run (the database still holds the timer
      // running), the failure cleared: asked again, once.
      row.repository.writeFailure = null;
      row.view(TimerRecord(startedAt: row.started));
      row.repository.emit(DataChange({DataArea.runContent}));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(row.helds, [end, end]);
    });

    testWidgets('a save of an end that failed leaves a control: "Run again" '
        'is offered at once, and the end is written again at the next view '
        'of the run, once the failure has cleared (docs/step-7/reviews/m5/'
        'wave-2-review-p.md, "Should" 2)', (tester) async {
      final row = _Row(shipped, id);
      row.alerts = FakeTimerAlerts(
        reach: TimerAlertReach.exactAlarmsRefused,
        scheduledAnswer: TimerAlertScheduled.notScheduled,
      );
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      row.repository.writeFailure = StateError('fixture');
      await row.advance(tester, row.timer.length);
      final end = TimerRecord(startedAt: row.started, held: row.timer.length);
      expect(row.helds, [end]);
      expect(find.text(en.commonWriteFailed), findsOneWidget);
      expect(find.byKey(const Key('timerRunAgain')), findsOneWidget);
      expect(find.byKey(const Key('timerKeepGoing')), findsNothing);
      // The same view, drawn again: nothing is asked again.
      await row.advance(tester, TimedStepPart.redrawEvery);
      expect(row.helds, [end]);

      // The failure clears; the run is read again (the database still holds
      // the timer running): the end is written again, and the phone is not
      // asked a second time to show it.
      row.repository.writeFailure = null;
      row.view(TimerRecord(startedAt: row.started));
      row.repository.emit(DataChange({DataArea.runContent}));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(row.helds, [end, end]);
      expect(row.alerts.shown, hasLength(1));
      expect(find.text(en.commonWriteFailed), findsNothing);
      await row.playBack(tester);
      expect(
        _status(tester),
        en.timerReached(
          '${row.timer.length.inMinutes}:'
          '${(row.timer.length.inSeconds % 60).toString().padLeft(2, '0')}',
        ),
      );
    });

    testWidgets('"Run again" after a save of an end that failed starts the '
        'timer again', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      row.repository.writeFailure = StateError('fixture');
      await row.advance(tester, row.timer.length);
      row.repository.writeFailure = null;
      await row.advance(tester, _partWay);
      await row.tap(tester, 'timerRunAgain');
      expect(row.writes.asked.last, (
        id,
        TimerRecord(startedAt: row.clock.at, held: null),
      ));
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

    for (final (name, outcome) in <(String, SaveOutcome)>[
      ('completed meanwhile', const RunAlreadyClosed(RunState.completed)),
      ('aborted meanwhile', const RunAlreadyClosed(RunState.aborted)),
      ('cancelled meanwhile', const RunGone()),
    ]) {
      testWidgets('a save refused because the checklist was $name is not '
          'said as a save that failed, and the timer shows what is stored '
          '(fault A12 of docs/step-7/reviews/m5/wave-2-review-p.md)', (
        tester,
      ) async {
        final row = _Row(shipped, id);
        await row.open(tester);
        row.repository.saveOutcomes[FakeRunWrite.saveTimer] = outcome;
        await row.tap(tester, 'timerStart');
        expect(row.writes.asked, hasLength(1));
        expect(find.text(en.commonWriteFailed), findsNothing);
        expect(find.byKey(const Key('timerWriteFailed')), findsNothing);
        expect(find.byKey(const Key('timerStart')), findsOneWidget);
        expect(row.alerts.scheduled, isEmpty);
      });
    }

    testWidgets('what this part saved is drawn only until the view brings '
        'a record: a view that brings ANOTHER record (written by the '
        'closing, or by another screen) is drawn as it is (fault A13 of '
        'docs/step-7/reviews/m5/wave-2-review-p.md)', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      // Not played back: the part draws what it saved, running.
      await row.advance(tester, _partWay);
      expect(find.byKey(const Key('timerStop')), findsOneWidget);
      // The run is read again, with the timer stopped by the closing.
      final stored = TimerRecord(startedAt: row.started, held: _partWay);
      row.view(stored);
      row.repository.emit(DataChange({DataArea.runContent}));
      await tester.pump();
      await tester.pump();
      expect(
        _status(tester),
        en.timerHeldOf(
          '0:${_partWay.inSeconds.toString().padLeft(2, '0')}',
          row.durationWords,
        ),
      );
      expect(find.byKey(const Key('timerStop')), findsNothing);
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

  group('the ticker of a running timer (docs/step-7/reviews/m5/'
      'wave-3-round-review-e.md, "Should" 4): ', () {
    const id = 'sidewinder.R46';

    /// TEST FIXTURE, INVENTED: how long the application stays away.
    const away = Duration(seconds: 5);

    String leftAt(_Row row) {
      final phase = timerPhase(
        row.timer,
        row.writes.asked.first.$2,
        row.clock.at,
      ) as TimerRunning;
      return en.timerLeft(
        '${phase.shownRemaining.inMinutes}:'
        '${(phase.shownRemaining.inSeconds % 60).toString().padLeft(2, '0')}',
      );
    }

    /// Moves the clock and the time of the test together by [by], in steps
    /// of the redraw.
    Future<void> pass(WidgetTester tester, _Row row, Duration by) async {
      var left = by;
      while (left > Duration.zero) {
        final step = left < TimedStepPart.redrawEvery
            ? left
            : TimedStepPart.redrawEvery;
        row.clock.advance(step);
        await tester.pump(step);
        left -= step;
      }
    }

    void cycle(WidgetTester tester, List<AppLifecycleState> states) {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    const toBackground = [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ];
    const toFront = [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ];

    testWidgets('the application in the background: the ticker stops (the '
        'part reads the clock no more), and the part wakes once, at the end, '
        'to write it and, with no alert of the phone set, to have it shown; '
        'back in front, the time is drawn again from the clock at once', (
      tester,
    ) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      final row = _Row(shipped, id);
      row.alerts = FakeTimerAlerts(
        reach: TimerAlertReach.exactAlarmsRefused,
        scheduledAnswer: TimerAlertScheduled.notScheduled,
      );
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      await pass(tester, row, _partWay);
      final before = _status(tester);
      expect(before, leftAt(row));

      cycle(tester, toBackground);
      await tester.pump();
      final reads = row.clock.reads;
      await pass(tester, row, away);
      expect(row.clock.reads, reads, reason: 'no wake in the background');
      expect(row.helds, isEmpty);

      cycle(tester, toFront);
      await tester.pump();
      expect(_status(tester), leftAt(row));
      expect(_status(tester), isNot(before));
      // It ticks again in front.
      await pass(tester, row, away);
      expect(_status(tester), leftAt(row));

      // Away again until past the end: one wake, at the end.
      cycle(tester, toBackground);
      await tester.pump();
      final elapsed = row.clock.at.difference(row.started);
      await pass(tester, row, row.timer.length - elapsed + _pastTheEnd);
      expect(row.helds, [
        TimerRecord(startedAt: row.started, held: row.timer.length),
      ]);
      expect(row.alerts.shown.single.slot, row.number);
      final afterEnd = row.clock.reads;
      await pass(tester, row, away);
      expect(row.clock.reads, afterEnd, reason: 'no wake after the end');
      cycle(tester, toFront);
      await tester.pump();
      expect(row.helds, hasLength(1));
    });

    testWidgets('the application HIDDEN, and never paused (docs/step-7/'
        'reviews/m5/wave-4-review-k3.md, S1; decision D69 (d)): the ticker '
        'stops (the part reads the clock no more), the part wakes once, at '
        'the end, to write it; back in front, the time is drawn again from '
        'the clock', (tester) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      const toHidden = [AppLifecycleState.inactive, AppLifecycleState.hidden];
      const backFromHidden = [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ];
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      await pass(tester, row, _partWay);

      cycle(tester, toHidden);
      await tester.pump();
      final reads = row.clock.reads;
      await pass(tester, row, away);
      expect(row.clock.reads, reads, reason: 'no tick while hidden');
      expect(row.helds, isEmpty);

      cycle(tester, backFromHidden);
      await tester.pump();
      expect(_status(tester), leftAt(row));

      // Hidden again until past the end: one wake, at the end.
      cycle(tester, toHidden);
      await tester.pump();
      final elapsed = row.clock.at.difference(row.started);
      await pass(tester, row, row.timer.length - elapsed + _pastTheEnd);
      expect(row.helds, [
        TimerRecord(startedAt: row.started, held: row.timer.length),
      ]);
      final afterEnd = row.clock.reads;
      await pass(tester, row, away);
      expect(row.clock.reads, afterEnd, reason: 'no wake after the end');
      cycle(tester, backFromHidden);
      await tester.pump();
      expect(row.helds, hasLength(1));
    });

    testWidgets('a page over the part: the ticker stops (the part reads the '
        'clock no more), the end is still written and shown at its time; '
        'the page taken off, the part is drawn again from the clock', (
      tester,
    ) async {
      final row = _Row(shipped, id);
      row.alerts = FakeTimerAlerts(
        reach: TimerAlertReach.exactAlarmsRefused,
        scheduledAnswer: TimerAlertScheduled.notScheduled,
      );
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      await pass(tester, row, _partWay);
      unawaited(
        Navigator.of(tester.element(find.byType(TimedStepPart))).push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('INVENTED page')),
          ),
        ),
      );
      // The transition of the page ends: the part is covered.
      await tester.pumpAndSettle();
      final reads = row.clock.reads;
      await pass(tester, row, away);
      expect(row.clock.reads, reads, reason: 'no wake under a page');
      final elapsed = row.clock.at.difference(row.started);
      await pass(tester, row, row.timer.length - elapsed + _pastTheEnd);
      expect(row.helds, [
        TimerRecord(startedAt: row.started, held: row.timer.length),
      ]);
      expect(row.alerts.shown.single.slot, row.number);
      Navigator.of(tester.element(find.text('INVENTED page'))).pop();
      await tester.pumpAndSettle();
      await row.playBack(tester);
      expect(
        _status(tester),
        en.timerReached(
          '${row.timer.length.inMinutes}:'
          '${(row.timer.length.inSeconds % 60).toString().padLeft(2, '0')}',
        ),
      );
    });

    testWidgets('a page over the part, taken off before the end: the time '
        'left is drawn again from the clock', (tester) async {
      final row = _Row(shipped, id);
      await row.open(tester);
      await row.tap(tester, 'timerStart');
      await row.playBack(tester);
      await pass(tester, row, _partWay);
      unawaited(
        Navigator.of(tester.element(find.byType(TimedStepPart))).push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('INVENTED page')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      row.clock.advance(away);
      Navigator.of(tester.element(find.text('INVENTED page'))).pop();
      await tester.pumpAndSettle();
      expect(_status(tester), leftAt(row));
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

    for (final reach in TimerAlertReach.values) {
      testWidgets('no line on the alerts of the phone, whatever the phone '
          'permits ($reach): a record is not timed again (fault A10 of '
          'docs/step-7/reviews/m5/wave-2-review-p.md)', (tester) async {
        final row = _Row(shipped, id)..readOnly = true;
        row.alerts = FakeTimerAlerts(reach: reach);
        await row.open(
          tester,
          record: TimerRecord(startedAt: t0, held: _partWay),
        );
        expect(find.byKey(const Key('timerReach')), findsNothing);
        expect(find.byType(TextButton), findsNothing);
      });
    }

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

  group('decision D76 (e), the line that says that the phone WILL alert '
      '(REQUIREMENTS.md, line 92: "The phone also alerts when the '
      'application is in the background or the phone is locked."): ', () {
    const id = 'sidewinder.R35';
    for (final reach in TimerAlertReach.values) {
      final alerts = reach == TimerAlertReach.alertsWhenLocked;
      final which = alerts
          ? 'the one that says that the phone will alert'
          : 'never the one that says that the phone will alert';
      testWidgets('$reach: one line in the place of the line of the alerts, '
          '$which; in the neutral style, heard once', (tester) async {
        final row = _Row(shipped, id);
        row.alerts = FakeTimerAlerts(reach: reach);
        await row.open(tester);
        final line = find.byKey(const Key('timerReach'));
        expect(line, findsOneWidget);
        if (alerts) {
          // A plain line in the style of the text of the part, not a box.
          expect(tester.widget(line), isA<Text>());
          expect(
            find.ancestor(of: line, matching: find.byType(NoticeBox)),
            findsNothing,
          );
        } else {
          expect(tester.widget<NoticeBox>(line).style, isNull);
        }
        expect(
          find.text(en.timerReachAlertsWhenLocked),
          alerts ? findsOneWidget : findsNothing,
        );
        if (alerts) {
          final semantics = tester.ensureSemantics();
          expect(
            find.bySemanticsLabel(en.timerReachAlertsWhenLocked),
            findsOneWidget,
          );
          semantics.dispose();
        }
      });
    }

    testWidgets('the phone that alerts also locked: no line in a record', (
      tester,
    ) async {
      final row = _Row(shipped, 'sidewinder.R37')..readOnly = true;
      row.alerts = FakeTimerAlerts();
      await row.open(tester);
      expect(row.alerts.reach.value, TimerAlertReach.alertsWhenLocked);
      expect(find.text(en.timerReachAlertsWhenLocked), findsNothing);
    });

    testWidgets('the phone that alerts also locked: no line for a timer that '
        'the application cannot run', (tester) async {
      final row = _Row(shipped, id);
      expect(row.alerts.reach.value, TimerAlertReach.alertsWhenLocked);
      final view = shipped.runView([
        shipped.rowView(
          id,
          timed: RunTimedView(
            // TEST FIXTURE, INVENTED: a question of no sheet.
            timer: const TimerNotDecided(WaitsFor('invented.Q2')),
            record: TimerRecord.none,
          ),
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
      expect(find.text(en.timerNotDecided('invented.Q2')), findsOneWidget);
      expect(find.text(en.timerReachAlertsWhenLocked), findsNothing);
    });
  });
}
