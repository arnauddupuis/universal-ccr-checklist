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

/// The one way the application closes a run, completed or aborted, with
/// the warnings that the rules give for it (docs/step-7/database.md,
/// "Closing a run with its warnings"; docs/step-7/rules.md, 2.4 and 2.8).
///
/// Pure Dart: no Flutter import.
library;

import '../../rules/cell_age.dart' show judgeCellAge;
import '../../rules/completion.dart';
import '../../rules/judge_run.dart';
import '../../rules/judgement.dart';
import '../../rules/run_input.dart';
import '../../rules/limits.dart' show hardwareApplies;
import '../db/local_database.dart' as db;
import '../format/format_model.dart';
import '../format/format_values.dart' show Known;
import '../seeding/frozen_copies.dart';

/// The reason given for an abort cannot be stored as it was typed (half of a
/// character, or a leading byte order mark: docs/step-7/database.md, "Texts
/// are stored and read back as given, or refused"). Nothing was written:
/// the run is still in progress, and the abort without a reason can be
/// offered (docs/HANDOFF.md: "An abort must never be stopped by its reason:
/// a reason that the database refuses (half of a character) is reported,
/// and the abort without a reason is offered.").
final class AbortReasonRefusedException implements Exception {
  /// The reason of the abort of [runId] was refused.
  const AbortReasonRefusedException(this.runId);

  /// The run, still in progress.
  final int runId;

  @override
  String toString() => 'AbortReasonRefusedException(run $runId)';
}

/// A run cannot be completed: every reason why, as the completion rules
/// give them (lib/rules/completion.dart; REQUIREMENTS.md: "a checklist
/// cannot be completed while a mandatory value is missing." and "a
/// checklist can be completed with a step left unanswered if and only if
/// that step is marked optional."). Nothing was written: the run is still
/// in progress, as it was; it can still be aborted.
final class CompletionRefusedException implements Exception {
  /// The completion of [runId] was refused for [blockers].
  CompletionRefusedException(this.runId, List<CompletionBlocker> blockers)
    : blockers = List.unmodifiable(blockers);

  /// The run, still in progress.
  final int runId;

  /// Every reason, in the order of the list; never empty.
  final List<CompletionBlocker> blockers;

  @override
  String toString() =>
      'CompletionRefusedException(run $runId, ${blockers.length} reasons)';
}

/// Closes the runs of [database]. No other code of the application calls
/// the closing methods of `LocalDatabase`, and no code of the application
/// records a warning on a run in progress (a test reads the sources).
///
/// A run is closed with its warnings in one transaction (decision B of
/// milestone M3): the database reads the run; for a completion,
/// [skipsAtCompletion] checks it with the completion rules and refuses it
/// when it cannot be completed, and the optional steps left unanswered are
/// recorded as skipped; the run is read again; [warningsAtClosing] judges
/// it with the rules, on its own frozen copies and at its own date; the
/// warnings are written, and the hash is computed over them. A critical
/// warning never stops the closing (REQUIREMENTS.md: "A critical warning is
/// recorded but does not prevent the checklist from finishing"), and what
/// the rules could not judge is never recorded.
class RunCloser {
  /// Closes the runs of [database]. [judge] is the function of the rules
  /// that judges a run, `judgeRun`; a test gives another one to make the
  /// judgement fail.
  const RunCloser({required this._database, this.judge = judgeRun});

  /// Where the runs are.
  final db.LocalDatabase _database;

  /// The function that judges a run.
  final RunJudge judge;

  /// Marks the run [runId] as completed, with the optional steps left
  /// unanswered recorded as skipped (REQUIREMENTS.md: "An optional step
  /// left unanswered when the checklist is completed is recorded as
  /// skipped.") and its warnings. Returns the keys of the steps recorded as
  /// skipped, in the order of the list.
  ///
  /// Throws a [CompletionRefusedException] when the completion rules refuse
  /// the run as the closing transaction reads it, and what
  /// `LocalDatabase.completeRun` throws: among them a
  /// [db.ClosedRunException] for a run already closed, a
  /// [FrozenRunException] when the run cannot be read from its own row, and
  /// what the rules throw. In every case nothing is written: the run stays
  /// in progress as it was, with no step skipped and no warning (a
  /// completion is never recorded with a judgement that failed).
  Future<List<String>> complete(int runId) async {
    var skipped = const <String>[];
    await _database.completeRun(
      runId,
      skipped: (run) => skipped = skipsAtCompletion(run),
      warnings: (run) => warningsAtClosing(run, judge: judge),
    );
    return skipped;
  }

