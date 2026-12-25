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
import '../../data/format/format_model.dart' show WarningLevel;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/run_closing_routes.dart';
import '../../navigation/routes/run_routes.dart';
import '../../platform/screen_awake/screen_awake.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/reading_view_model.dart';
import '../common/screen_bar.dart';
import '../common/write_outcome.dart';
import '../run/run_write_queue.dart' show RunsSource;
import 'abort_dialog.dart';
import 'closing_texts.dart';
import 'closing_view_model.dart';
import 'completed_screen.dart' show ClosingLines, closingLinesShownFor;

/// The final confirmation of a run (REQUIREMENTS.md, "Checklists", line
/// 171: "a big button that forces the question"; line 174: "When a
/// checklist has a critical warning, the final confirmation says so and
/// offers "Aborted / Do not dive" first."), as Arnaud's yes to Q24 of
/// docs/content/app-texts.md fixes it: the first touch of the big button
/// opens it; a second touch on the same big button completes. Map of M7,
/// E.2.
///
/// It reads the run through the runs repository and again on its changes.
/// Top to bottom: the title of the list and the unit; when a critical
/// warning will be recorded (`RunView.hasCriticalWarning`), a line that says
/// so with the word, the icon and the colour of the level; what stops the
/// completion (`RunView.blockers`), each with its place, a full-width
/// target that opens the run at its row; the warnings that the completion
/// would record, as the view gives them, each counted once (decision D65
/// (i)); the failed steps; the skipped steps, which include the optional
/// steps left unanswered (`RunView.skippedAtCompletion`) once nothing stops
/// the completion, and while something does, the steps marked as skipped
/// with a line that says when the others will be listed (decision D73
/// (f)); a line that says
/// that once completed it can no longer be changed; then the buttons:
/// normally the big button (TX4), then "Aborted / Do not dive" (TX7); with a
/// critical warning, TX7 first and prominent, the big button second, not
/// primary (rule R4.6 of docs/step-5/research/uiux.md). While something
/// stops the completion the big button is replaced by one sentence, and the
/// abort stays offered.
///
/// Back and the gesture of the system return to the list with nothing
/// recorded (rules R4.5, R4.8); never while a completion runs. No draft
/// notice: the confirmation is part of the running checklist (TX8, "Shown").
/// It keeps the screen of the phone on while the run is in progress and it
/// is drawn (decision D65 (g)).
class RunConfirmationScreen extends StatefulWidget {
  /// The final confirmation of the run [runId].
  const RunConfirmationScreen({
    super.key,
    required this.runId,
    required this.runs,
    this.awake = const ChannelScreenAwake(),
  });

  /// The run.
  final int runId;

  /// The runs repository.
  final RunsSource runs;

  /// The screen of the phone.
  final ScreenAwake awake;

  @override
  State<RunConfirmationScreen> createState() => _RunConfirmationScreenState();
}

