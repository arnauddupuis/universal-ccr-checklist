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

/// The one repository of the runs (decision D61 (d)): how every screen
/// starts, reads, fills, closes and looks back at a checklist run. The
/// screens reach it through `DiverData.runs()` (task R), never the layer.
///
/// This file is the INTERFACE, written first so that the run screen, the
/// parts of the timers and of the worksheet, the closing screens, the entry
/// points and the history can be written apart (decision D61 (e);
/// docs/step-7/reviews/m5/trip-build-plan.md, section 4). Task R writes its
/// implementation over the layer, `RunStarter` and `RunCloser`.
///
/// **Outcomes, not exceptions.** Every case that a diver can cause (another
/// run in progress, a position of the unit without exactly one cell, a run
/// closed or cancelled meanwhile, something missing at the completion, a
/// text the database cannot store) comes back as a value of a sealed type,
/// one per kind of call, that a screen switches on with no default. A call
/// THROWS only for what no diver causes: the database or the phone fails,
/// the data cannot be opened (`ApplicationDataException`), the frozen
/// copies cannot be made, or a caller names a row, a value or a cell that
/// is not of the run (a programming error). A screen calls every write
/// inside `runWrite` (lib/ui/common/write_outcome.dart): such a throw is
/// logged once and becomes `WriteFailed`, "could not be saved". The
/// implementation never throws `DiverRefusedException` or
/// `DiverRowGoneException` from this interface.
///
/// **A write never changes what a screen shows by itself.** Once a write is
/// kept, the layer announces it on [RunsRepository.changes]; the screen
/// reads again and shows what the new read gives.
///
/// Pure Dart: no Flutter import.
library;

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import '../../core/numbers/exact_decimal.dart';
import '../db/local_database.dart' show DataChange;
import '../format/format_values.dart';
import 'run_view.dart';

export '../../core/dates/calendar_date.dart' show CalendarDate;
export '../../core/dates/clock_time.dart' show ClockTime;
export '../../core/numbers/exact_decimal.dart' show ExactDecimal;
export '../db/local_database.dart' show DataArea, DataChange;
export 'run_view.dart';

/// The text fields of a run that the diver types, outside the values of the
/// rows.
enum RunText {
  /// The diver's name (pre-filled from the settings at the start).
  diverName,

  /// The dive location (REQUIREMENTS.md, "Optional common fields").
  location,

  /// The dive buddy.
  buddy,

  /// The free notes (REQUIREMENTS.md, "Free notes").
  notes,
}

/// A list of the model of a unit that can be started on it.
final class StartableList extends FormatValue {
  /// The list [definitionId].
  const StartableList({
    required this.definitionId,
    required this.title,
    required this.listLanguage,
  });

  /// The list: what [RunsRepository.start] takes.
  final int definitionId;

  /// Its title.
  final Decided<LocalizedText> title;

  /// The default language of its file, the fallback of [title].
  final String listLanguage;

  @override
  List<Object?> get props => [definitionId, title, listLanguage];
}

/// The repository of the runs. See the library comment for the rules every
/// member keeps.
abstract interface class RunsRepository {
  /// The changes the layer announces once a write is kept. A screen of a run
  /// reads again on a change whose areas include [DataArea.runs] (a run
  /// started, completed, aborted or cancelled, or its date or time
  /// changed), [DataArea.runContent] (a field of a run in progress saved: a
  /// text, the state or the timer of a step, a value, and its date or time;
  /// the layer announces it alone for the saves of a field, so a screen
  /// that shows only lists of runs listens to [DataArea.runs] only)
  /// and [DataArea.settings] (the Metric or Imperial
  /// setting changes how a depth reads). The cells of a unit cannot change
  /// while a run is in progress on it (decision D40 (f)).
  Stream<DataChange> changes();

  /// The run in progress, if any: there is never more than one
  /// (REQUIREMENTS.md, "One checklist at a time"). Null when none.
  Future<RunHead?> inProgress();

