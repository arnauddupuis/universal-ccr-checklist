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

import '../../core/dates/app_day.dart';
import '../../core/dates/clock_time.dart' show ClockTimeError;
import '../../core/dates/parse_result.dart';
import '../../data/format/format_model.dart'
    show HeaderField, RowKind, Tick, ValueType;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/app_navigation.dart';
import '../../theme/field_sizes.dart';
import '../../widgets/cell_age/cell_age_warnings.dart';
import '../../widgets/date_field/date_field.dart';
import '../../widgets/time_field/time_field.dart';
import '../cells/cell_parts.dart' show cellDateError;
import '../common/localized_text.dart';
import '../common/write_outcome.dart';
import 'run_duration_field.dart';
import 'run_fields.dart';
import 'run_row_parts.dart';
import 'run_texts.dart';
import 'run_write_queue.dart';

/// What every row of the run screen is drawn with: the run as the last
/// read gave it, the queue of its writes, whether it takes input, the
/// parts of M6, the holder of the "keep going" choices of the screen, and
/// what to call when the diver changes a row (the place the screen reopens
/// at).
final class RunRowsContext {
  /// The rows of [view].
  RunRowsContext({
    required this.view,
    required this.queue,
    required this.readOnly,
    required this.parts,
    required this.keepGoing,
    required this.changed,
  });

  /// The run.
  final RunView view;

  /// Its writes, in order.
  final RunWriteQueue queue;

  /// True for a closed run: what is stored, with no control.
  final bool readOnly;

  /// The parts of the timers and of the worksheets.
  final RunRowParts parts;

  /// The ONE holder of the "keep going" choices of the screen.
  final RunKeepGoing keepGoing;

  /// Called with the key of a row the diver changes.
  final void Function(String rowKey) changed;

  /// The rows of [view] by key, to go up through their parents.
  late final Map<String, RunRowView> _byKey = {
    for (final row in view.rows) row.key: row,
  };

  /// The rows above [row] through its parents, nearest first, as far as
  /// [view] holds them (a parent is always a row before it in its section:
  /// docs/content/FORMAT.md, "`Parent` names a row that comes before in the
  /// same section"); a loop is never followed twice.
  List<RunRowView> parentsOf(RunRowView row) {
    final out = <RunRowView>[];
    final seen = <String>{row.key};
    var key = row.parentKey;
    while (key != null && seen.add(key)) {
      final parent = _byKey[key];
      if (parent == null) break;
      out.add(parent);
      key = parent.parentKey;
    }
    return out;
  }

  /// The number of [row] as a screen reader says it with "Step": its own,
  /// or, for a sub-step, which has none (the numbers count the steps and
  /// the reminders only), the number of the step it is shown under
  /// (REQUIREMENTS.md, "Sub-steps": "They are shown under their step.").
  int? spokenNumberOf(RunRowView row) {
    final own = row.number;
    if (own != null || row.kind != const Known(RowKind.subStep)) return own;
    for (final parent in parentsOf(row)) {
      final number = parent.number;
      if (number != null) return number;
    }
    return null;
  }

  /// What a screen reader reads as the name of a field labelled [label] in
  /// [row]: the step and the label ("Step 14, Value"); for a sub-step,
  /// which has no number of its own, the number of its step AND its own
  /// text, then the label ("Step 1, Check the hose, Value", for an INVENTED
  /// sub-step "Check the hose"), the way its box is read (`runBoxPass`), so
  /// that it is never heard as a field of its step (decision D93 (5); docs/step-7/reviews/m5/wave-1b-review-a.md,
  /// "Should" 3); the label alone when no step number is found.
  String spokenValueName(BuildContext context, RunRowView row, String label) {
    final texts = AppLocalizations.of(context);
    final number = spokenNumberOf(row);
    if (number == null) return label;
    if (row.number != null) {
      return texts.runStepValueSpoken(number.toString(), label);
    }
    return [
      texts.runStepValueSpoken(number.toString(), rowText(context, view, row)),
      label,
    ].join(', ');
  }

  /// Saves through the queue, for the row [rowKey].
  Future<WriteOutcome<SaveOutcome>> save(
    String rowKey,
    Future<SaveOutcome> Function(RunsRepository runs, int runId) write,
  ) {
    changed(rowKey);
    return queue.save(write);
  }

  /// The context of a part drawn in [row].
  RunPartContext partOf(RunRowView row) => RunPartContext(
    run: view,
    row: row,
    writes: queue,
    // A screen reader hears the step before the label of the part's field
    // (a worksheet is in two steps, R11 and R42, with the same labels), as
    // in the fields that the screen draws itself (docs/step-7/reviews/m5/
    // wave-2-review-s-a11y.md, "FOR THE NEXT WAVE", G).
    numberField: (context, request) => RunNumberField(
      slot: request.slot,
      spec: request.spec,
      label: request.label,
      spokenName: spokenValueName(context, row, request.label),
      readOnly: readOnly || request.readOnly,
      bare: request.form == RunNumberFieldForm.bare,
      step: row.step,
      save: (value) => _saveNumber(row.key, request.slot, request.spec, value),
    ),
    readOnly: readOnly,
    keepGoing: keepGoing,
  );

  Future<WriteOutcome<SaveOutcome>> _saveNumber(
    String rowKey,
    RunValueSlot slot,
    RunNumberSpec spec,
    (ExactDecimal?, String?) value,
  ) {
    final target = slot.target!;
    final (number, typed) = value;
    return save(
      rowKey,
      (runs, runId) => runs.saveNumber(
        runId,
        target,
        number: number,
        typedText: typed,
        typedIn: spec.unit,
      ),
    );
  }
}

