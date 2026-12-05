import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/core/log/deferred_log.dart';

/// Test fixture: one entry received by [_RecordingLog].
class _Entry {
  _Entry(this.level, this.message, this.fields, this.error, this.time);
  final LogLevel level;
  final String message;
  final List<LogField> fields;
  final Object? error;
  final DateTime? time;
}

/// Test fixture: a log that keeps its entries in memory.
class _RecordingLog implements AppLog {
  final List<_Entry> entries = [];
  bool fails = false;
  bool throws = false;

  @override
  bool log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
    DateTime? time,
  }) {
    if (throws) {
      throw StateError('fixture: the log broke');
    }
    entries.add(_Entry(level, message, fields, error, time));
    return !fails;
  }
}

void main() {
  // Test fixture: a clock advanced by hand.
  late DateTime now;
  DateTime clock() => now;

  setUp(() => now = DateTime.utc(2026, 12, 5, 10));

  test('keeps entries, then hands them over in order with their time', () {
    final deferred = DeferredLog(clock: clock);
    final error = StateError('fixture');
    expect(deferred.log(LogLevel.info, 'first'), isFalse);
    now = now.add(const Duration(seconds: 1));
    expect(deferred.log(LogLevel.error, 'second', error: error), isFalse);
    expect(deferred.pendingEntries, 2);

    final target = _RecordingLog();
    expect(deferred.attach(target), 2);

    expect(deferred.pendingEntries, 0);
    expect(deferred.target, same(target));
    expect(target.entries.map((e) => e.message), ['first', 'second']);
    expect(target.entries.first.time, DateTime.utc(2026, 12, 5, 10));
    expect(target.entries.last.time, DateTime.utc(2026, 12, 5, 10, 0, 1));
    expect(target.entries.last.error, same(error));
  });

  test('after attach, forwards entries and their result', () {
    final deferred = DeferredLog(clock: clock);
    final target = _RecordingLog();
    deferred.attach(target);

    expect(deferred.log(LogLevel.info, 'now'), isTrue);
    expect(target.entries.single.time, isNull);
    target.fails = true;
    expect(deferred.log(LogLevel.info, 'lost'), isFalse);
    target.throws = true;
    expect(deferred.log(LogLevel.info, 'broke'), isFalse);
  });

  test('keeps at most maxPending entries and says how many it dropped', () {
    final deferred = DeferredLog(clock: clock, maxPending: 2);
    for (final message in ['a', 'b', 'c', 'd']) {
      deferred.log(LogLevel.info, message);
    }
    expect(deferred.pendingEntries, 2);
    expect(deferred.droppedEntries, 2);

    final target = _RecordingLog();
    // Test fixture: the developer message is a parameter.
    deferred.attach(target, droppedMessage: 'fixture dropped');
    expect(target.entries.map((e) => e.message), ['fixture dropped', 'c', 'd']);
    expect(target.entries.first.level, LogLevel.warning);
    expect(target.entries.first.fields.single.toString(), 'dropped=2');
  });

  test('counts the entries the target did not write when handed over', () {
    final deferred = DeferredLog(clock: clock)
      ..log(LogLevel.info, 'a')
      ..log(LogLevel.info, 'b');
    final target = _RecordingLog()..fails = true;
    expect(deferred.attach(target), 0);
    expect(deferred.failedHandOvers, 2);
  });

  test('a target that throws while entries are handed over', () {
    final deferred = DeferredLog(clock: clock)..log(LogLevel.info, 'a');
    final target = _RecordingLog()..throws = true;
    expect(deferred.attach(target), 0);
    expect(deferred.failedHandOvers, 1);
  });

  test('a second attach is refused', () {
    final deferred = DeferredLog(clock: clock)..attach(_RecordingLog());
    expect(() => deferred.attach(_RecordingLog()), throwsStateError);
  });

  test('a clock that throws loses the entry but never throws', () {
    final deferred = DeferredLog(clock: () => throw StateError('fixture'));
    expect(deferred.log(LogLevel.info, 'a'), isFalse);
    expect(deferred.pendingEntries, 0);
  });

  test('a bound below one is refused, also in release', () {
    expect(() => DeferredLog(clock: clock, maxPending: 0), throwsArgumentError);
  });
}
