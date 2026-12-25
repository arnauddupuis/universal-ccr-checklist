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

/// The offer to redo the positive check, pure (decision D86 (b)).
///
/// REQUIREMENTS.md, "Checklists" (line 169): "When a checklist is reopened
/// after a long pause, the earlier ticks stay as they are, and it reopens
/// where it was left. We can offer to redo the positive check (the negative
/// one is going to be false, because the unit is still full of oxygen). The
/// offer appears after 6 hours by default (or else we might bug the cave
/// divers, who often have a long walk to their dive site), on every
/// checklist that has a positive check."
///
/// The plan, default P29: "The 6 hours of the offer to redo the positive
/// check count from the last change made in the checklist."
///
/// The delay is the general rule [redoOfferDelayRule] of the cell types
/// file (docs/content/cell-types.md, "General rule GR3"): it is READ from
/// the file, never written here. A rule that is absent, undecided or of a
/// form this file does not know gives no offer, and nothing is guessed in
/// its place (as `general_rules.dart` does for every general rule).
///
/// No clock: the caller gives the instant of now. No file: the caller gives
/// the decoded files. It changes nothing: the offer and its answer save no
/// tick, no state, no value and no time held (line 169: "the earlier ticks
/// stay as they are").
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'completion.dart' show rowApplies, rowsByIdOf, rowsOfList;
import 'general_rules.dart';
import 'judgement.dart';

/// The delay after which a checklist reopened after a long pause offers to
/// redo the positive check, counted from the last change made in the
/// checklist (docs/content/cell-types.md, "General rule GR3").
const String redoOfferDelayRule = 'cell-types.GR3';

/// The largest delay that a diver may set, in the settings of the
/// application, for the offer to redo the positive check
/// (docs/content/cell-types.md, "General rule GR14"; its origin is
/// Arnaud's answer to R18 (a), docs/step-7/questions-for-arnaud.md, line
/// 41: "Yes (up to 24h)"; decision D117 (c)).
const String redoOfferLargestDelayRule = 'cell-types.GR14';

/// The units in which the delay of [redoOfferDelayRule] can be read: the
/// units of a time of the closed list of the format (docs/content/FORMAT.md,
/// "Values and their limits") that a [Duration] holds.
enum RedoDelayUnit {
  /// Seconds (`s`).
  seconds,

  /// Minutes (`min`).
  minutes,

  /// Hours (`h`).
  hours,
}

/// The delay of the offer, as the file gives it: its [number] in its [unit],
/// to show, and its [length], exact, to compare.
final class RedoDelay extends FormatValue {
  const RedoDelay._(this.number, this.unit, this.length);

  /// The number of the file.
  final ExactDecimal number;

  /// Its unit.
  final RedoDelayUnit unit;

  /// The same delay, exactly.
  final Duration length;

  @override
  List<Object?> get props => [number, unit, length];
}

/// The general rule [redoOfferDelayRule] of [file], read as a delay: a
/// WHOLE number above zero with a unit of time ([RedoDelayUnit]), which
/// Dart's [Duration] takes in that unit (`Duration(hours: 6)` for "6 h"):
/// no number of the code converts a unit (tools/lint/no_numeric_literals.py
/// does not list `Duration.microsecondsPerHour`). Absent: not usable, the
/// general rule is missing; undecided: not usable, with its question;
/// another form (no unit, another unit, zero, a number with decimals that
/// are not zero, a number that a [Duration] cannot hold): not usable, of
/// another form. Never a default.
RuleRead<RedoDelay> readRedoOfferDelay(CellTypesFile file) {
  final rule = generalRuleById(file, redoOfferDelayRule);
  if (rule == null) {
    return const RuleNotUsable(Because(NotJudgedReason.generalRuleMissing));
  }
  final value = rule.value;
  if (value is Undecided<RuleValue>) {
    return RuleNotUsable(WaitsFor(value.question));
  }
  final delay = _delayOf(value.valueOrNull!);
  if (delay == null) {
    return const RuleNotUsable(Because(NotJudgedReason.generalRuleForm));
  }
  return RuleUsable(delay, rule);
}

