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
import '../../data/format/format_model.dart'
    show
        DurationKind,
        DurationUnit,
        FormatUnit,
        LimitSide,
        UnitBySetting,
        WarningLevel;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../rules/judgement.dart' show LimitForm;
import '../common/decimal_mark.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';

/// The texts of the run screen that are built from what the view gives: a
/// judgement, a unit, a number, a text of the list with its placeholders.
/// Nothing here judges: every level, limit and question comes from the
/// view (lib/data/repositories/run_view.dart), and the screen only words
/// it.

/// [text] of the run's frozen list, in the language of the application or
/// the default language of the list; the question for a text the sheet
/// has not decided.
String listText(
  BuildContext context,
  Decided<LocalizedText> text,
  String? fallback,
) => switch (text) {
  Known(:final value) => inLanguage(context, value, fallback),
  Undecided(:final question) => AppLocalizations.of(
    context,
  ).runNotDecidedYet(question),
};

/// [label] and [value] as one line, "`<label>: <value>`" in the words of the
/// language: a label of the list that already ends with a colon (the
/// header rows of the Sidewinder, "Diver:", "Date:") is written with ONE
/// colon, never "Diver:: …" (docs/step-7/reviews/m5/wave-3-review-h.md,
/// "Should" 2).
String labelledValue(AppLocalizations texts, String label, String value) =>
    texts.runLabelledValue(withoutFinalColon(label), value);

/// [label] with no colon at its end (and no space before that colon).
String withoutFinalColon(String label) => label.replaceFirst(_finalColon, '');

final RegExp _finalColon = RegExp(r'\s*:\s*$');

/// A number as the run screen shows it: exactly as stored, its decimals as
/// typed, with the decimal mark of the phone's region (plan, default P4;
/// decision D56 (j)).
String shownNumber(BuildContext context, ExactDecimal number) => formatDecimal(
  number,
  decimalMark: phoneDecimalMark(context),
  decimals: number.scale < 0 ? 0 : number.scale,
  display: DecimalDisplay.cut,
);

/// The symbol of a unit of the file, as it is written beside a number.
String unitSymbol(AppLocalizations texts, FormatUnit unit) => switch (unit) {
  FormatUnit.months => texts.runUnitMonths,
  FormatUnit.years => texts.runUnitYears,
  _ => unit.wire,
};

/// The unit written beside a field or a number of [unit]; null for a number
/// with no unit. A unit that follows the setting is the one the view read
/// with it (REQUIREMENTS.md, "Units": "the Imperial setting only changes
/// depths to feet and weights to pounds (lb)").
String? unitText(AppLocalizations texts, RunUnit unit) => switch (unit) {
  RunUnitOfFile(:final unit) => unitSymbol(texts, unit),
  RunNoUnit() => null,
  RunUnitBySetting(:final quantity, :final system) => switch ((
    quantity,
    system,
  )) {
    (UnitBySetting.depth, RunSystem.metric) => texts.runUnitMetres,
    (UnitBySetting.depth, RunSystem.imperial) => texts.runUnitFeet,
    (UnitBySetting.weight, RunSystem.metric) => texts.runUnitKilograms,
    (UnitBySetting.weight, RunSystem.imperial) => texts.runUnitPounds,
  },
  // The Metric or Imperial setting not chosen yet: said as a choice to make
  // in the settings, never as a question of a sheet (decision D65 (f)).
  RunUnitNotDecided(why: WaitsFor(question: unitsSettingNotChosenKey)) =>
    texts.runUnitsSettingNotChosen,
  RunUnitNotDecided(:final why) => texts.runUnitNotDecided(whyText(texts, why)),
};

/// The question of [why], or its reason in words.
String whyText(AppLocalizations texts, Why why) => switch (why) {
  WaitsFor(:final question) => question,
  Because(:final reason) => reasonText(texts, reason),
};

/// "Not decided yet (question ...)" or "Not judged: ...", for [why].
String notJudgedText(AppLocalizations texts, Why why) => switch (why) {
  WaitsFor(:final question) => texts.runNotDecidedYet(question),
  Because(:final reason) => texts.runNotJudged(reasonText(texts, reason)),
};

/// A reason of the rules, in words.
String reasonText(AppLocalizations texts, NotJudgedReason reason) =>
    switch (reason) {
      NotJudgedReason.noCell => texts.runReasonNoCell,
      NotJudgedReason.cellTypeUnknown => texts.cannotJudgeCellTypeUnknown,
      NotJudgedReason.manufactureDateNotADate =>
        texts.cannotJudgeManufactureDateNotADate,
      NotJudgedReason.ageNotABound ||
      NotJudgedReason.notWholeCalendarCount => texts.cannotJudgeAgeLimit,
      NotJudgedReason.generalRuleMissing ||
      NotJudgedReason.generalRuleForm => texts.cannotJudgeGeneralRule,
      NotJudgedReason.zeroDivisor => texts.runReasonZeroDivisor,
      _ => texts.cannotJudgeOther,
    };