/// The number of [row] as the diver reads it beside the row, or a dash.
String stepNumber(RunRowView row) => row.number?.toString() ?? '-';

/// The text of [row], every printed cell after the other, with the value
/// of each placeholder (`{<valueKey>}`) of the list: a number in the unit
/// of its field, a text as typed, a blank when nothing is typed or the key
/// is not found, never 0 and never a guess ([RunRowView.text]).
String rowText(BuildContext context, RunView view, RunRowView row) {
  final language = view.head.listLanguage;
  final parts = [
    for (final text in row.text) listText(context, text, language),
  ];
  return parts
      .join(' ')
      .replaceAllMapped(
        _placeholder,
        (match) => _placeholderValue(context, view, match.group(1)!),
      );
}

final RegExp _placeholder = RegExp(r'\{([^{}]+)\}');

/// The blank of a placeholder with nothing typed: visible, so that the
/// sentence does not read as complete.
const String placeholderBlank = '____';

String _placeholderValue(BuildContext context, RunView view, String key) {
  final texts = AppLocalizations.of(context);
  final value = view.valueOf(key);
  if (value == null || value.slots.length != 1) return placeholderBlank;
  final entry = value.slots.single.entry;
  // A value in hours and minutes: its duration ("1 h 30 min"), or the blank
  // while it is not a duration (nothing, not a duration yet, cannot be
  // read); never a bare number nor the text being typed (decision D91 (2)).
  if (value.type == const Known(ValueType.hoursAndMinutes)) {
    return durationShown(texts, entry) ?? placeholderBlank;
  }
  switch (entry) {
    case RunEntryHoursAndMinutes():
      return durationShown(texts, entry)!;
    case RunEntryNumber(:final number):
      final shown = shownNumber(context, number);
      // A unit of the file is printed by the text of the list itself
      // ("{V18} bar"); a unit that follows the setting, or that is not
      // decided, cannot be, and is written with the number.
      final unit = value.spec.unit;
      return switch (unit) {
        RunUnitBySetting() || RunUnitNotDecided() => texts.runNumberWithUnit(
          shown,
          unitText(texts, unit)!,
        ),
        _ => shown,
      };
    case RunEntryTyping(:final text) || RunEntryText(:final text):
      return text.isEmpty ? placeholderBlank : text;
    case RunEntryChoice(:final optionId):
      for (final option in value.options) {
        if (option.id == optionId) {
          return listText(context, option.text, view.head.listLanguage);
        }
      }
      return placeholderBlank;
    case RunEntryEmpty() || RunEntryCellAge() || RunEntryUnreadable():
      return placeholderBlank;
  }
}

/// The style of the text of the rows.
TextStyle? _style(BuildContext context) => runTextStyle(context);

/// How far a row is set in under the row it is shown under, per level of
/// nesting (REQUIREMENTS.md, "Sub-steps": "They are shown under their
/// step.").
const double runNestingIndent = 16;

/// The deepest level of nesting that is set in further: a row deeper than
/// that is set in as a row of this level. At 200% text on a phone 360 dp
/// wide, a step row two levels in still leaves its text four ems of room
/// (test/ui/text_room.dart); a third level would not.
const int runNestingLevels = 2;

/// One row of the run, as its kind says (map of M5, E.2). A row with a
/// parent is set in under it, one level more than its parent.
class RunRow extends StatelessWidget {
  /// The row [row] of [rows].
  const RunRow({super.key, required this.rows, required this.row});

  /// The run and what it is drawn with.
  final RunRowsContext rows;

  /// The row.
  final RunRowView row;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final level = row.parentKey == null
        ? 0
        : (rows.parentsOf(row).length).clamp(1, runNestingLevels);
    final Widget body = switch (row.kind) {
      Undecided(:final question) => _Plain(
        rows: rows,
        row: row,
        notes: [texts.runKindNotDecided(question)],
      ),
      Known(value: RowKind.header) => _HeaderRow(rows: rows, row: row),
      // A sub-step with a tick of its own is drawn as a step is drawn, with
      // its box, its other answers, its values and its timer: the
      // completion asks its tick (lib/rules/completion.dart).
      Known(value: RowKind.step || RowKind.worksheet || RowKind.subStep)
          when row.step != null =>
        _StepRow(rows: rows, row: row),
      Known(value: RowKind.reminder) => _Plain(
        rows: rows,
        row: row,
        reminder: true,
      ),
      // A sub-step with no tick of its own is text under its step.
      Known() => _Plain(rows: rows, row: row),
    };
    // A row with no box under another row (a note, a sub-step with no tick
    // of its own) starts where the text of a row with a box of its level
    // starts: its text is set in from the text of its parent, not under the
    // box of its parent.
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    final indent =
        level * runNestingIndent +
        (level > 0 && body is _Plain
            ? sizes.runScreenTouchTarget + sizes.touchTargetSpacing
            : 0);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, top: 8, bottom: 8),
      child: body,
    );
  }
}

/// Which part of what a row holds beside its text and its tick.
enum _Details {
  /// Everything, in order.
  all,

  /// What comes before its worksheets.
  beforeSheets,

  /// Its worksheets only.
  sheets,

  /// What comes after its worksheets.
  afterSheets,
}

