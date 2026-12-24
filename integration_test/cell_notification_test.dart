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

// The device test of the gate of milestone M4 (docs/step-7/gates.md: "Device:
// integration_test/cell_notification_test.dart finds the notification
// pending after a start and after a restart of the device"; decision D59
// (h), (i): with notifications allowed). It takes the place of the probe of
// wave 1 and runs the APPLICATION: startApplication, its one scheduler of
// the cell reminders, real rows of the database (the number of a reminder
// is the number of its row), and the notifications of the phone.
//
// REQUIREMENTS.md, "Cell management": "The notification is sent once per
// cell and per limit, when the month before the limit starts." The test
// types no day, no month and no limit: the day of a reminder is read from
// its row and compared with what the rules give (`ageLimitDates` on the
// cell types as they apply now), and the words with the translation files.
// TEST FIXTURES, INVENTED: the names of the units, the delays of the waits.
//
// The phases are chosen by --dart-define=CELL_REMINDER_PHASE=<phase>; the
// sequence of a device run is in docs/step-7/reviews/m4/wave-4-map.md,
// section D.2 and D.3, and in the report of task J. Each phase prints ONE
// line that starts with "CELL REMINDER GATE:".
//
// - No phase (tools/check.sh, on the Linux target): the whole sequence
//   in temporary folders, on FakeNotifications, as three starts of the
//   application on one phone: without the permission, nothing pending and
//   the reminder waits for it; with it, the reminder pending under the
//   number of its row, and a second one, of the phase "soon", pending for
//   tomorrow; before the next start the fake is emptied (it keeps what it
//   was given across the starts, so it could not show a reminder that is
//   not set again: decision D62 (g)), and that start sets it again under
//   the same number; then the deletion of the unit takes it off the phone.
//   A launch that fails stops what it started.
// - On a device, through the plugin, in the folders of the installed
//   application (run with --no-uninstall between phases):
//   - without-permission: a unit and a galvanic cell installed today;
//     nothing pending, nothing scheduled, the report waits for the
//     permission;
//   - start (after `adb shell pm grant <package>
//     android.permission.POST_NOTIFICATIONS`): the reminder is pending under
//     the number of its row, on the day of the rules, opening its unit, in
//     the words of the language shown;
//   - after-restart (after `adb reboot`): the pending list read BEFORE the
//     application starts holds that number; then the application starts and
//     schedules it again under the same number; then the unit is deleted
//     through the deletions of the application, and the number leaves the
//     phone;
//   - soon: a second unit whose cell is installed so that the first day of
//     the time before its limit is TOMORROW (searched with the rules): its
//     alarm rings tomorrow at the time of the reminders;
//   - observe: prints what is in the shade (`active()`) before the
//     application starts, then the report of its first pass, then the shade
//     again; asserts nothing (decision D45 (p): the two sequences of
//     docs/step-7/cell-reminders.md, section 6, point 5, are observed).
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart'
    show Locale, Localizations, Navigator, SizedBox;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart'
    show runCellOf;
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shared_preferences_settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminders.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart'
    show levelWord;

/// The phase of a device run; empty for the whole sequence on the fake.
const String _phase = String.fromEnvironment('CELL_REMINDER_PHASE');

/// The phases of a device run.
const List<String> _devicePhases = [
  'without-permission',
  'start',
  'after-restart',
  'soon',
  'observe',
];

/// TEST FIXTURE: the name of the unit of the gate, and of the unit of the
/// phase "soon".
const String _gateUnit = 'Gate unit';
const String _soonUnit = 'Gate unit soon';

/// TEST FIXTURE: how long a wait lasts before the test fails.
const Duration _patience = Duration(seconds: 60);

/// The same phone in the next process: every call goes to [inner], and the
/// touches are those of a new process (`Notifications.touches` takes one
/// listener per process).
final class _NextProcess implements Notifications {
  _NextProcess(this.inner);

  final Notifications inner;

