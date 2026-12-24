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

/// The age of a cell at a date (docs/step-7/rules.md, R7).
///
/// Every limit, the day of a manufacture date without day, the time before
/// a limit and every level are read from the cell types file. The date is
/// an input: the rules never read a clock.
library;

import '../core/dates/calendar_date.dart';
import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'calendar.dart';
import 'events.dart';
import 'general_rules.dart';
import 'judgement.dart';
import 'limits.dart';
import 'run_input.dart';

/// The quantities of age, in the order they are judged.
const List<Quantity> ageQuantities = [
  Quantity.ageFromInstallation,
  Quantity.ageFromManufacture,
];

/// Whether [number], in [unit], the number of a level of [quantity], is one
/// that the calendar cannot count: a level of an age quantity whose number
/// is not a whole number of months or of years (rule 9 of R7; a number with
/// decimals that are all zero is whole). The rules say
/// [NotJudgedReason.notWholeCalendarCount] for it, after they checked that
/// [unit] is a unit of [quantity]; the editor of the levels refuses it by
/// this same test, so that the two cannot differ (decision D45 (g)).
bool isNotWholeCalendarCount(
  Quantity quantity,
  FormatUnit unit,
  ExactDecimal number,
) => ageQuantities.contains(quantity) && CalendarCount.of(number, unit) == null;

/// The age warnings of [cell], of type [typeKey], at [date], on a unit with
/// [hardwareOptions]: at most one warning per age quantity (the highest
/// level), the warning of a missing manufacture date, and what could not be
/// judged. Every entry is about the cell only; the caller says which value
/// it is attached to.
///
/// A [typeKey] that is not a cell type of [cellTypes] gives the warnings of
/// a missing date, which do not depend on the type ([judgeMissingDates]),
/// and one entry not judged, `cellTypeUnknown`, for its ages.
RunJudgement judgeCellAge(
  RunCell cell,
  String typeKey,
  CellTypesFile cellTypes,
  CalendarDate date, {
  Set<String> hardwareOptions = const {},
}) {
  final place = RunPlace(cellId: cell.cellId);
  if (!cellTypes.cellTypes.any((t) => t.id == typeKey)) {
    final dates = judgeMissingDates(cell, cellTypes);
    return RunJudgement(
      warnings: dates.warnings,
      notJudged: [
        ...dates.notJudged,
        NotJudged(
          place: place,
          what: null,
          why: const Because(NotJudgedReason.cellTypeUnknown),
        ),
      ],
    );
  }
  final warnings = <JudgedWarning>[];
  final notJudged = <NotJudged>[];
  void unjudged(String? what, Why why, {bool wouldRaise = false}) =>
      notJudged.add(
        NotJudged(place: place, what: what, why: why, wouldRaise: wouldRaise),
      );

  for (final quantity in ageQuantities) {
    final levels = [
      for (final level in cellTypes.levels)
        if (level.quantity == quantity)
          if (levelTypePart(level, typeKey, cellTypes) case final type
              when type.answers.contains(true))
            (level, type),
    ];
    final manufacture = quantity == Quantity.ageFromManufacture;
    final missing = _missingDate(cell, quantity, cellTypes);
    if (missing != null) {
      // A cell without the date of this age: the warning that says so,
      // whatever its type, and no level of this age has anything to judge
      // (decision D39 (4); rules.md, R7, rules 6 and 7).
      warnings.addAll(missing.warnings);
      notJudged.addAll(missing.notJudged);
      continue;
    }
    final start = manufacture
        ? _manufactureStart(cell.manufacture!, cellTypes)
        : _Start(cell.installationDate);
    if (start.notADate) {
      if (levels.isNotEmpty) {
        unjudged(null, const Because(NotJudgedReason.manufactureDateNotADate));
      }
      continue;
    }
    final candidates = <_Candidate>[];
    for (final (level, type) in levels) {
      final verdict = _judgeLevel(
        level,
        type,
        start,
        date,
        cellTypes,
        hardwareOptions,
      );
      switch (verdict) {
        case (final _Candidate candidate, final List<Why> mayBeHigher):
          candidates.add(candidate);
          for (final why in mayBeHigher) {
            unjudged(level.id, why, wouldRaise: true);
          }
        case LimitUnjudged(:final why):
          unjudged(level.id, why);
        default:
          break;
      }
    }
    final best = _highest(candidates);
    if (best != null) {
      warnings.add(
        JudgedWarning(
          level: best.level,
          cause: best.cause,
          place: place,
          limit: best.spec,
        ),
      );
    }
  }
  return RunJudgement(warnings: warnings, notJudged: notJudged);
}