  /// The lists that can be started on the unit [unitId]: the lists of kind
  /// checklist of its model that the installed application still ships, in
  /// the order of the model file. Empty when the unit is gone or archived,
  /// or its model is retired; a reminder list is never among them
  /// (REQUIREMENTS.md, "Steps in the water").
  ///
  /// It says nothing of the run in progress: [start] refuses a second one.
  Future<List<StartableList>> startableLists(int unitId);

  /// Starts the list [definitionId] on the unit [unitId], dated [date] at
  /// [time], with the diver's name of the settings and the origin "run in
  /// the application" (REQUIREMENTS.md, "Execute a checklist": "pre-fill
  /// user data (name, date, time)"). The frozen copies of the list, the cell
  /// types and the application texts are taken in the same transaction.
  ///
  /// Refused, with nothing written: another run in progress
  /// ([StartRefusedRunInProgress], which names it); a position 1 to the
  /// number of cells of the unit that has not exactly one cell installed at
  /// [date] ([RefusedCellsAtDate], decision D61 (a)); an archived unit; a
  /// retired list; a unit or a list that is gone.
  Future<StartOutcome> start({
    required int unitId,
    required int definitionId,
    required CalendarDate date,
    required ClockTime time,
  });

  /// Starts the list [definitionId] on the unit [unitId] at the instant
  /// [startedAt], as [start] does, with the same outcomes: dated the
  /// calendar day of [startedAt] at its time of day, both read in its own
  /// time zone, and [startedAt] kept as the moment the run was started. The
  /// date written at the start and the day of the start thus come from ONE
  /// reading of the clock and cannot differ: a run started by the screens
  /// is never dated an earlier day than the day it was started, so it is
  /// not "a past checklist typed by hand" before the diver moves its date
  /// (review of round B of his answers of 2026-12-25, S1; REQUIREMENTS.md,
  /// line 172; `RunOrigin.ofRunInProgress`). What the screens call.
  Future<StartOutcome> startAt({
    required int unitId,
    required int definitionId,
    required DateTime startedAt,
  });

  /// The run [runId] with its rows, its entries and its judgement, read in
  /// one transaction: [RunOpened]; or [RunGone] (cancelled, or never
  /// there); or [RunUnreadable] when its own frozen copies cannot be read
  /// OR the rules cannot judge it (an abort is then offered only for a run
  /// in progress: see [RunUnreadable]).
  ///
  /// **Never a view without its judgement.** When the rules cannot judge a
  /// run in progress (they throw on it), [run] gives [RunUnreadable], never
  /// a [RunOpened] whose view has no judgement: a view with no warning
  /// would tell the diver that nothing is wrong, and its
  /// [RunView.hasCriticalWarning] would be false.
  ///
  /// For a run in progress, the judgement is the one the rules give NOW on
  /// what is stored, with the run's frozen cell types, its date and its
  /// cells at that date: never today's types, never today. A closed run
  /// reads too, read-only, with the judgement its closing RECORDED, exactly
  /// as [record] gives it (the view of its [RunRecord], with the same rules
  /// for the cells and the cell ages); the history opens [record].
  Future<RunRead> run(int runId);

  // ------------------------------------------------------------- saves
  //
  // One transaction per call (decision D34: "every time a field is changed,
  // we need to save the current state of the checklist"). Each refuses with
  // [RunAlreadyClosed] a run completed or aborted meanwhile, and with
  // [RunGone] a run cancelled meanwhile; nothing is written then.

  /// Saves [text] in the field [field] of the run. An empty name, location
  /// or buddy is stored as none; notes are stored as given. A text the
  /// database cannot store as typed is refused ([SaveRefusedNotStorable]).
  Future<SaveOutcome> saveRunText(int runId, RunText field, String text);

