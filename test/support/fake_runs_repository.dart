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

// Test fixtures: the runs repository held in memory, for the widget tests of
// the run screen, the parts, the closing screens, the entry points and the
// history (tasks S, P, C, E, H of the trip build). Every value it gives is a
// TEST FIXTURE that a test puts in; it holds no rule and no domain value, and
// judges nothing.
//
// As the fakes of fake_repositories.dart: it records the writes it is asked
// in [calls], throws [writeFailure] from every write (or the failure of
// [failures] from one kind of write) when it is set, throws [readFailure]
// from a read when it is set, holds its reads on [holdReads] and its writes
// on [holdWrites] (a save that runs, decision D56 (e)), and announces a
// change only when a test calls [emit].
//
// BY DEFAULT IT FOLLOWS THE CONTRACT of RunsRepository, so that a test that
// forgets to set an outcome meets what the real repository does, never a
// kinder answer: a start is refused while a run is in progress
// ([StartRefusedRunInProgress]) and for a list the fake does not offer on
// the unit ([RunGone]); a started run becomes the run in progress and reads
// as opened; a save, a completion, an abort and a cancel answer [RunGone]
// for a run the fake does not hold and [RunAlreadyClosed] for a closed one;
// a completion is refused with the blockers of the run's view
// ([CompletionRefused]) and is not judged for an unreadable run
// ([CompletionNotJudged]); a negative time held throws. A completion, an
// abort and a cancel that are kept change the status of the run that the
// next read gives, as the database would; the fields saved change nothing
// it reads (it judges nothing). An outcome a test sets wins over the
// state.
import 'dart:async';

import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

/// TEST FIXTURE: the writes of [RunsRepository], to fail one kind only.
enum FakeRunWrite {
  /// [RunsRepository.start].
  start,

  /// [RunsRepository.saveRunText].
  saveRunText,

  /// [RunsRepository.saveDateTime].
  saveDateTime,

  /// [RunsRepository.saveStepState].
  saveStepState,

  /// [RunsRepository.saveNumber].
  saveNumber,

  /// [RunsRepository.saveText].
  saveText,

  /// [RunsRepository.saveChoice].
  saveChoice,

  /// [RunsRepository.saveHoursAndMinutes].
  saveHoursAndMinutes,

  /// [RunsRepository.saveTimer].
  saveTimer,

  /// [RunsRepository.complete].
  complete,

  /// [RunsRepository.abort].
  abort,

  /// [RunsRepository.cancel].
  cancel,
}

/// TEST FIXTURE: the runs, in memory.
class FakeRunsRepository implements RunsRepository {
  /// An empty fake: no run in progress, no list, every run gone.
  FakeRunsRepository();

  /// TEST FIXTURE: the name a started run gives its unit.
  static String unitNameOf(int unitId) => 'Fixture unit $unitId';

  final StreamController<DataChange> _changes =
      StreamController<DataChange>.broadcast();

  // ------------------------------------------------------------ the data

  /// What [inProgress] gives.
  RunHead? running;

  /// What [startableLists] gives, by unit; an empty list for a unit that is
  /// not there.
  Map<int, List<StartableList>> startable = {};

  /// What [run] gives, by run; [RunGone] for a run that is not there.
  Map<int, RunRead> runs = {};

  /// What [summaries] gives, by unit; null for a unit that is not there.
  Map<int, List<RunHistoryEntry>> summariesOf = {};

  /// What [record] gives, by run; [RunGone] for a run that is not there.
  Map<int, RecordRead> records = {};

  // ------------------------------------------------------------ outcomes

  /// What [start] gives, whatever the state; null follows the contract:
  /// [StartRefusedRunInProgress] while [running] is set; [RunGone] for a
  /// list that [startable] does not hold for the unit (set this for an
  /// archived unit or a retired list); otherwise [RunStarted] with
  /// [nextId], counted up, the new run becoming [running] and reading as
  /// [RunOpened] with the view of [viewOfStarted].
  StartOutcome? startOutcome;

  /// The number the next run started gets.
  int nextId = 1000;

  /// The view a started run reads as, from its head; null gives a view with
  /// no row (a TEST FIXTURE: no cell, no text, no judgement).
  RunView Function(RunHead head)? viewOfStarted;

