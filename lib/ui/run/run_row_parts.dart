import 'package:material_ui/material_ui.dart';

import '../../data/repositories/runs_repository.dart';
import '../common/write_outcome.dart';

/// The slot of the parts of milestone M6 in the run screen (decision D61
/// (e); docs/step-7/reviews/m5/trip-build-plan.md, section 4): the run
/// screen draws the timer of a timed step and the table of a worksheet
/// through this interface, so that it is whole without them and the parts
/// are written apart.
///
/// The run screen (task S) holds ONE [RunRowParts], chosen where its route
/// is built: [PlainRunRowParts] until the parts of task P are merged, then
/// the parts of task P (task G changes that one line).
///
/// The contract, for both members:
/// - **null** means "no part": the run screen draws its own fallback for
///   that row (docs/step-7/reviews/m5/map-m5.md, C.4): the duration in
///   words ([RunRowView.printedDurations], or the question of a
///   `TimerNotDecided` in [RunTimedView.timer]), what [RunTimedView.record]
///   holds, and the judgement of [RunTimedView.judgements] for a timer; one
///   number field per cell for each column the row fills, with the
///   application texts of the worksheet, for a worksheet.
/// - **a widget** REPLACES that fallback entirely for that row: the run
///   screen then draws neither the duration line nor the judgement of the
///   timer, nor the fields of the columns of that worksheet. It still draws
///   the text of the row, its tick and its other values.
/// - A part draws only what the view gives; it computes no warning and no
///   level. Every number of a part is typed in the field of
///   [RunPartContext.numberField], the one number field of the application.
abstract interface class RunRowParts {
  /// The timer of the row of [part], whose timer is [timed]; null for no
  /// part.
  Widget? timer(RunPartContext part, RunTimedView timed);

  /// The table of [sheet], one of the worksheets that the row of [part]
  /// fills; null for no part.
  Widget? worksheet(RunPartContext part, RunWorksheetView sheet);
}

/// No part: the run screen draws its fallback for every timed step and
/// every worksheet.
final class PlainRunRowParts implements RunRowParts {
  /// No part.
  const PlainRunRowParts();

  @override
  Widget? timer(RunPartContext part, RunTimedView timed) => null;

  @override
  Widget? worksheet(RunPartContext part, RunWorksheetView sheet) => null;
}

/// What the run screen gives a part about the row it draws.
@immutable
final class RunPartContext {
  /// The row [row] of [run].
  const RunPartContext({
    required this.run,
    required this.row,
    required this.writes,
    required this.numberField,
    required this.readOnly,
  });

  /// The run, as the last read gave it.
  final RunView run;

  /// The row the part is drawn in.
  final RunRowView row;

  /// The saves a part makes itself, through the run screen's queue of
  /// writes.
  final RunRowWrites writes;

  /// The one number field of the application, which saves what is typed
  /// and draws the judgement of its slot.
  final RunNumberFieldBuilder numberField;

  /// True for a closed run and for the record of a past run: the part shows
  /// what is stored and offers no control (REQUIREMENTS.md, "Checklists":
  /// "Once a checklist is marked completed it is immutable").
  final bool readOnly;
}

/// The saves that a part makes itself. The run screen implements it over
/// its queue of writes, so that the saves of a part land in order with the
/// saves of the fields (decision D34). Each call ends as the frame's
/// [WriteOutcome] of the repository's [SaveOutcome]: [WriteFailed] when the
/// save could not be made, [WriteDone] with [Saved], [RunAlreadyClosed] or
/// [RunGone] otherwise. Never throws.
abstract interface class RunRowWrites {
  /// Saves the timer of the step [stepKey] (`RunsRepository.saveTimer`):
  /// [startedAt] when the timer was started, and [held], the time the test
  /// was really held, or null while it runs: what a function of the timer
  /// model returned (`startTimer`, `stopTimer`, `settleTimer`), never a
  /// time computed by the part. The caller never writes a time held for a
  /// timer that did not run, and never a negative one.
  Future<WriteOutcome<SaveOutcome>> saveTimer(
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  });
}

/// Builds the one number field of the application for [request]. The field
/// parses what is typed with the decimal mark of the phone, saves at every
/// change through the run screen's queue (`RunsRepository.saveNumber`: a
/// number, or the text while it is not one, decision D61 (b)), keeps what
/// is typed when a save fails and says so, and draws every judgement of the
/// slot under it (decision D61 (f)).
typedef RunNumberFieldBuilder = Widget Function(
  BuildContext context,
  RunNumberFieldRequest request,
);

/// What a part asks of the number field.
@immutable
final class RunNumberFieldRequest {
  /// A field for [slot], typed as [spec].
  const RunNumberFieldRequest({
    required this.slot,
    required this.spec,
    required this.label,
    required this.readOnly,
  });

  /// The slot: what it saves to ([RunValueSlot.target]; no field when it is
  /// null), what is stored, and the judgement to draw.
  final RunValueSlot slot;

  /// The unit, the decimals, the requirement.
  final RunNumberSpec spec;

  /// What a screen reader reads for the field (for example the cell and the
  /// column), in the language of the application.
  final String label;

  /// Shows what is stored, with no input.
  final bool readOnly;
}
