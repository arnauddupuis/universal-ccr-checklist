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

import '../../data/format/format_model.dart'
    show CellKind, FormatUnit, Quantity, WarningLevel;
import '../../data/format/format_values.dart' show Decided, Known;
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/common/notice_box.dart';

/// Where the warnings of the age of a cell are shown.
enum CellAgeMode {
  /// The home screen: no level left open by a draft sheet (decision D40
  /// (k)).
  home,

  /// The screen of a cell: also each level left open, as "not decided yet"
  /// with its question (decision D40 (k), D44 (x)).
  cell,
}

/// The age of one cell on one day, as the repository gives it
/// ([CellAgeToday], with the [dates] of its age limits): one box for each
/// thing it says, in the order of the rules, nothing dropped and nothing
/// judged here (decision D44 (g)).
///
/// - [CellAgeNotJudged] (the cell types file cannot be built): one neutral
///   box, "cannot be judged", never "no warning" (decision D43 (n)).
/// - Each warning: a box in the colours of its level, whose text starts
///   with the word of its level (`levelWord`); "or higher: not decided yet"
///   when it means "at least" its level (decision D40 (k)). A warning of
///   the age says which age limit raised it, found by pairing the key of its
///   limit with the `levelKey` of a date of [dates] (decision D45 (j)): the
///   limit, read from the file, from the installation or from the
///   manufacture, the day the limit is reached when the dates give it, and
///   "(edited)" beside the number when the diver edited the limit
///   (decision D44 (h)). A limit neared says "end of life" only for a
///   galvanic cell and its limit from the installation date, and "an age
///   limit" otherwise (decision D100 (c); see `_endOfLife`). A cause
///   with no sentence of its own is shown with a general sentence.
/// - Each entry that cannot be judged for a reason that is not an open
///   question: a neutral box, with no colour of a level (decision D43 (o)).
/// - On the screen of a cell only ([CellAgeMode.cell]): each level left
///   open by a draft sheet, as a neutral "not decided yet" with its
///   question.
///
/// A cell with nothing to say draws nothing: no sentence says that all is
/// well (decision D44 (f)).
class CellAgeWarnings extends StatelessWidget {
  /// The warnings of [age], with the [dates] of the cell, for [mode].
  const CellAgeWarnings({
    super.key,
    required this.age,
    required this.dates,
    required this.mode,
    this.kind,
  });

  /// The kind of the cell type of the cell, as its file gives it
  /// (`CellView.kind`; on the run screen `RunEntryCellAge.kind`, from the
  /// run's frozen cell types, decision D101 (a)); null when the line is not
  /// given it. Only a [Known] galvanic kind lets a limit
  /// neared from the installation date say "end of life" (decision D100
  /// (c)); anything else says "an age limit".
  final Decided<CellKind>? kind;

  /// The age of the cell, as the repository gives it.
  final CellAgeToday age;

  /// The dates of its age limits (`CellToday.dates`, `CellDetail.dates`).
  final CellDatesToday? dates;

  /// Where it is shown.
  final CellAgeMode mode;

