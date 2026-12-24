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

/// The planner of the reminders of the age of the cells: from what the data
/// holds, what the phone lists and the moment of the pass, the steps that
/// make the reminders of the phone what they must be. It reads no clock and
/// no file, and calls nothing: [planCellReminders] is a function of its
/// input. `CellReminderScheduler` reads the input and takes the steps.
///
/// Its decision table is docs/step-7/cell-reminders.md, section 2, row by
/// row, each with the decision that fixes it (D40 (l), D41 (f) to (l), D43
/// (w) to (ab)). The days and levels are those of `ageLimitDates` of
/// lib/rules: nothing of the calendar or of the general rules is computed
/// here (docs/step-7/rules.md, 2.9).
library;

import '../core/dates/calendar_date.dart';
import '../data/db/local_database.dart'
    show CellNotification, NotificationState;
import '../data/format/format_values.dart';
import '../platform/notifications/notifications.dart' show NotificationKey;
import '../rules/cell_age.dart';
import 'cell_reminder_facts.dart';

/// An installed cell (no removal date) of a unit that is not archived, with
/// the dates that `ageLimitDates` gives it.
final class ReminderCell extends FormatValue {
  /// The cell [cellId] of the unit [unitId].
  const ReminderCell({
    required this.unitId,
    required this.unitName,
    required this.cellId,
    required this.position,
    required this.typeKey,
    required this.dates,
  });

  /// Its unit.
  final int unitId;

  /// The name of its unit.
  final String unitName;

  /// The cell.
  final int cellId;

  /// Its position.
  final int position;

  /// The key of its cell type.
  final String typeKey;

  /// Its dates, or null when the cell types file could not be built: its
  /// reminders are then left as they are (only what needs no date is done).
  final CellAgeDates? dates;

  @override
  List<Object?> get props => [
    unitId,
    unitName,
    cellId,
    position,
    typeKey,
    dates,
  ];
}

/// Everything one pass of the planner reads.
final class ReminderInput {
  /// The input of a pass at [now].
  ReminderInput({
    required this.now,
    required this.permitted,
    required List<ReminderCell> installed,
    required List<CellNotification> remembered,
    required Iterable<NotificationKey> pending,
  }) : installed = List.unmodifiable(installed),
       remembered = List.unmodifiable(remembered),
       pending = Set.unmodifiable(pending);

  /// The moment of the pass, in the local time zone.
  final DateTime now;

  /// The day of the pass.
  CalendarDate get today => CalendarDate.fromDateTime(now);

  /// Whether the phone lets the application post notifications.
  final bool permitted;

  /// The installed cells of the units that are not archived. A remembered
  /// reminder of any other cell (removed, of an archived unit, gone) is
  /// treated as the reminder of a removed cell (decision D43 (z)).
  final List<ReminderCell> installed;

  /// Every remembered reminder (`LocalDatabase.cellNotifications`).
  final List<CellNotification> remembered;

  /// The keys of the notifications that the phone lists as pending
  /// (`Notifications.pending`), of both ranges.
  final Set<NotificationKey> pending;
}

/// One step of a pass. The planner gives them in the order they are taken:
/// [MarkShown], then [CancelKey], then [ForgetScheduled], then
/// [ScheduleAgain], then [ScheduleNew] and [ShowNow], then the step that
/// does nothing but say why ([WaitForPermission]). No step leaves a
/// reminder to the alarm of the phone (decision D45 (m)).
sealed class ReminderStep extends FormatValue {
  const ReminderStep();
}

/// The remembered alarm [row] fired: its moment has passed and the phone no
/// longer lists it. It is recorded as shown, and not shown again (decision
/// D43 (x)).
final class MarkShown extends ReminderStep {
  /// Records [row] as shown.
  const MarkShown(this.row);

  /// The remembered reminder, as it is remembered (scheduled).
  final CellNotification row;

  @override
  List<Object?> get props => [row];
}

/// Cancels the notification [key]: pending, its alarm; shown, it leaves the
/// notification shade.
final class CancelKey extends ReminderStep {
  /// Cancels [key]; [wasPending] when the phone listed it.
  const CancelKey(this.key, {required this.wasPending});

