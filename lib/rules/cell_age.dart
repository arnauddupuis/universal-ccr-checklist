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
///
/// A [typeKey] that is not a cell type of [cellTypes] gives one entry not
/// judged, `cellTypeUnknown`, and nothing else.
RunJudgement judgeCellAge(
  RunCell cell,
  String typeKey,
  CellTypesFile cellTypes,
  CalendarDate date, {
  Set<String> hardwareOptions = const {},
}) {
  final place = RunPlace(cellId: cell.cellId);
  if (!cellTypes.cellTypes.any((t) => t.id == typeKey)) {
    return RunJudgement(
      notJudged: [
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
  void unjudged(String? what, Why why) =>
      notJudged.add(NotJudged(place: place, what: what, why: why));

  for (final quantity in ageQuantities) {
    final levels = [
      for (final level in cellTypes.levels)
        if (level.quantity == quantity && levelApplies(level, typeKey) != false)
          level,
    ];
    final manufacture = quantity == Quantity.ageFromManufacture;
    if (manufacture && cell.manufacture == null) {
      _missingManufacture(cellTypes, place, warnings, unjudged);
      continue;
    }
    if (!manufacture && cell.installationDate == null) {
      for (final level in levels) {
        final type = level.cellType;
        unjudged(
          level.id,
          type is Undecided<String?>
              ? WaitsFor(type.question)
              : const Because(NotJudgedReason.noInstallationDate),
        );
      }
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
    for (final level in levels) {
      final verdict = _judgeLevel(
        level,
        levelApplies(level, typeKey),
        start,
        date,
        cellTypes,
        hardwareOptions,
      );
      switch (verdict) {
        case _Candidate():
          candidates.add(verdict);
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

/// One age level: a candidate warning, what is not judged, or null.
///
/// The cell type of the level, its hardware and its edge (whether the limit
/// date itself raises it) may be undecided: the level is judged where every
/// answer gives the same result, and only there (decision D36 (1) of the
/// main session; rules.md, R7).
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
  final question = firstQuestion([
    bound.level,
    bound.side,
    bound.number,
    bound.unit,
  ]);
  if (question != null) return LimitUnjudged(WaitsFor(question));
  final unit = bound.unit.valueOrNull!;
  if (!level.quantity.units.contains(unit)) {
    return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
  }
  final count = CalendarCount.of(bound.number.valueOrNull!, unit);
  if (count == null) {
    return const LimitUnjudged(Because(NotJudgedReason.notWholeCalendarCount));
  }
  final side = bound.side.valueOrNull!;
  final spec = AppliedLimitSpec(
    key: level.id,
    form: LimitForm.bound,
    side: side,
    number: bound.number.valueOrNull,
    numberRaises: bound.numberRaises.valueOrNull,
    unit: unit,
    source: recordedSource(bound.sources),
    editedByUser: editedByUser(bound.sources),
  );
  final limitDate = addCount(startDate, count);

  /// What the level gives when the limit date itself raises it or not.
  Object? outcome(bool numberRaises) {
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
      return (
        level: bound.level.valueOrNull!,
        cause: WarningCause.cellAge,
        spec: spec,
      );
    }
    // The time before a limit, for a bound high only.
    if (side != LimitSide.high || limitDate == null) return null;
    final before = readCountRule(cellTypes, nearingTimeRule);
    final CalendarCount ahead;
    switch (before) {
      case RuleNotUsable(:final why):
        return LimitUnjudged(why);
      case RuleUsable(:final value):
        ahead = value;
    }
    final nearingStart = addCount(limitDate, -ahead);
    if (nearingStart != null && date < nearingStart) return null;
    // The level of the time before is needed only inside that time.
    return switch (readLevelRule(cellTypes, nearingLevelRule)) {
      RuleNotUsable(:final why) => LimitUnjudged(why),
      RuleUsable(:final value) => (
        level: value,
        cause: WarningCause.cellAgeNearing,
        spec: spec,
      ),
    };
  }

  // Every answer of what is undecided: the cell type of the level (does it
  // name this cell's type), its hardware, its edge.
  final typeAnswers = applies == null ? _bothBooleans : const [true];
  final hardwareAnswers = hardware == null ? _bothBooleans : const [true];
  final edgeAnswers = candidates(bound.numberRaises, _bothBooleans);
  final outcomes = <_Answer, Object?>{
    for (final t in typeAnswers)
      for (final h in hardwareAnswers)
        for (final e in edgeAnswers)
          (type: t, hardware: h, edge: e): t && h ? outcome(e) : null,
  };
  final first = outcomes.values.first;
  if (outcomes.values.every((o) => o == first)) return first;
  // The answers differ: the question of a part whose answers change the
  // result, the edge first, then the hardware, then the cell type.
  final type = level.cellType;
  final parts = <(String?, _Answer Function(_Answer))>[
    (
      firstQuestion([bound.numberRaises]),
      (a) => (type: a.type, hardware: a.hardware, edge: !a.edge),
    ),
    (
      hardwareQuestion(bound.hardware),
      (a) => (type: a.type, hardware: !a.hardware, edge: a.edge),
    ),
    (
      type is Undecided<String?> ? type.question : null,
      (a) => (type: !a.type, hardware: a.hardware, edge: a.edge),
    ),
  ];
  final asked = [
    for (final (question, flip) in parts)
      if (question != null &&
          outcomes.entries.any((a) {
            final other = flip(a.key);
            return outcomes.containsKey(other) && outcomes[other] != a.value;
          }))
        question,
  ];
  // Two answers that differ differ in one part at least, so one is asked.
  return LimitUnjudged(WaitsFor(asked.first));
}

/// One answer of what a level leaves undecided.
typedef _Answer = ({bool type, bool hardware, bool edge});

void _missingManufacture(
  CellTypesFile cellTypes,
  RunPlace place,
  List<JudgedWarning> warnings,
  void Function(String?, Why) unjudged,
) {
  switch (readLevelRule(cellTypes, missingManufactureLevelRule)) {
    case RuleNotUsable(:final why):
      unjudged(missingManufactureLevelRule, why);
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
