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
/// confirmation, whose big button already called it. [beforeAbort], when
/// given with it, is called in its place (see [AbortDialog.beforeAbort]).
Future<void> showAbortDialog(
  BuildContext context, {
  required int runId,
  required int unitId,
  BeforeClosing? beforeClosing,
  BeforeAbort? beforeAbort,
}) => showDialog<void>(
  context: context,
  // A touch outside aborts nothing and keeps what is typed (rule R4.5 of
  // docs/step-5/research/uiux.md).
  barrierDismissible: false,
  builder: (_) => AbortDialog(
    runId: runId,
    unitId: unitId,
    beforeClosing: beforeClosing,
    beforeAbort: beforeAbort,
  ),
);

/// What the run screen does before an abort, as [BeforeClosing] does
/// (`RunTimersJoin.beforeClosing`), completing with the steps whose running
/// timer it stopped, their time held saved (follow-up FU11).
typedef BeforeAbort = Future<Set<String>> Function();

/// The second confirmation of an abort: its title (TX15), its line (TX16),
/// the field of the reason (TX17, optional), then "Abort / Do not dive"
/// (TX18) and "Back to the checklist" (TX19) on separate full-width rows,
/// the space of two opposed actions apart (rule R1.5).
///
/// On TX18, in order: [beforeClosing] when given (the timers stopped after
/// the second confirmation, decision D61 (h)); it takes off at once the
/// alert of each timer it stopped before its end (a timer stopped never
/// alerts), and leaves the alert of a timer that reached its end or was
/// kept going until the abort is written (the review of round K21b, S2:
/// the abort may still fail, and the cancel of an alert pending late, or of
/// one in the shade, would lose it while the checklist stays in progress;
/// decision D108 (c)); whether it stopped a timer that ran is decided from
/// a read of the run before it and one once it returned, so that a timer
/// started but still in the queue of writes of the screen counts; then the
/// abort, with the reason when one is typed; once it is written, every
/// alert of the timers taken off (as after a cancel). When a
/// save of [beforeClosing] fails, nothing is aborted. When no save
/// succeeded, the dialog says that the timers could not be saved and that
/// nothing was closed (TX611). When other saves succeeded, the timers they
/// saved are stopped: the alerts of those stopped before their end are taken
/// off, those of the timers that reached their end or still run stay (round
/// K21; the corrections review of the texts wave, S6; round K21b), and the
/// dialog says that the checklist is not closed, that the timers whose time
/// could be saved are stopped, and that at least one could not be saved
/// (closingTimersPartlySaved, TX687; the review of round K21, S2 and S3;
/// the review of round K21b, M1: never that it still runs, as the save that
/// failed may be the end of a timer past its end); it says so again at every later touch that fails while a timer
/// may still run. A failed
/// abort says "Could not be saved. Nothing changed." (TX607) only when
/// nothing was stopped by any touch of the dialog: when [beforeClosing]
/// stopped a timer that ran, or returned with no timer running after an
/// earlier touch stopped some, it says that the checklist is not aborted
/// and that the timers are stopped, their time saved, which is what the
/// diver finds back on the checklist (the review of the texts wave,
/// domain:outcome, item 1). An abort is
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
    this.beforeAbort,
  });

  /// The run.
  final int runId;

  /// Its unit, where the diver goes once it is aborted.
  final int unitId;

  /// What the run screen does before an abort, or null.
  final BeforeClosing? beforeClosing;

  /// When given with [beforeClosing], what the dialog calls in its place:
  /// the same stop of the timers, which also says which steps it stopped.
  /// Those steps, and those of a [RunTimersNotSaved] that this dialog met
  /// ([RunTimersNotSaved.savedStepKeys]), at any of its touches, are the
  /// timers that THE ABORT stopped: the abort is asked with them
  /// (`RunsRepository.abortWithStoppedTimers`), so that the record carries
  /// their time held with no warning that the test was stopped before its
  /// duration (follow-up FU11 of docs/step-7/questions-for-arnaud.md, line
  /// 95, option b: "the time held is recorded, with no warning for a timer
  /// that the abort stopped."; his answer, line 97: "b"). The dialog
  /// remembers them across its own touches only: nothing is stored, so a
  /// timer that this dialog stopped before an abort that failed, followed
  /// by "Back to the checklist" and a later abort, is no longer known as
  /// stopped by an abort, and its warning is recorded (REQUIREMENTS.md, line
  /// 92: "A timed test stopped before its duration is recorded and is a
  /// warning"). A timer that the diver stopped himself, or that the big
  /// button stopped before the final confirmation (whose dialog has no
  /// [beforeClosing]), is never among them and keeps its warning. Without
  /// [beforeAbort], only the steps of a [RunTimersNotSaved] are known.
  final BeforeAbort? beforeAbort;

  @override
  State<AbortDialog> createState() => _AbortDialogState();
}

/// Where a closing that ended sends the diver.
enum _Then { unit, home }

/// The timers of a run, as one read of it gives them.
final class _Timers {
  /// A run read: the record of the timer of each step that has one.
  _Timers.of(RunView view)
    : failed = false,
      running = runningTimerRows(view).isNotEmpty,
      records = {for (final t in view.stepTimers) t.stepKey: t.record};

  /// A run read as unreadable or gone: no timer is known.
  const _Timers.notOpened() : failed = false, running = false, records = null;

  /// A read that failed.
  const _Timers.failed() : failed = true, running = false, records = null;

  /// Whether the read failed.
  final bool failed;

  /// Whether a timer runs (started, with no time held).
  final bool running;