/// The warnings that [cell] has no installation date (`GR12`) and no
/// manufacture date (`GR7`), in that order, with what of them is not
/// judged: from the dates of the cell alone, **whatever its type**, also a
/// type that the file does not have or two types frozen by its values
/// (decision D39 (4): "A cell without an installation date gets its info
/// whatever its type"; rules.md, R7, rules 6, 7, 10 and 11).
RunJudgement judgeMissingDates(RunCell cell, CellTypesFile cellTypes) {
  final warnings = <JudgedWarning>[];
  final notJudged = <NotJudged>[];
  for (final quantity in ageQuantities) {
    final missing = _missingDate(cell, quantity, cellTypes);
    if (missing == null) continue;
    warnings.addAll(missing.warnings);
    notJudged.addAll(missing.notJudged);
  }
  return RunJudgement(warnings: warnings, notJudged: notJudged);
}

/// The warning that [cell] has no date to count [quantity] from, or null
/// when it has one.
RunJudgement? _missingDate(
  RunCell cell,
  Quantity quantity,
  CellTypesFile cellTypes,
) {
  final (rule, cause) = quantity == Quantity.ageFromManufacture
      ? (missingManufactureLevelRule, WarningCause.cellManufactureDateMissing)
      : (
          missingInstallationLevelRule,
          WarningCause.cellInstallationDateMissing,
        );
  final missing = quantity == Quantity.ageFromManufacture
      ? cell.manufacture == null
      : cell.installationDate == null;
  if (!missing) return null;
  return judgeEvent(
    place: RunPlace(cellId: cell.cellId),
    cause: cause,
    cellTypes: cellTypes,
    rules: [rule],
    ruleOf: (_) => EventAnswer.raises(rule),
  );
}

/// The start of an age: a date, or why it is not known.
final class _Start {
  const _Start(
    this.date, {
    this.firstPossible,
    this.unusable,
    this.notADate = false,
  });

  /// The start, when known.
  final CalendarDate? date;

  /// For a manufacture date without day whose day rule cannot be used: the
  /// first day of its month, before which the run is surely before the
  /// start.
  final CalendarDate? firstPossible;

  /// Why the start is not known.
  final RuleNotUsable<BigInt>? unusable;

  /// The manufacture date is not a date of the calendar.
  final bool notADate;
}

_Start _manufactureStart(MonthDate manufacture, CellTypesFile cellTypes) {
  final first = CalendarDate.tryCreate(
    manufacture.year,
    manufacture.month,
    CalendarDate.minimum.day,
  );
  if (first == null) return const _Start(null, notADate: true);
  final day = manufacture.day;
  if (day != null) {
    final date = CalendarDate.tryCreate(
      manufacture.year,
      manufacture.month,
      day,
    );
    return date == null ? const _Start(null, notADate: true) : _Start(date);
  }
  final rule = readWholeRule(cellTypes, manufactureDayRule);
  return switch (rule) {
    RuleUsable(:final value) => _Start(
      lastDayAtMost(manufacture.year, manufacture.month, value),
    ),
    RuleNotUsable() => _Start(null, firstPossible: first, unusable: rule),
  };
}

/// A candidate warning: its level, its cause, its limit.
typedef _Candidate = ({
  WarningLevel level,
  WarningCause cause,
  AppliedLimitSpec spec,
});

