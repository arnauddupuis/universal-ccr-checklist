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

// The application on the data that it opens at start, in temporary
// folders of this machine (never the folders of the application installed
// on it): the home screen lists what is shipped, and a database that cannot
// be opened shows the failure screen in place of the home screen, the file
// left byte for byte as it was. Every file is an invented TEST FIXTURE.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/data_failure_view.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../data/seeding/support.dart';
import '../support/app_fixtures.dart';
import 'application_data_test.dart' show TemporaryDatabaseLocation;

Directory temporaryFolder() {
  final dir = Directory.systemTemp.createTempSync('start_up_data_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

/// Opens the data of the application on [location] and [files] as
/// `startApplication` builds it, in the real zone of `runAsync` so that the
/// files and the isolate of the database answer, then starts the
/// application on it, the disclaimer skipped. (That `startApplication`
/// builds the application with this data is the integration test of the
/// Linux target, integration_test/durable_saving_test.dart.) The day of the
/// screens is that of [clock] when it is given.
Future<DatabaseApplicationData> startOnData(
  WidgetTester tester,
  TemporaryDatabaseLocation location,
  List<ShippedFile> files, {
  DateTime Function()? clock,
}) async {
  final data = DatabaseApplicationData(
    location: location,
    shippedFiles: GivenShippedFiles(files),
    log: RecordingLog(),
  );
  await tester.runAsync(() async {
    try {
      await data.open();
    } on Object {
      // The failure is what some tests look for.
    }
  });
  await tester.pumpWidget(
    UniversalCcrChecklistApp(
      settings: storeWithDisclaimerSkipped(),
      data: data,
      log: RecordingLog(),
      clock: clock,
    ),
  );
  // The database answers in the real zone: real time is let pass between
  // the frames until the home screen leaves its loading state.
  await settleOnData(
    tester,
    until: () => find.byType(CircularProgressIndicator).evaluate().isEmpty,
  );
  return data;
}

/// Lets the database answer in the real zone: real time passes between the
/// frames until [until] holds, or for a fixed number of frames when it is
/// not given (after a write, the change signal and the read it brings).
Future<void> settleOnData(WidgetTester tester, {bool Function()? until}) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (until == null ? i >= 20 : until()) break;
  }
  await tester.pumpAndSettle();
}

/// Whether the screen of a run is shown and its first read of the run has
/// ended: the condition to give [settleOnData] when a screen of a run opens
/// on a real database. Until the database answers, the screen shows its
/// spinner of loading (`ReadingBody`), which turns for ever in the fake time
/// of `pumpAndSettle`: the read needs the real time that only [settleOnData]
/// gives. Waiting only for the screen to be there, or for the screen under
/// it to be read, reaches `pumpAndSettle` with that spinner turning.
bool runScreenRead() =>
    find.byType(RunScreen).evaluate().isNotEmpty &&
    find.byType(CircularProgressIndicator).evaluate().isEmpty;

void main() {
  testWidgets('the home screen lists what the shipped files hold, read from '
      'the database the application opened', (tester) async {
    final location = TemporaryDatabaseLocation(temporaryFolder());
    final data = await startOnData(tester, location, inventedFiles());
    try {
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Invented rebreather'), findsOneWidget);
      expect(find.text('Invented small rebreather'), findsOneWidget);
      expect(location.file.existsSync(), isTrue);
    } finally {
      await tester.runAsync(data.close);
    }
  });

  for (final (name, prepare, files)
      in <
        (
          String,
          Future<void> Function(TemporaryDatabaseLocation),
          List<ShippedFile> Function(),
        )
      >[
        (
          'a file that is not a database',
          (location) async {
            location.data.createSync(recursive: true);
            location.file.writeAsBytesSync([
              for (var i = 0; i < 4096; i++) (i * 13) % 256,
            ]);
          },
          inventedFiles,
        ),
        (
          'a file of a schema version that the application does not know',
          (location) async {
            location.data.createSync(recursive: true);
            location.file.writeAsBytesSync(
              File('test/data/db/kept/closed_runs_v1.sqlite').readAsBytesSync()
                ..[60] = 0
                ..[61] = 0
                ..[62] = 0
                ..[63] = 99,
            );
          },
          inventedFiles,
        ),
        (
          'a shipped file that the decoder refuses',
          (location) async {
            location.data.createSync(recursive: true);
            File('test/data/db/kept/closed_runs_v1.sqlite')
                .copySync(location.file.path);
          },
          () => inventedFiles(
            models: {
              'trial.json': mutate(fullModelJson(), r'$.lists[0].version', '2'),
            },
          ),
        ),
      ]) {
    testWidgets('$name: the failure screen in place of the home screen, the '
        'file byte for byte as it was, nothing beside it', (tester) async {
      final location = TemporaryDatabaseLocation(temporaryFolder());
      await tester.runAsync(() => prepare(location));
      final before = location.file.readAsBytesSync();
      final data = await startOnData(tester, location, files());
      try {
        expect(find.byType(DataFailureView), findsOneWidget);
        expect(location.file.readAsBytesSync(), before);
        expect(location.data.listSync().map((f) => f.uri.pathSegments.last), [
          'universal_ccr_checklist.sqlite',
        ]);
      } finally {
        await tester.runAsync(data.close);
      }
    });
  }
}
