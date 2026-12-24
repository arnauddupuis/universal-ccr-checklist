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

/// The timer of a timed step, pure (milestone M6, work item W-C of
/// docs/step-7/reviews/m5/map-m6.md; decision D61 (h)).
///
/// For a row of a frozen checklist and an instant "now" given by the caller,
/// it says what the timer shows and what the run records as the time held.
/// It has no clock of its own, imports no Flutter and no file of the layer:
/// its input is a [TimerRecord] (the start instant and the time held of the
/// answer).
///
/// **The timer of a row is built ONCE.** The runs repository calls
/// [rowTimerOf] on the run's FROZEN row and FROZEN cell types, and the view
/// of the timed row carries that [RowTimer] with the [TimerRecord] stored
/// (`RunTimedView`, lib/data/repositories/run_view.dart). A screen or a part
/// never calls [rowTimerOf] and never derives a timer from anything else: it
/// passes what the view carries to [timerPhase], [startTimer], [stopTimer],
/// [settleTimer], [chooseKeepGoing], [settleStepTimers] and
/// [stepTimersAtClosing]. So what is shown and what is stored come from one
/// timer.
///
/// It lives in lib/rules so that the runs repository (lib/data/repositories)
/// and the screens may both import it: it is pure, as the rules are
/// (test/rules/pure_rules_test.dart), and holds no number of a sheet
/// (tools/lint/no_numeric_literals.py).
///
/// What it holds to (REQUIREMENTS.md, "Timed steps" and "End of a timer"):
/// - the duration, its kind and "keep going" come from the file through
///   [resolveDuration], for the row's own decided role only (never the
///   duration of another role); a maximum never keeps going;
/// - no timer run records no time held (never 0);
/// - a timer that reaches its end records a time held equal to its duration
///   exactly, never the instant at which the end is seen;
/// - the time is always computed from the start instant, never counted;
/// - a clock that moved back never gives a negative time;
/// - running a timer again overwrites the time held of the earlier run.
library;

import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'durations.dart';
import 'judgement.dart';
import 'limits.dart' show firstQuestion;

/// What a run stores of the timer of one step: when it was started, and the
/// time held. Both null: no timer was run. The run screen fills it from the
/// answer of the step, and writes back what [startTimer], [stopTimer] and
/// [settleTimer] return.
final class TimerRecord extends FormatValue {
  /// A record. Throws an [ArgumentError] for a negative [held], which the
  /// database refuses too.
  TimerRecord({this.startedAt, this.held}) {
    final h = held;
    if (h != null && h.isNegative) {
      throw ArgumentError.value(h, 'held', 'a time held is never negative');
    }
  }

  /// No timer run: no start, no time held.
  static final TimerRecord none = TimerRecord();

  /// When the timer was last started, or null.
  final DateTime? startedAt;

  /// The time held, or null when none is recorded.
  final Duration? held;

  @override
  List<Object?> get props => [startedAt?.toUtc(), held];

  @override
  String toString() => 'TimerRecord(startedAt: $startedAt, held: $held)';
}

/// Why a row with a duration has no timer in this version.
enum TimerUnsupported {
  /// The row has several roles: the run stores one timer per step, and no
  /// shipped sheet has such a row (map of M6, open point O8).
  severalRoles,

  /// The duration does not fit a whole number of milliseconds, the
  /// precision at which the run stores a time held: the time recorded at
  /// the end would be shorter than the duration.
  notWholeMilliseconds,

  /// The duration does not fit a [Duration].
  tooLong,
}

/// The timer of a row: none, not decided, not supported, or a timed row.
sealed class RowTimer extends FormatValue {
  const RowTimer();
}

/// The row has no duration: no timer is offered.
final class NoTimer extends RowTimer {
  /// None.
  const NoTimer();

  @override
  List<Object?> get props => const [];
}

