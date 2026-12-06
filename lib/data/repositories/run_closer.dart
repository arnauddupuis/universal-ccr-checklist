/// The one way the application closes a run, completed or aborted, with
/// the warnings that the rules give for it (docs/step-7/database.md,
/// "Closing a run with its warnings"; docs/step-7/rules.md, 2.4 and 2.8).
///
/// Pure Dart: no Flutter import.
library;

import '../../rules/judge_run.dart';
import '../../rules/judgement.dart';
import '../../rules/run_input.dart';
import '../db/local_database.dart' as db;
import '../format/format_model.dart';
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

/// Closes the runs of [database]. No other code of the application calls
/// the closing methods of `LocalDatabase`, and no code of the application
/// records a warning on a run in progress (a test reads the sources).
///
/// A run is closed with its warnings in one transaction (decision B of
/// milestone M3): the database reads the run, [warningsAtClosing] judges it
/// with the rules, on its own frozen copies and at its own date, the
/// warnings are written, and the hash is computed over them. A critical
/// warning never stops the closing (REQUIREMENTS.md: "A critical warning is
/// recorded but does not prevent the checklist from finishing"), and what
/// the rules could not judge is never recorded.
class RunCloser {
  /// Closes the runs of [database].
  const RunCloser({required this.database});

  /// Where the runs are.
  final db.LocalDatabase database;

  /// Marks the run [runId] as completed, with its warnings.
  ///
  /// Throws what `LocalDatabase.completeRun` throws: among them a
  /// [db.ClosedRunException] for a run already closed, and a
  /// [FrozenRunException] when the run cannot be read from its own row. In
  /// every case nothing is written: the run stays in progress, with no
  /// warning.
  Future<void> complete(int runId) =>
      database.completeRun(runId, warnings: warningsAtClosing);

  /// Marks the run [runId] as aborted, with its warnings (REQUIREMENTS.md,
  /// of an aborted checklist: "Its values count in the statistics") and the
  /// optional [reason].
  ///
  /// Throws an [AbortReasonRefusedException] when [reason] cannot be
  /// stored; otherwise as [complete]. In every case nothing is written.
  Future<void> abort(int runId, {String? reason}) async {
    try {
      await database.abortRun(
        runId,
        reason: reason,
        warnings: warningsAtClosing,
      );
    } on ArgumentError catch (e) {
      if (e.name == 'reason') throw AbortReasonRefusedException(runId);
      rethrow;
    }
  }
}

/// The warnings to record for [run], as the transaction that closes it
/// reads it: its frozen copies decoded from its own row (`decodeFrozenRun`),
/// judged by `judgeRun` at the date of the run, never the clock. Throws a
/// [FrozenRunException] when the run cannot be read from its own row; the
/// rules themselves throw nothing.
List<db.NewWarning> warningsAtClosing(db.RunAtClosing run) {
  final frozen = decodeFrozenRun(run.run);
  final judgement = judgeRun(judgementInputOf(run, frozen));
  return [for (final w in judgement.warnings) newWarningOf(run.run.id, w)];
}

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
        if (pointed.contains(c.id))
          c.id: RunCell(
            cellId: c.id,
            position: c.position,
            installationDate: c.installationDate,
            manufacture: switch (c.manufactureDate) {
              null => null,
              final m => MonthDate(m.year, m.month, m.day),
            },
          ),
    },
  );
}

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