class _RunConfirmationScreenState extends State<RunConfirmationScreen>
    with WidgetsBindingObserver {
  late final ClosingRunViewModel _model;
  late final AppLog _log = context.read<AppLog>();

  /// Whether a completion runs.
  bool _completing = false;

  /// The run was completed by this screen: its closing lines are shown here
  /// when another screen was put on top meanwhile.
  bool _completed = false;

  /// What stops the completion, as a refused completion gave it, until the
  /// next read of the run: the list is then the view's again.
  List<RunBlocker>? _refused;

  /// The rules could not judge the run at its completion, until the next
  /// read of the run.
  bool _notJudged = false;

  /// The state of the last read of the run: each read that ends gives a
  /// new one, which forgets [_refused] and [_notJudged], said of the run as
  /// it was (the review of task C, outcomes, "Should" 1: a refusal kept for
  /// the life of the page hid TX4 once nothing stopped the completion any
  /// more).
  ScreenState<RunRead>? _lastRead;

  /// The completion could not be saved.
  bool _notSaved = false;

  bool _keptOn = false;
  bool _onTop = true;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    _model = ClosingRunViewModel(
      runs: widget.runs,
      runId: widget.runId,
      day: context.read<AppDay>(),
      log: _log,
    )..addListener(_changed);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_model.start());
  }

  void _changed() {
    final state = _model.state;
    if (state is ScreenReady<RunRead> && !identical(state, _lastRead)) {
      _lastRead = state;
      _refused = null;
      _notJudged = false;
    }
    setState(() {});
    _applyAwake();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Drawn as the route on top or under a dialog of its own (the abort):
    // the phone keeps the screen on; covered by a page, it may sleep (the
    // rule of the run screen, decisions D65 (g), D62 (e)).
    final route = ModalRoute.of(context);
    _onTop = TickerMode.valuesOf(context).enabled && (route?.isActive ?? true);
    _applyAwake();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    _applyAwake();
  }

  void _applyAwake() {
    final head = switch (_model.state) {
      ScreenReady(data: RunOpened(:final view)) => view.head,
      ScreenReady(data: RunUnreadable(:final head)) => head,
      _ => null,
    };
    final wanted =
        !_completed &&
        head?.state == RunState.inProgress &&
        _onTop &&
        _foreground;
    if (wanted == _keptOn) return;
    _keptOn = wanted;
    unawaited(wanted ? widget.awake.keepOn() : widget.awake.release());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_keptOn) unawaited(widget.awake.release());
    _model
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  /// The second touch of the big button: completes the run once (default
  /// P10 of the plan: a double touch completes once).
  Future<void> _complete() async {
    if (_completing) return;
    setState(() {
      _completing = true;
      _notSaved = false;
    });
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final alerts = closingAlertsOf(context);
    final outcome = await runWrite(
      () async => (await widget.runs()).complete(widget.runId),
      log: _log,
      failure: 'A checklist could not be completed',
    );
    switch (outcome) {
      case WriteDone(value: RunCompleted()):
        await cancelTimerAlerts(alerts, _log);
        // On top: the screen of the two closing lines. Taken off while the
        // completion was written (`RunRoutes.openRun`, from the touch of an
        // alert, removes what is above the run screen): the run IS
        // completed, so that screen is shown all the same, through the
        // navigator, and the lines of REQUIREMENTS.md line 172 are never
        // lost (decision D67 (d); review of task C, outcomes, "Should" 2).
        final onTop = route?.isCurrent ?? false;
        final takenOff = !mounted || !(route?.isActive ?? false);
        if (navigator.mounted && (onTop || takenOff)) {
          unawaited(RunClosingRoutes.showCompleted(navigator, widget.runId));
          return;
        }
        if (!mounted) return;
        setState(() {
          _completing = false;
          _completed = true;
        });
        _applyAwake();
      case WriteDone(value: CompletionRefused(:final blockers)):
        _after(() => _refused = blockers);
      case WriteDone(value: CompletionNotJudged()):
        // Not completed: abort or cancel is the only way out (his answer
        // "b" to FU10 of docs/step-7/questions-for-arnaud.md, line 93).
        _after(() => _notJudged = true);
      case WriteDone(value: RunAlreadyClosed() || RunGone()):
        // Closed or cancelled meanwhile: the next read says which. The run
        // is no longer in progress: every alert of the timers goes, as the
        // abort does in that case (the big button leaves the alert of a
        // timer that reached its end until the run is closed: the review of
        // round K21b, S2).
        await cancelTimerAlerts(alerts, _log);
        _after(() {});
        unawaited(_model.reload());
      case WriteRefused() || WriteGone() || WriteFailed():
        _after(() => _notSaved = true);
    }
  }

  void _after(void Function() change) {
    if (!mounted) return;
    setState(() {
      _completing = false;
      change();
    });
  }

  void _abort(RunHead head) => unawaited(
    showAbortDialog(context, runId: widget.runId, unitId: head.unitId),
  );

  void _openRow(String stepKey) => unawaited(
    RunRoutes.openRun(context, widget.runId, focusStepKey: stepKey),
  );

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final state = _model.state;
    return PopScope(
      canPop: !_completing,
      child: Scaffold(
        appBar: ScreenBar(
          title: texts.closingConfirmTitle,
          titleKey: const Key('closingConfirmTitle'),
        ),
        // The list ends above the navigation bar of the system (the
        // application is drawn edge to edge): its last element is whole above
        // it (decision D72 (d)).
        body: SafeArea(
          child: _completed
              ? ClosingLines(
                  runId: widget.runId,
                  unitId: _unitOf(state),
                  linesShown: _linesShown(_lastRead),
                )
              : switch (state) {
                  ScreenGone() => _Ended(
                    text: texts.closingGone,
                    button: texts.closingGoHome,
                    onPressed: () =>
                        RunClosingRoutes.toHome(Navigator.of(context)),
                  ),
                  _ => ReadingBody<RunRead>(
                    state: state,
                    loading: texts.closingLoading,
                    readFailed: texts.closingReadFailed,
                    onRetry: () => unawaited(_model.retry()),
                    ready: (context, read) => switch (read) {
                      RunOpened(:final view)
                          when view.head.state == RunState.inProgress =>
                        _ConfirmationList(
                          view: view,
                          completing: _completing,
                          refused: _refused,
                          notJudged: _notJudged,
                          notSaved: _notSaved,
                          onComplete: () => unawaited(_complete()),
                          onAbort: () => _abort(view.head),
                          onRow: _openRow,
                        ),
                      RunOpened(:final view) => _closed(context, view.head),
                      // The abort, never a completion (his answer "b"
                      // to FU10 of docs/step-7/questions-for-arnaud.md,
                      // line 93).
                      RunUnreadable(:final head)
                          when head.state == RunState.inProgress =>
                        _Ended(
                          text: texts.closingUnreadable,
                          button: texts.closingAbortedOutcome,
                          buttonKey: const Key('closingAbortOpen'),
                          onPressed: () => _abort(head),
                        ),
                      RunUnreadable(:final head) => _closed(context, head),
                      RunGone() => _Ended(
                        text: texts.closingGone,
                        button: texts.closingGoHome,
                        onPressed: () =>
                            RunClosingRoutes.toHome(Navigator.of(context)),
                      ),
                    },
                  ),
                },
        ),
      ),
    );
  }

  /// The unit of the run as last read, or null.
  static int? _unitOf(ScreenState<RunRead> state) => switch (state) {
    ScreenReady(data: RunOpened(:final view)) => view.head.unitId,
    ScreenReady(data: RunUnreadable(:final head)) => head.unitId,
    _ => null,
  };

  /// Whether the closing lines are shown in place for the run of [read],
  /// the LAST READ of the run that succeeded ([_lastRead]), never the state
  /// of a read that failed since ([closingLinesShownFor]: not for a past
  /// checklist typed by hand, REQUIREMENTS.md line 172; the review 2 of
  /// round B of his answers of 2026-12-25, M3). A completion changes
  /// neither the date nor the origin of the run, and it needs a read first;
  /// with none, as before.
  static bool _linesShown(ScreenState<RunRead>? read) => switch (read) {
    ScreenReady(data: RunOpened(:final view)) => closingLinesShownFor(
      view.head,
    ),
    ScreenReady(data: RunUnreadable(:final head)) => closingLinesShownFor(head),
    _ => true,
  };

  /// A run closed meanwhile: said, with its outcome, and the way to its
  /// unit (the record is the history's).
  Widget _closed(BuildContext context, RunHead head) {
    final texts = AppLocalizations.of(context);
    return _Ended(
      text: texts.closingAlreadyClosed(outcomeWord(texts, head.state)),
      button: texts.closingGoToUnit,
      onPressed: () => unawaited(
        RunClosingRoutes.toUnit(Navigator.of(context), head.unitId),
      ),
    );
  }
}

