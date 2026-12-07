// The base of the view models of the screens that read the diver's data
// (lib/ui/common/reading_view_model.dart): it subscribes before its first
// read, reads again on a change that concerns it and on a new day, drops an
// old result, tells a failure to open from a failure to read, and stops
// everything once disposed. Engineering of the frame (decisions D43 (k),
// D44 (e), D45 (l), D48 (d)); no requirement of REQUIREMENTS.md is proven
// here. Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate, DataArea, DataChange;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';

import '../../support/app_fixtures.dart';

/// TEST FIXTURE: where the probe reads; each read waits until the test
/// answers it.
class _Source {
  final StreamController<DataChange> controller =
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
      'subscribed before it read', (tester) async {
    await begin(tester);
    expect(source.controller.hasListener, isTrue);
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    expect(source.pending, hasLength(2));
    // The first read ends last but is older: it is dropped.
    source.pending.last.$2.complete('after the change');
    await settle(tester);
    source.pending.first.$2.complete('before the change');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'after the change');
    end();
  });

  testWidgets('two reads that end out of order: the older result never '
      'replaces the newer one', (tester) async {
    await begin(tester);
    source.pending.single.$2.complete('first');
    await settle(tester);
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    source.controller.add(DataChange({DataArea.units}));
    await settle(tester);
    expect(source.pending, hasLength(3));
    source.pending[2].$2.complete('newest');
    await settle(tester);
    source.pending[1].$2.complete('older');
    await settle(tester);
    expect((probe.state as ScreenReady<String>).data, 'newest');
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
    await begin(tester);
    var told = 0;
    probe.addListener(() => told++);
    probe.dispose();
    probe.disposedForTest = true;
    expect(source.controller.hasListener, isFalse);
    source.pending.single.$2.complete('late');
    await settle(tester);
    expect(told, 0);
    _now = DateTime(2026, 12, 7, 0, 0, 2);
    await tester.pump(const Duration(days: 1));
    expect(source.pending, hasLength(1));
    end();
  });
}

extension on _Probe {
  static final Expando<bool> _disposed = Expando();
  bool get disposedForTest => _disposed[this] ?? false;
  set disposedForTest(bool value) => _disposed[this] = value;
}
