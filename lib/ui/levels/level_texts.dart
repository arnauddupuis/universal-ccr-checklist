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

import 'package:material_ui/material_ui.dart';

import '../../core/numbers/decimal_formatter.dart';
import '../../core/numbers/exact_decimal.dart';
import '../../data/format/format_model.dart'
    as format
    show FormatUnit, Quantity, WarningLevel;
import '../../data/repositories/level_editor.dart';
import '../../l10n/app_localizations.dart';
import '../common/notice_box.dart';

// What the editor of the levels says of a level: every word is a text of
// the translation files, every number and unit comes from the files (the
// levels hold them). Nothing here holds a value of the domain.

/// [number] with the [mark], all its decimals and no grouping (decision
/// D2: what an entry field shows back has no thousands separator).
String levelNumber(ExactDecimal number, String mark) => formatDecimal(
  number,
  decimalMark: mark,
  decimals: number.scale,
  display: DecimalDisplay.exact,
);

/// What a level judges, named from the wire word [quantity] of the file.
String quantityName(
  AppLocalizations texts,
  String quantity,
) => switch (_quantity(quantity)) {
  format.Quantity.ageFromInstallation =>
    texts.levelsQuantityAgeFromInstallation,
  format.Quantity.ageFromManufacture => texts.levelsQuantityAgeFromManufacture,
  format.Quantity.millivoltsInAir => texts.levelsQuantityMillivoltsInAir,
  format.Quantity.millivoltsInOxygen => texts.levelsQuantityMillivoltsInOxygen,
  format.Quantity.linearity => texts.levelsQuantityLinearity,
  null => texts.levelsQuantityUnknown,
};

format.Quantity? _quantity(String wire) =>
    format.Quantity.values.where((q) => q.wire == wire).firstOrNull;

/// The unit of the format whose wire word is [unit], or null.
format.FormatUnit? formatUnit(String unit) =>
    format.FormatUnit.values.where((u) => u.wire == unit).firstOrNull;

/// [number] with its [unit] (a wire word of the file): "12 months",
/// "9.5 mV", "75%".
String valueWithUnit(
  AppLocalizations texts,
  ExactDecimal number,
  String unit,
  String mark,
) {
  final shown = levelNumber(number, mark);
  final whole = number.fitsScaledInt(0) ? number.toScaledInt(0) : null;
  return switch ((formatUnit(unit), whole)) {
    (format.FormatUnit.months, final int n) => texts.ageMonths(n),
    (format.FormatUnit.years, final int n) => texts.ageYears(n),
    (format.FormatUnit.millivolts, _) => texts.levelsValueMillivolts(shown),
    (format.FormatUnit.percent, _) => texts.levelsValuePercent(shown),
    _ => texts.levelsValueOther(shown, unit),
  };
}

/// The unit beside the field of a level, outside the text typed (rule
/// R3.16 of docs/step-5/research/uiux.md); months and years in the plural
/// form of [count], the number in the field (decision D56 (h)).
String unitSuffix(AppLocalizations texts, String unit, int count) =>
    switch (formatUnit(unit)) {
      format.FormatUnit.months => texts.levelsSuffixMonths(count),
      format.FormatUnit.years => texts.levelsSuffixYears(count),
      format.FormatUnit.millivolts => texts.levelsSuffixMillivolts,
      format.FormatUnit.percent => texts.levelsSuffixPercent,
      _ => unit,
    };

/// What a screen reader reads as the label of the field of a number of
/// [unit]: the unit is part of it (rule R3.16 of
/// docs/step-5/research/uiux.md; decision D56 (g)).
String numberFieldLabel(AppLocalizations texts, String unit) =>
    switch (formatUnit(unit)) {
      format.FormatUnit.months => texts.levelsNumberLabelMonths,
      format.FormatUnit.years => texts.levelsNumberLabelYears,
      format.FormatUnit.millivolts => texts.levelsNumberLabelMillivolts,
      format.FormatUnit.percent => texts.levelsNumberLabelPercent,
      _ => texts.levelsNumberLabelOther(unit),
    };

/// Whether a number of [unit] is a count of whole months or years: its
/// field shows the keyboard of whole numbers. The editor refuses a number
/// that is not whole (decision D44 (m)); the screen does not decide it.
bool isCalendarUnit(String unit) => switch (formatUnit(unit)) {
  format.FormatUnit.months || format.FormatUnit.years => true,
  _ => false,
};

