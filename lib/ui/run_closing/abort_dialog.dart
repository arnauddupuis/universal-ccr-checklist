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

import '../../core/log/app_log.dart';
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/routes/run_closing_routes.dart';
import '../common/write_outcome.dart';
import '../run/run_write_queue.dart' show RunsSource;
import '../run/run_fields.dart' show runFieldDecoration;
import '../run/run_join.dart' show RunTimersNotSaved;
import 'closing_texts.dart';
import 'complete_button.dart' show BeforeClosing, runningTimerRows;

/// Opens the second confirmation of an abort of the run [runId] of the unit
/// [unitId] (REQUIREMENTS.md, "Checklists": "The diver can abort at any
/// moment. A second confirmation is a must have, to avoid aborting by
/// mistake, and a reason can be given (optional)."). The control in the bar
/// (TX14) and the button "Aborted / Do not dive" of the final confirmation
/// (TX7) open the SAME dialog (Arnaud's answer Q23; whether it is the same
/// whole is Q26, open). [beforeClosing] is what the run screen does before
/// an abort (the timers stopped and saved); null from the final
/// confirmation, whose big button already called it.
Future<void> showAbortDialog(
  BuildContext context, {
  required int runId,
  required int unitId,
  BeforeClosing? beforeClosing,
}) => showDialog<void>(
  context: context,
  // A touch outside aborts nothing and keeps what is typed (rule R4.5 of
  // docs/step-5/research/uiux.md).
  barrierDismissible: false,
  builder: (_) =>
      AbortDialog(runId: runId, unitId: unitId, beforeClosing: beforeClosing),
);

/// The second confirmation of an abort: its title (TX15), its line (TX16),
/// the field of the reason (TX17, optional), then "Abort / Do not dive"
/// (TX18) and "Back to the checklist" (TX19) on separate full-width rows,
/// the space of two opposed actions apart (rule R1.5).
///
/// On TX18, in order: [beforeClosing] when given (the timers stopped after
/// the second confirmation, decision D61 (h)); when it stopped a timer that
/// ran, the alerts of the timers taken off at once (a timer stopped never
/// alerts); then the abort, with the reason when one is typed; once it is
/// written, the alerts of the timers taken off (as after a cancel). A failed
/// abort says "Could not be saved. Nothing changed." (TX607) only when
/// nothing was stopped: when [beforeClosing] stopped a timer that ran, it
/// says that the checklist is not aborted and that the timers are stopped,
/// their time saved, which is what the diver finds back on the checklist
/// (the review of the texts wave, domain:outcome, item 1). An abort is
/// never refused for its reason (docs/HANDOFF.md, "Kept for later from
/// M2"): when the reason typed could not be stored, the run IS aborted and
/// the dialog says both. Then the screen of the unit, with one short line
/// that says that the checklist is aborted and kept in the past checklists
/// (decision D76 (d); REQUIREMENTS.md, line 173: "An aborted checklist is
/// kept in the history and is immutable like a completed one."); not the
/// two closing lines (the same line: "The two lines above are not shown
/// after an abort."). The steps not answered stay as they are
/// (decision D61 (g)): nothing is asked about them.
///
/// The done key of the keyboard aborts nothing. A screen put on top of the
/// dialog (a touch on a notification, decision D62 (e)) leaves it as it is:
/// what is typed, and the outcome of the abort that runs, which it then
/// says in place. `RunRoutes.openRun` removes it with what is above the
/// run screen (decision D66 (b)): nothing was written before TX18.
class AbortDialog extends StatefulWidget {
  /// The dialog of the run [runId] of the unit [unitId].
  const AbortDialog({
    super.key,
    required this.runId,
    required this.unitId,
    this.beforeClosing,
  });

  /// The run.
  final int runId;

  /// Its unit, where the diver goes once it is aborted.
  final int unitId;

  /// What the run screen does before an abort, or null.
  final BeforeClosing? beforeClosing;

  @override
  State<AbortDialog> createState() => _AbortDialogState();
}

/// Where a closing that ended sends the diver.
enum _Then { unit, home }

class _AbortDialogState extends State<AbortDialog> {
  final TextEditingController _reason = TextEditingController();
  late final RunsSource _runs = closingRunsOf(context);
  late final AppLog _log = context.read<AppLog>();

  bool _busy = false;
  String? _trouble;

  /// Once the abort ended: what is said, and where the diver goes.
  (String, _Then)? _ended;

  /// Whether this dialog aborted the run: the screen that follows says so.
  bool _aborted = false;

  /// Whether a touch of this dialog stopped timers that ran: a failed abort
  /// then says so, at that touch and at every touch after it.
  bool _timersStopped = false;

