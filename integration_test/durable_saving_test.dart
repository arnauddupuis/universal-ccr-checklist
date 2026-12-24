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

// The device test of the gate of milestone M2 (docs/step-7/gates.md: "Device:
// integration_test/durable_saving_test.dart times a durable save"). It runs
// on the Linux target inside tools/check.sh, and on an Android device:
//
//   flutter test integration_test/durable_saving_test.dart -d <serial>
//
// On the database that the application itself opens at start (in temporary
// folders given by this test, never those of an installed application), it
// asserts four facts (review of the database layer of the first wave, R3):
//
// 1. the SQLite in use is the library that package:sqlite3 ships, not the
//    system's: its compile options hold every option that the package
//    builds it with (the list below, read from the package at its locked
//    version), which the system library of this machine does not have
//    (Fedora, SQLite 3.50.2, seen with `sqlite3 :memory: "PRAGMA
//    compile_options"`: TEMP_STORE=1, MAX_EXPR_DEPTH=1000, no
//    OMIT_AUTHORIZATION); what the SQLite of the Android framework has is
//    not observed here, and the device run prints the options it sees; and
//    its version is at least the one the package says it ships;
// 2. the schema is created with STRICT tables;
// 3. the connection is in WAL with synchronous FULL, foreign keys and
//    recursive triggers on;
// 4. the shipped content is seeded.
//
// Then it times durable saves, one transaction per field change, on the
// real seeded Sidewinder checklist with a history of closed runs behind it,
// and PRINTS the numbers. On the Linux target of this machine the folders
// are in /tmp, a tmpfs: its numbers say nothing of the cost of a durable
// write on a disk or a phone; the device run gives them. It asserts no time: there is no figure for "fast
// enough" yet (plan, "Risks": "Durable saving at each change is slow on a
// phone": "Timed on a device in M2, before the run screen is built"), and a
// limit would make tools/check.sh flaky on this machine.
//
// Every value written is an invented TEST FIXTURE.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format;
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';

/// The compile options with which package:sqlite3 3.9.2, the version of
/// pubspec.lock, builds the SQLite it ships: `_defaultDefines` of
/// `lib/src/hook/compile/description.dart` in the pub cache (lines 582 to
/// 605), each as `PRAGMA compile_options` writes it: without its prefix
/// `SQLITE_`, and `STRICT_SUBTYPE=1` as `STRICT_SUBTYPE` (seen on the Linux
/// target, SQLite 3.54.1). Four defines of that list are not here, because
/// SQLite does not echo them in `PRAGMA compile_options` (seen on the same
/// run): `HAVE_LOCALTIME_R`, `HAVE_LOCALTIME_S`, `HAVE_MALLOC_USABLE_SIZE`,
/// `HAVE_STRCHRNUL`. Test fixture of this test: a fact of the package, not of
/// the domain.
const List<String> _optionsOfThePackage = [
  'ENABLE_DBSTAT_VTAB',
  'ENABLE_FTS5',
  'ENABLE_RTREE',
  'ENABLE_MATH_FUNCTIONS',
  'DQS=0',
  'DEFAULT_MEMSTATUS=0',
  'TEMP_STORE=2',
  'MAX_EXPR_DEPTH=0',
  'STRICT_SUBTYPE',
  'OMIT_AUTHORIZATION',
  'OMIT_DECLTYPE',
  'OMIT_DEPRECATED',
  'OMIT_PROGRESS_CALLBACK',
  'OMIT_SHARED_CACHE',
  'OMIT_TCL_VARIABLE',
  'USE_ALLOCA',
  'ENABLE_SESSION',
  'ENABLE_PREUPDATE_HOOK',
  'UNTESTABLE',
  'HAVE_ISNAN',
];

/// The oldest SQLite that package:sqlite3 3.9.2 may ship: its CHANGELOG.md,
/// at 3.7.1, "Update SQLite to 3.54.0", and no later line names another
/// version of SQLite. Test fixture of this test.
const int _oldestVersionOfThePackage = 3054000;

/// How many closed runs the history holds before the saves are timed. An
/// engineering size of this test, so that the timed checklist has a past
/// behind it as a diver's database will; not a figure of the domain.
const int _closedRuns = 20;

