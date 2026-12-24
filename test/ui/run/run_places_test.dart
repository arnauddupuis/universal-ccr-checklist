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

// Where a run was left, kept in the settings of the phone (task G of the
// trip build, second part; decision D65 (k)), and never applied to another
// run that takes the identifier of a cancelled one (decision D65 (d);
// docs/step-7/reviews/m5/wave-2-review-r-data.md). On the fake runs
// repository with the INVENTED view of run_fixtures.dart, and on the whole
// application, whose route gives the run screen the places of the settings.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_places.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import 'run_fixtures.dart';

/// Test fixture: a store whose writes of strings never end, until
/// [release] is completed.
class _HeldWritesStore extends InMemorySettingsStore {
  _HeldWritesStore([super.initial]);

  final Completer<void> release = Completer<void>();
  int writes = 0;

  @override
  Future<void> writeString(SettingKey key, String value) async {
    writes++;
    await release.future;
    await super.writeString(key, value);
  }
}

Finder _box(String key) => find.byKey(ValueKey('runBox.$key'));

BuildContext _home(WidgetTester tester) =>
    tester.element(find.byType(HomeScreen, skipOffstage: false));

Future<void> _start(
  WidgetTester tester,
  FakeRunsRepository runs,
  SettingsStore store,
) => startApp(
  tester,
  store,
  data: FixedApplicationData(runs: runs),
  clock: () => DateTime(2026, 12, 7, 10),
);

Future<void> _openRun(WidgetTester tester) async {
  unawaited(RunRoutes.openRun(_home(tester), fixtureRunId));
  await tester.pumpAndSettle();
}

/// Whether the row [key] is in the view of the list.
bool _inView(WidgetTester tester, String key) {
  final list = tester.getRect(find.byKey(const Key('runList')));
  return list.contains(tester.getCenter(_box(key)));
}

/// Whether the list is at its very top: where a run in which nothing was
/// answered or typed opens (decision D73 (c)); the INVENTED view answers no
/// step.
bool _atTop(WidgetTester tester) {
  expect(
    sidewinderShapedView().rows.every(
      (row) => row.step == null || row.step!.state == AnswerState.notAnswered,
    ),
    isTrue,
  );
  return tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const Key('runList')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels ==
      0;
}

/// The first step not answered of the INVENTED view: where a run with a
/// step answered and no place opens.
String _firstNotAnswered() => sidewinderShapedView().rows
    .firstWhere((row) => row.step?.state == AnswerState.notAnswered)
    .key;

/// The row changed last in the test, far from the top of the list.
const String _changedRow = 'fixture.R42';

/// The place kept for [_changedRow] of the run [fixtureRunId].
String get _keptPlace => '$fixtureRunId:$_changedRow';

/// Touches the box of [_changedRow], after bringing it into view.
Future<void> _change(WidgetTester tester) async {
  await tester.ensureVisible(_box(_changedRow));
  await tester.pumpAndSettle();
  await tester.tap(_box(_changedRow));
  await tester.pumpAndSettle();
}