  /// Marks the run [runId] as aborted, with its warnings (REQUIREMENTS.md,
  /// of an aborted checklist: "Its values count in the statistics") and the
  /// optional [reason].
  ///
  /// An abort is never stopped by the rules (REQUIREMENTS.md: "The diver
  /// can abort at any moment."; decision D36 (2)): the completion rules are
  /// not asked, a step left unanswered stays unanswered (decision D61 (g)),
  /// and when the run cannot be judged, it is aborted with the one warning
  /// of [warningsAtAbort]. Throws
  /// an [AbortReasonRefusedException] when [reason] cannot be stored, a
  /// [db.ClosedRunException] for a run already closed, and what the
  /// database throws; in every such case nothing is written.
  ///
  /// A run aborted before any value about a cell is typed records the
  /// warnings about the age of each cell that the row of the ages showed
  /// (question R16 of docs/step-7/questions-for-arnaud.md, his words "Yes
  /// it should carry it"; docs/step-7/rules.md, 2.8), and so does a run
  /// aborted after some readings, for each cell with no reading yet
  /// (follow-up FU7, his words "yes"): [cellAgesAtAbort] gives the values
  /// they point to, and [warningsAtAbort] keeps, about those values, the
  /// warnings of the age alone. What one attempt chose
  /// is never carried to another: an abort that fails writes nothing, and
  /// the next one chooses again.
  ///
  /// [stoppedByAbort] are the steps whose running timer THE ABORT itself
  /// stopped (the screen saved their time held just before it): their time
  /// held is recorded as saved, with no warning that the test was stopped
  /// before its duration ([warningsAtAbort]; follow-up FU11 of
  /// docs/step-7/questions-for-arnaud.md, his answer "b"). Empty, every
  /// warning of the rules is recorded, as before.
  Future<void> abort(
    int runId, {
    String? reason,
    Set<String> stoppedByAbort = const {},
  }) async {
    var stored = const <AgeValueAtAbort>[];
    List<AgeValueAtAbort> ages(
      db.RunAtClosing run,
      List<db.CellRow> cellsAtRunDate,
      List<db.CellTypeRow> cellTypes,
    ) => stored = cellAgesAtAbort(run, cellsAtRunDate, cellTypes);
    try {
      await _database.abortRun(
        runId,
        reason: reason,
        emptyValues: ages,
        warnings: (run) => warningsAtAbort(
          run,
          judge: judge,
          emptyValues: stored,
          stoppedByAbort: stoppedByAbort,
        ),
      );
    } on ArgumentError catch (e) {
      if (e.name == 'reason') throw AbortReasonRefusedException(runId);
      rethrow;
    }
  }
}

/// A function that judges a run: `judgeRun` of lib/rules.
typedef RunJudge = RunJudgement Function(RunJudgementInput input);

/// The steps to record as skipped when [run] is completed, as the
/// transaction that completes it reads it: the optional steps left
/// unanswered that `checkCompletion` lists. Throws a
/// [CompletionRefusedException] with every reason when the completion rules
/// refuse the run, and a [FrozenRunException] when the run cannot be read
/// from its own row; the completion is then refused, with nothing written.
List<String> skipsAtCompletion(db.RunAtClosing run) {
  final check = checkCompletion(
    completionInputOf(run, decodeFrozenRun(run.run)),
  );
  if (!check.canComplete) {
    throw CompletionRefusedException(run.run.id, check.blockers);
  }
  return check.skippedAtCompletion;
}

/// The input of the completion rules for [run], whose frozen copies are
/// [frozen] (docs/step-7/rules.md, section 10): the input of the rules
/// ([judgementInputOf]), the number of cells that the run froze when it
/// started, and the text stored with each value. The closing and a screen
/// that shows a run in progress (from `LocalDatabase.runSnapshot`) build it
/// here, so that what the screen says is missing is what the closing
/// refuses.
CompletionInput completionInputOf(db.RunAtClosing run, FrozenRun frozen) =>
    CompletionInput(
      run: judgementInputOf(run, frozen),
      cellCount: run.run.unitCellCount,
      texts: {for (final v in run.values) v.id: ?v.text},
    );

