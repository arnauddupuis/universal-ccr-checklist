import 'dart:async';

import '../../core/log/app_log.dart';
import '../../data/repositories/runs_repository.dart';
import '../common/write_outcome.dart';
import 'run_access.dart';
import 'run_row_parts.dart';

/// The writes of ONE screen of a run, in the order they were asked
/// (decision D34: one durable transaction for each change of a field,
/// "every time a field is changed, we need to save the current state of
/// the checklist"; REQUIREMENTS.md, "Execute a checklist").
///
/// Each write starts once the one before it has ended, whatever its
/// outcome: two fast changes of one field land in the order they were
/// typed, so the last one typed is the one kept, and a slow write is never
/// overtaken by a fast one. Each write runs inside `runWrite`: what no
/// diver causes is logged once and ends as [WriteFailed]; nothing here
/// throws.
///
/// It is also the [RunRowWrites] of the parts of the run screen, so that
/// the saves of a timer land in order with the saves of the fields.
final class RunWriteQueue implements RunRowWrites {
  /// The writes of the run [runId], through [runs], logged to [log].
  RunWriteQueue({required this.runs, required this.runId, required this.log});

  /// The runs repository.
  final RunsSource runs;

  /// The run.
  final int runId;

  /// The log of the application.
  final AppLog log;

  /// The fixed sentence that the log gets when a write of a run fails.
  static const String failure = 'A change of a checklist could not be saved';

  Future<void> _last = Future<void>.value();
  int _waiting = 0;

  /// How many writes are asked and not ended.
  int get waiting => _waiting;

  /// Ends once every write asked until now has ended.
  Future<void> get drained => _last;

  /// Asks [write] after every write asked before it, and gives how it
  /// ended.
  Future<WriteOutcome<SaveOutcome>> save(
    Future<SaveOutcome> Function(RunsRepository runs, int runId) write,
  ) {
    final done = Completer<WriteOutcome<SaveOutcome>>();
    _waiting++;
    _last = _last.then((_) async {
      final outcome = await runWrite(
        () async => write(await runs(), runId),
        log: log,
        failure: failure,
      );
      _waiting--;
      done.complete(outcome);
    });
    return done.future;
  }

  @override
  Future<WriteOutcome<SaveOutcome>> saveTimer(
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) => save(
    (runs, runId) =>
        runs.saveTimer(runId, stepKey, startedAt: startedAt, held: held),
  );
}

/// How a save of a field ended, as the field says it: nothing to say, or
/// why what is typed was not saved.
enum RunSaveTrouble {
  /// The save could not be made (the database or the phone failed).
  failed,

  /// The database cannot store what is typed.
  notStorable,

  /// The checklist was closed or cancelled meanwhile.
  closed,

  /// At the date typed, a position of the unit does not hold exactly one
  /// cell, or holds another cell than the one the values point to.
  cellsAtDate,
}

/// What the field says of [outcome]: null when the save is kept.
RunSaveTrouble? troubleOf(WriteOutcome<SaveOutcome> outcome) =>
    switch (outcome) {
      WriteDone(value: Saved()) => null,
      WriteDone(value: SaveRefusedNotStorable()) => RunSaveTrouble.notStorable,
      WriteDone(value: RunAlreadyClosed() || RunGone()) =>
        RunSaveTrouble.closed,
      WriteDone(value: RefusedCellsAtDate()) => RunSaveTrouble.cellsAtDate,
      // The runs repository never throws the refusals of the units
      // (runs_repository.dart): a refusal or a row gone that reaches here
      // is a save that was not made.
      WriteRefused() || WriteGone() || WriteFailed() => RunSaveTrouble.failed,
    };