/// What a row holds beside its text and its tick: the lines of what its
/// sheet has not decided, its values, its timer, its worksheets, the
/// application texts shown with it, and the judgement placed on it; [part]
/// of it, in that order.
List<Widget> _rowDetails(
  BuildContext context,
  RunRowsContext rows,
  RunRowView row, {
  _Details part = _Details.all,
}) {
  final before = part == _Details.all || part == _Details.beforeSheets;
  final sheets = part == _Details.all || part == _Details.sheets;
  final after = part == _Details.all || part == _Details.afterSheets;
  final texts = AppLocalizations.of(context);
  final applies = row.appliesNotDecided;
  final valuesNotDecided = row.valuesNotDecided;
  final timed = row.timed;
  return [
    if (before) ...[
      if (applies != null)
        RunMessage(texts.runAppliesNotDecided(whyText(texts, applies))),
      if (valuesNotDecided != null)
        RunMessage(texts.runValuesNotDecided(whyText(texts, valuesNotDecided))),
      for (final value in row.values)
        RunValue(rows: rows, row: row, value: value),
      for (final printed in row.printedDurations)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(texts.runPrinted(printed), style: _style(context)),
        ),
      if (timed != null)
        rows.parts.timer(rows.partOf(row), timed) ??
            RunTimerFallback(timed: timed),
    ],
    if (sheets)
      for (final sheet in row.worksheets)
        rows.parts.worksheet(rows.partOf(row), sheet) ??
            RunWorksheetFallback(rows: rows, row: row, sheet: sheet),
    if (after) ...[
      for (final shown in row.shows)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            listText(context, shown.text, rows.view.appTextsLanguage),
            style: _style(context),
          ),
        ),
      RunJudgements(judgements: row.judgements),
    ],
  ];
}

/// A row with no tick: a note, a reminder, a sub-step with no tick of its
/// own, a row whose kind is not decided.
class _Plain extends StatelessWidget {
  const _Plain({
    required this.rows,
    required this.row,
    this.reminder = false,
    this.notes = const [],
  });

  final RunRowsContext rows;
  final RunRowView row;
  final bool reminder;
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final text = rowText(context, rows.view, row);
    final number = row.number;
    final style = _style(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (reminder)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Icon(
                    Icons.campaign_outlined,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              Expanded(
                child: Text(switch ((reminder, number)) {
                  (true, final int n) => texts.runReminderNumbered(
                    n.toString(),
                    text,
                  ),
                  (true, null) => texts.runReminder(text),
                  (false, final int n) => texts.runNumbered(n.toString(), text),
                  (false, null) => text,
                }, style: style),
              ),
            ],
          ),
        ),
        for (final note in notes) RunMessage(note),
        ..._rowDetails(context, rows, row),
      ],
    );
  }
}

/// A step with its box: ONE touch on the box passes it, a touch on a
/// passed box clears it (REQUIREMENTS.md, "Failed and skipped steps": "The
/// diver marks a step as passed in one touch, on the box of the row");
/// "failed" and "skipped / not applicable" are behind a second, separate
/// control at the other end of the row ("behind a second, separate control
/// on the same row"), skip only on a step known to be optional ("A step
/// that is not optional cannot be skipped").
class _StepRow extends StatefulWidget {
  const _StepRow({required this.rows, required this.row});

  final RunRowsContext rows;
  final RunRowView row;