  /// The key, always of the range of the rows (decision D41 (f)).
  final NotificationKey key;

  /// Whether the phone listed it as pending.
  final bool wasPending;

  @override
  List<Object?> get props => [key, wasPending];
}

/// Forgets the remembered reminders of the cell [cellId] that are
/// scheduled, of the level [levelKey] only when it is given; what was shown
/// is kept (`LocalDatabase.forgetScheduledCellNotifications`). Every key
/// forgotten here was cancelled by a [CancelKey] before.
final class ForgetScheduled extends ReminderStep {
  /// Forgets the scheduled reminders of [cellId] ([levelKey]).
  const ForgetScheduled(this.cellId, {this.levelKey});

  /// The cell.
  final int cellId;

  /// The level, or null for every level of the cell.
  final String? levelKey;

  @override
  List<Object?> get props => [cellId, levelKey];
}

/// Schedules again, under the key of the remembered row [rowId], the
/// reminder of [facts]: the same day, with the texts and the time zone of
/// this pass (decision D40 (l): "Everything is scheduled again at each
/// start, in the language of that moment"; D41 (k)). When the phone says
/// that its moment has passed (the clock went past the time of the reminder
/// during the pass), it is shown at once under the same key (D40 (l), D45
/// (m)): the day was scheduled while it was to come, and nothing was shown
/// for it.
final class ScheduleAgain extends ReminderStep {
  /// Schedules [facts] again under [rowId].
  const ScheduleAgain(this.rowId, this.facts);

  /// The remembered row, whose identifier is the key.
  final int rowId;

  /// What the reminder is about.
  final CellReminderFacts facts;

  @override
  List<Object?> get props => [rowId, facts];
}

/// Remembers the reminder of [facts] as scheduled, then schedules it under
/// the key of its row. When the phone says that its moment has passed (the
/// clock went past the time of the reminder during the pass), it is shown at
/// once only when [showIfPassed] (decision D43 (y)).
final class ScheduleNew extends ReminderStep {
  /// Schedules [facts].
  const ScheduleNew(this.facts, {required this.showIfPassed});

  /// What the reminder is about.
  final CellReminderFacts facts;

  /// Whether nothing was ever shown for its cell and its level.
  final bool showIfPassed;

  @override
  List<Object?> get props => [facts, showIfPassed];
}

/// Remembers the reminder of [facts] as scheduled, shows it at once, and
/// records it as shown only when the phone showed it (decision D41 (l));
/// otherwise forgets it. A row already scheduled for the same cell, level
/// and day is written over and keeps its key, and showing cancels the
/// pending notification of that key first, so the alarm of the phone
/// cannot show it a second time (decision D45 (m)).
final class ShowNow extends ReminderStep {
  /// Shows [facts] now.
  const ShowNow(this.facts);

  /// What the reminder is about.
  final CellReminderFacts facts;

  @override
  List<Object?> get props => [facts];
}

/// Nothing is done: the reminder of [facts] would be scheduled or shown if
/// the phone let the application post notifications (decision D43 (w)).
final class WaitForPermission extends ReminderStep {
  /// Waits for the permission.
  const WaitForPermission(this.facts);

  /// What the reminder is about.
  final CellReminderFacts facts;

  @override
  List<Object?> get props => [facts];
}

/// The reminder that one age level of one cell calls for, and the first day
/// on which it is no longer sent.
typedef _Target = ({CellReminderFacts facts, CalendarDate? noLongerFrom});