RedoDelay? _delayOf(RuleValue value) {
  if (value is! NumberRuleValue) return null;
  final number = value.number;
  if (number.isZero || number.isNegative) return null;
  final whole = wholeNumber(number);
  if (whole == null || !whole.isValidInt) return null;
  final count = whole.toInt();
  final (RedoDelayUnit, Duration)? read = switch (value.unit) {
    FormatUnit.seconds => (RedoDelayUnit.seconds, Duration(seconds: count)),
    FormatUnit.minutes => (RedoDelayUnit.minutes, Duration(minutes: count)),
    FormatUnit.hours => (RedoDelayUnit.hours, Duration(hours: count)),
    _ => null,
  };
  if (read == null) return null;
  final (unit, length) = read;
  // A count so large that the microseconds of the [Duration] wrap around.
  if (length.isNegative || length.inMicroseconds < count) return null;
  return RedoDelay._(number, unit, length);
}

/// The general rule [redoOfferLargestDelayRule] of [file], read as a number
/// of WHOLE HOURS: the one reader of the largest delay a diver may set.
///
/// Usable ONLY in the form the setting counts in: a whole number of one or
/// more in the unit `h` (the setting offers whole hours: decision D117 (b)),
/// that a [Duration] of hours can hold. Absent: not usable, the general rule
/// is missing; undecided: not usable, with its question; another form (no
/// unit, another unit, even one of time, zero, a number with decimals that
/// are not zero, a number too large): not usable, of another form. No unit
/// is converted, and never a default: the caller then offers no numbered
/// delay and applies none.
///
/// The file to give is the cell types file AS IT APPLIES NOW (the shipped
/// general rules: `CurrentCellTypes.asTheyApplyNow`), never the frozen file
/// of a run: a run started before this rule was shipped holds none.
RuleRead<int> readRedoOfferLargestHours(CellTypesFile file) {
  final rule = generalRuleById(file, redoOfferLargestDelayRule);
  if (rule == null) {
    return const RuleNotUsable(Because(NotJudgedReason.generalRuleMissing));
  }
  final value = rule.value;
  if (value is Undecided<RuleValue>) {
    return RuleNotUsable(WaitsFor(value.question));
  }
  final hours = _wholeHoursOf(value.valueOrNull!);
  if (hours == null) {
    return const RuleNotUsable(Because(NotJudgedReason.generalRuleForm));
  }
  return RuleUsable(hours, rule);
}

int? _wholeHoursOf(RuleValue value) {
  if (value is! NumberRuleValue || value.unit != FormatUnit.hours) {
    return null;
  }
  final number = value.number;
  if (number.isZero || number.isNegative) return null;
  final whole = wholeNumber(number);
  if (whole == null || !whole.isValidInt) return null;
  final count = whole.toInt();
  final length = Duration(hours: count);
  // A count so large that the microseconds of the [Duration] wrap around.
  if (length.isNegative || length.inMicroseconds < count) return null;
  return count;
}

/// A row of the run's list that has the role of the positive check and
/// applies to the unit of the run, with the delay of the offer to redo it,
/// as the run's own frozen cell types file gives it.
final class PositiveCheckRow extends FormatValue {
  /// The row [stepKey], whose offer comes after [delay].
  const PositiveCheckRow({required this.stepKey, required this.delay});

  /// The identifier of the row in the frozen checklist (`RunRowView.key`).
  final String stepKey;

  /// The delay of the offer, or why it cannot be read.
  final RuleRead<RedoDelay> delay;

  @override
  List<Object?> get props => [stepKey, delay];
}

