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

// The timers of a run as its view carries them (lib/rules/timer_model.dart,
// StepTimer): the runs repository builds each timer ONCE with rowTimerOf on
// the frozen row and cell types, and the screens settle and close the timers
// from what the view carries, with settleStepTimers and stepTimersAtClosing
// (docs/step-7/reviews/m5/wave-1-review-t.md, "Should be corrected" 1).
//
// On the REAL generated Sidewinder and cell types files, decoded as shipped.
// The instants are INVENTED fixtures; each time held is computed from the
// duration the rules read in the file (TimedRow.length), never typed.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/timer_model.dart';

import 'support/timer_fixtures.dart';

void main() {
  final cellTypes = shippedCellTypes();
  final sidewinder = shippedSidewinder();
  final list = listHolding(sidewinder, 'sidewinder.R35');
  RowTimer timerOf(String id) => rowTimerOf(rowOf(sidewinder, id), cellTypes);
  final negative = timerOf('sidewinder.R35') as TimedRow;
  final positive = timerOf('sidewinder.R37') as TimedRow;
  final preBreathe = timerOf('sidewinder.R46') as TimedRow;
  TimerRecord start(TimedRow timed, DateTime at) =>
      startTimer(timed, TimerRecord.none, at)!;

  final now = t0.add(const Duration(hours: 2));
  final positiveStart = now.subtract(positive.length ~/ 2);
  final records = {
    'sidewinder.R35': start(negative, t0),
    'sidewinder.R37': start(positive, positiveStart),
    'sidewinder.R46': TimerRecord(startedAt: t0, held: preBreathe.length ~/ 3),
    'sidewinder.R42': TimerRecord(startedAt: t0),
  };
  // What the view of the run carries, in the order of its rows.
  final carried = [
    for (final id in [
      'sidewinder.R35',
      'sidewinder.R37',
      'sidewinder.R42',
      'sidewinder.R46',
    ])
      StepTimer(stepKey: id, timer: timerOf(id), record: records[id]!),
  ];

  test('settled from what the view carries, the timers give what the frozen '
      'list gives: one end written at its end, one timer still running', () {
    final fromView = settleStepTimers(carried, now);
    expect(
      fromView,
      settleTimers(
        list: list,
        cellTypes: cellTypes,
        records: records,
        now: now,
      ),
    );
    expect(fromView.writes, [
      TimerWrite(
        'sidewinder.R35',
        TimerRecord(startedAt: t0, held: negative.length),
      ),
    ]);
    expect(fromView.running, [
      RunningTimer('sidewinder.R37', positiveStart.add(positive.length)),
    ]);
  });

  test('closed from what the view carries, the timers give what the frozen '
      'list gives', () {
    expect(
      stepTimersAtClosing(carried, now),
      timersAtClosing(
        list: list,
        cellTypes: cellTypes,
        records: records,
        now: now,
      ),
    );
  });

  test('a step whose timer is not a timed row, or that ran no timer, gives '
      'nothing, whatever its record holds', () {
    for (final timer in <RowTimer>[
      const NoTimer(),
      const TimerNotDecided(WaitsFor('invented.Q1')),
      const TimerNotSupported(TimerUnsupported.severalRoles),
    ]) {
      final steps = [
        StepTimer(
          stepKey: 'invented.R1',
          timer: timer,
          record: TimerRecord(startedAt: t0),
        ),
      ];
      expect(settleStepTimers(steps, now), TimerSettlement(const [], const []));
      expect(stepTimersAtClosing(steps, now), isEmpty);
    }
    final notRun = [
      StepTimer(
        stepKey: 'sidewinder.R35',
        timer: negative,
        record: TimerRecord.none,
      ),
    ];
    expect(settleStepTimers(notRun, now), TimerSettlement(const [], const []));
    expect(stepTimersAtClosing(notRun, now), isEmpty);
  });

  test('a step timer is compared by what it holds', () {
    StepTimer make() => StepTimer(
      stepKey: 'sidewinder.R35',
      timer: negative,
      record: TimerRecord(startedAt: t0),
    );
    expect(make(), make());
    expect(make().hashCode, make().hashCode);
    expect(
      make(),
      isNot(
        StepTimer(
          stepKey: 'sidewinder.R35',
          timer: negative,
          record: TimerRecord.none,
        ),
      ),
    );
    expect(
      make(),
      isNot(
        StepTimer(
          stepKey: 'sidewinder.R35',
          timer: const TimerNotDecided(
            Because(NotJudgedReason.generalRuleMissing),
          ),
          record: TimerRecord(startedAt: t0),
        ),
      ),
    );
  });
}
