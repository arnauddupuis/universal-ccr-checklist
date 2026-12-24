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
import 'closing_texts.dart';

/// Opens the confirmation of a cancel of the run [runId] of the unit
/// [unitId] (REQUIREMENTS.md, "Checklists": "It can simply be cancelled,
/// for example when it was started by mistake: a cancelled checklist is not
/// recorded, and so it is not in the statistics. Cancelling asks for a
/// confirmation and is possible at any moment before the checklist is
/// completed.").
Future<void> showCancelDialog(
  BuildContext context, {
  required int runId,
  required int unitId,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => CancelDialog(runId: runId, unitId: unitId),
);

/// The ONE confirmation of a cancel (map of M7, E.4): its title, one line
/// that says that the checklist is deleted and not recorded, then "Cancel
/// the checklist" and "Back to the checklist" on separate full-width rows,
/// the space of two opposed actions apart (rule R1.5 of
/// docs/step-5/research/uiux.md). A cancel records nothing, so it calls no
/// `beforeClosing`; once cancelled, every alert of the timers is taken off
/// (`TimerAlerts.cancelAll`: the identifier of the run may be given to the
/// next run, decision D65 (d)), then the home screen, with one short line
/// that says that the checklist is cancelled and not recorded (decision D76
/// (d); REQUIREMENTS.md, line 168: "a cancelled checklist is not
/// recorded"): nothing of the run remains.
class CancelDialog extends StatefulWidget {
  /// The dialog of the run [runId] of the unit [unitId].
  const CancelDialog({super.key, required this.runId, required this.unitId});

  /// The run.
  final int runId;

  /// Its unit, where the diver goes when the run was closed meanwhile.
  final int unitId;

  @override
  State<CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<CancelDialog> {
  late final RunsSource _runs = closingRunsOf(context);
  late final AppLog _log = context.read<AppLog>();

  bool _busy = false;
  bool _failed = false;

  /// Once the cancel ended without going on by itself: what is said, and
  /// whether the way on is the unit (else the home screen).
  (String, bool)? _ended;

  /// Whether this dialog cancelled the run: the home screen says so.
  bool _cancelled = false;

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    final texts = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final route = ModalRoute.of(context);
    final alerts = closingAlertsOf(context);
    final outcome = await runWrite(
      () async => (await _runs()).cancel(widget.runId),
      log: _log,
      failure: 'A checklist could not be cancelled',
    );
    switch (outcome) {
      case WriteDone(value: RunCancelled() || RunGone()):
        _cancelled = switch (outcome) {
          WriteDone(value: RunCancelled()) => true,
          _ => false,
        };
        await cancelTimerAlerts(alerts, _log);
        if ((route?.isCurrent ?? false) && navigator.mounted) {
          RunClosingRoutes.toHome(navigator);
          if (_cancelled) {
            showClosingNotice(messenger, texts.closingCancelledNotice);
          }
          return;
        }
        _end((texts.closingGone, false));
      case WriteDone(value: RunAlreadyClosed(:final state)):
        _end((texts.closingAlreadyClosed(outcomeWord(texts, state)), true));
      case WriteRefused() || WriteGone() || WriteFailed():
        if (!mounted) return;
        setState(() {
          _busy = false;
          _failed = true;
        });
    }
  }

  void _end((String, bool) ended) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ended = ended;
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final sizes = closingSizes(context);
    final theme = Theme.of(context);
    final ended = _ended;
    return PopScope(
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
                  texts.closingCancelTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (ended case (final said, final toUnit)) ...[
                ClosingLine(said),
                SizedBox(height: sizes.opposedActionSpacing),
                ClosingButton(
                  key: const Key('closingCancelGoOn'),
                  text: toUnit ? texts.closingGoToUnit : texts.closingGoHome,
                  onPressed: () {
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    if (toUnit) {
                      unawaited(
                        RunClosingRoutes.toUnit(navigator, widget.unitId),
                      );
                    } else {
                      RunClosingRoutes.toHome(navigator);
                      if (_cancelled) {
                        showClosingNotice(
                          messenger,
                          texts.closingCancelledNotice,
                        );
                      }
                    }
                  },
                  prominent: true,
                  height: sizes.runScreenTouchTarget,
                ),
              ] else ...[
                ClosingLine(texts.closingCancelLine),
                if (_failed) ClosingTrouble(texts.closingNotSaved),
                SizedBox(height: sizes.opposedActionSpacing),
                ClosingButton(
                  key: const Key('closingCancelConfirm'),
                  text: texts.closingCancelConfirm,
                  onPressed: _busy ? null : () => unawaited(_cancel()),
                  prominent: true,
                  height: sizes.runScreenTouchTarget,
                  busy: _busy,
                  busyText: texts.closingWorking,
                ),
                SizedBox(height: sizes.opposedActionSpacing),
                ClosingButton(
                  key: const Key('closingCancelBack'),
                  text: texts.closingCancelBack,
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
