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

// TEST FIXTURES of the tests of the reminder lists (task E of wave 2,
// decision D90). EVERYTHING here is INVENTED: no shipped list is a reminder
// list (the Sidewinder has none), and none of the four lists that
// REQUIREMENTS.md line 100 names exists in the application yet, so the
// model, its lists, their titles and texts, the unit, its cells, the days
// and the clock are invented, and none is a value of a real rebreather.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart' show judgeRun;
import 'package:universal_ccr_checklist/startup/application_data.dart'
    show OpenedData;

import '../data/db/support.dart' show openLocalDatabaseAt, testFolder;
import '../data/seeding/support.dart';

/// The key of the INVENTED model.
const String remModel = 'rem';

/// The INVENTED checklist that the first reminder list follows.
const String remChecklist = 'rem.L1';

/// The INVENTED reminder list shown after [remChecklist]: two sections, a
/// reminder with a sub-row under it, a note, a text in two languages, a
/// reminder of the hardware option, a row whose hardware is not decided, a
/// row that shows an application text.
const String remAfter = 'rem.L2';

/// The INVENTED reminder list whose lists followed are not decided: it
/// follows nothing that is known.
const String remFollowsNothing = 'rem.L3';

/// The second INVENTED checklist.
const String remSecondChecklist = 'rem.L4';

/// The INVENTED reminder list shown after [remSecondChecklist] only.
const String remAfterSecond = 'rem.L5';

/// The INVENTED hardware option of the model.
const String remOption = 'rem.O1';

/// The INVENTED model file: two checklists and three reminder lists.
Map<String, Object?> reminderModelJson() => {
  ...head('model', sheet: draftSheet('rem.md')),
  'model': {
    'id': remModel,
    'name': txt('Invented reminder rebreather', 'Recycleur de rappel inventé'),
    'cellsAllowed': [2],
    'cellsByDefault': 2,
    'options': [
      {'id': remOption, 'name': txt('Invented option')},
    ],
  },
  'sources': [
    {
      'key': 'REMA',
      'document': txt('Invented reminder form'),
      'revision': 'nonePrinted',
    },
  ],
  'worksheets': <Object?>[],
  'lists': [
    {
      'id': remChecklist,
      'title': txt('Invented checklist before the water'),
      'kind': 'checklist',
      'version': 1,
      'madeFrom': ['REMA'],
      'sections': [
        {
          'id': 'rem.S1',
          'title': null,
          'rows': [
            {
              'id': 'rem.R1',
              'kind': 'step',
              'text': txt('Invented step'),
              'tick': 'mandatory',
              'values': <Object?>[],
              'hardware': 'always',
            },
          ],
        },
      ],
    },
    {
      'id': remAfter,
      'title': txt('Invented reminders after', 'Rappels inventés après'),
      'kind': 'reminder',
      'version': 1,
      'madeFrom': ['REMA'],
      'shownAfter': [remChecklist],
      'sections': [
        {
          'id': 'rem.S2',
          'title': txt('Invented first section', 'Première section inventée'),
          'rows': [
            {
              'id': 'rem.R2',
              'kind': 'reminder',
              'text': txt('Invented first reminder', 'Premier rappel inventé'),
            },
            {
              'id': 'rem.R3',
              'kind': 'subStep',
              'parent': 'rem.R2',
              'text': txt('Invented line under the first reminder'),
            },
            {
              'id': 'rem.R4',
              'kind': 'note',
              'text': txt('Invented note'),
              'shows': ['app-texts.TX2'],
            },
          ],
        },
        {
          'id': 'rem.S3',
          'title': null,
          'rows': [
            {
              'id': 'rem.R5',
              'kind': 'reminder',
              'text': txt('Invented reminder of the option'),
              'hardware': {'option': remOption},
            },
            {
              'id': 'rem.R6',
              'kind': 'reminder',
              'text': txt('Invented reminder without the option'),
              'hardware': {'notOption': remOption},
            },
            {
              'id': 'rem.R7',
              'kind': 'reminder',
              'text': txt('Invented reminder whose hardware is open'),
              'hardware': und('rem.Q1'),
            },
            {'id': 'rem.R8', 'kind': 'reminder', 'text': und('rem.Q2')},
          ],
        },
      ],
    },
    {
      'id': remFollowsNothing,
      'title': txt('Invented reminders that follow nothing decided'),
      'kind': 'reminder',
      'version': 1,
      'madeFrom': ['REMA'],
      'shownAfter': und('rem.Q3'),
      'sections': [
        {
          'id': 'rem.S4',
          'title': und('rem.Q4'),
          'rows': [
            {
              'id': 'rem.R9',
              'kind': 'reminder',
              'text': txt('Invented reminder of the list that follows nothing'),
            },
          ],
        },
      ],
    },
    {
      'id': remSecondChecklist,
      'title': txt('Invented second checklist'),
      'kind': 'checklist',
      'version': 1,
      'madeFrom': ['REMA'],
      'sections': [
        {
          'id': 'rem.S5',
          'title': null,
          'rows': [
            {
              'id': 'rem.R10',
              'kind': 'step',
              'text': txt('Invented step of the second checklist'),
              'tick': 'mandatory',
              'values': <Object?>[],
              'hardware': 'always',
            },
          ],
        },
      ],
    },
    {
      'id': remAfterSecond,
      'title': txt('Invented reminders after the second checklist'),
      'kind': 'reminder',
      'version': 1,
      'madeFrom': ['REMA'],
      'shownAfter': [remSecondChecklist],
      'sections': [
        {
          'id': 'rem.S6',
          'title': null,
          'rows': [
            {
              'id': 'rem.R11',
              'kind': 'reminder',
              'text': txt('Invented reminder after the second checklist'),
            },
          ],
        },
      ],
    },
  ],
};

