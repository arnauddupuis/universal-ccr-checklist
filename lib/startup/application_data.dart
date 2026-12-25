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

import 'dart:io';

import '../core/log/app_log.dart';
import '../data/db/local_database.dart';
import '../data/db/open_local_database.dart';
import '../data/repositories/catalogue_repository.dart';
import '../data/repositories/current_cell_types.dart';
import '../data/repositories/database_runs_repository.dart';
import '../data/repositories/diver_settings_repository.dart';
import '../data/repositories/level_editor.dart';
import '../data/repositories/runs_repository.dart';
import '../data/repositories/units_repository.dart';
import '../data/seeding/seeding.dart';
import '../data/seeding/shipped_content.dart';
import '../data/settings/redo_offer_setting.dart';
import 'database_location.dart';

/// The step of the start of the data at which it failed.
enum DataStage {
  /// Finding the folders of the database.
  location,

  /// Reading and decoding the shipped files.
  shippedFiles,

  /// Opening the database file, and upgrading it to the schema of this
  /// version of the application.
  database,

  /// Writing the shipped content into the database.
  seeding,
}

/// The data of the application could not be opened. Nothing was deleted,
/// renamed or created again in its place: the database file is as it was
/// (docs/step-7/seeding.md, "When the data cannot be opened").
final class ApplicationDataException implements Exception {
  /// A failure at [stage], whose cause had the type [causeType]; [problem]
  /// says why the database file was refused, when it was.
  const ApplicationDataException(this.stage, this.causeType, {this.problem});

  /// Where it failed.
  final DataStage stage;

  /// The name of the type of its cause; never its text, which can hold what
  /// a diver typed (decision D7).
  final String causeType;

  /// Why the database file was refused, for a
  /// [DatabaseFileRefusedException]; null otherwise.
  final DatabaseFileProblem? problem;

  @override
  String toString() =>
      'ApplicationDataException(${stage.name}, $causeType'
      '${problem == null ? '' : ', ${problem!.name}'})';
}

/// The data of the application as the screens reach it.
abstract interface class ApplicationData {
  /// What the installed application ships, once the database is open and
  /// seeded. Throws an [ApplicationDataException] when it cannot be.
  Future<CatalogueRepository> catalogue();
}

/// The shipped content as the rules read it outside a run: the cell types
/// file as it judges now (milestone M4 judges the age of the cells on the
/// home screen with it). A run is judged with its own frozen copies, never
/// with this.
abstract interface class CellRulesData {
  /// The cell types file as it applies now, once the database is open and
  /// seeded. Throws an [ApplicationDataException] when it cannot be opened.
  Future<CurrentCellTypes> currentCellTypes();
}

/// The diver's own data as the screens of milestone M4 reach it: the units
/// and the cells, the settings of the diver's data, and the editor of the
/// levels of the cell types, each with the change signal of the database.
/// The database layer itself is not handed out (decision D43 (p)): the
/// screens reach the edit of a level only through [LevelEditor], never
/// through the layer, which trusts the shipped level its caller gives it
/// (decision D42 (d)); a test of the sources holds it. [LevelEditor] is an
/// interface that gives neither the database nor the shipped content
/// (decision D45 (d)).
abstract interface class DiverData {
  /// The units and the cells, once the database is open and seeded. Throws
  /// an [ApplicationDataException] when it cannot be opened.
  Future<UnitsRepository> units();

  /// The settings of the diver's data, once the database is open and
  /// seeded. Throws an [ApplicationDataException] when it cannot be opened.
  Future<DiverSettingsRepository> diverSettings();

  /// The editor of the levels, once the database is open and seeded. Throws
  /// an [ApplicationDataException] when it cannot be opened.
  Future<LevelEditor> levelEditor();

  /// The runs: how a screen starts, reads, fills, closes and looks back at a
  /// checklist run (decision D61 (d)), once the database is open and
  /// seeded. Throws an [ApplicationDataException] when it cannot be opened.
  Future<RunsRepository> runs();
}

/// The database as the application opened it, with what it ships.
class OpenedData {
  /// The opened [database], seeded with [content].
  const OpenedData({
    required this.database,
    required this.content,
    required this.catalogue,
    required this.seeding,
    required this.currentCellTypes,
    required this.levelEditor,
    required this.units,
    required this.diverSettings,
    required this.runs,
  });

  /// The database: what the code that is not a screen is wired from (the
  /// start and the closing of a run, the scheduler of the cell reminders).
  final LocalDatabase database;

  /// The shipped content, read at this start.
  final ShippedContent content;

  /// What the home screen lists.
  final CatalogueRepository catalogue;

  /// What the seeding of this start wrote.
  final ShippedWriteReport seeding;

  /// The cell types file as it applies now.
  final CurrentCellTypes currentCellTypes;

  /// The editor of the levels of the cell types, for the screens: it gives
  /// neither [database] nor [content] (decision D45 (d)).
  final LevelEditor levelEditor;

  /// The units and the cells, for the screens.
  final UnitsRepository units;

  /// The settings of the diver's data, for the screens.
  final DiverSettingsRepository diverSettings;

  /// The runs, for the screens: the one way to start and close a run
  /// (through `RunStarter` and `RunCloser`, which it keeps).
  final RunsRepository runs;
}