  /// Whether [age] has anything to show in [mode].
  static bool showsAnything(CellAgeToday age, CellAgeMode mode) =>
      switch (age) {
        CellAgeNotJudged() => true,
        CellAgeJudged(:final warnings, :final cannotJudge, :final notDecided) =>
          warnings.isNotEmpty ||
              cannotJudge.isNotEmpty ||
              (mode == CellAgeMode.cell && notDecided.isNotEmpty),
      };

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (text, level) in _boxes(texts))
          NoticeBox(
            text: text,
            style: level == null ? null : levelStyle(context, level),
          ),
      ],
    );
  }

  /// What a screen reader reads of the boxes, in their order: the text of
  /// each box, the word of its level first for a warning. The same texts as
  /// the boxes drawn: a parent that reads them as one node (the card of a
  /// unit) takes them from here.
  List<String> lines(AppLocalizations texts) => [
    for (final (text, _) in _boxes(texts)) text,
  ];

  /// Each box: its text, and the level of its colours, or null for a
  /// neutral box.
  List<(String, WarningLevel?)> _boxes(AppLocalizations texts) => switch (age) {
    CellAgeNotJudged() => [(texts.cellAgeCannotBeJudgedAll, null)],
    CellAgeJudged(:final warnings, :final cannotJudge, :final notDecided) => [
      for (final shown in warnings)
        (_warningText(texts, shown), shown.warning.level),
      for (final entry in cannotJudge)
        (texts.cellAgeCannotBeJudged(_reason(texts, entry.why)), null),
      if (mode == CellAgeMode.cell)
        for (final entry in notDecided)
          (
            texts.cellNotDecidedYet(
              entry.question ?? _reason(texts, entry.why),
            ),
            null,
          ),
    ],
  };

  String _warningText(AppLocalizations texts, ShownWarning shown) {
    final word = levelWord(texts, shown.warning.level);
    final sentence = _sentence(texts, shown.warning);
    return shown.atLeast
        ? texts.warningAtLeastLine(word, sentence)
        : texts.warningLine(word, sentence);
  }

  String _sentence(AppLocalizations texts, JudgedWarning warning) =>
      switch (warning.cause) {
        WarningCause.cellAgeNearing => _ageSentence(texts, warning, true),
        WarningCause.cellAge => _ageSentence(texts, warning, false),
        WarningCause.cellManufactureDateMissing =>
          texts.cellManufactureDateMissing,
        WarningCause.cellInstallationDateMissing =>
          texts.cellInstallationDateMissing,
        _ => texts.cellWarningOther,
      };

  /// The sentence of a warning of the age: which limit, how long, and when
  /// it is reached.
  String _ageSentence(
    AppLocalizations texts,
    JudgedWarning warning,
    bool nearing,
  ) {
    final limit = _limitOf(warning);
    final edited = warning.limit.editedByUser;
    final number = _count(texts, warning.limit);
    if (limit == null || number == null) {
      final sentence = !nearing
          ? texts.cellAgeReachedNoLimit
          : _endOfLife(limit)
          ? texts.cellAgeNearingNoLimit
          : texts.cellAgeNearingLimitNoLimit;
      // No number to stand beside: after the sentence.
      return edited ? '$sentence ${texts.cellEditedLevel}' : sentence;
    }
    // "(edited)" stands beside the number of the limit, "12 months
    // (edited)", in every language (decision D44 (h)).
    final count = edited ? '$number ${texts.cellEditedLevel}' : number;
    final installation = limit.quantity == Quantity.ageFromInstallation;
    if (!nearing) {
      return installation
          ? texts.cellAgeReachedInstallation(count)
          : texts.cellAgeReachedManufacture(count);
    }
    final day = _reachedDay(limit);
    if (_endOfLife(limit)) {
      return day == null
          ? texts.cellAgeNearingInstallationNoDate(count)
          : texts.cellAgeNearingInstallation(count, day.format());
    }
    return switch ((installation, day)) {
      (true, final CalendarDate day) => texts.cellAgeNearingLimitInstallation(
        count,
        day.format(),
      ),
      (false, final CalendarDate day) => texts.cellAgeNearingLimitManufacture(
        count,
        day.format(),
      ),
      (true, null) => texts.cellAgeNearingLimitInstallationNoDate(count),
      (false, null) => texts.cellAgeNearingLimitManufactureNoDate(count),
    };
  }

  /// Whether the line of [limit], neared, may say "end of life": ONLY for a
  /// cell that its cell type file says is GALVANIC ([kind]) and its limit
  /// counted from the INSTALLATION date (decision D100 (c), round K13).
  /// REQUIREMENTS.md, line 145: "The date of installation drives the end of
  /// life"; line 147 calls the limit from the
  /// manufacture date "purely argumentative"; line 151 gives a solid state
  /// sensor "a 5 year limit" and says nothing of an end of life. Every other
  /// limit neared (from the manufacture date, of a solid state sensor, of a
  /// kind that its sheet leaves open or that the line is not given, or a
  /// limit whose origin the line cannot tell) takes the neutral words "an
  /// age limit", those that decision D62 (c) gave the title of the
  /// notification. The choice reads only the kind of the cell type and the
  /// quantity of the limit, as the cell types file and the rules give them:
  /// no cell type and no level is named here.
  bool _endOfLife(AgeLimitDates? limit) =>
      kind?.valueOrNull == CellKind.galvanic &&
      limit?.quantity == Quantity.ageFromInstallation;

  /// The age limit of [dates] that raised [warning]: the one whose
  /// `levelKey` is the key of its limit, when it counts an age.
  AgeLimitDates? _limitOf(JudgedWarning warning) {
    final read = dates;
    if (read is! CellDatesRead) return null;
    for (final limit in read.dates.limits) {
      if (limit.levelKey == warning.limit.key &&
          (limit.quantity == Quantity.ageFromInstallation ||
              limit.quantity == Quantity.ageFromManufacture)) {
        return limit;
      }
    }
    return null;
  }

  /// The day [limit] is reached, when the rules give it.
  static CalendarDate? _reachedDay(AgeLimitDates limit) =>
      switch (limit.schedule) {
        AgeDated(reachedFrom: AgeDayGiven(:final day)) => day,
        _ => null,
      };

  /// The number of the limit with its unit, in words ("12 months"), when it
  /// is a whole number of months or years; null otherwise.
  static String? _count(AppLocalizations texts, AppliedLimitSpec limit) {
    final number = limit.number;
    if (number == null || number.isNegative || !number.fitsScaledInt(0)) {
      return null;
    }
    final count = number.toScaledInt(0);
    return switch (limit.unit) {
      FormatUnit.months => texts.ageMonths(count),
      FormatUnit.years => texts.ageYears(count),
      _ => null,
    };
  }

  /// The reason of an entry that cannot be judged.
  static String _reason(AppLocalizations texts, Why why) => switch (why) {
    Because(reason: NotJudgedReason.cellTypeUnknown) =>
      texts.cannotJudgeCellTypeUnknown,
    Because(reason: NotJudgedReason.manufactureDateNotADate) =>
      texts.cannotJudgeManufactureDateNotADate,
    Because(
      reason: NotJudgedReason.ageNotABound ||
          NotJudgedReason.notWholeCalendarCount,
    ) =>
      texts.cannotJudgeAgeLimit,
    Because(
      reason: NotJudgedReason.generalRuleMissing ||
          NotJudgedReason.generalRuleForm,
    ) =>
      texts.cannotJudgeGeneralRule,
    _ => texts.cannotJudgeOther,
  };
}