/// The warnings to record for [run], as the transaction that closes it
/// reads it: its frozen copies decoded from its own row (`decodeFrozenRun`),
/// judged by [judge] at the date of the run, never the clock. Throws a
/// [FrozenRunException] when the run cannot be read from its own row, and
/// what [judge] throws (`judgeRun` throws nothing for any content of the
/// files).
List<db.NewWarning> warningsAtClosing(
  db.RunAtClosing run, {
  RunJudge judge = judgeRun,
}) {
  final frozen = decodeFrozenRun(run.run);
  final judgement = judge(judgementInputOf(run, frozen));
  return [for (final w in judgement.warnings) newWarningOf(run.run.id, w)];
}

/// The warnings to record for [run] when it is aborted: those of
/// [warningsAtClosing]; when they cannot be had (the run cannot be read
/// from its own row, or the rules throw), the one warning of
/// [notJudgedAtClosing], so that the record of the abort never reads as "no
/// warning" (decision D36 (2) of the main session; docs/step-7/rules.md,
/// 2.8). This function reads nothing: what the database itself fails on
/// still fails the abort.
///
/// About a value of [emptyValues] (the values that the abort stored with no
/// number for the age of a cell, [cellAgesAtAbort]), only the warnings about
/// the age of the cell are kept ([ageCauses]): the question R16 asked about
/// "that warning", the warning of the age of a cell that the screen showed,
/// and follow-up FU7 asked about "the age warning" too; nothing else that
/// the same judgement gives (the warnings of a missing date wait for
/// follow-up FU17 of docs/step-7/questions-for-arnaud.md).
///
/// About a step of [stoppedByAbort] (a step whose running timer the abort
/// itself stopped), the warning that the test was stopped before its
/// duration (`timedTestStopped`, at any level: the critical one of the
/// negative and the positive check included) is not kept: its time held is
/// recorded with no warning. Follow-up FU11 of
/// docs/step-7/questions-for-arnaud.md, line 95: "Is that what the record
/// of an aborted checklist should say: a) yes, as today; b) the time held
/// is recorded, with no warning for a timer that the abort stopped."; his
/// words, line 97: "b (the checklist was aborted, so we don't know if the
/// timed check would have completed. The fact that the diver abort the
/// checklist is a strong indication that he knows that his CCR is not safe
/// to dive)." A timer that the diver stopped himself is not in
/// [stoppedByAbort] and keeps its warning (REQUIREMENTS.md, line 92: "A
/// timed test stopped before its duration is recorded and is a warning");
/// a completion never calls this function.
List<db.NewWarning> warningsAtAbort(
  db.RunAtClosing run, {
  RunJudge judge = judgeRun,
  List<AgeValueAtAbort> emptyValues = const [],
  Set<String> stoppedByAbort = const {},
}) {
  try {
    final stoppedAnswers = {
      for (final a in run.answers)
        if (stoppedByAbort.contains(a.stepKey)) a.id,
    };
    final anchors = {
      for (final v in run.values)
        if (v.subject case db.CellSubject(:final cellId)
            when emptyValues.contains((
              stepKey: v.stepKey,
              valueKey: v.valueKey,
              cellId: cellId,
            )))
          v.id,
    };
    return [
      for (final w in warningsAtClosing(run, judge: judge))
        if ((!anchors.contains(w.answerValueId) ||
                ageCauses.contains(w.cause)) &&
            !(w.cause == WarningCause.timedTestStopped.wire &&
                stoppedAnswers.contains(w.answerId)))
          w,
    ];
  } catch (_) {
    // Whatever the judgement threw, an Error of a bug included: the abort
    // goes on, and says that the run was not judged.
    return [notJudgedAtClosing(run.run.id)];
  }
}

/// A value that the abort of a run stores with no number, about the cell
/// `cellId`, for the value `valueKey` of the step `stepKey`, so that the
/// warnings about the age of that cell have a value to point to
/// ([cellAgesAtAbort]). The same record type as the database layer takes.
typedef AgeValueAtAbort = ({String stepKey, String valueKey, int cellId});

/// The causes of the warnings about the age of a cell (docs/step-7/rules.md,
/// R7, rules 3 to 5: a cell at or past an age level, and a cell in the time
/// before an age level), by their stored names. The warnings of a missing
/// installation or manufacture date (R7, rules 6 and 7) are other causes.
final Set<String> ageCauses = {
  WarningCause.cellAge.wire,
  WarningCause.cellAgeNearing.wire,
};