  /// What each save gives, by kind, whatever the state; for a kind that is
  /// not there: [RunGone] for a run the fake does not hold,
  /// [RunAlreadyClosed] for a closed one, [Saved] otherwise.
  Map<FakeRunWrite, SaveOutcome> saveOutcomes = {};

  /// What [complete] gives, whatever the state; null follows the contract:
  /// [RunGone], [RunAlreadyClosed], [CompletionNotJudged] for a run read as
  /// [RunUnreadable], [CompletionRefused] with the view's
  /// [RunView.blockers] when there are some, otherwise [RunCompleted], the
  /// run then completed.
  CompleteOutcome? completeOutcome;

  /// What [abort] gives, whatever the state; null follows the contract:
  /// [RunGone], [RunAlreadyClosed], otherwise `RunAborted(reasonKept:
  /// true)`, the run then aborted with its reason.
  AbortOutcome? abortOutcome;

  /// What [cancel] gives, whatever the state; null follows the contract:
  /// [RunGone], [RunAlreadyClosed], otherwise [RunCancelled], the run then
  /// gone.
  CancelOutcome? cancelOutcome;

  // ------------------------------------------------------------ the parts

  /// The writes asked, in order, written as `name(arguments)`; recorded
  /// when each is asked, before it waits on [holdWrites].
  final List<String> calls = [];

  /// Thrown by every read while it is set.
  Object? readFailure;

  /// Thrown by every write while it is set.
  Object? writeFailure;

  /// Thrown by the writes of one kind while it is set, after
  /// [writeFailure].
  Map<FakeRunWrite, Object> failures = {};

  /// While it is set, every read waits for it to complete.
  Completer<void>? holdReads;

  /// While it is set, every write waits for it to complete before it ends.
  Completer<void>? holdWrites;

  /// How many reads were asked.
  int reads = 0;

  /// Announces [change], as the layer does once a write is kept.
  void emit(DataChange change) => _changes.add(change);

  /// Whether a screen listens to the change signal.
  bool get hasListener => _changes.hasListener;

  Future<void> _read() async {
    reads++;
    final hold = holdReads;
    if (hold != null) await hold.future;
    final failure = readFailure;
    if (failure != null) throw failure;
  }

  Future<T> _write<T>(FakeRunWrite kind, String call, T Function() give) async {
    calls.add(call);
    final hold = holdWrites;
    if (hold != null) await hold.future;
    final failure = writeFailure ?? failures[kind];
    if (failure != null) throw failure;
    return give();
  }

  Future<SaveOutcome> _save(FakeRunWrite kind, int runId, String call) =>
      _write(
        kind,
        call,
        () => saveOutcomes[kind] ?? _refusal(runId) ?? const Saved(),
      );

  /// The head of the run [runId] as the fake holds it, or null when it does
  /// not hold it.
  RunHead? _headOf(int runId) => switch (runs[runId]) {
    RunOpened(:final view) => view.head,
    RunUnreadable(:final head) => head,
    RunGone() || null => null,
  };

  /// The refusal of a write on [runId] by its state: [RunGone] for a run the
  /// fake does not hold, [RunAlreadyClosed] for a closed one, null for a run
  /// in progress.
  Object? _closedOrGone(int runId) {
    final head = _headOf(runId);
    if (head == null) return const RunGone();
    return head.state == RunState.inProgress
        ? null
        : RunAlreadyClosed(head.state);
  }

  /// The same, as a save outcome.
  SaveOutcome? _refusal(int runId) => _closedOrGone(runId) as SaveOutcome?;

  /// Closes the run [runId] as [state], with [abortReason]: the next read
  /// gives it closed, with nothing that stops a completion and nothing to
  /// skip; it is no longer [running].
  void _close(int runId, RunState state, {String? abortReason}) {
    final read = runs[runId];
    final head = _headOf(runId)!;
    final closed = RunHead(
      runId: head.runId,
      unitId: head.unitId,
      unitName: head.unitName,
      state: state,
      date: head.date,
      time: head.time,
      listTitle: head.listTitle,
      listLanguage: head.listLanguage,
      lastChangedAt: head.lastChangedAt,
      abortReason: abortReason,
      howEntered: head.howEntered,
    );
    runs[runId] = switch (read) {
      RunOpened(:final view) => RunOpened(
        RunView(
          head: closed,
          diverName: view.diverName,
          location: view.location,
          buddy: view.buddy,
          notes: view.notes,
          unitCellCount: view.unitCellCount,
          appTextsLanguage: view.appTextsLanguage,
          headers: view.headers,
          sections: view.sections,
          unplaced: view.unplaced,
          positiveChecks: view.positiveChecks,
        ),
      ),
      _ => RunUnreadable(closed),
    };
    if (running?.runId == runId) running = null;
  }

