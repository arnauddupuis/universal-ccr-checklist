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

/// What a screen reads of a run: the view types of the runs repository
/// (`runs_repository.dart`), for the run screen, the parts of the timers
/// and of the worksheet, the closing screens and the history (decisions
/// D60, D61 (d), (e); docs/step-7/reviews/m5/trip-build-plan.md, section 4).
///
/// The repository DECIDES everything a screen must never compute itself:
/// which rows and values apply to the hardware of the unit (only those are
/// in the view), which cell stands at each position at the date of the run,
/// which warning sits on which value or step, whether "at least" or "not
/// judged" reads on it, what stops a completion, how a stored number reads
/// in the unit shown. A screen draws the view as it is, in its order; it
/// drops nothing and adds no judgement.
///
/// Pure Dart: no Flutter import, and no import of lib/data/db (the wall of
/// the screens, decisions D43 (ag), D48 (a)). This file holds no limit, no
/// level, no duration and no text a diver reads: every one of them comes
/// from the frozen copies of the run, the rules, or the diver's entries.
library;

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import '../../core/numbers/exact_decimal.dart';
import '../../rules/calendar.dart' show CalendarCount;
import '../../rules/computed.dart' show Computation, Computed;
import '../../rules/judgement.dart' show JudgedWarning, NotJudged, Why;
import '../../rules/redo_offer.dart' show PositiveCheckRow;
import '../../rules/run_input.dart'
    show AboutNothing, AnswerState, ValueSubject;
import '../../rules/timer_model.dart'
    show NoTimer, RowTimer, StepTimer, TimerRecord;
import '../format/format_model.dart'
    show
        CellKind,
        ChoiceOption,
        FormatUnit,
        HeaderField,
        RowKind,
        Tick,
        UnitBySetting,
        ValueType,
        WarningLevel;
import '../format/format_values.dart';
import 'cell_age_today.dart' show CellAgeToday, CellDatesToday;

export '../../rules/calendar.dart' show CalendarCount;
export '../../rules/computed.dart'
    show
        Computation,
        ComputationMissing,
        ComputationNotDone,
        Computed,
        ShownNumber;
export '../../rules/durations.dart'
    show
        DurationNotDecided,
        DurationResolution,
        KeepGoing,
        NoDuration,
        ResolvedDuration;
export '../../rules/judgement.dart'
    show
        AppliedLimitSpec,
        Because,
        JudgedWarning,
        NotJudged,
        NotJudgedReason,
        RunPlace,
        WaitsFor,
        WarningCause,
        Why;
export '../../rules/run_input.dart'
    show AboutBattery, AboutCell, AboutNothing, AnswerState, ValueSubject;
// The timer model (lib/rules/timer_model.dart): the types a timed view carries
// and the functions a part draws them with, WITHOUT the functions that build
// or settle a timer from a row of the file, so that a screen cannot derive a
// timer; the runs repository imports the model itself.
export '../../rules/timer_model.dart'
    hide rowTimerOf, settleTimers, timersAtClosing;
export '../format/format_values.dart'
    show Decided, Known, LocalizedText, Undecided;
export 'cell_age_today.dart';

// ------------------------------------------------------------- the run

/// The status of a run that exists. A cancelled run has no status: it is
/// deleted and reads as gone (REQUIREMENTS.md, "Checklists": "a cancelled
/// checklist is not recorded").
enum RunState {
  /// Being filled: every save is accepted.
  inProgress,

  /// Completed: immutable, nothing is saved any more.
  completed,

  /// Ended "Aborted / Do not dive": immutable, nothing is saved any more.
  aborted,
}

/// How a run was entered (the origin of a run, plan, "Data model": Run).
enum HowEntered {
  /// Run in the application.
  inApplication,

  /// A past checklist typed by hand (REQUIREMENTS.md, line 172): since his
  /// answer to FU8 of docs/step-7/questions-for-arnaud.md ("a": "as soon as
  /// you change its date to an earlier day"), a run whose date is an earlier
  /// day than the day it was started (decision D131 (c);
  /// `RunOrigin.ofRunInProgress`).
  typedByHand,

  /// A paper checklist scanned (milestone M9; nothing makes one yet).
  scanned,
}

/// What every screen shows of a run without its rows: the run in progress
/// on home and on the screen of a unit, a line of the history, the top of
/// the run screen and of the record.
final class RunHead extends FormatValue {
  /// The head of the run [runId] of the unit [unitId].
  const RunHead({
    required this.runId,
    required this.unitId,
    required this.unitName,
    required this.state,
    required this.date,
    required this.time,
    required this.listTitle,
    required this.listLanguage,
    required this.lastChangedAt,
    this.abortReason,
    this.howEntered = HowEntered.inApplication,
  });

  /// The run.
  final int runId;

  /// Its unit.
  final int unitId;

  /// The name of the unit as it is now (a unit can be renamed; the run keeps
  /// its unit, not its name).
  final String unitName;

  /// Its status.
  final RunState state;

  /// The date of the run, as the diver left it (pre-filled, editable while
  /// in progress: REQUIREMENTS.md, "Checklists"). The age of the cells and
  /// the cell at each position are judged at this date, never at today.
  final CalendarDate date;

  /// The time of the run, or null when none is kept.
  final ClockTime? time;

  /// The title of the list, from the run's own frozen copy of the checklist;
  /// null when that copy cannot be read (the screen then says the list
  /// cannot be read, never another title).
  final Decided<LocalizedText>? listTitle;

  /// The default language of the frozen checklist, the fallback of every
  /// text of [listTitle] and of the rows (`inLanguage`); null when the copy
  /// cannot be read.
  final String? listLanguage;

  /// The last time a field of the run was saved, in UTC.
  final DateTime lastChangedAt;

  /// The reason of an abort, as the diver typed it; null when none was given
  /// or kept, and for a run that was not aborted.
  final String? abortReason;

  /// How the run was entered: in the application, or a past checklist
  /// typed by hand while its date is an earlier day than the day it was
  /// started (his answer to FU8; the closing lines are then not shown,
  /// REQUIREMENTS.md line 172).
  final HowEntered howEntered;

  @override
  List<Object?> get props => [
    runId,
    unitId,
    unitName,
    state,
    date,
    time,
    listTitle,
    listLanguage,
    lastChangedAt,
    abortReason,
    howEntered,
  ];
}

