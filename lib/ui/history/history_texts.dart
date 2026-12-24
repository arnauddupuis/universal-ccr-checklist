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

import '../../data/format/format_model.dart' show WarningLevel;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../common/notice_box.dart';
import '../run/run_texts.dart';

/// The texts and the boxes that the list of the past checklists and the
/// record of one of them share. Nothing here judges: every level, cause
/// and state comes from the runs repository; the screen only words it.

/// The word of the outcome of a run [state]: completed, "Aborted / Do not
/// dive" (text TX7 of docs/content/app-texts.md: "shown on an aborted
/// checklist in the list of past checklists (Q6); also when one aborted
/// checklist is opened (Q22)"), or in progress.
String outcomeText(AppLocalizations texts, RunState state) => switch (state) {
  RunState.completed => texts.historyOutcomeCompleted,
  RunState.aborted => texts.historyOutcomeAborted,
  RunState.inProgress => texts.historyOutcomeInProgress,
};

/// The date of the run of [head], written YYYY-MM-DD (REQUIREMENTS.md,
/// "Dates"), and its time when one is kept.
String dateTimeText(AppLocalizations texts, RunHead head) {
  final time = head.time;
  return time == null
      ? head.date.format()
      : texts.runDateAndTime(head.date.format(), time.format());
}

/// The warning that [judgement] draws, when it is the one a closing records
/// for a run that the rules could not judge (`notJudgedAtClosing`, which
/// the closing records at an abort only: decision D36 (2)); null otherwise.
JudgedWarning? notJudgedAtClosingOf(RunJudgementView judgement) =>
    switch (judgement) {
      RunWarningAt(:final warning) || RunWarningAtLeast(:final warning)
          when warning.cause == WarningCause.notJudgedAtClosing =>
        warning,
      _ => null,
    };

/// The judgements recorded for a past run, one box each, in the order
/// given, as the record shows them: a warning at its level by its word,
/// its icon and its colour; "at least" its level, never as a decided level
/// (decision D37); "not judged" in a neutral box. The warning that says
/// that the checklist could not be judged when it was aborted
/// (`notJudgedAtClosing`, which has no limit and no answer: docs/HANDOFF.md,
/// "Kept for later from M3") is said in those words, at the level it was
/// recorded with, on an aborted run.
class RecordJudgements extends StatelessWidget {
  /// The boxes of [judgements] of a run in [state].
  const RecordJudgements({
    super.key,
    required this.judgements,
    required this.state,
  });

  /// What was recorded, in order.
  final List<RunJudgementView> judgements;

  /// The outcome of the run.
  final RunState state;

  @override
  Widget build(BuildContext context) {
    if (judgements.isEmpty) return const SizedBox.shrink();
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final judgement in judgements)
          switch (notJudgedAtClosingOf(judgement)) {
            final JudgedWarning warning when state == RunState.aborted => _box(
              context,
              _notJudgedText(texts, judgement, warning),
              warning.level,
            ),
            _ => () {
              final (text, level) = judgementBox(context, judgement);
              return _box(context, text, level);
            }(),
          },
      ],
    );
  }

  /// "Could not be judged when it was aborted", with the word of its level,
  /// or its "at least" with the questions that leave the level open.
  String _notJudgedText(
    AppLocalizations texts,
    RunJudgementView judgement,
    JudgedWarning warning,
  ) => switch (judgement) {
    RunWarningAtLeast(:final mayBeHigher) => texts.runWarningAtLeast(
      levelWord(texts, warning.level),
      [for (final why in mayBeHigher) whyText(texts, why)].join(', '),
      texts.historyNotJudgedAtAbort,
    ),
    _ => texts.warningLine(
      levelWord(texts, warning.level),
      texts.historyNotJudgedAtAbort,
    ),
  };

  Widget _box(BuildContext context, String text, WarningLevel? level) =>
      NoticeBox(
        text: text,
        style: level == null ? null : levelStyle(context, level),
        margin: const EdgeInsets.only(top: 8),
      );
}
