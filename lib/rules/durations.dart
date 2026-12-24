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
  bool reachedBy(Duration held) => _reached(held, number, unit);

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

/// Whether [held] is at least [number] [unit]: exact, the time held in
/// microseconds against the number of the file in its unit.
bool _reached(Duration held, ExactDecimal number, DurationUnit unit) {
  final perUnit = switch (unit) {
    DurationUnit.seconds => Duration.microsecondsPerSecond,
    DurationUnit.minutes => Duration.microsecondsPerMinute,
  };
  return ExactDecimal.fromInt(held.inMicroseconds) >=
      number * ExactDecimal.fromInt(perUnit);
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

/// The roles that a general rule can give a duration by default: the format
/// gives `defaultFor` only these two (checklist-format.md, "General rules":
/// "`defaultFor` (`negativeCheck` or `positiveCheck`, at most one rule
/// each"); rules.md, R11, rule 1. A pre-breathe without a duration has none.
const Set<StepRole> _rolesWithDefault = {
  StepRole.negativeCheck,
  StepRole.positiveCheck,
};

/// The duration of [row] that [role] takes: its one duration given without
/// a role, or the one given for [role]; null when there is none.
StepDuration? _chosen(ChecklistRow row, StepRole? role) {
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
  return chosen;
}

DurationResolution _resolve(
  ChecklistRow row,
  StepRole? role,
  bool hasRole,
  CellTypesFile cellTypes,
) {
  final chosen = _chosen(row, role);
  switch (chosen) {
    case null:
      // A row with the role and no duration for it: the general rule of the
      // role, for the negative and the positive check only (REQUIREMENTS.md,
      // "Timed steps": the default applies "When neither the checklist nor
      // the manufacturer's manual gives a duration for the negative or the
      // positive check"); "keep going" is then not given.
      return hasRole && role != null && _rolesWithDefault.contains(role)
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
      // As for the time held ([timeToReachAs]): a pre-breathe has no
      // default (rule 1 of R11), so the one `default` of a row with a check
      // and a pre-breathe is the check's, and a timer and the record of
      // the same row never disagree.
      if (!_rolesWithDefault.contains(forRole)) return const NoDuration();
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

/// The default duration of [role]: the general rule whose `defaultFor` is
/// [role], its number and unit, and its kind as the file has it; or why it
/// cannot be used. Its kind left open is the question, unless [anyKind]
/// (a time held, decision D39 (1): "whatever the kind of that duration").
Object _readDefault(
  StepRole role,
  CellTypesFile cellTypes, {
  required bool anyKind,
}) {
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
  if (!anyKind && kindPart is Undecided<DurationKind>) {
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
  return (rule: rule, number: number.number, unit: unit, kind: kindPart);
}

/// A default read by [_readDefault].
typedef _Default = ({
  GeneralRule rule,
  ExactDecimal number,
  DurationUnit unit,
  Decided<DurationKind> kind,
});

DurationResolution _fromGeneralRule(
  StepRole role,
  CellTypesFile cellTypes,
  Decided<bool>? keepGoing,
) {
  final read = _readDefault(role, cellTypes, anyKind: false);
  if (read is! _Default) return read as DurationNotDecided;
  final kind = read.kind.valueOrNull!;
  final rule = read.rule;
  return ResolvedDuration(
    number: read.number,
    unit: read.unit,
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

/// What a time held is compared with ([timeToReachAs]).
sealed class TimeToReach extends FormatValue {
  const TimeToReach();
}

/// The number and the unit of a duration, whatever its kind.
final class ReachDuration extends TimeToReach {
  /// [number] [unit].
  const ReachDuration(this.number, this.unit);

  /// The number, above zero.
  final ExactDecimal number;

  /// Its unit.
  final DurationUnit unit;

  /// Whether a test really held for [held] reached it: held at least as
  /// long (decision D39 (1)), exactly.
  bool reachedBy(Duration held) => _reached(held, number, unit);

  @override
  List<Object?> get props => [number, unit];
}

/// The duration is not decided, [why].
final class ReachNotDecided extends TimeToReach {
  /// Not decided; [number], when the row decided the number of its
  /// duration and left only its unit open.
  const ReachNotDecided(this.why, {this.number});

  /// The question it waits for, or the reason.
  final Why why;

  /// The number of the duration when only its unit is open, or null.
  final ExactDecimal? number;

  /// Whether some answer of what is open may leave [held] short of the
  /// duration: always, unless only the unit is open and [held] reaches
  /// [number] in every unit of a duration (review of the gate of M3,
  /// finding 2). Used for an entry "is it higher?" beside a short role
  /// only: alone, an open unit is not judged whatever the time held
  /// (decision D37).
  bool mayBeShort(Duration held) {
    final n = number;
    return n == null || DurationUnit.values.any((u) => !_reached(held, n, u));
  }

  @override
  List<Object?> get props => [why, number];
}

/// The row has no duration for the role.
final class NothingToReach extends TimeToReach {
  /// None.
  const NothingToReach();

  @override
  List<Object?> get props => const [];
}

/// What a time held on [row] is compared with, under one answer of its
/// open roles ([role] taken as a role of the row, as [resolveDurationAs]):
/// the number and the unit of its duration, the row's own or the default
/// of a general rule (rules.md, R11, rules 1 to 4), **whatever its kind**
/// (decision D39 (1): "that time is below the duration that the checklist
/// gives the row, whatever the kind of that duration"): a kind left open is
/// no question here, since a minimum and a maximum are compared the same
/// way. "Keep going" is not read.
TimeToReach timeToReachAs(
  ChecklistRow row,
  StepRole? role,
  CellTypesFile cellTypes,
) {
  ReachNotDecided notDecided(Why why) => ReachNotDecided(why);
  TimeToReach fromDefault(StepRole role) {
    final read = _readDefault(role, cellTypes, anyKind: true);
    return read is _Default
        ? ReachDuration(read.number, read.unit)
        : notDecided((read as DurationNotDecided).why);
  }

  final chosen = _chosen(row, role);
  switch (chosen) {
    case null:
      return role != null && _rolesWithDefault.contains(role)
          ? fromDefault(role)
          : const NothingToReach();
    case UndecidedDuration(:final question):
      return notDecided(WaitsFor(question));
    case TimedDuration():
      final question = firstQuestion([chosen.number, chosen.unit]);
      if (question != null) {
        return ReachNotDecided(
          WaitsFor(question),
          number: chosen.number.valueOrNull,
        );
      }
      return ReachDuration(
        chosen.number.valueOrNull!,
        chosen.unit.valueOrNull!,
      );
    case DefaultDuration():
      final forRole = chosen.forRole ?? role ?? _singleRole(row);
      if (forRole == null) {
        return notDecided(const Because(NotJudgedReason.generalRuleMissing));
      }
      // The default of a check is not that of a pre-breathe on its row: a
      // pre-breathe has none (rule 1 of R11).
      if (!_rolesWithDefault.contains(forRole)) return const NothingToReach();
      return fromDefault(forRole);
  }
}