/// A run with its rows, as one read of the repository gives it: the run
/// screen draws it, the closing screens read it, and the record of a past
/// run is one of it ([RunRecord.view]).
///
/// One view is ONE consistent read: the rows, the entries and the judgement
/// come from the same state of the database. While the run is in progress,
/// the judgement is the one the rules give NOW on what is stored (live, not
/// recorded); for a closed run it is what the closing recorded (see
/// [RunRecord]).
///
/// **A view always holds its judgement.** When the rules cannot judge a run
/// in progress (they throw on it), the read of the run gives
/// `RunUnreadable` (an abort is offered only for a run in progress), never
/// a view without its judgement: an empty judgement in a view always means
/// that the rules found nothing to say.
final class RunView extends FormatValue {
  /// A run.
  RunView({
    required this.head,
    required this.diverName,
    required this.location,
    required this.buddy,
    required this.notes,
    required this.unitCellCount,
    required this.appTextsLanguage,
    required List<RunRowView> headers,
    required List<RunSectionView> sections,
    List<RunJudgementView> unplaced = const [],
    List<RunBlocker> blockers = const [],
    List<String> skippedAtCompletion = const [],
    List<PositiveCheckRow> positiveChecks = const [],
  }) : headers = List.unmodifiable(headers),
       sections = List.unmodifiable(sections),
       unplaced = List.unmodifiable(unplaced),
       blockers = List.unmodifiable(blockers),
       skippedAtCompletion = List.unmodifiable(skippedAtCompletion),
       positiveChecks = List.unmodifiable(positiveChecks);

  /// The head: status, date, time, title, unit.
  final RunHead head;

  /// The diver's name, pre-filled at the start from the settings; null when
  /// empty.
  final String? diverName;

  /// The dive location (REQUIREMENTS.md, "Optional common fields"); null
  /// when empty.
  final String? location;

  /// The dive buddy; null when empty.
  final String? buddy;

  /// The free notes (REQUIREMENTS.md, "Free notes"), as typed; null when
  /// none were typed.
  final String? notes;

  /// The number of cells of the unit, frozen at the start of the run: the
  /// positions 1 to [unitCellCount] of every value per cell.
  final int unitCellCount;

  /// The default language of the run's frozen copy of the application
  /// texts, the fallback of every [RunAppText].
  final String appTextsLanguage;

  /// The header rows, in the order of the list.
  final List<RunRowView> headers;

  /// The sections, in the order of the list.
  final List<RunSectionView> sections;

  /// What the judgement holds whose place is no row of this view (a warning
  /// about the run as a whole: `notJudgedAtClosing`). Never dropped: the
  /// screen shows it at the top.
  final List<RunJudgementView> unplaced;

  /// What stops a completion now, in the order of the list (decision D61
  /// (g); REQUIREMENTS.md, "Mandatory" and "Optional steps"). Empty when the
  /// run can be completed, and always empty for a closed run. It is the
  /// same list that `RunsRepository.complete` would refuse with, from the
  /// same rules.
  final List<RunBlocker> blockers;

  /// The steps that a completion NOW would record as skipped, by their key
  /// ([RunRowView.key]), in the order of the list: the optional steps left
  /// unanswered (REQUIREMENTS.md, "Failed and skipped steps": "An optional
  /// step left unanswered when the checklist is completed is recorded as
  /// skipped"). The repository fills it from the completion rules (task L,
  /// lib/rules/completion.dart, `checkCompletion`), the same rules that
  /// `RunsRepository.complete` records with; the final confirmation lists
  /// them. Empty when [blockers] is not (no completion would be recorded),
  /// and always empty for a closed run (what it recorded as skipped is the
  /// state of its steps).
  final List<String> skippedAtCompletion;

  /// The rows of this view that have the role of the positive check, in the
  /// order of the list, each with the delay of the offer to redo it as the
  /// run's own frozen cell types file gives it (general rule GR3; decision
  /// D86 (b)): what the run screen asks `redoOfferAt` with, at its opening
  /// and at each return of the application to the front (REQUIREMENTS.md,
  /// line 169: "We can offer to redo the positive check [...] on every
  /// checklist that has a positive check."). The repository fills it from
  /// `positiveCheckRowsOf`, on the rows that apply to the unit; empty for a
  /// list with no such row. The delay travels with each row so that the
  /// screen reads it from the run's own copy, never from a number of its
  /// own; it is the same for every row of one run.
  ///
  /// With the settings of the phone (decision D117 (b); Arnaud's answer to
  /// R18): when the diver set a delay, each row carries THAT delay, in whole
  /// hours, with the rule GR3 of the run's file beside it, but only when
  /// the delay is within the largest one, the general rule GR14 of the cell
  /// types file AS IT APPLIES NOW (never the run's frozen file, which a run
  /// started before GR14 was shipped does not hold; when GR14 cannot be
  /// read, the delay set is not applied and the rows carry the delay of
  /// GR3, as when nothing is set), and only when
  /// that GR3 is usable (`withDiversDelay`): with a GR3 that is absent,
  /// undecided or of another form, the rows stay as GR3 makes them, and no
  /// offer is made. When the diver turned the offer off, the list is EMPTY
  /// (R18 (b): the offer never appears), whatever the list holds. When
  /// nothing is set, the rows carry the delay of GR3, as above. Read at
  /// each read of a run in progress; always the delay of GR3 for a closed
  /// run, which no offer is made on.
  final List<PositiveCheckRow> positiveChecks;

  /// Every row, headers first, then the rows of each section, in order.
  Iterable<RunRowView> get rows sync* {
    yield* headers;
    for (final section in sections) {
      yield* section.rows;
    }
  }

  /// The value [valueKey] of any row of this view, or null when no row of
  /// the view has it (a value whose hardware does not apply is not in the
  /// view). For a placeholder of a text that shows a value of another row
  /// ([RunRowView.text]).
  RunValueView? valueOf(String valueKey) {
    for (final row in rows) {
      for (final value in row.values) {
        if (value.valueKey == valueKey) return value;
      }
    }
    return null;
  }

  /// The timers of the view, one per row that has one, in the order of the
  /// rows: each step key with the timer and the record that its
  /// [RunRowView.timed] carries. What `settleStepTimers` (when the screen
  /// opens or comes back) and `stepTimersAtClosing` (before a completion or
  /// an abort, decision D61 (h)) take: the timers are settled from what the
  /// view carries, never built again.
  List<StepTimer> get stepTimers => [
    for (final row in rows)
      if (row.timed case final timed?)
        StepTimer(stepKey: row.key, timer: timed.timer, record: timed.record),
  ];

  /// Whether a warning at the critical level would be recorded if the run
  /// were closed now (for a closed run: was recorded): a warning drawn as
  /// [RunWarningAt] or [RunWarningAtLeast] whose level is critical, anywhere
  /// in the view (the run, its rows, timers, values, worksheets). An "at least"
  /// below critical does not count: the critical variant of the final
  /// confirmation is offered only for a critical warning that will be
  /// recorded (decision D61 (g); REQUIREMENTS.md, "Warning levels": "When a
  /// checklist has a critical warning, the final confirmation says so and
  /// offers "Aborted / Do not dive" first").
  bool get hasCriticalWarning => _allJudgements.any(
    (j) => switch (j) {
      RunWarningAt(:final warning) || RunWarningAtLeast(:final warning) =>
        warning.level == WarningLevel.critical,
      RunNotJudged() => false,
    },
  );

