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
///   that row (docs/step-7/reviews/m5/map-m5.md, C.4): from
///   [RunTimedView.timer], for a `TimedRow` its `duration`, for a
///   `TimerNotDecided` its question, for a `TimerNotSupported` its reason
///   ([RunRowView.printedDurations] only as the printed text), what
///   [RunTimedView.record] holds, and the judgement of
///   [RunTimedView.judgements] for a timer; one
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
    required this.keepGoing,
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

  /// The diver's "keep going" choices of the run, by step: the ONE holder of
  /// the run screen, the same in the context of every row ([RunKeepGoing]).
  /// A part never keeps the choice in its own State.
  final RunKeepGoing keepGoing;
}

/// The diver's choices of "keep going" in ONE run, by step key (decision
/// D61 (h): "keep going" lives in memory; REQUIREMENTS.md, "End of a timer").
///
/// - **Who creates it:** the run screen (task S), ONE for the life of the
///   screen of a run, and it passes that same holder in the
///   [RunPartContext] of every row.
/// - **Who reads and writes it:** the timed step part (task P), with [of]
///   and [choose], by the key of its step ([RunRowView.key]). The part never
///   keeps the choice in its own State, which a lazy list drops when the row
///   scrolls away.
/// - **Who reads all of it:** the join (task G), before a closing (complete
///   or abort): it passes [byStep] to `stepTimersAtClosing`
///   (`keptGoing: keepGoing.byStep`), so that a timer kept going records the
///   time really held, not its duration.
/// - **How long it lives:** as long as the screen of the run. A row that
///   scrolls away and comes back keeps its choice; a screen left and found
///   again starts with none (nothing of it is stored).
/// - **A new start of a timer resets the choice of its step:** the part
///   calls [forget] for that step when it saves a new start (`startTimer`).
///   A choice is also tied to the start it was made on
///   (`KeepGoingChoice.startedAt`): `keptGoingFor` never lets it hold for
///   another start, even if the holder still keeps it.
final class RunKeepGoing {
  /// No choice yet: what the run screen creates when it opens.
  RunKeepGoing();

  final Map<String, KeepGoingChoice> _byStep = {};

  /// The choice of the step [stepKey], or null when none was made since the
  /// screen opened or the timer of that step was last started.
  KeepGoingChoice? of(String stepKey) => _byStep[stepKey];

  /// Records [choice] for the step [stepKey] (what `chooseKeepGoing` gave);
  /// it replaces an earlier choice of that step.
  void choose(String stepKey, KeepGoingChoice choice) =>
      _byStep[stepKey] = choice;

  /// Drops the choice of the step [stepKey]: at a new start of its timer.
  void forget(String stepKey) => _byStep.remove(stepKey);

  /// Every choice, by step key: a copy, as it stands when it is read, that
  /// cannot be changed. What `stepTimersAtClosing` takes as `keptGoing`.
  Map<String, KeepGoingChoice> get byStep => Map.unmodifiable(_byStep);
}

/// The saves that a part makes itself. The run screen implements it over
/// its queue of writes, so that the saves of a part land in order with the
/// saves of the fields (decision D34). Each call ends as the frame's
/// [WriteOutcome] of the repository's [SaveOutcome]: [WriteFailed] when the
/// save could not be made, otherwise [WriteDone] with one of the cases of
/// [SaveOutcome] that a save can give: [Saved], [SaveRefusedNotStorable],
/// [RunAlreadyClosed], [RunGone], or [RefusedCellsAtDate] (which only
/// `RunsRepository.saveDateTime` returns, never [saveTimer]; a caller that
/// switches on the outcome still names it, as the type is sealed). Never
/// throws.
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
/// slot under it (decision D61 (f)); in the bare form that a part may ask
/// for ([RunNumberFieldForm.bare], decision D72 (b)), the part draws those
/// judgements itself, from the same slot.
typedef RunNumberFieldBuilder = Widget Function(
  BuildContext context,
  RunNumberFieldRequest request,
);

/// How the number field is drawn for a part (decision D72 (b)).
enum RunNumberFieldForm {
  /// As every field of the run screen: its label inside it; under it, what
  /// it says and every judgement of its slot; read only, "label: value",
  /// with "nothing entered" when nothing is stored.
  labelled,

  /// For a part that names the field itself and draws the judgements of its
  /// slot itself (the worksheet drawn cell by cell on a phone): NO label
  /// inside the field and NO judgement under it; read only, the value with
  /// its unit alone, and nothing drawn when nothing is stored. A screen
  /// reader hears exactly what it hears for [labelled]: the step, the cell
  /// and the column, the value or "nothing entered".
  bare,
}

/// What a part asks of the number field.
@immutable
final class RunNumberFieldRequest {
  /// A field for [slot], typed as [spec].
  const RunNumberFieldRequest({
    required this.slot,
    required this.spec,
    required this.label,
    required this.readOnly,
    this.form = RunNumberFieldForm.labelled,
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

  /// How it is drawn: [RunNumberFieldForm.labelled] unless the part asks
  /// for [RunNumberFieldForm.bare].
  final RunNumberFieldForm form;
}