/// The reminder of [entry] of [cell], or null when its schedule calls for
/// none (docs/step-7/cell-reminders.md, section 2, "Shapes"): a reminder
/// only for a level on the high side whose time before has a day under
/// every answer of the sheet ([AgeDayGiven] with a day) and a decided level
/// of warning, the lowest of its answers included ([AgeWarningLevel]).
_Target? _targetOf(ReminderCell cell, AgeLimitDates entry) {
  final schedule = entry.schedule;
  if (schedule is! AgeDated) return null;
  final nearing = schedule.nearingFrom;
  if (nearing is! AgeDayGiven) return null;
  final day = nearing.day;
  if (day == null) return null;
  final level = schedule.nearingLevel;
  if (level is! AgeWarningLevel) return null;
  // The limit is reached from this day on (null: never). An open edge
  // reaches it on the limit date under one of its answers: the reminder
  // stops there (docs/step-7/rules.md, 2.9).
  final CalendarDate? noLongerFrom = switch (schedule.reachedFrom) {
    AgeDayGiven(:final day) => day,
    AgeDayNotDecided() => schedule.limitDate,
  };
  return (
    facts: CellReminderFacts(
      unitId: cell.unitId,
      unitName: cell.unitName,
      cellId: cell.cellId,
      position: cell.position,
      typeKey: cell.typeKey,
      levelKey: entry.levelKey,
      quantity: entry.quantity,
      day: day,
      level: level.level,
      levelMayBeHigher: level.mayBeHigher,
      limitDate: schedule.limitDate,
      reachedFrom: schedule.reachedFrom,
      editedByUser: schedule.editedByUser,
    ),
    noLongerFrom: noLongerFrom,
  );
}