/// The duration of the row is not decided on its sheet: [why] (its
/// question, or a reason). No timer is offered.
final class TimerNotDecided extends RowTimer {
  /// Not decided.
  const TimerNotDecided(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// The row has a duration that this version cannot time, [reason].
final class TimerNotSupported extends RowTimer {
  /// Not supported.
  const TimerNotSupported(this.reason);

  /// Why.
  final TimerUnsupported reason;

  @override
  List<Object?> get props => [reason];
}

/// A row with a timer: its [duration] as the file gives it, and [length],
/// the same duration as a [Duration], exact.
final class TimedRow extends RowTimer {
  /// A timed row; use [rowTimerOf].
  const TimedRow._(this.duration, this.length);

  /// The duration, its kind and "keep going", as resolved from the file.
  final ResolvedDuration duration;

  /// The duration, exactly.
  final Duration length;

  /// Whether "keep going" is offered once the timer reached its end: only
  /// when the file offers it, and never on a maximum ([resolveDuration]).
  bool get keepGoingOffered => duration.keepGoing == KeepGoing.offered;

  @override
  List<Object?> get props => [duration, length];
}

/// The timer of [row], with the general rules of [cellTypes].
///
/// The role asked is the row's own decided role; with no role, none. A row
/// whose one role is not decided keeps its one duration given without a
/// role, which is its duration whatever the answer (docs/step-7/rules.md,
/// R11, rule 1); any other duration then waits for the question of the
/// role. A row with several roles has no timer in this version.
RowTimer rowTimerOf(ChecklistRow row, CellTypesFile cellTypes) {
  if (row.roles.isNotEmpty && row.roles.singleOrNull == null) {
    return const TimerNotSupported(TimerUnsupported.severalRoles);
  }
  final DurationResolution resolution;
  final roleQuestion = firstQuestion(row.roles);
  if (roleQuestion != null) {
    final single = row.durations.singleOrNull;
    final ownWhateverTheRole =
        single != null &&
        single.forRole == null &&
        (single is TimedDuration || single is UndecidedDuration);
    if (!ownWhateverTheRole) return TimerNotDecided(WaitsFor(roleQuestion));
    resolution = resolveDuration(row, null, cellTypes);
  } else {
    final role = row.roles.singleOrNull?.valueOrNull;
    resolution = resolveDuration(row, role, cellTypes);
  }
  switch (resolution) {
    case NoDuration():
      return const NoTimer();
    case DurationNotDecided(:final why):
      return TimerNotDecided(why);
    case ResolvedDuration():
      final length = resolution.asDuration;
      if (length == null) {
        return const TimerNotSupported(TimerUnsupported.tooLong);
      }
      if (_toMilliseconds(length) != length || !resolution.reachedBy(length)) {
        return const TimerNotSupported(TimerUnsupported.notWholeMilliseconds);
      }
      return TimedRow._(resolution, length);
  }
}

/// What a timer shows at an instant.
sealed class TimerPhase extends FormatValue {
  const TimerPhase();
}

/// Not started: no start and no time held.
final class TimerReady extends TimerPhase {
  /// Ready.
  const TimerReady();

  @override
  List<Object?> get props => const [];
}

/// Running, before its end.
final class TimerRunning extends TimerPhase {
  /// Running.
  const TimerRunning({
    required this.elapsed,
    required this.remaining,
    required this.endsAt,
    required this.clockMovedBack,
  });

  /// The time since the start, never negative.
  final Duration elapsed;

  /// The time left, above zero.
  final Duration remaining;

  /// The instant of the end, in UTC: the start plus the duration.
  final DateTime endsAt;

  /// The instant given is before the start: the clock of the phone moved
  /// back. The time elapsed is then shown as zero.
  final bool clockMovedBack;

  /// The time left as shown: whole seconds, rounded UP, so that the diver
  /// never reads zero while time remains.
  Duration get shownRemaining => _wholeSecondsUp(remaining);

  /// The time elapsed as shown: whole seconds, rounded down.
  Duration get shownElapsed => _wholeSecondsDown(elapsed);

  @override
  List<Object?> get props => [elapsed, remaining, endsAt, clockMovedBack];
}

/// Ended by itself: the time held is the duration. [recorded] is false
/// while the run does not hold it yet: the screen writes what
/// [settleTimer] returns.
final class TimerReached extends TimerPhase {
  /// Reached.
  const TimerReached({required this.recorded, required this.keepGoing});

  /// Whether the run already holds the time held of the end.
  final bool recorded;

  /// Whether "keep going" may be offered now.
  final bool keepGoing;

  @override
  List<Object?> get props => [recorded, keepGoing];
}

/// The diver chose "keep going" once the end was reached: the time counts
/// on from the start. The run holds the duration as the time held (or, until
/// the end is written, nothing) until the diver stops, and a stop records
/// the time since the start, never below the duration (the choice lives in
/// memory: decision D61 (h); see [KeepGoingChoice]).
final class TimerKeepingGoing extends TimerPhase {
  /// Keeping going.
  const TimerKeepingGoing(this.elapsed);

  /// The time since the start, never below the duration.
  final Duration elapsed;

  /// The time elapsed as shown: whole seconds, rounded down.
  Duration get shownElapsed => _wholeSecondsDown(elapsed);

  @override
  List<Object?> get props => [elapsed];
}

/// Stopped by the diver: [held] is the time held, and [reached] whether it
/// reached the duration ([ResolvedDuration.reachedBy], as the rules judge
/// it).
final class TimerStopped extends TimerPhase {
  /// Stopped.
  const TimerStopped({required this.held, required this.reached});

  /// The time held.
  final Duration held;

  /// Whether it reached the duration.
  final bool reached;

  @override
  List<Object?> get props => [held, reached];
}

/// What the timer of [timed] shows at [now], from its [record]. [keptGoing]
/// is the diver's choice of "keep going" for THIS start of the timer, which
/// the screen keeps in memory ([keptGoingFor] gives it from a
/// [KeepGoingChoice]); it counts only once the timer reached its end, and
/// only where "keep going" is offered. It counts also when the end is not
/// written yet: a diver who chooses "keep going" before the write of the end
/// lands keeps going, and a later stop records the time really held.
///
/// **A choice still held after a stop.** A record cannot tell a stop from
/// the end: with [keptGoing] true, a time held EQUAL to the duration reads
/// as [TimerKeepingGoing] (the end written, then kept going), also when the
/// diver stopped exactly at the end while keeping going ([stopTimer] then
/// records the duration). [stepTimersAtClosing] would then stop that timer
/// again, at the time to the closing. So the holder of the choices must
/// forget the choice of a step once a stop of it is kept (the timer part
/// does: lib/ui/run/parts/timed_step_part.dart), and a new start forgets it
/// too ([keptGoingFor]). Docs/step-7/reviews/m5/wave-2-report-p.md,
/// "Changes needed" 2.
TimerPhase timerPhase(
  TimedRow timed,
  TimerRecord record,
  DateTime now, {
  bool keptGoing = false,
}) {
  final start = record.startedAt;
  final held = record.held;
  if (held == null) {
    if (start == null) return const TimerReady();
    final elapsed = _elapsed(start, now);
    if (elapsed >= timed.length) {
      if (keptGoing && timed.keepGoingOffered) {
        return TimerKeepingGoing(elapsed);
      }
      return TimerReached(recorded: false, keepGoing: timed.keepGoingOffered);
    }
    return TimerRunning(
      elapsed: elapsed,
      remaining: timed.length - elapsed,
      endsAt: _endOf(start, timed),
      clockMovedBack: now.isBefore(start),
    );
  }
  if (held == timed.length) {
    if (keptGoing && timed.keepGoingOffered && start != null) {
      return TimerKeepingGoing(_atLeast(_elapsed(start, now), timed.length));
    }
    return TimerReached(recorded: true, keepGoing: timed.keepGoingOffered);
  }
  return TimerStopped(held: held, reached: timed.duration.reachedBy(held));
}

/// Whether a timer in [phase] can be started: not started, ended, or
/// stopped ("run again"). Never while it runs or keeps going.
bool canStart(TimerPhase phase) => switch (phase) {
  TimerReady() || TimerReached() || TimerStopped() => true,
  TimerRunning() || TimerKeepingGoing() => false,
};

/// Whether a timer in [phase] can be stopped by the diver.
bool canStop(TimerPhase phase) => switch (phase) {
  TimerRunning() || TimerKeepingGoing() => true,
  TimerReady() || TimerReached() || TimerStopped() => false,
};

/// The diver's choice of "keep going", held in memory by the screen
/// (decision D61 (h)), for ONE start of the timer: the instant of the start
/// it was made on, as the run stores it. A new start ("run again") is
/// another instant, so the choice no longer holds ([keptGoingFor]): each
/// end is kept going only when the diver chooses it again.
final class KeepGoingChoice extends FormatValue {
  /// The choice, made on the start [startedAt]; use [chooseKeepGoing].
  const KeepGoingChoice._(this.startedAt);

  /// The start the choice was made on, in UTC.
  final DateTime startedAt;

  @override
  List<Object?> get props => [startedAt.toUtc()];
}

/// The choice of "keep going" on the timer of [timed] at [now], from its
/// [record]; null when "keep going" cannot be chosen now: only once the
/// end is reached ([TimerReached], written or not) and where it is offered
/// ([TimedRow.keepGoingOffered]; never on a maximum).
KeepGoingChoice? chooseKeepGoing(
  TimedRow timed,
  TimerRecord record,
  DateTime now,
) {
  final start = record.startedAt;
  return switch (timerPhase(timed, record, now)) {
    TimerReached(keepGoing: true) when start != null => KeepGoingChoice._(
      start.toUtc(),
    ),
    _ => null,
  };
}

/// Whether [choice] holds for the timer whose record is [record]: it was
/// made on the start that [record] holds. After a new start it no longer
/// holds, whatever the screen still keeps.
bool keptGoingFor(KeepGoingChoice? choice, TimerRecord record) {
  final start = record.startedAt;
  return choice != null &&
      start != null &&
      choice.startedAt.isAtSameMomentAs(start);
}

/// What the run records when the diver starts the timer of [timed] at
/// [now], or runs it again after an end or a stop: the start, at the
/// precision at which the run stores it (whole milliseconds, UTC), and no
/// time held. Running again OVERWRITES the time held of the earlier run
/// (decision D61 (h)): nothing of [current] is kept or added. Null when the
/// timer cannot be started now ([canStart]): it runs or keeps going.
TimerRecord? startTimer(
  TimedRow timed,
  TimerRecord current,
  DateTime now, {
  bool keptGoing = false,
}) => canStart(timerPhase(timed, current, now, keptGoing: keptGoing))
    ? TimerRecord(startedAt: _toMillisecondInstant(now), held: null)
    : null;

/// What the run records when the diver stops the timer of [timed] at
/// [now], or null when there is nothing to stop.
///
/// Running and before its end: the time since the start, cut to whole
/// milliseconds (never rounded up) and never negative. At or after its end,
/// not yet recorded: the duration exactly, never the time to [now]. Keeping
/// going: the time since the start, never below the duration that it
/// already reached.
///
/// The closing of a run calls it for a timer still running (decision D61
/// (h): "a timer still running at the closing records the time elapsed").
TimerRecord? stopTimer(
  TimedRow timed,
  TimerRecord record,
  DateTime now, {
  bool keptGoing = false,
}) {
  final start = record.startedAt;
  switch (timerPhase(timed, record, now, keptGoing: keptGoing)) {
    case TimerRunning(:final elapsed):
      return TimerRecord(startedAt: start, held: _toMilliseconds(elapsed));
    case TimerReached(recorded: false):
      return TimerRecord(startedAt: start, held: timed.length);
    case TimerKeepingGoing(:final elapsed):
      return TimerRecord(
        startedAt: start,
        held: _atLeast(_toMilliseconds(elapsed), timed.length),
      );
    case TimerReady() || TimerReached() || TimerStopped():
      return null;
  }
}

/// What the run records when the timer of [timed] has reached its end at
/// [now] and the run does not hold it yet: the duration exactly, whatever
/// the time since the end (the application was away, the phone slept).
/// Null when there is nothing to settle.
TimerRecord? settleTimer(TimedRow timed, TimerRecord record, DateTime now) =>
    switch (timerPhase(timed, record, now)) {
      TimerReached(recorded: false) => TimerRecord(
        startedAt: record.startedAt,
        held: timed.length,
      ),
      _ => null,
    };

/// One write of a timer: [record] for the step [stepKey].
final class TimerWrite extends FormatValue {
  /// A write.
  const TimerWrite(this.stepKey, this.record);

  /// The step: the identifier of its row.
  final String stepKey;

  /// What to store.
  final TimerRecord record;

  @override
  List<Object?> get props => [stepKey, record];
}

/// A timer still running: its step and the instant of its end, for the
/// alert to schedule again.
final class RunningTimer extends FormatValue {
  /// Running.
  const RunningTimer(this.stepKey, this.endsAt);

  /// The step: the identifier of its row.
  final String stepKey;

  /// The instant of its end, in UTC.
  final DateTime endsAt;

  @override
  List<Object?> get props => [stepKey, endsAt];
}

/// What [settleTimers] gives.
final class TimerSettlement extends FormatValue {
  /// A settlement.
  TimerSettlement(List<TimerWrite> writes, List<RunningTimer> running)
    : writes = List.unmodifiable(writes),
      running = List.unmodifiable(running);

  /// The time held to record for each timer that reached its end while the
  /// screen was away: the duration.
  final List<TimerWrite> writes;

  /// The timers still running, with their end.
  final List<RunningTimer> running;

  @override
  List<Object?> get props => [writes, running];
}

/// The timer of one step as the view of a run carries it: the step
/// [stepKey], its [timer] built once by the runs repository with
/// [rowTimerOf] on the frozen row and cell types, and its [record] as
/// stored. What [settleStepTimers] and [stepTimersAtClosing] take.
final class StepTimer extends FormatValue {
  /// The timer of [stepKey].
  const StepTimer({
    required this.stepKey,
    required this.timer,
    required this.record,
  });

  /// The step: the identifier of its row.
  final String stepKey;

  /// Its timer; only a [TimedRow] can run.
  final RowTimer timer;

  /// What the run stores of it.
  final TimerRecord record;

  @override
  List<Object?> get props => [stepKey, timer, record];
}

/// The timers [timers] at [now], when the run screen opens or comes back:
/// each timer whose end has passed and whose time held is not recorded
/// ends AT ITS END (its time held is the duration, never the time to
/// [now]); each timer still running is listed with its end. A step whose
/// timer is not a [TimedRow], or that has run no timer, gives nothing.
TimerSettlement settleStepTimers(Iterable<StepTimer> timers, DateTime now) {
  final writes = <TimerWrite>[];
  final running = <RunningTimer>[];
  for (final (key, timed, record) in _running(timers)) {
    final settled = settleTimer(timed, record, now);
    if (settled != null) writes.add(TimerWrite(key, settled));
    if (timerPhase(timed, record, now) case TimerRunning(:final endsAt)) {
      running.add(RunningTimer(key, endsAt));
    }
  }
  return TimerSettlement(writes, running);
}

/// The time held to record for each timer of [timers] that still runs when
/// the run is completed or aborted at [now] (decision D61 (h)): the time
/// elapsed for a timer before its end, the duration for one past its end
/// that is not recorded yet, and the time elapsed for one that keeps going
/// ([keptGoing] holds the choice of the diver by step key; a choice made on
/// an earlier start does not hold: [keptGoingFor]). A timer that is not
/// running gives nothing.
List<TimerWrite> stepTimersAtClosing(
  Iterable<StepTimer> timers,
  DateTime now, {
  Map<String, KeepGoingChoice> keptGoing = const {},
}) => _atClosing(
  timers,
  now,
  (key, record) => keptGoingFor(keptGoing[key], record),
);

/// The timers of [list] at [now], when the run screen opens or comes back:
/// each timer whose end has passed and whose time held is not recorded
/// ends AT ITS END (its time held is the duration, never the time to
/// [now]); each timer still running is listed with its end. [records] holds
/// the record of each step by its key; a step without one has run no
/// timer. The rows are those of the frozen list, with the general rules of
/// [cellTypes].
///
/// The same as [settleStepTimers] on the timers of the rows of [list]; the
/// screens call [settleStepTimers] on what the view carries.
TimerSettlement settleTimers({
  required ChecklistList list,
  required CellTypesFile cellTypes,
  required Map<String, TimerRecord> records,
  required DateTime now,
}) => settleStepTimers(_stepTimersOf(list, cellTypes, records), now);

/// The time held to record for each timer of [list] that still runs when
/// the run is completed or aborted at [now] (decision D61 (h)): the time
/// elapsed for a timer before its end, the duration for one past its end
/// that is not recorded yet, and the time elapsed for one that keeps going
/// ([keptGoing] holds the keys of the steps whose diver chose "keep
/// going"). A timer that is not running gives nothing.
///
/// The same as [stepTimersAtClosing] on the timers of the rows of [list],
/// with the choice held as a set of step keys; the screens call
/// [stepTimersAtClosing] on what the view carries.
List<TimerWrite> timersAtClosing({
  required ChecklistList list,
  required CellTypesFile cellTypes,
  required Map<String, TimerRecord> records,
  required DateTime now,
  Set<String> keptGoing = const {},
}) => _atClosing(
  _stepTimersOf(list, cellTypes, records),
  now,
  (key, _) => keptGoing.contains(key),
);

/// What [stepTimersAtClosing] gives, with [keptGoing] telling for each step
/// whether the diver keeps going.
List<TimerWrite> _atClosing(
  Iterable<StepTimer> timers,
  DateTime now,
  bool Function(String stepKey, TimerRecord record) keptGoing,
) => [
  for (final (key, timed, record) in _running(timers))
    if (stopTimer(timed, record, now, keptGoing: keptGoing(key, record))
        case final stopped?)
      TimerWrite(key, stopped),
];

/// The timers of the rows of [list], with their record in [records] (none
/// for a step without one).
Iterable<StepTimer> _stepTimersOf(
  ChecklistList list,
  CellTypesFile cellTypes,
  Map<String, TimerRecord> records,
) sync* {
  final rows = [...list.headers, for (final s in list.sections) ...s.rows];
  for (final row in rows) {
    final record = records[row.id];
    if (record == null || record.startedAt == null) continue;
    yield StepTimer(
      stepKey: row.id,
      timer: rowTimerOf(row, cellTypes),
      record: record,
    );
  }
}

/// The timers of [timers] that can run and were started.
Iterable<(String, TimedRow, TimerRecord)> _running(
  Iterable<StepTimer> timers,
) sync* {
  for (final t in timers) {
    final timer = t.timer;
    if (timer is TimedRow && t.record.startedAt != null) {
      yield (t.stepKey, timer, t.record);
    }
  }
}

/// The time from [start] to [now], never negative.
Duration _elapsed(DateTime start, DateTime now) =>
    _atLeast(now.difference(start), const Duration());

/// The end of a timer started at [start].
DateTime _endOf(DateTime start, TimedRow timed) =>
    start.toUtc().add(timed.length);

/// The longer of [a] and [b].
Duration _atLeast(Duration a, Duration b) => a < b ? b : a;

/// [d] cut to whole milliseconds, towards zero.
Duration _toMilliseconds(Duration d) =>
    Duration(milliseconds: d.inMilliseconds);

/// [instant] in UTC, cut to whole milliseconds: what the run stores (the
/// microseconds within its millisecond taken off).
DateTime _toMillisecondInstant(DateTime instant) {
  final utc = instant.toUtc();
  return utc.subtract(Duration(microseconds: utc.microsecond));
}

/// One second, the unit s of the time shown.
const Duration _oneSecond = Duration(
  microseconds: Duration.microsecondsPerSecond,
);

/// [d] in whole seconds, rounded down.
Duration _wholeSecondsDown(Duration d) => Duration(seconds: d.inSeconds);

/// [d] in whole seconds, rounded up.
Duration _wholeSecondsUp(Duration d) {
  final down = _wholeSecondsDown(d);
  return down == d ? down : down + _oneSecond;
}
