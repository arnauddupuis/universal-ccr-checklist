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

  @override
  List<Object?> get props => [number, unit, kind, keepGoing, generalRule];
}

/// The duration is not decided: [question] or [reason].
final class DurationNotDecided extends DurationResolution {
  /// Not decided.
  const DurationNotDecided({this.question, this.reason});

  /// The question it waits for.
  final String? question;

  /// Otherwise, why.
  final NotJudgedReason? reason;

  @override
  List<Object?> get props => [question, reason];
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
DurationResolution resolveDuration(
  ChecklistRow row,
  StepRole? role,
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
      return _withoutDuration(row, role, cellTypes);
    case UndecidedDuration(:final question):
      return DurationNotDecided(question: question);
    case TimedDuration():
      final question = firstQuestion([
        chosen.number,
        chosen.unit,
        chosen.kind,
        chosen.keepGoing,
      ]);
      if (question != null) return DurationNotDecided(question: question);
      final kind = chosen.kind.valueOrNull!;
      return ResolvedDuration(
        number: chosen.number.valueOrNull!,
        unit: chosen.unit.valueOrNull!,
        kind: kind,
        keepGoing: _keepGoing(kind, chosen.keepGoing.valueOrNull!),
      );
    case DefaultDuration(:final keepGoing):
      if (keepGoing is Undecided<bool>) {
        return DurationNotDecided(question: keepGoing.question);
      }
      final forRole = chosen.forRole ?? role ?? _singleRole(row);
      if (forRole == null) {
        return const DurationNotDecided(
          reason: NotJudgedReason.generalRuleMissing,
        );
      }
      return _fromGeneralRule(forRole, cellTypes, keepGoing.valueOrNull);
  }
}

/// A row that gives no duration for [role]: the general rule of that role
/// when the row has that role and the file has one (REQUIREMENTS.md,
/// "Timed steps": the default applies "When neither the checklist nor the
/// manufacturer's manual gives a duration").
DurationResolution _withoutDuration(
  ChecklistRow row,
  StepRole? role,
  CellTypesFile cellTypes,
) {
  if (role == null) return const NoDuration();
  if (row.roles.any((r) => r is Known<StepRole> && r.value == role) &&
      cellTypes.generalRules.any((g) => g.defaultFor == role)) {
    return _fromGeneralRule(role, cellTypes, null);
  }
  final undecided = firstQuestion(row.roles);
  if (undecided != null) return DurationNotDecided(question: undecided);
  return const NoDuration();
}

DurationResolution _fromGeneralRule(
  StepRole role,
  CellTypesFile cellTypes,
  bool? keepGoing,
) {
  GeneralRule? rule;
  for (final g in cellTypes.generalRules) {
    if (g.defaultFor == role) rule = rule ?? g;
  }
  if (rule == null) {
    return const DurationNotDecided(reason: NotJudgedReason.generalRuleMissing);
  }
  const form = DurationNotDecided(reason: NotJudgedReason.generalRuleForm);
  final value = rule.value;
  if (value is Undecided<RuleValue>) {
    return DurationNotDecided(question: value.question);
  }
  final kindPart = rule.kind;
  if (kindPart == null) return form;
  if (kindPart is Undecided<DurationKind>) {
    return DurationNotDecided(question: kindPart.question);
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
    generalRule: rule.id,
  );
}

/// "Keep going" is never offered on a maximum (REQUIREMENTS.md, "Timed
/// steps": "Where a duration is a maximum, the possibility to keep going is
/// not offered.").
KeepGoing _keepGoing(DurationKind kind, bool keepGoing) =>
    kind != DurationKind.maximum && keepGoing
    ? KeepGoing.offered
    : KeepGoing.notOffered;

/// The one decided role of [row], or null.
StepRole? _singleRole(ChecklistRow row) {
  final known = [
    for (final r in row.roles)
      if (r is Known<StepRole>) r.value,
  ];
  return known.length == row.roles.length ? known.singleOrNull : null;
}
