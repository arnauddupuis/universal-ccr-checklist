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

// The delay of the offer to redo the positive check that the diver set, as
// the application WIRES it: the data that startApplication builds
// (startedApplicationData of lib/startup/start_up.dart, the one function it
// calls), whose runs repository reads the setting of the phone's store
// through the settings repository, within the largest delay of the shipped
// content (general rule GR14; decision D117 (b), (c)). The review of the
// R18 content round, M1: a fault in that wiring (the largest delay not
// handed to the reader, or the reader not given at all) broke no test
// before this one.
//
// REQUIREMENTS.md, line 169: "The offer appears after 6 hours by default".
// Arnaud's answer to R18 (docs/step-7/questions-for-arnaud.md, line 41): "a)
// Yes (up to 24h). b) Yes (it's his/her responsibility)". The delay of GR3
// and the largest delay are read from the shipped cell types file, never
// written here.
//
// TEST FIXTURES, INVENTED: the kept delay of 3 hours (which must differ
// from the delay of GR3), the unit and its cells, the folders.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';

import '../data/repositories/runs_repository_support.dart'
    show installedDay, runDay, runTime, shippedFiles, sidewinder;
import '../data/seeding/support.dart' show GivenShippedFiles;
import '../rules/support/shipped.dart';
import '../support/app_fixtures.dart';
import 'application_data_test.dart' show TemporaryDatabaseLocation;

/// R18, his words.
const String _r18 =
    'R18: "a) Yes (up to 24h). b) Yes (it\'s his/her responsibility)"';

/// TEST FIXTURE, INVENTED: the delay the diver keeps, in hours.
const int _keptHours = 3;

Directory _folder() {
  final dir = Directory.systemTemp.createTempSync('redo_offer_wiring');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

/// Builds the data as the start-up does, with [kept] as the kept delay in
/// the settings of the phone, starts the Sidewinder list on an invented unit
/// through its own runs repository, and returns the delays of the rows of
/// the positive check of that run in progress, as the run screen gets them.
Future<List<RuleRead<RedoDelay>>> _delaysOfARun(String kept) async {
  final log = RecordingLog();
  final data = startedApplicationData(
    location: TemporaryDatabaseLocation(_folder()),
    shippedFiles: GivenShippedFiles(shippedFiles()),
    log: log,
    phoneSettings: SettingsRepository(
      store: InMemorySettingsStore({SettingKey.redoOfferDelay: kept}),
      log: log,
    ),
  );
  addTearDown(data.close);
  final opened = await data.open();
  final database = opened.database;
  final model = (await database.models()).singleWhere(
    (m) => m.modelKey == sidewinder,
  );
  final definitionId = (await database.definitionsOf(model.id))
      .singleWhere((d) => d.definitionKey == '$sidewinder.L1')
      .id;
  final galvanic = opened.content.cellTypes.cellTypes
      .firstWhere((t) => t.kind.valueOrNull == CellKind.galvanic)
      .id;
  final typeId = (await database.cellTypes())
      .singleWhere((t) => t.typeKey == galvanic)
      .id;
  final count = model.cellCounts.single;
  final unitId = await database.addUnit(
    db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: count),
  );
  for (var p = 1; p <= count; p++) {
    await database.addCell(
      db.NewCell(
        unitId: unitId,
        cellTypeId: typeId,
        position: p,
        installationDate: installedDay,
      ),
    );
  }
  final runs = await data.runs();
  final outcome = await runs.start(
    unitId: unitId,
    definitionId: definitionId,
    date: runDay,
    time: runTime,
  );
  final runId = (outcome as RunStarted).runId;
  final view = (await runs.run(runId) as RunOpened).view;
  return [for (final row in view.positiveChecks) row.delay];
}

void main() {
  final shippedDelay =
      (readRedoOfferDelay(shippedCellTypes()) as RuleUsable<RedoDelay>).value;
  final largest =
      (readRedoOfferLargestHours(shippedCellTypes()) as RuleUsable<int>).value;

  test('$_r18: the data as the start-up builds them, a delay of $_keptHours h '
      'kept in the settings of the phone: the rows of the positive check of '
      'a run in progress carry $_keptHours h', () async {
    // The fixture must not be the delay by default, or the test proves
    // nothing.
    expect(shippedDelay.length, isNot(const Duration(hours: _keptHours)));
    expect(_keptHours, lessThanOrEqualTo(largest));
    final delays = await _delaysOfARun('$_keptHours');
    expect(delays, isNotEmpty);
    for (final delay in delays) {
      final value = (delay as RuleUsable<RedoDelay>).value;
      expect(value.unit, RedoDelayUnit.hours);
      expect(value.length, const Duration(hours: _keptHours));
    }
  });

  test('$_r18: the data as the start-up builds them, a delay one hour above '
      'the largest delay of the shipped content kept: it is not applied, '
      'the rows carry the delay of GR3', () async {
    final delays = await _delaysOfARun('${largest + 1}');
    expect(delays, isNotEmpty);
    for (final delay in delays) {
      expect((delay as RuleUsable<RedoDelay>).value, shippedDelay);
    }
  });
}
