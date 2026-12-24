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

// The view models of the units, without a screen: the view models of ONE
// unit stop for good once their unit is gone, also when a new unit takes
// its number (decisions D48 (d), D53 (h)); a unit is deleted only through
// the seam of the deletions (decision D45 (o)); a second touch writes
// nothing; the correction sends only what changed. INVENTED data
// (test/support/units_fixtures.dart). Engineering of the screens; the
// requirements are named in the tests of the screens.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/ui/common/diver_deletions.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/units/archived_units_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_view_model.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_view_model.dart';
import 'package:universal_ccr_checklist/ui/units/unit_view_model.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

/// TEST FIXTURE: the deletions, recorded; [failure] thrown when set.
class _Deletions implements DiverDeletions {
  final List<String> calls = [];
  Object? failure;

  @override
  Future<void> deleteUnit(int unitId) async {
    calls.add('deleteUnit($unitId)');
    final f = failure;
    if (f != null) throw f;
  }

  @override
  Future<void> deleteCell(int cellId) async => calls.add('deleteCell($cellId)');
}

/// TEST FIXTURE: an invented day.
AppDay _day() => AppDay(now: () => DateTime(2026, 12, 7, 10));

/// Lets the reads that a signal started end.
Future<void> _settle() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late RecordingUnits units;
  late FixedApplicationData data;
  late AppDay day;
  late RecordingLog log;

  setUp(() {
    units = RecordingUnits();
    data = fixtureUnitsData(units: units);
    day = _day();
    log = RecordingLog();
  });

  tearDown(() => day.dispose());

  group('a view model of ONE unit, once its unit is gone, a signal and a '
      'new unit with the same number show nothing new (D48 (d), D53 (h))', () {
    final builders = <String, RowReadingViewModel<UnitDetail?> Function()>{
      'the screen of a unit': () => UnitViewModel(
        diver: data,
        deletions: _Deletions(),
        unitId: 5,
        day: day,
        log: log,
      ),
      'the correction of a unit': () =>
          UnitEditViewModel(diver: data, unitId: 5, day: day, log: log),
    };
    for (final MapEntry(key: name, value: build) in builders.entries) {
      test(name, () async {
        units.units = {5: fixtureUnitDetail(fixtureUnitWith(id: 5))};
        final model = build();
        addTearDown(model.dispose);
        await model.start();
        expect(model.state, isA<ScreenReady<UnitDetail?>>());

        units.units = {};
        units.emit(DataChange({DataArea.units}, unitId: 5));
        await _settle();
        expect(model.state, isA<ScreenGone<UnitDetail?>>());
        final reads = units.unitReads;

        // A new unit takes the number 5 (the closed schema can give it
        // again).
        units.units = {
          5: fixtureUnitDetail(fixtureUnitWith(id: 5, name: 'Another unit')),
        };
        units.emit(DataChange({DataArea.units}, unitId: 5));
        await _settle();
        await model.retry();
        await model.reload();
        expect(model.state, isA<ScreenGone<UnitDetail?>>());
        expect(units.unitReads, reads);
        expect(units.hasListener, isFalse);
      });
    }
  });

  group('the screen of a unit', () {
    test('deletes ONLY through the seam of the deletions, never through the '
        'repository', () async {
      units.units = {5: fixtureUnitDetail(fixtureUnitWith(id: 5))};
      final deletions = _Deletions();
      final model = UnitViewModel(
        diver: data,
        deletions: deletions,
        unitId: 5,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(await model.delete(), isTrue);
      expect(deletions.calls, ['deleteUnit(5)']);
      expect(units.calls, isEmpty);
      expect(model.lastOutcome?.$1, UnitAction.delete);
      expect(model.lastOutcome?.$2, isA<WriteDone<void>>());
    });

    test('a refusal of the seam is said, nothing logged; a failure is '
        'logged once with a fixed sentence', () async {
      units.units = {5: fixtureUnitDetail(fixtureUnitWith(id: 5))};
      final deletions = _Deletions()
        ..failure = const DiverRefusedException(DiverRefusal.recordedRuns);
      final model = UnitViewModel(
        diver: data,
        deletions: deletions,
        unitId: 5,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(await model.delete(), isFalse);
      final (_, refused) = model.lastOutcome!;
      expect(
        (refused as WriteRefused<void>).refusal,
        DiverRefusal.recordedRuns,
      );
      expect(log.entries, isEmpty);

      deletions.failure = StateError('fixture: the database failed');
      expect(await model.delete(), isFalse);
      expect(model.lastOutcome?.$2, isA<WriteFailed<void>>());
      expect(log.errors.single.message, 'A unit could not be deleted');
    });

    test('a second touch while a write runs writes nothing', () async {
      units.units = {5: fixtureUnitDetail(fixtureUnitWith(id: 5))};
      final model = UnitViewModel(
        diver: data,
        deletions: _Deletions(),
        unitId: 5,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      final first = model.archive();
      expect(model.running, UnitAction.archive);
      expect(await model.archive(), isFalse);
      expect(await model.unarchive(), isFalse);
      expect(await first, isTrue);
      expect(units.calls, ['archiveUnit(5, 2026-12-07)']);
      expect(model.running, isNull);
    });
  });

  group('the creation of a unit', () {
    test('nothing is chosen at the start when several models can be; the '
        'default of the sheet when the model allows it; nothing to choose '
        'when it allows one number', () async {
      final model = NewUnitViewModel(
        data: data,
        diver: data,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      expect(model.model, isNull);
      expect(model.dirty, isFalse);
      model.chooseModel('fixture-three-or-four');
      expect(model.count, 3);
      expect(model.answer('fixture.O1'), isNull);
      model.chooseCount(4);
      expect(model.count, 4);
      // A number the model does not allow is never taken.
      model.chooseCount(5);
      expect(model.count, 3);
      model.chooseModel('fixture-five');
      expect(model.count, 5);
      expect(model.dirty, isTrue);
      // A model that cannot be chosen is no choice.
      model.chooseModel(fixtureUndecidedModelKey);
      expect(model.model, isNull);
    });

    test('a second touch while the creation runs creates nothing', () async {
      final model = NewUnitViewModel(
        data: data,
        diver: data,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      model
        ..chooseModel('fixture-three')
        ..typeName('Fixture unit');
      final first = model.create();
      expect(model.busy, isTrue);
      expect(await model.create(), isNull);
      expect(await first, 1000);
      expect(units.added, hasLength(1));
    });
  });

  group('the correction of a unit', () {
    UnitDetail detail({CalendarDate? archivedOn}) => fixtureUnitDetail(
      fixtureUnitWith(
        id: 5,
        name: 'Fixture unit',
        archivedOn: archivedOn,
        options: const [NamedOption('fixture.O1', null)],
      ),
      cellCountsAllowed: const [3, 4],
      optionsAllowed: const [
        NamedOption('fixture.O1', null),
        NamedOption('fixture.O2', null),
      ],
    );

    Future<UnitEditViewModel> open() async {
      final model = UnitEditViewModel(
        diver: data,
        unitId: 5,
        day: day,
        log: log,
      );
      addTearDown(model.dispose);
      await model.start();
      return model;
    }

    test('only the name, when only the name changed (a name alone is not '
        'refused while a checklist is in progress)', () async {
      units.units = {5: detail()};
      final model = await open();
      expect(model.correction, isNull);
      model.typeName('Fixture unit renamed');
      expect(await model.save(), isTrue);
      expect(units.corrections.single, (
        5,
        UnitCorrection(name: 'Fixture unit renamed'),
      ));
    });

    test('only the number of cells, or only the options, when only they '
        'changed; back to what was read is no change', () async {
      units.units = {5: detail()};
      final model = await open();
      model.chooseCount(4);
      expect(model.correction, UnitCorrection(cellCount: 4));
      model.chooseCount(3);
      expect(model.correction, isNull);
      expect(model.dirty, isFalse);
      model.chooseOption('fixture.O2', true);
      expect(
        model.correction,
        UnitCorrection(hardwareOptions: {'fixture.O1', 'fixture.O2'}),
      );
      model.chooseOption('fixture.O1', false);
      expect(model.correction, UnitCorrection(hardwareOptions: {'fixture.O2'}));
      expect(await model.save(), isTrue);
      expect(units.corrections.single.$2.name, isNull);
      expect(units.corrections.single.$2.cellCount, isNull);
    });

    test('on an archived unit, the name only (decision D44 (w))', () async {
      units.units = {5: detail(archivedOn: CalendarDate(2026, 11, 2))};
      final model = await open();
      model
        ..chooseCount(4)
        ..chooseOption('fixture.O2', true);
      expect(model.correction, isNull);
      model.typeName('Fixture unit renamed');
      expect(model.correction, UnitCorrection(name: 'Fixture unit renamed'));
    });

    test('a change signal never resets what the diver typed', () async {
      units.units = {5: detail()};
      final model = await open();
      model.typeName('Fixture unit renamed');
      units.emit(DataChange({DataArea.units}, unitId: 5));
      await _settle();
      expect(model.name, 'Fixture unit renamed');
    });

    test('a name empty once its spaces are cut is not sent', () async {
      units.units = {5: detail()};
      final model = await open();
      model.typeName('   ');
      expect(model.nameMissing, isTrue);
      expect(await model.save(), isFalse);
      expect(units.calls, isEmpty);
    });

    test('nothing changed: nothing is written', () async {
      units.units = {5: detail()};
      final model = await open();
      expect(await model.save(), isTrue);
      expect(units.calls, isEmpty);
    });
  });

  test('the archived units read again on a change of the units, and only '
      'of what they show', () async {
    units.archived = [fixtureArchivedUnitDetail().today.unit];
    final model = ArchivedUnitsViewModel(diver: data, day: day, log: log);
    addTearDown(model.dispose);
    await model.start();
    expect((model.state as ScreenReady<List<UnitSummary>>).data.single.id, 8);
    units.archived = [];
    units.emit(DataChange({DataArea.units}));
    await _settle();
    expect((model.state as ScreenReady<List<UnitSummary>>).data, isEmpty);
    final reads = units.reads;
    units.emit(DataChange({DataArea.settings}));
    await _settle();
    expect(units.reads, reads);
  });
}
