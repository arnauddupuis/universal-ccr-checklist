// The dates of the age levels of a cell (ageLimitDates, docs/step-7/rules.md,
// R13), written as the tables of rules.md write them, and the test that they
// agree with judgeCellAge on every day of a window. The dates, cells and
// windows are TEST FIXTURES, given by each test.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

String _why(Why w) => w.question ?? w.reason!.name;

String _level(AgeWarningLevel l) => l.mayBeHigher.isEmpty
    ? l.level.wire
    : 'at least ${l.level.wire} (${l.mayBeHigher.map(_why).join(', ')})';

/// One entry, as the column "Result" of R13 writes it.
String describeAgeLimit(AgeLimitDates d) {
  final s = d.schedule;
  final what = switch (s) {
    AgeDated() =>
      'nearing ${s.nearingFrom == null ? 'none' : '${s.nearingFrom} ${_level(s.nearingLevel!)}'}; '
          'reached ${s.reachedFrom ?? 'never'} ${_level(s.reachedLevel)}'
          '${s.editedByUser ? '; edited' : ''}',
    AgeDatedLow() =>
      'low from ${s.from} ${s.limitDate == null ? 'on' : '${s.limitDateRaises ? 'to' : 'before'} ${s.limitDate}'} '
          '${_level(s.level)}',
    AgeNeverReached() => 'never',
    AgeNoDate(:final cause) => 'no date ${cause.wire}',
    AgeNotDated(:final why) => 'not dated ${_why(why)}',
  };
  return '${d.levelKey} $what';
}

/// The whole result, as the column "Result" of R13 writes it.
List<String> describeAgeDates(CellAgeDates dates) => [
  if (dates.notDated case final why?) 'not dated ${_why(why)}',
  ...dates.limits.map(describeAgeLimit),
];

/// What one dated level gives on [day]: (cause, level), or null.
(WarningCause, AgeWarningLevel)? _phaseOn(AgeSchedule s, CalendarDate day) {
  switch (s) {
    case AgeDated():
      final reached = s.reachedFrom;
      if (reached != null && day >= reached) {
        return (WarningCause.cellAge, s.reachedLevel);
      }
      final nearing = s.nearingFrom;
      if (nearing != null && day >= nearing) {
        return (WarningCause.cellAgeNearing, s.nearingLevel!);
      }
      return null;
    case AgeDatedLow():
      final limit = s.limitDate;
      final on =
          day >= s.from &&
          (limit == null || day < limit || (s.limitDateRaises && day == limit));
      return on ? (WarningCause.cellAge, s.level) : null;
    default:
      return null;
  }
}

/// Fails unless [ageLimitDates] of [cell] agrees with [judgeCellAge] on
/// every day from [from] to [to], both included:
/// - a quantity whose levels are all dated: on each day, the one warning of
///   [judgeCellAge] for that quantity is the highest that the dates give
///   (at equal levels a level reached before a time before, then the order
///   of the file), or none; and the entries "is it higher?" of each level
///   are the questions of the level of its phase;
/// - a quantity without its date: no warning of its levels on any day, and
///   the warning of the missing date on every day;
/// - a level not dated: on some day of the window, [judgeCellAge] says that
///   it is not judged, with the same question or reason (so the reason is
///   real), and the quantity is not compared on any day.
/// Returns the dates.
CellAgeDates expectAgeDatesAgree(
  RunCell cell,
  String typeKey,
  CellTypesFile file, {
  Set<String> options = const {},
  required CalendarDate from,
  required CalendarDate to,
}) {
  final dates = ageLimitDates(cell, typeKey, file, hardwareOptions: options);
  final notSeen = {
    for (final d in dates.limits)
      if (d.schedule case AgeNotDated(:final why))
        (
          why.reason == NotJudgedReason.manufactureDateNotADate
              ? null
              : d.levelKey,
          why,
        ),
    if (dates.notDated case final why?) (null, why),
  };
  for (
    var t = from.toDateTime();
    !t.isAfter(to.toDateTime());
    t = DateTime(t.year, t.month, t.day + 1)
  ) {
    final day = CalendarDate.fromDateTime(t);
    final judged = judgeCellAge(
      cell,
      typeKey,
      file,
      day,
      hardwareOptions: options,
    );
    notSeen.removeWhere(
      (n) => judged.notJudged.any((j) => j.what == n.$1 && j.why == n.$2),
    );
    for (final quantity in ageQuantities) {
      final entries = [
        for (final d in dates.limits)
          if (d.quantity == quantity) d,
      ];
      if (entries.isEmpty) continue;
      final keys = {for (final e in entries) e.levelKey};
      final warnings = [
        for (final w in judged.warnings)
          if (keys.contains(w.limit.key)) w,
      ];
      final reason = 'on $day, ${quantity.name}: ${describeAgeDates(dates)}';
      if (entries.any((e) => e.schedule is AgeNoDate)) {
        final cause = (entries.first.schedule as AgeNoDate).cause;
        expect(
          entries.every((e) => e.schedule == AgeNoDate(cause)),
          isTrue,
          reason: reason,
        );
        expect(warnings, isEmpty, reason: reason);
        expect(
          judged.warnings.where((w) => w.cause == cause),
          hasLength(1),
          reason: reason,
        );
        continue;
      }
      if (entries.any((e) => e.schedule is AgeNotDated)) continue;
      // The highest of what the dates give, as judgeCellAge chooses it.
      (String, WarningCause, AgeWarningLevel)? best;
      final expectedOpen = <(String, Why)>[];
      for (final e in entries) {
        final phase = _phaseOn(e.schedule, day);
        if (phase == null) continue;
        final (cause, level) = phase;
        for (final why in level.mayBeHigher) {
          expectedOpen.add((e.levelKey, why));
        }
        final b = best;
        if (b == null ||
            level.level.index > b.$3.level.index ||
            (level.level == b.$3.level &&
                cause == WarningCause.cellAge &&
                b.$2 == WarningCause.cellAgeNearing)) {
          best = (e.levelKey, cause, level);
        }
      }
      final b = best;
      expect(
        [for (final w in warnings) (w.limit.key, w.cause, w.level)],
        b == null ? isEmpty : [(b.$1, b.$2, b.$3.level)],
        reason: reason,
      );
      expect(
        [
          for (final j in judged.notJudged)
            if (keys.contains(j.what)) (j.what!, j.why, j.wouldRaise),
        ],
        [for (final (k, why) in expectedOpen) (k, why, true)],
        reason: reason,
      );
    }
  }
  expect(
    notSeen,
    isEmpty,
    reason:
        'judgeCellAge never says these are not judged from $from to $to: '
        '${describeAgeDates(dates)}',
  );
  return dates;
}