  Iterable<RunJudgementView> get _allJudgements sync* {
    yield* unplaced;
    for (final row in rows) {
      yield* row.judgements;
      yield* row.timed?.judgements ?? const <RunJudgementView>[];
      for (final value in row.values) {
        for (final slot in value.slots) {
          yield* slot.judgements;
        }
      }
      for (final sheet in row.worksheets) {
        for (final line in sheet.lines) {
          for (final cell in line.cells) {
            if (cell case RunWorksheetTyped(:final slot)) {
              yield* slot.judgements;
            }
          }
        }
      }
    }
  }

  @override
  List<Object?> get props => [
    head,
    diverName,
    location,
    buddy,
    notes,
    unitCellCount,
    appTextsLanguage,
    headers,
    sections,
    unplaced,
    blockers,
    skippedAtCompletion,
    positiveChecks,
  ];
}

/// A section of the list.
final class RunSectionView extends FormatValue {
  /// The section [id] with its [rows].
  RunSectionView({
    required this.id,
    required this.title,
    required List<RunRowView> rows,
  }) : rows = List.unmodifiable(rows);

  /// Its identifier in the frozen checklist.
  final String id;

  /// Its title; a known null means a section with no title.
  final Decided<LocalizedText?> title;

  /// Its rows that apply to the unit, in order.
  final List<RunRowView> rows;

  @override
  List<Object?> get props => [id, title, rows];
}

// ------------------------------------------------------------- the rows

/// One row of the frozen checklist that applies to the unit of the run.
///
/// A row whose hardware does not apply to the options frozen with the run is
/// not in the view (REQUIREMENTS.md, "Optional or configuration-dependent
/// items"); a row whose hardware the sheet has not decided is in it, with
/// [appliesNotDecided] (decision D61 (g): an undecided item counts as
/// applying).
final class RunRowView extends FormatValue {
  /// A row.
  RunRowView({
    required this.key,
    required this.kind,
    required List<Decided<LocalizedText>> text,
    this.number,
    this.parentKey,
    this.field,
    this.step,
    List<RunValueView> values = const [],
    this.valuesNotDecided,
    this.timed,
    List<RunWorksheetView> worksheets = const [],
    List<String> printedDurations = const [],
    List<RunAppText> shows = const [],
    List<RunJudgementView> judgements = const [],
    this.appliesNotDecided,
  }) : text = List.unmodifiable(text),
       values = List.unmodifiable(values),
       worksheets = List.unmodifiable(worksheets),
       printedDurations = List.unmodifiable(printedDurations),
       shows = List.unmodifiable(shows),
       judgements = List.unmodifiable(judgements);

  /// The identifier of the row in the frozen checklist: the step key of
  /// every save about it.
  final String key;

  /// Its kind; undecided when the sheet has not decided it (the screen then
  /// says so and draws no control).
  final Decided<RowKind> kind;

  /// Its text, one entry per printed cell, placeholders as the file writes
  /// them; the language fallback is [RunHead.listLanguage].
  ///
  /// **A placeholder** `{<valueKey>}` shows the value of that key, which may
  /// belong to ANOTHER row: row R9 of the Sidewinder list writes
  /// `{sidewinder.V1}`, the planned depth typed at its header row R4, and
  /// has no value of its own. The screen gets it with
  /// [RunView.valueOf]`(valueKey)` and shows the entry of its one slot as
  /// it shows it elsewhere: a [RunEntryNumber] is already in the unit of its
  /// [RunNumberSpec.unit] (a depth in feet under the Imperial setting: the
  /// conversion is the repository's), shown with that unit; a
  /// [RunEntryTyping] shows its text as typed; a [RunEntryEmpty] shows a
  /// blank, never 0 and never a guess. A key that [RunView.valueOf] does not
  /// find shows a blank too.
  final List<Decided<LocalizedText>> text;

  /// The number the diver reads beside the row, the same on the run screen,
  /// the final confirmation and the record (uiux R5.15): the place of the
  /// row among the rows of kind step and reminder of the frozen list, in
  /// order, from 1, rows whose hardware does not apply counted too so that a
  /// step keeps its number on every unit. Null for the other kinds.
  final int? number;

  /// The row it is shown under (a note under its step), or null.
  final String? parentKey;

  /// The field of a header row, or null.
  final HeaderField? field;

  /// The tick and the state of a row that has one; null for a row with no
  /// tick (a header, a note, a reminder: REQUIREMENTS.md, "Steps in the
  /// water": "shown in place, without a tick").
  final RunStepView? step;

  /// The values of the row that apply to the unit, in order.
  final List<RunValueView> values;

  /// When the sheet has not decided whether the row has values: the
  /// question; null otherwise.
  final Why? valuesNotDecided;

  /// The timer of the row: null when `rowTimerOf` gives `NoTimer` (a row
  /// with no duration); otherwise the timer built once by the repository,
  /// with what is stored of it ([RunTimedView]).
  final RunTimedView? timed;

  /// The worksheets whose columns this row fills, with the whole table as it
  /// stands (REQUIREMENTS.md, "Linearity worksheet": "shown at the relevant
  /// steps of the checklist").
  final List<RunWorksheetView> worksheets;

  /// The durations as the form prints them, to show beside the row.
  final List<String> printedDurations;

  /// The application texts shown with the row, from the run's frozen copy.
  final List<RunAppText> shows;

  /// The judgement placed on the row itself and on no value: a failed step,
  /// a rule about the step. Drawn under the row by the run screen. The
  /// judgement about the timer is in [RunTimedView.judgements], and the
  /// judgement about a value in its [RunValueSlot.judgements].
  final List<RunJudgementView> judgements;

  /// When the sheet has not decided whether the row applies to the hardware
  /// of the unit: why; the row is shown and counted as applying.
  final Why? appliesNotDecided;

  @override
  List<Object?> get props => [
    key,
    kind,
    text,
    number,
    parentKey,
    field,
    step,
    values,
    valuesNotDecided,
    timed,
    worksheets,
    printedDurations,
    shows,
    judgements,
    appliesNotDecided,
  ];
}

/// The tick of a row and the state the diver gave it.
final class RunStepView extends FormatValue {
  /// A tick of [tick], in [state].
  const RunStepView({required this.tick, required this.state});

  /// How the tick behaves: mandatory or optional; undecided when the sheet
  /// has not decided it.
  final Decided<Tick> tick;

  /// The state stored: not answered, passed, failed or skipped
  /// (REQUIREMENTS.md, "Failed and skipped steps").
  final AnswerState state;