  @override
  Future<void> start() => inner.start();
  // The inner phone is already started, by the process before: this start
  // sets nothing again, and every alert is set again when it is asked.
  @override
  Future<List<ExactAlarmSetAgain>> setAgainAtStart() async => const [];
  @override
  Future<bool> isPermitted() => inner.isPermitted();
  @override
  Future<bool> askPermission() => inner.askPermission();
  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) =>
      inner.schedule(notification);
  @override
  Future<ShowOutcome> show(NotificationContent content) => inner.show(content);
  @override
  Future<void> cancel(NotificationKey key) => inner.cancel(key);
  @override
  Future<void> cancelAll() => inner.cancelAll();
  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) => inner.scheduleExact(content, instant);
  @override
  Future<bool> canScheduleExact() => inner.canScheduleExact();
  @override
  Future<void> openExactAlarmSettings() => inner.openExactAlarmSettings();
  @override
  Future<List<PendingNotification>> pending() => inner.pending();
  @override
  Future<List<ShadeNotification>> active() => inner.active();
  @override
  Future<void> openSettings() => inner.openSettings();
  @override
  Stream<NotificationTouch> get touches =>
      const Stream<NotificationTouch>.empty();
}

/// TEST FIXTURE: folders given by the test (the run on the fake).
final class _Folders implements DatabaseLocation {
  _Folders(this.root);

  final Directory root;

  @override
  Future<DatabaseFolders> find() async => DatabaseFolders(
    data: Directory('${root.path}/data'),
    temporary: Directory('${root.path}/cache'),
  );
}

/// TEST FIXTURE: a log directory given by the test (the run on the fake).
final class _Logs implements LogDirectory {
  _Logs(this.directory);

  final Directory directory;

  @override
  Future<Directory> find() async => directory;
}

/// Where a start keeps its data: the folders of the installed application
/// on a device, or those of the test.
final class _Place {
  _Place.device()
    : location = const ApplicationSupportDatabaseLocation(),
      logs = const ApplicationSupportLogDirectory(),
      settings = SharedPreferencesSettingsStore();

  _Place.temporary(Directory root)
    : location = _Folders(root),
      logs = _Logs(Directory('${root.path}/logs')),
      settings = InMemorySettingsStore();

  final DatabaseLocation location;
  final LogDirectory logs;
  final SettingsStore settings;
}

/// One start of the application, with the reports of its passes.
final class _Run {
  _Run._(this.tester, this.started, this.phone);

  /// Starts the application on [place] and [phone], and waits for the
  /// report of its first pass.
  static Future<_Run> launch(
    WidgetTester tester,
    _Place place,
    Notifications phone,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final started = startApplication(
      logDirectory: place.logs,
      settings: place.settings,
      databaseLocation: place.location,
      notifications: phone,
    );
    final run = _Run._(tester, started, phone);
    run._listening = started.reminders.reports.listen(run.reports.add);
    try {
      await started.ready;
      await run.until('the first pass', () async => run.reports.isNotEmpty);
    } on Object {
      // A failed launch stops what it started (decision D62 (g)): the caller
      // gets no run to stop. What the stop throws is printed; the failure
      // of the launch is the one reported.
      try {
        await run.stop();
      } on Object catch (e) {
        debugPrint(
          'CELL REMINDER GATE: the stop after a failed launch failed: $e',
        );
      }
      rethrow;
    }
    return run;
  }

  final WidgetTester tester;
  final StartedApplication started;
  final Notifications phone;
  final List<CellReminderReport> reports = [];
  StreamSubscription<CellReminderReport>? _listening;

  Future<db.LocalDatabase> get database async =>
      (await started.data.open()).database;

