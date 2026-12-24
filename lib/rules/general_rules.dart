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

/// The general rules of the cell types file that the code names
/// (docs/step-7/rules.md, 2.5), and how they are read.
///
/// A general rule has no key that says what it is: the format gives its
/// identifier as "the name the code uses" (checklist-format.md, "General
/// rules"). Only the identifiers are written here, never a value: every
/// value is read from the file, and a rule that is absent, undecided or of
/// another form is reported where it is needed, never replaced by a default.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'calendar.dart';
import 'judgement.dart';

/// How long before an age level its nearing warning starts
/// (REQUIREMENTS.md, "Checklists", the sentence on the cells nearing their
/// end of life).
const String nearingTimeRule = 'cell-types.GR4';

/// The level of that nearing warning (the same sentence).
const String nearingLevelRule = 'cell-types.GR5';

/// The day of the month from which a manufacture date without day counts
/// (REQUIREMENTS.md, "O2 cells": "When the date has no day, the limit counts
/// from the [day of the rule] of that month.").
const String manufactureDayRule = 'cell-types.GR6';

/// The level of the warning that a cell has no manufacture date
/// (REQUIREMENTS.md, "O2 cells", the sentence on a missing manufacture date).
const String missingManufactureLevelRule = 'cell-types.GR7';

/// The level of a failed optional step. REQUIREMENTS.md, "Fields": "A
/// failed step is a warning if the step is optional".
const String failedOptionalLevelRule = 'cell-types.GR8';

/// The level of a failed mandatory step. REQUIREMENTS.md, "Fields": "and a
/// critical warning if it is mandatory, which means every step that is not
/// optional."
const String failedMandatoryLevelRule = 'cell-types.GR9';

/// The level of a timed test stopped before its duration, the pre-breathe
/// included. REQUIREMENTS.md, "Fields": "A timed test stopped before its
/// duration is recorded and is a warning; this includes the pre-breathe."
const String stoppedTestLevelRule = 'cell-types.GR10';

/// The level of a positive check or a negative check whose time defined by
/// the checklist is not reached, in place of [stoppedTestLevelRule]
/// (decision D39 (2)). REQUIREMENTS.md, "Fields": "For the positive and
/// negative checks, if the time defined by the checklist is not reached, it
/// is a critical warning."
const String stoppedCheckLevelRule = 'cell-types.GR11';

/// The level of the warning that a cell has no installation date.
/// REQUIREMENTS.md, "O2 cells": "A cell without an installation date gets a
/// warning that says so."
const String missingInstallationLevelRule = 'cell-types.GR12';

/// The level of the warning when a solid state sensor reads zero in air.
/// REQUIREMENTS.md, "O2 cells": "When a solid state sensor reads 0 mV in
/// air, it is a critical warning".
const String solidStateZeroLevelRule = 'cell-types.GR13';

/// A general rule read for a use: its value, or why it cannot be used.
sealed class RuleRead<T> extends FormatValue {
  const RuleRead();
}

/// The rule [rule] gives [value].
final class RuleUsable<T> extends RuleRead<T> {
  /// Usable.
  const RuleUsable(this.value, this.rule);

  /// The value, in the form the use needs.
  final T value;

  /// The rule it came from.
  final GeneralRule rule;

  @override
  List<Object?> get props => [value, rule];
}

/// The rule cannot be used, [why].
final class RuleNotUsable<T> extends RuleRead<T> {
  /// Not usable.
  const RuleNotUsable(this.why);

  /// The question its value waits for, or the reason.
  final Why why;

  /// The question, or null.
  String? get question => why.question;

  /// The reason, or null.
  NotJudgedReason? get reason => why.reason;

  @override
  List<Object?> get props => [why];
}

/// The general rule [id] of [file], or null.
GeneralRule? generalRuleById(CellTypesFile file, String id) {
  for (final rule in file.generalRules) {
    if (rule.id == id) return rule;
  }
  return null;
}

RuleRead<T> _read<T>(
  CellTypesFile file,
  String id,
  T? Function(RuleValue value) form,
) {
  final rule = generalRuleById(file, id);
  if (rule == null) {
    return const RuleNotUsable(Because(NotJudgedReason.generalRuleMissing));
  }
  final value = rule.value;
  if (value is Undecided<RuleValue>) {
    return RuleNotUsable(WaitsFor(value.question));
  }
  final read = form(value.valueOrNull!);
  if (read == null) {
    return const RuleNotUsable(Because(NotJudgedReason.generalRuleForm));
  }
  return RuleUsable(read, rule);
}

/// The general rule [id] of [file], read as a whole number of months or of
/// years.
RuleRead<CalendarCount> readCountRule(CellTypesFile file, String id) =>
    _read(file, id, (v) {
      if (v is! NumberRuleValue) return null;
      final unit = v.unit;
      if (unit == null) return null;
      return CalendarCount.of(v.number, unit);
    });

/// The general rule [id] of [file], read as a whole number of one or more,
/// without unit.
RuleRead<BigInt> readWholeRule(CellTypesFile file, String id) =>
    _read(file, id, (v) {
      if (v is! NumberRuleValue || v.unit != null) return null;
      final whole = wholeNumber(v.number);
      if (whole == null || whole < BigInt.one) return null;
      return whole;
    });

/// [number] as a whole number, or null when it has decimals that are not
/// zero.
BigInt? wholeNumber(ExactDecimal number) {
  final cut = number.cut(ExactDecimal.zero.scale);
  return cut == number ? cut.unscaled : null;
}