  /// Whether the screen may offer "Skipped / not applicable": only on a step
  /// KNOWN to be optional (REQUIREMENTS.md: "A step that is not optional
  /// cannot be skipped."); an undecided tick offers no skip.
  bool get maySkip => tick == const Known<Tick>(Tick.optional);

  @override
  List<Object?> get props => [tick, state];
}

/// A text of the run's frozen copy of the application texts, shown with a
/// row or a worksheet (TX10, TX11). Its language fallback is
/// [RunView.appTextsLanguage].
final class RunAppText extends FormatValue {
  /// The text [id].
  const RunAppText({required this.id, required this.text});

  /// Its identifier in the application texts file.
  final String id;

  /// The text; undecided when its sheet has not decided it.
  final Decided<LocalizedText> text;

  @override
  List<Object?> get props => [id, text];
}

// ------------------------------------------------------------- the values

/// The unit a number is typed and shown in.
sealed class RunUnit extends FormatValue {
  const RunUnit();
}

/// A unit of the file: mV, V, bar, %, min, h... (REQUIREMENTS.md, "Units":
/// pressures always in bar, PO2 always in bar).
final class RunUnitOfFile extends RunUnit {
  /// [unit].
  const RunUnitOfFile(this.unit);

  /// The unit.
  final FormatUnit unit;

  @override
  List<Object?> get props => [unit];
}

/// A number with no unit.
final class RunNoUnit extends RunUnit {
  /// No unit.
  const RunNoUnit();

  @override
  List<Object?> get props => const [];
}

/// A unit that follows the Metric or Imperial setting of the application
/// (REQUIREMENTS.md, "Units": "the Imperial setting only changes depths to
/// feet"), as the setting stood when the view was read.
final class RunUnitBySetting extends RunUnit {
  /// [quantity] under [system].
  const RunUnitBySetting(this.quantity, this.system);

  /// What the number measures.
  final UnitBySetting quantity;

  /// The setting.
  final RunSystem system;

  @override
  List<Object?> get props => [quantity, system];
}

/// A unit that the sheet has not decided (the weight of row R24 until
/// question Q9 is answered: decision D61 (c)). The number is stored as
/// typed, with no conversion and no judgement; the screen says "Unit not
/// decided yet" with the question.
final class RunUnitNotDecided extends RunUnit {
  /// Not decided, [why].
  const RunUnitNotDecided(this.why);

  /// The question it waits for.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// The key of the wait of a depth or a weight while the diver has not
/// chosen the Metric or Imperial setting yet (REQUIREMENTS.md gives no
/// default: "Units: a setting, Metric or Imperial."): the unit of such a
/// value is `RunUnitNotDecided(WaitsFor(unitsSettingNotChosenKey))`, never a
/// default, and a number typed there is kept as its text with no number
/// (judged as missing), so that no number is ever stored in a unit nobody
/// chose. It is not a question of a content sheet: the run screen says, on
/// a field whose unit waits for it, to choose the setting in the settings
/// (decision D65 (f)).
const String unitsSettingNotChosenKey = 'settings.measurementSystem';

/// The Metric or Imperial setting, as a view reads it.
enum RunSystem {
  /// Metric.
  metric,

  /// Imperial.
  imperial,
}

/// How a number is typed: its unit, its decimals, whether it must be filled.
/// Shared by a value of a row and a column of a worksheet, so that the one
/// number field of the application applies the same rules to both.
final class RunNumberSpec extends FormatValue {
  /// A number in [unit].
  const RunNumberSpec({
    required this.unit,
    required this.required,
    this.maxDecimals,
  });

  /// The unit it is typed and shown in.
  final RunUnit unit;

  /// Whether the value must be filled when its step is passed (REQUIREMENTS.md,
  /// "Mandatory": "A mandatory value of an optional step is needed only when
  /// the step is ticked"); undecided when the sheet has not decided it.
  final Decided<bool> required;

  /// The largest number of decimals the file accepts; null when it gives
  /// none (decision D21: the application's own rule applies).
  final int? maxDecimals;

  @override
  List<Object?> get props => [unit, required, maxDecimals];
}

/// One value of a row that applies to the unit.
final class RunValueView extends FormatValue {
  /// The value [valueKey].
  RunValueView({
    required this.valueKey,
    required this.type,
    required this.spec,
    required List<RunValueSlot> slots,
    this.label,
    List<ChoiceOption> options = const [],
  }) : slots = List.unmodifiable(slots),
       options = List.unmodifiable(options);

  /// Its identifier in the frozen checklist: the value key of every save
  /// about it.
  final String valueKey;

  /// Its type; undecided when the sheet has not decided it (no field then).
  final Decided<ValueType> type;

  /// How it is typed. For a value that is not a number, [RunNumberSpec.unit]
  /// is [RunNoUnit] and only [RunNumberSpec.required] reads.
  final RunNumberSpec spec;

  /// The label beside the field; a known null or null means none.
  final Decided<LocalizedText?>? label;

  /// The options of a choice, in order.
  final List<ChoiceOption> options;

  /// Where it is entered: ONE slot for a value about nothing or about a
  /// battery; one slot per position, 1 to [RunView.unitCellCount] in that
  /// order, for a value per cell (the order of the dive computer:
  /// REQUIREMENTS.md, "Linearity worksheet").
  final List<RunValueSlot> slots;

  @override
  List<Object?> get props => [valueKey, type, spec, label, options, slots];
}

/// What one save of a value names: the row, the value (or the worksheet
/// column), and what it is about.
final class RunValueTarget extends FormatValue {
  /// The value [valueKey] of the row [stepKey], about [subject].
  const RunValueTarget({
    required this.stepKey,
    required this.valueKey,
    this.subject = const AboutNothing(),
  });

  /// The row that holds the value, or that fills the worksheet column.
  final String stepKey;

  /// The value of the row, or the worksheet column.
  final String valueKey;

  /// The cell ([AboutCell], from [RunCellAtPosition.cellId]), the battery
  /// ([AboutBattery], with the identifier of the battery in the model file,
  /// for example `sidewinder.B1`, never a translated name), or nothing.
  final ValueSubject subject;

  @override
  List<Object?> get props => [stepKey, valueKey, subject];
}

/// One place where a value is entered: the value of a row, or the value of
/// one position for a value per cell, or one cell of a worksheet column.
final class RunValueSlot extends FormatValue {
  /// A slot.
  RunValueSlot({
    required this.position,
    required this.entry,
    this.target,
    this.blocksCompletion = false,
    List<RunJudgementView> judgements = const [],
  }) : judgements = List.unmodifiable(judgements);

  /// The cell at this position for a value per cell; null for a value that
  /// is not per cell. In a run in progress, the cell at the position at the
  /// date of the run; in a record, the cell STORED WITH THE VALUE when it
  /// was written ([RunRecord]).
  final RunPosition? position;