  /// Lets frames and real time pass until [holds], or fails after
  /// [_patience] with [what].
  Future<void> until(String what, Future<bool> Function() holds) async {
    final end = DateTime.now().add(_patience);
    while (DateTime.now().isBefore(end)) {
      await tester.pump();
      if (await holds()) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('waited $_patience for $what');
  }

  /// The language of the words of the reminders: the one shown.
  AppLocalizations get texts => lookupAppLocalizations(
    Locale(
      Localizations.localeOf(
        tester.element(find.byType(Navigator, skipOffstage: false).first),
      ).languageCode,
    ),
  );

  /// The unit named [name] with its cell at position 1, or null.
  Future<({int unit, int cell})?> unitNamed(String name) async {
    final units = await started.data.units();
    for (final u in await units.currentUnits()) {
      if (u.name != name) continue;
      final cells = await (await database).cellsOf(u.id);
      return (unit: u.id, cell: cells.singleWhere((c) => c.position == 1).id);
    }
    return null;
  }

  /// A unit named [name] of a shipped model that has a checklist, with a
  /// galvanic cell of the shipped cell types at position 1, installed on
  /// [installed]; then waits for the pass that the writes bring.
  Future<({int unit, int cell})> add(
    String name,
    CalendarDate installed,
  ) async {
    final passes = reports.length;
    final units = await started.data.units();
    final model = (await (await started.data.catalogue()).shippedModels())
        .firstWhere(
          (m) =>
              m.cellsByDefault != null &&
              m.lists.any((l) => l.kind.valueOrNull == ListKind.checklist),
        );
    final unit = await units.addUnit(
      modelId: model.modelId!,
      name: name,
      cellCount: model.cellsByDefault!,
    );
    final galvanic = (await units.cellTypesOffered()).firstWhere(
      (t) => t.kind.valueOrNull == CellKind.galvanic,
    );
    final cell = await units.addCell(
      db.NewCell(
        unitId: unit,
        cellTypeId: galvanic.id,
        position: 1,
        installationDate: installed,
      ),
    );
    await until('the pass after the writes', () async {
      if (reports.length <= passes) return false;
      // The last write is followed by a pass that saw the cell.
      return started.reminders.lastReport!.permitted
          ? (await rowOf(cell)) != null
          : started.reminders.lastReport!.waitingForPermission > 0;
    });
    return (unit: unit, cell: cell);
  }

  /// The age limit from installation of the cell [cellId], as the rules
  /// give it now (the scheduler calls the same function).
  Future<({String levelKey, AgeDated dates})> limitOf(int cellId) async {
    final o = await started.data.open();
    final row = (await o.database.cell(cellId))!;
    final unit = (await o.database.unit(row.unitId))!;
    final types = {for (final t in await o.database.cellTypes()) t.id: t};
    final limit = ageLimitDates(
      runCellOf(row),
      types[row.cellTypeId]!.typeKey,
      await o.currentCellTypes.asTheyApplyNow(),
      hardwareOptions: unit.hardwareOptions,
    ).limits.singleWhere((l) => l.quantity == Quantity.ageFromInstallation);
    return (levelKey: limit.levelKey, dates: limit.schedule as AgeDated);
  }

  /// The remembered reminder of the age limit from installation of the
  /// cell [cellId], or null.
  Future<db.CellNotification?> rowOf(int cellId) async {
    final levelKey = (await limitOf(cellId)).levelKey;
    for (final r in await (await database).cellNotifications()) {
      if (r.cellId == cellId && r.levelKey == levelKey) return r;
    }
    return null;
  }

  /// The keys of the rows that the phone lists as pending.
  Future<List<int>> pendingRowKeys() async => [
    for (final p in await phone.pending())
      if (p.key.isRow) p.key.value,
  ];

  /// Asserts that the reminder of [ids] is pending under the number of its
  /// row, on the first day of the time before its limit as the rules give
  /// it, opening its unit, in the words of the language shown; gives the
  /// row.
  Future<db.CellNotification> expectPending(
    ({int unit, int cell}) ids,
    String unitName,
  ) async {
    final row = (await rowOf(ids.cell))!;
    expect(row.state, db.NotificationState.scheduled);
    final limit = await limitOf(ids.cell);
    expect(row.nearingStart, (limit.dates.nearingFrom! as AgeDayGiven).day);
    final pending = [
      for (final p in await phone.pending())
        if (p.key.value == row.id) p,
    ];
    expect(pending, hasLength(1), reason: 'the number ${row.id} is pending');
    expect(pending.single.opens, 'unit/${ids.unit}');
    expect(pending.single.title, texts.reminderTitle(unitName, 1));
    expect(pending.single.body, _body(texts, limit.dates));
    return row;
  }

  /// Prints the one line of the phase.
  Future<void> say(String phase, db.CellNotification? row) async {
    final zone = phone is PluginNotifications
        ? await (phone as PluginNotifications).timeZoneName()
        : 'none (fake)';
    final day = row?.nearingStart;
    final moment = day == null
        ? null
        : DateTime(
            day.year,
            day.month,
            day.day,
            cellReminderTime.hour,
            cellReminderTime.minute,
          );
    debugPrint(
      'CELL REMINDER GATE: phase $phase, key ${row?.id}, row state '
      '${row?.state.name}, day $day $cellReminderTime in zone $zone, epoch ms '
      '${moment?.millisecondsSinceEpoch}, permitted '
      '${await phone.isPermitted()}, report ${started.reminders.lastReport}, '
      'active ${await phone.active()}',
    );
  }

  /// Ends the start: the passes, then the data.
  Future<void> stop() async {
    await _listening?.cancel();
    await started.reminders.stop();
    await tester.pumpWidget(const SizedBox.shrink());
    await started.data.close();
    ErrorHandlers.installed?.restore();
  }
}

/// The words of the reminder of [dates] in [t], as the translation files
/// give them for a cell nearing its age limit from its installation.
String _body(AppLocalizations t, AgeDated dates) {
  final level = dates.nearingLevel! as AgeWarningLevel;
  final reached = dates.reachedFrom;
  final sentence = reached is AgeDayGiven && reached.day != null
      ? t.reminderNearingInstallation(reached.day!.format())
      : t.reminderNearingInstallationNoDate;
  final text = dates.editedByUser ? t.reminderEditedLine(sentence) : sentence;
  return level.mayBeHigher.isEmpty
      ? t.warningLine(levelWord(t, level.level), text)
      : t.warningAtLeastLine(levelWord(t, level.level), text);
}

CalendarDate _today() => CalendarDate.fromDateTime(DateTime.now());

CalendarDate _plusDays(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + days));

