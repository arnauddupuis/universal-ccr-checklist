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

/// The display of exact decimal numbers.
///
/// Plan, default P4: numbers are shown with the mark of the phone's region.
/// The caller gives that mark; this file holds no table of regions.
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
/// caller. A value with fewer decimals is padded with zeros. A value with
/// more decimals is cut or refused, as [display] says; it is never rounded.
///
/// [decimalMark] is a comma or a point, nothing else, so that everything
/// this function writes is read back by `parseTypedDecimal`.
///
/// No thousands separator is written. That is a decision of the main
/// session for entry fields and for the echo of a typed value:
/// docs/step-5/research/uiux.md, R8.17, wants the field to show back the
/// stored number, and what is shown there must be readable back by the
/// parser, which refuses a grouping separator. How numbers are shown
/// elsewhere, with or without grouping, is not decided.
///
/// A value cut to zero is shown without a sign: -0.004 cut at 2 decimals is
/// "0.00", not "-0.00".
///
/// Throws an [ArgumentError] for a [decimalMark] other than `,` or `.`, a
/// negative [decimals], or, with [DecimalDisplay.exact], a value that does
/// not fit [decimals].
String formatDecimal(
  ExactDecimal value, {
  required String decimalMark,
  required int decimals,
  required DecimalDisplay display,
}) {
  if (decimalMark != ',' && decimalMark != '.') {
    throw ArgumentError.value(
      decimalMark,
      'decimalMark',
      'must be a comma or a point',
    );
  }
  if (decimals < 0) {
    throw ArgumentError.value(decimals, 'decimals', 'must not be negative');
  }
  if (display == DecimalDisplay.exact && !value.fitsScale(decimals)) {
    throw ArgumentError.value(
      '$value',
      'value',
      'does not fit $decimals decimals exactly',
    );
  }
  // The canonical form of a value at scale `decimals` has a point exactly
  // where the mark goes, and no sign when it is zero.
  final canonical = value.cut(decimals).toString();
  return canonical.replaceFirst('.', decimalMark);
}