  @override
  State<_StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<_StepRow> {
  /// Whether a save of the state of this step runs, or has been kept and
  /// the box does not show it yet: a touch meanwhile sends nothing. A box
  /// shows what the last read gave, so a second touch before the read of
  /// the first would send the old state's opposite: a double touch would
  /// clear the step it passed (docs/step-7/reviews/m5/
  /// wave-2-review-s-state.md, "Should" 4).
  bool get _saving => _writing || _awaitingRead;

  /// Whether a save of the state of this step runs: the box shows it.
  bool _writing = false;

  /// Whether a save was kept and the box waits for a read that shows the
  /// state asked, or for the next read of the run (the runs repository
  /// announces every save kept, and the screen reads the run again).
  bool _awaitingRead = false;
  RunSaveTrouble? _trouble;

  RunStepView get _step => widget.row.step!;

  /// The number of the step as the controls name it: a sub-step, which has
  /// no number of its own, is named by the step it is shown under.
  String get _number =>
      widget.rows.spokenNumberOf(widget.row)?.toString() ?? '-';

  @override
  void didUpdateWidget(_StepRow old) {
    super.didUpdateWidget(old);
    // A new read of the run: the box shows what it gives.
    if (_awaitingRead && !identical(old.rows.view, widget.rows.view)) {
      _awaitingRead = false;
    }
  }

  Future<void> _answer(AnswerState state) async {
    if (_saving) return;
    setState(() => _writing = true);
    final key = widget.row.key;
    final outcome = await widget.rows.save(
      key,
      (runs, runId) => runs.saveStepState(runId, key, state),
    );
    if (!mounted) return;
    setState(() {
      _writing = false;
      _trouble = troubleOf(outcome);
      // Kept, and the read that shows it has not come yet.
      _awaitingRead = _trouble == null && _step.state != state;
    });
  }

  void _touchBox() => unawaited(
    _answer(
      _step.state == AnswerState.passed
          ? AnswerState.notAnswered
          : AnswerState.passed,
    ),
  );

  Future<void> _otherAnswers() async {
    if (_saving) return;
    final texts = AppLocalizations.of(context);
    final number = _number;
    final subStepText = widget.row.number == null
        ? rowText(context, widget.rows.view, widget.row)
        : null;
    final state = _step.state;
    final target = Theme.of(context)
        .extension<FieldSizes>()!
        .runScreenTouchTarget;
    final style = _style(context);
    // The field that has the focus lets it go first: back from the sheet,
    // it would bring itself into view and move the list (decision D76 (a)).
    releaseFieldFocus();
    final chosen = await showModalBottomSheet<AnswerState>(
      context: context,
      showDragHandle: false,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: MergeSemantics(
                  child: Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          texts.runOtherAnswersTitle(number),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                        // A sub-step has no number of its own: its text
                        // under the number of its step, as the row shows
                        // it, so that the sheet names the sub-step and not
                        // its step (decision D93 (5)).
                        if (subStepText != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              subStepText,
                              key: const Key('runOtherAnswersSubStep'),
                              style: style,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              for (final (answer, words, icon) in [
                (AnswerState.failed, texts.runAnswerFailed, Icons.cancel),
                if (_step.maySkip)
                  (
                    AnswerState.skipped,
                    texts.runAnswerSkipped,
                    Icons.remove_circle_outline,
                  ),
                if (state != AnswerState.notAnswered)
                  (
                    AnswerState.notAnswered,
                    texts.runAnswerClear,
                    Icons.check_box_outline_blank,
                  ),
              ])
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: target),
                  child: ListTile(
                    minTileHeight: target,
                    leading: Icon(icon),
                    title: Text(words, style: style),
                    onTap: () => Navigator.of(context).pop(answer),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && mounted) await _answer(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final rows = widget.rows;
    final row = widget.row;
    final step = _step;
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    final target = sizes.runScreenTouchTarget;
    final scheme = Theme.of(context).colorScheme;
    final style = _style(context);
    final number = _number;
    final stateWords = stateText(texts, step.state);
    final text = rowText(context, rows.view, row);
    final tick = step.tick;
    // The state as the row shows it: an optional step says so.
    final shownState = switch (tick) {
      Known(value: Tick.optional) => texts.runStepStateOptional(stateWords),
      _ => stateWords,
    };
    final trouble = _trouble;
    final readOnly = rows.readOnly;
    final icon = switch (step.state) {
      AnswerState.passed => Icons.check_box,
      AnswerState.failed => Icons.cancel,
      AnswerState.skipped => Icons.remove_circle_outline,
      AnswerState.notAnswered => Icons.check_box_outline_blank,
    };
    final box = SizedBox.square(
      dimension: target,
      child: Center(
        child: _writing
            ? SizedBox.square(
                dimension: target / 2,
                child: const CircularProgressIndicator(),
              )
            : Icon(icon, size: target / 2, color: scheme.onSurface),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The box is read first, as it is drawn, with the text of its
            // step and its state; the text beside it then gives the text
            // only (docs/step-7/reviews/m5/wave-2-review-s-a11y.md,
            // "Should" 3). A box that takes no touch (a closed run, a
            // record) says no touch (wave-3-review-h.md, "Should" 1).
            Semantics(
              key: ValueKey('runBox.${row.key}'),
              container: true,
              button: !readOnly,
              checked: step.state == AnswerState.passed,
              label: readOnly
                  ? texts.runBoxReadOnly(number, shownState)
                  : _writing
                  ? texts.runBoxSaving(number)
                  : (step.state == AnswerState.passed
                        ? texts.runBoxClear(number, text, shownState)
                        : texts.runBoxPass(number, text, shownState)),
              excludeSemantics: true,
              onTap: readOnly || _saving ? null : _touchBox,
              child: readOnly
                  ? box
                  : InkWell(onTap: _saving ? null : _touchBox, child: box),
            ),
            SizedBox(width: sizes.touchTargetSpacing),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      // A sub-step has no number of its own: its text alone,
                      // set in under its step.
                      child: Text(
                        row.number == null
                            ? text
                            : texts.runNumbered(number, text),
                        style: style,
                      ),
                    ),
                    // The state is read with the box, not twice.
                    ExcludeSemantics(
                      child: Text(
                        shownState,
                        style: style?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!readOnly) ...[
              SizedBox(width: sizes.opposedActionSpacing),
              IconButton(
                key: ValueKey('runMore.${row.key}'),
                onPressed: _saving ? null : () => unawaited(_otherAnswers()),
                // A sub-step is named by its step AND its text (decision
                // D93 (5)): the control is repeated on its step's row.
                tooltip: row.number == null
                    ? texts.runSubStepOtherAnswers(number, text)
                    : texts.runOtherAnswers(number),
                icon: const Icon(Icons.more_vert),
                style: IconButton.styleFrom(
                  minimumSize: Size.square(target),
                  foregroundColor: scheme.onSurface,
                ),
              ),
            ],
          ],
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: target + sizes.touchTargetSpacing,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tick case Undecided(:final question))
                RunMessage(texts.runTickNotDecided(question)),
              if (trouble != null) RunMessage(troubleText(texts, trouble)),
              ..._rowDetails(context, rows, row, part: _Details.beforeSheets),
            ],
          ),
        ),
        // A worksheet takes the whole width of the list, not the width left
        // beside the box: its table holds one column of fields per column
        // of the sheet (task G of the trip build).
        ..._rowDetails(context, rows, row, part: _Details.sheets),
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: target + sizes.touchTargetSpacing,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: _rowDetails(
              context,
              rows,
              row,
              part: _Details.afterSheets,
            ),
          ),
        ),
      ],
    );
  }
}

/// The word of [state].
String stateText(AppLocalizations texts, AnswerState state) => switch (state) {
  AnswerState.notAnswered => texts.runStateNotAnswered,
  AnswerState.passed => texts.runStatePassed,
  AnswerState.failed => texts.runStateFailed,
  AnswerState.skipped => texts.runStateSkipped,
};