/// The [ApplicationData] of the application: at start, after the log and the
/// error handlers, the shipped files are read and decoded, the database is
/// opened in the folder that [location] gives (with its temporary folder for
/// SQLite), then seeded, in one transaction.
///
/// It opens once, when it is first asked, and never again: a failure stays
/// a failure until the next start. A database that cannot be opened,
/// upgraded or seeded is never deleted, renamed or created again: the file
/// stays as it is, and the log gets the stage and the type of the error,
/// never its text.
class DatabaseApplicationData
    implements ApplicationData, CellRulesData, DiverData {
  /// The data in the folders of [location], seeded from [shippedFiles],
  /// logging to [log]. [now] gives the time of each change of the database
  /// (tests give a fixed clock). [redoOfferSetting] reads the delay of the
  /// offer to redo the positive check that the diver set, within the
  /// largest delay it is given (`SettingsRepository.redoOfferSetting`;
  /// decision D117 (b)); the runs repository gives it the general rule GR14
  /// of the cell types file as it applies now. By default nothing is set,
  /// and the run's own cell types file gives the delay.
  DatabaseApplicationData({
    required this.location,
    required this.shippedFiles,
    required this.log,
    this.now,
    this.redoOfferSetting,
  });

  /// Reads the delay of the offer to redo the positive check that the diver
  /// set, within the largest delay given (null: it cannot be read), or null
  /// for nothing set.
  final Future<RedoOfferSetting> Function(int? largestHours)? redoOfferSetting;

  /// Where the database lives.
  final DatabaseLocation location;

  /// Where the shipped files are read.
  final ShippedFileSource shippedFiles;

  /// The log of the application.
  final AppLog log;

  /// The clock of the database, or null for the clock of the phone.
  final DateTime Function()? now;

  Future<OpenedData>? _opening;

  /// Opens the data, once: the same future at every call.
  Future<OpenedData> open() => _opening ??= _open();

  @override
  Future<CatalogueRepository> catalogue() async => (await open()).catalogue;

  @override
  Future<CurrentCellTypes> currentCellTypes() async =>
      (await open()).currentCellTypes;

  @override
  Future<UnitsRepository> units() async => (await open()).units;

  @override
  Future<DiverSettingsRepository> diverSettings() async =>
      (await open()).diverSettings;

  @override
  Future<LevelEditor> levelEditor() async => (await open()).levelEditor;

  @override
  Future<RunsRepository> runs() async => (await open()).runs;

  /// Closes the database, if it was opened. Never throws: a database that
  /// failed to open has nothing to close.
  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    try {
      await (await opening).database.close();
    } on Object {
      // Nothing was opened, or it is already closed.
    }
  }

  Future<OpenedData> _open() async {
    var stage = DataStage.location;
    LocalDatabase? database;
    try {
      final folders = await location.find();
      stage = DataStage.shippedFiles;
      // Decoded first: a file that the decoder refuses never reaches the
      // database.
      final content = decodeShippedFiles(await shippedFiles.read());
      stage = DataStage.database;
      await folders.data.create(recursive: true);
      await folders.temporary.create(recursive: true);
      database = await openLocalDatabase(
        File('${folders.data.path}${Platform.pathSeparator}$databaseFileName'),
        temporaryDirectory: folders.temporary.path,
        now: now,
      );
      stage = DataStage.seeding;
      final seeding = await seedShippedContent(database, content);
      log.log(
        LogLevel.info,
        'The database is open and the shipped content is written',
        fields: [
          LogField.count('inserted', seeding.inserted),
          LogField.count('updated', seeding.updated),
          LogField.count('deleted', seeding.deleted),
        ],
      );
      final currentCellTypes = DatabaseCurrentCellTypes(
        database: database,
        content: content,
      );
      final units = DatabaseUnitsRepository(
        database: database,
        content: content,
        cellTypes: currentCellTypes,
      );
      return OpenedData(
        database: database,
        content: content,
        catalogue: DatabaseCatalogueRepository(
          database: database,
          cellTypes: content.cellTypes,
          appTexts: content.appTexts,
        ),
        seeding: seeding,
        currentCellTypes: currentCellTypes,
        levelEditor: DatabaseLevelEditor(database, content),
        units: units,
        diverSettings: DatabaseDiverSettingsRepository(
          database: database,
          units: units,
        ),
        runs: DatabaseRunsRepository(
          database: database,
          content: content,
          redoOfferSetting: redoOfferSetting,
          cellTypesNow: currentCellTypes,
        ),
      );
    } catch (error, stackTrace) {
      // Why a file was refused is a word of an enum, never a text (decision
      // D7): a file that is locked or cannot be written is a failure of the
      // database, not a refused file.
      final problem = error is DatabaseFileRefusedException
          ? error.problem
          : null;
      log.log(
        LogLevel.error,
        'The data of the application could not be opened',
        fields: [
          LogField.kind('stage', stage),
          if (problem != null) LogField.kind('problem', problem),
        ],
        error: error,
        stackTrace: stackTrace,
      );
      if (database != null) {
        try {
          await database.close();
        } on Object {
          // Closing is best effort: the failure above is what is reported.
        }
      }
      throw ApplicationDataException(
        stage,
        '${error.runtimeType}',
        problem: problem,
      );
    }
  }
}
