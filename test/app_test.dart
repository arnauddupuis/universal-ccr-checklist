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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/main.dart' as entry;
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';

// What this test does: it runs `main()` of lib/main.dart, the entry point of
// the application, and checks that the application starts on the disclaimer
// with its name. It proves nothing about the data at start: `main()` gives
// the data the folders of path_provider, which every call of this test
// answers with a temporary folder of its own (so that it never reaches the
// folders of an application installed on this machine), but the waits of
// `flutter test` run in a fake time in which the background isolate of the
// database never answers, so no database is opened or written here (review
// of part b of the second wave, start-up R8). The data at start is proven by
// test/startup/ (the data opened in temporary folders, its failures, the
// home screen on it) and by the integration tests on the Linux target.
void main() {
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  late Directory support;

  setUp(() {
    support = Directory.systemTemp.createTempSync('app_test');
    addTearDown(() => support.deleteSync(recursive: true));
    TestDefaultBinaryMessenger messenger() =>
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger().setMockMethodCallHandler(
      pathProvider,
      (call) async => support.path,
    );
    addTearDown(() => messenger().setMockMethodCallHandler(pathProvider, null));
  });

  // The application can be started several times in one run of the tests,
  // as long as each test puts the error handlers back. Each puts them back
  // before its checks, so that a failed check reaches the test framework
  // with its own message instead of the application's handlers.
  for (var start = 1; start <= 2; start++) {
    testWidgets('start $start: the application starts on the disclaimer and '
        'shows its name', (tester) async {
      entry.main();
      addTearDown(() => ErrorHandlers.installed?.restore());
      try {
        await tester.pumpAndSettle();
        // PLAT-24. REQUIREMENTS.md, "Name": "the application is called "Universal CCR
        // Checklist"".
        expect(applicationName, 'Universal CCR Checklist');
        expect(find.text('Universal CCR Checklist'), findsOneWidget);
        // INT-09. REQUIREMENTS.md, line 11: "It is shown when the application
        // starts". Under `flutter test` shared_preferences has no platform,
        // so the setting cannot be read: the disclaimer is shown.
        expect(find.byType(DisclaimerScreen), findsOneWidget);
        // No database file was written in the folder that path_provider
        // gave (see the comment above).
        expect(
          support
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.sqlite')),
          isEmpty,
        );
      } finally {
        ErrorHandlers.installed?.restore();
      }
    });
  }
}
