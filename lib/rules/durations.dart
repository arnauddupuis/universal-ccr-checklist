/// The duration of a role of a row (docs/step-7/rules.md, R11).
///
/// The number, the unit, the kind and "keep going" come from the file: the
/// row's own duration, or the general rule whose `defaultFor` is the role.
/// No duration is converted and none is compared with another.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'judgement.dart';
import 'limits.dart';

/// Whether the diver may let the timer run on.
enum KeepGoing {
  /// Offered.
  offered,

  /// Not offered: the file says no, or the duration is a maximum.
  notOffered,

  /// The file does not say (a role without a duration of the row, which
  /// takes its general rule, and whose kind is not a maximum).
  notGiven,

  /// The sheet has not decided it yet: [ResolvedDuration.keepGoingQuestion]
  /// is the question it waits for. The number, the unit and the kind are
  /// decided, and returned.
  notDecided,
}

/// What [resolveDuration] returns.
sealed class DurationResolution extends FormatValue {
  const DurationResolution();
}

/// A duration, as the file gives it.
final class ResolvedDuration extends DurationResolution {
  /// [number] [unit], a [kind]; [generalRule] is the identifier of the
  /// general rule it came from, or null when it is the row's own.
  const ResolvedDuration({
    required this.number,
    required this.unit,
    required this.kind,
    required this.keepGoing,
    this.keepGoingQuestion,
    this.generalRule,
  });

  /// The number, above zero.
  final ExactDecimal number;

  /// Its unit.
  final DurationUnit unit;

  /// Minimum or maximum.
  final DurationKind kind;

  /// Whether the timer may run on.
  final KeepGoing keepGoing;

  /// When [keepGoing] is [KeepGoing.notDecided], the question it waits for;
  /// null otherwise.
  final String? keepGoingQuestion;

  /// The general rule it came from, or null.
  final String? generalRule;

  /// The duration, for comparing with a time held; null when it does not
  /// fit a [Duration].
  Duration? get asDuration {
    final perUnit = switch (unit) {
      DurationUnit.seconds => Duration.microsecondsPerSecond,
      DurationUnit.minutes => Duration.microsecondsPerMinute,
    };
    final micros = (number * ExactDecimal.fromInt(perUnit)).cut(
      ExactDecimal.zero.scale,
    );
    return micros.unscaled.isValidInt
        ? Duration(microseconds: micros.unscaled.toInt())
        : null;
  }

  /// Whether a test really held for [held] reached this duration: held at
  /// least as long, whatever its kind (decision D39 (1)). Exact: the time
  /// held, in microseconds, against the number of the file in its unit.
  bool reachedBy(Duration held) {
    final perUnit = switch (unit) {
      DurationUnit.seconds => Duration.microsecondsPerSecond,
      DurationUnit.minutes => Duration.microsecondsPerMinute,
    };
    return ExactDecimal.fromInt(held.inMicroseconds) >=
        number * ExactDecimal.fromInt(perUnit);
  }

  @override
  List<Object?> get props => [
    number,
    unit,
    kind,
    keepGoing,
    keepGoingQuestion,
    generalRule,
  ];
}

/// The duration is not decided, [why].
final class DurationNotDecided extends DurationResolution {
  /// Not decided.
  const DurationNotDecided(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  /// The question, or null.
  String? get question => why.question;

  /// The reason, or null.
  NotJudgedReason? get reason => why.reason;

  @override
  List<Object?> get props => [why];
}

/// The row has no duration for the role.
final class NoDuration extends DurationResolution {
  /// None.
  const NoDuration();