  /// Changes the date and the time of the run (REQUIREMENTS.md: "The date
  /// needs to be changeable by hand"). Refused with [RefusedCellsAtDate]
  /// when a position of the unit would not have exactly one cell at [date]
  /// (decision D61 (a)), or would have another cell than the one its typed
  /// values point to: no value ever moves to another cell.
  ///
  /// The run is "a past checklist typed by hand" exactly when [date] is an
  /// earlier day than the day it was started (REQUIREMENTS.md, line 172;
  /// his "a" to FU8, docs/step-7/questions-for-arnaud.md line 85; decision
  /// D131 (c)), written in the transaction that writes the date: the last
  /// date saved decides. It is decided again only when [date] differs from
  /// the date stored: a save of the time alone keeps how the run is entered
  /// (review of round B of his answers of 2026-12-25, S2;
  /// `RunOrigin.ofRunInProgress` gives what is left).
  Future<SaveOutcome> saveDateTime(
    int runId,
    CalendarDate date,
    ClockTime? time,
  );

  /// Saves the state of the step [stepKey]: passed, failed, skipped, or back
  /// to not answered. It never refuses a later step for an earlier one
  /// (decision D61 (g)). Skipping a step that is not known to be optional is
  /// the screen's to never offer ([RunStepView.maySkip]).
  Future<SaveOutcome> saveStepState(
    int runId,
    String stepKey,
    AnswerState state,
  );

  /// Saves a number field as the diver left it (decision D61 (b)): [number]
  /// when what is typed is a number, with [typedText] null; [typedText],
  /// exactly as typed, with [number] null, while it is not a number yet (it
  /// is then judged as missing); both null to clear it.
  ///
  /// [typedIn] is the unit the field showed ([RunNumberSpec.unit] of the
  /// view the diver typed in): a depth typed in feet is converted from feet
  /// whatever the setting is by the time the save runs; a depth is stored
  /// in metres (decision D61 (c)). A number the database cannot store is
  /// refused ([SaveRefusedNotStorable]).
  Future<SaveOutcome> saveNumber(
    int runId,
    RunValueTarget target, {
    required ExactDecimal? number,
    required String? typedText,
    required RunUnit typedIn,
  });

  /// Saves a text value; null or empty clears it.
  Future<SaveOutcome> saveText(int runId, RunValueTarget target, String? text);

  /// Saves the option [optionId] of a choice ([RunValueView.options]); null
  /// clears it.
  Future<SaveOutcome> saveChoice(
    int runId,
    RunValueTarget target,
    String? optionId,
  );

  /// Saves a value in hours and minutes (a value of the type
  /// `hoursAndMinutes`) as the diver left its two fields (decision D91):
  /// [minutes], its whole number of minutes (hours x 60 + minutes), with
  /// [typedText] null, when it is a duration; [typedText], the hours as
  /// typed, a colon and the minutes as typed ("1:75"), with [minutes] null,
  /// while it is not a duration yet (it is then judged as missing, decision
  /// D61 (b)); both null to clear it. It reads back as a
  /// [RunEntryHoursAndMinutes], a [RunEntryTyping] or a [RunEntryEmpty].
  ///
  /// It refuses as [saveNumber] does: [RunAlreadyClosed], [RunGone], and
  /// [SaveRefusedNotStorable] for what the database cannot store. A
  /// negative [minutes], [minutes] with a [typedText], and a [typedText]
  /// that is not of the form of [RunEntryHoursAndMinutes.typedOf] are
  /// programming errors and throw an [ArgumentError], with nothing written.
  Future<SaveOutcome> saveHoursAndMinutes(
    int runId,
    RunValueTarget target, {
    required int? minutes,
    required String? typedText,
  });