/// A sentence and one button that goes on.
class _Ended extends StatelessWidget {
  const _Ended({
    required this.text,
    required this.button,
    required this.onPressed,
    this.buttonKey = const Key('closingGoOn'),
  });

  final String text;
  final String button;
  final VoidCallback onPressed;
  final Key buttonKey;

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
          ClosingButton(
            key: buttonKey,
            text: button,
            onPressed: onPressed,
            prominent: true,
            height: sizes.runScreenTouchTarget,
          ),
        ],
      ),
    );
  }
}

/// The content of the final confirmation of a run in progress.
class _ConfirmationList extends StatelessWidget {
  const _ConfirmationList({
    required this.view,
    required this.completing,
    required this.refused,
    required this.notJudged,
    required this.notSaved,
    required this.onComplete,
    required this.onAbort,
    required this.onRow,
  });

  final RunView view;
  final bool completing;
  final List<RunBlocker>? refused;
  final bool notJudged;
  final bool notSaved;
  final VoidCallback onComplete;
  final VoidCallback onAbort;
  final void Function(String stepKey) onRow;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = closingSizes(context);
    final theme = Theme.of(context);
    final critical = view.hasCriticalWarning;
    final blockers = refused ?? view.blockers;
    final placed = placedJudgements(view);
    final recorded = [
      for (final p in placed)
        if (p.judgement is! RunNotJudged) p,
    ];
    final notJudgedItems = [
      for (final p in placed)
        if (p.judgement is RunNotJudged) p,
    ];
    final failed = [
      for (final row in view.rows)
        if (row.step?.state == AnswerState.failed) row,
    ];
    // While something stops the completion, the view gives no step that a
    // completion would record as skipped (`RunView.skippedAtCompletion` is
    // empty): only the steps the diver marked as skipped are listed, and a
    // line says when the optional steps left unanswered will be (decision
    // D73 (f)).
    final blocked = blockers.isNotEmpty;
    final skippedKeys = blocked
        ? const <String>{}
        : view.skippedAtCompletion.toSet();
    final skipped = [
      for (final row in view.rows)
        if (row.step?.state == AnswerState.skipped ||
            skippedKeys.contains(row.key))
          row,
    ];
    final canComplete = blockers.isEmpty && !notJudged;
    final bigButton = ClosingButton(
      key: const Key('closingCompleteConfirm'),
      text: texts.closingQuestion,
      onPressed: completing ? null : onComplete,
      prominent: !critical,
      height: sizes.finalButtonMinimumHeight,
      busy: completing,
      busyText: texts.closingWorking,
    );
    final abortButton = ClosingButton(
      key: const Key('closingAbortOpen'),
      text: texts.closingAbortedOutcome,
      onPressed: completing ? null : onAbort,
      prominent: critical || !canComplete,
      height: sizes.runScreenTouchTarget,
    );
    return SingleChildScrollView(
      key: const Key('closingList'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              closingTitleOf(context, view.head),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 8),
          ClosingLine(texts.closingUnitLine(view.head.unitName)),
          if (critical)
            NoticeBox(
              key: const Key('closingCritical'),
              text: texts.warningLine(
                levelWord(texts, WarningLevel.critical),
                texts.closingHasCritical,
              ),
              style: levelStyle(context, WarningLevel.critical),
              margin: const EdgeInsets.only(top: 8),
            ),
          if (blockers.isNotEmpty) ...[
            ClosingHeading(texts.closingBlockersHeading),
            if (refused != null) ClosingLine(texts.closingRefused),
            for (final (i, blocker) in blockers.indexed)
              _BlockerTarget(
                key: ValueKey('closingBlocker.$i'),
                place: blockerPlace(context, view, blocker),
                what: blockerWhat(context, view, blocker),
                onTap: completing ? null : () => onRow(blocker.stepKey),
              ),
          ],
          ClosingHeading(texts.closingWarningsHeading),
          if (recorded.isEmpty) ClosingLine(texts.closingNone),
          ..._placedBoxes(context, view, recorded, 'closingWarning'),
          // What the rules could not judge is never recorded (a closing
          // records the warnings of the judgement only: run_closer.dart,
          // warningsAtClosing; docs/step-7/rules.md, 2.4.4): under a heading
          // of its own, never under the heading of what will be recorded
          // (review of task C, domain, "Should" 1).
          if (notJudgedItems.isNotEmpty) ...[
            ClosingHeading(texts.closingNotJudgedHeading),
            ..._placedBoxes(context, view, notJudgedItems, 'closingNotJudged'),
          ],
          ClosingHeading(texts.closingFailedHeading),
          if (failed.isEmpty) ClosingLine(texts.closingNone),
          for (final row in failed)
            ClosingLine(
              key: ValueKey('closingFailed.${row.key}'),
              stepPlace(context, view, row),
            ),
          ClosingHeading(texts.closingSkippedHeading),
          if (blocked)
            ClosingLine(
              key: const Key('closingSkippedOnceUnblocked'),
              texts.closingSkippedOnceUnblocked,
            )
          else ...[
            ClosingLine(texts.closingSkippedNote),
            if (skipped.isEmpty) ClosingLine(texts.closingNone),
          ],
          for (final row in skipped)
            ClosingLine(
              key: ValueKey('closingSkipped.${row.key}'),
              stepPlace(context, view, row),
            ),
          const SizedBox(height: 16),
          ClosingLine(texts.closingNoChangeAfter),
          if (notJudged)
            NoticeBox(
              text: texts.closingNotJudged,
              margin: const EdgeInsets.only(top: 8),
            ),
          if (notSaved) ClosingTrouble(texts.closingNotSaved),
          SizedBox(height: sizes.opposedActionSpacing),
          if (!canComplete) ...[
            if (blockers.isNotEmpty)
              ClosingLine(
                key: const Key('closingBlockersSentence'),
                texts.closingBlockersSentence,
              ),
            SizedBox(height: sizes.opposedActionSpacing),
            abortButton,
          ] else if (critical) ...[
            abortButton,
            SizedBox(height: sizes.opposedActionSpacing),
            bigButton,
          ] else ...[
            bigButton,
            SizedBox(height: sizes.opposedActionSpacing),
            abortButton,
          ],
        ],
      ),
    );
  }
}