/// The steps that one pass takes, from [input]: the decision table of
/// docs/step-7/cell-reminders.md, section 2.
List<ReminderStep> planCellReminders(ReminderInput input) {
  final now = input.now;
  final today = input.today;
  final permitted = input.permitted;
  final pending = input.pending;

  final marks = <ReminderStep>[];
  final cancels = <int, ReminderStep>{};
  final forgets = <ReminderStep>[];
  final again = <ReminderStep>[];
  final news = <ReminderStep>[];
  final notes = <ReminderStep>[];

  bool listed(CellNotification row) =>
      pending.contains(NotificationKey(row.id!));

  void cancel(int id) => cancels.putIfAbsent(
    id,
    () => CancelKey(
      NotificationKey(id),
      wasPending: pending.contains(NotificationKey(id)),
    ),
  );

  /// Decision D43 (x): only while the phone lets the application post
  /// notifications, since no alarm is set without it (D43 (w)).
  bool fired(CellNotification row) =>
      permitted &&
      row.state == NotificationState.scheduled &&
      !listed(row) &&
      !reminderMoment(row.nearingStart).isAfter(now);

  /// Records [rows] that fired as shown; gives the others.
  List<CellNotification> markFired(Iterable<CellNotification> rows) {
    final left = <CellNotification>[];
    for (final row in rows) {
      if (fired(row)) {
        marks.add(MarkShown(row));
      } else {
        left.add(row);
      }
    }
    return left;
  }

  /// Cancels and forgets the scheduled [rows] of [cellId] ([levelKey]).
  void retire(int cellId, String? levelKey, List<CellNotification> rows) {
    if (rows.isEmpty) return;
    for (final row in rows) {
      cancel(row.id!);
    }
    forgets.add(ForgetScheduled(cellId, levelKey: levelKey));
  }

  final heldIds = {for (final r in input.remembered) r.id!};
  final byCell = <int, List<CellNotification>>{};
  for (final r in input.remembered) {
    (byCell[r.cellId] ??= []).add(r);
  }
  final installedIds = {for (final c in input.installed) c.cellId};

  // The sweep (decision D41 (g)): a key of the range of the rows that no
  // row holds; a key of a row that was shown (it would show twice). A key
  // of the other range is never touched (D41 (f)).
  for (final key in pending) {
    if (key.isRow && !heldIds.contains(key.value)) cancel(key.value);
  }
  for (final r in input.remembered) {
    if (r.state == NotificationState.shown && listed(r)) cancel(r.id!);
  }

  // A cell removed, of an archived unit, or gone: its scheduled reminders
  // are cancelled and forgotten (D40 (l): "A cell that is changed loses its
  // pending notifications"; D43 (z)), and what was shown leaves the shade
  // and stays recorded (D43 (ab)).
  for (final MapEntry(key: cellId, value: rows) in byCell.entries) {
    if (installedIds.contains(cellId)) continue;
    final scheduled = markFired([
      for (final r in rows)
        if (r.state == NotificationState.scheduled) r,
    ]);
    for (final r in rows) {
      cancel(r.id!);
    }
    if (scheduled.isNotEmpty) forgets.add(ForgetScheduled(cellId));
  }

  for (final cell in input.installed) {
    final rows = byCell[cell.cellId] ?? const <CellNotification>[];
    final dates = cell.dates;
    if (dates == null) {
      // The cell types file could not be built: no day is known. What
      // needs no day is still done.
      final scheduled = [
        for (final r in rows)
          if (r.state == NotificationState.scheduled) r,
      ];
      if (permitted) {
        markFired(scheduled);
      } else {
        retire(cell.cellId, null, scheduled);
      }
      continue;
    }
    final byLevel = <String, List<CellNotification>>{};
    for (final r in rows) {
      (byLevel[r.levelKey] ??= []).add(r);
    }
    final entries = {for (final e in dates.limits) e.levelKey: e};

    // A level that the dates no longer list (the type was corrected, a
    // hardware option removed, a type the file no longer has).
    for (final MapEntry(key: levelKey, value: levelRows) in byLevel.entries) {
      if (entries.containsKey(levelKey)) continue;
      retire(
        cell.cellId,
        levelKey,
        markFired([
          for (final r in levelRows)
            if (r.state == NotificationState.scheduled) r,
        ]),
      );
    }

    for (final entry in dates.limits) {
      final levelRows = byLevel[entry.levelKey] ?? const <CellNotification>[];
      final shownDays = <CalendarDate>{
        for (final r in levelRows)
          if (r.state == NotificationState.shown) r.nearingStart,
      };
      final firedRows = [
        for (final r in levelRows)
          if (fired(r)) r,
      ];
      for (final r in firedRows) {
        shownDays.add(r.nearingStart);
      }
      final scheduled = markFired([
        for (final r in levelRows)
          if (r.state == NotificationState.scheduled) r,
      ]);
      void retireLevel() => retire(cell.cellId, entry.levelKey, scheduled);

      final target = _targetOf(cell, entry);
      final noLongerFrom = target?.noLongerFrom;
      // Nothing to send (D40 (l): "A limit that the sheet left open, or
      // that cannot be judged, schedules nothing"; D41 (h); D43 (aa)), or
      // the limit is reached (D40 (l): "Past the limit, no notification").
      if (target == null || (noLongerFrom != null && !(today < noLongerFrom))) {
        retireLevel();
        continue;
      }
      final facts = target.facts;
      final day = facts.day;
      final passed = !reminderMoment(day).isAfter(now);

      if (!permitted) {
        // D43 (w): no alarm, nothing remembered; what waits is counted.
        retireLevel();
        if (!shownDays.contains(day) && (!passed || shownDays.isEmpty)) {
          notes.add(WaitForPermission(facts));
        }
        continue;
      }
      if (shownDays.contains(day)) {
        // Shown already: the same cell, limit and day never notify twice.
        retireLevel();
        continue;
      }
      final sameDay = [
        for (final r in scheduled)
          if (r.nearingStart == day) r,
      ];
      if (!passed) {
        if (sameDay.isNotEmpty && scheduled.length == 1) {
          again.add(ScheduleAgain(sameDay.single.id!, facts));
        } else {
          // D40 (l), D41 (i), D43 (y): a new day in the future is always
          // scheduled.
          retireLevel();
          news.add(ScheduleNew(facts, showIfPassed: shownDays.isEmpty));
        }
        continue;
      }
      if (sameDay.isNotEmpty) {
        if (scheduled.length == 1) {
          // Still listed by the phone (the fired ones were marked above):
          // shown at once under the same key, whose pending notification
          // the show cancels first (D40 (l), D45 (m)).
          news.add(ShowNow(facts));
        } else {
          // More than one scheduled row for one level, which no pass
          // leaves: all are cancelled, and the reminder of the day is
          // shown, once, since its alarm is cancelled.
          retireLevel();
          news.add(ShowNow(facts));
        }
        continue;
      }
      // The time before has started and nothing is scheduled for its day:
      // shown at once only when nothing was ever shown for this cell and
      // this limit (D40 (l); D43 (y)).
      retireLevel();
      if (shownDays.isEmpty) news.add(ShowNow(facts));
    }
  }

  return [...marks, ...cancels.values, ...forgets, ...again, ...news, ...notes];
}