/// The INVENTED shipped files: the invented cell types and application
/// texts of test/data/format/fixtures.dart, and the model of
/// [reminderModelJson] alone.
List<ShippedFile> reminderFiles() =>
    inventedFiles(models: {'rem.json': reminderModelJson()});

/// INVENTED: the day of the runs, the day the cells were installed, the
/// time of the runs.
final CalendarDate remRunDay = CalendarDate(2026, 12, 6);
final CalendarDate remInstalledDay = CalendarDate(2026, 11, 2);
final ClockTime remRunTime = ClockTime(7, 45);

/// A database file seeded with [reminderFiles], with the real catalogue and
/// the real runs repository over it.
class ReminderData {
  ReminderData._(this._dir, this.store, this.catalogue, this.runs);

  final Directory? _dir;

  /// The folder of the database file, for the data opened by [open].
  Directory get dir => _dir!;

  /// The layer.
  final db.LocalDatabase store;

  /// The real catalogue.
  final CatalogueRepository catalogue;

  /// The real runs repository.
  final RunsRepository runs;

  /// The stored model.
  late int modelId;

  Future<ReminderData> _find() async {
    modelId = (await store.models())
        .singleWhere((m) => m.modelKey == remModel)
        .id;
    return this;
  }

  /// Opens a new database in a temporary folder and seeds it.
  static Future<ReminderData> open() async {
    var now = DateTime.utc(2026, 12, 6, 6);
    final dir = testFolder();
    final store = await openLocalDatabaseAt(
      dir,
      () => now = now.add(const Duration(seconds: 1)),
    );
    addTearDown(store.close);
    final content = decodeShippedFiles(reminderFiles());
    await seedShippedContent(store, content);
    return ReminderData._(
      dir,
      store,
      DatabaseCatalogueRepository(
        database: store,
        cellTypes: content.cellTypes,
        appTexts: content.appTexts,
      ),
      DatabaseRunsRepository(
        database: store,
        content: content,
        judge: judgeRun,
        decode: decodeFrozenRun,
      ),
    )._find();
  }

  /// The data that the application opened ([opened]), seeded with
  /// [reminderFiles].
  static Future<ReminderData> of(OpenedData opened) => ReminderData._(
    null,
    opened.database,
    opened.catalogue,
    opened.runs,
  )._find();

  /// Seeds the database again, through the real seeding, with the INVENTED
  /// cell types and application texts and the model files [models] (an
  /// installation of a later application): what they no longer ship is
  /// kept and marked retired (docs/step-7/seeding.md).
  Future<void> reseed(Map<String, Map<String, Object?>> models) =>
      seedShippedContent(
        store,
        decodeShippedFiles(inventedFiles(models: models)),
      );

  /// The stored definition of the list [listKey].
  Future<int> definitionOf(String listKey) async =>
      (await store.definitionsOf(modelId))
          .singleWhere((d) => d.definitionKey == listKey && !d.retired)
          .id;

  /// An INVENTED unit of the model with [options], a galvanic cell of the
  /// invented cell types at each of its two positions.
  Future<int> addUnit({
    Set<String> options = const {},
    String name = 'Invented reminder unit',
  }) async {
    final unitId = await store.addUnit(
      db.NewUnit(
        modelId: modelId,
        name: name,
        cellCount: 2,
        hardwareOptions: options,
      ),
    );
    final typeId = (await store.cellTypes())
        .singleWhere((t) => t.typeKey == 'cell-types.CT1')
        .id;
    for (var p = 1; p <= 2; p++) {
      await store.addCell(
        db.NewCell(
          unitId: unitId,
          cellTypeId: typeId,
          position: p,
          installationDate: remInstalledDay,
        ),
      );
    }
    return unitId;
  }

  /// Starts the list [listKey] on [unitId]; returns the run.
  Future<int> start(int unitId, String listKey) async {
    final outcome = await runs.start(
      unitId: unitId,
      definitionId: await definitionOf(listKey),
      date: remRunDay,
      time: remRunTime,
    );
    expect(outcome, isA<RunStarted>(), reason: '$outcome');
    return (outcome as RunStarted).runId;
  }

  /// Starts [listKey] on [unitId], passes its one step [stepKey] and
  /// completes it; returns the run.
  Future<int> complete(int unitId, String listKey, String stepKey) async {
    final runId = await start(unitId, listKey);
    expect(
      await runs.saveStepState(runId, stepKey, AnswerState.passed),
      isA<Saved>(),
    );
    expect(await runs.complete(runId), isA<RunCompleted>());
    return runId;
  }
}
