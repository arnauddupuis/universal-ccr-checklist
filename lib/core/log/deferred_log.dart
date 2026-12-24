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

import 'dart:collection';

import 'app_log.dart';
import 'file_log.dart' show LogClock;

/// An [AppLog] that keeps its entries in memory until the log that writes
/// them is known, then hands them over and forwards every later entry.
///
/// It lets the error handlers be installed before the directory of the log
/// is known: that directory comes from an asynchronous call that needs the
/// Flutter binding, which is initialised inside the guarded zone. The caller
/// creates a [DeferredLog], gives it to `runWithErrorHandlers`, and calls
/// [attach] once it has built the log that writes (for example a `FileLog`).
///
/// While no log is attached, [log] keeps the entry and returns false: the
/// entry is not yet written anywhere, so an error handler also prints the
/// error to the console, and the error is not lost if the application dies
/// before [attach]. At most [maxPending] entries are kept; when one more
/// arrives, the oldest is dropped and counted in [droppedEntries].
class DeferredLog implements AppLog {
  /// Creates a log with no target yet. [clock] gives the time kept with each
  /// entry, so that an entry handed over later carries the time it happened.
  ///
  /// [maxPending] is an engineering bound on the memory used before [attach],
  /// not a value of the checklist. It must be at least 1.
  DeferredLog({required this.clock, this.maxPending = 200}) {
    if (maxPending < 1) {
      throw ArgumentError.value(maxPending, 'maxPending', 'must be >= 1');
    }
  }

  /// Gives the time of each entry kept before [attach].
  final LogClock clock;

  /// The largest number of entries kept before [attach].
  final int maxPending;

  final Queue<_PendingEntry> _pending = Queue<_PendingEntry>();
  AppLog? _target;
  int _droppedEntries = 0;
  int _failedHandOvers = 0;

  /// The log every entry goes to, or null before [attach].
  AppLog? get target => _target;

  /// How many entries are kept, waiting for [attach].
  int get pendingEntries => _pending.length;

  /// How many entries were dropped because more than [maxPending] arrived
  /// before [attach].
  int get droppedEntries => _droppedEntries;

  /// How many of the kept entries the target did not write when they were
  /// handed over by [attach].
  int get failedHandOvers => _failedHandOvers;

  /// Sets the log that writes the entries, hands it the entries kept so far,
  /// oldest first and with the time each happened, and returns how many of
  /// them it wrote.
  ///
  /// If entries were dropped, one more entry, at [LogLevel.warning] with
  /// [droppedMessage] and the count of dropped entries, is written before
  /// the others, with the time of [clock]; if [clock] throws, that entry
  /// carries no time, so the target takes it from its own clock, and the
  /// kept entries are still handed over. The target can be set only once: a
  /// second call throws a [StateError], since entries already forwarded
  /// cannot be taken back.
  int attach(
    AppLog target, {
    String droppedMessage = 'Log entries dropped before the log was ready',
  }) {
    if (_target != null) {
      throw StateError('DeferredLog: a target is already attached');
    }
    _target = target;
    var written = 0;
    if (_droppedEntries > 0) {
      DateTime? now;
      try {
        now = clock();
      } catch (_) {
        // A clock that throws must not lose the kept entries: the target
        // dates this entry itself.
        now = null;
      }
      _forward(
        target,
        _PendingEntry(
          LogLevel.warning,
          droppedMessage,
          [LogField.count('dropped', _droppedEntries)],
          null,
          null,
          now,
        ),
      );
    }
    while (_pending.isNotEmpty) {
      if (_forward(target, _pending.removeFirst())) {
        written++;
      } else {
        _failedHandOvers++;
      }
    }
    return written;
  }

  bool _forward(AppLog target, _PendingEntry entry) {
    try {
      return target.log(
        entry.level,
        entry.message,
        fields: entry.fields,
        error: entry.error,
        stackTrace: entry.stackTrace,
        time: entry.time,
      );
    } catch (_) {
      return false;
    }
  }

  @override
  bool log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
    DateTime? time,
  }) {
    final target = _target;
    if (target != null) {
      return _forward(
        target,
        _PendingEntry(level, message, fields, error, stackTrace, time),
      );
    }
    try {
      if (_pending.length >= maxPending) {
        _pending.removeFirst();
        _droppedEntries++;
      }
      _pending.add(
        _PendingEntry(
          level,
          message,
          fields,
          error,
          stackTrace,
          time ?? clock(),
        ),
      );
    } catch (_) {
      // A clock that throws: the entry cannot be kept. The result below
      // already tells the caller that it is not written.
    }
    return false;
  }
}

class _PendingEntry {
  _PendingEntry(
    this.level,
    this.message,
    this.fields,
    this.error,
    this.stackTrace,
    this.time,
  );

  final LogLevel level;
  final String message;
  final List<LogField> fields;
  final Object? error;
  final StackTrace? stackTrace;
  final DateTime? time;
}
