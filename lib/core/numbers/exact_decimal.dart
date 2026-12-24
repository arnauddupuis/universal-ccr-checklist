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

/// Exact decimal numbers.
///
/// Plan, "Technical choices", row "Numbers": typed values are exact decimals,
/// stored as scaled integers. A binary floating point number judges a value
/// exactly on a limit as outside it (docs/step-5/research/storage.md,
/// section 8), so no comparison in the application goes through `double`.
///
/// This file is pure Dart: it imports nothing from Flutter, so that a
/// command-line tool can use it too.
library;

/// An immutable exact decimal number: an integer [unscaled] and a [scale],
/// whose value is `unscaled / 10^scale`.
///
/// It is never built from a `double`. Equality, [hashCode] and ordering are by
/// value: 1.50 equals 1.5. The [scale] is kept as it was given, so that a
/// value can be shown as it was typed. Every field is final.
class ExactDecimal implements Comparable<ExactDecimal> {
  const ExactDecimal._(this.unscaled, this.scale);

  /// The value [unscaled] / 10^[scale]. [scale] must not be negative.
  factory ExactDecimal.fromBigInt(BigInt unscaled, int scale) {
    if (scale < 0) {
      throw ArgumentError.value(scale, 'scale', 'must not be negative');
    }
    return ExactDecimal._(unscaled, scale);
  }

  /// The value [unscaled] / 10^[scale], for example a scaled integer read
  /// from the database. [scale] must not be negative.
  factory ExactDecimal.fromScaledInt(int unscaled, int scale) =>
      ExactDecimal.fromBigInt(BigInt.from(unscaled), scale);

  /// The integer [value], with a scale of zero.
  factory ExactDecimal.fromInt(int value) =>
      ExactDecimal.fromScaledInt(value, 0);

  /// Reads a canonical decimal string, as written in a data file: an optional
  /// `-`, ASCII digits, and optionally a point followed by ASCII digits, for
  /// example `8.5` or `-0.05`.
  ///
  /// Throws a [FormatException] for anything else. What a diver types is read
  /// by `parseTypedDecimal` instead, which also accepts a comma.
  factory ExactDecimal.parse(String text) {
    var digits = text;
    var negative = false;
    if (digits.startsWith('-')) {
      negative = true;
      digits = digits.substring(1);
    }
    final point = digits.indexOf('.');
    final integerPart = point < 0 ? digits : digits.substring(0, point);
    final fractionPart = point < 0 ? '' : digits.substring(point + 1);
    if (!isAsciiDigits(integerPart) ||
        (point >= 0 && !isAsciiDigits(fractionPart))) {
      throw FormatException('not a canonical decimal', text);
    }
    return ExactDecimal.fromDigits(
      integerPart: integerPart,
      fractionPart: fractionPart,
      negative: negative,
    );
  }

  /// Builds a value from strings of ASCII digits that were already checked:
  /// [integerPart] must not be empty, [fractionPart] may be.
  factory ExactDecimal.fromDigits({
    required String integerPart,
    required String fractionPart,
    required bool negative,
  }) {
    if (!isAsciiDigits(integerPart) ||
        (fractionPart.isNotEmpty && !isAsciiDigits(fractionPart))) {
      throw ArgumentError('only ASCII digits are allowed');
    }
    final magnitude = BigInt.parse('$integerPart$fractionPart');
    return ExactDecimal._(
      negative ? -magnitude : magnitude,
      fractionPart.length,
    );
  }

  /// Zero, with a scale of zero.
  static final ExactDecimal zero = ExactDecimal._(BigInt.zero, 0);

  /// The integer whose value, divided by 10^[scale], is this number.
  final BigInt unscaled;

  /// The number of decimals this value carries. Never negative.
  final int scale;

  /// Whether this value is below zero.
  bool get isNegative => unscaled.isNegative;

  /// Whether this value is zero, whatever its scale.
  bool get isZero => unscaled == BigInt.zero;

  /// This value with its sign changed.
  ExactDecimal operator -() => ExactDecimal._(-unscaled, scale);

  /// The exact sum.
  ExactDecimal operator +(ExactDecimal other) {
    final s = _maxScale(other);
    return ExactDecimal._(_unscaledAt(s) + other._unscaledAt(s), s);
  }

  /// The exact difference.
  ExactDecimal operator -(ExactDecimal other) {
    final s = _maxScale(other);
    return ExactDecimal._(_unscaledAt(s) - other._unscaledAt(s), s);
  }

  /// The exact product. Its scale is the sum of the two scales.
  ExactDecimal operator *(ExactDecimal other) =>
      ExactDecimal._(unscaled * other.unscaled, scale + other.scale);

  /// The absolute value.
  ExactDecimal abs() => isNegative ? -this : this;

  /// The quotient of this value by [divisor], cut (truncated toward zero) at
  /// [decimals] decimals, never rounded: 74.996 cut at 2 decimals is 74.99,
  /// and -1.239 is -1.23.
  ///
  /// The cut is applied once, to the exact quotient. Chaining two cut
  /// divisions loses exactness: multiply first, then divide once.
  ///
  /// Throws an [ArgumentError] when [divisor] is zero or [decimals] is
  /// negative.
  ExactDecimal divideCut(ExactDecimal divisor, int decimals) {
    if (decimals < 0) {
      throw ArgumentError.value(decimals, 'decimals', 'must not be negative');
    }
    if (divisor.isZero) {
      throw ArgumentError.value('$divisor', 'divisor', 'must not be zero');
    }
    // (a / 10^sa) / (b / 10^sb) * 10^d = a * 10^(sb + d) / (b * 10^sa).
    // BigInt's ~/ truncates toward zero.
    final numerator = unscaled * _pow10(divisor.scale + decimals);
    final denominator = divisor.unscaled * _pow10(scale);
    return ExactDecimal._(numerator ~/ denominator, decimals);
  }

