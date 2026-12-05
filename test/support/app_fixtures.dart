import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';

export 'package:universal_ccr_checklist/data/settings/settings_store.dart'
    show InMemorySettingsStore;

/// Test fixture: one entry received by [RecordingLog].
class RecordedEntry {
  /// Creates an entry.
  RecordedEntry(this.level, this.message, this.error);

  /// Its level.
  final LogLevel level;

  /// Its message.
  final String message;

  /// Its error, if any.
  final Object? error;

  @override
  String toString() => '$level $message ${error.runtimeType}';
}

/// Test fixture: a log that keeps its entries in memory.
class RecordingLog implements AppLog {
  /// The entries received, oldest first.
  final List<RecordedEntry> entries = [];

  /// The entries at [LogLevel.error].
  Iterable<RecordedEntry> get errors =>
      entries.where((entry) => entry.level == LogLevel.error);

  @override
  bool log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
    DateTime? time,
  }) {
    entries.add(RecordedEntry(level, message, error));
    return true;
  }
}

/// INT-06 and INT-07. REQUIREMENTS.md, line 11, the sentence the disclaimer says: "The
/// application does not replace the manufacturer's procedures or proper
/// rebreather training."
const String requiredDisclaimerSentence =
    "The application does not replace the manufacturer's procedures or "
    'proper rebreather training.';

/// INT-10. REQUIREMENTS.md, line 11: "with a "Do not show anymore" checkbox". The
/// English label of the box, with its first letter in capital.
const String requiredDoNotShowLabel = 'Do not show anymore';

/// INT-11. REQUIREMENTS.md, line 11: "an "Accept" button blocks the application
/// until it is accepted".
const String requiredAcceptLabel = 'Accept';

/// A store in which the diver ticked "Do not show anymore" when accepting
/// the present text of the disclaimer.
InMemorySettingsStore storeWithDisclaimerSkipped() => InMemorySettingsStore({
  SettingKey.disclaimerDoNotShowForVersion: disclaimerTextVersion,
});

/// Starts the application on [store], as a new start: whatever was pumped
/// before is removed first, so that every provider is created again and
/// reads the store again. Waits until the setting is read.
Future<void> startApp(
  WidgetTester tester,
  SettingsStore store, {
  AppLog? log,
  Locale? locale,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UniversalCcrChecklistApp(
      settings: store,
      log: log ?? RecordingLog(),
      locale: locale,
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps "Accept", scrolling to it first, and waits for the screen to change.
Future<void> tapAccept(WidgetTester tester, {String label = 'Accept'}) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// Ticks or unticks the "Do not show anymore" box, scrolling to it first.
Future<void> tapDoNotShow(WidgetTester tester) async {
  final box = find.byType(CheckboxListTile);
  await tester.ensureVisible(box);
  await tester.pumpAndSettle();
  await tester.tap(box);
  await tester.pumpAndSettle();
}
