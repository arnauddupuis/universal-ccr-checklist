/// The age of a cell at a date (docs/step-7/rules.md, R7).
///
/// Every limit, the day of a manufacture date without day, the time before
/// a limit and every level are read from the cell types file. The date is
/// an input: the rules never read a clock.
library;

import '../core/dates/calendar_date.dart';
import '../data/format/format_model.dart';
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
  final count = CalendarCount.of(bound.number.valueOrNull!, unit);
  if (count == null) {
    return const LimitUnjudged(Because(NotJudgedReason.notWholeCalendarCount));
  }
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
