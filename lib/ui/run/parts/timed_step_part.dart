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
/// What it is given: the row and its run ([part]), its timer as stored
/// ([timed]: the duration resolved with the run's frozen cell types, the
/// instant it was started and the time held), the clock ([now]), and the
/// alerts of the phone ([alerts]). It saves only through
/// [RunPartContext.writes] (`saveTimer`), never ticks the step, and draws
/// [RunTimedView.judgements].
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
