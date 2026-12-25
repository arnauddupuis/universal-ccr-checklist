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
import '../run/run_fields.dart' show releaseFieldFocus;
import 'abort_dialog.dart';
import 'cancel_dialog.dart';
import 'closing_texts.dart';
import 'complete_button.dart';

/// The actions of the bar of a run in progress: "Aborted / Do not dive"
/// (REQUIREMENTS.md: "The diver can abort at any moment") and the cancel
/// ("possible at any moment before the checklist is completed"). The run
/// screen places it in its bar (`ScreenBar.actions`). Task C draws it and
/// its dialogs: one button of the bar (a target of the run screen) that
/// reads the run and then offers, in a menu, "Abort / Do not dive" (TX14)
/// and "Cancel the checklist", the space of two opposed actions apart.
///
/// Before an abort it calls [beforeClosing]; a cancel records nothing and
/// does not.
///
/// It offers them only while the run is IN PROGRESS, also for a run in
/// progress that cannot be read (decision D65 (b): its abort and its
/// cancel, never a completion); a closed run, readable or not, is offered
/// nothing, and a run gone neither: the touch says so.
class RunClosingMenu extends StatefulWidget {
  /// The actions of the run [runId].
  const RunClosingMenu({
    super.key,
    required this.runId,
    required this.beforeClosing,
    this.beforeAbort,
  });

  /// The run.
  final int runId;

  /// What the run screen does before an abort.
  final BeforeClosing beforeClosing;

  /// The same, saying which steps' timers it stopped, called in place of
  /// [beforeClosing] when given (`AbortDialog.beforeAbort`; follow-up FU11).
  final BeforeAbort? beforeAbort;

  @override
  State<RunClosingMenu> createState() => _RunClosingMenuState();
}

/// The two actions of the menu.
enum RunClosingChoice {
  /// "Abort / Do not dive" (TX14).
  abort,

  /// "Cancel the checklist".
  cancel,
}

class _RunClosingMenuState extends State<RunClosingMenu> {
  bool _reading = false;

  Future<void> _open() async {
    if (_reading) return;
    // The field of the run screen that has the focus lets it go first: back
    // from the menu or its dialogs, it would bring itself into view and move
    // the list (decision D76 (a)).
    releaseFieldFocus();
    setState(() => _reading = true);
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final log = context.read<AppLog>();
    final runs = closingRunsOf(context);
    RunHead? head;
    String? said;
    try {
      final read = await (await runs()).run(widget.runId);
      head = switch (read) {
        RunOpened(:final view) => view.head,
        RunUnreadable(:final head) => head,
        RunGone() => null,
      };
      if (head == null) {
        said = texts.closingGone;
      } else if (head.state != RunState.inProgress) {
        said = texts.closingAlreadyClosed(outcomeWord(texts, head.state));
      }
    } on Object catch (error, stackTrace) {
      log.log(
        LogLevel.error,
        'A checklist could not be read for its closing',
        error: error,
        stackTrace: stackTrace,
      );
      said = texts.closingReadFailed;
    } finally {
      if (mounted) setState(() => _reading = false);
    }
    if (!mounted) return;
    if (said != null || head == null) {
      messenger?.showSnackBar(SnackBar(content: Text(said ?? '')));
      return;
    }
    final unitId = head.unitId;
    final choice = await _menu(texts);
    if (!mounted || choice == null) return;
    switch (choice) {
      case RunClosingChoice.abort:
        await showAbortDialog(
          context,
          runId: widget.runId,
          unitId: unitId,
          beforeClosing: widget.beforeClosing,
          beforeAbort: widget.beforeAbort,
        );
      case RunClosingChoice.cancel:
        await showCancelDialog(context, runId: widget.runId, unitId: unitId);
    }
  }

  /// The menu under the button.
  Future<RunClosingChoice?> _menu(AppLocalizations texts) {
    final sizes = closingSizes(context);
    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );
    final style = closingTextStyle(context);
    return showMenu<RunClosingChoice>(
      context: context,
      position: position,
      items: [
        PopupMenuItem(
          key: const Key('closingMenuAbort'),
          value: RunClosingChoice.abort,
          height: sizes.runScreenTouchTarget,
          child: Text(texts.closingAbortAction, style: style),
        ),
        PopupMenuDivider(height: sizes.opposedActionSpacing),
        PopupMenuItem(
          key: const Key('closingMenuCancel'),
          value: RunClosingChoice.cancel,
          height: sizes.runScreenTouchTarget,
          child: Text(texts.closingCancelAction, style: style),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = closingSizes(context).runScreenTouchTarget;
    return IconButton(
      key: const Key('closingMenu'),
      tooltip: AppLocalizations.of(context).closingMenu,
      onPressed: _reading ? null : () => unawaited(_open()),
      style: IconButton.styleFrom(minimumSize: Size(target, target)),
      icon: const Icon(Icons.more_vert),
    );
  }
}
