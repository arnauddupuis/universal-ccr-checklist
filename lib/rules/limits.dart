/// A number against one limit of a file: a bound or a tolerance
/// (docs/step-7/rules.md, R1, R2, R5, R6).
///
/// Every side, level, number, unit and edge is read from the limit; the
/// code decides none of them. A limit with an undecided part is never
/// applied (decision C): it gives the question it waits for.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'judgement.dart';

/// Whether [value] raises a bound on [side] of [number]: below it (low) or
/// above it (high), or equal to it when [numberRaises]. Exact, whatever the
/// scales.
bool boundRaises(
  ExactDecimal value,
  LimitSide side,
  ExactDecimal number,
  bool numberRaises,
) => switch (side) {
  LimitSide.low => value < number || (numberRaises && value == number),
  LimitSide.high => value > number || (numberRaises && value == number),
};

/// Whether [value] is too far from [centre]: more than [distance] away, or
/// exactly that far when [distanceRaises]. Exact, whatever the scales.
bool toleranceRaises(
  ExactDecimal value,
  ExactDecimal centre,
  ExactDecimal distance,
  bool distanceRaises,
) {
  final away = (value - centre).abs();
  return away > distance || (distanceRaises && away == distance);
}

/// Whether a limit or a value with [hardware] applies to a unit with
/// [options]: true, false, or null when the hardware is undecided.
bool? hardwareApplies(Decided<Hardware>? hardware, Set<String> options) =>
    switch (hardware) {
      null || Known<Hardware>(value: AlwaysHardware()) => true,
      Known<Hardware>(value: OptionHardware(:final option, :final present)) =>
        options.contains(option) == present,
      _ => null,
    };

/// The question of [hardware] when it is undecided.
String? hardwareQuestion(Decided<Hardware>? hardware) =>
    hardware is Undecided<Hardware> ? hardware.question : null;

/// The one word of source recorded for [sources] (rules.md, 2.4.5): the
/// first kind, in this order, that the list holds; null for no source.
SourceKind? recordedSource(List<SourceRef> sources) {
  for (final kind in sourceOrder) {
    if (sources.any((s) => s.kind == kind)) return kind;
  }
  return null;
}

/// The order in which a kind of source is recorded (rules.md, 2.4.5).
const List<SourceKind> sourceOrder = [
  SourceKind.user,
  SourceKind.printed,
  SourceKind.manual,
  SourceKind.requirements,
  SourceKind.arnaud,
  SourceKind.proposed,
];

/// Whether a source of [sources] is the user.
bool editedByUser(List<SourceRef> sources) =>
    sources.any((s) => s.kind == SourceKind.user);

/// What one limit says of one number.
sealed class LimitCheck extends FormatValue {
  const LimitCheck();
}

/// The limit does not apply: its hardware excludes the unit, or it is a
/// decision that the application applies no limit.
final class LimitNotApplicable extends LimitCheck {
  /// Does not apply.
  const LimitNotApplicable();

  @override
  List<Object?> get props => const [];
}

/// The limit applies and is not raised.
final class LimitNotRaised extends LimitCheck {
  /// Not raised.
  const LimitNotRaised();

  @override
  List<Object?> get props => const [];
}

/// The limit raises [level]; [spec] is what the record keeps of it.
final class LimitRaised extends LimitCheck {
  /// Raised.
  const LimitRaised(this.level, this.spec);

  /// The level raised.
  final WarningLevel level;

  /// The limit, as recorded.
  final AppliedLimitSpec spec;

  @override
  List<Object?> get props => [level, spec];
}

/// The limit cannot be judged, [why].
final class LimitUnjudged extends LimitCheck {
  /// Not judged.
  const LimitUnjudged(this.why, {this.wouldRaise = false});

  /// The question it waits for, or the reason.
  final Why why;

  /// The question it waits for, or null.
  String? get question => why.question;

  /// The reason, or null.
  NotJudgedReason? get reason => why.reason;

  /// Whether every answer of its undecided parts would raise a level.
  final bool wouldRaise;

  @override
  List<Object?> get props => [why, wouldRaise];
}

/// The first question among [parts], or null when all are decided.
String? firstQuestion(Iterable<Decided<Object?>?> parts) {
  for (final part in parts) {
    if (part is Undecided<Object?>) return part.question;
  }
  return null;
}

/// The values a decided part may take: its own, or every [all] when it is
/// undecided.
List<T> candidates<T>(Decided<T> part, List<T> all) =>
    part is Known<T> ? [part.value] : all;

const List<bool> _bothBooleans = [false, true];

/// What [limit], named [key], says of [value], a number in [valueUnit], on
/// a unit with [options].
LimitCheck judgeLimit(
  Limit limit,
  ExactDecimal value, {
  required String key,
  required Decided<FormatUnit?> valueUnit,
  required Set<String> options,
}) {
  final applies = hardwareApplies(limit.hardware, options);
  if (applies == false) return const LimitNotApplicable();
  switch (limit) {
    case NoLimit() || PartLimit():
      return const LimitNotApplicable();
    case UndecidedLimit(:final question):
      return LimitUnjudged(WaitsFor(question));
    case BoundLimit():
      return _judgeBound(limit, value, key, valueUnit, applies);
    case ToleranceLimit():
      return _judgeTolerance(limit, value, key, valueUnit, applies);
  }
}

