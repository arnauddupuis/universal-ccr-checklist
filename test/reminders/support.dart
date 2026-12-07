// Helpers of the tests of the scheduler of the cell reminders. TEST
// FIXTURES, INVENTED: the texts, the cells, the dates and the moments here
// are made up for the tests. No limit, level, duration or word of a
// rebreather comes from here, and none may be copied into lib/ or into a
// shipped file. The days and levels of a reminder are read from
// ageLimitDates of lib/rules on the invented file "F" of
// test/rules/support/trial.dart, or on the shipped file.

import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_plan.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminders.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../rules/support/trial.dart';

/// Invented texts of the reminders, marked with [tag] so that a test can
/// tell which call of the texts gave them.
class FixtureTexts implements CellReminderTexts {
  FixtureTexts([this.tag = 'A']);

  final String tag;

  /// How many reminders were written with these texts.
  int written = 0;

  @override
  String get channelName => 'Fixture channel $tag';

  @override
  String get channelDescription => 'Fixture channel description $tag';

  @override
  String title(CellReminderFacts facts) {
    written++;
    return 'Fixture title $tag c${facts.cellId} ${short(facts.levelKey)}';
  }

  @override
  String body(CellReminderFacts facts) =>
      'Fixture body $tag ${facts.day} ${facts.level.wire}';
}

/// [CurrentCellTypes] that gives [file] (a test changes it to edit a
/// level), or throws [failure] when it is set.
class FixtureCellTypes implements CurrentCellTypes {
  FixtureCellTypes(this.file);

  CellTypesFile file;
  Object? failure;
  int reads = 0;

  @override
  Future<CellTypesFile> asTheyApplyNow() async {
    reads++;
    final f = failure;
    if (f != null) throw f;
    return file;
  }
}

/// The key of a level without the prefix of its file.
String short(String key) =>
    key.startsWith('cell-types.') ? key.substring('cell-types.'.length) : key;

/// The invented time-before level LV21 of "F" with [number] months and the
/// parts given, as R13 of docs/step-7/rules.md changes it.
BoundLimit lv21(
  String number, {
  Decided<LimitSide> side = const Known(LimitSide.high),
  Decided<bool> numberRaises = const Known(true),
  Decided<Hardware>? hardware,
  SourceKind source = SourceKind.requirements,
}) => BoundLimit(
  level: const Known(WarningLevel.critical),
  side: side,
  numberRaises: numberRaises,
  number: Known(n(number)),
  unit: const Known(FormatUnit.months),
  hardware: hardware,
  sources: src(source),
);

/// The cell of the planner for [cell] of type [type] of the unit [unitId],
/// dated with ageLimitDates on [file].
ReminderCell reminderCellOf(
  CellTypesFile file,
  RunCell cell, {
  String type = 'cell-types.CT21',
  Set<String> options = const {},
  int unitId = 1,
  String unitName = 'Fixture unit',
}) => ReminderCell(
  unitId: unitId,
  unitName: unitName,
  cellId: cell.cellId,
  position: cell.position,
  typeKey: type,
  dates: ageLimitDates(cell, type, file, hardwareOptions: options),
);

/// The first day of the time before of the level [levelKey] in [dates].
CalendarDate nearingDayOf(CellAgeDates dates, String levelKey) {
  final s =
      dates.limits.singleWhere((e) => e.levelKey == levelKey).schedule
          as AgeDated;
  return (s.nearingFrom! as AgeDayGiven).day!;
}

/// The day [days] after [day] (before, when negative).
CalendarDate plusDays(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + days));

/// [day] at [hour]:[minute], local time.
DateTime at(CalendarDate day, int hour, int minute) =>
    DateTime(day.year, day.month, day.day, hour, minute);

/// One step, as the tables of the tests write it.
String describeStep(ReminderStep step) => switch (step) {
  MarkShown(:final row) => 'mark ${row.id}',
  CancelKey(:final key, :final wasPending) =>
    'cancel ${key.value}${wasPending ? ' pending' : ''}',
  ForgetScheduled(:final cellId, :final levelKey) =>
    'forget c$cellId ${levelKey == null ? 'all' : short(levelKey)}',
  ScheduleAgain(:final rowId, :final facts) =>
    'again $rowId ${short(facts.levelKey)} ${facts.day}',
  ScheduleNew(:final facts, :final showIfPassed) =>
    'new ${short(facts.levelKey)} ${facts.day}'
        '${showIfPassed ? '' : ' (not shown if passed)'}',
  ShowNow(:final facts) => 'show ${short(facts.levelKey)} ${facts.day}',
  LeaveToThePhone(:final rowId) => 'leave $rowId',
  WaitForPermission(:final facts) =>
    'wait ${short(facts.levelKey)} ${facts.day}',
};

/// The steps of [input], described.
List<String> plan(ReminderInput input) =>
    planCellReminders(input).map(describeStep).toList();
