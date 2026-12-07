import 'package:material_ui/material_ui.dart';

import 'complete_button.dart';

/// The actions of the bar of a run in progress: "Aborted / Do not dive"
/// (REQUIREMENTS.md: "The diver can abort at any moment") and the cancel
/// ("possible at any moment before the checklist is completed"). The run
/// screen places it in its bar (`ScreenBar.actions`). Task C draws it and
/// its dialogs; until then it draws nothing.
///
/// Before an abort it calls [beforeClosing]; a cancel records nothing and
/// does not.
class RunClosingMenu extends StatelessWidget {
  /// The actions of the run [runId].
  const RunClosingMenu({
    super.key,
    required this.runId,
    required this.beforeClosing,
  });

  /// The run.
  final int runId;

  /// What the run screen does before an abort.
  final BeforeClosing beforeClosing;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
