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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show DiverSettingsRepository;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart'
    show LevelEditor;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart'
    show RunsRepository;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show UnitsRepository;
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';

import 'fake_repositories.dart';
import 'fake_runs_repository.dart';

export 'package:universal_ccr_checklist/data/settings/settings_store.dart'
    show InMemorySettingsStore;

export 'fake_repositories.dart';

/// Test fixture: one entry received by [RecordingLog].
class RecordedEntry {
  /// Creates an entry.
  RecordedEntry(this.level, this.message, this.error, {this.fields = const []});

  /// Its level.
  final LogLevel level;

  /// Its message.
  final String message;

  /// Its error, if any.
  final Object? error;

  /// Its fields.
  final List<LogField> fields;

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
    entries.add(RecordedEntry(level, message, error, fields: fields));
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

/// Test fixture: a catalogue held in memory, INVENTED.
class FixedCatalogue implements CatalogueRepository {
  /// The catalogue of [models]; the "About" tab of a list is [abouts] when
  /// it holds the list, else [inventedAboutOf] the list in [models]; the
  /// reminder lists of a unit are [remindersOfUnit] by unit (none by
  /// default), and those after the completion of a run [remindersAfter] by
  /// run (none by default).
  FixedCatalogue(
    this.models, {
    this.abouts = const {},
    this.remindersOfUnit = const {},
    this.remindersAfter = const {},
  });

  /// What it gives.
  final List<CatalogueModel> models;

  /// The "About" tabs it gives, by stored definition.
  final Map<int, ListAbout> abouts;

  /// The reminder lists it gives to a unit, by unit.
  final Map<int, List<ReminderList>> remindersOfUnit;

  /// The reminder lists it gives after the completion of a run, by run.
  final Map<int, List<ReminderList>> remindersAfter;

  @override
  Future<List<CatalogueModel>> shippedModels() async => models;

  @override
  Future<ListAbout?> about(int definitionId) async {
    final given = abouts[definitionId];
    if (given != null) return given;
    for (final model in models) {
      for (final list in model.lists) {
        if (list.definitionId == definitionId) {
          return inventedAboutOf(model, list);
        }
      }
    }
    return null;
  }

  @override
  Future<List<ReminderList>?> reminderListsOfUnit(int unitId) async =>
      remindersOfUnit[unitId] ?? const [];

  @override
  Future<ReminderList?> reminderListOfUnit(
    int definitionId,
    int unitId,
  ) async =>
      (await reminderListsOfUnit(unitId))
          ?.where((l) => l.definitionId == definitionId)
          .firstOrNull;

  @override
  Future<List<ReminderList>> remindersAfterCompletion(int runId) async =>
      remindersAfter[runId] ?? const [];
}

/// TEST FIXTURE: an INVENTED version of a list, which no shipped file gives
/// and no other number of the cases is, so that a test of every screen can
/// look for it (test/ui/about/version_only_on_about_test.dart).
const int inventedListVersion = 90417;

/// TEST FIXTURE: the "About" tab of [list] of [model] that [FixedCatalogue]
/// gives when it holds none: [inventedListVersion], one INVENTED document
/// with an INVENTED revision.
ListAbout inventedAboutOf(CatalogueModel model, CatalogueList list) =>
    ListAbout(
      definitionId: list.definitionId,
      listKey: list.listKey,
      title: list.title,
      kind: list.kind,
      defaultLanguage: model.defaultLanguage,
      showsDraftNotice: model.showsDraftNotice,
      version: inventedListVersion,
      sources: [
        SourceDocument(
          key: 'INVENTED',
          document: Known(LocalizedText({'en': 'Invented manual'})),
          revision: Known(LocalizedText({'en': 'Invented revision 3'})),
        ),
      ],
    );

/// Test fixture: the data of the application, in memory: [catalogue] and
/// the diver's data ([units], [diverSettings], [levelEditor], empty fakes by
/// default), or a failure of every call when [failure] is given (an
/// `ApplicationDataException` is the data that cannot be opened).
class FixedApplicationData implements ApplicationData, DiverData {
  /// Data that gives [catalogue] and the diver's data, or fails with
  /// [failure].
  FixedApplicationData({
    CatalogueRepository? catalogue,
    FakeUnitsRepository? units,
    FakeDiverSettingsRepository? diverSettings,
    FakeLevelEditor? levelEditor,
    FakeRunsRepository? runs,
    this.failure,
  }) : catalogue_ = catalogue ?? FixedCatalogue(inventedCatalogue()),
       runs_ = runs ?? FakeRunsRepository(),
       units_ = units ?? FakeUnitsRepository(),
       diverSettings_ = diverSettings ?? FakeDiverSettingsRepository(),
       levelEditor_ = levelEditor ?? FakeLevelEditor();

  /// The catalogue it gives.
  final CatalogueRepository catalogue_;

  /// The units and the cells it gives.
  final FakeUnitsRepository units_;

  /// The settings of the diver's data it gives.
  final FakeDiverSettingsRepository diverSettings_;

  /// The editor of the levels it gives.
  final FakeLevelEditor levelEditor_;

  /// The runs it gives (an empty fake by default).
  final FakeRunsRepository runs_;

  /// The failure it throws, if any.
  Object? failure;

  Future<void> _check() async {
    final f = failure;
    if (f != null) throw f;
  }

  @override
  Future<CatalogueRepository> catalogue() async {
    await _check();
    return catalogue_;
  }

  @override
  Future<UnitsRepository> units() async {
    await _check();
    return units_;
  }

  @override
  Future<DiverSettingsRepository> diverSettings() async {
    await _check();
    return diverSettings_;
  }

  @override
  Future<LevelEditor> levelEditor() async {
    await _check();
    return levelEditor_;
  }