/// A header row: the diver, the date and the time, the location, the
/// buddy, or a value of the header (map of M5, E.2).
class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.rows, required this.row});

  final RunRowsContext rows;
  final RunRowView row;

  @override
  Widget build(BuildContext context) {
    final view = rows.view;
    final label = rowText(context, view, row);
    Widget text(RunText field, String? stored, {Decided<bool>? requirement}) =>
        RunTextField(
          stored: stored,
          label: label,
          spokenName: label,
          readOnly: rows.readOnly,
          requirement: requirement,
          save: (value) => rows.save(
            row.key,
            (runs, runId) => runs.saveRunText(runId, field, value),
          ),
        );
    final Widget? field = switch (row.field) {
      HeaderField.diver => text(RunText.diverName, view.diverName),
      HeaderField.location => text(
        RunText.location,
        view.location,
        requirement: const Known(false),
      ),
      HeaderField.buddy => text(
        RunText.buddy,
        view.buddy,
        requirement: const Known(false),
      ),
      HeaderField.date => RunDateTime(rows: rows, row: row, label: label),
      HeaderField.other || null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (field == null) Text(label, style: _style(context)) else field,
        ..._rowDetails(context, rows, row),
      ],
    );
  }
}

/// The date and the time of the run, pre-filled at the start and editable
/// by hand (REQUIREMENTS.md, "Execute a checklist": "The date needs to be
/// changeable by hand (it is a pre-filled editable field)"). Each change
/// that reads as a date, and a time or no time, is saved at once; no date
/// after today (decision D43 (s)). A date the repository refuses, because
/// a position of the unit would not hold exactly one cell at it (decision
/// D61 (a)), is said with the positions and a button that opens the unit;
/// the date of the run stays.
class RunDateTime extends StatefulWidget {
  /// The date of [row] of [rows], labelled [label].
  const RunDateTime({
    super.key,
    required this.rows,
    required this.row,
    required this.label,
  });

  /// The run.
  final RunRowsContext rows;

  /// The header row of the date.
  final RunRowView row;

  /// The label of the date, the text of the row.
  final String label;

  @override
  State<RunDateTime> createState() => _RunDateTimeState();
}

/// The date of a run is saved at each keystroke that gives a valid date
/// (decision D34), but only a date the diver SETTLES on can make the run "a
/// past checklist typed by hand" (REQUIREMENTS.md, line 172; his "a" to FU8,
/// docs/step-7/questions-for-arnaud.md line 85: "as soon as you change its
/// date to an earlier day"): the field reports every valid date its text
/// passes through, and "A caller must never tie anything irreversible to
/// one call" (lib/widgets/date_field/date_field.dart, `onChanged`). The
/// diver settles on a date by picking it in the calendar, or by leaving the
/// text of the date (another field, the calendar, the completion or the
/// abort, which take the focus first, or the screen left). The date it is
/// compared with is the date the run had when that change began (the
/// review of round B of his answers of 2026-12-25, M1).
class _RunDateTimeState extends State<RunDateTime> {
  late CalendarDate _date = widget.rows.view.head.date;
  late ClockTime? _time = widget.rows.view.head.time;
  RefusedCellsAtDate? _refused;
  RunSaveTrouble? _trouble;
  int _asked = 0;

  /// The date the run holds: the last date a save kept, or the last read.
  late CalendarDate _stored = widget.rows.view.head.date;

  /// While the diver types a date: the date the run had when that typing
  /// began, or null when no typed change is open.
  CalendarDate? _typedFrom;