  /// Saves the timer of the step [stepKey]: [startedAt] (UTC) when it was
  /// started, and [held], the time the test was really held, or null while
  /// it runs (REQUIREMENTS.md, "End of a timer": "The time a test was really
  /// held is recorded"). Running it again overwrites the last test (decision
  /// D61 (h)). The step's state is left as it is: the end of a timer ticks
  /// nothing. A negative [held] is a programming error and throws. The
  /// caller saves what the timer model returns (`startTimer`, `stopTimer`,
  /// `settleTimer`, `settleStepTimers`, `stepTimersAtClosing`: a
  /// `TimerRecord` whose start is never null there).
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  });

  // ------------------------------------------------------------- closing

  /// Completes the run (REQUIREMENTS.md, "Checklists": "a second touch marks
  /// the checklist as completed"), in one transaction:
  /// the optional steps left unanswered are recorded as skipped
  /// (REQUIREMENTS.md, "Failed and skipped steps"), the warnings judged and
  /// recorded, the fingerprint written.
  ///
  /// Refused, with nothing written: something stops it
  /// ([CompletionRefused], with every blocker and its place, the same as
  /// [RunView.blockers]); the run cannot be judged ([CompletionNotJudged]:
  /// a completion is never recorded unjudged, decision D36 (2), decided by
  /// Arnaud since: his answer "b" (line 93) to FU10 of
  /// docs/step-7/questions-for-arnaud.md (line 91, "b) abort or cancel is
  /// the only way out, as today")); the run
  /// closed or gone meanwhile. The steps it records as skipped are those of
  /// [RunView.skippedAtCompletion] on the same state of the run.
  Future<CompleteOutcome> complete(int runId);

  /// Ends the run as "Aborted / Do not dive" (REQUIREMENTS.md: "The diver
  /// can abort at any moment", "a reason can be given (optional)"), with
  /// [reason] when given. Steps left unanswered stay unanswered (decision
  /// D61 (g)); the completion rules are never asked.
  ///
  /// Never refused for its reason: a reason the database cannot store is
  /// left out and the run is aborted all the same, which [RunAborted] says.
  /// Refused only when the run is closed or gone meanwhile.
  Future<AbortOutcome> abort(int runId, {String? reason});

  /// As [abort], for an abort that stopped the running timers of the steps
  /// [stoppedByAbort] itself (the screen saved their time held just before
  /// it, `beforeClosing`): their time held is recorded with no warning that
  /// the test was stopped before its duration (follow-up FU11 of
  /// docs/step-7/questions-for-arnaud.md, his answer "b": "the time held is
  /// recorded, with no warning for a timer that the abort stopped"). The
  /// timers that the diver stopped himself are not given and keep their
  /// warning. Nothing about the steps is stored: an abort that fails
  /// carries nothing to a later one. It goes through [abort], with the same
  /// outcomes.
  Future<AbortOutcome> abortWithStoppedTimers(
    int runId, {
    String? reason,
    required Set<String> stoppedByAbort,
  });

  /// Cancels the run in progress: it is deleted with everything in it, and
  /// not recorded (REQUIREMENTS.md: "a cancelled checklist is not recorded,
  /// and so it is not in the statistics"). Refused for a closed run.
  Future<CancelOutcome> cancel(int runId);

  // ------------------------------------------------------------- history

  /// The runs of the unit [unitId], newest first (by date, then time, then
  /// number), completed, aborted, and the one in progress if it is on this
  /// unit; each light, with no row and no frozen copy read but its title.
  /// Null when the unit is gone. ([RunHistoryEntry] is the seam's own type;
  /// the layer's `RunSummary`, which the implementation reads, is never
  /// handed out.)
  Future<List<RunHistoryEntry>?> summaries(int unitId);

  /// The record of the closed run [runId], read from its own frozen copy,
  /// with the check of its fingerprint ([RunRecord]).
  Future<RecordRead> record(int runId);
}

// ------------------------------------------------------------- outcomes
//
// One sealed type per kind of call. The classes shared by several calls
// ([RunGone], [RunAlreadyClosed], [RefusedCellsAtDate]) implement each of
// them.

/// How [RunsRepository.start] ended.
sealed class StartOutcome {}

/// How a save ended.
sealed class SaveOutcome {}