  @override
  Future<RunsRepository> runs() async {
    await _check();
    return runs_;
  }
}

/// Test fixture: an invented model whose sheet is a draft, with a checklist,
/// a reminder and a list whose title and kind are undecided; and an invented
/// sealed model. INVENTED names and titles.
List<CatalogueModel> inventedCatalogue() => [
  CatalogueModel(
    modelKey: 'invented-draft',
    name: Known(LocalizedText({'en': 'Invented draft rebreather'})),
    defaultLanguage: 'en',
    sheet: SheetStatus.draft,
    showsDraftNotice: true,
    lists: [
      CatalogueList(
        definitionId: 1,
        listKey: 'invented-draft.L1',
        title: Known(
          LocalizedText({'en': 'Invented checklist', 'fr': 'Liste inventée'}),
        ),
        kind: const Known(ListKind.checklist),
      ),
      CatalogueList(
        definitionId: 2,
        listKey: 'invented-draft.L2',
        title: Known(LocalizedText({'en': 'Invented reminder'})),
        kind: const Known(ListKind.reminder),
      ),
      const CatalogueList(
        definitionId: 3,
        listKey: 'invented-draft.L3',
        title: Undecided('invented-draft.Q1'),
        kind: Undecided('invented-draft.Q1'),
      ),
    ],
  ),
  CatalogueModel(
    modelKey: 'invented-sealed',
    name: const Undecided('invented-sealed.Q1'),
    defaultLanguage: 'en',
    sheet: SheetStatus.sealed,
    showsDraftNotice: false,
    lists: [
      CatalogueList(
        definitionId: 4,
        listKey: 'invented-sealed.L1',
        title: Known(LocalizedText({'en': 'Invented sealed checklist'})),
        kind: const Known(ListKind.checklist),
      ),
    ],
  ),
];

/// Test fixture: the reminders of the age of the cells as a screen reaches
/// them (`CellReminders`), played by the test: [status] is set by the
/// test, every call is written down in [calls] (`run <language>`,
/// `askPermission`, `openSystemSettings`), and [touch] gives a unit to
/// [unitsTouched]. [onAskPermission] runs inside [askPermission], before it
/// ends (a test sets the status the phone would give).
class FakeCellReminders implements CellReminders {
  /// Reminders whose status starts as [initial].
  FakeCellReminders({ReminderStatus initial = ReminderStatus.unknown})
    : statusNotifier = ValueNotifier(initial);

  /// The status, set by the test.
  final ValueNotifier<ReminderStatus> statusNotifier;

  /// Every call, in order.
  final List<String> calls = [];

  /// Runs inside [askPermission], before it ends.
  Future<void> Function()? onAskPermission;

  final StreamController<int> _touched = StreamController<int>.broadcast();

  /// The touches that came while no one listened, kept for the next
  /// listener, as the interface says.
  final List<int> _unheard = [];

  /// The languages of the passes asked, in order.
  List<String> get runs => [
    for (final c in calls)
      if (c.startsWith('run ')) c.substring('run '.length),
  ];

  /// The diver touches a notification of the unit [unitId]. With no
  /// listener, the touch is kept for the next one (the touch that launched
  /// the application, before the runner of the frame listens).
  void touch(int unitId) {
    if (_touched.hasListener) {
      _touched.add(unitId);
    } else {
      _unheard.add(unitId);
    }
  }

  @override
  ValueListenable<ReminderStatus> get status => statusNotifier;

  @override
  Future<void> run(Locale shown) async =>
      calls.add('run ${shown.languageCode}');

  @override
  Future<void> askPermission() async {
    calls.add('askPermission');
    await onAskPermission?.call();
  }

  /// What [openSystemSettings] answers: whether the phone was asked without
  /// a failure (decision D78 (d)). Set by the test.
  bool settingsOpen = true;

  @override
  Future<bool> openSystemSettings() async {
    calls.add('openSystemSettings');
    return settingsOpen;
  }

  @override
  Stream<int> get unitsTouched {
    late final StreamController<int> out;
    StreamSubscription<int>? inner;
    out = StreamController<int>(
      onListen: () {
        _unheard.forEach(out.add);
        _unheard.clear();
        inner = _touched.stream.listen(out.add);
      },
      onCancel: () => inner?.cancel(),
    );
    return out.stream;
  }
}

/// Starts the application on [store], as a new start: whatever was pumped
/// before is removed first, so that every provider is created again and
/// reads the store again. Waits until the setting is read. The data of the
/// application is [data], the invented catalogue in memory and no unit by
/// default; the day of the screens is that of [clock] when it is given.
/// With [settle] false, frames are pumped for half a second instead of
/// settled: for a screen whose spinner turns for ever. [reminders] are the
/// reminders of the age of the cells that the screens get (a
/// [FakeCellReminders]); `NoCellReminders` when null. [timerAlerts] and
/// [timerAlertTouches] are the alerts of the end of a timer and the touches
/// on them that the screens get; `NoTimerAlerts` and `NoTimerAlertTouches`
/// when null.
Future<void> startApp(
  WidgetTester tester,
  SettingsStore store, {
  AppLog? log,
  Locale? locale,
  ApplicationData? data,
  DateTime Function()? clock,
  bool settle = true,
  CellReminders? reminders,
  TimerAlerts? timerAlerts,
  TimerAlertTouches? timerAlertTouches,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UniversalCcrChecklistApp(
      settings: store,
      data: data ?? FixedApplicationData(),
      log: log ?? RecordingLog(),
      locale: locale,
      clock: clock,
      reminders: reminders,
      timerAlerts: timerAlerts,
      timerAlertTouches: timerAlertTouches,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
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
