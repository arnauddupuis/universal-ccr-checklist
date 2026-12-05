import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/main.dart' as entry;

void main() {
  testWidgets('the application starts and shows its name', (tester) async {
    entry.main();
    await tester.pump();
    // REQUIREMENTS.md, "Name": the application is called "Universal CCR Checklist".
    expect(applicationName, 'Universal CCR Checklist');
    expect(find.text('Universal CCR Checklist'), findsOneWidget);
  });
}
