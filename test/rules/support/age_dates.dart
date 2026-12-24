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

String _ageLevel(AgeLevel l) => switch (l) {
  AgeWarningLevel() => _level(l),
  AgeLevelNotDecided(:final why) => 'level not decided (${_why(why)})',
};

String _day(AgeDay d) => switch (d) {
  AgeDayGiven(:final day) => '${day ?? 'never'}',
  AgeDayNotDecided(:final why) => 'not decided (${_why(why)})',
};

/// One entry, as the column "Result" of R13 writes it.
String describeAgeLimit(AgeLimitDates d) {
  final s = d.schedule;
  final what = switch (s) {
    AgeDated() =>
      'nearing ${s.nearingFrom == null ? 'none' : '${_day(s.nearingFrom!)} ${_ageLevel(s.nearingLevel!)}'}; '
          'reached ${_day(s.reachedFrom)} ${_level(s.reachedLevel)}'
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

/// What one dated level gives on one day, as judgeCellAge must give it.
sealed class _Phase {
  const _Phase();
}

/// Nothing.
final class _None extends _Phase {
  const _None();
}

/// A warning of [cause] at [level]. [loose], on the limit day of an open
/// edge: the entries "is it higher?" beside it are checked to be some of
/// these questions, not their exact list (everyAnswer names the first part
/// whose answers change the outcome, which the dates do not record).
final class _Raised extends _Phase {
  const _Raised(this.cause, this.level, {this.loose});
  final WarningCause cause;
  final AgeWarningLevel level;
  final Set<Why>? loose;
}

/// Not judged, [why], with no warning of the level.
final class _Unjudged extends _Phase {
  const _Unjudged(this.why);
  final Why why;
}

/// Whether the warning (level [a], cause [ca]) is lower than (level [b],
/// cause [cb]), the order of decision D37 that judgeCellAge uses between
/// the answers of one level: by level, then the time before is the weaker.
bool _weaker(
  WarningLevel a,
  WarningCause ca,
  WarningLevel b,
  WarningCause cb,
) =>
    a.index < b.index ||
    (a == b && ca == WarningCause.cellAgeNearing && cb == WarningCause.cellAge);

/// What the dated level [s] gives on [day].
_Phase _phaseOn(AgeSchedule s, CalendarDate day) {
  switch (s) {
    case AgeDated():
      if (day < s.from) return const _None();
      _Phase nearingLevel() => switch (s.nearingLevel!) {
        final AgeWarningLevel l => _Raised(WarningCause.cellAgeNearing, l),
        AgeLevelNotDecided(:final why) => _Unjudged(why),
      };
      final edgeWhy = switch (s.reachedFrom) {
        AgeDayNotDecided(:final why) => why,
        AgeDayGiven() => null,
      };
      // The time before, on a day before the level is reached.
      _Phase nearing() => switch (s.nearingFrom) {
        null => const _None(),
        AgeDayGiven(day: final CalendarDate from) =>
          day >= from ? nearingLevel() : const _None(),
        AgeDayGiven() => throw StateError('a time before with no day'),
        // Not decided by the edge: one answer has no time before, the other
        // has it on the limit day only.
        AgeDayNotDecided(:final why) when why == edgeWhy => const _None(),
        // GR4 cannot be read: on every day of the age before the limit.
        AgeDayNotDecided(:final why) => _Unjudged(why),
      };
      final reached = _Raised(WarningCause.cellAge, s.reachedLevel);
      if (s.limitDateRaises != null) {
        final from = (s.reachedFrom as AgeDayGiven).day;
        return from != null && day >= from ? reached : nearing();
      }
      // An open edge: reached on the limit date under one answer, on the
      // day after under the other.
      if (day > s.limitDate) return reached;
      if (day < s.limitDate) return nearing();
      final underFalse = switch (s.nearingFrom) {
        AgeDayNotDecided(:final why) when why != edgeWhy => _Unjudged(why),
        _ => nearingLevel(),
      };
      switch (underFalse) {
        case _Raised(:final cause, :final level):
          final lowest =
              _weaker(
                level.level,
                cause,
                s.reachedLevel.level,
                WarningCause.cellAge,
              )
              ? underFalse
              : reached;
          return _Raised(
            lowest.cause,
            AgeWarningLevel(lowest.level.level),
            loose: {
              edgeWhy!,
              ...s.reachedLevel.mayBeHigher,
              ...level.mayBeHigher,
            },
          );
        default:
          return _Unjudged(edgeWhy!);
      }
    case AgeDatedLow():
      final limit = s.limitDate;
      final on =
          day >= s.from &&
          (limit == null || day < limit || (s.limitDateRaises && day == limit));
      return on ? _Raised(WarningCause.cellAge, s.level) : const _None();
    default:
      return const _None();
  }
}

/// Fails unless [ageLimitDates] of [cell] agrees with [judgeCellAge] on
/// every day from [from] to [to], both included. Every age level of the
/// file is compared, also one that the dates do not list:
/// - a quantity with its date: on each day, the one warning of
///   [judgeCellAge] for the levels of that quantity is the highest that the
///   dated levels give (at equal levels a level reached before a time
///   before, then the order of the file), or one of a level not dated that
///   is not lower; its entries not judged about a dated level are those of
///   the phase of that level ("is it higher?" with the questions of its
///   level; "not judged" with the question or the reason of a day or a
///   level not decided); a level that the dates do not list gives nothing;
/// - a quantity without its date: no warning and no entry not judged of
///   its levels on any day, the warning of the missing date on every day,
///   and each level either "no date" or, for a level that the sheet left
///   open, "not dated" with its question (decision D41 (o));
/// - a level not dated (a whole level, not a day of it): on some day of
///   the window, [judgeCellAge] says that it is not judged, with the same
///   question or reason (so the reason is real).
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
  bool missingDate(Quantity q) => q == Quantity.ageFromManufacture
      ? cell.manufacture == null
      : cell.installationDate == null;
  final notSeen = {
    for (final d in dates.limits)
      if (d.schedule case AgeNotDated(:final why) when !missingDate(d.quantity))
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
    if (dates.notDated != null) continue;
    for (final quantity in ageQuantities) {
      // Every age level of the file of this quantity.
      final keys = {
        for (final l in file.levels)
          if (l.quantity == quantity) l.id,
      };
      final entries = [
        for (final d in dates.limits)
          if (d.quantity == quantity) d,
      ];
      final warnings = [
        for (final w in judged.warnings)
          if (keys.contains(w.limit.key)) w,
      ];
      final reason = 'on $day, ${quantity.name}: ${describeAgeDates(dates)}';
      if (missingDate(quantity)) {
        final cause = quantity == Quantity.ageFromManufacture
            ? WarningCause.cellManufactureDateMissing
            : WarningCause.cellInstallationDateMissing;
        for (final e in entries) {
          final level = file.levels.singleWhere((l) => l.id == e.levelKey);
          expect(
            e.schedule,
            level.limit is UndecidedLimit
                ? AgeNotDated(
                    WaitsFor((level.limit as UndecidedLimit).question),
                  )
                : AgeNoDate(cause),
            reason: reason,
          );
        }
        expect(warnings, isEmpty, reason: reason);
        expect(
          judged.notJudged.where((j) => keys.contains(j.what)),
          isEmpty,
          reason: reason,
        );
        expect(
          judged.warnings.where((w) => w.cause == cause),
          hasLength(1),
          reason: reason,
        );
        continue;
      }
      final dated = {
        for (final e in entries)
          if (e.schedule is! AgeNotDated) e.levelKey,
      };
      final notDated = {
        for (final e in entries)
          if (e.schedule is AgeNotDated) e.levelKey,
      };
      // The highest of what the dated levels give, as judgeCellAge chooses
      // it.
      (String, WarningCause, WarningLevel)? best;
      final expectedOpen = <(String, Why, bool)>[];
      final loose = <String, Set<Why>>{};
      for (final e in entries) {
        if (!dated.contains(e.levelKey)) continue;
        switch (_phaseOn(e.schedule, day)) {
          case _None():
            break;
          case _Unjudged(:final why):
            expectedOpen.add((e.levelKey, why, false));
          case _Raised(:final cause, :final level, loose: final questions):
            if (questions != null) {
              loose[e.levelKey] = questions;
            } else {
              for (final why in level.mayBeHigher) {
                expectedOpen.add((e.levelKey, why, true));
              }
            }
            final b = best;
            if (b == null ||
                level.level.index > b.$3.index ||
                (level.level == b.$3 &&
                    cause == WarningCause.cellAge &&
                    b.$2 == WarningCause.cellAgeNearing)) {
              best = (e.levelKey, cause, level.level);
            }
        }
      }
      final got = [for (final w in warnings) (w.limit.key, w.cause, w.level)];
      expect(got.length, lessThanOrEqualTo(1), reason: reason);
      final b = best;
      if (got.isNotEmpty && notDated.contains(got.single.$1)) {
        // A level not dated may raise on some day (an open side on its limit
        // date): it must then be the highest.
        final (_, cause, level) = got.single;
        expect(
          b == null ||
              level.index > b.$3.index ||
              (level == b.$3 &&
                  !(cause == WarningCause.cellAgeNearing &&
                      b.$2 == WarningCause.cellAge)),
          isTrue,
          reason: '$reason; got $got, the dated levels give $b',
        );
      } else {
        expect(got, b == null ? isEmpty : [b], reason: reason);
      }
      final open = [
        for (final j in judged.notJudged)
          if (dated.contains(j.what)) (j.what!, j.why, j.wouldRaise),
      ];
      expect(
        [
          for (final o in open)
            if (!loose.containsKey(o.$1)) o,
        ],
        expectedOpen,
        reason: reason,
      );
      for (final MapEntry(key: key, value: questions) in loose.entries) {
        final mine = [
          for (final o in open)
            if (o.$1 == key) o,
        ];
        expect(mine, isNotEmpty, reason: reason);
        for (final (_, why, wouldRaise) in mine) {
          expect(wouldRaise, isTrue, reason: reason);
          expect(questions, contains(why), reason: reason);
        }
      }
      // A level of the file that the dates do not list gives nothing.
      final listed = {for (final e in entries) e.levelKey};
      expect(
        [
          for (final w in warnings)
            if (!listed.contains(w.limit.key)) w,
          for (final j in judged.notJudged)
            if (keys.contains(j.what) && !listed.contains(j.what)) j,
        ],
        isEmpty,
        reason: '$reason: a level that the dates do not list',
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