  static const String _failure = 'A checklist could not be aborted';

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _abort() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _trouble = null;
    });
    final texts = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final route = ModalRoute.of(context);
    final alerts = closingAlertsOf(context);
    final before = widget.beforeClosing;
    // Whether the alerts were taken off at this touch.
    var alertsOff = false;
    if (before != null) {
      // Whether a timer runs, read before [before] stops it: when the abort
      // then fails, the dialog says that the timers were stopped (the review
      // of the texts wave, domain:outcome, item 1). A read that fails counts
      // as one that runs: the words said then hold also when none ran.
      final stops = await _timersRun();
      try {
        await before();
      } on RunTimersNotSaved {
        _fail(texts.closingTimersNotSaved);
        return;
      } on Object catch (error, stackTrace) {
        _log.log(
          LogLevel.error,
          _failure,
          error: error,
          stackTrace: stackTrace,
        );
        _fail(_notSaved(texts));
        return;
      }
      if (stops) {
        // The timers are stopped and saved: their alerts go now, so that a
        // timer stopped never alerts (as `CompleteButton` does), also when
        // the abort then fails.
        _timersStopped = true;
        await cancelTimerAlerts(alerts, _log);
        alertsOff = true;
      }
    }
    final typed = _reason.text;
    final reason = typed.trim().isEmpty ? null : typed;
    final outcome = await runWrite(
      () async => (await _runs()).abort(widget.runId, reason: reason),
      log: _log,
      failure: _failure,
    );
    final (String, _Then)? ended = switch (outcome) {
      WriteDone(value: RunAborted(:final reasonKept))
          when reason != null && !reasonKept =>
        (texts.closingAbortedReasonNotKept, _Then.unit),
      WriteDone(value: RunAborted()) => (texts.closingAborted, _Then.unit),
      WriteDone(value: RunAlreadyClosed(:final state)) => (
        texts.closingAlreadyClosed(outcomeWord(texts, state)),
        _Then.unit,
      ),
      WriteDone(value: RunGone()) => (texts.closingGone, _Then.home),
      WriteRefused() || WriteGone() || WriteFailed() => null,
    };
    if (ended == null) {
      _fail(_notSaved(texts));
      return;
    }
    // The abort is written (or the run was closed or gone meanwhile): every
    // alert of the timers goes, as after a cancel.
    if (!alertsOff) await cancelTimerAlerts(alerts, _log);
    _aborted = switch (outcome) {
      WriteDone(value: RunAborted()) => true,
      _ => false,
    };
    // Aborted as asked, on top: the screen of the unit at once. A reason not
    // kept, a run closed or gone meanwhile, or a screen put on top: said
    // here first, with the way on.
    final plain = switch (outcome) {
      WriteDone(value: RunAborted(:final reasonKept)) =>
        reason == null || reasonKept,
      _ => false,
    };
    if (plain && (route?.isCurrent ?? false) && navigator.mounted) {
      unawaited(RunClosingRoutes.toUnit(navigator, widget.unitId));
      showClosingNotice(messenger, texts.closingAbortedNotice);
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ended = ended;
    });
  }

  /// Whether a timer of the run runs now (`runningTimerRows`: started, with
  /// no time held), so that `beforeClosing` will stop it. True when the run
  /// could not be read (logged): the dialog then never says "Nothing
  /// changed" after a failed abort. False for a run that is unreadable or
  /// gone, whose timers `beforeClosing` does not touch.
  Future<bool> _timersRun() async {
    try {
      return switch (await (await _runs()).run(widget.runId)) {
        RunOpened(:final view) => runningTimerRows(view).isNotEmpty,
        RunUnreadable() || RunGone() => false,
      };
    } on Object catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        'A checklist could not be read before its abort',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  /// What a failed abort says: that nothing changed, or, once this dialog
  /// stopped the timers that ran, that they are stopped.
  String _notSaved(AppLocalizations texts) => _timersStopped
      ? texts.closingNotSavedTimersStopped
      : texts.closingNotSaved;

  void _fail(String text) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _trouble = text;
    });
  }

  void _goOn(_Then then) {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final texts = AppLocalizations.of(context);
    switch (then) {
      case _Then.unit:
        unawaited(RunClosingRoutes.toUnit(navigator, widget.unitId));
      case _Then.home:
        RunClosingRoutes.toHome(navigator);
    }
    if (_aborted) showClosingNotice(messenger, texts.closingAbortedNotice);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = closingSizes(context);
    final theme = Theme.of(context);
    final ended = _ended;
    final trouble = _trouble;
    return PopScope(
      // Back goes back to the checklist, never while the abort runs.
      canPop: !_busy,
      child: Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  texts.closingAbortTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (ended case (final said, final then)) ...[
                ClosingLine(said),
                SizedBox(height: sizes.opposedActionSpacing),
                ClosingButton(
                  key: const Key('closingAbortGoOn'),
                  text: then == _Then.unit
                      ? texts.closingGoToUnit
                      : texts.closingGoHome,
                  onPressed: () => _goOn(then),
                  prominent: true,
                  height: sizes.runScreenTouchTarget,
                ),
              ] else ...[
                ClosingLine(texts.closingAbortLine),
                const SizedBox(height: 8),
                // The field is read with its name, TX17: the decoration of
                // the fields of a run leaves its label out of what is read,
                // as each field of a run is named around it (RunTextField;
                // the review of task C, design, "Should" 1).
                Semantics(
                  label: texts.closingAbortReason,
                  textField: true,
                  child: TextField(
                    key: const Key('closingAbortReason'),
                    controller: _reason,
                    enabled: !_busy,
                    minLines: 1,
                    maxLines: 4,
                    // The done key closes the keyboard and aborts nothing
                    // (rule R4.5 of docs/step-5/research/uiux.md).
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) {},
                    style: closingTextStyle(context),
                    decoration: runFieldDecoration(
                      context,
                      label: texts.closingAbortReason,
                    ),
                  ),
                ),
                if (trouble != null) ClosingTrouble(trouble),
                SizedBox(height: sizes.opposedActionSpacing),
                ClosingButton(
                  key: const Key('closingAbortConfirm'),
                  text: texts.closingAbortConfirm,
                  onPressed: _busy ? null : () => unawaited(_abort()),
                  prominent: true,
                  height: sizes.runScreenTouchTarget,
                  busy: _busy,
                  busyText: texts.closingWorking,
                ),
                SizedBox(height: sizes.opposedActionSpacing),
                ClosingButton(
                  key: const Key('closingAbortBack'),
                  text: texts.closingAbortBack,
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  prominent: false,
                  height: sizes.runScreenTouchTarget,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