/// The candidate of the highest level; at equal levels, a level reached
/// before one neared, then the order of the file.
_Candidate? _highest(List<_Candidate> candidates) {
  _Candidate? best;
  for (final c in candidates) {
    if (best == null ||
        c.level.index > best.level.index ||
        (c.level == best.level &&
            c.cause == WarningCause.cellAge &&
            best.cause == WarningCause.cellAgeNearing)) {
      best = c;
    }
  }
  return best;
}

const List<bool> _bothBooleans = [false, true];

/// Whether, for one cell and one age level, the warning [a] is lower than
/// [b], two answers of what the level leaves open: by level, and at equal
/// levels the time before is the weaker claim (decision D37).
bool _weaker(_Candidate a, _Candidate b) =>
    lowerLevel(a.level, b.level) ||
    (a.level == b.level &&
        a.cause == WarningCause.cellAgeNearing &&
        b.cause == WarningCause.cellAge);

/// One age level: a candidate warning with, when an open part of the level
/// may raise it higher, the question of that part; what is not judged; or
/// null.
///
/// The level, the side, the edge (whether the limit date itself raises
/// it), the hardware and the cell type ([type]) of the level may be open:
/// the level is judged under every answer (decision D37 of the main
/// session; rules.md, R7): nothing when no answer raises anything, the
/// warning that every answer gives, or the lowest when every answer raises
/// something; otherwise not judged.
Object? _judgeLevel(
  CellLevel level,
  OpenPart type,
  _Start start,
  CalendarDate date,
  CellTypesFile cellTypes,
  Set<String> hardwareOptions,
) {
  final startDate = start.date;
  final unusable = start.unusable;
  // Rule 8 of R7 comes first: a run before the start asks for nothing.
  if (startDate == null) {
    if (unusable == null) return null;
    final first = start.firstPossible;
    if (first != null && date < first) return null;
    return LimitUnjudged(unusable.why);
  }
  if (date < startDate) return null;
  final limit = level.limit;
  final hardware = hardwareApplies(limit.hardware, hardwareOptions);
  if (hardware == false) return null;
  final BoundLimit bound;
  switch (limit) {
    case NoLimit():
      return null;
    case UndecidedLimit(:final question):
      return LimitUnjudged(WaitsFor(question));
    case ToleranceLimit() || PartLimit():
      return const LimitUnjudged(Because(NotJudgedReason.ageNotABound));
    case BoundLimit():
      bound = limit;
  }
  // An open number or unit has no list of answers.
  if (firstQuestion([bound.number, bound.unit]) != null) {
    return LimitUnjudged(
      WaitsFor(
        firstQuestion([bound.level, bound.side, bound.number, bound.unit])!,
      ),
    );
  }
  final unit = bound.unit.valueOrNull!;
  if (!level.quantity.units.contains(unit)) {
    return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
  }
  final number = bound.number.valueOrNull!;
  if (isNotWholeCalendarCount(level.quantity, unit, number)) {
    return const LimitUnjudged(Because(NotJudgedReason.notWholeCalendarCount));
  }
  final count = CalendarCount.of(number, unit)!;
  final spec = AppliedLimitSpec(
    key: level.id,
    form: LimitForm.bound,
    side: bound.side.valueOrNull,
    number: bound.number.valueOrNull,
    numberRaises: bound.numberRaises.valueOrNull,
    unit: unit,
    source: recordedSource(bound.sources),
    editedByUser: editedByUser(bound.sources),
  );
  final limitDate = addCount(startDate, count);

  // The level of the time before, a general rule (decision D39 (6): three
  // answers when the sheet left it open).
  final nearingLevel = LevelRule.of(cellTypes, nearingLevelRule);

  /// What the level gives under one answer of its open parts.
  AnswerOutcome<_Candidate> outcome(
    WarningLevel reached,
    LimitSide side,
    bool numberRaises,
    WarningLevel? nearing,
  ) {
    final raised = switch (side) {
      LimitSide.high =>
        limitDate != null &&
            (date > limitDate || (numberRaises && date == limitDate)),
      LimitSide.low =>
        limitDate == null ||
            date < limitDate ||
            (numberRaises && date == limitDate),
    };
    if (raised) {
      return Raises((level: reached, cause: WarningCause.cellAge, spec: spec));
    }
    // The time before a limit, for a bound high only.
    if (side != LimitSide.high || limitDate == null) {
      return const RaisesNothing();
    }
    final before = readCountRule(cellTypes, nearingTimeRule);
    final CalendarCount ahead;
    switch (before) {
      case RuleNotUsable(:final why):
        return CannotTell(why);
      case RuleUsable(:final value):
        ahead = value;
    }
    final nearingStart = addCount(limitDate, -ahead);
    if (nearingStart != null && date < nearingStart) {
      return const RaisesNothing();
    }
    // The level of the time before is needed only inside that time; it is
    // the general rule's, whatever the level of the limit.
    final unusable = nearingLevel.unusable;
    if (unusable != null || nearing == null) {
      return CannotTell(
        unusable ?? const Because(NotJudgedReason.generalRuleForm),
      );
    }
    return Raises((
      level: nearing,
      cause: WarningCause.cellAgeNearing,
      spec: spec,
    ));
  }

  final every = everyAnswer<_Candidate>(
    parts: [
      OpenPart.of(bound.level, WarningLevel.values),
      OpenPart.of(bound.side, LimitSide.values),
      OpenPart.of(bound.numberRaises, _bothBooleans),
      OpenPart.gate(hardware, hardwareQuestion(bound.hardware)),
      type,
      nearingLevel.part,
    ],
    outcomeOf: (answer) {
      final [
        reached as WarningLevel,
        side as LimitSide,
        edge as bool,
        applies as bool,
        typed as bool,
        nearing as WarningLevel?,
      ] = answer;
      return applies && typed
          ? outcome(reached, side, edge, nearing)
          : const RaisesNothing();
    },
    same: (a, b) => a == b,
    lower: _weaker,
  );
  return switch (every.outcome) {
    RaisesNothing<_Candidate>() => null,
    Raises<_Candidate>(:final value) => (
      value,
      <Why>[?every.mayBeHigher, ...every.alsoHigher],
    ),
    CannotTell<_Candidate>(:final why) => LimitUnjudged(why),
  };
}

