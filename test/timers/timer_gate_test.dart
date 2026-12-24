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

// The gate of M6, its timers (docs/step-7/gates.md, row M6: "Check, with a
// controlled clock: `test/timers/` (a minimum, a maximum that stops, "keep
// going", the two defaults of A1)").
//
// The timer model (lib/rules/timer_model.dart) runs on the REAL
// generated files of assets/checklists/, decoded as shipped: the Sidewinder
// negative check R35 (a maximum that stops), its positive check R37 (the
// default of the positive check, with "keep going"), its pre-breathe R46 (a
// minimum, with "keep going"), and an INVENTED row with the role of the
// negative check and no duration of its own, which takes the default of the
// negative check from the shipped cell types file (no Sidewinder row uses
// that default). The instants of the clock are invented fixtures. Each
// expected duration is read out of the quoted sentence of REQUIREMENTS.md
// by a pattern that holds no digit; nothing else is typed.
//
// The Sidewinder sheet is a DRAFT, not validated (docs/content/
// sidewinder.md): these tests hold what its generated file says today.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/durations.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart';

import 'support/timer_fixtures.dart';

// FIELD-09
const field09 =
    'L91: "the application shows the duration of the test and offers a '
    'button to run a timer if the user wants to."';
// FIELD-10
const field10 =
    'L91: "When neither the checklist nor the manufacturer\'s manual gives a '
    'duration for the negative or the positive check, the default is 60 '
    'seconds for the negative check, as a maximum, and 3 minutes for the '
    'positive check."';
// FIELD-41
const field41 =
    'L91: "Where a duration is a maximum, the possibility to keep going is '
    'not offered."';
// FIELD-45
const field45 = 'L92: "The time a test was really held is recorded."';
// FIELD-11
const field11 = 'L93: "the step and its timer are kept."';
// Not a requirement of M6: the number of the pre-breathe, to check the
// Sidewinder row against.
const preBreatheMinutes =
    'L93: "The pre-breathe is different: it is a full 5 minutes of '
    'breathing and monitoring just before entering the water (final ok '
    'check)."';
// PRE-17b
const pre17b =
    'L219: "Its timer stops at 60 seconds, with no possibility to keep '
    'going"';
// PRE-18
const pre18 =
    'L219: "For the positive test the manual gives no number (the '
    'counterlungs must stay firm "for several minutes"): we default to 3 '
    'minutes."';

/// One timed row under test: where it comes from, its timer, the duration
/// read out of REQUIREMENTS.md, and whether "keep going" is offered.
class Subject {
  Subject(this.name, this.timed, this.expected, {required this.keepGoing});

  final String name;
  final TimedRow timed;
  final Duration expected;
  final bool keepGoing;
}

