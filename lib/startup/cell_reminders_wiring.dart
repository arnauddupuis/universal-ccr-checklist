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
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../core/log/app_log.dart';
import '../data/db/local_database.dart' show DataChange;
import '../l10n/app_localizations.dart';
import '../platform/notifications/notifications.dart';
import '../reminders/cell_reminders.dart';
import '../ui/common/cell_reminders.dart';
import '../ui/common/diver_deletions.dart';
import 'application_data.dart';
import 'cell_reminder_texts.dart';

/// The reminders of the age of the cells, wired into the application by the
/// start-up (decisions D45 (s), D53 (d), D55 (a) to (c), D59): the ONE
/// [CellReminderScheduler] of the process, over the opened data, our
/// [Notifications] and the texts of the language shown, and the two
/// interfaces of the frame that reach it, [CellReminders] and
/// [DiverDeletions]. `startApplication` builds one and hands it to
/// `UniversalCcrChecklistApp` as both; the screens never see this class
/// (the wall: no screen imports a file of lib/startup but
/// application_data.dart).
///
/// - The scheduler is built once, the first time the data is open; no
///   `BuildContext` is captured: the texts are those of the language that
///   the runner of the frame last gave to [run] (decision D45 (s)).
/// - The passes: [run], [askPermission], and, from the start of the first
///   pass (before it reads the data, and whether it succeeds or fails),
///   each change of the data that concerns the reminders
///   (`concernsCellReminders` of the change signal of the database).
/// - The deletions of a unit and of a cell go THROUGH the scheduler
///   (decisions D45 (o), D55 (b)), with [runDeletion]: an error of the phone
///   once the deletion is kept is logged once, by its type, and the call
///   returns normally (decision D51 (k)).
/// - The log gets failures only, by type, with fixed sentences, and no line
///   per pass (decision D59 (g)). A failure to open the data is not logged
///   again here: the data logs it once, with its stage.
/// - [reports] and [lastReport] give the report of each pass to the code
///   that is not a screen (the integration test of the gate of M4). [stop]
///   ends the following of the data and waits for the pass in progress: a
///   test calls it before it closes the data.
final class StartedCellReminders implements CellReminders, DiverDeletions {
  /// The reminders over [_data], reaching the phone by [_notifications] and
  /// logging to [_log]. [_now] is the clock of the scheduler (tests). Does no
  /// I/O: the data is opened by the first pass or deletion.
  ///
  /// [_unitTouches] are the touches that open a unit: in the application,
  /// those that the ONE dispatcher of the touches of the start-up routes to
  /// the reminders (`NotificationTouchRoutes.unitTouches`, decision D62 (e));
  /// when null (a test of the reminders alone), the touches of
  /// [_notifications] themselves, which then have no other listener.
  StartedCellReminders({
    required this._data,
    required this._notifications,
    required this._log,
    this._now,
    this._unitTouches,
  });

  /// The fixed sentence of a pass that failed.
  static const String passFailed = 'A pass of the cell reminders failed';

  /// The fixed sentence of an error of the phone after a deletion was kept.
  static const String unitDeletedNotCancelled =
      'A unit was deleted; the phone failed to cancel its reminders';

  /// The fixed sentence of an error of the phone after a deletion was kept.
  static const String cellDeletedNotCancelled =
      'A cell was deleted; the phone failed to cancel its reminders';

  /// The fixed sentence of a change signal of the data that failed.
  static const String changesFailed =
      'The change signal of the data failed; the cell reminders follow it '
      'again at the next pass';

  /// The fixed sentence of a request of the permission that failed.
  static const String permissionFailed =
      'The permission for the notifications could not be asked';

  /// The fixed sentence of the settings of the phone that failed to open.
  static const String settingsFailed =
      'The settings of the notifications could not be opened';

  final DatabaseApplicationData _data;
  final Notifications _notifications;
  final AppLog _log;
  final DateTime Function()? _now;
  final Stream<NotificationTouch>? _unitTouches;

  /// The language of the reminders: the one last given to [run].
  Locale? _shown;

  late final Future<CellReminderScheduler> _scheduler = _data.open().then(
    (opened) => CellReminderScheduler(
      database: opened.database,
      cellTypes: opened.currentCellTypes,
      notifications: _notifications,
      texts: () => CellReminderTextsOf(lookupAppLocalizations(_language())),
      now: _now,
    ),
  );

  final ValueNotifier<ReminderStatus> _status = ValueNotifier(
    ReminderStatus.unknown,
  );
  final StreamController<CellReminderReport> _reports =
      StreamController.broadcast();
  final StreamController<int> _touched = StreamController.broadcast();
  final List<int> _touchedUnheard = [];
  StreamSubscription<NotificationTouch>? _touches;
  StreamSubscription<DataChange>? _following;
  final Set<Future<void>> _inProgress = {};
  bool _stopped = false;
  CellReminderReport? _lastReport;

  /// The report of each pass that ended, as it ends.
  Stream<CellReminderReport> get reports => _reports.stream;

  /// The report of the last pass that ended, or null.
  CellReminderReport? get lastReport => _lastReport;

  @override
  ValueListenable<ReminderStatus> get status => _status;