  /// Has the focus while the text of the date or its calendar button has
  /// it.
  final FocusNode _dateFocus = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    _dateFocus.addListener(_dateFocusChanged);
  }

  @override
  void didUpdateWidget(RunDateTime old) {
    super.didUpdateWidget(old);
    final head = widget.rows.view.head;
    if (old.rows.view.head.date != head.date) {
      _date = head.date;
      _stored = head.date;
    }
    if (old.rows.view.head.time != head.time) _time = head.time;
  }

  @override
  void dispose() {
    _dateFocus.removeListener(_dateFocusChanged);
    // The screen goes while a typed date is still open: it is settled here,
    // straight in the queue (the screen is not told of a change while it is
    // taken down).
    final from = _typedFrom;
    _typedFrom = null;
    if (from != null && _date.isBefore(from)) {
      final date = _date;
      final time = _time;
      unawaited(
        widget.rows.queue.save(
          (runs, runId) =>
              runs.saveDateTime(runId, date, time, settledFrom: from),
        ),
      );
    }
    _dateFocus.dispose();
    super.dispose();
  }

  /// Whether the diver is typing in the text of the date: it has the focus.
  bool get _typing {
    final context = FocusManager.instance.primaryFocus?.context;
    return _dateFocus.hasFocus &&
        context != null &&
        context.mounted &&
        context.findAncestorStateOfType<EditableTextState>() != null;
  }

  void _dateFocusChanged() {
    if (!_dateFocus.hasFocus) _settleTyped();
  }

  /// The typed date open, if any, is the date the diver settles on. Only an
  /// earlier day can change the origin (RunOrigin.afterDateChange): any
  /// other date is already saved and needs no write.
  void _settleTyped() {
    final from = _typedFrom;
    _typedFrom = null;
    if (from != null && _date.isBefore(from)) {
      unawaited(_save(_date, _time, settledFrom: from));
    }
  }

  Future<void> _save(
    CalendarDate date,
    ClockTime? time, {
    CalendarDate? settledFrom,
  }) async {
    final asked = ++_asked;
    final outcome = await widget.rows.save(
      widget.row.key,
      (runs, runId) =>
          runs.saveDateTime(runId, date, time, settledFrom: settledFrom),
    );
    if (outcome case WriteDone(value: Saved())) _stored = date;
    if (!mounted || asked != _asked) return;
    setState(() {
      _refused = switch (outcome) {
        WriteDone(value: final RefusedCellsAtDate refused) => refused,
        _ => null,
      };
      _trouble = _refused == null ? troubleOf(outcome) : null;
    });
  }

  void _dateChanged(DateFieldResult result) {
    if (result case Parsed(value: final CalendarDate date)) {
      _date = date;
      if (_typing) {
        // A date the text passes through: saved, decides nothing yet.
        _typedFrom ??= _stored;
        unawaited(_save(date, _time));
      } else {
        // A date picked in the calendar: the diver settles on it.
        final from = _typedFrom ?? _stored;
        _typedFrom = null;
        unawaited(_save(date, _time, settledFrom: from));
      }
    }
  }

  void _timeChanged(TimeFieldResult result) {
    if (result case Parsed(:final value)) {
      _time = value;
      unawaited(_save(_date, value));
    }
  }

  String _timeError(AppLocalizations texts, ClockTimeError error) =>
      switch (error) {
        ClockTimeError.empty ||
        ClockTimeError.wrongShape => texts.runTimeErrorShape,
        ClockTimeError.hourOutOfRange => texts.runTimeErrorHour,
        ClockTimeError.minuteOutOfRange => texts.runTimeErrorMinute,
      };

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final rows = widget.rows;
    final head = rows.view.head;
    final target = Theme.of(context)
        .extension<FieldSizes>()!
        .runScreenTouchTarget;
    final style = _style(context);
    if (rows.readOnly) {
      final time = head.time;
      return MergeSemantics(
        child: Text(
          labelledValue(
            texts,
            widget.label,
            time == null
                ? head.date.format()
                : texts.runDateAndTime(head.date.format(), time.format()),
          ),
          style: style,
        ),
      );
    }
    final refused = _refused;
    final trouble = _trouble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The date picker opens from the button of the calendar: a field of
        // the list that has the focus lets it go when the calendar opens,
        // before the picker is put above the screen (decision D76 (a)). Only
        // then: a drag that starts on the date field scrolls the list and
        // keeps the keyboard of the field the diver was in (decision D80
        // (c); docs/step-7/reviews/m5/round-k6-review.md, "Should" 3). A
        // touch on the date field itself moves the focus there, as before.
        Focus(
          focusNode: _dateFocus,
          child: CalendarDateField(
            value: head.date,
            onChanged: _dateChanged,
            allowEmpty: false,
            label: widget.label,
            hint: widget.label,
            errorMessage: (error) => cellDateError(texts, error),
            calendarButtonLabel: texts.runDateCalendar,
            latest: context.read<AppDay>().today,
            minTouchTarget: target,
            onCalendarOpening: releaseFieldFocus,
          ),
        ),
        const SizedBox(height: 8),
        TimeField(
          value: head.time,
          onChanged: _timeChanged,
          allowEmpty: true,
          label: texts.runTimeLabel,
          errorMessage: (error) => _timeError(texts, error),
          minHeight: target,
        ),
        if (refused != null)
          RunMessage(
            texts.runDateRefused(
              _date.format(),
              [for (final p in refused.positions) p.position].join(', '),
            ),
          ),
        if (refused != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: TextButton.styleFrom(minimumSize: Size(target, target)),
              onPressed: () =>
                  unawaited(AppNavigation.openUnit(context, head.unitId)),
              child: Text(texts.runOpenUnit, style: style),
            ),
          ),
        if (trouble != null) RunMessage(troubleText(texts, trouble)),
      ],
    );
  }
}

/// One value of a row: a field per slot, in the order of the positions for
/// a value per cell (the order of the dive computer), each labelled with
/// its cell; a slot where nothing can be saved draws no field and says why;
/// the age of each cell for a value the application fills.
class RunValue extends StatelessWidget {
  /// The value [value] of [row].
  const RunValue({
    super.key,
    required this.rows,
    required this.row,
    required this.value,
  });

  /// The run.
  final RunRowsContext rows;

  /// The row that holds it.
  final RunRowView row;

  /// The value.
  final RunValueView value;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final language = rows.view.head.listLanguage;
    final label = switch (value.label) {
      Known(value: final LocalizedText text) => inLanguage(
        context,
        text,
        language,
      ),
      Undecided(:final question) => texts.runNotDecidedYet(question),
      _ => texts.runValueLabel,
    };
    final type = value.type;
    final children = <Widget>[
      if (type case Undecided(:final question))
        RunMessage(texts.runValueTypeNotDecided(question)),
      for (final slot in value.slots)
        _slot(context, texts, type.valueOrNull, slot, label),
      // A closed run, and a record: the ages are computed from the cells as
      // they are recorded today, which the closing does not store, so the
      // line says where they come from (decision D68 (c)). Nothing is added
      // on a run in progress.
      if (rows.readOnly &&
          type == const Known(ValueType.cellAgeFromInstallation))
        RunMessage(texts.runCellAgesFromToday),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final child in children)
            Padding(padding: const EdgeInsets.only(top: 8), child: child),
        ],
      ),
    );
  }

  Widget _slot(
    BuildContext context,
    AppLocalizations texts,
    ValueType? type,
    RunValueSlot slot,
    String label,
  ) {
    final position = slot.position;
    final shownLabel = position == null
        ? label
        : texts.runCellValue(position.position.toString(), label);
    final spoken = rows.spokenValueName(context, row, shownLabel);
    if (type == ValueType.cellAgeFromInstallation) {
      return RunCellAge(slot: slot);
    }
    final target = slot.target;
    if (target == null && !rows.readOnly) {
      return RunNoField(slot: slot);
    }
    switch (type) {
      case ValueType.number ||
          ValueType.cellMillivoltsInAir ||
          ValueType.cellMillivoltsInOxygen ||
          ValueType.battery:
        return RunNumberField(
          slot: slot,
          spec: value.spec,
          label: shownLabel,
          spokenName: spoken,
          readOnly: rows.readOnly,
          step: row.step,
          save: (v) => rows._saveNumber(row.key, slot, value.spec, v),
        );
      case ValueType.text:
        return RunTextField(
          stored: switch (slot.entry) {
            RunEntryText(:final text) => text,
            _ => null,
          },
          label: shownLabel,
          spokenName: spoken,
          readOnly: rows.readOnly,
          requirement: value.spec.required,
          step: row.step,
          missing: slot.blocksCompletion,
          judgements: slot.judgements,
          save: (text) => rows.save(
            row.key,
            (runs, runId) => runs.saveText(runId, target!, text),
          ),
        );
      case ValueType.hoursAndMinutes:
        return RunDurationField(
          slot: slot,
          spec: value.spec,
          label: shownLabel,
          spokenName: spoken,
          readOnly: rows.readOnly,
          step: row.step,
          save: (duration) => rows.save(
            row.key,
            (runs, runId) => runs.saveHoursAndMinutes(
              runId,
              target!,
              minutes: duration.$1,
              typedText: duration.$2,
            ),
          ),
        );
      case ValueType.choice ||
          ValueType.date ||
          ValueType.cellAgeFromInstallation ||
          null:
        // What the trip build cannot type is said where it would be
        // (decision D61 (k)), never an empty space.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(shownLabel, style: _style(context)),
            if (type != null) RunMessage(texts.runCannotBeTyped),
            RunJudgements(judgements: slot.judgements),
          ],
        );
    }
  }
}