/// The values to store, with no number, when [run] is aborted, so that the
/// warnings about the age of its cells have a value to point to (question
/// R16 of docs/step-7/questions-for-arnaud.md: "A checklist aborted before
/// any reading is typed records no warning for the age of a cell, though
/// the screen showed that warning at the first row of the readings. Should
/// the record of such an abort carry it?"; his words: "Yes it should carry
/// it"; docs/step-7/rules.md, 2.4.1 and 2.8).
///
/// Only about a cell that NO value of the run is about: such a cell is not
/// judged (rules.md, R7: "For each cell that a value of the run is
/// about"). Before any reading, that is every cell; after some readings,
/// the cells with no reading yet (follow-up FU7 of
/// docs/step-7/questions-for-arnaud.md, line 79: "For a checklist aborted
/// after some readings are typed: does its record also carry the age
/// warning of the cells that have no reading yet? Yes or no."; his words,
/// line 81: "yes"). A cell that a value of the run is about, a reading
/// typed then cleared included, gets no value here: it is judged through
/// its own values as before, once. Never called by a completion.
///
/// The value is the first value of the list, in its order, whose type is
/// the age of a cell (`cellAgeFromInstallation`, Sidewinder row R10), in a
/// row and with a hardware that apply to the unit, as the screen shows it;
/// one per position of the run that holds exactly one cell at the date of
/// the run ([cellsAtRunDate]), the cell the screen judged there, that no
/// value of the run is about, whose type has a kind (the database takes a
/// value about such a cell only), and
/// ONLY when the screen showed a warning of its age there
/// ([ageWarnedAtRunDate]: a warning of a cause of [ageCauses], judged as
/// the screen judges it). A cell with no warning of its age, or with only
/// the warning of a missing installation or manufacture date, gets no
/// value: for it the abort stores what it stored before question R16 was
/// answered (review of the round, "must" 1), and its type and position can
/// still be corrected and the cell deleted (decisions D40 (f), D44 (ac),
/// D45 (i)).
/// Nothing when the run cannot be read from its own row, or when anything
/// else fails: an abort is never stopped by the rules (decision D36 (2)).
List<AgeValueAtAbort> cellAgesAtAbort(
  db.RunAtClosing run,
  List<db.CellRow> cellsAtRunDate,
  List<db.CellTypeRow> cellTypes,
) {
  try {
    final read = {
      for (final v in run.values)
        if (v.subject case db.CellSubject(:final cellId)) cellId,
    };
    final frozen = decodeFrozenRun(run.run);
    final options = run.run.unitHardwareOptions;
    final byId = rowsByIdOf(frozen.list);
    final kinded = {
      for (final t in cellTypes)
        if (t.technology != null) t.id: t.typeKey,
    };
    for (final row in rowsOfList(frozen.list)) {
      if (rowApplies(row, byId, options) == false) continue;
      for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
        if (value.type != const Known(ValueType.cellAgeFromInstallation) ||
            hardwareApplies(value.hardware, options) == false) {
          continue;
        }
        return [
          for (var p = 1; p <= run.run.unitCellCount; p++)
            if ([
                  for (final c in cellsAtRunDate)
                    if (c.position == p) c,
                ]
                case [final cell]
                when !read.contains(cell.id) &&
                    kinded.containsKey(cell.cellTypeId) &&
                    ageWarnedAtRunDate(
                      cell,
                      kinded[cell.cellTypeId]!,
                      frozen.cellTypes,
                      run.run,
                    ))
              (stepKey: row.id, valueKey: value.id, cellId: cell.id),
        ];
      }
    }
    return const [];
  } catch (_) {
    // Whatever failed, an Error of a bug included: the abort goes on, with
    // no value stored for the age, and the judgement says the rest.
    return const [];
  }
}

/// Whether the run screen shows, at the row of the ages of the run [run],
/// a warning of the age of [cell], of the type [typeKey]: its age judged
/// as the screen judges it at that row (`_cellAgeEntry` of
/// database_runs_repository.dart: `judgeCellAge` with the cell as it is
/// recorded, its type, the frozen cell types [cellTypes] of the run, the
/// date of the run and the hardware options of its unit) gives a warning
/// of a cause of [ageCauses], at any level: the warning at a limit
/// (`cellAge`) or the information of the time before it
/// (`cellAgeNearing`). REQUIREMENTS.md, in the sentence of the cells
/// nearing their end of life (its wording on `main` after W1), describes
/// the two as one warning: "We need to display a warning when the cells
/// are nearing their end of life. [...] an info (blue) during that month,
/// then a warning (orange) at the limit." (counting the information is a
/// decision of the main session, docs/step-7/rules.md, 2.8). The warnings
/// of a missing installation or manufacture date are not the age.
bool ageWarnedAtRunDate(
  db.CellRow cell,
  String typeKey,
  CellTypesFile cellTypes,
  db.RunRow run,
) => judgeCellAge(
  runCellOf(cell),
  typeKey,
  cellTypes,
  run.date,
  hardwareOptions: run.unitHardwareOptions,
).warnings.any((w) => ageCauses.contains(w.cause.wire));

