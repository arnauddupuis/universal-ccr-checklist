import 'package:material_ui/material_ui.dart';

/// The name of the application (REQUIREMENTS.md, "Name").
const String applicationName = 'Universal CCR Checklist';

/// Root of the application. Milestone M0 replaces this empty shell.
class UniversalCcrChecklistApp extends StatelessWidget {
  const UniversalCcrChecklistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: applicationName,
      home: Scaffold(appBar: AppBar(title: const Text(applicationName))),
    );
  }
}