/// A slot where nothing can be saved: why, from its position (a position
/// with no cell or with several cells at the date of the run, a cell that
/// takes no value), and what the view placed on it.
class RunNoField extends StatelessWidget {
  /// The slot [slot].
  const RunNoField({super.key, required this.slot});

  /// The slot.
  final RunValueSlot slot;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        RunMessage(positionText(texts, slot.position)),
        RunJudgements(judgements: slot.judgements),
      ],
    );
  }
}

/// Why nothing can be entered at [position].
String positionText(AppLocalizations texts, RunPosition? position) =>
    switch (position) {
      RunNoCellAtPosition(:final position) => texts.runCellNone(
        position.toString(),
      ),
      RunCellsAtPosition(:final position) => texts.runCellSeveral(
        position.toString(),
      ),
      RunCellAtPosition(:final position, :final takesNoValue?) =>
        texts.runCellTakesNoValue(
          position.toString(),
          notJudgedText(texts, takesNoValue),
        ),
      RunCellAtPosition() || null => texts.runNothingToEnter,
    };

/// The age of the cell of one position at the date of the run (row R10 of
/// the Sidewinder list: "the application shows the age of each cell from
/// its installation date"), with the warnings of its age judged at the date
/// of the run with the run's frozen cell types (REQUIREMENTS.md, "Utility":
/// the warning "is shown on the home screen, during the checklist and as a
/// notification"), and what the view placed on its slot. A record has no
/// fresh judgement: only the age and the dates.
class RunCellAge extends StatelessWidget {
  /// The age in [slot].
  const RunCellAge({super.key, required this.slot});

  /// The slot of one position.
  final RunValueSlot slot;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final position = slot.position;
    final cell = (position?.position ?? 0).toString();
    final entry = slot.entry;
    if (entry is! RunEntryCellAge) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          RunMessage(positionText(texts, position)),
          RunJudgements(judgements: slot.judgements),
        ],
      );
    }
    final installed = entry.installationDate;
    final age = entry.age;
    final count = age == null || !age.count.isValidInt
        ? null
        : age.count.toInt();
    final ageWords = count == null
        ? null
        : (age!.years ? texts.ageYears(count) : texts.ageMonths(count));
    final line = switch ((installed, ageWords)) {
      (final CalendarDate date, final String words) => texts.runCellAge(
        cell,
        words,
        date.format(),
      ),
      (final CalendarDate date, null) => texts.runCellAgeNotCounted(
        cell,
        date.format(),
      ),
      (null, _) => texts.runCellAgeNoDate(cell),
    };
    final judged = entry.judged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(line, style: _style(context)),
        if (judged != null)
          CellAgeWarnings(
            age: judged,
            dates: entry.dates,
            mode: CellAgeMode.cell,
            kind: entry.kind,
          ),
        RunJudgements(judgements: slot.judgements),
      ],
    );
  }
}

/// The timer of a timed step when no part draws it (map of M5, C.4;
/// decision D64 (b)): the duration in words from the timer the view
/// carries, whether the diver may keep going, the question or the reason
/// when there is no timer, what is stored of the last test, and the
/// judgement about the time held. No timer runs here, and nothing is
/// saved: the diver times the test.
class RunTimerFallback extends StatelessWidget {
  /// The timer [timed].
  const RunTimerFallback({super.key, required this.timed});

  /// The timer, as the view carries it.
  final RunTimedView timed;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = _style(context);
    final record = timed.record;
    final held = record.held;
    final lines = <Widget>[
      ...switch (timed.timer) {
        TimedRow(:final duration) => [
          Text(durationText(context, duration), style: style),
          Text(keepGoingText(texts, duration), style: style),
          RunMessage(texts.runTimerYourself),
        ],
        TimerNotDecided(:final why) => [
          RunMessage(texts.runTimerNotDecided(whyText(texts, why))),
        ],
        TimerNotSupported() => [RunMessage(texts.runTimerNotSupported)],
        NoTimer() => const <Widget>[],
      },
      if (held != null)
        Text(texts.runTimerHeld(heldText(held)), style: style)
      else if (record.startedAt != null)
        Text(texts.runTimerNotStopped, style: style),
      RunJudgements(judgements: timed.judgements),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: lines,
      ),
    );
  }
}

