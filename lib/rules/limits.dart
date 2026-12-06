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

/// The limit cannot be judged: [question] or [reason], exactly one.
final class LimitUnjudged extends LimitCheck {
  /// Not judged.
  const LimitUnjudged({this.question, this.reason, this.wouldRaise = false});

  /// The question it waits for.
  final String? question;

  /// Otherwise, why.
  final NotJudgedReason? reason;

  /// Whether every answer of its undecided parts would raise a level.
  final bool wouldRaise;

  @override
  List<Object?> get props => [question, reason, wouldRaise];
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
      return LimitUnjudged(question: question);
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
  final question = firstQuestion([
    limit.level,
    limit.side,
    limit.numberRaises,
    limit.number,
    limit.unit,
    limit.hardware,
  ]);
  final number = limit.number.valueOrNull;
  final unit = limit.unit.valueOrNull;
  if (question != null) {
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
    return LimitUnjudged(question: question, wouldRaise: wouldRaise);
  }
  final unitCheck = _unitCheck(unit, valueUnit);
  if (unitCheck != null) return unitCheck;
  final side = limit.side.valueOrNull!;
  final raises = limit.numberRaises.valueOrNull!;
  if (!boundRaises(value, side, number!, raises)) return const LimitNotRaised();
  return LimitRaised(
    limit.level.valueOrNull!,
    AppliedLimitSpec(
      key: key,
      form: LimitForm.bound,
      side: side,
      number: number,
      numberRaises: raises,
      unit: unit,
      source: recordedSource(limit.sources),
      editedByUser: editedByUser(limit.sources),
    ),
  );
}

LimitCheck _judgeTolerance(
  ToleranceLimit limit,
  ExactDecimal value,
  String key,
  Decided<FormatUnit?> valueUnit,
  bool? applies,
) {
  final question = firstQuestion([
    limit.level,
    limit.centre,
    limit.distance,
    limit.distanceRaises,
    limit.unit,
    limit.hardware,
  ]);
  final centre = limit.centre.valueOrNull;
  final distance = limit.distance.valueOrNull;
  final unit = limit.unit.valueOrNull;
  if (question != null) {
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
    return LimitUnjudged(question: question, wouldRaise: wouldRaise);
  }
  final unitCheck = _unitCheck(unit, valueUnit);
  if (unitCheck != null) return unitCheck;
  final raises = limit.distanceRaises.valueOrNull!;
  if (!toleranceRaises(value, centre!, distance!, raises)) {
    return const LimitNotRaised();
  }
  return LimitRaised(
    limit.level.valueOrNull!,
    AppliedLimitSpec(
      key: key,
      form: LimitForm.tolerance,
      number: centre,
      distance: distance,
      distanceRaises: raises,
      unit: unit,
      source: recordedSource(limit.sources),
      editedByUser: editedByUser(limit.sources),
    ),
  );
}

/// Null when [unit] is the unit of the value; otherwise why the limit is
/// not judged. No unit is ever converted.
LimitUnjudged? _unitCheck(FormatUnit? unit, Decided<FormatUnit?> valueUnit) {
  if (valueUnit is Undecided<FormatUnit?>) {
    return LimitUnjudged(question: valueUnit.question);
  }
  if (valueUnit.valueOrNull != unit) {
    return const LimitUnjudged(reason: NotJudgedReason.unitsDiffer);
  }
  return null;
}
