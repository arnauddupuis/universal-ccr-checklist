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

import '../../core/log/app_log.dart';
import '../../data/repositories/runs_repository.dart';
import '../common/write_outcome.dart';
import 'run_row_parts.dart';

/// How the run screen reaches the runs repository: a function that gives
/// it once the data of the application is open, and throws an
/// `ApplicationDataException` when it cannot be opened. The route gives
/// `DiverData.runs` (lib/startup/application_data.dart); a test gives its
/// own. (Task S kept it in a file of its own until the join; task G moved
/// it here when the rest of that file went.)
typedef RunsSource = Future<RunsRepository> Function();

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
/// the saves of a timer land in order with the saves of the fields; it
/// writes one record of a timer once ([saveTimer]).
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

  /// The record of the timer of each step that this queue saved last, as
  /// it was kept ([Saved]).
  final Map<String, (DateTime, Duration?)> _timersSaved = {};

  /// Saves the timer of [stepKey], after every write asked before it.
  ///
  /// A record of a timer is written ONCE: when the record that this queue
  /// saved last for that step is the same start and the same time held, it
  /// is kept already, and the write ends as [Saved] with nothing written.
  /// So the end of a timer that both the join (when the screen opens or
  /// comes back, `settleStepTimers`) and the part of its row see writes its
  /// time held once (task G of the trip build). The check is made when the
  /// write's turn comes, after the writes before it have ended.
  @override
  Future<WriteOutcome<SaveOutcome>> saveTimer(
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) {
    final record = (startedAt.toUtc(), held);
    return save((runs, runId) async {
      if (_timersSaved[stepKey] == record) return const Saved();
      final outcome = await runs.saveTimer(
        runId,
        stepKey,
        startedAt: startedAt,
        held: held,
      );
      if (outcome is Saved) {
        _timersSaved[stepKey] = record;
      } else {
        _timersSaved.remove(stepKey);
      }
      return outcome;
    });
  }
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
