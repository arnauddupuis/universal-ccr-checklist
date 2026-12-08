import 'package:material_ui/material_ui.dart';

import '../../../core/time/clock.dart';
import '../../../data/repositories/runs_repository.dart';
import '../../common/timer_alerts.dart';
import '../run_row_parts.dart';

/// The timer of a timed step (REQUIREMENTS.md, "Timed steps": "the
/// application shows the duration of the test and offers a button to run a
/// timer if the user wants to"). Task P draws it; until then it draws
/// nothing, and no [RunRowParts] builds it.
///
/// What it is given: the row and its run ([part]), its timer as the view
/// carries it ([timed]: [RunTimedView.timer], built once by the repository
/// on the run's frozen row and cell types, and [RunTimedView.record], what
/// is stored), the clock ([now]), and the alerts of the phone ([alerts]). It
/// never derives a timer itself: it draws from [timed] with the functions of
/// the timer model (lib/rules/timer_model.dart, exported by the
/// repository's file without the functions that build or settle a timer
/// from a row of the file), keeps the diver's "keep going" in
/// [RunPartContext.keepGoing], never in a State of its own
/// (`chooseKeepGoing`, then `keepGoing.choose`; `keptGoingFor` on
/// `keepGoing.of`; `keepGoing.forget` at a new start), names its alert by
/// [RunRowView.number] of [RunPartContext.row] (`TimerAlert.slot`; a row
/// whose number is null gets no alert), saves
/// only through [RunPartContext.writes] (`saveTimer`), never ticks the
/// step, and draws [RunTimedView.judgements].
class TimedStepPart extends StatelessWidget {
  /// The timer of [timed], in the row of [part].
  const TimedStepPart({
    super.key,
    required this.part,
    required this.timed,
    required this.now,
    required this.alerts,
  });

  /// The row, its run, the saves and the number field.
  final RunPartContext part;

  /// The timer, as stored.
  final RunTimedView timed;

  /// The clock.
  final Now now;

  /// The alerts of the phone.
  final TimerAlerts alerts;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
