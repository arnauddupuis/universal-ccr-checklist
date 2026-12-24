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
import 'package:provider/provider.dart';

import '../../core/log/app_log.dart';
import '../../data/format/format_model.dart' show WarningLevel;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../../widgets/date_field/field_message_line.dart';
import '../common/localized_text.dart';
import '../common/timer_alerts.dart';
import '../run/run_rows.dart' show rowText, stepNumber;
import '../run/run_texts.dart' show judgementBox, listText, notJudgedText;
import '../run/run_write_queue.dart' show RunsSource;

/// What the closing screens of a run share (task C of the trip build:
/// docs/step-7/reviews/m5/map-m7.md, W4 and E): the words of an outcome, a
/// step named by its number and its text, a blocker with its place, the
/// warnings of a view counted once, and the way to the alerts and to the
/// runs repository. Nothing here judges: every level, limit and question
/// comes from the view of the run (lib/data/repositories/run_view.dart).

/// The runs repository of the diver's data, as every closing screen reaches
/// it (`DiverData.runs`, lib/startup/application_data.dart).
RunsSource closingRunsOf(BuildContext context) =>
    context.read<DiverData>().runs;

/// The alerts of the end of a timer that the frame provides (lib/app.dart);
/// none ([NoTimerAlerts]) where no frame provides them.
TimerAlerts closingAlertsOf(BuildContext context) =>
    context.read<TimerAlerts?>() ?? NoTimerAlerts();