/// The condition of [bound], after the word of its level: "at or above 12
/// months", "below 9 mV", in the grammar of the cell types sheet; the side
/// and the edge are those that the file gives.
String boundCondition(AppLocalizations texts, BoundLevel bound, String mark) {
  final number = bound.value;
  final whole = number.fitsScaledInt(0) ? number.toScaledInt(0) : null;
  // A whole number of months or years: one text with its number, in the
  // grammar and the plural form of each language (decision D56 (h)).
  if (whole != null) {
    final raises = bound.numberRaisesLevel;
    switch ((formatUnit(bound.unit), bound.side)) {
      case (format.FormatUnit.months, LimitSide.high):
        return raises
            ? texts.levelsAtOrAboveMonths(whole)
            : texts.levelsAboveMonths(whole);
      case (format.FormatUnit.months, LimitSide.low):
        return raises
            ? texts.levelsAtOrBelowMonths(whole)
            : texts.levelsBelowMonths(whole);
      case (format.FormatUnit.years, LimitSide.high):
        return raises
            ? texts.levelsAtOrAboveYears(whole)
            : texts.levelsAboveYears(whole);
      case (format.FormatUnit.years, LimitSide.low):
        return raises
            ? texts.levelsAtOrBelowYears(whole)
            : texts.levelsBelowYears(whole);
      default:
        break;
    }
  }
  final value = valueWithUnit(texts, number, bound.unit, mark);
  return switch ((bound.side, bound.numberRaisesLevel)) {
    (LimitSide.high, true) => texts.levelsAtOrAbove(value),
    (LimitSide.high, false) => texts.levelsAbove(value),
    (LimitSide.low, true) => texts.levelsAtOrBelow(value),
    (LimitSide.low, false) => texts.levelsBelow(value),
  };
}

/// The word of the level, then the condition: "Warning: at or above 12
/// months" (a level is never told by colour alone: rules R2.5 and R3.20).
String boundLine(AppLocalizations texts, BoundLevel bound, String mark) =>
    texts.warningLine(
      levelWord(texts, formatLevel(bound.level)),
      boundCondition(texts, bound, mark),
    );

/// The line of [limit] as its row shows it, for what a screen reader reads
/// with the buttons of the row (decision D56 (g)); the limit of a part (the
/// linearity) by the sentence of its row.
String limitLine(AppLocalizations texts, LevelLimit limit, String mark) =>
    switch (limit) {
      final BoundLevel b => boundLine(texts, b, mark),
      final ToleranceLevel t => toleranceLine(texts, t, mark),
      UndecidedLevel() => texts.levelsNotDecided,
      PartLevel() => texts.levelsPartNotEditable,
    };

/// The line of a tolerance (no shipped level is one).
String toleranceLine(
  AppLocalizations texts,
  ToleranceLevel tolerance,
  String mark,
) {
  final distance = valueWithUnit(
    texts,
    tolerance.distance,
    tolerance.unit,
    mark,
  );
  final centre = valueWithUnit(texts, tolerance.centre, tolerance.unit, mark);
  return texts.warningLine(
    levelWord(texts, formatLevel(tolerance.level)),
    tolerance.distanceRaisesLevel
        ? texts.levelsAtOrFartherThan(distance, centre)
        : texts.levelsFartherThan(distance, centre),
  );
}

/// The level of the format that the shared widgets take, for the level of
/// a row of the editor.
format.WarningLevel formatLevel(WarningLevel level) => switch (level) {
  WarningLevel.info => format.WarningLevel.info,
  WarningLevel.warning => format.WarningLevel.warning,
  WarningLevel.critical => format.WarningLevel.critical,
};

/// One limit as a box: in the colours, the icon and the word of its level
/// (`NoticeBox`, `levelStyle`), or neutral when it is not decided.
class LimitBox extends StatelessWidget {
  /// The box of [limit]; [mark] is the decimal mark.
  const LimitBox({super.key, required this.limit, required this.mark});

  /// The limit, as the file or the diver gives it.
  final LevelLimit limit;

  /// The decimal mark of the numbers.
  final String mark;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return switch (limit) {
      final BoundLevel b => NoticeBox(
        text: boundLine(texts, b, mark),
        style: levelStyle(context, formatLevel(b.level)),
      ),
      final ToleranceLevel t => NoticeBox(
        text: toleranceLine(texts, t, mark),
        style: levelStyle(context, formatLevel(t.level)),
      ),
      UndecidedLevel() => NoticeBox(text: texts.levelsNotDecided),
      // The limit of a part is drawn from the part's own limits
      // (`PartLimitBoxes`).
      PartLevel() => const SizedBox.shrink(),
    };
  }
}

/// The limits of a part (the linearity), as the shipped file decides them:
/// shown with their numbers, never edited (decision D44 (s)).
class PartLimitBoxes extends StatelessWidget {
  /// The boxes of [limits].
  const PartLimitBoxes({super.key, required this.limits, required this.mark});

  /// The limits of the part, in the order of the file.
  final List<PartLimitToday> limits;

  /// The decimal mark of the numbers.
  final String mark;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final limit in limits)
          switch (limit) {
            PartBoundDecided(:final bound) => LimitBox(
              limit: bound,
              mark: mark,
            ),
            PartLimitNotDecided(:final question) => NoticeBox(
              text: texts.levelsPartLimitNotDecided(question),
            ),
            PartLimitNotABound() => NoticeBox(
              text: texts.levelsPartLimitNotShown,
            ),
          },
      ],
    );
  }
}
