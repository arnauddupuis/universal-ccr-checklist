/// The strict parser of the numbers a diver types.
///
/// The locale-aware parser of `intl` reads "10.2" typed on a German or
/// Spanish phone as 102, with no error (docs/step-5/research/uiux.md, F8.34;
/// docs/step-5/research/build-test.md, section 2.4). This parser accepts a
/// comma or a point as the decimal mark, whatever the language of the phone,
/// and refuses everything else instead of guessing.
library;

import 'exact_decimal.dart';

/// Why a typed text was refused. The caller turns it into a translated
/// message.
enum TypedDecimalRefusal {
  /// Nothing was typed.
  empty,

  /// A character other than an ASCII digit, one decimal mark and, where
  /// allowed, a leading `-`: a letter, a space, an exponent, a `+`, a
  /// thousands separator other than a comma or a point, a digit of another
  /// script.
  invalidCharacter,

  /// More than one decimal mark, as in "1.000,5", "1,000.5" or "1.2.3".
  moreThanOneMark,

  /// A decimal mark with no digit before it or no digit after it, as in
  /// ".5", "5," or ".". A sign with no digit, "-", is refused this way too.
  digitMissing,

  /// More decimals than the caller allows.
  tooManyDecimals,

  /// A negative value where the caller refuses them.
  negativeNotAllowed,
}

/// The outcome of [parseTypedDecimal]: either a [value] or a [refusal],
/// never both.
class TypedDecimalResult {
  const TypedDecimalResult._(this.value, this.refusal);

  /// An accepted value.
  const TypedDecimalResult.accepted(ExactDecimal value) : this._(value, null);

  /// A refused text, with the reason.
  const TypedDecimalResult.refused(TypedDecimalRefusal refusal)
    : this._(null, refusal);

  /// The value read, or null when the text was refused.
  final ExactDecimal? value;

  /// Why the text was refused, or null when it was accepted.
  final TypedDecimalRefusal? refusal;

  /// Whether the text was accepted.
  bool get isAccepted => value != null;

  @override
  String toString() =>
      isAccepted ? 'accepted($value)' : 'refused(${refusal!.name})';
}

/// Reads [text] as a diver typed it.
///
/// Accepted: ASCII digits, with at most one decimal mark, which is a comma or
/// a point whatever the language, with at least one digit on each side of
/// it, and at most [maxDecimals] digits after it. A leading `-` is accepted
/// only when [allowNegative] is true. The value keeps the decimals as typed:
/// "1,50" gives 1.50, with a scale of 2.
///
/// Everything else is refused, with its [TypedDecimalRefusal]: nothing is
/// trimmed, nothing is guessed.
TypedDecimalResult parseTypedDecimal(
  String text, {
  required int maxDecimals,
  required bool allowNegative,
}) {
  if (maxDecimals < 0) {
    throw ArgumentError.value(
      maxDecimals,
      'maxDecimals',
      'must not be negative',
    );
  }
  if (text.isEmpty) {
    return const TypedDecimalResult.refused(TypedDecimalRefusal.empty);
  }
  const minus = 0x2D, point = 0x2E, comma = 0x2C;
  final units = text.codeUnits;
  final negative = units.first == minus;
  final start = negative ? 1 : 0;
  var markAt = -1;
  var marks = 0;
  for (var i = start; i < units.length; i++) {
    final unit = units[i];
    if (unit == point || unit == comma) {
      marks++;
      markAt = i;
    } else if (unit < 0x30 || unit > 0x39) {
      return const TypedDecimalResult.refused(
        TypedDecimalRefusal.invalidCharacter,
      );
    }
  }
  if (marks > 1) {
    return const TypedDecimalResult.refused(
      TypedDecimalRefusal.moreThanOneMark,
    );
  }
  final body = text.substring(start);
  final integerPart = markAt < 0 ? body : text.substring(start, markAt);
  final fractionPart = markAt < 0 ? '' : text.substring(markAt + 1);
  if (integerPart.isEmpty || (markAt >= 0 && fractionPart.isEmpty)) {
    return const TypedDecimalResult.refused(TypedDecimalRefusal.digitMissing);
  }
  if (fractionPart.length > maxDecimals) {
    return const TypedDecimalResult.refused(
      TypedDecimalRefusal.tooManyDecimals,
    );
  }
  if (negative && !allowNegative) {
    return const TypedDecimalResult.refused(
      TypedDecimalRefusal.negativeNotAllowed,
    );
  }
  return TypedDecimalResult.accepted(
    ExactDecimal.fromDigits(
      integerPart: integerPart,
      fractionPart: fractionPart,
      negative: negative,
    ),
  );
}
