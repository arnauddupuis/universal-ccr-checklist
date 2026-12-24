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
import '../run/run_fields.dart' show releaseFieldFocus;
import '../run/run_join.dart' show RunTimersNotSaved;
import 'closing_texts.dart';
import 'running_timers_dialog.dart';

/// What the run screen does before a closing: it stops every timer still
/// running and saves its time held (decision D61 (h): "a timer still
/// running at the closing records the time elapsed"), and returns once
/// those saves have ended. The run screen (task S, then task G) gives it;
/// its future completes with an error when a save of a timer does not end
/// as saved (decision D65 (c)): the closing then opens nothing and writes
/// nothing.
typedef BeforeClosing = Future<void> Function();

/// The big button at the end of the list of a run in progress
/// (REQUIREMENTS.md, "Checklists": "before marking the checklist as
/// complete, we need to have a big button that forces the question [...]").
/// The run screen places it as the last element of its list. Task C draws
/// it: full width, at least the height of the final button (rule R1.3 of
/// docs/step-5/research/uiux.md), the question TX4 written on it (Arnaud's
/// answers Q19 and Q24 of docs/content/app-texts.md), the one prominent
/// button of the run screen (rule R3.9), with the space of two opposed
/// actions above it (rule R1.5).
///
/// Its first touch calls [beforeClosing], then opens the confirmation of
/// [runId]. It reads the run through the runs repository itself. In order:
///
/// 1. when the view of the run holds a timer that runs (started, with no
///    time held: decision D66 (a)), it calls NOTHING yet: it shows which
///    step's timer runs and two choices; only "Stop the timer and continue"
///    goes on;
/// 2. it waits for [beforeClosing]; when its future completes with an
///    error, it opens nothing, writes nothing, and says in place that the
///    timers could not be saved (or that the checklist could not be read);
///    when some saves succeeded and another failed, the alerts of the timers
///    they stopped before their end are taken off, those that reached their
///    end or still run keep theirs (round K21; round K21b), and it says what
///    TX687 says in place of TX611: the checklist is not closed, the timers
///    whose time could be saved are stopped, at least one could not be
///    saved (the review of round K21, S2; round K21b, M1); a touch tries
///    again;
/// 3. it opens the final confirmation of the run. [beforeClosing] took off
///    the alert of each timer it stopped before its end, so that a timer
///    stopped never alerts; the alert of a timer that reached its end or
///    was kept going stays until the completion is written (the final
///    confirmation then takes off every alert, `TimerAlerts.cancelAll`):
///    the diver may still go back from that confirmation, the checklist
///    then in progress, and the cancel of an alert pending late, or of one
///    in the shade, would lose it (decision D108 (c); the review of round
///    K21b, S2).
///
/// While that runs the button shows it and a second touch does nothing
/// (default P10 of the plan).
class CompleteButton extends StatefulWidget {
  /// The button of the run [runId].
  const CompleteButton({
    super.key,
    required this.runId,
    required this.beforeClosing,
  });

  /// The run.
  final int runId;

  /// What the run screen does before the confirmation opens.
  final BeforeClosing beforeClosing;

  @override
  State<CompleteButton> createState() => _CompleteButtonState();
}

/// What went wrong at the last touch, said in place.
enum _Trouble { timersNotSaved, timersPartlySaved, notRead }

class _CompleteButtonState extends State<CompleteButton> {
  /// Whether a touch is being answered: a second touch does nothing.
  bool _busy = false;

  /// Whether the timers are being stopped: the button shows it.
  bool _working = false;

  _Trouble? _trouble;

  /// The fixed sentence that the log gets when the run could not be read or
  /// its timers could not be stopped before the confirmation.
  static const String _failure =
      'A checklist could not be made ready for its final confirmation';

  Future<void> _touched() async {
    if (_busy) return;
    // The field of the run screen that has the focus lets it go first: back
    // from what the button opens, it would bring itself into view and move
    // the list (decision D76 (a)).
    releaseFieldFocus();
    setState(() {
      _busy = true;
      _trouble = null;
    });
    final log = context.read<AppLog>();
    final alerts = closingAlertsOf(context);
    final runs = closingRunsOf(context);
    try {
      final RunRead read;
      try {
        read = await (await runs()).run(widget.runId);
      } on Object catch (error, stackTrace) {
        log.log(LogLevel.error, _failure, error: error, stackTrace: stackTrace);
        _say(_Trouble.notRead);
        return;
      }
      if (!mounted) return;
      if (read case RunOpened(:final view)) {
        final running = runningTimerRows(view);
        if (running.isNotEmpty) {
          final go = await showRunningTimersDialog(
            context,
            steps: [for (final row in running) stepPlace(context, view, row)],
          );
          if (!go || !mounted) return;
        }
      }
      setState(() => _working = true);
      try {
        await widget.beforeClosing();
      } on RunTimersNotSaved catch (error) {
        // The timers whose save succeeded are stopped: the alerts of those
        // stopped before their end go, those of the timers that reached their
        // end or still run stay (round K21; the corrections review of the
        // texts wave, S6; round K21b). TX611 when no save succeeded at this
        // touch, else TX687 (the review of round K21, S2).
        await cancelStoppedTimerAlerts(alerts, error.stoppedSlots, log);
        _say(
          error.savedStepKeys.isEmpty
              ? _Trouble.timersNotSaved
              : _Trouble.timersPartlySaved,
        );
        return;
      } on Object catch (error, stackTrace) {
        log.log(LogLevel.error, _failure, error: error, stackTrace: stackTrace);
        _say(_Trouble.notRead);
        return;
      }
      if (!mounted) return;
      await RunClosingRoutes.openConfirmation(context, widget.runId);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _working = false;
        });
      }
    }
  }

  void _say(_Trouble trouble) {
    if (mounted) setState(() => _trouble = trouble);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = closingSizes(context);
    final trouble = _trouble;
    return Padding(
      padding: EdgeInsets.only(top: sizes.opposedActionSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClosingButton(
            key: const Key('closingComplete'),
            text: texts.closingQuestion,
            onPressed: _busy ? null : () => unawaited(_touched()),
            prominent: true,
            height: sizes.finalButtonMinimumHeight,
            busy: _working,
            busyText: texts.closingWorking,
          ),
          if (trouble != null)
            ClosingTrouble(switch (trouble) {
              _Trouble.timersNotSaved => texts.closingTimersNotSaved,
              _Trouble.timersPartlySaved => texts.closingTimersPartlySaved,
              _Trouble.notRead => texts.closingReadFailed,
            }),
        ],
      ),
    );
  }
}

/// The rows of [view] whose timer runs: started, with no time held yet
/// (the record the view carries: `RunTimedView.record`). Stopping such a
/// timer before its end records a test stopped short, which the rules
/// judge (REQUIREMENTS.md, line 92), so the big button asks first (decision
/// D66 (a)). A timer whose end is written (kept going or not) is not
/// stopped short and is not asked about.
List<RunRowView> runningTimerRows(RunView view) => [
  for (final row in view.rows)
    if (row.timed case RunTimedView(
      timer: TimedRow(),
      record: TimerRecord(startedAt: _?, held: null),
    ))
      row,
];