/// A worksheet at a row that fills some of its columns, when no part draws
/// it (map of M5, C.4; the contract of task S in
/// docs/step-7/reviews/m5/wave-1-round-2-report-z.md): for each position,
/// in the order of the dive computer, one number field per column the
/// diver fills at this row, each labelled with its cell and its column, and
/// the columns the application computes at this row as the view gives
/// them: a number as it is shown, nothing while a reading is missing (never
/// 0), a dash when the computation is not done, with ONE line under the
/// table for each reason; then the application texts of the worksheet.
/// Every field and every line takes the whole width of the list, one under
/// the other, each field named ABOVE it, never inside it: on a phone, no
/// column narrows a field or a box (decision D72 (b)).
class RunWorksheetFallback extends StatelessWidget {
  /// The worksheet [sheet] at [row].
  const RunWorksheetFallback({
    super.key,
    required this.rows,
    required this.row,
    required this.sheet,
  });

  /// The run.
  final RunRowsContext rows;

  /// The row that fills it.
  final RunRowView row;

  /// The worksheet.
  final RunWorksheetView sheet;

  /// The dash of a computation that is not done.
  static const String notDoneDash = '—';

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = _style(context);
    final language = rows.view.head.listLanguage;
    String columnLabel(RunWorksheetColumn column) => switch (column.label) {
      Known(value: final LocalizedText text) => inLanguage(
        context,
        text,
        language,
      ),
      Known() => texts.runValueLabel,
      Undecided(:final question) => texts.runNotDecidedYet(question),
    };
    final notDone = <(String, Why)>[];
    // Each child keyed by what it shows, its position and its column: a
    // computed cell that appears or goes above a field never builds again
    // the fields after it, which keep their focus, and a text whose save
    // failed keeps its "not saved" (docs/step-7/reviews/m5/
    // wave-2-review-s-state.md, "Should" 1).
    final children = <(String, Widget)>[];
    final title = sheet.title;
    if (title case Known(value: final LocalizedText text)) {
      children.add((
        'title',
        Semantics(
          header: true,
          child: Text(
            inLanguage(context, text, language),
            style: style?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ));
    }
    for (final line in sheet.lines) {
      final cell = line.position.position.toString();
      if (line.cells.length != sheet.columns.length) {
        children.add((
          'position.$cell',
          RunMessage(positionText(texts, line.position)),
        ));
        continue;
      }
      for (var i = 0; i < sheet.columns.length; i++) {
        final column = sheet.columns[i];
        if (!column.filledHere) continue;
        final label = texts.runCellValue(cell, columnLabel(column));
        final spoken = rows.spokenValueName(context, row, label);
        final place = 'cell.$cell.${column.columnId}';
        switch (line.cells[i]) {
          case RunWorksheetTyped(:final slot):
            children.add((
              place,
              slot.target == null && !rows.readOnly
                  ? RunNoField(slot: slot)
                  : RunNumberField(
                      slot: slot,
                      spec: column.spec,
                      label: label,
                      spokenName: spoken,
                      readOnly: rows.readOnly,
                      // Named above the field, never inside it (decision
                      // D72 (b)).
                      labelAbove: true,
                      step: row.step,
                      save: (v) =>
                          rows._saveNumber(row.key, slot, column.spec, v),
                    ),
            ));
          case RunWorksheetComputed(:final computation):
            switch (computation) {
              case ShownNumber(:final value):
                final shown = shownNumber(context, value);
                final unit = unitText(texts, column.spec.unit);
                children.add((
                  place,
                  Text(
                    labelledValue(
                      texts,
                      label,
                      unit == null
                          ? shown
                          : texts.runNumberWithUnit(shown, unit),
                    ),
                    style: style,
                  ),
                ));
              case ComputationNotDone(:final why):
                children.add((
                  place,
                  Text(labelledValue(texts, label, notDoneDash), style: style),
                ));
                final named = columnLabel(column);
                if (!notDone.any((n) => n.$1 == named && n.$2 == why)) {
                  notDone.add((named, why));
                }
              case ComputationMissing() || Computed():
                // Nothing while a reading is missing: never 0.
                break;
            }
          case RunWorksheetPrinted(:final text):
            children.add((
              place,
              Text(
                labelledValue(
                  texts,
                  label,
                  text == null ? '' : listText(context, text, language),
                ),
                style: style,
              ),
            ));
        }
      }
    }
    final notShown = <String>{};
    for (final (index, (column, why)) in notDone.indexed) {
      // A column that waits for a question says, as the part does, that
      // this version does not show it, once, naming no question (decision
      // D73 (e)).
      if (why is WaitsFor && !notShown.add(column)) continue;
      children.add((
        'notDone.$index',
        RunMessage(switch (why) {
          WaitsFor() => texts.worksheetColumnNotDecided(column),
          Because() => texts.runWorksheetNotDone(
            column,
            notJudgedText(texts, why),
          ),
        }),
      ));
    }
    for (final (index, shown) in sheet.shows.indexed) {
      children.add((
        'shows.$index',
        Text(
          listText(context, shown.text, rows.view.appTextsLanguage),
          style: style,
        ),
      ));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (place, child) in children)
            Padding(
              key: ValueKey('runWorksheet.$place'),
              padding: const EdgeInsets.only(top: 8),
              child: child,
            ),
        ],
      ),
    );
  }
}
