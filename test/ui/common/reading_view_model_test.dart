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

// The base of the view models of the screens that read the diver's data
// (lib/ui/common/reading_view_model.dart): it subscribes before its first
// read, reads again on a change that concerns it and on a new day, drops an
// old result, tells a failure to open from a failure to read, and stops
// everything once disposed. Engineering of the frame (decisions D43 (k),
// D44 (e), D45 (l), D48 (d), D51 (h), D53 (f) and (h)); no requirement of
// REQUIREMENTS.md is proven here. Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate, DataArea, DataChange;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';

import '../../support/app_fixtures.dart';

/// TEST FIXTURE: where the probe reads; each read waits until the test
/// answers it.
class _Source {
  StreamController<DataChange> controller =
      StreamController<DataChange>.broadcast();
  Object? changesFailure;
  final List<(CalendarDate, Completer<String>)> pending = [];

  Future<Stream<DataChange>> changes() async {
    final failure = changesFailure;
    if (failure != null) throw failure;
    return controller.stream;
  }

  Future<String> read(CalendarDate today) {
    final answer = Completer<String>();
    pending.add((today, answer));
    return answer.future;
  }
}

/// TEST FIXTURE: a view model that reads [_Source] and shows the units area.
class _Probe extends ReadingViewModel<String> {
  _Probe({required super.day, required super.log, required this.source});

  final _Source source;

  @override
  String get readFailure => 'fixture: the probe could not be read';

  @override
  Future<Stream<DataChange>> changes() => source.changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.units);

  @override
  Future<String> read(CalendarDate today) => source.read(today);
}

/// TEST FIXTURE: an invented day and its clock.
DateTime _now = DateTime(2026, 12, 6, 10);