// ------------------------------------------------- the dates of the ages

/// The dates of the age levels of one cell (rules.md, R13): what
/// [ageLimitDates] returns.
final class CellAgeDates extends FormatValue {
  /// One entry of [limits] for each age level that applies to the cell, or
  /// [notDated] when none can be listed.
  CellAgeDates(List<AgeLimitDates> limits, {this.notDated})
    : limits = List.unmodifiable(limits);

  /// One entry for each age level that applies to the cell under some
  /// answer of its cell type, in the order [judgeCellAge] judges them: the
  /// age from installation first, then the age from manufacture, each in
  /// the order of the file.
  final List<AgeLimitDates> limits;

  /// Why no level of the cell can be listed: `cellTypeUnknown` for a type
  /// key that the file does not have (the cell then has no entry); null
  /// otherwise.
  final Why? notDated;

  @override
  List<Object?> get props => [limits, notDated];
}

/// The dates of one age level of one cell.
final class AgeLimitDates extends FormatValue {
  /// The level [levelKey], of [quantity], and what can be said of its
  /// dates, [schedule].
  const AgeLimitDates(this.levelKey, this.quantity, this.schedule);

  /// The identifier of the level, as a recorded warning keys it.
  final String levelKey;

  /// The age it counts: from installation or from manufacture.
  final Quantity quantity;

  /// Its dates, or why none can be given.
  final AgeSchedule schedule;

  @override
  List<Object?> get props => [levelKey, quantity, schedule];
}

/// What can be said of the dates of one age level.
sealed class AgeSchedule extends FormatValue {
  const AgeSchedule();
}

