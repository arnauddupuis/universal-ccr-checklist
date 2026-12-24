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

import '../../../core/numbers/decimal_formatter.dart';
import '../../../data/format/format_model.dart'
    show DurationKind, DurationUnit, FormatUnit, WarningLevel;
import '../../../data/repositories/runs_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../common/localized_text.dart';
import '../../common/notice_box.dart';

// What the parts of milestone M6 (the timer of a timed step, the table of a
// worksheet) say: every word is a text of the translation files, every
// number and unit comes from the view of the run. Nothing here holds a value
// of the domain.

/// [number] with the [mark] of the phone's region and all its decimals,
/// never rounded (plan, default P4).
String partNumber(ExactDecimal number, String mark) => formatDecimal(
  number,
  decimalMark: mark,
  decimals: number.scale,
  display: DecimalDisplay.exact,
);

/// A duration of the file, [number] [unit], in words: "60 s", "3 min".
String durationWords(
  AppLocalizations texts,
  ExactDecimal number,
  DurationUnit unit,
  String mark,
) {
  final shown = partNumber(number, mark);
  return switch (unit) {
    DurationUnit.seconds => texts.timerSeconds(shown),
    DurationUnit.minutes => texts.timerMinutes(shown),
  };
}

/// The duration of [duration] and its kind, in one sentence.
String durationLine(
  AppLocalizations texts,
  ResolvedDuration duration,
  String mark,
) {
  final words = durationWords(texts, duration.number, duration.unit, mark);
  return switch (duration.kind) {
    DurationKind.minimum => texts.timerDurationMinimum(words),
    DurationKind.maximum => texts.timerDurationMaximum(words),
  };
}

/// [time] as a clock reads it: "m:ss", or "h:mm:ss" from one hour. The
/// caller gives a time already in whole seconds, as the timer model shows
/// it (`shownRemaining`, `shownElapsed`).
String clockText(Duration time) {
  final seconds = time.inSeconds;
  final hours = seconds ~/ Duration.secondsPerHour;
  final minutes =
      (seconds % Duration.secondsPerHour) ~/ Duration.secondsPerMinute;
  final rest = seconds % Duration.secondsPerMinute;
  String two(int n) => n.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${two(minutes)}:${two(rest)}'
      : '$minutes:${two(rest)}';
}

/// [time] cut to whole seconds, never rounded up: what a time held shows
/// (a test stopped at 59.98 s never reads as one minute).
Duration wholeSecondsDown(Duration time) => Duration(seconds: time.inSeconds);

/// A text of the frozen copies, in the language of the application with
/// [fallback]; the question when its sheet has not decided it.
String decidedText(
  BuildContext context,
  Decided<LocalizedText> text,
  String? fallback,
) {
  final texts = AppLocalizations.of(context);
  return switch (text) {
    Known<LocalizedText>(:final value) => inLanguage(context, value, fallback),
    Undecided<LocalizedText>(:final question) => texts.worksheetTextNotDecided(
      question,
    ),
  };
}

/// The unit symbol of [unit] beside a number, or null for none.
String? unitSymbol(AppLocalizations texts, RunUnit unit) => switch (unit) {
  RunUnitOfFile(:final unit) => unit.wire,
  RunNoUnit() => null,
  RunUnitBySetting() => null,
  RunUnitNotDecided(:final why) => texts.worksheetUnitNotDecided(
    why.question ?? '',
  ),
};

/// [number] with its [unit]: "10.5 mV", "90.82%".
String numberWithUnit(
  AppLocalizations texts,
  ExactDecimal number,
  RunUnit unit,
  String mark,
) {
  final shown = partNumber(number, mark);
  return switch (unit) {
    RunUnitOfFile(unit: FormatUnit.millivolts) =>
      texts.worksheetValueMillivolts(shown),
    RunUnitOfFile(unit: FormatUnit.percent) => texts.worksheetValuePercent(
      shown,
    ),
    RunUnitOfFile(:final unit) => texts.worksheetValueOther(shown, unit.wire),
    _ => shown,
  };
}

/// One judgement of a timer as a box: a warning in the word, the icon and
/// the colours of its level (a level is never told by colour alone: rules
/// R2.5 and R3.20 of docs/step-5/research/uiux.md), "at least" as such
/// (decision D37), "not judged" in a neutral box.
class TimerJudgementBox extends StatelessWidget {
  /// The box of [judgement].
  const TimerJudgementBox({super.key, required this.judgement});

  /// What the view gives.
  final RunJudgementView judgement;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    String said(JudgedWarning warning) => switch (warning.cause) {
      WarningCause.timedTestStopped => texts.timerStoppedEarly,
      _ => texts.timerWarningOther,
    };
    WarningLevel level(JudgedWarning warning) => warning.level;
    return switch (judgement) {
      RunWarningAt(:final warning) => NoticeBox(
        text: texts.warningLine(
          levelWord(texts, level(warning)),
          said(warning),
        ),
        style: levelStyle(context, level(warning)),
        margin: EdgeInsets.zero,
      ),
      RunWarningAtLeast(:final warning) => NoticeBox(
        text: texts.warningAtLeastLine(
          levelWord(texts, level(warning)),
          said(warning),
        ),
        style: levelStyle(context, level(warning)),
        margin: EdgeInsets.zero,
      ),
      RunNotJudged(:final entry) => NoticeBox(
        text: switch (entry.why) {
          WaitsFor(:final question) => texts.timerNotJudgedQuestion(question),
          Because() => texts.timerNotJudged,
        },
        margin: EdgeInsets.zero,
      ),
    };
  }
}