void main() {
  final cellTypes = shippedCellTypes();
  final sidewinder = shippedSidewinder();
  TimedRow timedOf(ChecklistRow row) => rowTimerOf(row, cellTypes) as TimedRow;

  // FIELD-10: the default of the negative check, on an INVENTED row with
  // the role of the negative check and no duration (rules.md, R11, rule 1).
  final gr1Row = inventedRow(
    'R1',
    roles: const [Known(StepRole.negativeCheck)],
  );
  // The same default through "default" and "keep going" yes: never offered
  // on a maximum.
  final gr1DefaultRow = inventedRow(
    'R2',
    roles: const [Known(StepRole.negativeCheck)],
    durations: [DefaultDuration(keepGoing: const Known(true))],
  );

  final negativeDefault = durationReadFrom(
    field10,
    r'(\d+) (seconds) for the negative check, as a maximum',
  );
  final positiveDefault = durationReadFrom(
    field10,
    r'(\d+) (minutes) for the positive check',
  );

  final subjects = [
    Subject(
      'sidewinder.R35, the negative check: a maximum that stops',
      timedOf(rowOf(sidewinder, 'sidewinder.R35')),
      durationReadFrom(pre17b, r'stops at (\d+) (seconds)'),
      keepGoing: false,
    ),
    Subject(
      'sidewinder.R37, the positive check: the default, with keep going',
      timedOf(rowOf(sidewinder, 'sidewinder.R37')),
      durationReadFrom(pre18, r'we default to (\d+) (minutes)'),
      keepGoing: true,
    ),
    Subject(
      'sidewinder.R46, the pre-breathe: a minimum, with keep going',
      timedOf(rowOf(sidewinder, 'sidewinder.R46')),
      durationReadFrom(preBreatheMinutes, r'a full (\d+) (minutes)'),
      keepGoing: true,
    ),
    Subject(
      'an invented negative check with no duration: the default',
      timedOf(gr1Row),
      negativeDefault,
      keepGoing: false,
    ),
    Subject(
      'an invented negative check, "default, keep going yes"',
      timedOf(gr1DefaultRow),
      negativeDefault,
      keepGoing: false,
    ),
  ];

  group('FIELD-10, the two default durations, $field10', () {
    test('FIELD-10: an invented row with the role of the negative check and '
        'no duration takes the default of the shipped file: the number and '
        'the kind of the sentence, from the general rule of the negative '
        'check', () {
      quoteOf(field10);
      final rule = cellTypes.generalRules.singleWhere(
        (g) => g.defaultFor == StepRole.negativeCheck,
      );
      for (final row in [gr1Row, gr1DefaultRow]) {
        final timed = timedOf(row);
        expect(timed.length, negativeDefault);
        expect(timed.duration.kind, DurationKind.maximum, reason: field10);
        expect(timed.duration.generalRule, rule.id);
        expect(timed.keepGoingOffered, isFalse);
      }
    });

    test('FIELD-10, PRE-18: the Sidewinder positive check R37 takes the '
        'default of the positive check of the shipped file, and keeps "keep '
        'going" as its row gives it ($pre18)', () {
      quoteOf(pre18);
      final rule = cellTypes.generalRules.singleWhere(
        (g) => g.defaultFor == StepRole.positiveCheck,
      );
      final timed = timedOf(rowOf(sidewinder, 'sidewinder.R37'));
      expect(timed.length, positiveDefault);
      expect(
        timed.length,
        durationReadFrom(pre18, r'we default to (\d+) (minutes)'),
      );
      expect(timed.duration.generalRule, rule.id);
      expect(timed.keepGoingOffered, isTrue);
    });
  });

  group('the timeline of each timed row, with a controlled clock', () {
    for (final s in subjects) {
      group(s.name, () {
        final timed = s.timed;
        final started = startTimer(timed, TimerRecord.none, t0)!;

        test('its duration is the one of the sentence', () {
          expect(timed.length, s.expected);
          expect(timed.duration.asDuration, s.expected);
        });

        test('FIELD-09 (the part of the model: the duration is given and a '
            'timer is offered, not imposed), $field09: before a start, '
            'ready, and nothing is recorded', () {
          quoteOf(field09);
          expect(timerPhase(timed, TimerRecord.none, t0), const TimerReady());
          expect(settleTimer(timed, TimerRecord.none, t0), isNull);
          expect(stopTimer(timed, TimerRecord.none, t0), isNull);
          expect(canStart(const TimerReady()), isTrue);
        });

        test('a start records its instant and no time held', () {
          expect(started, TimerRecord(startedAt: t0, held: null));
          expect(started.held, isNull);
        });

        test('running: the time elapsed and the time left, from the start', () {
          final half = s.expected ~/ 2;
          final phase = timerPhase(timed, started, t0.add(half));
          expect(
            phase,
            TimerRunning(
              elapsed: half,
              remaining: s.expected - half,
              endsAt: t0.add(s.expected),
              clockMovedBack: false,
            ),
          );
          expect(canStop(phase), isTrue);
          expect(canStart(phase), isFalse);
        });

        test('one microsecond before the end, the time left shown is one '
            'second, never zero', () {
          final phase = timerPhase(
            timed,
            started,
            t0.add(s.expected - oneMicrosecond),
          ) as TimerRunning;
          expect(phase.remaining, oneMicrosecond);
          expect(phase.shownRemaining, const Duration(seconds: 1));
          expect(phase.shownElapsed, s.expected - const Duration(seconds: 1));
        });

        test('FIELD-45, $field45: at its end the timer ends by itself, and '
            'the time held is the duration EXACTLY, to the microsecond', () {
          quoteOf(field45);
          final atEnd = t0.add(s.expected);
          expect(
            timerPhase(timed, started, atEnd),
            TimerReached(recorded: false, keepGoing: s.keepGoing),
          );
          final settled = settleTimer(timed, started, atEnd)!;
          expect(settled.held, s.expected);
          expect(settled.held!.inMicroseconds, s.expected.inMicroseconds);
          expect(settled.startedAt, t0);
          expect(timed.duration.reachedBy(settled.held!), isTrue);
        });

        test('FIELD-45: an end seen an hour late records the duration, '
            'never the time to now', () {
          final late = t0.add(s.expected + const Duration(hours: 1));
          expect(settleTimer(timed, started, late)!.held, s.expected);
          expect(stopTimer(timed, started, late)!.held, s.expected);
        });

        test('FIELD-45: stopped by the diver before its end, the time '
            'elapsed is recorded, and it did not reach the duration', () {
          final stopAt = s.expected - const Duration(milliseconds: 1);
          final stopped = stopTimer(timed, started, t0.add(stopAt))!;
          expect(stopped, TimerRecord(startedAt: t0, held: stopAt));
          final phase = timerPhase(timed, stopped, t0.add(s.expected));
          expect(phase, TimerStopped(held: stopAt, reached: false));
          expect(canStart(phase), isTrue, reason: 'run again');
          expect(canStop(phase), isFalse);
        });

        final recorded = TimerRecord(startedAt: t0, held: s.expected);
        test('FIELD-41, $field41: once ended, "keep going" is offered only '
            'where the duration is not a maximum', () {
          quoteOf(field41);
          expect(
            timerPhase(timed, recorded, t0.add(s.expected)),
            TimerReached(recorded: true, keepGoing: s.keepGoing),
          );
          expect(
            timed.keepGoingOffered,
            timed.duration.kind != DurationKind.maximum &&
                timed.duration.keepGoing == KeepGoing.offered,
          );
          if (timed.duration.kind == DurationKind.maximum) {
            expect(s.keepGoing, isFalse, reason: field41);
          }
        });

        test('FIELD-41: "keep going" asked by the screen counts on only '
            'where it is offered; a maximum stays stopped at its end', () {
          final later = t0.add(s.expected + const Duration(seconds: 7));
          final phase = timerPhase(timed, recorded, later, keptGoing: true);
          final stop = stopTimer(timed, recorded, later, keptGoing: true);
          if (s.keepGoing) {
            expect(
              phase,
              TimerKeepingGoing(s.expected + const Duration(seconds: 7)),
            );
            expect(
              stop!.held,
              s.expected + const Duration(seconds: 7),
              reason: 'FIELD-45: the time really held',
            );
          } else {
            expect(phase, TimerReached(recorded: true, keepGoing: false));
            expect(stop, isNull, reason: 'the time held stays the duration');
          }
        });
      });
    }
  });

  group('the Sidewinder rows', () {
    test('PRE-17b, $pre17b: the timer of the negative check R35 stops at '
        'the number of the sentence, and "keep going" is never offered', () {
      final s = subjects.first;
      final late = t0.add(s.expected + const Duration(minutes: 5));
      final started = startTimer(s.timed, TimerRecord.none, t0)!;
      expect(
        timerPhase(s.timed, started, late, keptGoing: true),
        const TimerReached(recorded: false, keepGoing: false),
      );
      expect(
        stopTimer(s.timed, started, late, keptGoing: true)!.held,
        s.expected,
      );
      expect(s.timed.duration.kind, DurationKind.maximum);
    });

    test('FIELD-11, $field11: the pre-breathe R46 of the shipped Sidewinder '
        'has its timer, for its own role', () {
      quoteOf(field11);
      final row = rowOf(sidewinder, 'sidewinder.R46');
      expect(row.roles, const [Known(StepRole.preBreathe)]);
      expect(rowTimerOf(row, cellTypes), isA<TimedRow>());
      expect(
        (rowTimerOf(row, cellTypes) as TimedRow).duration,
        resolveDuration(row, StepRole.preBreathe, cellTypes),
      );
    });

    test('FIELD-09: the rows of the shipped Sidewinder that have a timer '
        'are exactly its rows with a duration or with the role of a check '
        '(R35, R37, R46 on docs/content/sidewinder.md); the others, the '
        'oxygen flush R42 among them, offer none', () {
      final timed = <String>{};
      for (final list in sidewinder.lists) {
        for (final row in rowsOf(list)) {
          final timer = rowTimerOf(row, cellTypes);
          final hasDuration =
              row.durations.isNotEmpty ||
              row.roles.any(
                (r) =>
                    r.valueOrNull == StepRole.negativeCheck ||
                    r.valueOrNull == StepRole.positiveCheck,
              );
          if (hasDuration) {
            expect(timer, isA<TimedRow>(), reason: row.id);
            timed.add(row.id);
          } else {
            expect(timer, const NoTimer(), reason: row.id);
          }
        }
      }
      expect(timed, {'sidewinder.R35', 'sidewinder.R37', 'sidewinder.R46'});
      expect(
        rowTimerOf(rowOf(sidewinder, 'sidewinder.R42'), cellTypes),
        const NoTimer(),
      );
    });
  });
}