/// Takes off every alert of every timer (`TimerAlerts.cancelAll`: "at the
/// closing of a run (complete, abort, cancel)"), so that a timer of the run
/// closed never alerts, and an old alert never opens the next run, which
/// may take the same identifier (decision D65 (d)). A failure of the phone
/// is logged by its type and never stops the closing.
Future<void> cancelTimerAlerts(TimerAlerts alerts, AppLog log) async {
  try {
    await alerts.cancelAll();
  } on Object catch (error, stackTrace) {
    log.log(
      LogLevel.error,
      'The alerts of the timers could not be taken off',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Takes off the alerts of the timers that a closing stopped before their
/// end when one of its saves failed ([stoppedSlots],
/// `RunTimersNotSaved.stoppedSlots`), one by one (`TimerAlerts.cancel`, as
/// the Stop of a timer does once its time held is saved): those timers are
/// stopped, their time held saved, and a timer stopped never alerts; a timer
/// whose save failed still runs and keeps its alert, and so does a timer
/// that reached its end (round K21; the corrections review of the texts
/// wave, S6; round K21b, the review of round K21, S1). A failure of the
/// phone is logged by its type, and the next slot is still asked.
Future<void> cancelStoppedTimerAlerts(
  TimerAlerts alerts,
  Set<int> stoppedSlots,
  AppLog log,
) async {
  for (final slot in stoppedSlots.toList()..sort()) {
    try {
      await alerts.cancel(slot);
    } on Object catch (error, stackTrace) {
      log.log(
        LogLevel.error,
        'The alert of a stopped timer could not be taken off',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

/// The name of the outcome of a closed run: "Completed", or "Aborted / Do
/// not dive" (TX7).
String outcomeWord(AppLocalizations texts, RunState state) => switch (state) {
  RunState.completed => texts.closingCompletedOutcome,
  RunState.aborted => texts.closingAbortedOutcome,
  // Not a closed run: the closing screens ask the outcome of a closed run
  // only, and say "not completed" for a run in progress.
  RunState.inProgress => texts.closingNotCompleted,
};

/// The title of the list of [head], from the run's own frozen copy.
String closingTitleOf(BuildContext context, RunHead head) =>
    switch (head.listTitle) {
      final Decided<LocalizedText> title => listText(
        context,
        title,
        head.listLanguage,
      ),
      null => AppLocalizations.of(context).runTitle,
    };

/// [row] named as the diver reads it on the list: "Step `number`: `text`",
/// or its text alone for a row with no number (a header).
String stepPlace(BuildContext context, RunView view, RunRowView row) {
  final text = rowText(context, view, row);
  if (row.number == null) return text;
  return AppLocalizations.of(context).closingStepLine(stepNumber(row), text);
}

/// The row [key] of [view], or null.
RunRowView? rowOfView(RunView view, String key) {
  for (final row in view.rows) {
    if (row.key == key) return row;
  }
  return null;
}

/// The label of the value or of the worksheet column [valueKey] of [row],
/// in words; null when it has none.
String? valueLabel(
  BuildContext context,
  RunView view,
  RunRowView row,
  String valueKey,
) {
  final language = view.head.listLanguage;
  String? named(Decided<LocalizedText?>? label) => switch (label) {
    Known(value: final LocalizedText text) => inLanguage(
      context,
      text,
      language,
    ),
    Undecided(:final question) => AppLocalizations.of(
      context,
    ).runNotDecidedYet(question),
    Known() || null => null,
  };
  for (final value in row.values) {
    if (value.valueKey == valueKey) return named(value.label);
  }
  for (final sheet in row.worksheets) {
    for (final column in sheet.columns) {
      if (column.columnId == valueKey) return named(column.label);
    }
  }
  return null;
}

/// What [blocker] says is missing, in words.
String blockerWhat(BuildContext context, RunView view, RunBlocker blocker) {
  final texts = AppLocalizations.of(context);
  switch (blocker.kind) {
    case RunBlockerKind.stepNotAnswered:
      return texts.closingBlockerNotAnswered;
    case RunBlockerKind.stepSkipped:
      return texts.closingBlockerSkipped;
    case RunBlockerKind.notDecided:
      // The contract gives the question with every blocker of this kind; a
      // blocker without one is named by its row, never by a guess.
      final why = blocker.notDecided ?? WaitsFor(blocker.stepKey);
      return texts.closingBlockerNotDecided(notJudgedText(texts, why));
    case RunBlockerKind.valueMissing:
      final row = rowOfView(view, blocker.stepKey);
      final key = blocker.valueKey;
      final label = row == null || key == null
          ? null
          : valueLabel(context, view, row, key);
      final position = blocker.position;
      return switch ((position, label)) {
        (final int p, final String l) => texts.closingBlockerMissingCell(p, l),
        (final int p, null) => texts.closingBlockerMissingCellNoLabel(p),
        (null, final String l) => texts.closingBlockerMissing(l),
        (null, null) => texts.closingBlockerMissingNoLabel,
      };
  }
}

/// The place of [blocker]: its step by its number and its text.
String blockerPlace(BuildContext context, RunView view, RunBlocker blocker) {
  final row = rowOfView(view, blocker.stepKey);
  return row == null ? blocker.stepKey : stepPlace(context, view, row);
}

/// One judgement of a view at its place: the row, or null for the run as a
/// whole; the position of the cell it is about, or null.
typedef PlacedJudgement = ({
  RunRowView? row,
  int? position,
  RunJudgementView judgement,
});

/// Every judgement of [view], each ONCE, at its place, in the order of the
/// list: what the run as a whole holds first, then each row: the row
/// itself, its timer, its values, and the cells of a worksheet that THIS
/// row fills. The whole worksheet is in the view at each row that fills it,
/// with the same judgements at both (decision D65 (i)): only the slots whose
/// `atThisRow` is true are read, so a judgement of the worksheet is counted
/// once, as the closing records it once.
List<PlacedJudgement> placedJudgements(RunView view) => [
  for (final j in view.unplaced) (row: null, position: null, judgement: j),
  for (final row in view.rows) ...[
    for (final j in row.judgements) (row: row, position: null, judgement: j),
    for (final j in row.timed?.judgements ?? const <RunJudgementView>[])
      (row: row, position: null, judgement: j),
    for (final value in row.values)
      for (final slot in value.slots)
        for (final j in slot.judgements)
          (row: row, position: slot.position?.position, judgement: j),
    for (final sheet in row.worksheets)
      for (final line in sheet.lines)
        for (final cell in line.cells)
          if (cell case RunWorksheetTyped(:final slot, atThisRow: true))
            for (final j in slot.judgements)
              (
                row: row,
                position: (slot.position ?? line.position).position,
                judgement: j,
              ),
  ],
];

/// The text and the level of [placed], as the run screen words it, with
/// the cell it is about.
(String, WarningLevel?) placedBox(
  BuildContext context,
  PlacedJudgement placed,
) {
  final (text, level) = judgementBox(context, placed.judgement);
  final position = placed.position;
  return (
    position == null
        ? text
        : AppLocalizations.of(context).closingAtCell(position, text),
    level,
  );
}

/// The style of the text of the closing screens: `bodyLarge` in the colour
/// of the text, which holds 7:1 on the surface (rule R2.2 of
/// docs/step-5/research/uiux.md).
TextStyle? closingTextStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyLarge?.copyWith(
    color: theme.colorScheme.onSurface,
  );
}

/// A heading of a closing screen, for the screen reader too.
class ClosingHeading extends StatelessWidget {
  /// The heading [text].
  const ClosingHeading(this.text, {super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Says [text] in ONE short line on the screen that follows a closing (the
/// screen of the unit after an abort, the home screen after a cancel:
/// decision D76 (d); docs/step-7/trip-device-pictures.md, point 11: that
/// screen appeared with nothing that said what had happened). The
/// application has no short notice of its own (the screens of M4 say
/// nothing once a save is done), so it is a SnackBar of the messenger of
/// the application, which every screen shares: in the neutral colours of
/// the theme, gone by itself after a few seconds, and read once by a screen
/// reader (a live region). Nothing is said after a completion: it has its
/// own screen.
///
/// It FLOATS above the navigation bar, with a margin, at the width of the
/// content of the screens ([closingNoticeMargin]), and a touch on it sends it
/// away (decision D80 (b)): drawn at the bottom of the screen, on a device it
/// covered the last button of the screen of the unit for about four seconds
/// and took its touches (docs/step-7/trip-release-package-4.md, "WHAT STILL
/// LOOKS WRONG", 3; pictures 34 and 37 of
/// docs/step-7/trip-device-run/pictures-d16346a/). The touch is not a second
/// thing for a screen reader to hear: it reads the line once, and dismisses
/// it by its own gesture.
void showClosingNotice(ScaffoldMessengerState? messenger, String text) {
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        key: const Key('closingNotice'),
        behavior: SnackBarBehavior.floating,
        margin: closingNoticeMargin,
        // The padding is drawn inside the area that takes the touch, so
        // that a touch anywhere on the line sends it away.
        padding: EdgeInsets.zero,
        content: Builder(
          builder: (context) => GestureDetector(
            key: const Key('closingNoticeTouch'),
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(text),
            ),
          ),
        ),
      ),
    );
}

/// Around the line of [showClosingNotice]: the 16 on each side of the
/// content of the screens (the margin of their buttons and of their boxes,
/// `WideButton`, `NoticeBox`), and 16 above the navigation bar.
const EdgeInsets closingNoticeMargin = EdgeInsets.fromLTRB(16, 8, 16, 16);

/// A line of a closing screen, in the colour of the text.
class ClosingLine extends StatelessWidget {
  /// Says [text].
  const ClosingLine(this.text, {super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: closingTextStyle(context)),
  );
}

/// One neutral line of what went wrong in place (decision D56 (c): never in
/// red).
class ClosingTrouble extends StatelessWidget {
  /// Says [text].
  const ClosingTrouble(this.text, {super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: FieldMessageLine(text: text),
  );
}

/// The sizes of the closing screens, from the theme.
FieldSizes closingSizes(BuildContext context) =>
    Theme.of(context).extension<FieldSizes>()!;

/// A full-width button of a closing screen: [prominent] in the filled
/// style, else outlined; at least [height] high; [busy] shows that its
/// action runs, with [busyText].
class ClosingButton extends StatelessWidget {
  /// A button that says [text] and calls [onPressed] (null: disabled).
  /// While [busy], it is drawn in its normal colours and a touch does
  /// nothing.
  const ClosingButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.prominent,
    required this.height,
    this.busy = false,
    this.busyText,
  });

  /// What it says.
  final String text;

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// Whether it is the prominent action.
  final bool prominent;

  /// Its least height.
  final double height;

  /// Whether its action runs.
  final bool busy;

  /// What it says while its action runs.
  final String? busyText;

  /// The radius of the corners of a closing button: no larger than the
  /// padding around its text (12 above and under it, 16 beside it), so that
  /// no line of the text reaches past a corner.
  static const double cornerRadius = 12;

  /// The action of a button whose action runs: none.
  static void _nothing() {}

  @override
  Widget build(BuildContext context) {
    final size = Size.fromHeight(height);
    // The words and what is shown while the action runs take the same
    // place, the larger of the two, whichever is shown (only the one shown
    // is drawn, found and read). Back from the final confirmation, the end
    // of the list of the run had moved by 24 px: the big button showed
    // "Working…" while the confirmation was on top, shorter than its
    // question, so the list got shorter and its place at the end was cut
    // to the new end; it did not move back when the question came back
    // (decision D80 (h); docs/step-7/reviews/m5/round-k6-report.md, letter
    // (a), "Observed").
    final label = IndexedStack(
      index: busy ? 1 : 0,
      alignment: Alignment.center,
      children: [
        Text(text, textAlign: TextAlign.center),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 24,
              // In the colour of the text of the button: the button keeps
              // its normal colours while its action runs. Not built while
              // it is hidden: it would turn for nothing.
              child: busy
                  ? Builder(
                      builder: (context) => CircularProgressIndicator(
                        strokeWidth: 3,
                        color: DefaultTextStyle.of(context).style.color,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(busyText ?? text, textAlign: TextAlign.center),
            ),
          ],
        ),
      ],
    );
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    // A rectangle with rounded corners, not the pill of Material: the
    // rounded ends of a pill grow with the height of the button, and at
    // 200% the first line of its text spilled past them (decision D72 (e)).
    // A corner no larger than the padding keeps every line inside it.
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(cornerRadius)),
    );
    final textStyle = Theme.of(context).textTheme.titleMedium;
    // While its action runs, the button keeps its normal colours, so that
    // "Saving..." holds 7:1 (the disabled colours fell to 2.25, and near 1 in
    // the high-contrast themes: the review of task C, design, "Should" 3); a
    // touch then does nothing, and nothing is sent twice.
    final VoidCallback? pressed = busy ? _nothing : onPressed;
    return prominent
        ? FilledButton(
            onPressed: pressed,
            style: FilledButton.styleFrom(
              minimumSize: size,
              padding: padding,
              textStyle: textStyle,
              shape: shape,
            ),
            child: label,
          )
        : OutlinedButton(
            onPressed: pressed,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: padding,
              textStyle: textStyle,
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              shape: shape,
            ),
            child: label,
          );
  }
}
