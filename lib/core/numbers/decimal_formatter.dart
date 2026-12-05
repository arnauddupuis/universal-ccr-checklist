/// The display of exact decimal numbers.
///
/// Plan, default P4: numbers are shown with the mark of the phone's region.
/// The caller gives that mark; this file holds no table of languages.
library;

import 'exact_decimal.dart';

/// What [formatDecimal] does with a value that has more decimals than asked.
enum DecimalDisplay {
  /// The extra decimals are cut (truncated toward zero), never rounded:
  /// 74.996 at 2 decimals is shown as 74.99.
  cut,

  /// The value must be shown exactly: more decimals than asked is an error.
  exact,
}

/// Writes [value] with [decimals] decimals and the [decimalMark] given by the
/// caller, with no thousands separator. A value with fewer decimals is padded
/// with zeros. A value with more decimals is cut or refused, as [display]
/// says; it is never rounded.
///
/// [decimalMark] must be one character that is not a digit and not `-`. A
/// value cut to zero is shown without a sign: -0.004 cut at 2 decimals is
/// "0.00", not "-0.00".
///
/// Throws an [ArgumentError] for a wrong [decimalMark], a negative
/// [decimals], or, with [DecimalDisplay.exact], a value that does not fit
/// [decimals].
String formatDecimal(
  ExactDecimal value, {
  required String decimalMark,
  required int decimals,
  required DecimalDisplay display,
}) {
  if (decimalMark.length != 1 ||
      decimalMark == '-' ||
      ExactDecimal.isAsciiDigits(decimalMark)) {
    throw ArgumentError.value(
      decimalMark,
      'decimalMark',
      'must be one character, not a digit and not a sign',
    );
  }
  if (decimals < 0) {
    throw ArgumentError.value(decimals, 'decimals', 'must not be negative');
  }
  if (display == DecimalDisplay.exact && !value.fitsScale(decimals)) {
    throw ArgumentError.value(
      value,
      'value',
      'does not fit $decimals decimals exactly',
    );
  }
  // The canonical form of a value at scale `decimals` has a point exactly
  // where the mark goes, and no sign when it is zero.
  final canonical = value.cut(decimals).toString();
  return canonical.replaceFirst('.', decimalMark);
}