/// Without the permission: nothing pending, no row scheduled, and the
/// report waits for the permission (decision D43 (w)).
Future<({int unit, int cell})> _withoutPermission(_Run run) async {
  final ids =
      await run.unitNamed(_gateUnit) ?? await run.add(_gateUnit, _today());
  final report = run.started.reminders.lastReport!;
  expect(report.permitted, isFalse);
  expect(report.waitingForPermission, greaterThanOrEqualTo(1));
  expect(report.wantsPermission, isTrue);
  expect(await run.pendingRowKeys(), isEmpty);
  expect(
    (await (await run.database).cellNotifications()).where(
      (r) => r.state == db.NotificationState.scheduled,
    ),
    isEmpty,
  );
  await run.say('without-permission', null);
  return ids;
}

/// With the permission: the reminder pending under the number of its row.
Future<db.CellNotification> _start(_Run run) async {
  final ids =
      await run.unitNamed(_gateUnit) ?? await run.add(_gateUnit, _today());
  final report = run.started.reminders.lastReport!;
  expect(report.permitted, isTrue);
  expect(report.shownAtOnce, 0);
  final row = await run.expectPending(ids, _gateUnit);
  await run.say('start', row);
  return row;
}

/// After a restart: [before] (the pending list read before the application
/// started) holds the number; the first pass schedules it again under the
/// same number; then the deletion of the unit takes it off the phone.
Future<void> _afterRestart(_Run run, List<int> before) async {
  final ids = (await run.unitNamed(_gateUnit))!;
  final row = (await run.rowOf(ids.cell))!;
  expect(before, contains(row.id), reason: 'pending before the start');
  final report = run.started.reminders.lastReport!;
  expect(report.permitted, isTrue);
  expect(report.scheduled, greaterThanOrEqualTo(1));
  expect(report.markedShown, 0);
  expect(report.shownAtOnce, 0);
  final again = await run.expectPending(ids, _gateUnit);
  expect(again.id, row.id);
  await run.say('after-restart', again);
  await run.started.reminders.deleteUnit(ids.unit);
  expect(await run.pendingRowKeys(), isNot(contains(row.id)));
  debugPrint(
    'CELL REMINDER GATE: phase after-restart, unit deleted, key ${row.id} '
    'pending ${(await run.pendingRowKeys()).contains(row.id)}',
  );
}