/// How [RunsRepository.complete] ended.
sealed class CompleteOutcome {}

/// How [RunsRepository.abort] ended.
sealed class AbortOutcome {}

/// How [RunsRepository.cancel] ended.
sealed class CancelOutcome {}

/// What [RunsRepository.run] read.
sealed class RunRead {}

/// What [RunsRepository.record] read.
sealed class RecordRead {}

/// The run was started: [runId] is the new run.
final class RunStarted extends FormatValue implements StartOutcome {
  /// Started as [runId].
  const RunStarted(this.runId);

  /// The new run.
  final int runId;

  @override
  List<Object?> get props => [runId];
}

/// Not started: [running] is in progress (REQUIREMENTS.md: "A checklist in
/// progress must be completed, aborted or cancelled before another one is
/// started"). The screen offers to open it.
final class StartRefusedRunInProgress extends FormatValue
    implements StartOutcome {
  /// Refused for [running].
  const StartRefusedRunInProgress(this.running);

  /// The run in progress.
  final RunHead running;

  @override
  List<Object?> get props => [running];
}

/// Not started: the unit is archived.
final class StartRefusedUnitArchived extends FormatValue
    implements StartOutcome {
  /// Refused.
  const StartRefusedUnitArchived();

  @override
  List<Object?> get props => const [];
}

/// Not started: the installed application no longer ships the list.
final class StartRefusedListRetired extends FormatValue
    implements StartOutcome {
  /// Refused.
  const StartRefusedListRetired();

  @override
  List<Object?> get props => const [];
}

/// Not started, or the date not changed: at the date asked, the positions
/// [positions] of the unit do not hold exactly one cell, or hold another
/// cell than the one the typed values point to (decision D61 (a)). Each is
/// a [RunNoCellAtPosition], a [RunCellsAtPosition], or the
/// [RunCellAtPosition] the values would move to. The screen says why and
/// opens the unit.
final class RefusedCellsAtDate extends FormatValue
    implements StartOutcome, SaveOutcome {
  /// Refused for [positions], never empty.
  RefusedCellsAtDate(List<RunPosition> positions)
    : assert(positions.isNotEmpty, 'a refusal names its positions'),
      positions = List.unmodifiable(positions);

  /// The positions, in order; never empty.
  final List<RunPosition> positions;

  @override
  List<Object?> get props => [positions];
}

/// The save is kept.
final class Saved extends FormatValue implements SaveOutcome {
  /// Kept.
  const Saved();

  @override
  List<Object?> get props => const [];
}

/// Not saved: the database cannot store it as typed (a text with half of a
/// character or a leading byte order mark, a number with too many digits).
/// Nothing was written; the screen keeps what is typed and says so.
final class SaveRefusedNotStorable extends FormatValue implements SaveOutcome {
  /// Refused.
  const SaveRefusedNotStorable();

  @override
  List<Object?> get props => const [];
}

/// The run was completed.
final class RunCompleted extends FormatValue implements CompleteOutcome {
  /// Completed.
  const RunCompleted();

  @override
  List<Object?> get props => const [];
}

/// Not completed: [blockers] stop it, each with its place. Nothing was
/// written; the run is still in progress.
final class CompletionRefused extends FormatValue implements CompleteOutcome {
  /// Refused for [blockers], never empty.
  CompletionRefused(List<RunBlocker> blockers)
    : assert(blockers.isNotEmpty, 'a refusal names what stops it'),
      blockers = List.unmodifiable(blockers);

  /// What stops it, in the order of the list; never empty.
  final List<RunBlocker> blockers;

  @override
  List<Object?> get props => [blockers];
}

/// Not completed: the run could not be judged (the rules failed on it). It
/// is still in progress; it can be aborted.
final class CompletionNotJudged extends FormatValue implements CompleteOutcome {
  /// Refused.
  const CompletionNotJudged();

  @override
  List<Object?> get props => const [];
}