  // ------------------------------------------------------------ reads

  @override
  Stream<DataChange> changes() => _changes.stream;

  @override
  Future<RunHead?> inProgress() async {
    await _read();
    return running;
  }

  @override
  Future<List<StartableList>> startableLists(int unitId) async {
    await _read();
    return startable[unitId] ?? const [];
  }

  @override
  Future<RunRead> run(int runId) async {
    await _read();
    return runs[runId] ?? const RunGone();
  }

  @override
  Future<List<RunHistoryEntry>?> summaries(int unitId) async {
    await _read();
    return summariesOf[unitId];
  }

  @override
  Future<RecordRead> record(int runId) async {
    await _read();
    return records[runId] ?? const RunGone();
  }

  // ------------------------------------------------------------ writes

  @override
  Future<StartOutcome> start({
    required int unitId,
    required int definitionId,
    required CalendarDate date,
    required ClockTime time,
  }) => _write(
    FakeRunWrite.start,
    'start($unitId, $definitionId, $date, $time)',
    () => startOutcome ?? _start(unitId, definitionId, date, time),
  );

  /// The instants given to [startAt], in order.
  final List<DateTime> startedAts = [];

  /// As the contract says: [start] on the calendar day and the time of day
  /// of [startedAt] (recorded in [calls] as that `start`), with [startedAt]
  /// kept in [startedAts].
  @override
  Future<StartOutcome> startAt({
    required int unitId,
    required int definitionId,
    required DateTime startedAt,
  }) {
    startedAts.add(startedAt);
    return start(
      unitId: unitId,
      definitionId: definitionId,
      date: CalendarDate.fromDateTime(startedAt),
      time: ClockTime.fromDateTime(startedAt),
    );
  }