LimitCheck _judgeBound(
  BoundLimit limit,
  ExactDecimal value,
  String key,
  Decided<FormatUnit?> valueUnit,
  bool? applies,
) {
  // The parts whose answers decision D36 does not go through: the level,
  // the side, the number and the unit. While one is undecided the limit is
  // not judged, whatever the value.
  final fixed = firstQuestion([
    limit.level,
    limit.side,
    limit.number,
    limit.unit,
  ]);
  final number = limit.number.valueOrNull;
  final unit = limit.unit.valueOrNull;
  if (fixed != null) {
    final wouldRaise =
        applies == true &&
        number != null &&
        unit != null &&
        valueUnit.isKnown &&
        valueUnit.valueOrNull == unit &&
        candidates(limit.side, LimitSide.values).every(
          (side) => candidates(
            limit.numberRaises,
            _bothBooleans,
          ).every((raises) => boundRaises(value, side, number, raises)),
        );
    return LimitUnjudged(WaitsFor(fixed), wouldRaise: wouldRaise);
  }
  final unitCheck = _unitCheck(unit, valueUnit);
  if (unitCheck != null) return unitCheck;
  final side = limit.side.valueOrNull!;
  return everyAnswer(
    raisedBy: {
      for (final raises in candidates(limit.numberRaises, _bothBooleans))
        boundRaises(value, side, number!, raises),
    },
    applies: applies,
    edge: limit.numberRaises,
    hardware: limit.hardware,
    raised: () => LimitRaised(
      limit.level.valueOrNull!,
      AppliedLimitSpec(
        key: key,
        form: LimitForm.bound,
        side: side,
        number: number,
        numberRaises: limit.numberRaises.valueOrNull,
        unit: unit,
        source: recordedSource(limit.sources),
        editedByUser: editedByUser(limit.sources),
      ),
    ),
  );
}

/// What a limit decided in part says of a value (decision D36 (1) of the
/// main session; rules.md, R5): judged where every answer of its undecided
/// [edge] (whether the number itself, or the distance itself, raises it)
/// and of its undecided [hardware] gives the same result, and only there.
///
/// [raisedBy] holds whether the value raises the limit under each answer of
/// the edge; [applies] is whether the limit applies to the unit, null when
/// its hardware is undecided. Raised under every answer: [raised], whose
/// record holds no edge when the edge is undecided. Raised under none:
/// not raised. Otherwise not judged, with the question of the part whose
/// answers differ.
LimitCheck everyAnswer({
  required Set<bool> raisedBy,
  required bool? applies,
  required Decided<bool> edge,
  required Decided<Hardware>? hardware,
  required LimitRaised Function() raised,
}) {
  final outcomes = {
    for (final a in applies == null ? _bothBooleans : [applies])
      for (final r in raisedBy) a && r,
  };
  if (outcomes.every((o) => o == outcomes.first)) {
    return outcomes.first ? raised() : const LimitNotRaised();
  }
  final question = raisedBy.contains(true) && raisedBy.contains(false)
      ? firstQuestion([edge])
      : hardwareQuestion(hardware);
  return LimitUnjudged(WaitsFor(question!));
}

LimitCheck _judgeTolerance(
  ToleranceLimit limit,
  ExactDecimal value,
  String key,
  Decided<FormatUnit?> valueUnit,
  bool? applies,
) {
  final fixed = firstQuestion([
    limit.level,
    limit.centre,
    limit.distance,
    limit.unit,
  ]);
  final centre = limit.centre.valueOrNull;
  final distance = limit.distance.valueOrNull;
  final unit = limit.unit.valueOrNull;
  if (fixed != null) {
    final wouldRaise =
        applies == true &&
        centre != null &&
        distance != null &&
        unit != null &&
        valueUnit.isKnown &&
        valueUnit.valueOrNull == unit &&
        candidates(
          limit.distanceRaises,
          _bothBooleans,
        ).every((raises) => toleranceRaises(value, centre, distance, raises));
    return LimitUnjudged(WaitsFor(fixed), wouldRaise: wouldRaise);
  }
  final unitCheck = _unitCheck(unit, valueUnit);
  if (unitCheck != null) return unitCheck;
  return everyAnswer(
    raisedBy: {
      for (final raises in candidates(limit.distanceRaises, _bothBooleans))
        toleranceRaises(value, centre!, distance!, raises),
    },
    applies: applies,
    edge: limit.distanceRaises,
    hardware: limit.hardware,
    raised: () => LimitRaised(
      limit.level.valueOrNull!,
      AppliedLimitSpec(
        key: key,
        form: LimitForm.tolerance,
        number: centre,
        distance: distance,
        distanceRaises: limit.distanceRaises.valueOrNull,
        unit: unit,
        source: recordedSource(limit.sources),
        editedByUser: editedByUser(limit.sources),
      ),
    ),
  );
}

/// Null when [unit] is the unit of the value; otherwise why the limit is
/// not judged. No unit is ever converted.
LimitUnjudged? _unitCheck(FormatUnit? unit, Decided<FormatUnit?> valueUnit) {
  if (valueUnit is Undecided<FormatUnit?>) {
    return LimitUnjudged(WaitsFor(valueUnit.question));
  }
  if (valueUnit.valueOrNull != unit) {
    return const LimitUnjudged(Because(NotJudgedReason.unitsDiffer));
  }
  return null;
}