void main() {
  late _Source source;
  late RecordingLog log;
  late AppDay day;
  late _Probe probe;

  Future<void> settle(WidgetTester tester) => tester.pump();

  setUp(() {
    _now = DateTime(2026, 12, 6, 10);
    source = _Source();
    log = RecordingLog();
  });

  Future<void> begin(WidgetTester tester) async {
    day = AppDay(now: () => _now)..start();
    probe = _Probe(day: day, log: log, source: source);
    unawaited(probe.start());
    await settle(tester);
  }

  void end() {
    if (!probe.disposedForTest) probe.dispose();
    day.dispose();
  }

  testWidgets('loading, then the data of the read on today', (tester) async {
    await begin(tester);
    expect(probe.state, isA<ScreenLoading<String>>());
    expect(source.pending.single.$1, CalendarDate(2026, 12, 6));
    source.pending.single.$2.complete('first');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'first');
    end();
  });

  testWidgets('a change of an area it shows reads again; a change of '
      'another area does not', (tester) async {
    await begin(tester);
    source.pending.single.$2.complete('first');
    await settle(tester);
    source.controller.add(DataChange({DataArea.runs}));
    source.controller.add(DataChange({DataArea.cellNotifications}));
    await settle(tester);
    expect(source.pending, hasLength(1));
    source.controller.add(DataChange({DataArea.units, DataArea.runs}));
    await settle(tester);
    expect(source.pending, hasLength(2));
    source.pending.last.$2.complete('second');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'second');
    end();
  });

  testWidgets('a change during the first read is not lost: the view model '
      'subscribed before it read, and reads once more when the first read '
      'ends', (tester) async {
    await begin(tester);
    expect(source.controller.hasListener, isTrue);
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    // The change waits for the running read.
    expect(source.pending, hasLength(1));
    source.pending.first.$2.complete('before the change');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'before the change');
    expect(source.pending, hasLength(2));
    source.pending.last.$2.complete('after the change');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'after the change');
    expect(source.pending, hasLength(2));
    end();
  });

  testWidgets('ten changes while a read runs give ONE more read, when it '
      'ends (decision D51 (h); probe P1 of the review of the frame)', (
    tester,
  ) async {
    await begin(tester);
    for (var i = 0; i < 10; i++) {
      source.controller.add(DataChange({DataArea.units}));
    }
    await settle(tester);
    expect(source.pending, hasLength(1));
    source.pending.first.$2.complete('first');
    await settle(tester);
    expect(source.pending, hasLength(2));
    source.pending.last.$2.complete('second');
    await settle(tester);
    expect(source.pending, hasLength(2));
    expect((probe.state as ScreenReady<String>).data, 'second');
    end();
  });

  testWidgets('changes that keep coming while each read runs never keep the '
      'screen on loading: each read that ends is shown (probe P1b of the '
      'review of the frame)', (tester) async {
    await begin(tester);
    for (var i = 0; i < 5; i++) {
      source.controller.add(DataChange({DataArea.units}));
      await settle(tester);
      source.pending.last.$2.complete('read $i');
      await settle(tester);
      expect((probe.state as ScreenReady<String>).data, 'read $i');
    }
    expect(source.pending, hasLength(6));
    end();
  });

  testWidgets('two reads that end out of order: the older result never '
      'replaces the newer one; a read of the day before never shows after '
      'the read of the new day', (tester) async {
    await begin(tester);
    _now = DateTime(2026, 12, 7, 0, 0, 2);
    await tester.pump(const Duration(days: 1));
    expect(source.pending, hasLength(2));
    expect(source.pending.last.$1, CalendarDate(2026, 12, 7));
    source.pending.last.$2.complete('the new day');
    await settle(tester);
    source.pending.first.$2.complete('the day before');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'the new day');
    end();
  });

  testWidgets('a read of the day before that FAILS after the read of the new '
      'day succeeded changes nothing, and is not logged (fault O1 of the '
      'review of the frame)', (tester) async {
    await begin(tester);
    _now = DateTime(2026, 12, 7, 0, 0, 2);
    await tester.pump(const Duration(days: 1));
    expect(source.pending, hasLength(2));
    source.pending.last.$2.complete('the new day');
    await settle(tester);
    source.pending.first.$2.completeError(StateError('fixture'));
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'the new day');
    expect(log.entries, isEmpty);
    end();
  });

  testWidgets('an error on the change signal is a failed read, never an '
      'uncaught error; the running read is dropped, and try again subscribes '
      'again (probe P2 of the review of the frame)', (tester) async {
    await begin(tester);
    source.controller.addError(StateError('fixture'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(probe.state, isA<ScreenReadFailed<String>>());
    expect(log.errors.single.message, 'fixture: the probe could not be read');
    expect(log.errors.single.error, isA<StateError>());
    expect(source.controller.hasListener, isFalse);
    source.pending.single.$2.complete('dropped');
    await settle(tester);
    expect(probe.state, isA<ScreenReadFailed<String>>());

    unawaited(probe.retry());
    await settle(tester);
    expect(source.controller.hasListener, isTrue);
    source.pending.last.$2.complete('again');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'again');
    end();
  });

  testWidgets('after an error on the change signal, a new day subscribes '
      'again before it reads: a change after it gives a read (decision D53 '
      '(f); probe P9 of the review of the corrections of the frame)', (
    tester,
  ) async {
    await begin(tester);
    source.pending.single.$2.complete('first');
    await settle(tester);
    source.controller.addError(StateError('fixture'));
    await settle(tester);
    expect(probe.state, isA<ScreenReadFailed<String>>());
    expect(source.controller.hasListener, isFalse);

    _now = DateTime(2026, 12, 7, 0, 0, 2);
    await tester.pump(const Duration(days: 1));
    expect(source.controller.hasListener, isTrue);
    expect(source.pending, hasLength(2));
    source.pending.last.$2.complete('the new day');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'the new day');

    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    expect(source.pending, hasLength(3));
    source.pending.last.$2.complete('after the change');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'after the change');
    end();
  });

  testWidgets('a change signal that closes is treated like one that fails: '
      'a failed read, logged once as a warning, and try again subscribes '
      'again (decision D53 (f); probe P12 of the review of the corrections of '
      'the frame)', (tester) async {
    final closing = _ClosingSource();
    source = closing;
    await begin(tester);
    source.pending.single.$2.complete('first');
    await settle(tester);
    await closing.close();
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(probe.state, isA<ScreenReadFailed<String>>());
    // A warning, not an error: the data closes the signal when it closes
    // the database (the end of a run of the application).
    expect(log.errors, isEmpty);
    expect(log.entries.single.level, LogLevel.warning);
    expect(log.entries.single.message, 'fixture: the probe could not be read');
    expect(log.entries.single.error, isA<ChangeSignalClosed>());

    unawaited(probe.retry());
    await settle(tester);
    expect(closing.listened, 2);
    source.pending.last.$2.complete('again');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'again');
    closing.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    expect(source.pending, hasLength(3));
    end();
  });

  testWidgets('a new day reads again on the new day', (tester) async {
    await begin(tester);
    source.pending.single.$2.complete('first');
    await settle(tester);
    _now = DateTime(2026, 12, 7, 0, 0, 2);
    await tester.pump(const Duration(days: 1));
    expect(source.pending.last.$1, CalendarDate(2026, 12, 7));
    source.pending.last.$2.complete('the next day');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'the next day');
    end();
  });

  testWidgets('data that cannot be opened: the failure to open, logged '
      'where it happened and not again; try again reads', (tester) async {
    source.changesFailure = const ApplicationDataException(
      DataStage.database,
      'fixture',
    );
    await begin(tester);
    expect(probe.state, isA<ScreenOpenFailed<String>>());
    expect(log.entries, isEmpty);
    expect(source.pending, isEmpty);

    source.changesFailure = null;
    unawaited(probe.retry());
    await settle(tester);
    expect(source.controller.hasListener, isTrue);
    source.pending.single.$2.complete('opened');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'opened');
    end();
  });

  testWidgets('a read that fails: the failure to read, logged once with its '
      'sentence and its type; try again brings the data back', (tester) async {
    await begin(tester);
    source.pending.single.$2.completeError(StateError('fixture'));
    await settle(tester);
    expect(probe.state, isA<ScreenReadFailed<String>>());
    expect(log.errors.single.message, 'fixture: the probe could not be read');
    expect(log.errors.single.error, isA<StateError>());

    unawaited(probe.retry());
    await settle(tester);
    expect(probe.state, isA<ScreenLoading<String>>());
    source.pending.last.$2.complete('again');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'again');
    // The subscription was kept: one listener, no second one.
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    expect(source.pending, hasLength(3));
    end();
  });

  testWidgets('a read that fails after data was shown replaces it: old data '
      'is never kept on the screen (decision D44 (e))', (tester) async {
    await begin(tester);
    source.pending.single.$2.complete('shown');
    await settle(tester);
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    source.pending.last.$2.completeError(StateError('fixture'));
    await settle(tester);
    expect(probe.state, isA<ScreenReadFailed<String>>());
    const opening = ApplicationDataException(DataStage.database, 'fixture');
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    source.pending.last.$2.completeError(opening);
    await settle(tester);
    expect(probe.state, isA<ScreenOpenFailed<String>>());
    end();
  });

  testWidgets('once disposed: the subscription is cancelled, the day is no '
      'longer listened to, and a read that ends tells nobody', (tester) async {
    day = _CountingDay(now: () => _now)..start();
    final counted = day as _CountingDay;
    probe = _Probe(day: day, log: log, source: source);
    unawaited(probe.start());
    await settle(tester);
    expect(counted.listeners, 1);
    var told = 0;
    probe.addListener(() => told++);
    probe.dispose();
    probe.disposedForTest = true;
    expect(source.controller.hasListener, isFalse);
    expect(counted.listeners, 0, reason: 'the day is no longer listened to');
    source.pending.single.$2.complete('late');
    await settle(tester);
    expect(told, 0);
    _now = DateTime(2026, 12, 7, 0, 0, 2);
    await tester.pump(const Duration(days: 1));
    expect(source.pending, hasLength(1));
    end();
  });

  group('a view model of ONE row (decisions D48 (d), D51 (h))', () {
    late _RowProbe row;

    Future<void> beginRow(WidgetTester tester) async {
      day = _CountingDay(now: () => _now)..start();
      row = _RowProbe(day: day, log: log, source: source);
      unawaited(row.start());
      await settle(tester);
    }

    void endRow() {
      row.dispose();
      day.dispose();
    }

    testWidgets('once a read says the row is gone: "gone", for good; a '
        'change, a new day and try again read nothing, also when a new row '
        'takes the same number', (tester) async {
      await beginRow(tester);
      source.pending.single.$2.complete('the row');
      await settle(tester);
      expect((row.state as ScreenReady<String>).data, 'the row');
      source.controller.add(DataChange({DataArea.units}));
      await settle(tester);
      source.pending.last.$2.complete(_RowProbe.gone);
      await settle(tester);
      expect(row.state, isA<ScreenGone<String>>());
      expect(source.controller.hasListener, isFalse);
      expect((day as _CountingDay).listeners, 0);

      // A new row takes the same number, and the database says so: the
      // signal reaches nobody, and nothing else reads.
      final asked = source.pending.length;
      source.controller.add(DataChange({DataArea.units}));
      await settle(tester);
      _now = DateTime(2026, 12, 7, 0, 0, 2);
      await tester.pump(const Duration(days: 1));
      unawaited(row.retry());
      await settle(tester);
      unawaited(row.reload());
      await settle(tester);
      unawaited(row.start());
      await settle(tester);
      expect(source.pending, hasLength(asked));
      expect(row.state, isA<ScreenGone<String>>());
      endRow();
    });

    testWidgets('a read that ends after the row was found gone changes '
        'nothing', (tester) async {
      await beginRow(tester);
      _now = DateTime(2026, 12, 7, 0, 0, 2);
      await tester.pump(const Duration(days: 1));
      expect(source.pending, hasLength(2));
      source.pending.last.$2.complete(_RowProbe.gone);
      await settle(tester);
      source.pending.first.$2.complete('the day before');
      await settle(tester);
      expect(row.state, isA<ScreenGone<String>>());
      endRow();
    });

    testWidgets('a signal that arrives while the read that finds the row gone '
        'runs reads nothing more', (tester) async {
      await beginRow(tester);
      source.controller.add(DataChange({DataArea.units}));
      await settle(tester);
      source.pending.single.$2.complete(_RowProbe.gone);
      await settle(tester);
      expect(source.pending, hasLength(1));
      expect(row.state, isA<ScreenGone<String>>());
      endRow();
    });
  });
}