  StartOutcome _start(
    int unitId,
    int definitionId,
    CalendarDate date,
    ClockTime time,
  ) {
    final inProgress = running;
    if (inProgress != null) return StartRefusedRunInProgress(inProgress);
    final list = startable[unitId]
        ?.where((l) => l.definitionId == definitionId)
        .firstOrNull;
    if (list == null) return const RunGone();
    final head = RunHead(
      runId: nextId++,
      unitId: unitId,
      unitName: unitNameOf(unitId),
      state: RunState.inProgress,
      date: date,
      time: time,
      listTitle: list.title,
      listLanguage: list.listLanguage,
      lastChangedAt: DateTime.utc(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
    running = head;
    runs[head.runId] = RunOpened(
      viewOfStarted?.call(head) ??
          RunView(
            head: head,
            diverName: null,
            location: null,
            buddy: null,
            notes: null,
            unitCellCount: 0,
            appTextsLanguage: list.listLanguage,
            headers: const [],
            sections: const [],
          ),
    );
    return RunStarted(head.runId);
  }

  @override
  Future<SaveOutcome> saveRunText(int runId, RunText field, String text) =>
      _save(
        FakeRunWrite.saveRunText,
        runId,
        'saveRunText($runId, ${field.name}, $text)',
      );

  @override
  Future<SaveOutcome> saveDateTime(
    int runId,
    CalendarDate date,
    ClockTime? time,
  ) => _save(
    FakeRunWrite.saveDateTime,
    runId,
    'saveDateTime($runId, $date, $time)',
  );

  @override
  Future<SaveOutcome> saveStepState(
    int runId,
    String stepKey,
    AnswerState state,
  ) => _save(
    FakeRunWrite.saveStepState,
    runId,
    'saveStepState($runId, $stepKey, ${state.name})',
  );

  @override
  Future<SaveOutcome> saveNumber(
    int runId,
    RunValueTarget target, {
    required ExactDecimal? number,
    required String? typedText,
    required RunUnit typedIn,
  }) => _save(
    FakeRunWrite.saveNumber,
    runId,
    'saveNumber($runId, ${_target(target)}, $number, $typedText, $typedIn)',
  );

  @override
  Future<SaveOutcome> saveText(
    int runId,
    RunValueTarget target,
    String? text,
  ) => _save(
    FakeRunWrite.saveText,
    runId,
    'saveText($runId, ${_target(target)}, $text)',
  );

  @override
  Future<SaveOutcome> saveChoice(
    int runId,
    RunValueTarget target,
    String? optionId,
  ) => _save(
    FakeRunWrite.saveChoice,
    runId,
    'saveChoice($runId, ${_target(target)}, $optionId)',
  );

  /// Throws an [ArgumentError] for a negative [minutes], [minutes] with a
  /// [typedText], or a [typedText] not of the form of
  /// [RunEntryHoursAndMinutes.typedOf] with minutes of 60 or more (decision
  /// D93 (2)): programming errors (the contract of
  /// [RunsRepository.saveHoursAndMinutes]), before anything is recorded.
  @override
  Future<SaveOutcome> saveHoursAndMinutes(
    int runId,
    RunValueTarget target, {
    required int? minutes,
    required String? typedText,
  }) async {
    if (minutes != null && (minutes < 0 || typedText != null)) {
      throw ArgumentError.value(minutes, 'minutes');
    }
    if (typedText != null) {
      // While it is not a duration yet, and only then (decision D93 (2)):
      // the minutes as typed are a whole number of 60 or more.
      final typed = RunEntryHoursAndMinutes.typedOf(typedText);
      final m = typed == null ? null : int.tryParse(typed.$2);
      if (m == null || m < RunEntryHoursAndMinutes.minutesPerHour) {
        throw ArgumentError.value(typedText, 'typedText');
      }
    }
    return _save(
      FakeRunWrite.saveHoursAndMinutes,
      runId,
      'saveHoursAndMinutes($runId, ${_target(target)}, $minutes, $typedText)',
    );
  }

  /// Throws an [ArgumentError] for a negative [held], a programming error
  /// (the contract of [RunsRepository.saveTimer]), before anything is
  /// recorded.
  @override
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) async {
    if (held != null && held.isNegative) {
      throw ArgumentError.value(held, 'held', 'a time held is never negative');
    }
    return _save(
      FakeRunWrite.saveTimer,
      runId,
      'saveTimer($runId, $stepKey, ${startedAt.toUtc().toIso8601String()}, '
      '${held?.inMicroseconds})',
    );
  }

  @override
  Future<CompleteOutcome> complete(int runId) => _write(
    FakeRunWrite.complete,
    'complete($runId)',
    () => completeOutcome ?? _complete(runId),
  );

  CompleteOutcome _complete(int runId) {
    if (_closedOrGone(runId) case final CompleteOutcome refused) {
      return refused;
    }
    switch (runs[runId]) {
      case RunOpened(:final view) when view.blockers.isNotEmpty:
        return CompletionRefused(view.blockers);
      case RunUnreadable():
        return const CompletionNotJudged();
      case _:
        _close(runId, RunState.completed);
        return const RunCompleted();
    }
  }

  @override
  Future<AbortOutcome> abort(int runId, {String? reason}) => _write(
    FakeRunWrite.abort,
    'abort($runId, $reason)',
    () => abortOutcome ?? _abort(runId, reason),
  );

  /// The steps given to each [abortWithStoppedTimers], in order (follow-up
  /// FU11: the timers that the abort itself stopped).
  final List<Set<String>> abortStops = [];

  /// Records [stoppedByAbort] in [abortStops], then aborts as [abort] does,
  /// through it (its call is recorded in [calls] as an abort's).
  @override
  Future<AbortOutcome> abortWithStoppedTimers(
    int runId, {
    String? reason,
    required Set<String> stoppedByAbort,
  }) {
    abortStops.add(Set.of(stoppedByAbort));
    return abort(runId, reason: reason);
  }

  AbortOutcome _abort(int runId, String? reason) {
    if (_closedOrGone(runId) case final AbortOutcome refused) return refused;
    _close(runId, RunState.aborted, abortReason: reason);
    return const RunAborted(reasonKept: true);
  }

  @override
  Future<CancelOutcome> cancel(int runId) => _write(
    FakeRunWrite.cancel,
    'cancel($runId)',
    () => cancelOutcome ?? _cancel(runId),
  );

  CancelOutcome _cancel(int runId) {
    if (_closedOrGone(runId) case final CancelOutcome refused) return refused;
    runs.remove(runId);
    if (running?.runId == runId) running = null;
    return const RunCancelled();
  }

  static String _target(RunValueTarget t) =>
      '${t.stepKey}, ${t.valueKey}, ${t.subject}';
}
