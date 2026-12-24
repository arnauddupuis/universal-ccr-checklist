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

// The decision table of the planner of the cell reminders, row by row
// (docs/step-7/cell-reminders.md, section 2). Every date, cell, row and key
// is a TEST FIXTURE, invented; the days are those that ageLimitDates gives
// on the invented file "F" (test/rules/support/trial.dart): LV21 is 7
// months from the installation, its time before 2 months (GR4) at the
// level warning (GR5). Cell 1 is installed 2024-06-01 and has no
// manufacture date, so that LV22 has no day and only LV21 calls for a
// reminder: its time before starts 2024-11-01 and the limit is reached
// 2025-01-01 (R13 of docs/step-7/rules.md).
//
// The requirements are named by the tests of the scheduler
// (cell_reminders_test.dart) and of the shipped file; these rows name the
// decision of each row.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart'
    show CellNotification, NotificationState;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_facts.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_plan.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';

import '../rules/support/trial.dart';
import 'support.dart';

const lv21Key = 'cell-types.LV21';
const lv22Key = 'cell-types.LV22';

void main() {
  final file = Trial().cellTypes();
  final cell = Run.cell(1, 1, installed: '2024-06-01', manufacture: null);
  final installed = reminderCellOf(file, cell);
  final d = nearingDayOf(installed.dates!, lv21Key);
  final reached =
      ((installed.dates!.limits.first.schedule as AgeDated).reachedFrom
              as AgeDayGiven)
          .day!;
  final other = plusDays(d, 10);

  test('the fixture: the day of the reminder and the day the limit is '
      'reached are those of R13 (invented file F)', () {
    expect(d, d0('2024-11-01'));
    expect(reached, d0('2025-01-01'));
    expect(
      installed.dates!.limits.map((e) => (e.levelKey, e.schedule.runtimeType)),
      [(lv21Key, AgeDated), (lv22Key, AgeNoDate)],
    );
  });

  /// A remembered reminder of cell 1, LV21.
  CellNotification row(
    int id,
    CalendarDate day,
    NotificationState state, {
    int cellId = 1,
    String levelKey = lv21Key,
  }) => CellNotification(
    id: id,
    cellId: cellId,
    levelKey: levelKey,
    nearingStart: day,
    state: state,
  );
  const scheduled = NotificationState.scheduled;
  const shown = NotificationState.shown;

  ReminderInput input(
    DateTime now, {
    bool permitted = true,
    List<CellNotification> rows = const [],
    List<int> pending = const [],
    List<ReminderCell>? cells,
  }) => ReminderInput(
    now: now,
    permitted: permitted,
    installed: cells ?? [installed],
    remembered: rows,
    pending: [for (final k in pending) NotificationKey(k)],
  );

  // Today before the day of the reminder (Ta), on it before and after its
  // time (Tb), after it with the limit not reached (Tc), on the limit (Td).
  final ta = at(plusDays(d, -1), 12, 0);
  final tc = at(plusDays(d, 3), 12, 0);
  final td = at(reached, 12, 0);

  group('permitted, the day of the reminder is to come (Ta):', () {
    test('nothing remembered: it is scheduled (D40 (l))', () {
      expect(plan(input(ta)), ['new LV21 2024-11-01']);
    });

    test('scheduled for that day and listed: scheduled again under its key, '
        'with the texts and the zone of this pass (D40 (l), D41 (k))', () {
      expect(plan(input(ta, rows: [row(5, d, scheduled)], pending: [5])), [
        'again 5 LV21 2024-11-01',
      ]);
    });

    test('scheduled for that day and not listed (the storage of the plugin '
        'was cleared, or a file imported): scheduled again (D41 (g))', () {
      expect(plan(input(ta, rows: [row(5, d, scheduled)])), [
        'again 5 LV21 2024-11-01',
      ]);
    });

    test('scheduled for another day (a corrected date or an edited level '
        'moved it): the old one cancelled before it is forgotten, the new '
        'day scheduled (D40 (l), D41 (i))', () {
      expect(plan(input(ta, rows: [row(5, other, scheduled)], pending: [5])), [
        'cancel 5 pending',
        'forget c1 LV21',
        'new LV21 2024-11-01',
      ]);
    });

    test('two scheduled rows of one level, for that day and for another day '
        '(no pass leaves this): both cancelled and forgotten, the day '
        'scheduled again under a new key, so that the alarm of the other day '
        'cannot ring (D40 (l), D41 (i))', () {
      expect(
        plan(
          input(
            ta,
            rows: [row(5, d, scheduled), row(6, other, scheduled)],
            pending: [5, 6],
          ),
        ),
        [
          'cancel 5 pending',
          'cancel 6 pending',
          'forget c1 LV21',
          'new LV21 2024-11-01',
        ],
      );
    });

    test('shown for that day (only with a clock set back): nothing, never '
        'twice (D40 (l))', () {
      expect(plan(input(ta, rows: [row(5, d, shown)])), isEmpty);
    });

    test('shown only for another day: the new day is scheduled, and not '
        'shown if its moment passes during the pass (D41 (i), D43 (y))', () {
      expect(plan(input(ta, rows: [row(5, other, shown)])), [
        'new LV21 2024-11-01 (not shown if passed)',
      ]);
    });
  });

  group('permitted, on the day of the reminder (Tb):', () {
    test('one minute before its time: scheduled', () {
      expect(plan(input(at(d, 8, 59))), ['new LV21 2024-11-01']);
    });

    test('at its time: its moment has passed, it is shown at once', () {
      expect(plan(input(at(d, 9, 0))), ['show LV21 2024-11-01']);
    });
  });

  group('permitted, the time before has started and the limit is not '
      'reached (Tc):', () {
    test('nothing remembered: shown at once (D40 (l))', () {
      expect(plan(input(tc)), ['show LV21 2024-11-01']);
    });

    test('scheduled for that day and still listed: shown at once, under '
        'the same key, since nothing was shown for it (D40 (l), D45 (m)); '
        'the show cancels the alarm of that key first, so nothing is '
        'cancelled or forgotten here', () {
      expect(plan(input(tc, rows: [row(5, d, scheduled)], pending: [5])), [
        'show LV21 2024-11-01',
      ]);
    });

    test('the same with a reminder shown for an earlier day (the day then '
        'moved): shown at once too, since its day was scheduled while it was '
        'to come (D43 (y)) and nothing was shown for it (D45 (m))', () {
      expect(
        plan(
          input(
            tc,
            rows: [row(5, d, scheduled), row(6, plusDays(d, -20), shown)],
            pending: [5],
          ),
        ),
        ['show LV21 2024-11-01'],
      );
    });

    test('scheduled for that day and no longer listed: it fired, recorded '
        'as shown and not shown again (D43 (x))', () {
      expect(plan(input(tc, rows: [row(5, d, scheduled)])), ['mark 5']);
    });

    test('scheduled for another day still to come: cancelled, forgotten, '
        'and shown at once since nothing was ever shown (D43 (y))', () {
      expect(plan(input(tc, rows: [row(5, other, scheduled)], pending: [5])), [
        'cancel 5 pending',
        'forget c1 LV21',
        'show LV21 2024-11-01',
      ]);
    });

    test('scheduled for an earlier day whose alarm fired: recorded as '
        'shown, so the new day is not shown (D43 (x), (y))', () {
      final earlier = plusDays(d, -2);
      expect(plan(input(tc, rows: [row(5, earlier, scheduled)])), ['mark 5']);
    });

    test('shown for that day: nothing (D40 (l))', () {
      expect(plan(input(tc, rows: [row(5, d, shown)])), isEmpty);
    });

    test('shown only for another day: the moved day is past, and something '
        'was shown for this cell and limit: nothing (D43 (y))', () {
      expect(plan(input(tc, rows: [row(5, other, shown)])), isEmpty);
    });

    test('the day before the limit is reached: still shown at once', () {
      expect(plan(input(at(plusDays(reached, -1), 23, 59))), [
        'show LV21 2024-11-01',
      ]);
    });

    test('two scheduled rows for one level, which no pass leaves: both '
        'cancelled and forgotten, the day shown once (its alarm is '
        'cancelled first)', () {
      expect(
        plan(
          input(
            tc,
            rows: [row(5, d, scheduled), row(6, other, scheduled)],
            pending: [5, 6],
          ),
        ),
        [
          'cancel 5 pending',
          'cancel 6 pending',
          'forget c1 LV21',
          'show LV21 2024-11-01',
        ],
      );
    });
  });

  group('the limit is reached (Td): no notification (D40 (l))', () {
    test('nothing remembered: nothing', () {
      expect(plan(input(td)), isEmpty);
    });

    test('scheduled and listed: cancelled and forgotten', () {
      expect(plan(input(td, rows: [row(5, d, scheduled)], pending: [5])), [
        'cancel 5 pending',
        'forget c1 LV21',
      ]);
    });

    test('scheduled, fired: recorded as shown (D43 (x)), nothing else', () {
      expect(plan(input(td, rows: [row(5, d, scheduled)])), ['mark 5']);
    });

    test('shown: nothing', () {
      expect(plan(input(td, rows: [row(5, d, shown)])), isEmpty);
    });
  });

  group('not permitted: no alarm, nothing remembered, what waits is '
      'counted (D43 (w))', () {
    test('to come, nothing remembered: waits', () {
      expect(plan(input(ta, permitted: false)), ['wait LV21 2024-11-01']);
    });

    test('to come, scheduled and listed: cancelled, forgotten, waits', () {
      expect(
        plan(
          input(
            ta,
            permitted: false,
            rows: [row(5, d, scheduled)],
            pending: [5],
          ),
        ),
        ['cancel 5 pending', 'forget c1 LV21', 'wait LV21 2024-11-01'],
      );
    });

    test('passed, scheduled and no longer listed: forgotten, never '
        'recorded as shown (D41 (l)), and waits: shown once permitted', () {
      expect(plan(input(tc, permitted: false, rows: [row(5, d, scheduled)])), [
        'cancel 5',
        'forget c1 LV21',
        'wait LV21 2024-11-01',
      ]);
    });

    test('passed, shown for another day: nothing waits (D43 (y))', () {
      expect(
        plan(input(tc, permitted: false, rows: [row(5, other, shown)])),
        isEmpty,
      );
    });

    test('to come, shown for another day: waits (D41 (i))', () {
      expect(plan(input(ta, permitted: false, rows: [row(5, other, shown)])), [
        'wait LV21 2024-11-01',
      ]);
    });

    test('shown for that day, or the limit reached: nothing waits', () {
      expect(
        plan(input(ta, permitted: false, rows: [row(5, d, shown)])),
        isEmpty,
      );
      expect(plan(input(td, permitted: false)), isEmpty);
    });
  });

  group('the keys the phone lists (D41 (f), (g)):', () {
    test('a key of the range of the rows that no row holds is cancelled; a '
        'key of the other range is never touched', () {
      expect(
        plan(
          input(
            ta,
            rows: [row(5, d, scheduled)],
            pending: [5, 77, NotificationKey.othersMinimum + 1],
          ),
        ),
        ['cancel 77 pending', 'again 5 LV21 2024-11-01'],
      );
    });

    test('the largest key of the rows is swept, the smallest of the other '
        'range is not', () {
      expect(
        plan(
          input(
            ta,
            cells: const [],
            pending: [
              NotificationKey.rowsMaximum,
              NotificationKey.othersMinimum,
            ],
          ),
        ),
        ['cancel ${NotificationKey.rowsMaximum} pending'],
      );
    });

    test('a listed key whose row was shown is cancelled: it would show '
        'twice', () {
      expect(plan(input(ta, rows: [row(5, other, shown)], pending: [5])), [
        'cancel 5 pending',
        'new LV21 2024-11-01 (not shown if passed)',
      ]);
    });
  });

  group('a cell that is no longer an installed cell of a unit that is not '
      'archived (removed, changed, its unit archived: D40 (l), D43 (z), '
      '(ab)):', () {
    test('its scheduled reminders are cancelled and forgotten, and what '
        'was shown leaves the shade and stays recorded', () {
      expect(
        plan(
          input(
            ta,
            cells: const [],
            rows: [row(5, d, scheduled), row(6, other, shown)],
            pending: [5],
          ),
        ),
        ['cancel 5 pending', 'cancel 6', 'forget c1 all'],
      );
    });

    test('a scheduled one that fired is recorded as shown first, then '
        'leaves the shade', () {
      expect(plan(input(tc, cells: const [], rows: [row(5, d, scheduled)])), [
        'mark 5',
        'cancel 5',
      ]);
    });

    test('not permitted: cancelled and forgotten, nothing recorded', () {
      expect(
        plan(
          input(
            tc,
            permitted: false,
            cells: const [],
            rows: [row(5, d, scheduled)],
          ),
        ),
        ['cancel 5', 'forget c1 all'],
      );
    });
  });

  group('a level that the dates of the cell no longer list (its type '
      'corrected, a hardware option removed):', () {
    test('its scheduled reminder is cancelled and forgotten; what was shown '
        'stays', () {
      expect(
        plan(
          input(
            ta,
            rows: [
              row(5, d, scheduled, levelKey: 'cell-types.LV27'),
              row(6, d, shown, levelKey: 'cell-types.LV28'),
            ],
            pending: [5],
          ),
        ),
        ['cancel 5 pending', 'forget c1 LV27', 'new LV21 2024-11-01'],
      );
    });

    test('the type of the cell unknown to the file: nothing scheduled, the '
        'scheduled ones cancelled', () {
      final unknown = reminderCellOf(file, cell, type: 'cell-types.CT99');
      expect(
        unknown.dates!.notDated,
        const Because(NotJudgedReason.cellTypeUnknown),
      );
      expect(
        plan(
          input(
            ta,
            cells: [unknown],
            rows: [row(5, d, scheduled)],
            pending: [5],
          ),
        ),
        ['cancel 5 pending', 'forget c1 LV21'],
      );
    });
  });

  group('the cell types file could not be built (no day is known):', () {
    final undated = ReminderCell(
      unitId: 1,
      unitName: 'Fixture unit',
      cellId: 1,
      position: 1,
      typeKey: 'cell-types.CT21',
      dates: null,
    );

    test('permitted: a fired alarm is recorded; nothing else is touched', () {
      expect(
        plan(
          input(
            tc,
            cells: [undated],
            rows: [row(5, d, scheduled), row(6, other, scheduled)],
            pending: [6, 77],
          ),
        ),
        ['mark 5', 'cancel 77 pending'],
      );
    });

    test('not permitted: the scheduled ones are cancelled and forgotten '
        '(D43 (w))', () {
      expect(
        plan(
          input(
            ta,
            permitted: false,
            cells: [undated],
            rows: [row(5, d, scheduled)],
            pending: [5],
          ),
        ),
        ['cancel 5 pending', 'forget c1 all'],
      );
    });
  });

  group('a schedule that calls for no reminder schedules nothing, and its '
      'scheduled reminder is cancelled (D40 (l), D41 (h), D43 (aa)):', () {
    final from = d0('2024-06-01');
    final limit = d0('2025-01-01');
    ReminderCell withSchedule(AgeSchedule schedule) => ReminderCell(
      unitId: 1,
      unitName: 'Fixture unit',
      cellId: 1,
      position: 1,
      typeKey: 'cell-types.CT21',
      dates: CellAgeDates([
        AgeLimitDates(lv21Key, Quantity.ageFromInstallation, schedule),
      ]),
    );
    AgeDated dated({
      AgeDay? nearingFrom,
      AgeLevel? nearingLevel,
      AgeDay? reachedFrom,
    }) => AgeDated(
      from: from,
      limitDate: limit,
      limitDateRaises: true,
      reachedFrom: reachedFrom ?? AgeDayGiven(limit),
      reachedLevel: AgeWarningLevel(WarningLevel.critical),
      nearingFrom: nearingFrom,
      nearingLevel: nearingLevel,
      editedByUser: false,
    );

    final cases = <String, AgeSchedule>{
      'a time before given with no day (never given today: checked)': dated(
        nearingFrom: const AgeDayGiven(null),
        nearingLevel: AgeWarningLevel(WarningLevel.info),
      ),
      'a time before not decided': dated(
        nearingFrom: const AgeDayNotDecided(WaitsFor('cell-types.Q26')),
        nearingLevel: AgeWarningLevel(WarningLevel.info),
      ),
      'no time before': dated(),
      'the level of the time before not decided (D43 (aa))': dated(
        nearingFrom: AgeDayGiven(d),
        nearingLevel: const AgeLevelNotDecided(
          Because(NotJudgedReason.generalRuleMissing),
        ),
      ),
      'a level on the low side': AgeDatedLow(
        from: from,
        limitDate: limit,
        limitDateRaises: true,
        level: AgeWarningLevel(WarningLevel.critical),
      ),
      'never reached': const AgeNeverReached(),
      'no date': const AgeNoDate(WarningCause.cellInstallationDateMissing),
      'not dated': const AgeNotDated(WaitsFor('cell-types.Q66')),
    };
    for (final MapEntry(key: what, value: schedule) in cases.entries) {
      test(what, () {
        expect(plan(input(tc, cells: [withSchedule(schedule)])), isEmpty);
        expect(
          plan(
            input(
              ta,
              cells: [withSchedule(schedule)],
              rows: [row(5, d, scheduled)],
              pending: [5],
            ),
          ),
          ['cancel 5 pending', 'forget c1 LV21'],
        );
      });
    }

    test('a level that may be higher is scheduled, with its questions in '
        'the facts (D37 (c))', () {
      final steps = planCellReminders(
        input(
          ta,
          cells: [
            withSchedule(
              dated(
                nearingFrom: AgeDayGiven(d),
                nearingLevel: AgeWarningLevel(
                  WarningLevel.info,
                  mayBeHigher: const [WaitsFor('cell-types.Q41')],
                ),
              ),
            ),
          ],
        ),
      );
      final facts = (steps.single as ScheduleNew).facts;
      expect(facts.level, WarningLevel.info);
      expect(facts.levelMayBeHigher, const [WaitsFor('cell-types.Q41')]);
    });

    test('an open edge: the reminder stops on the limit date, the first '
        'day the limit may be reached (docs/step-7/rules.md, 2.9)', () {
      final open = withSchedule(
        dated(
          nearingFrom: AgeDayGiven(d),
          nearingLevel: AgeWarningLevel(WarningLevel.info),
          reachedFrom: const AgeDayNotDecided(WaitsFor('cell-types.Q53')),
        ),
      );
      expect(plan(input(at(plusDays(limit, -1), 12, 0), cells: [open])), [
        'show LV21 2024-11-01',
      ]);
      expect(plan(input(at(limit, 0, 0), cells: [open])), isEmpty);
    });

    test('a limit reached on no writable day: the reminder is still sent', () {
      final never = withSchedule(
        dated(
          nearingFrom: AgeDayGiven(d),
          nearingLevel: AgeWarningLevel(WarningLevel.info),
          reachedFrom: const AgeDayGiven(null),
        ),
      );
      expect(plan(input(tc, cells: [never])), ['show LV21 2024-11-01']);
    });
  });

  test('the steps come in the order they are taken: recorded, cancelled, '
      'forgotten, scheduled again, new, then what is only said', () {
    final second = reminderCellOf(
      file,
      Run.cell(2, 2, installed: '2024-06-01', manufacture: null),
      unitId: 1,
    );
    final steps = plan(
      input(
        tc,
        cells: [installed, second],
        rows: [
          row(5, d, scheduled, cellId: 9),
          row(6, other, scheduled, cellId: 2),
        ],
        pending: [6, 40],
      ),
    );
    expect(steps, [
      'mark 5',
      'cancel 40 pending',
      'cancel 5',
      'cancel 6 pending',
      'forget c2 LV21',
      'show LV21 2024-11-01',
      'show LV21 2024-11-01',
    ]);
  });

  test('the facts hold what the rules and the data gave, nothing else', () {
    final facts = (planCellReminders(input(ta)).single as ScheduleNew).facts;
    final s = installed.dates!.limits.first.schedule as AgeDated;
    expect(facts.unitId, 1);
    expect(facts.unitName, 'Fixture unit');
    expect(facts.cellId, 1);
    expect(facts.position, 1);
    expect(facts.typeKey, 'cell-types.CT21');
    expect(facts.levelKey, lv21Key);
    expect(facts.quantity, Quantity.ageFromInstallation);
    expect(facts.day, (s.nearingFrom! as AgeDayGiven).day);
    expect(facts.level, (s.nearingLevel! as AgeWarningLevel).level);
    expect(facts.levelMayBeHigher, isEmpty);
    expect(facts.limitDate, s.limitDate);
    expect(facts.reachedFrom, s.reachedFrom);
    expect(facts.editedByUser, isFalse);
  });

  test('the planner reads no clock: the same input gives the same steps', () {
    final i = input(tc, rows: [row(5, other, scheduled)], pending: [5]);
    expect(planCellReminders(i), planCellReminders(i));
  });

  test('the cells and the steps are values, compared field by field', () {
    final facts = (planCellReminders(input(ta)).single as ScheduleNew).facts;
    final same = reminderCellOf(file, cell);
    expect(same, installed);
    expect(same.hashCode, installed.hashCode);
    expect(reminderCellOf(file, cell, unitName: 'Other fixture'), isNot(same));
    final r = row(5, d, scheduled);
    final steps = <ReminderStep Function(int)>[
      (k) => MarkShown(row(k, d, scheduled)),
      (k) => CancelKey(NotificationKey(k), wasPending: true),
      (k) => ForgetScheduled(k, levelKey: lv21Key),
      (k) => ScheduleAgain(k, facts),
      (k) => ScheduleNew(facts, showIfPassed: k.isEven),
      (k) => ShowNow(k == 5 ? facts : facts.withDay(other)),
      (k) => WaitForPermission(k == 5 ? facts : facts.withDay(other)),
    ];
    for (final make in steps) {
      expect(make(5), make(5));
      expect(make(5).hashCode, make(5).hashCode);
      expect(make(5), isNot(make(6)));
    }
    expect(MarkShown(r).row, r);
  });
}

extension on CellReminderFacts {
  /// The same facts on [day]: an invented variant.
  CellReminderFacts withDay(CalendarDate day) => CellReminderFacts(
    unitId: unitId,
    unitName: unitName,
    cellId: cellId,
    position: position,
    typeKey: typeKey,
    levelKey: levelKey,
    quantity: quantity,
    day: day,
    level: level,
    levelMayBeHigher: levelMayBeHigher,
    limitDate: limitDate,
    reachedFrom: reachedFrom,
    editedByUser: editedByUser,
  );
}

/// An invented date.
CalendarDate d0(String text) => d(text);