/// TEST FIXTURE: a day that counts its listeners.
class _CountingDay extends AppDay {
  _CountingDay({required super.now});

  int listeners = 0;

  @override
  void addListener(VoidCallback listener) {
    listeners++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    listeners--;
    super.removeListener(listener);
  }
}

/// TEST FIXTURE: a view model of one row, gone when a read gives [gone].
class _RowProbe extends RowReadingViewModel<String> {
  _RowProbe({required super.day, required super.log, required this.source});

  final _Source source;

  static const String gone = 'fixture: gone';

  @override
  String get readFailure => 'fixture: the row could not be read';

  @override
  Future<Stream<DataChange>> changes() => source.changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.units);

  @override
  Future<String> read(CalendarDate today) => source.read(today);

  @override
  bool isGone(String data) => data == gone;
}

/// TEST FIXTURE: a source whose change signal is a single-subscription
/// stream that the test closes; each subscription is a new stream.
class _ClosingSource extends _Source {
  int listened = 0;

  @override
  Future<Stream<DataChange>> changes() async {
    listened++;
    controller = StreamController<DataChange>();
    return controller.stream;
  }

  Future<void> close() => controller.close();
}

extension on _Probe {
  static final Expando<bool> _disposed = Expando();
  bool get disposedForTest => _disposed[this] ?? false;
  set disposedForTest(bool value) => _disposed[this] = value;
}
