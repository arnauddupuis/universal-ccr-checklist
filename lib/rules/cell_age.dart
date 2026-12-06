/// The age of a cell at a date (docs/step-7/rules.md, R7).
///
/// Every limit, the day of a manufacture date without day, the time before
/// a limit and every level are read from the cell types file. The date is
/// an input: the rules never read a clock.
library;

import '../core/dates/calendar_date.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'calendar.dart';
import 'general_rules.dart';
import 'judgement.dart';
import 'limits.dart';
import 'run_input.dart';

/// The quantities of age, in the order they are judged.
const List<Quantity> ageQuantities = [
  Quantity.ageFromInstallation,
  Quantity.ageFromManufacture,
];

/// Whether [level] applies to a cell of type [typeKey]: true, false, or
/// null when the cell type of the level is undecided.
bool? levelApplies(CellLevel level, String typeKey) {
  final type = level.cellType;
  if (type is Undecided<String?>) return null;
  final named = type.valueOrNull;
  return named == null || named == typeKey;
}

/// The age warnings of [cell], of type [typeKey], at [date], on a unit with
/// [hardwareOptions]: at most one warning per age quantity (the highest
/// level), the warning of a missing manufacture date, and what could not be
/// judged. Every entry is about the cell only; the caller says which value
/// it is attached to.
RunJudgement judgeCellAge(
  RunCell cell,
  String typeKey,
  CellTypesFile cellTypes,
  CalendarDate date, {
  Set<String> hardwareOptions = const {},
}) {
  final place = RunPlace(cellId: cell.cellId);
  final warnings = <JudgedWarning>[];
  final notJudged = <NotJudged>[];
  void unjudged(String? what, {String? question, NotJudgedReason? reason}) =>
      notJudged.add(
        NotJudged(place: place, what: what, question: question, reason: reason),
      );

  for (final quantity in ageQuantities) {
    final levels = [
      for (final level in cellTypes.levels)
        if (level.quantity == quantity) level,
    ];
    final manufacture = quantity == Quantity.ageFromManufacture;
    if (manufacture && cell.manufacture == null) {
      _missingManufacture(cellTypes, place, warnings, unjudged);
      continue;
    }
    if (!manufacture && cell.installationDate == null) {
      for (final level in levels) {
        if (levelApplies(level, typeKey) == true) {
          unjudged(level.id, reason: NotJudgedReason.noInstallationDate);
        }
      }
      continue;
    }
    final start = manufacture
        ? _manufactureStart(cell.manufacture!, cellTypes)
        : _Start(cell.installationDate);
    final candidates = <_Candidate>[];
    for (final level in levels) {
      final applies = levelApplies(level, typeKey);
      if (applies == false) continue;
      final verdict = _judgeLevel(
        level,
        applies,
        start,
        date,
        cellTypes,
        hardwareOptions,
      );
      switch (verdict) {
        case _Candidate():
          candidates.add(verdict);
        case LimitUnjudged(:final question, :final reason):
          unjudged(level.id, question: question, reason: reason);
        case null:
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

/// The start of an age: a date, or why it is not known.
final class _Start {
  const _Start(this.date, {this.firstPossible, this.unusable});

  /// The start, when known.
  final CalendarDate? date;

  /// For a manufacture date without day whose day rule cannot be used: the
  /// first day of its month, before which the run is surely before the
  /// start.
  final CalendarDate? firstPossible;

  /// Why the start is not known.
  final RuleNotUsable<BigInt>? unusable;
}

_Start _manufactureStart(MonthDate manufacture, CellTypesFile cellTypes) {
  final day = manufacture.day;
  if (day != null) {
    return _Start(
      CalendarDate.tryCreate(manufacture.year, manufacture.month, day),
    );
  }
  final first = CalendarDate.tryCreate(
    manufacture.year,
    manufacture.month,
    CalendarDate.minimum.day,
  );
  if (first == null) return const _Start(null);
  final rule = readWholeRule(cellTypes, manufactureDayRule);
  return switch (rule) {
    RuleUsable(:final value) => _Start(
      lastDayAtMost(manufacture.year, manufacture.month, value),
    ),
    RuleNotUsable() => _Start(null, firstPossible: first, unusable: rule),
  };
}

final class _Candidate {
  const _Candidate(this.level, this.cause, this.spec);

  final WarningLevel level;
  final WarningCause cause;
  final AppliedLimitSpec spec;
}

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

/// One age level: a candidate warning, what is not judged, or null.
Object? _judgeLevel(
  CellLevel level,
  bool? applies,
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
    return LimitUnjudged(question: unusable.question, reason: unusable.reason);
  }
  if (date < startDate) return null;
  if (applies == null) {
    return LimitUnjudged(question: (level.cellType as Undecided).question);
  }
  final limit = level.limit;
  final hardware = hardwareApplies(limit.hardware, hardwareOptions);
  if (hardware == false) return null;
  final BoundLimit bound;
  switch (limit) {
    case NoLimit():
      return null;
    case UndecidedLimit(:final question):
      return LimitUnjudged(question: question);
    case ToleranceLimit() || PartLimit():
      return const LimitUnjudged(reason: NotJudgedReason.ageNotABound);
    case BoundLimit():
      bound = limit;
  }
  final question = firstQuestion([
    bound.level,
    bound.side,
    bound.numberRaises,
    bound.number,
    bound.unit,
    bound.hardware,
  ]);
  if (question != null) return LimitUnjudged(question: question);
  final unit = bound.unit.valueOrNull!;
  if (!level.quantity.units.contains(unit)) {
    return const LimitUnjudged(reason: NotJudgedReason.unitsDiffer);
  }
  final count = CalendarCount.of(bound.number.valueOrNull!, unit);
  if (count == null) {
    return const LimitUnjudged(reason: NotJudgedReason.notWholeCalendarCount);
  }
  final side = bound.side.valueOrNull!;
  final numberRaises = bound.numberRaises.valueOrNull!;
  final spec = AppliedLimitSpec(
    key: level.id,
    form: LimitForm.bound,
    side: side,
    number: bound.number.valueOrNull,
    numberRaises: numberRaises,
    unit: unit,
    source: recordedSource(bound.sources),
    editedByUser: editedByUser(bound.sources),
  );
  final limitDate = addCount(startDate, count);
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
    return _Candidate(bound.level.valueOrNull!, WarningCause.cellAge, spec);
  }
  // The time before a limit, for a bound high only.
  if (side != LimitSide.high || limitDate == null) return null;
  final before = readCountRule(cellTypes, nearingTimeRule);
  final nearingLevel = readLevelRule(cellTypes, nearingLevelRule);
  final CalendarCount ahead;
  switch (before) {
    case RuleNotUsable(:final question, :final reason):
      return LimitUnjudged(question: question, reason: reason);
    case RuleUsable(:final value):
      ahead = value;
  }
  final WarningLevel nearing;
  switch (nearingLevel) {
    case RuleNotUsable(:final question, :final reason):
      return LimitUnjudged(question: question, reason: reason);
    case RuleUsable(:final value):
      nearing = value;
  }
  final nearingStart = addCount(limitDate, -ahead);
  if (nearingStart != null && date < nearingStart) return null;
  return _Candidate(nearing, WarningCause.cellAgeNearing, spec);
}

void _missingManufacture(
  CellTypesFile cellTypes,
  RunPlace place,
  List<JudgedWarning> warnings,
  void Function(String?, {String? question, NotJudgedReason? reason}) unjudged,
) {
  switch (readLevelRule(cellTypes, missingManufactureLevelRule)) {
    case RuleNotUsable(:final question, :final reason):
      unjudged(missingManufactureLevelRule, question: question, reason: reason);
    case RuleUsable(:final value, :final rule):
      warnings.add(
        JudgedWarning(
          level: value,
          cause: WarningCause.cellManufactureDateMissing,
          place: place,
          limit: AppliedLimitSpec(
            key: rule.id,
            form: LimitForm.none,
            source: recordedSource(rule.sources),
            editedByUser: editedByUser(rule.sources),
          ),
        ),
      );
  }
}