/// The level of the warning that a day starts: [AgeWarningLevel], or
/// [AgeLevelNotDecided].
sealed class AgeLevel extends FormatValue {
  const AgeLevel();
}

/// The level of a warning that a date starts: the level that every answer
/// of the sheet gives, or the lowest of them, with the questions whose
/// answers may make it higher ([mayBeHigher]: the warning then means "at
/// least" its level, decision D37 (c)).
final class AgeWarningLevel extends AgeLevel {
  /// [level], higher under some answer of [mayBeHigher].
  AgeWarningLevel(this.level, {List<Why> mayBeHigher = const []})
    : mayBeHigher = List.unmodifiable(mayBeHigher);

  /// The level.
  final WarningLevel level;

  /// The questions whose answers may make it higher; empty when every
  /// answer gives [level].
  final List<Why> mayBeHigher;

  @override
  List<Object?> get props => [level, mayBeHigher];
}

/// The level of the time before cannot be told: the general rule of its
/// level (`GR5`) cannot be read ([why]: `generalRuleMissing` or
/// `generalRuleForm`). [judgeCellAge] says "not judged" on those days.
final class AgeLevelNotDecided extends AgeLevel {
  /// Not decided, [why].
  const AgeLevelNotDecided(this.why);

  /// The reason, or the question.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// A first day of a warning of an age level: [AgeDayGiven], the same under
/// every answer of the sheet, or [AgeDayNotDecided].
sealed class AgeDay extends FormatValue {
  const AgeDay();
}

/// The same day under every answer of the sheet.
final class AgeDayGiven extends AgeDay {
  /// The day [day].
  const AgeDayGiven(this.day);

  /// The day; null only for the day a level is reached, when that day is
  /// after the last date that YYYY-MM-DD can write (never reached).
  final CalendarDate? day;