  /// This value cut (truncated toward zero) at [decimals] decimals, never
  /// rounded. A value that already has [decimals] decimals or fewer keeps its
  /// value and gets the scale [decimals].
  ExactDecimal cut(int decimals) =>
      divideCut(ExactDecimal.fromInt(1), decimals);

  /// Whether this value can be written with [decimals] decimals without loss.
  bool fitsScale(int decimals) {
    if (decimals < 0) {
      throw ArgumentError.value(decimals, 'decimals', 'must not be negative');
    }
    if (decimals >= scale) return true;
    return unscaled.remainder(_pow10(scale - decimals)) == BigInt.zero;
  }

  /// Whether [toScaledInt] can store this value at [scale] decimals: the
  /// value fits [scale] exactly and, multiplied by 10^[scale], fits a 64-bit
  /// integer. It throws nothing for a value, so a caller asks it before
  /// saving instead of catching an error.
  ///
  /// Throws an [ArgumentError] only when [scale] is negative.
  bool fitsScaledInt(int scale) =>
      fitsScale(scale) && _unscaledAt(scale).isValidInt;

  /// The integer that the database stores for this value at [scale]
  /// decimals: the value multiplied by 10^[scale].
  ///
  /// Throws an [ArgumentError] when the value does not fit [scale] exactly
  /// (1.25 at one decimal) or when the result does not fit a 64-bit integer.
  /// Ask [fitsScaledInt] first to avoid it.
  int toScaledInt(int scale) {
    if (!fitsScale(scale)) {
      throw ArgumentError.value(
        '$this',
        'this',
        'does not fit $scale decimals exactly',
      );
    }
    final result = _unscaledAt(scale);
    if (!result.isValidInt) {
      throw ArgumentError.value(
        '$this',
        'this',
        'does not fit a 64-bit integer',
      );
    }
    return result.toInt();
  }

  /// A `double` close to this value, for drawing charts only.
  ///
  /// Never compare it with anything: a `double` judges a value exactly on a
  /// limit as outside it (storage.md, section 8).
  double toDoubleForChartsOnly() =>
      unscaled.toDouble() / _pow10(scale).toDouble();

  /// Compares [numerator] / [denominator] with [bound] exactly, by
  /// cross-multiplication, with no division: a negative result when the
  /// ratio is below [bound], zero when equal, positive when above.
  ///
  /// Throws an [ArgumentError] when [denominator] is zero.
  static int compareRatio(
    ExactDecimal numerator,
    ExactDecimal denominator,
    ExactDecimal bound,
  ) {
    if (denominator.isZero) {
      throw ArgumentError.value(
        '$denominator',
        'denominator',
        'must not be zero',
      );
    }
    // n / d - b has the sign of (n - b * d) times the sign of d.
    final difference = (numerator - bound * denominator).unscaled.sign;
    return denominator.isNegative ? -difference : difference;
  }

  /// Orders by value: -1 when this value is below [other], 0 when equal, 1
  /// when above.
  @override
  int compareTo(ExactDecimal other) {
    final s = _maxScale(other);
    return _unscaledAt(s).compareTo(other._unscaledAt(s)).sign;
  }

  /// Whether this value is below [other].
  bool operator <(ExactDecimal other) => compareTo(other) < 0;

  /// Whether this value is below or equal to [other].
  bool operator <=(ExactDecimal other) => compareTo(other) <= 0;

  /// Whether this value is above [other].
  bool operator >(ExactDecimal other) => compareTo(other) > 0;

  /// Whether this value is above or equal to [other].
  bool operator >=(ExactDecimal other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is ExactDecimal && compareTo(other) == 0;

  @override
  int get hashCode {
    final n = _normalized();
    return Object.hash(n.unscaled, n.scale);
  }

  /// The canonical form, with a point and all the decimals of [scale]: for
  /// example `1.50`, `-0.05`, `12`.
  @override
  String toString() {
    final digits = unscaled.abs().toString().padLeft(scale + 1, '0');
    final sign = isNegative ? '-' : '';
    if (scale == 0) return '$sign$digits';
    final split = digits.length - scale;
    return '$sign${digits.substring(0, split)}.${digits.substring(split)}';
  }

  /// Whether [text] is not empty and made only of the ASCII digits 0 to 9.
  static bool isAsciiDigits(String text) {
    if (text.isEmpty) return false;
    for (final unit in text.codeUnits) {
      if (unit < 0x30 || unit > 0x39) return false;
    }
    return true;
  }

  int _maxScale(ExactDecimal other) =>
      scale > other.scale ? scale : other.scale;

  /// [unscaled] at the scale [target]. Below [scale], the caller has checked
  /// with [fitsScale] that the division is exact.
  BigInt _unscaledAt(int target) => target >= scale
      ? unscaled * _pow10(target - scale)
      : unscaled ~/ _pow10(scale - target);

  /// The same value with no trailing zero in its decimals.
  ExactDecimal _normalized() {
    var u = unscaled;
    var s = scale;
    final ten = BigInt.from(10);
    while (s > 0 && u.remainder(ten) == BigInt.zero) {
      u = u ~/ ten;
      s--;
    }
    return ExactDecimal._(u, s);
  }

  static BigInt _pow10(int exponent) => BigInt.from(10).pow(exponent);
}