  @override
  Stream<int> get unitsTouched {
    late final StreamController<int> out;
    StreamSubscription<int>? inner;
    out = StreamController<int>(
      onListen: () {
        for (final unit in _touchedUnheard) {
          out.add(unit);
        }
        _touchedUnheard.clear();
        inner = _touched.stream.listen(out.add);
      },
      onCancel: () => inner?.cancel(),
    );
    return out.stream;
  }

  /// The language of the words of a reminder: the one shown, when the
  /// application has its texts; else English (Arnaud's answer to question
  /// U12: "Yes, English is the default.").
  Locale _language() {
    final shown = _shown;
    if (shown != null &&
        AppLocalizations.supportedLocales.any(
          (l) => l.languageCode == shown.languageCode,
        )) {
      return Locale(shown.languageCode);
    }
    return const Locale('en');
  }

  @override
  Future<void> run(Locale shown) {
    _shown = shown;
    return _track(_pass());
  }

  /// Runs one pass in the language of the last [run], so that [status] reads
  /// again what the phone permits; nothing before the first [run] (the
  /// runner of the frame gives the language once the settings are loaded).
  /// For the start-up, when the permission to post notifications was
  /// changed by another way than [askPermission]: from a timed step of a
  /// checklist (decision D78 (e)). Never throws.
  Future<void> readThePermissionAgain() =>
      _shown == null ? Future<void>.value() : _track(_pass());

  @override
  Future<void> askPermission() => _track(() async {
    try {
      await _notifications.start();
      await _notifications.askPermission();
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        permissionFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    await _pass();
  }());

  @override
  Future<bool> openSystemSettings() async {
    try {
      await _notifications.start();
      await _notifications.openSettings();
      return true;
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        settingsFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  @override
  Future<void> deleteUnit(int unitId) => _track(
    runDeletion(
      through: (delete) async => (await _scheduler).deleteUnit(unitId, delete),
      delete: () async => (await _data.units()).deleteUnit(unitId),
      log: _log,
      afterKept: unitDeletedNotCancelled,
    ),
  );

  @override
  Future<void> deleteCell(int cellId) => _track(
    runDeletion(
      through: (delete) async => (await _scheduler).deleteCell(cellId, delete),
      delete: () async => (await _data.units()).deleteCell(cellId),
      log: _log,
      afterKept: cellDeletedNotCancelled,
    ),
  );

  /// Stops following the changes of the data and the touches, and waits
  /// for every pass and deletion in progress; no pass starts after it. A
  /// test calls it before it closes the data. Never throws.
  Future<void> stop() async {
    _stopped = true;
    await _following?.cancel();
    _following = null;
    await _touches?.cancel();
    _touches = null;
    while (_inProgress.isNotEmpty) {
      await Future.wait([
        for (final f in _inProgress.toList())
          f.then<void>((_) {}, onError: (Object _) {}),
      ]);
    }
  }

  Future<void> _track(Future<void> work) {
    _inProgress.add(work);
    work.then<void>(
      (_) => _inProgress.remove(work),
      onError: (Object _) => _inProgress.remove(work),
    );
    return work;
  }

  /// One pass; never throws: a failure is logged by its type.
  Future<void> _pass() async {
    if (_stopped) return;
    try {
      final scheduler = await _scheduler;
      if (_stopped) return;
      _listenToTouches();
      // Followed BEFORE the pass reads the data, and whatever the pass
      // gives: a write while this pass runs, or after a pass that failed,
      // brings its own pass.
      await _follow();
      final report = await scheduler.run();
      _lastReport = report;
      _status.value = ReminderStatus(
        permission: report.permitted
            ? ReminderPermission.permitted
            : ReminderPermission.notPermitted,
        waiting: report.waitingForPermission,
      );
      _reports.add(report);
    } on ApplicationDataException {
      // The data could not be opened: it logged it once, with its stage.
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.error,
        passFailed,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Listens, once, to the touches that open a unit (those the dispatcher
  /// of the start-up routes here, which keeps those that come before; else
  /// `Notifications.touches`, one listener only), before the first pass
  /// starts the phone, so that the touch that started the application is
  /// given first.
  void _listenToTouches() {
    if (_touches != null) return;
    _touches = (_unitTouches ?? _notifications.touches).listen((touch) {
      final unit = unitOpenedBy(touch.opens);
      if (unit == null) return;
      if (_touched.hasListener) {
        _touched.add(unit);
      } else {
        _touchedUnheard.add(unit);
      }
    });
  }

  /// Follows the change signal of the database, from the start of the first
  /// pass whose data opened, before that pass reads the data: a change that
  /// concerns the reminders runs a pass. Called at the start of every pass,
  /// so a signal that failed (logged once, as a warning) or closed (not
  /// logged) is followed again from the start of the next pass.
  Future<void> _follow() async {
    if (_following != null || _stopped) return;
    final opened = await _data.open();
    if (_following != null || _stopped) return;
    _following = opened.database
        .changes()
        .where(concernsCellReminders)
        .listen(
          (_) => unawaited(_track(_pass())),
          onError: (Object error, StackTrace stackTrace) {
            _following = null;
            _log.log(
              LogLevel.warning,
              changesFailed,
              error: error,
              stackTrace: stackTrace,
            );
          },
          onDone: () => _following = null,
          cancelOnError: true,
        );
  }
}
