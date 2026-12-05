import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/main.dart' as entry;
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';

void main() {
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() {
    final support = Directory.systemTemp.createTempSync('app_test');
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
      } finally {
        ErrorHandlers.installed?.restore();
      }
    });
  }
}