  /// What the save of this slot names; null when nothing can be saved here:
  /// a position with no cell or two cells at the date of the run, a cell
  /// that takes no value ([RunCellAtPosition.takesNoValue]), the age of a
  /// cell ([RunEntryCellAge], row R10: filled by the application, never
  /// typed), and every slot of a closed run. The screen then draws no field
  /// and says why from [position] or [entry].
  final RunValueTarget? target;

  /// What is stored, as the screen shows it.
  final RunEntry entry;

  /// Whether this slot is one of [RunView.blockers] now: a value required
  /// now (its step is passed, its requirement holds or is not decided) that
  /// is not present. The screen marks it as missing; before the step is
  /// passed, a required value is shown as "Required" only (decision D46 (a)).
  final bool blocksCompletion;

  /// The judgement placed on this value: every warning and every "not
  /// judged" whose place is it (decision D61 (f): "The widget that draws a
  /// value draws every warning placed on that value"), the cell-age
  /// warnings that the rules place on the first value about a cell
  /// included.
  final List<RunJudgementView> judgements;

  @override
  List<Object?> get props => [
    position,
    target,
    entry,
    blocksCompletion,
    judgements,
  ];
}

/// What a slot holds, as the screen shows it.
sealed class RunEntry extends FormatValue {
  const RunEntry();
}

/// Nothing stored (or a value cleared).
final class RunEntryEmpty extends RunEntry {
  /// Empty.
  const RunEntryEmpty();

  @override
  List<Object?> get props => const [];
}

/// A number typed, whole or with decimals, and complete (not half typed:
/// that is a [RunEntryTyping]): [number], in the unit of the slot's
/// [RunNumberSpec.unit] (a depth stored in metres reads in feet under the
/// Imperial setting: the conversion is the repository's).
final class RunEntryNumber extends RunEntry {
  /// [number].
  const RunEntryNumber(this.number);

  /// The number, in the unit shown.
  final ExactDecimal number;

  @override
  List<Object?> get props => [number];
}

/// A duration in hours and minutes that is complete (a value of the type
/// `hoursAndMinutes`; decision D91 (a)): [minutes], its WHOLE NUMBER OF
/// MINUTES (hours x 60 + minutes), 0 or more. It is its own kind of entry,
/// never a [RunEntryNumber], so that no place prints it as a bare number:
/// a screen writes it in hours and minutes.
///
/// What else a value of this type reads as (decision D91 (d)): a duration
/// not complete yet, the minutes field holding 60 or more, is a
/// [RunEntryTyping] whose text has the form of [typedOf] (the hours as
/// typed, a colon, the minutes as typed: "1:75", ":75"), judged as missing
/// (decision D61 (b)); nothing is a [RunEntryEmpty]; anything else the
/// columns hold for such a value is a [RunEntryUnreadable], never a
/// duration made up from it.
final class RunEntryHoursAndMinutes extends RunEntry {
  /// [minutes], never negative.
  const RunEntryHoursAndMinutes(this.minutes)
    : assert(minutes >= 0, 'a duration is never negative');

  /// The most digits the field of the hours takes: an engineering bound of
  /// the field (decision D5), not a value of the domain. A text of
  /// [RunEntryTyping] with more digits of hours is not of the form of
  /// [typedOf].
  static const int hoursDigits = 3;

  /// The most digits the field of the minutes takes, which hold 0 to 59.
  static const int minutesDigits = 2;

  /// The minutes in an hour (a definition of the units, not a value of the
  /// domain).
  static const int minutesPerHour = 60;

  /// The whole number of minutes.
  final int minutes;

  /// The whole hours of [minutes].
  int get hours => minutes ~/ minutesPerHour;

  /// The minutes left after the whole [hours], 0 to 59.
  int get minutesOfHour => minutes % minutesPerHour;

  /// The two fields of a duration not complete yet, read from [text]:
  /// (hours, minutes), each as typed, when [text] has the form of decision
  /// D91 (b) and (d) (digits, at most [hoursDigits] of them; a colon; at
  /// most [minutesDigits] digits); null for any other text.
  static (String, String)? typedOf(String text) {
    final match = _typed.firstMatch(text);
    if (match == null) return null;
    return (match.group(1)!, match.group(2)!);
  }

  static final RegExp _typed = RegExp(
    '^([0-9]{0,$hoursDigits}):([0-9]{0,$minutesDigits})\$',
  );

  @override
  List<Object?> get props => [minutes];
}

/// A value that the run stores in a form this version of the application
/// cannot read for its type (decision D91 (d): for a value in hours and
/// minutes, a number whose scale is not 0, a negative number, a text that
/// is not of the form of [RunEntryHoursAndMinutes.typedOf], a number AND a
/// text). It carries nothing, so that no place can show a value made up
/// from it: a screen says that the stored value cannot be read.
final class RunEntryUnreadable extends RunEntry {
  /// Unreadable.
  const RunEntryUnreadable();

  @override
  List<Object?> get props => const [];
}

/// A number being typed that is not a number yet ("9.", "13,"), kept as
/// [text] exactly as the diver left it, and judged as MISSING (decision D61
/// (b)): what is judged is what the screen shows.
final class RunEntryTyping extends RunEntry {
  /// [text], as typed.
  const RunEntryTyping(this.text);

  /// The text, as typed.
  final String text;

  @override
  List<Object?> get props => [text];
}

/// A text typed.
final class RunEntryText extends RunEntry {
  /// [text].
  const RunEntryText(this.text);

  /// The text, as typed.
  final String text;

  @override
  List<Object?> get props => [text];
}

/// An option chosen: [optionId], one of [RunValueView.options].
final class RunEntryChoice extends RunEntry {
  /// [optionId].
  const RunEntryChoice(this.optionId);

  /// The identifier of the option.
  final String optionId;

  @override
  List<Object?> get props => [optionId];
}

/// The age of the cell at the date of the run, filled by the application
/// and never typed (a value of type `cellAgeFromInstallation`, Sidewinder
/// row R10): no number and no text is ever stored for it. In one case only
/// a row is stored at it: a run aborted before any value about a cell
/// stores, for each cell whose age the screen showed a warning of, a value
/// with no number and no text, which the recorded warning of its age points
/// to (docs/step-7/rules.md, 2.8, "An abort before any reading";
/// docs/step-7/database.md, "Closing a run with its warnings"). Its
/// [installationDate], [age] and [dates] are computed at the date of the
/// run from the cell as it is recorded TODAY, in a run in progress and in
/// a record alike: the closing stores no installation date, so in a record
/// they are not what the run stored and not part of its fingerprint (see
/// [RunRecord]; decision D68 (c)).
final class RunEntryCellAge extends RunEntry {
  /// The age of a cell.
  const RunEntryCellAge({
    required this.installationDate,
    required this.age,
    required this.dates,
    this.judged,
    this.kind,
  });