/// A backstop only: the binding of integration tests has no time limit of
/// its own. Engineering bound of the test.
const Timeout _backstop = Timeout(Duration(minutes: 10));

class _Folders implements DatabaseLocation {
  _Folders(this.root);

  final Directory root;

  @override
  Future<DatabaseFolders> find() async => DatabaseFolders(
    data: Directory('${root.path}/data'),
    temporary: Directory('${root.path}/cache'),
  );
}

class _Logs implements LogDirectory {
  _Logs(this.directory);

  final Directory directory;

  @override
  Future<Directory> find() async => directory;
}

/// Saves an answer to every step of [list] in [runId]: the step passed, and
/// each of its values, one transaction each, with invented numbers and
/// texts. Returns the time of each save.
Future<List<Duration>> _answerEveryStep(
  LocalDatabase db,
  int runId,
  format.ChecklistList list,
  List<int> cells,
) async {
  final times = <Duration>[];
  Future<void> timed(Future<Object?> Function() save) async {
    final watch = Stopwatch()..start();
    await save();
    times.add(watch.elapsed);
  }

  for (final section in list.sections) {
    for (final row in section.rows) {
      if (row.tick == null) continue;
      await timed(() => db.saveStepState(runId, row.id, StepState.passed));
      for (final value in row.values?.valueOrNull ?? const []) {
        final type = value.type.valueOrNull;
        if (type == null) continue;
        switch (type) {
          case format.ValueType.choice ||
              format.ValueType.text ||
              format.ValueType.date:
            await timed(
              () =>
                  db.saveValue(runId, row.id, value.id, text: 'Invented text'),
            );
          case format.ValueType.battery:
            await timed(
              () => db.saveValue(
                runId,
                row.id,
                value.id,
                subject: BatterySubject(value.battery!),
                number: ExactDecimal.parse('3.21'),
              ),
            );
          case format.ValueType.cellMillivoltsInAir ||
              format.ValueType.cellMillivoltsInOxygen ||
              format.ValueType.number:
            if (value.perCell) {
              for (final cell in cells) {
                await timed(
                  () => db.saveValue(
                    runId,
                    row.id,
                    value.id,
                    subject: CellSubject(cell),
                    number: ExactDecimal.parse('12.34'),
                  ),
                );
              }
            } else {
              await timed(
                () => db.saveValue(
                  runId,
                  row.id,
                  value.id,
                  number: ExactDecimal.parse('5.67'),
                ),
              );
            }
        }
      }
    }
  }
  return times;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the database that the application opens: the SQLite of the '
      'package, a STRICT schema, WAL with synchronous FULL, foreign keys and '
      'recursive triggers, the shipped content seeded; then the time of a '
      'durable save', (tester) async {
    final root = Directory.systemTemp.createTempSync('durable_saving_test');
    StartedApplication? started;
    try {
      await tester.pumpWidget(const SizedBox.shrink());
      started = startApplication(
        logDirectory: _Logs(Directory('${root.path}/logs')),
        settings: InMemorySettingsStore(),
        databaseLocation: _Folders(root),
      );
      await started.ready;
      final OpenedData opened = await started.data.open();
      final db = opened.database;

      // 1. The SQLite of the package.
      final engine = await db.databaseEngine();
      // ignore: avoid_print
      print(
        'durable saving: SQLite ${engine.version} (${engine.sourceId}), '
        'compile options: ${engine.compileOptions.join(' ')}',
      );
      for (final option in _optionsOfThePackage) {
        expect(engine.compileOptions, contains(option), reason: option);
      }
      expect(
        engine.versionNumber,
        greaterThanOrEqualTo(_oldestVersionOfThePackage),
      );

      // 3. The settings of its connection.
      final settings = await db.connectionSettings();
      expect(settings.journalMode, 'wal');
      expect(settings.synchronous, 2);
      expect(settings.foreignKeys, isTrue);
      expect(settings.recursiveTriggers, isTrue);

      // 2. The schema, read from the file it opened.
      final file = File('${root.path}/data/$databaseFileName');
      expect(file.existsSync(), isTrue);
      final reader = raw.sqlite3.open(file.path, mode: raw.OpenMode.readOnly);
      try {
        final tables = reader.select(
          "SELECT name, strict FROM pragma_table_list WHERE schema = 'main' "
          "AND type = 'table' AND name NOT LIKE 'sqlite_%'",
        );
        expect(tables.map((t) => t['name']), containsAll(['runs', 'models']));
        for (final t in tables) {
          expect(t['strict'], 1, reason: '${t['name']}');
        }
      } finally {
        reader.close();
      }

      // 4. The shipped content.
      expect(opened.seeding.inserted, greaterThan(0));
      final models = {for (final m in await db.models()) m.modelKey: m};
      for (final m in opened.content.models) {
        expect(models, contains(m.loaded.file.model.id));
      }

      // The real Sidewinder checklist, as seeded.
      final sidewinder = opened.content.models.singleWhere(
        (m) => m.loaded.file.model.id == 'sidewinder',
        orElse: () => fail('the Sidewinder file is not shipped'),
      );
      final list = sidewinder.loaded.file.lists.firstWhere(
        (l) => l.kind.valueOrNull == format.ListKind.checklist,
      );
      final model = models['sidewinder']!;
      final definition = (await db.definitionsOf(model.id))
          .singleWhere((d) => d.definitionKey == list.id && !d.retired);
      final cellCount = model.cellCounts.reduce((a, b) => a < b ? a : b);
      final unit = await db.addUnit(
        NewUnit(modelId: model.id, name: 'Invented unit', cellCount: cellCount),
      );
      final type = (await db.cellTypes()).firstWhere(
        (t) => t.technology != null,
      );
      final cells = [
        for (var position = 1; position <= cellCount; position++)
          await db.addCell(
            NewCell(unitId: unit, cellTypeId: type.id, position: position),
          ),
      ];
      // The one way the application starts a run: the copies of the real
      // shipped files, and a row that decodes.
      final starter = RunStarter(database: db, content: opened.content);
      Future<int> start() => starter.start(
        unitId: unit,
        definitionId: definition.id,
        date: CalendarDate(2026, 1, 2),
        origin: RunOrigin.app,
      );

      // A history of closed runs, written through the layer.
      final history = Stopwatch()..start();
      for (var i = 0; i < _closedRuns; i++) {
        final runId = await start();
        await _answerEveryStep(db, runId, list, cells);
        if (i.isEven) {
          await db.completeRun(runId);
        } else {
          await db.abortRun(runId, reason: null);
        }
      }
      history.stop();
      // Every closed run is read from its own row (decision D30).
      for (final run in await db.runsOf(unit)) {
        expect(decodeFrozenRun(run).list.id, list.id);
      }

      // The timed run: one transaction per field change.
      final runId = await start();
      final times = await _answerEveryStep(db, runId, list, cells);
      final closing = Stopwatch()..start();
      await db.completeRun(runId);
      closing.stop();
      final report = await db.verifyClosedRunHashes();
      expect(report.checkedRuns, _closedRuns + 1);
      expect(report.mismatches, isEmpty);

      final sorted = [...times]..sort();
      final median = sorted.length.isOdd
          ? sorted[sorted.length ~/ 2]
          : (sorted[sorted.length ~/ 2 - 1] + sorted[sorted.length ~/ 2]) ~/ 2;
      String ms(Duration d) => (d.inMicroseconds / 1000).toStringAsFixed(2);
      // ignore: avoid_print
      print(
        'durable saving: ${times.length} saves, each one transaction, on '
        '${list.id} after $_closedRuns closed runs '
        '(written in ${history.elapsed.inMilliseconds} ms); median '
        '${ms(median)} ms, slowest ${ms(sorted.last)} ms, fastest '
        '${ms(sorted.first)} ms; closing the run with its hash '
        '${ms(closing.elapsed)} ms',
      );
      expect(times, isNotEmpty);
    } finally {
      ErrorHandlers.installed?.restore();
      // The passes of the cell reminders end before the data is closed.
      await started?.reminders.stop();
      await started?.data.close();
      root.deleteSync(recursive: true);
    }
  }, timeout: _backstop);
}