/// One box of a judgement: its text, and the level of its colours, or null
/// for a neutral box (decision D37: a warning at its level, "at least" its
/// level, or not judged).
(String, WarningLevel?) judgementBox(
  BuildContext context,
  RunJudgementView judgement,
) {
  final texts = AppLocalizations.of(context);
  return switch (judgement) {
    RunWarningAt(:final warning) => (
      texts.warningLine(
        levelWord(texts, warning.level),
        warningSentence(context, warning),
      ),
      warning.level,
    ),
    RunWarningAtLeast(:final warning, :final mayBeHigher) => (
      texts.runWarningAtLeast(
        levelWord(texts, warning.level),
        [for (final why in mayBeHigher) whyText(texts, why)].join(', '),
        warningSentence(context, warning),
      ),
      warning.level,
    ),
    RunNotJudged(:final entry) => (notJudgedText(texts, entry.why), null),
  };
}

/// What [warning] says, from its cause and the limit that raised it.
String warningSentence(BuildContext context, JudgedWarning warning) {
  final texts = AppLocalizations.of(context);
  return switch (warning.cause) {
    WarningCause.valueLimit ||
    WarningCause.computedLimit => _limitSentence(context, warning.limit),
    WarningCause.answersRule => texts.runWarningAnswersRule,
    WarningCause.failedStep => texts.runWarningFailedStep,
    WarningCause.timedTestStopped => texts.runWarningTimedTestStopped,
    WarningCause.solidStateReadsZero => texts.runWarningSolidStateZero,
    WarningCause.cellAge => texts.cellAgeReachedNoLimit,
    // A warning of a run, in progress or recorded, carries no kind of cell
    // and no limit to name: the neutral words (decision D100 (c);
    // REQUIREMENTS.md, line 145: "The date of installation drives the end of
    // life").
    WarningCause.cellAgeNearing => texts.cellAgeNearingLimitNoLimit,
    WarningCause.cellInstallationDateMissing =>
      texts.cellInstallationDateMissing,
    WarningCause.cellManufactureDateMissing => texts.cellManufactureDateMissing,
    WarningCause.notJudgedAtClosing => texts.runWarningNotJudgedAtClosing,
  };
}

/// The limit that raised a warning of a value, as it is written: its side,
/// whether its number itself raises it (REQUIREMENTS.md: ">" or "<" leaves
/// the number itself outside the limit), its number and its unit.
String _limitSentence(BuildContext context, AppliedLimitSpec limit) {
  final texts = AppLocalizations.of(context);
  final number = limit.number;
  if (limit.form != LimitForm.bound || number == null) {
    return texts.runWarningOutsideLimit;
  }
  final unit = limit.unit;
  final shown = shownNumber(context, number);
  final withUnit = unit == null
      ? shown
      : texts.runNumberWithUnit(shown, unitSymbol(texts, unit));
  return switch ((limit.side, limit.numberRaises)) {
    (LimitSide.high, false) => texts.runWarningAbove(withUnit),
    (LimitSide.high, true) => texts.runWarningAtOrAbove(withUnit),
    (LimitSide.low, false) => texts.runWarningBelow(withUnit),
    (LimitSide.low, true) => texts.runWarningAtOrBelow(withUnit),
    // A side or a bound left open by its sheet (decision D37): every
    // answer raises the warning, and no side is said.
    _ => texts.runWarningOutsideLimit,
  };
}

/// The duration of a timed step, in words: its number, its unit and its
/// kind (REQUIREMENTS.md, "Timed steps": "the application shows the
/// duration of the test").
String durationText(BuildContext context, ResolvedDuration duration) {
  final texts = AppLocalizations.of(context);
  final number = shownNumber(context, duration.number);
  final length = switch (duration.unit) {
    DurationUnit.seconds => texts.runDurationSeconds(number),
    DurationUnit.minutes => texts.runDurationMinutes(number),
  };
  return switch (duration.kind) {
    DurationKind.minimum => texts.runTimerMinimum(length),
    DurationKind.maximum => texts.runTimerMaximum(length),
  };
}

/// Whether the diver may keep going once the timer reached its duration, in
/// words.
String keepGoingText(AppLocalizations texts, ResolvedDuration duration) =>
    switch (duration.keepGoing) {
      KeepGoing.offered => texts.runTimerKeepGoingOffered,
      KeepGoing.notOffered => texts.runTimerKeepGoingNotOffered,
      KeepGoing.notGiven => texts.runTimerKeepGoingNotGiven,
      KeepGoing.notDecided => texts.runTimerKeepGoingNotDecided(
        duration.keepGoingQuestion ?? '',
      ),
    };

/// A time held, as minutes and seconds ("2:05"), cut to the second.
String heldText(Duration held) {
  final seconds = held.inSeconds;
  final minutes = seconds ~/ Duration.secondsPerMinute;
  final rest = seconds % Duration.secondsPerMinute;
  return '$minutes:${rest.toString().padLeft(2, '0')}';
}