  /// The installation date of the cell; null when it has none.
  final CalendarDate? installationDate;

  /// The whole count of months (or years, by the unit of the value) from
  /// the installation date to the date of the run; null when it cannot be
  /// counted (no installation date, a unit that is not decided).
  final CalendarCount? age;

  /// In a run in progress: the age judged at the DATE OF THE RUN with the
  /// run's FROZEN cell types, as the widget of the cell ages draws it
  /// (REQUIREMENTS.md, "Utility": "The warning is shown on the home screen,
  /// during the checklist and as a notification"); never null.
  ///
  /// In a record ([RunRecord]): ALWAYS null. A record shows as the judgement
  /// of the age only what was RECORDED at the closing: the warnings about
  /// the age of this cell that the closing recorded are in the
  /// [RunValueSlot.judgements] of the slot,
  /// like every recorded warning, and nothing is judged again (the rules
  /// judge the age of a cell only through a value stored about it, so a
  /// fresh judgement could show a warning the closing never recorded).
  final CellAgeToday? judged;

  /// The dates of the age limits of the cell, with the same frozen types.
  final CellDatesToday dates;

  /// In a run in progress: the kind of the cell type of the cell that the
  /// run gives this position at its date, read where [judged] is read, from
  /// the run's FROZEN cell types, never from the cell types or the cells of
  /// today: [Known] galvanic or solid state, [Undecided] when the sheet
  /// leaves it open, null when the frozen cell types do not hold the type.
  /// The same type and meaning as the kind that the home screen hands to
  /// the widget of the cell ages (`CellView.kind`), so that a checklist in
  /// progress says the same words as the home screen for the same cell
  /// (REQUIREMENTS.md, "Utility": "The warning is shown on the home screen,
  /// during the checklist and as a notification"; decision D101 (a)).
  ///
  /// In a record ([RunRecord]): null, like [judged]: a record draws no
  /// fresh judgement of the age, so nothing reads a kind there.
  final Decided<CellKind>? kind;

  @override
  List<Object?> get props => [installationDate, age, judged, dates, kind];
}

// ------------------------------------------------------------- the cells

/// Which cell stands at one position of the unit at the date of the run
/// (REQUIREMENTS.md, "Checklists": "A checklist dated in the past: its
/// millivolts belong to the cells that were installed at that date"). Never
/// guessed: one cell, none, or two.
///
/// In a run in progress the repository reads it from the cells of the unit
/// at the date of the run. In a RECORD, a value per cell is placed by the
/// cell and the position STORED WITH THE VALUE when it was written
/// (`answer_values.cell_position`, which the past record keeps whatever a
/// later correction of the cells), never by the cells of the unit as they
/// are today, so a cell corrected later never moves or hides a value of the
/// history; only a position that no value of the run is about is named from
/// the cells at the date of the run as they are recorded today
/// ([RunRecord]).
sealed class RunPosition extends FormatValue {
  const RunPosition(this.position);

  /// The position, from 1.
  final int position;
}

/// Exactly one cell at the position: a value about it can be saved, unless
/// [takesNoValue].
final class RunCellAtPosition extends RunPosition {
  /// The cell [cellId] at [position].
  const RunCellAtPosition(
    super.position, {
    required this.cellId,
    this.takesNoValue,
  });

  /// The cell: the subject of every save at this position.
  final int cellId;

  /// When the layer takes no value about this cell (its cell type has a kind
  /// that is not decided): why; the screen draws no field and says so.
  /// Null when the cell takes values.
  final Why? takesNoValue;

  @override
  List<Object?> get props => [position, cellId, takesNoValue];
}

/// No cell installed at the position at the date of the run. A run never
/// starts, and its date never changes, while a position is in this state
/// (decision D61 (a)); a view can still meet it, and says so.
final class RunNoCellAtPosition extends RunPosition {
  /// No cell at [position].
  const RunNoCellAtPosition(super.position);

  @override
  List<Object?> get props => [position];
}

/// Two cells or more installed at the position at the date of the run (the
/// day of a change, a cell with no installation date): which one was read
/// is not guessed.
final class RunCellsAtPosition extends RunPosition {
  /// The cells [cellIds] at [position].
  RunCellsAtPosition(super.position, {required List<int> cellIds})
    : cellIds = List.unmodifiable(cellIds);

  /// The cells.
  final List<int> cellIds;

  @override
  List<Object?> get props => [position, cellIds];
}

// ------------------------------------------------------------- judgement

/// One judgement to draw on a value, a step, a timer or the run: one of the
/// three ways a judgement reads (decision D37; docs/HANDOFF.md, "Kept for
/// later from M3"). A screen switches on the three, with no default.
sealed class RunJudgementView extends FormatValue {
  const RunJudgementView();
}

/// A warning at exactly its level: info, warning or critical
/// (REQUIREMENTS.md, "Warning levels").
final class RunWarningAt extends RunJudgementView {
  /// [warning], at its level.
  const RunWarningAt(this.warning);

  /// The warning: level, cause, limit applied.
  final JudgedWarning warning;

  @override
  List<Object?> get props => [warning];
}

/// A warning at AT LEAST its level: a part of its limit, level or tick is
/// left open by its sheet, and every answer of the open parts raises at
/// least [warning]'s level (decision D37 (c)). Never shown as a decided
/// level. For a recorded row whose limit was open, the record reads the
/// same.
final class RunWarningAtLeast extends RunJudgementView {
  /// [warning], at least its level, higher perhaps for [mayBeHigher].
  RunWarningAtLeast(this.warning, {required List<Why> mayBeHigher})
    : mayBeHigher = List.unmodifiable(mayBeHigher) {
    if (mayBeHigher.isEmpty) {
      throw ArgumentError.value(
        mayBeHigher,
        'mayBeHigher',
        'an "at least" says why its level may be higher',
      );
    }
  }

  /// The warning, at the lowest level that every answer raises.
  final JudgedWarning warning;

  /// Why the level may be higher: the question of each open part, or the
  /// reason. Never empty.
  final List<Why> mayBeHigher;

  @override
  List<Object?> get props => [warning, mayBeHigher];
}

/// Something that could not be judged, and why: the question of the sheet
/// it waits for ("not decided yet") or a reason ("cannot be judged"). Drawn
/// in a neutral box, with no colour of a level.
final class RunNotJudged extends RunJudgementView {
  /// [entry].
  const RunNotJudged(this.entry);

  /// What could not be judged, and why.
  final NotJudged entry;