/// The boxes of [placed], each under the place of its row when it is not
/// the place of the box before; keys `<prefix>.<index>`.
List<Widget> _placedBoxes(
  BuildContext context,
  RunView view,
  List<PlacedJudgement> placed,
  String prefix,
) {
  final texts = AppLocalizations.of(context);
  final style = closingTextStyle(context);
  return [
    for (final (i, judged) in placed.indexed) ...[
      if (i == 0 || placed[i - 1].row != judged.row)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(switch (judged.row) {
            final RunRowView row => stepPlace(context, view, row),
            null => texts.closingWholeChecklist,
          }, style: style),
        ),
      Builder(
        builder: (context) {
          final (text, level) = placedBox(context, judged);
          return NoticeBox(
            key: ValueKey('$prefix.$i'),
            text: text,
            style: level == null ? null : levelStyle(context, level),
            margin: const EdgeInsets.only(top: 8),
          );
        },
      ),
    ],
  ];
}

/// One thing that stops the completion, with its place: a full-width
/// target that opens the run at its row (rule R5.20 of
/// docs/step-5/research/uiux.md), read as one node.
class _BlockerTarget extends StatelessWidget {
  const _BlockerTarget({
    super.key,
    required this.place,
    required this.what,
    required this.onTap,
  });

  final String place;
  final String what;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = closingTextStyle(context);
    final sizes = closingSizes(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          // What a touch does (the review of task C, design, "Should" 2).
          hint: AppLocalizations.of(context).closingBlockerHint,
          child: Material(
            color: theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(8),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: sizes.runScreenTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(place, style: style),
                            const SizedBox(height: 4),
                            Text(what, style: style),
                          ],
                        ),
                      ),
                      ExcludeSemantics(
                        child: Icon(
                          Icons.chevron_right,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