void main() {
  late RecordingLog log;
  setUp(() => log = RecordingLog());

  SettingsRepository over(SettingsStore store) =>
      SettingsRepository(store: store, log: log);

  group('the places in the settings of the phone', () {
    test('a place is kept under the key of the settings as "<run>:<row>", '
        'read back by another object over the same store, and given only '
        'for its own run', () async {
      final store = InMemorySettingsStore();
      await SettingsRunPlaces(over(store)).keep(fixtureRunId, _changedRow);
      expect(store.values, {SettingKey.runLastChangedRow: _keptPlace});
      final again = SettingsRunPlaces(over(store));
      expect(await again.lastChanged(fixtureRunId), _changedRow);
      // INVENTED: another run.
      expect(await again.lastChanged(fixtureRunId + 1), isNull);
      expect(await again.lastChanged(fixtureRunId * 10 + 1), isNull);
    });

    test('forget removes the place of its run, and never the place of '
        'another run', () async {
      final store = InMemorySettingsStore();
      final places = SettingsRunPlaces(over(store));
      await places.keep(fixtureRunId, _changedRow);
      await places.forget(fixtureRunId + 1);
      expect(store.values, {SettingKey.runLastChangedRow: _keptPlace});
      await places.forget(fixtureRunId);
      expect(store.values, isEmpty);
      expect(await places.lastChanged(fixtureRunId), isNull);
      // Kept again after a forget, by the same object.
      await places.keep(fixtureRunId, _changedRow);
      expect(store.values, {SettingKey.runLastChangedRow: _keptPlace});
    });

    test('the writes end in the order they were asked, and a place equal to '
        'the last one kept is not written again', () async {
      final store = _HeldWritesStore();
      final places = SettingsRunPlaces(over(store));
      final first = places.keep(fixtureRunId, 'fixture.R8');
      final second = places.keep(fixtureRunId, _changedRow);
      final third = places.keep(fixtureRunId, _changedRow);
      store.release.complete();
      await Future.wait([first, second, third]);
      expect(store.values, {SettingKey.runLastChangedRow: _keptPlace});
      expect(store.writes, 2);
    });

    test('a store that fails never throws: the place reads as none, and a '
        'place that could not be kept is written again next time', () async {
      final store = InMemorySettingsStore()..failing = true;
      final places = SettingsRunPlaces(over(store));
      await places.keep(fixtureRunId, _changedRow);
      expect(await places.lastChanged(fixtureRunId), isNull);
      await places.forget(fixtureRunId);
      store.failing = false;
      await places.keep(fixtureRunId, _changedRow);
      expect(store.values, {SettingKey.runLastChangedRow: _keptPlace});
    });
  });

  group('the run screen and its places', () {
    testWidgets('CHK-27, "When a checklist is reopened after a long pause, '
        '[...] it reopens where it was left", across a stop of the '
        'application: a new State of the screen and a new object of the '
        'places over the same settings store open at the row changed last', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped();
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs, store);
      await _openRun(tester);
      final first = tester.state(find.byType(RunScreen));
      await _change(tester);
      expect(store.values[SettingKey.runLastChangedRow], _keptPlace);
      // The application is stopped, and started again on the same store:
      // nothing of the first start is kept but the store and the data.
      await tester.pumpWidget(const SizedBox.shrink());
      await _start(tester, runs, store);
      await _openRun(tester);
      expect(tester.state(find.byType(RunScreen)), isNot(same(first)));
      expect(_inView(tester, _changedRow), isTrue);
      expect(_inView(tester, _firstNotAnswered()), isFalse);
    });

    testWidgets('cancelled, then a new run takes its identifier: the new run '
        'opens at its top (nothing answered in it: decision D73 (c)), never '
        'where the cancelled one was left (decision D65 (d))', (tester) async {
      final store = storeWithDisclaimerSkipped();
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs, store);
      await _openRun(tester);
      await _change(tester);
      expect(store.values[SettingKey.runLastChangedRow], _keptPlace);
      // The cancel, as the closing does it, announced by the data; then the
      // screen is left.
      expect(await runs.cancel(fixtureRunId), const RunCancelled());
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(store.values.containsKey(SettingKey.runLastChangedRow), isFalse);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      // INVENTED: a new run started with the identifier of the cancelled
      // one, after a stop of the application.
      runs.runs[fixtureRunId] = RunOpened(sidewinderShapedView());
      await tester.pumpWidget(const SizedBox.shrink());
      await _start(tester, runs, store);
      await _openRun(tester);
      expect(_atTop(tester), isTrue);
      expect(_inView(tester, _changedRow), isFalse);
    });

    testWidgets('cancelled and left before any read of the screen saw the '
        'cancel: the screen reads the run once more when it is left, and '
        'the place is forgotten; the new run opens at its top (nothing '
        'answered in it: decision D73 (c))', (tester) async {
      final store = storeWithDisclaimerSkipped();
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs, store);
      await _openRun(tester);
      await _change(tester);
      // No change announced: the screen has not read the cancel.
      await runs.cancel(fixtureRunId);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(store.values[SettingKey.runLastChangedRow], _keptPlace);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(store.values.containsKey(SettingKey.runLastChangedRow), isFalse);
      runs.runs[fixtureRunId] = RunOpened(sidewinderShapedView());
      await _openRun(tester);
      expect(_atTop(tester), isTrue);
      expect(_inView(tester, _changedRow), isFalse);
    });

    testWidgets('a run closed (completed or aborted) forgets its place; a '
        'run in progress left keeps it', (tester) async {
      final store = storeWithDisclaimerSkipped();
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs, store);
      await _openRun(tester);
      await _change(tester);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(store.values[SettingKey.runLastChangedRow], _keptPlace);
      await _openRun(tester);
      await runs.abort(fixtureRunId);
      runs.emit(DataChange(const {DataArea.runs}));
      await tester.pumpAndSettle();
      expect(store.values.containsKey(SettingKey.runLastChangedRow), isFalse);
    });

    testWidgets('a write of the place never delays a save of the diver: with '
        'the write of the settings held, the save is asked and ends', (
      tester,
    ) async {
      final store = _HeldWritesStore({
        SettingKey.disclaimerDoNotShowForVersion: storeWithDisclaimerSkipped()
            .values[SettingKey.disclaimerDoNotShowForVersion]!,
      });
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs, store);
      await _openRun(tester);
      await _change(tester);
      expect(store.writes, 1, reason: 'the place is being written');
      expect(runs.calls, ['saveStepState(41, $_changedRow, passed)']);
      store.release.complete();
      await tester.pumpAndSettle();
      expect(store.values[SettingKey.runLastChangedRow], _keptPlace);
    });

    testWidgets('a store that fails never fails a save, and the screen opens '
        'at its top (nothing answered in it: decision D73 (c))', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped();
      final runs = fakeRunsWith(sidewinderShapedView());
      await _start(tester, runs, store);
      store.failing = true;
      await _openRun(tester);
      expect(_atTop(tester), isTrue);
      await _change(tester);
      expect(runs.calls, ['saveStepState(41, $_changedRow, passed)']);
      store.failing = false;
    });
  });
}