  @override
  List<Object?> get props => [day];
}

/// The day is not decided: a part that the sheet left open moves it (the
/// edge of the level: its question), or a general rule that it needs cannot
/// be read (`GR4`: its question or its reason). No day is guessed.
final class AgeDayNotDecided extends AgeDay {
  /// Not decided, [why].
  const AgeDayNotDecided(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// A level on the high side: the day its time before starts and the day it
/// is reached, each given when it is the same under every answer of the
/// sheet, and not decided, with its question or its reason, otherwise
/// (decision D37; rules.md, R13 and decision 9.57).
final class AgeDated extends AgeSchedule {
  /// The dates and their levels.
  const AgeDated({
    required this.from,
    required this.limitDate,
    required this.limitDateRaises,
    required this.reachedFrom,
    required this.reachedLevel,
    required this.nearingFrom,
    required this.nearingLevel,
    required this.editedByUser,
  });

  /// The start of the age: the day it counts from. Nothing is raised before
  /// it.
  final CalendarDate from;

  /// The start of the age plus the number of the level, on the calendar
  /// (the last day of the month when the day does not exist, decision D35).
  final CalendarDate limitDate;

  /// Whether [limitDate] itself reaches the level (the edge of the level);
  /// null when the sheet left the edge open: the level is then reached on
  /// [limitDate] or on the day after, and [reachedFrom] is not decided.
  final bool? limitDateRaises;

  /// The first day on which the level is reached: [limitDate], or the day
  /// after it when the limit date itself does not raise
  /// ([AgeDayGiven.day] null when that day is after the last date that
  /// YYYY-MM-DD can write); not decided, with the question of the edge,
  /// when the edge is open.
  final AgeDay reachedFrom;

  /// The level of the warning from [reachedFrom] on (cause `cellAge`).
  final AgeWarningLevel reachedLevel;

  /// The first day of the time before the limit (cause `cellAgeNearing`):
  /// the limit date minus the time of `GR4`, or the start of the age when
  /// that is later; not decided when `GR4` cannot be read, or when one
  /// answer of an open edge leaves no day for it and another leaves one;
  /// null when no answer leaves a day for it.
  final AgeDay? nearingFrom;

  /// The level of the warning from [nearingFrom] to the day before the
  /// level is reached (the level of `GR5`), or not decided when `GR5`
  /// cannot be read; null when [nearingFrom] is null.
  final AgeLevel? nearingLevel;

  /// Whether the number of the level is an edit of the user.
  final bool editedByUser;

  @override
  List<Object?> get props => [
    from,
    limitDate,
    limitDateRaises,
    reachedFrom,
    reachedLevel,
    nearingFrom,
    nearingLevel,
    editedByUser,
  ];
}

/// A level on the low side, which REQUIREMENTS.md gives no meaning for an
/// age (rules.md, R7, rule 3): reached from the start of the age until its
/// limit date, with no time before it. Nothing to announce.
final class AgeDatedLow extends AgeSchedule {
  /// Reached from [from] until [limitDate].
  const AgeDatedLow({
    required this.from,
    required this.limitDate,
    required this.limitDateRaises,
    required this.level,
  });

  /// The start of the age.
  final CalendarDate from;

  /// The limit date, or null when it is outside the dates that YYYY-MM-DD
  /// can write (then reached from [from] on, every day).
  final CalendarDate? limitDate;

  /// Whether [limitDate] itself is still reached.
  final bool limitDateRaises;

  /// The level of the warning.
  final AgeWarningLevel level;

  @override
  List<Object?> get props => [from, limitDate, limitDateRaises, level];
}

/// A level on the high side whose limit date is outside the dates that
/// YYYY-MM-DD can write: nothing on any day.
final class AgeNeverReached extends AgeSchedule {
  /// Never reached.
  const AgeNeverReached();

  @override
  List<Object?> get props => const [];
}

/// The cell has no date to count this age from: the warning of its
/// missing date ([cause], at the level of `GR12` or `GR7`) says so on every
/// day, and the level has nothing to count (rules.md, R7, rules 6 and 7).
final class AgeNoDate extends AgeSchedule {
  /// No date, said by the warning of [cause].
  const AgeNoDate(this.cause);

  /// `cellInstallationDateMissing` or `cellManufactureDateMissing`.
  final WarningCause cause;

  @override
  List<Object?> get props => [cause];
}

/// Nothing to schedule: a part that moves every day of the level is left
/// open by the sheet (its question), or the date cannot be counted (the
/// reason). No date is guessed.
final class AgeNotDated extends AgeSchedule {
  /// Not dated, [why].
  const AgeNotDated(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// The dates of the age levels of [cell], of type [typeKey], on a unit with
/// [hardwareOptions], with [cellTypes] as it applies now (rules.md, R13):
/// for each age level that applies to the cell, the day its time before
/// starts and the day it is reached, each with the level of its warning,
/// each given where every answer of the sheet gives the same day and not
/// decided, with its question or its reason, where an open part moves it
/// (decision D37); or why nothing can be dated. No clock is read: the dates
/// do not depend on the day they are asked.
///
/// They agree with [judgeCellAge] on every day: before the time before,
/// nothing; from its first day to the day before the limit is reached, the
/// warning `cellAgeNearing` at the level of `GR5`; from that day on,
/// `cellAge` at the level of the level. An open edge leaves the day the
/// limit is reached not decided, not the day the time before starts; `GR4`
/// that cannot be read leaves the day the time before starts not decided,
/// and `GR5` that cannot be read its level, not the day the limit is
/// reached. A part that the sheet left open and that moves every day (the
/// side, a hardware condition, the cell type of the level in a file of
/// several types), `GR6`, the number or the unit, gives no date. An open
/// level, of the level or of `GR5`, moves no date: the lowest level is
/// given, with its question.
CellAgeDates ageLimitDates(
  RunCell cell,
  String typeKey,
  CellTypesFile cellTypes, {
  Set<String> hardwareOptions = const {},
}) {
  if (!cellTypes.cellTypes.any((t) => t.id == typeKey)) {
    return CellAgeDates(
      const [],
      notDated: const Because(NotJudgedReason.cellTypeUnknown),
    );
  }
  final limits = <AgeLimitDates>[];
  for (final quantity in ageQuantities) {
    final manufacture = quantity == Quantity.ageFromManufacture;
    AgeSchedule? schedule(CellLevel level, OpenPart type) {
      if (manufacture
          ? cell.manufacture == null
          : cell.installationDate == null) {
        // A level that the sheet left open waits for its question, with or
        // without the date (decision D41 (o)); the others have no date to
        // count from.
        if (level.limit case UndecidedLimit(:final question)) {
          return AgeNotDated(WaitsFor(question));
        }
        return AgeNoDate(
          manufacture
              ? WarningCause.cellManufactureDateMissing
              : WarningCause.cellInstallationDateMissing,
        );
      }
      final start = manufacture
          ? _manufactureStart(cell.manufacture!, cellTypes)
          : _Start(cell.installationDate);
      if (start.notADate) {
        return const AgeNotDated(
          Because(NotJudgedReason.manufactureDateNotADate),
        );
      }
      return _datesOfLevel(level, type, start, cellTypes, hardwareOptions);
    }

    for (final level in cellTypes.levels) {
      if (level.quantity != quantity) continue;
      final type = levelTypePart(level, typeKey, cellTypes);
      if (!type.answers.contains(true)) continue;
      final dates = schedule(level, type);
      if (dates != null) limits.add(AgeLimitDates(level.id, quantity, dates));
    }
  }
  return CellAgeDates(limits);
}

/// The time before a limit under one answer of its edge: no day left for
/// it, its first day, or why that day cannot be told.
typedef _Nearing = ({bool none, CalendarDate? from, Why? why});

/// The dates of one age level from [start], or null when the level does
/// not apply to the cell (its hardware excludes the unit, or it has no
/// limit), with the checks of [_judgeLevel] in the same order.
AgeSchedule? _datesOfLevel(
  CellLevel level,
  OpenPart type,
  _Start start,
  CellTypesFile cellTypes,
  Set<String> hardwareOptions,
) {
  final startDate = start.date;
  if (startDate == null) {
    final unusable = start.unusable;
    return unusable == null ? null : AgeNotDated(unusable.why);
  }
  final limit = level.limit;
  final hardware = hardwareApplies(limit.hardware, hardwareOptions);
  if (hardware == false) return null;
  final BoundLimit bound;
  switch (limit) {
    case NoLimit():
      return null;
    case UndecidedLimit(:final question):
      return AgeNotDated(WaitsFor(question));
    case ToleranceLimit() || PartLimit():
      return const AgeNotDated(Because(NotJudgedReason.ageNotABound));
    case BoundLimit():
      bound = limit;
  }
  if (firstQuestion([bound.number, bound.unit]) != null) {
    return AgeNotDated(
      WaitsFor(
        firstQuestion([bound.level, bound.side, bound.number, bound.unit])!,
      ),
    );
  }
  final unit = bound.unit.valueOrNull!;
  if (!level.quantity.units.contains(unit)) {
    return const AgeNotDated(Because(NotJudgedReason.unitsDiffer));
  }
  final number = bound.number.valueOrNull!;
  if (isNotWholeCalendarCount(level.quantity, unit, number)) {
    return const AgeNotDated(Because(NotJudgedReason.notWholeCalendarCount));
  }
  final count = CalendarCount.of(number, unit)!;
  // A part left open whose answers move every day of the level: the side,
  // the hardware, the cell type in a file of several types (decision D37:
  // a date is given only where every answer gives the same date; decision
  // 9.57). The edge moves the day the limit is reached only; the level
  // moves no date.
  for (final part in [
    OpenPart.of(bound.side, LimitSide.values),
    OpenPart.gate(hardware, hardwareQuestion(bound.hardware)),
    type,
  ]) {
    final question = part.question;
    if (question != null && part.answers.any((a) => a != part.answers.first)) {
      return AgeNotDated(WaitsFor(question));
    }
  }
  final side = bound.side.valueOrNull!;
  final raises = bound.numberRaises.valueOrNull;
  final edge = bound.numberRaises;
  final limitDate = addCount(startDate, count);
  final reachedLevel = _lowestLevel(
    OpenPart.of(bound.level, WarningLevel.values),
  );
  if (side == LimitSide.low) {
    // A bound low, which REQUIREMENTS.md gives no meaning for an age: its
    // last day moves with an open edge, and it is not dated then.
    if (edge case Undecided(:final question)) {
      return AgeNotDated(WaitsFor(question));
    }
    return AgeDatedLow(
      from: startDate,
      limitDate: limitDate,
      limitDateRaises: raises!,
      level: reachedLevel,
    );
  }
  if (limitDate == null) return const AgeNeverReached();

  /// The first day the level is reached, and its time before, under the
  /// answer [raisesAt] of the edge.
  (CalendarDate?, _Nearing) underEdge(bool raisesAt) {
    final reachedFrom = raisesAt ? limitDate : dayAfter(limitDate);
    // The time before is read only when a day from the start on is not yet
    // at the limit, as [judgeCellAge] reads it.
    if (reachedFrom != null && !(startDate < reachedFrom)) {
      return (reachedFrom, (none: true, from: null, why: null));
    }
    switch (readCountRule(cellTypes, nearingTimeRule)) {
      case RuleNotUsable(:final why):
        return (reachedFrom, (none: false, from: null, why: why));
      case RuleUsable(:final value):
        final nearingStart = addCount(limitDate, -value);
        final from = nearingStart == null || nearingStart < startDate
            ? startDate
            : nearingStart;
        final none = reachedFrom != null && !(from < reachedFrom);
        return (reachedFrom, (none: none, from: none ? null : from, why: null));
    }
  }

  final answers = [
    for (final raisesAt in OpenPart.of(edge, _bothBooleans).answers)
      underEdge(raisesAt! as bool),
  ];
  final edgeWhy = switch (edge) {
    Undecided(:final question) => WaitsFor(question),
    Known() => null,
  };
  final (firstReached, firstNearing) = answers.first;
  final AgeDay reachedFrom = answers.every((a) => a.$1 == firstReached)
      ? AgeDayGiven(firstReached)
      : AgeDayNotDecided(edgeWhy!);
  final nearings = [for (final a in answers) a.$2];
  final AgeDay? nearingFrom;
  if (nearings.every((n) => n.none)) {
    nearingFrom = null;
  } else if (nearings.map((n) => n.why).nonNulls.firstOrNull case final why?) {
    nearingFrom = AgeDayNotDecided(why);
  } else if (nearings.every((n) => n == firstNearing)) {
    nearingFrom = AgeDayGiven(firstNearing.from);
  } else {
    nearingFrom = AgeDayNotDecided(edgeWhy!);
  }
  AgeLevel? nearingLevel;
  if (nearingFrom != null) {
    final rule = LevelRule.of(cellTypes, nearingLevelRule);
    final unusable = rule.unusable;
    nearingLevel = unusable != null
        ? AgeLevelNotDecided(unusable)
        : _lowestLevel(rule.part);
  }
  return AgeDated(
    from: startDate,
    limitDate: limitDate,
    limitDateRaises: raises,
    reachedFrom: reachedFrom,
    reachedLevel: reachedLevel,
    nearingFrom: nearingFrom,
    nearingLevel: nearingLevel,
    editedByUser: editedByUser(bound.sources),
  );
}

/// The level that every answer of [part] gives, or the lowest of them with
/// the question of the part (decision D37 (c)).
AgeWarningLevel _lowestLevel(OpenPart part) {
  final every = everyAnswer<WarningLevel>(
    parts: [part],
    outcomeOf: (answer) => Raises(answer.single! as WarningLevel),
    same: (a, b) => a == b,
    lower: lowerLevel,
  );
  final level = (every.outcome as Raises<WarningLevel>).value;
  return AgeWarningLevel(
    level,
    mayBeHigher: [?every.mayBeHigher, ...every.alsoHigher],
  );
}