  @override
  List<Object?> get props => [entry];
}

// ------------------------------------------------------------- timers

/// The timer of a timed step (REQUIREMENTS.md, "Timed steps", "End of a
/// timer"): the timer of the row, and what is stored of the last test.
///
/// **The timer is built ONCE**, by the runs repository: [timer] is what
/// `rowTimerOf` (lib/rules/timer_model.dart) gives on the run's FROZEN row
/// and FROZEN cell types. A screen or a part never derives a timer again
/// (from the row, its text, [RunRowView.printedDurations] or anything
/// else): it draws from [timer] and [record] with the functions of the
/// model (`timerPhase`, `canStart`, `canStop`, `startTimer`, `stopTimer`,
/// `settleTimer`, `chooseKeepGoing`, `keptGoingFor`), writes what they
/// return through `saveTimer`, and settles the timers of the run from
/// [RunView.stepTimers]. So what is shown and what is stored come from one
/// timer.
///
/// The alert at its end is named by the [RunRowView.number] of its row
/// (`TimerAlert.slot`): a timed row whose number is null gets no alert.
final class RunTimedView extends FormatValue {
  /// A timer: [timer] with what is stored of it, [record]. Throws an
  /// [ArgumentError] for a [NoTimer]: a row with no timer has no timed view.
  RunTimedView({
    required this.timer,
    required this.record,
    List<RunJudgementView> judgements = const [],
  }) : judgements = List.unmodifiable(judgements) {
    if (timer is NoTimer) {
      throw ArgumentError.value(
        timer,
        'timer',
        'a row with no timer has no timed view',
      );
    }
  }

  /// The timer of the row: a `TimedRow` (its duration, kind, exact length
  /// and whether "keep going" is offered), a `TimerNotDecided` (the
  /// question it waits for: no Start button) or a `TimerNotSupported` (why
  /// this version cannot time it). Never a [NoTimer].
  final RowTimer timer;

  /// What the run stores of the last test: when it was started (UTC), and
  /// the time really held, null while it runs; [TimerRecord.none] when no
  /// timer ran (never a time held of zero for a timer that never ran).
  final TimerRecord record;

  /// The judgement about the time held (`timedTestStopped`): drawn by the
  /// timer part, or by the run screen when there is no timer part
  /// (`RunRowParts.timer` gives null).
  final List<RunJudgementView> judgements;

  @override
  List<Object?> get props => [timer, record, judgements];
}

// ------------------------------------------------------------- worksheets

/// A worksheet as it stands, at one row that fills some of its columns
/// (REQUIREMENTS.md, "Linearity worksheet": "it cannot be filled in one
/// go").
final class RunWorksheetView extends FormatValue {
  /// The worksheet [worksheetId] at the row that holds this view.
  RunWorksheetView({
    required this.worksheetId,
    required this.title,
    required List<RunWorksheetColumn> columns,
    required List<RunWorksheetLine> lines,
    List<RunAppText> shows = const [],
  }) : columns = List.unmodifiable(columns),
       lines = List.unmodifiable(lines),
       shows = List.unmodifiable(shows);

  /// Its identifier in the frozen model.
  final String worksheetId;

  /// Its title; a known null means none.
  final Decided<LocalizedText?> title;

  /// Every column, in order.
  final List<RunWorksheetColumn> columns;

  /// One line per position, 1 to [RunView.unitCellCount], in that order.
  final List<RunWorksheetLine> lines;

  /// The application texts of the worksheet and of its definition, without
  /// duplicates (TX10, TX11 on the Sidewinder).
  final List<RunAppText> shows;

  @override
  List<Object?> get props => [worksheetId, title, columns, lines, shows];
}

/// A column of a worksheet.
final class RunWorksheetColumn extends FormatValue {
  /// The column [columnId].
  const RunWorksheetColumn({
    required this.columnId,
    required this.label,
    required this.spec,
    required this.filledByDiver,
    required this.filledHere,
  });

  /// Its identifier: the value key of every save in it.
  final String columnId;

  /// Its label; a known null means none.
  final Decided<LocalizedText?> label;

  /// How its numbers are typed (a column the application computes:
  /// only [RunNumberSpec.unit] reads).
  final RunNumberSpec spec;

  /// Whether the diver types it; false for a column the application
  /// computes or that is printed.
  final bool filledByDiver;

  /// Whether the row of this view fills it: only such a column takes input
  /// here; the others are shown read-only.
  final bool filledHere;

  @override
  List<Object?> get props => [columnId, label, spec, filledByDiver, filledHere];
}

/// One line of a worksheet: one position of the unit.
final class RunWorksheetLine extends FormatValue {
  /// The line of [position], one cell per column in the order of
  /// [RunWorksheetView.columns].
  RunWorksheetLine({
    required this.position,
    required List<RunWorksheetCell> cells,
  }) : cells = List.unmodifiable(cells);

  /// The cell at this position at the date of the run.
  final RunPosition position;

  /// One per column, in order.
  final List<RunWorksheetCell> cells;

  @override
  List<Object?> get props => [position, cells];
}

/// One cell of a worksheet line.
sealed class RunWorksheetCell extends FormatValue {
  const RunWorksheetCell();
}

/// A cell of a column the diver types. Its [slot] names the row that fills
/// the column (which may be another row than the one of this view).
final class RunWorksheetTyped extends RunWorksheetCell {
  /// [slot]; [atThisRow] when the row of this view fills its column.
  const RunWorksheetTyped(this.slot, {required this.atThisRow});

  /// The value, its target and its judgement.
  final RunValueSlot slot;

  /// Whether it takes input at the row of this view; read-only otherwise.
  /// Not a second source: it is always the [RunWorksheetColumn.filledHere]
  /// of its column, given again in the cell for the widget that draws one
  /// cell.
  final bool atThisRow;

  @override
  List<Object?> get props => [slot, atThisRow];
}

/// A cell of a column the application computes (REQUIREMENTS.md: "Computed
/// by the application"), as the rules compute and cut it. Its warning, if
/// any, is placed by the rules on a typed value of the line and drawn
/// there.
///
/// The repository fills it from the worksheet table of the rules
/// (lib/rules/worksheet_table.dart, `worksheetTable`), and gives one of
/// three, never a [Computed] (an exact fraction that the screen would have
/// to format itself):
/// - [ShownNumber]: the number as shown, already cut at the decimals of the
///   sheet (from `EntryComputed.shown`); the screen draws it as it is;
/// - [ComputationMissing]: the computation waits for a reading not typed
///   yet (from `EntryEmpty`); the screen draws nothing, never 0;
/// - [ComputationNotDone]: the computation is not done, with its reason or
///   the question it waits for (from `EntryNotShown`); the screen draws a
///   dash and one line that says why.
///
/// **The SECOND column of the linearity worksheet**, which the cell types
/// sheet shows with 2 decimals, cut (Arnaud's answer F19; it ended decision
/// D61 (i)): once the reading it is computed from is typed, the repository
/// gives the number as shown ([ShownNumber]); while that reading is
/// missing, it gives a computation that waits for a reading
/// ([ComputationMissing]), drawn as nothing, like every computed cell.
/// A column whose display a sheet has not decided gives a computation not
/// done that waits for the question (`ComputationNotDone` with `WaitsFor`),
/// drawn as a dash and ONE line under the table.
/// A reading with a number counts as typed; a reading that is missing or
/// half typed (a `RunEntryTyping`, which has no number) counts as missing.
/// The repository passes the reason of the worksheet table as it is and
/// never builds the question itself.
final class RunWorksheetComputed extends RunWorksheetCell {
  /// [computation]. Throws an [ArgumentError] for a [Computed].
  RunWorksheetComputed(this.computation) {
    if (computation is Computed) {
      throw ArgumentError.value(
        computation,
        'computation',
        'a computed cell is given as shown, missing or not done',
      );
    }
  }