  @override
  List<Object?> get props => const [];
}

/// The duration of [role] on [row], with the general rules of [cellTypes].
/// With no [role], only a row's single duration without role is resolved.
///
/// The role is a role of the row: asked for a role that the row does not
/// have, there is no duration (or the question of a role of the row that
/// the sheet has not decided), never the duration of another role.
DurationResolution resolveDuration(
  ChecklistRow row,
  StepRole? role,
  CellTypesFile cellTypes,
) {
  final hasRole =
      role != null &&
      row.roles.any((r) => r is Known<StepRole> && r.value == role);
  final durations = row.durations;
  if (role != null && !hasRole) {
    final undecided = firstQuestion(row.roles);
    if (undecided == null) return const NoDuration();
    // A role of the row is undecided, so the role asked may be its own. The
    // row's one duration given without a role is its duration whatever the
    // answer; a default needs the role.
    final single = durations.singleOrNull;
    if (single is TimedDuration && single.forRole == null) {
      return _timed(single);
    }
    return DurationNotDecided(WaitsFor(undecided));
  }
  return _resolve(row, role, hasRole, cellTypes);
}

/// The duration of [row] under one answer of its open roles: [role] taken
/// as a role of the row (decision D37; rules.md, R11, rule 6), or, with no
/// [role], the row's single duration without role.
DurationResolution resolveDurationAs(
  ChecklistRow row,
  StepRole? role,
  CellTypesFile cellTypes,
) => _resolve(row, role, role != null, cellTypes);

DurationResolution _resolve(
  ChecklistRow row,
  StepRole? role,
  bool hasRole,
  CellTypesFile cellTypes,
) {
  final durations = row.durations;
  StepDuration? chosen;
  final single = durations.singleOrNull;
  if (single != null && single.forRole == null) {
    chosen = single;
  } else {
    for (final d in durations) {
      if (d.forRole == role) chosen = d;
    }
  }
  switch (chosen) {
    case null:
      // A row with the role and no duration for it: the general rule of the
      // role (REQUIREMENTS.md, "Timed steps": the default applies "When
      // neither the checklist nor the manufacturer's manual gives a
      // duration"); "keep going" is then not given.
      return hasRole && role != null
          ? _fromGeneralRule(role, cellTypes, null)
          : const NoDuration();
    case UndecidedDuration(:final question):
      return DurationNotDecided(WaitsFor(question));
    case TimedDuration():
      return _timed(chosen);
    case DefaultDuration(:final keepGoing):
      final forRole = chosen.forRole ?? role ?? _singleRole(row);
      if (forRole == null) {
        return const DurationNotDecided(
          Because(NotJudgedReason.generalRuleMissing),
        );
      }
      return _fromGeneralRule(forRole, cellTypes, keepGoing);
  }
}

/// A duration given by the row: its number, unit and kind, or the question
/// of the first of them that is undecided.
DurationResolution _timed(TimedDuration d) {
  final question = firstQuestion([d.number, d.unit, d.kind]);
  if (question != null) return DurationNotDecided(WaitsFor(question));
  final kind = d.kind.valueOrNull!;
  return ResolvedDuration(
    number: d.number.valueOrNull!,
    unit: d.unit.valueOrNull!,
    kind: kind,
    keepGoing: _keepGoing(kind, d.keepGoing),
    keepGoingQuestion: _keepGoingQuestion(kind, d.keepGoing),
  );
}

DurationResolution _fromGeneralRule(
  StepRole role,
  CellTypesFile cellTypes,
  Decided<bool>? keepGoing,
) {
  GeneralRule? rule;
  for (final g in cellTypes.generalRules) {
    if (g.defaultFor == role) rule = rule ?? g;
  }
  if (rule == null) {
    return const DurationNotDecided(
      Because(NotJudgedReason.generalRuleMissing),
    );
  }
  const form = DurationNotDecided(Because(NotJudgedReason.generalRuleForm));
  final value = rule.value;
  if (value is Undecided<RuleValue>) {
    return DurationNotDecided(WaitsFor(value.question));
  }
  final kindPart = rule.kind;
  if (kindPart == null) return form;
  if (kindPart is Undecided<DurationKind>) {
    return DurationNotDecided(WaitsFor(kindPart.question));
  }
  final number = value.valueOrNull;
  if (number is! NumberRuleValue) return form;
  final unit = switch (number.unit) {
    FormatUnit.seconds => DurationUnit.seconds,
    FormatUnit.minutes => DurationUnit.minutes,
    _ => null,
  };
  if (unit == null || number.number <= ExactDecimal.zero) return form;
  final kind = kindPart.valueOrNull!;
  return ResolvedDuration(
    number: number.number,
    unit: unit,
    kind: kind,
    keepGoing: keepGoing == null
        ? (kind == DurationKind.maximum
              ? KeepGoing.notOffered
              : KeepGoing.notGiven)
        : _keepGoing(kind, keepGoing),
    keepGoingQuestion: keepGoing == null
        ? null
        : _keepGoingQuestion(kind, keepGoing),
    generalRule: rule.id,
  );
}

/// "Keep going" is never offered on a maximum (REQUIREMENTS.md, "Timed
/// steps": "Where a duration is a maximum, the possibility to keep going is
/// not offered."), whatever the file says of it; otherwise it is what the
/// file says, or not decided.
KeepGoing _keepGoing(DurationKind kind, Decided<bool> keepGoing) {
  if (kind == DurationKind.maximum) return KeepGoing.notOffered;
  if (keepGoing is Undecided<bool>) return KeepGoing.notDecided;
  return keepGoing.valueOrNull! ? KeepGoing.offered : KeepGoing.notOffered;
}

/// The question of [keepGoing] when it is what [_keepGoing] leaves not
/// decided.
String? _keepGoingQuestion(DurationKind kind, Decided<bool> keepGoing) =>
    kind != DurationKind.maximum && keepGoing is Undecided<bool>
    ? keepGoing.question
    : null;

/// The one decided role of [row], or null.
StepRole? _singleRole(ChecklistRow row) {
  final known = [
    for (final r in row.roles)
      if (r is Known<StepRole>) r.value,
  ];
  return known.length == row.roles.length ? known.singleOrNull : null;
}
