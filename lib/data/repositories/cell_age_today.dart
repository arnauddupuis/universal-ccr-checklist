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

/// The age of a cell on a day, as a screen shows it (decisions D40 (k), D43
/// (k), (n) and (o); docs/step-7/rules.md, 2.9): what `judgeCellAge` gives,
/// sorted for the screen, and nothing dropped. This file holds no limit, no
/// level and no question: every one of them comes from the rules and the
/// cell types file.
///
/// Pure Dart: no Flutter import.
library;

import '../../rules/cell_age.dart' show CellAgeDates;
import '../../rules/judgement.dart';
import '../format/format_values.dart';

export '../../rules/cell_age.dart'
    show
        AgeDated,
        AgeDatedLow,
        AgeDay,
        AgeDayGiven,
        AgeDayNotDecided,
        AgeLevel,
        AgeLevelNotDecided,
        AgeLimitDates,
        AgeNeverReached,
        AgeNoDate,
        AgeNotDated,
        AgeSchedule,
        AgeWarningLevel,
        CellAgeDates;
export '../../rules/judgement.dart'
    show
        AppliedLimitSpec,
        Because,
        JudgedWarning,
        NotJudged,
        NotJudgedReason,
        RunPlace,
        WaitsFor,
        WarningCause,
        Why;

/// A warning of a cell, with the questions whose answers may make its level
/// higher ([mayBeHigher]): when there is one, the warning means "at least"
/// its level (decision D37 (c); rules.md, 2.4.4 and 2.9).
final class ShownWarning extends FormatValue {
  /// [warning], "at least" its level when [mayBeHigher] is not empty. The
  /// list is copied.
  ShownWarning(this.warning, {List<Why> mayBeHigher = const []})
    : mayBeHigher = List.unmodifiable(mayBeHigher);

  /// The warning, with its level, its cause and the limit that raised it.
  final JudgedWarning warning;

  /// Why its level may be higher: the question of the sheet, or the reason,
  /// of each entry not judged that sits beside it.
  final List<Why> mayBeHigher;

  /// Whether the warning means "at least" its level, never as a decided
  /// level (decision D40 (k)).
  bool get atLeast => mayBeHigher.isNotEmpty;

  @override
  List<Object?> get props => [warning, mayBeHigher];
}

/// The age of one cell on one day.
sealed class CellAgeToday extends FormatValue {
  const CellAgeToday();
}

/// The age of the cell was judged.
final class CellAgeJudged extends CellAgeToday {
  /// The [warnings], the levels left open ([notDecided]) and what cannot be
  /// judged for another reason ([cannotJudge]). The lists are copied.
  CellAgeJudged({
    List<ShownWarning> warnings = const [],
    List<NotJudged> notDecided = const [],
    List<NotJudged> cannotJudge = const [],
  }) : warnings = List.unmodifiable(warnings),
       notDecided = List.unmodifiable(notDecided),
       cannotJudge = List.unmodifiable(cannotJudge);

  /// The warnings, in the order the rules give them, each with the colour of
  /// its level and "at least" where it means it: the home screen and the
  /// screen of the cell.
  final List<ShownWarning> warnings;

  /// What waits for a question of a sheet ([WaitsFor]): a level that a
  /// draft sheet left open. The screen of the cell shows it as "not decided
  /// yet"; the home screen does not (decision D40 (k)).
  final List<NotJudged> notDecided;

  /// What cannot be judged for a reason that is not an open question
  /// ([Because]): a cell type that the file no longer has, a manufacture
  /// date that is not a date, a general rule that is missing. The home
  /// screen shows it as a neutral "cannot be judged", with no colour of a
  /// level (decision D43 (o)).
  final List<NotJudged> cannotJudge;

  @override
  List<Object?> get props => [warnings, notDecided, cannotJudge];
}

/// The age of the cell could not be judged at all: the cell types file as
/// it applies now cannot be built (`CurrentCellTypes.asTheyApplyNow` threw).
/// Never "no warning" (decision D43 (n)).
final class CellAgeNotJudged extends CellAgeToday {
  /// Could not be judged.
  const CellAgeNotJudged();

  @override
  List<Object?> get props => const [];
}

/// The dates of the age levels of one cell, as the screen of a cell shows
/// them.
sealed class CellDatesToday extends FormatValue {
  const CellDatesToday();
}

/// The dates, as `ageLimitDates` gives them.
final class CellDatesRead extends CellDatesToday {
  /// The [dates] of the rules.
  const CellDatesRead(this.dates);

  /// What the rules give, unchanged.
  final CellAgeDates dates;

  @override
  List<Object?> get props => [dates];
}

/// The dates could not be read: the cell types file as it applies now
/// cannot be built.
final class CellDatesNotRead extends CellDatesToday {
  /// Not read.
  const CellDatesNotRead();

  @override
  List<Object?> get props => const [];
}

/// Sorts [judgement], the result of `judgeCellAge` for one cell, for a
/// screen (docs/step-7/rules.md, 2.9): an entry not judged whose
/// `wouldRaise` is true, about the same cell as a warning and whose `what`
/// is the key of the limit of that warning, makes that warning "at least"
/// its level and is not listed again; every other entry goes to
/// [CellAgeJudged.notDecided] when it waits for a question, and to
/// [CellAgeJudged.cannotJudge] otherwise. Nothing is dropped, and the order
/// of the rules is kept.
CellAgeJudged classifyCellAge(RunJudgement judgement) {
  bool pairs(NotJudged entry, JudgedWarning warning) =>
      entry.wouldRaise &&
      entry.place.cellId == warning.place.cellId &&
      entry.what == warning.limit.key;

  final warnings = [
    for (final warning in judgement.warnings)
      ShownWarning(
        warning,
        mayBeHigher: [
          for (final entry in judgement.notJudged)
            if (pairs(entry, warning)) entry.why,
        ],
      ),
  ];
  final notDecided = <NotJudged>[];
  final cannotJudge = <NotJudged>[];
  for (final entry in judgement.notJudged) {
    if (judgement.warnings.any((w) => pairs(entry, w))) continue;
    switch (entry.why) {
      case WaitsFor():
        notDecided.add(entry);
      case Because():
        cannotJudge.add(entry);
    }
  }
  return CellAgeJudged(
    warnings: warnings,
    notDecided: notDecided,
    cannotJudge: cannotJudge,
  );
}