/// The one warning of a run that could not be judged when it was aborted:
/// level `warning` (a choice of decision D36 (2): a row of the record must
/// have a level, and "warning" claims no fault of a cell), cause
/// `notJudgedAtClosing`, about the run, with no limit.
db.NewWarning notJudgedAtClosing(int runId) => db.NewWarning(
  runId: runId,
  level: db.WarningLevel.warning,
  cause: WarningCause.notJudgedAtClosing.wire,
);

/// The input of the rules for [run], whose frozen copies are [frozen]
/// (docs/step-7/rules.md, 2.2): its list and model file, the cell types
/// file as it applied to it, its date, the hardware options of its unit as
/// it froze them, its answers and values, and the cells that its values
/// are about, with their dates as they are now (database.md, decision 17).
RunJudgementInput judgementInputOf(db.RunAtClosing run, FrozenRun frozen) {
  final pointed = {
    for (final v in run.values)
      if (v.subject case db.CellSubject(:final cellId)) cellId,
  };
  return RunJudgementInput(
    list: frozen.list,
    model: frozen.model.file,
    cellTypes: frozen.cellTypes,
    date: run.run.date,
    hardwareOptions: run.run.unitHardwareOptions,
    answers: [
      for (final a in run.answers)
        RunAnswer(
          answerId: a.id,
          stepKey: a.stepKey,
          state: switch (a.state) {
            db.StepState.notAnswered => AnswerState.notAnswered,
            db.StepState.passed => AnswerState.passed,
            db.StepState.failed => AnswerState.failed,
            db.StepState.skipped => AnswerState.skipped,
          },
          held: a.held,
        ),
    ],
    values: [
      for (final v in run.values)
        RunValue(
          valueId: v.id,
          answerId: v.answerId,
          stepKey: v.stepKey,
          valueKey: v.valueKey,
          subject: switch (v.subject) {
            db.CellSubject(:final cellId) => AboutCell(cellId),
            db.BatterySubject(:final name) => AboutBattery(name),
            db.NoSubject() => const AboutNothing(),
          },
          number: v.number,
          cellTypeKey: v.cellAtWriting?.typeKey,
        ),
    ],
    cells: {
      for (final c in run.cells)
        if (pointed.contains(c.id)) c.id: runCellOf(c),
    },
  );
}

/// The cell of the rules for the cell [cell] of the database: its
/// identifier, its position, its installation date, and its manufacture
/// date with or without its day. The one mapping, used by the closing of a
/// run and by any judgement of a cell outside a run (milestone M4:
/// `judgeCellAge(runCellOf(cell), typeKey, cellTypes, today)`).
RunCell runCellOf(db.CellRow cell) => RunCell(
  cellId: cell.id,
  position: cell.position,
  installationDate: cell.installationDate,
  manufacture: switch (cell.manufactureDate) {
    null => null,
    final m => MonthDate(m.year, m.month, m.day),
  },
);

/// The row of `recorded_warnings` of [warning] in the run [runId]: the
/// fields that the rules give, word for word (docs/step-7/rules.md, 2.4:
/// the key of the limit of 2.4.3 and its source of 2.4.5 are those of
/// [AppliedLimitSpec]; this function adds no convention of its own).
db.NewWarning newWarningOf(int runId, JudgedWarning warning) {
  final limit = warning.limit;
  return db.NewWarning(
    runId: runId,
    level: _level(warning.level),
    cause: warning.cause.wire,
    answerId: warning.place.answerId,
    answerValueId: warning.place.valueId,
    limit: db.AppliedLimit(
      limitKey: limit.key,
      side: switch (limit.side) {
        null => null,
        LimitSide.low => db.LimitSide.low,
        LimitSide.high => db.LimitSide.high,
      },
      value: limit.number,
      unit: limit.unit?.wire,
      numberRaisesLevel: limit.numberRaises,
      distance: limit.distance,
      distanceRaisesLevel: limit.distanceRaises,
      source: limit.source?.wire,
      editedByUser: limit.editedByUser,
    ),
  );
}

db.WarningLevel _level(WarningLevel level) => switch (level) {
  WarningLevel.info => db.WarningLevel.info,
  WarningLevel.warning => db.WarningLevel.warning,
  WarningLevel.critical => db.WarningLevel.critical,
};