  /// The result: [ShownNumber], [ComputationMissing] or
  /// [ComputationNotDone].
  final Computation computation;

  @override
  List<Object?> get props => [computation];
}

/// A printed cell: text the form prints already filled.
final class RunWorksheetPrinted extends RunWorksheetCell {
  /// [text].
  const RunWorksheetPrinted(this.text);

  /// The printed text, in the fallback [RunHead.listLanguage].
  final Decided<LocalizedText>? text;

  @override
  List<Object?> get props => [text];
}

// ------------------------------------------------------------- completion

/// Why a completion is refused, at one place (decision D61 (g);
/// REQUIREMENTS.md, "Mandatory": "a checklist cannot be completed while a
/// mandatory value is missing"; "Optional steps": "a checklist can be
/// completed with a step left unanswered if and only if that step is marked
/// optional").
enum RunBlockerKind {
  /// A mandatory step neither passed nor failed.
  stepNotAnswered,

  /// A mandatory step stored as skipped.
  stepSkipped,

  /// A required value (or a required worksheet cell) missing on a passed
  /// step; a number still being typed counts as missing.
  valueMissing,

  /// An item whose tick or requirement the sheet has not decided: it stops
  /// a completion and says so ([RunBlocker.notDecided]).
  notDecided,
}

/// One thing that stops a completion, and where.
final class RunBlocker extends FormatValue {
  /// A blocker of [kind] at the row [stepKey].
  const RunBlocker({
    required this.kind,
    required this.stepKey,
    this.valueKey,
    this.position,
    this.notDecided,
  });

  /// What is missing.
  final RunBlockerKind kind;

  /// The row (the target of "go to the row": `RunRoute.focusStepKey`).
  final String stepKey;

  /// The value or worksheet column, or null for the step itself.
  final String? valueKey;

  /// The position of a value per cell, or null.
  final int? position;

  /// For [RunBlockerKind.notDecided]: the question it waits for.
  final Why? notDecided;

  @override
  List<Object?> get props => [kind, stepKey, valueKey, position, notDecided];
}

// ------------------------------------------------------------- history

/// Whether the content of a closed run still matches the fingerprint that
/// its closing stored (plan, "Technical choices"; decision D28).
enum RunHashCheck {
  /// It matches.
  matches,

  /// It does not match: the record no longer matches the fingerprint stored
  /// when it was closed. The check finds only that; it does not say how or
  /// by whom the record was changed.
  differs,

  /// It cannot be checked: a form of fingerprint this version does not
  /// know, or a content that cannot be read. Never read as "matches".
  cannotBeChecked,
}

/// One line of the history of a unit: a run, light, with no row.
///
/// Not the `RunSummary` of the layer (lib/data/db/run_reads.dart), which the
/// repository reads to build it and never hands to a screen.
final class RunHistoryEntry extends FormatValue {
  /// The run [head], with the count of its recorded warnings per level.
  RunHistoryEntry({
    required this.head,
    Map<WarningLevel, int> recordedWarnings = const {},
  }) : recordedWarnings = Map.unmodifiable(recordedWarnings);

  /// The head.
  final RunHead head;

  /// How many warnings its closing recorded, per level (a level with none is
  /// absent); empty for a run in progress, which has recorded nothing.
  final Map<WarningLevel, int> recordedWarnings;

  @override
  List<Object?> get props => [head, recordedWarnings];
}

/// The record of a past run, read from its own frozen copy (REQUIREMENTS.md,
/// "Checklists": "List past checklists: each element of the list is
/// clickable and shows a read-only representation of the checklist").
final class RunRecord extends FormatValue {
  /// The record of [view], with the check of its fingerprint.
  const RunRecord({
    required this.view,
    required this.hash,
    required this.showsDraftNotice,
  });

  /// The run as it was closed. Its judgements are the warnings RECORDED by
  /// the closing, each placed on its row or value; a recorded warning whose
  /// limit was open reads [RunWarningAtLeast] (from the judgement computed
  /// again on the frozen copies), and what that judgement could not judge
  /// reads [RunNotJudged]. A warning that the rules would raise today and
  /// that was not recorded is never shown. [RunView.blockers] and
  /// [RunView.skippedAtCompletion] are empty.
  ///
  /// **What the run stored, and what is read today.** Every typed value and
  /// every recorded warning of a record is what the run stored. What the
  /// closing does not store is computed from the cells of the unit AS THEY
  /// ARE RECORDED TODAY, and is not part of the fingerprint: the
  /// installation date, the age and the dates of the limits of a cell at
  /// row R10 ([RunEntryCellAge]), and the name of a position that no value
  /// of the run is about. A correction of the dates of a cell after the
  /// closing changes them, while the typed values, the recorded warnings
  /// and the fingerprint of the record do not move (decision D68 (c);
  /// storing those dates at the closing is a schema version 3, after the
  /// trip).
  ///
  /// **Values per cell.** In a record, a value per cell is placed by the
  /// cell and the position STORED WITH THE VALUE when it was written, never
  /// by the cells of the unit today: [RunValueSlot.position] and the lines
  /// of a worksheet come from what was stored with each value, so a cell
  /// corrected later (a correction of milestone M4) never moves or hides a
  /// value of the history. A position that no value of the run is about is
  /// named from the cells installed at the date of the run, read again from
  /// the cells as they are recorded today.
  ///
  /// **The age of a cell.** In a record, [RunEntryCellAge.judged] is null:
  /// the warnings about the age of a cell are only those RECORDED at the
  /// closing (in the judgements of the slot), never a fresh judgement; its
  /// installation date, its age and its dates are computed at the date of
  /// the run from the cell as it is recorded today (above).
  final RunView view;

  /// The check of the fingerprint.
  final RunHashCheck hash;

  /// Whether the frozen copies are drafts: the screen shows the notice
  /// "Draft, not validated" (REQUIREMENTS.md, "Platform and distribution").
  final bool showsDraftNotice;

  @override
  List<Object?> get props => [view, hash, showsDraftNotice];
}
