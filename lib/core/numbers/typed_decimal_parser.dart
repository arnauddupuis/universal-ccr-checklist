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
  /// allowed, a leading `-`: a letter, a space (also at either end), a unit,
  /// an exponent, a `+`, a
  /// thousands separator other than a comma or a point, a digit of another
  /// script.
  invalidCharacter,

  /// More than one decimal mark, as in "1.000,5", "1,000.5" or "1.2.3".
  moreThanOneMark,

  /// A decimal mark with no digit before it or no digit after it, as in
  /// ".5", "5," or ".". A sign with no digit, "-", is refused this way too.
  ///
  /// A diver passes through "5," on the way to "5,2", and "-" on the way to
  /// "-1". The number field of a run treats this reason as "incomplete", not
  /// as an error: it shows no error and saves the text as typed, with no
  /// number, which is judged as missing (decision D61 (b): "A number being
  /// typed that is not yet a number is stored as its text with no number,
  /// and judged as missing"). What another field does with it is that
  /// field's.
  digitMissing,

  /// More digits before the decimal mark than the caller allows
  /// (`maxIntegerDigits` of [parseTypedDecimal]). Leading zeros count, as
  /// typed: "007" has three. When the caller has checked, with
  /// `ExactDecimal.fitsScaledInt`, that its largest accepted value fits the
  /// scale it stores, a key held down cannot reach an error on the save
  /// path.
  tooLarge,

  /// More decimals than the caller allows. A caller that cuts the extra
  /// decimals does so with [cutExtraDecimals] before it parses.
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
/// it, at most [maxIntegerDigits] digits before it (leading zeros count) and
/// at most [maxDecimals] digits after it. A leading `-` is accepted only when
/// [allowNegative] is true. The value keeps the decimals as typed: "1,50"
/// gives 1.50, with a scale of 2.
///
/// Everything else is refused, with its [TypedDecimalRefusal]. When a text
/// breaks several rules, the first reason in this order is given:
/// [TypedDecimalRefusal.empty], [TypedDecimalRefusal.invalidCharacter],
/// [TypedDecimalRefusal.moreThanOneMark], [TypedDecimalRefusal.digitMissing],
/// [TypedDecimalRefusal.tooLarge], [TypedDecimalRefusal.tooManyDecimals],
/// [TypedDecimalRefusal.negativeNotAllowed].
///
/// The parser is strict on purpose: nothing is trimmed and nothing is
/// guessed. A space at either end, or a unit typed after the number ("52
/// mV"), is an invalid character here. The caller decides what to trim
/// before calling it.
///
/// Arnaud answered question U3 of `docs/step-7/questions-for-arnaud.md`
/// (a number typed with a space or a unit around it): "Refuse and show a
/// message." The research rule R3.15 of `docs/step-5/research/uiux.md`,
/// which would drop them without any message, is therefore not followed.
/// The exception of his answer, extra decimals cut from a correctly
/// formatted number, is [cutExtraDecimals], which a caller applies before
/// this parser where it wants it.
///
/// [maxIntegerDigits] and [maxDecimals] are the caller's, never constants of
/// this file. With them, the caller can check once, with
/// `ExactDecimal.fitsScaledInt`, that the largest accepted value fits the
/// scaled integer it stores.
///
/// Throws an [ArgumentError] when [maxIntegerDigits] is below 1 or
/// [maxDecimals] is negative.
TypedDecimalResult parseTypedDecimal(
  String text, {
  required int maxIntegerDigits,
  required int maxDecimals,
  required bool allowNegative,
}) {
  if (maxIntegerDigits < 1) {
    throw ArgumentError.value(
      maxIntegerDigits,
      'maxIntegerDigits',
      'must be at least 1',
    );
  }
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
  if (integerPart.length > maxIntegerDigits) {
    return const TypedDecimalResult.refused(TypedDecimalRefusal.tooLarge);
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

/// [text] cut to [maxDecimals] decimals, when it is a number that
/// [parseTypedDecimal] refuses ONLY because it has more decimals than
/// [maxDecimals]; null for any other text, which the caller leaves as it is.
///
/// The cut keeps the characters as typed, the decimal mark included: the
/// extra digits are dropped, never rounded ("10.2399" gives "10.23",
/// "9,999" gives "9,99"). With no decimal allowed, the mark goes too ("12.5"
/// gives "12"). A text that the cut would not make acceptable (a space, a
/// unit, a `+`, a `-` where [allowNegative] is false, a second mark, too many
/// digits before the mark) gives null.
///
/// Where it is applied is the caller's: Arnaud's answer U3 of
/// `docs/step-7/questions-for-arnaud.md` names "the correclty formatted
/// number with 2 decimal", and his "yes" to FU9 the field that takes 2
/// decimals; this function itself knows no number of decimals.
///
/// Throws an [ArgumentError] in the cases of [parseTypedDecimal].
String? cutExtraDecimals(
  String text, {
  required int maxIntegerDigits,
  required int maxDecimals,
  required bool allowNegative,
}) {
  TypedDecimalResult parse(String t) => parseTypedDecimal(
    t,
    maxIntegerDigits: maxIntegerDigits,
    maxDecimals: maxDecimals,
    allowNegative: allowNegative,
  );
  if (parse(text).refusal != TypedDecimalRefusal.tooManyDecimals) return null;
  // Refused for its decimals only: it holds exactly one mark.
  var mark = text.indexOf('.');
  if (mark < 0) mark = text.indexOf(',');
  final cut = text.substring(
    0,
    maxDecimals == 0 ? mark : mark + 1 + maxDecimals,
  );
  return parse(cut).isAccepted ? cut : null;
}