/// The rows of [list] that have the role of the positive check (a role the
/// sheet decided: a row whose role waits for a question is not known to be
/// one) and apply to a unit with [hardwareOptions], in the order of the
/// list, each with the delay of [cellTypes].
///
/// A row applies as [rowApplies] says, the one function that says which
/// rows a run shows: a row whose hardware does not apply is not in the run
/// and is not offered; a row whose hardware is not decided is shown and
/// counts as applying (decision D61 (g)).
List<PositiveCheckRow> positiveCheckRowsOf(
  ChecklistList list,
  Set<String> hardwareOptions,
  CellTypesFile cellTypes,
) {
  final rowsById = rowsByIdOf(list);
  final rows = [
    for (final row in rowsOfList(list))
      if (row.roles.any(
            (r) => r is Known<StepRole> && r.value == StepRole.positiveCheck,
          ) &&
          rowApplies(row, rowsById, hardwareOptions) != false)
        row.id,
  ];
  if (rows.isEmpty) return const [];
  final delay = readRedoOfferDelay(cellTypes);
  return [for (final key in rows) PositiveCheckRow(stepKey: key, delay: delay)];
}

/// [rows] with the delay of [wholeHours] whole hours that the diver set in
/// the settings of the application (decision D117 (b); Arnaud's answer to
/// R18), in the place of the delay of the general rule
/// [redoOfferDelayRule], with that rule of [cellTypes] beside it
/// ([RuleUsable.rule]).
///
/// ONLY when that rule is usable ([readRedoOfferDelay] gives
/// [RuleUsable]). A rule that is absent, undecided (it still waits for a
/// question to Arnaud) or of another form (a number with decimals, another
/// unit) gives [rows] back as they are, and so NO offer, as before the
/// setting, whatever the diver set (the review of round 1 of the answers of
/// 2026-12-23, M3: the brief, "a decimal or absent delay of the general
/// rule behaves as today"). The bounds of [wholeHours] are the caller's
/// (`RedoOfferAfterHours` of lib/data/settings/redo_offer_setting.dart, at
/// most the largest delay of [readRedoOfferLargestHours] read from the cell
/// types file as it applies now, never from [cellTypes], the run's frozen
/// file): no number is written here.
List<PositiveCheckRow> withDiversDelay(
  List<PositiveCheckRow> rows,
  int wholeHours,
  CellTypesFile cellTypes,
) {
  if (rows.isEmpty) return rows;
  if (readRedoOfferDelay(cellTypes) case RuleUsable(:final rule)) {
    final delay = RedoDelay._(
      ExactDecimal.fromInt(wholeHours),
      RedoDelayUnit.hours,
      Duration(hours: wholeHours),
    );
    return [
      for (final row in rows)
        PositiveCheckRow(stepKey: row.stepKey, delay: RuleUsable(delay, rule)),
    ];
  }
  return rows;
}

/// The offer to redo the positive check, when it is made: the row to bring
/// into view and the delay to say.
final class RedoOffer extends FormatValue {
  /// The offer of the row [stepKey], after [delay].
  const RedoOffer({required this.stepKey, required this.delay});

  /// The first row of the list that has the role of the positive check.
  final String stepKey;

  /// The delay that has passed.
  final RedoDelay delay;

  @override
  List<Object?> get props => [stepKey, delay];
}

/// The offer to redo the positive check of a run, at [now], or null when
/// none is made.
///
/// It is made when the run is [inProgress], at least one of [checks] (the
/// rows of its list that have the role of the positive check and apply to
/// its unit, [positiveCheckRowsOf]) has a delay that can be read, and the
/// time from [lastChangedAt], the last change made in the checklist (plan,
/// P29), to [now] is that delay OR MORE. At the delay exactly, it is made:
/// line 169 says "after 6 hours", read as "6 hours or more" (decision D86
/// (b) of the main session, a point of presentation). The row offered is
/// the first of [checks] whose delay is reached, in the order of the list.
/// A clock that moved back (now before the last change) makes no offer.
RedoOffer? redoOfferAt({
  required bool inProgress,
  required DateTime lastChangedAt,
  required List<PositiveCheckRow> checks,
  required DateTime now,
}) {
  if (!inProgress) return null;
  final since = now.difference(lastChangedAt);
  for (final check in checks) {
    final delay = check.delay;
    if (delay is RuleUsable<RedoDelay> && since >= delay.value.length) {
      return RedoOffer(stepKey: check.stepKey, delay: delay.value);
    }
  }
  return null;
}