/// The installation date whose first day of the time before the limit
/// from installation is TOMORROW, searched with the rules on the cell types
/// as they apply now; null when no day near the first guess gives it.
Future<CalendarDate?> _installedForTomorrow(_Run run, int cellId) async {
  final o = await run.started.data.open();
  final row = (await o.database.cell(cellId))!;
  final types = {for (final t in await o.database.cellTypes()) t.id: t};
  final file = await o.currentCellTypes.asTheyApplyNow();
  CalendarDate? nearing(CalendarDate installed) {
    final limit = ageLimitDates(
      RunCell(cellId: 0, position: 1, installationDate: installed),
      types[row.cellTypeId]!.typeKey,
      file,
    ).limits.singleWhere((l) => l.quantity == Quantity.ageFromInstallation);
    final from = (limit.schedule as AgeDated).nearingFrom;
    return from is AgeDayGiven ? from.day : null;
  }

  final today = _today();
  final tomorrow = _plusDays(today, 1);
  final first = nearing(today)!;
  final shift = DateTime(
    first.year,
    first.month,
    first.day,
  ).difference(DateTime(today.year, today.month, today.day)).inDays;
  final guess = _plusDays(tomorrow, -shift);
  // TEST FIXTURE: how far around the guess the search goes (the months of
  // a limit are not all of the same length).
  for (var step = 0; step <= 4; step++) {
    for (final d in {_plusDays(guess, step), _plusDays(guess, -step)}) {
      if (nearing(d) == tomorrow) return d;
    }
  }
  return null;
}

/// A cell whose reminder rings tomorrow.
Future<void> _soon(_Run run) async {
  final gate =
      await run.unitNamed(_gateUnit) ?? await run.add(_gateUnit, _today());
  final installed = await _installedForTomorrow(run, gate.cell);
  expect(installed, isNotNull, reason: 'a date whose reminder is tomorrow');
  final ids =
      await run.unitNamed(_soonUnit) ?? await run.add(_soonUnit, installed!);
  final row = await run.expectPending(ids, _soonUnit);
  expect(row.nearingStart, _plusDays(_today(), 1));
  await run.say('soon', row);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  if (_phase.isEmpty) {
    testWidgets('on the fake phone, three starts of the application: without '
        'the permission nothing is pending and the reminder waits for it; '
        'with it, the reminder is pending under the number of its row, on '
        'the day of the rules; at the next start still pending under the '
        'same number; the deletion of its unit takes it off the phone', (
      tester,
    ) async {
      final root = Directory.systemTemp.createTempSync('cell_reminder_gate');
      final place = _Place.temporary(root);
      final phone = FakeNotifications();
      _Run? run;
      try {
        run = await _Run.launch(tester, place, _NextProcess(phone));
        await _withoutPermission(run);
        // Stopped once: a launch that fails next leaves nothing to stop.
        await run.stop();
        run = null;

        phone.permitted = true;
        run = await _Run.launch(tester, place, _NextProcess(phone));
        final row = await _start(run);
        // The search of the phase "soon" with the rules, and its reminder
        // pending for tomorrow.
        await _soon(run);
        await run.stop();
        run = null;

        await phone.start();
        final before = [
          for (final p in await phone.pending())
            if (p.key.isRow) p.key.value,
        ];
        expect(before, contains(row.id));
        // The fake keeps what it was given across the starts: emptied here,
        // so that what is pending after the next start can only be what
        // that start set again (decision D62 (g): on the Linux target this
        // test could not see a reminder that is not set again).
        await phone.cancelAll();
        expect(await phone.pending(), isEmpty);
        run = await _Run.launch(tester, place, _NextProcess(phone));
        await _afterRestart(run, before);
        await run.stop();
        run = null;
      } finally {
        await run?.stop();
        root.deleteSync(recursive: true);
      }
    });
    return;
  }

  testWidgets('phase $_phase of the device run, on the phone and in the '
      'folders of the installed application', (tester) async {
    expect(_devicePhases, contains(_phase));
    expect(defaultTargetPlatform, TargetPlatform.android);
    final phone = notificationsOfThisPlatform();
    expect(phone, isA<PluginNotifications>());
    await phone.start();
    final before = [
      for (final p in await phone.pending())
        if (p.key.isRow) p.key.value,
    ];
    final shadeBefore = await phone.active();
    debugPrint(
      'CELL REMINDER GATE: phase $_phase, before the start: pending '
      '$before, active $shadeBefore',
    );
    final run = await _Run.launch(tester, _Place.device(), phone);
    try {
      switch (_phase) {
        case 'without-permission':
          await _withoutPermission(run);
        case 'start':
          await _start(run);
        case 'after-restart':
          await _afterRestart(run, before);
        case 'soon':
          await _soon(run);
        case 'observe':
          final gate =
              await run.unitNamed(_soonUnit) ?? await run.unitNamed(_gateUnit);
          await run.say(
            'observe',
            gate == null ? null : await run.rowOf(gate.cell),
          );
      }
    } finally {
      await run.stop();
    }
  });
}
