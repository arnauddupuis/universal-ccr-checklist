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

// The view model of the settings that live in the database
// (lib/ui/settings/settings_view_model.dart): what it reads, the areas it
// reads again on, and the outcome of each write, of which only the last of
// a kind counts. Engineering of the screen; the requirements are proven by
// the screen tests. Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_view_model.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';

/// TEST FIXTURE: an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

void main() {
  late AppDay day;
  late FixedApplicationData data;
  late RecordingLog log;
  late SettingsViewModel model;

  setUp(() {
    day = AppDay(now: _now)..start();
    data = FixedApplicationData();
    data.units_.archived = [fixtureUnit(id: 9)];
    log = RecordingLog();
    model = SettingsViewModel(diver: data, day: day, log: log);
  });
  tearDown(() {
    model.dispose();
    day.dispose();
  });

  testWidgets('reads the diver\'s settings and the archived units', (
    tester,
  ) async {
    unawaited(model.start());
    await tester.pump();
    final read = (model.state as ScreenReady<SettingsData>).data;
    expect(read.settings, data.diverSettings_.view);
    expect([for (final u in read.archived) u.id], [9]);
  });

  test('reads again on a change of the settings, the units or the catalogue '
      '(the name of a model), never on another area', () {
    final concerned = {
      for (final area in DataArea.values)
        if (model.concerns(DataChange({area}))) area,
    };
    expect(concerned, {DataArea.settings, DataArea.units, DataArea.catalogue});
  });

  testWidgets('a write refused, gone or failed keeps its outcome until a '
      'write of its kind is saved; a failure is logged once', (tester) async {
    unawaited(model.start());
    await tester.pump();
    data.diverSettings_.writeFailure = const DiverRefusedException(
      DiverRefusal.textNotStorable,
    );
    await model.setName('fixture');
    expect(
      model.outcomeOf(SettingsWrite.name),
      isA<WriteRefused<void>>().having(
        (r) => r.refusal,
        'refusal',
        DiverRefusal.textNotStorable,
      ),
    );
    expect(model.outcomeOf(SettingsWrite.measurement), isNull);

    data.diverSettings_.writeFailure = StateError('fixture');
    await model.setMeasurementSystem(MeasurementSystem.metric);
    expect(
      model.outcomeOf(SettingsWrite.measurement),
      isA<WriteFailed<void>>(),
    );
    expect(
      [for (final e in log.errors) e.message],
      ['Metric or Imperial could not be saved'],
    );

    data.diverSettings_.writeFailure = const DiverRowGoneException(
      DiverRowKind.unit,
      4,
    );
    await model.chooseDefaultUnit(4);
    expect(model.outcomeOf(SettingsWrite.defaultUnit), isA<WriteGone<void>>());

    data.diverSettings_.writeFailure = null;
    await model.setName('fixture');
    expect(model.outcomeOf(SettingsWrite.name), isNull);
    expect(
      model.outcomeOf(SettingsWrite.measurement),
      isA<WriteFailed<void>>(),
    );
  });

  testWidgets('only the last write of a kind says how it went, and a write '
      'is running until it ends', (tester) async {
    unawaited(model.start());
    await tester.pump();
    data.diverSettings_.writeFailure = const DiverRefusedException(
      DiverRefusal.textNotStorable,
    );
    final first = model.setName('fixture one');
    expect(model.isWriting(SettingsWrite.name), isTrue);
    data.diverSettings_.writeFailure = null;
    final second = model.setName('fixture two');
    await first;
    await second;
    expect(model.outcomeOf(SettingsWrite.name), isNull);
    expect(model.isWriting(SettingsWrite.name), isFalse);
  });
}