/// The run was aborted.
final class RunAborted extends FormatValue implements AbortOutcome {
  /// Aborted; [reasonKept] is false when a reason was given and could not
  /// be stored.
  const RunAborted({required this.reasonKept});

  /// Whether the reason given was stored; true when none was given.
  final bool reasonKept;

  @override
  List<Object?> get props => [reasonKept];
}

/// The run was cancelled: deleted, and not recorded.
final class RunCancelled extends FormatValue implements CancelOutcome {
  /// Cancelled.
  const RunCancelled();

  @override
  List<Object?> get props => const [];
}

/// The run is already closed, as [state] (completed or aborted): nothing
/// was written. The screen opens its record.
final class RunAlreadyClosed extends FormatValue
    implements SaveOutcome, CompleteOutcome, AbortOutcome, CancelOutcome {
  /// Closed as [state].
  const RunAlreadyClosed(this.state);

  /// Completed or aborted.
  final RunState state;

  @override
  List<Object?> get props => [state];
}

/// The run, the unit or the list named is gone: cancelled or deleted, or
/// never there. Nothing was written. A screen of a run keeps no number
/// across it (decision D48 (d)).
final class RunGone extends FormatValue
    implements
        StartOutcome,
        SaveOutcome,
        CompleteOutcome,
        AbortOutcome,
        CancelOutcome,
        RunRead,
        RecordRead {
  /// Gone.
  const RunGone();

  @override
  List<Object?> get props => const [];
}

/// The run, read.
final class RunOpened extends FormatValue implements RunRead {
  /// [view].
  const RunOpened(this.view);

  /// The run.
  final RunView view;

  @override
  List<Object?> get props => [view];
}

/// The run exists but cannot be shown with its judgement: its own frozen
/// copies cannot be read (its list title is then null), or the rules cannot
/// judge it (they throw on it: [RunsRepository.run], "Never a view without
/// its judgement"). [head] is what can be shown. Nothing of its rows is
/// guessed. **An abort is offered only when [RunHead.state] of [head] is
/// [RunState.inProgress]**, with the cancel and never a completion (decision
/// D65 (b); a completion of it gives [CompletionNotJudged]); a closed run
/// that reads as unreadable offers no control at all (an abort of it gives
/// [RunAlreadyClosed]). That no completion is offered for it is decided by
/// Arnaud since 2026-12-25: his answer "b" to FU10 of
/// docs/step-7/questions-for-arnaud.md, line 93.
final class RunUnreadable extends FormatValue implements RunRead {
  /// [head].
  const RunUnreadable(this.head);

  /// What is known of the run.
  final RunHead head;

  @override
  List<Object?> get props => [head];
}

/// The record of a closed run, read.
final class RecordOpened extends FormatValue implements RecordRead {
  /// [record].
  const RecordOpened(this.record);

  /// The record.
  final RunRecord record;

  @override
  List<Object?> get props => [record];
}

/// The run is still in progress: it has no record yet. The screen opens
/// the run.
final class RecordInProgress extends FormatValue implements RecordRead {
  /// [head].
  const RecordInProgress(this.head);

  /// The run in progress.
  final RunHead head;

  @override
  List<Object?> get props => [head];
}

/// A closed run whose own frozen copies cannot be read: what can be shown
/// is [head], the warnings its closing recorded as they were stored
/// ([recorded], placed nowhere), and the check of its fingerprint. The
/// screen says that the record cannot be fully read.
final class RecordUnreadable extends FormatValue implements RecordRead {
  /// [head] with [recorded] and [hash].
  RecordUnreadable(
    this.head, {
    required List<RunJudgementView> recorded,
    required this.hash,
  }) : recorded = List.unmodifiable(recorded);

  /// What is known of the run.
  final RunHead head;

  /// The warnings recorded, in their order.
  final List<RunJudgementView> recorded;

  /// The check of the fingerprint.
  final RunHashCheck hash;

  @override
  List<Object?> get props => [head, recorded, hash];
}
