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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../core/time/clock.dart';
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/run_closing_routes.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../reminder_lists/reminder_list_entries.dart'
    show RemindersAfterCompletion;
import '../run/run_write_queue.dart' show RunsSource;
import 'closing_texts.dart';
import 'closing_view_model.dart';

/// The screen after a completion (map of M7, E.5; rule R5.22 of
/// docs/step-5/research/uiux.md: "after confirmation a distinct
/// "completed" screen is shown"): the two closing lines, TX5 and TX6,
/// large, in the normal colour of the text (REQUIREMENTS.md, line 172:
/// "When the checklist is validated, we show these 2 lines, for every
/// CCR"), then "Done", which goes to the screen of the unit. It is alone
/// above the home screen: back never returns to the run.
///
/// The lines are shown only for a run that its read says COMPLETED: never
/// after an abort (REQUIREMENTS.md, line 173: "The two lines above are not
/// shown after an abort."), and not for a past checklist typed by hand
/// ([closingLinesShownFor]; REQUIREMENTS.md, line 172: "They are not shown
/// when a scanned sheet or a past checklist typed by hand is validated: it
/// is a past sheet.").
///
/// Under the lines, the reminder lists that follow the completed list, in
/// place ([RemindersAfterCompletion]; REQUIREMENTS.md, line 100: "It is
/// shown after the checklist is completed"), whose timer reads [now].
class RunCompletedScreen extends StatefulWidget {
  /// The screen after the completion of the run [runId].
  const RunCompletedScreen({
    super.key,
    required this.runId,
    required this.runs,
    this.now = systemNow,
  });

  /// The run.
  final int runId;

  /// The runs repository.
  final RunsSource runs;

  /// The clock of the timer of the reminder lists.
  final Now now;

  @override
  State<RunCompletedScreen> createState() => _RunCompletedScreenState();
}

class _RunCompletedScreenState extends State<RunCompletedScreen> {
  late final ClosingRunViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = ClosingRunViewModel(
      runs: widget.runs,
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: context.read<AppLog>(),
    )..addListener(_changed);
    unawaited(_model.start());
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _model
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final state = _model.state;
    return Scaffold(
      appBar: ScreenBar(
        title: texts.closingCompletedTitle,
        titleKey: const Key('closingCompletedTitle'),
      ),
      body: switch (state) {
        ScreenGone() => _NotCompleted(text: texts.closingGone, unitId: null),
        _ => ReadingBody<RunRead>(
          state: state,
          loading: texts.closingLoading,
          readFailed: texts.closingReadFailed,
          onRetry: () => unawaited(_model.retry()),
          ready: (context, read) {
            final head = switch (read) {
              RunOpened(:final view) => view.head,
              RunUnreadable(:final head) => head,
              RunGone() => null,
            };
            if (head == null) {
              return _NotCompleted(text: texts.closingGone, unitId: null);
            }
            return head.state == RunState.completed
                ? ClosingLines(
                    runId: widget.runId,
                    unitId: head.unitId,
                    now: widget.now,
                    linesShown: closingLinesShownFor(head),
                  )
                : _NotCompleted(
                    text: texts.closingNotCompleted,
                    unitId: head.unitId,
                  );
          },
        ),
      },
    );
  }
}

/// Whether the two closing lines, TX5 and TX6, are shown when the run of
/// [head] is validated. REQUIREMENTS.md, line 172: "They are not shown
/// when a scanned sheet or a past checklist typed by hand is validated: it
/// is a past sheet." A past checklist typed by hand is a run whose date is
/// an earlier day than the day it was started (his answer "a" to FU8 of
/// docs/step-7/questions-for-arnaud.md, line 85, and decision D131 (c); the
/// layer decides it at each save of the date, `RunOrigin.ofRunInProgress`):
/// not shown for it. A run whose date is not an earlier day shows them,
/// also when it was started one evening and completed the next morning. A
/// scanned sheet is not built (milestone M9, with the exception of line
/// 172 for a list dated the same day as the scan): nothing is decided for
/// it here.
bool closingLinesShownFor(RunHead head) =>
    head.howEntered != HowEntered.typedByHand;

/// The two closing lines, TX5 and TX6, large, in the normal colour of the
/// text (unless [linesShown] is false: a past checklist typed by hand,
/// [closingLinesShownFor]), then the reminder lists that follow the
/// completed list, shown in place with their timer ([RemindersAfterCompletion]; nothing when none
/// follows it), then "Done", which goes to the screen of the unit [unitId]
/// (the home screen when it is not known).
class ClosingLines extends StatelessWidget {
  /// The lines after the completion of the run [runId] of [unitId]; the
  /// timer of the reminder lists reads [now].
  const ClosingLines({
    super.key,
    required this.runId,
    required this.unitId,
    this.now = systemNow,
    this.linesShown = true,
  });

  /// The run.
  final int runId;

  /// Its unit, or null when it is not known.
  final int? unitId;

  /// The clock of the timer of the reminder lists.
  final Now now;

  /// Whether TX5 and TX6 are shown ([closingLinesShownFor]). The reminder
  /// lists that follow are shown either way: whether they are shown after
  /// a past checklist typed by hand is follow-up FU18 (b) of
  /// docs/step-7/questions-for-arnaud.md, not answered, so they stay as
  /// they were.
  final bool linesShown;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes = closingSizes(context);
    final large = theme.textTheme.headlineMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (linesShown) ...[
            Text(
              texts.closingBubbleCheck,
              key: const Key('closingBubbleCheck'),
              style: large,
            ),
            const SizedBox(height: 24),
            Text(
              texts.closingKnowYourPo2,
              key: const Key('closingKnowYourPo2'),
              style: large,
            ),
          ],
          // The reminder lists that follow the completed list, in place,
          // under the closing lines; nothing when none follows it.
          RemindersAfterCompletion(runId: runId, now: now),
          const SizedBox(height: 48),
          _DoneButton(unitId: unitId, height: sizes.runScreenTouchTarget),
        ],
      ),
    );
  }
}

/// "Done": the screen of the unit, or the home screen.
class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.unitId, required this.height});

  final int? unitId;
  final double height;

  @override
  Widget build(BuildContext context) => ClosingButton(
    key: const Key('closingDone'),
    text: AppLocalizations.of(context).closingDone,
    onPressed: () {
      final navigator = Navigator.of(context);
      final unit = unitId;
      if (unit == null) {
        RunClosingRoutes.toHome(navigator);
      } else {
        unawaited(RunClosingRoutes.toUnit(navigator, unit));
      }
    },
    prominent: true,
    height: height,
  );
}

/// A run that is not completed: said, with no closing line, and "Done".
class _NotCompleted extends StatelessWidget {
  const _NotCompleted({required this.text, required this.unitId});

  final String text;
  final int? unitId;

  @override
  Widget build(BuildContext context) {
    final sizes = closingSizes(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClosingLine(text),
          SizedBox(height: sizes.opposedActionSpacing),
          _DoneButton(unitId: unitId, height: sizes.runScreenTouchTarget),
        ],
      ),
    );
  }
}