  /// The record of each timer, by step; null when the run was not read.
  final Map<String, TimerRecord>? records;
}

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

  /// Whether a touch of this dialog stopped timers that ran, and none runs
  /// any more: a failed abort then says so, at that touch and at every
  /// touch after it.
  bool _timersStopped = false;

  /// Whether a touch of this dialog stopped timers whose save succeeded
  /// while the save of another failed (round K21b; the review of round K21,
  /// S3): some timers are stopped, and one may still run. A later failure
  /// then never says "Nothing changed".
  bool _partlyStopped = false;

  /// The steps whose running timer a touch of this dialog stopped, their
  /// time held saved ([AbortDialog.beforeAbort]).
  final Set<String> _stoppedByThisDialog = {};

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
    if (before != null) {
      // The timers of the run, read before [before]: what the closing may
      // stop is then known only once [before] has returned, as a timer
      // started but still in the queue of writes of the screen is not in
      // this read ([before] waits for that queue first, then stops it: the
      // review of the corrections of the texts wave, M1).
      final earlier = await _timers();
      try {
        final stopping = widget.beforeAbort;
        if (stopping != null) {
          _stoppedByThisDialog.addAll(await stopping());
        } else {
          await before();
        }
      } on RunTimersNotSaved catch (error) {
        _stoppedByThisDialog.addAll(error.savedStepKeys);
        // The timers whose save succeeded are stopped: the alerts of those
        // stopped before their end go, those of the timers that reached their
        // end or still run stay (round K21; the corrections review of the
        // texts wave, S6; round K21b). Nothing is aborted. TX611 says that
        // the timers could not be saved and that nothing was closed: true
        // only when no timer was stopped, at this touch or an earlier one;
        // otherwise TX687 says what was stopped and that one could not be
        // saved (the review of round K21, S2 and S3; round K21b, M1).
        await cancelStoppedTimerAlerts(alerts, error.stoppedSlots, _log);
        if (error.savedStepKeys.isNotEmpty) _partlyStopped = true;
        _fail(
          _partlyStopped || _timersStopped
              ? texts.closingTimersPartlySaved
              : texts.closingTimersNotSaved,
        );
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
      // Whether [before] stopped a timer, decided from the read before it
      // and a read after it, once the queue has drained and the timers are
      // stopped: when the abort then fails, the dialog says that the timers
      // were stopped (the review of the texts wave, domain:outcome, item 1).
      // [before] took off the alert of each timer it stopped before its end;
      // the alert of a timer that reached its end stays until the abort is
      // written (the review of round K21b, S2).
      if (_stopped(earlier, await _timers())) _timersStopped = true;
      // [before] returned, so no timer of the run runs any more; when an
      // earlier touch stopped some (and one then still ran, which ended
      // since or is stopped now), a failed abort says that the timers are
      // stopped, never "Nothing changed" (the review of round K21, S3). The
      // alerts of the timers that ended by themselves stay (decision D108
      // (c)): those of the timers stopped earlier went at that touch.
      if (_partlyStopped) _timersStopped = true;
    }
    final typed = _reason.text;
    final reason = typed.trim().isEmpty ? null : typed;
    final stopped = Set<String>.of(_stoppedByThisDialog);
    final outcome = await runWrite(
      () async => stopped.isEmpty
          ? (await _runs()).abort(widget.runId, reason: reason)
          : (await _runs()).abortWithStoppedTimers(
              widget.runId,
              reason: reason,
              stoppedByAbort: stopped,
            ),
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
    await cancelTimerAlerts(alerts, _log);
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

  /// The timers of the run as it reads now; [_Timers.failed] when it could
  /// not be read (logged).
  Future<_Timers> _timers() async {
    try {
      return switch (await (await _runs()).run(widget.runId)) {
        RunOpened(:final view) => _Timers.of(view),
        RunUnreadable() || RunGone() => const _Timers.notOpened(),
      };
    } on Object catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        'A checklist could not be read at its abort',
        error: error,
        stackTrace: stackTrace,
      );
      return const _Timers.failed();
    }
  }

  /// Whether `beforeClosing` stopped a timer, from the timers read before it
  /// ([earlier]) and once it returned ([later]):
  ///
  /// - a timer that ran in [earlier] (`runningTimerRows`: started, with no
  ///   time held) counts: `beforeClosing` stops every timer that runs;
  /// - a timer whose record holds a time held in [later] and differs from
  ///   its record in [earlier] counts: it ran when the queue of writes of the
  ///   screen had drained, a start not yet saved at [earlier] included, and
  ///   it is now stopped;
  /// - a read that failed counts, and so does a run read in [earlier] that
  ///   [later] no longer reads: what was stopped is then not known, and the
  ///   safe side is never to say "Nothing changed" (`beforeClosing`
  ///   returned, so no timer of a run it read in progress still runs; it
  ///   took off itself the alert of each timer it stopped before its end);
  /// - otherwise nothing was stopped, also for a run that is unreadable or
  ///   gone at both reads, whose timers `beforeClosing` does not touch.
  static bool _stopped(_Timers earlier, _Timers later) {
    if (earlier.failed || later.failed || earlier.running) return true;
    final now = later.records;
    if (now == null) return earlier.records != null;
    final was = earlier.records ?? const <String, TimerRecord>{};
    return now.entries.any(
      (timer) => timer.value.held != null && was[timer.key] != timer.value,
    );
  }

  /// What a failed abort says: that nothing changed; once this dialog
  /// stopped the timers that ran and none runs any more, that they are
  /// stopped (TX686); once a touch stopped some while one may still run,
  /// what TX687 says (the review of round K21, S3).
  String _notSaved(AppLocalizations texts) => _timersStopped
      ? texts.closingNotSavedTimersStopped
      : _partlyStopped
      ? texts.closingTimersPartlySaved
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
