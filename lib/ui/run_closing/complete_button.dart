import 'package:material_ui/material_ui.dart';

/// What the run screen does before a closing: it stops every timer still
/// running and saves its time held (decision D61 (h): "a timer still
/// running at the closing records the time elapsed"), and returns once
/// those saves have ended. The run screen (task S, then task G) gives it;
/// until the timers exist it does nothing.
typedef BeforeClosing = Future<void> Function();

/// The big button at the end of the list of a run in progress
/// (REQUIREMENTS.md, "Checklists": "before marking the checklist as
/// complete, we need to have a big button that forces the question [...]").
/// The run screen places it as the last element of its list. Task C draws
/// it and opens the final confirmation; until then it draws nothing.
///
/// Its first touch calls [beforeClosing], then opens the confirmation of
/// [runId]. It reads the run through the runs repository itself.
class CompleteButton extends StatelessWidget {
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
  Widget build(BuildContext context) => const SizedBox.shrink();
}
