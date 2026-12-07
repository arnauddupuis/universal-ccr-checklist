/// The scheduler of the reminders of the age of the cells (decision D40
/// (l)): one notification for each installed cell and each age limit, on
/// the day the time before the limit starts, at 09:00 local time, never
/// twice for the same cell, limit and day.
///
/// It reads the data through `LocalDatabase` and `CurrentCellTypes`, the
/// days through `ageLimitDates` of lib/rules, and reaches the phone through
/// our `Notifications` interface. It writes no word that a diver reads:
/// the texts are given from outside ([CellReminderTexts]). What it decides
/// is [planCellReminders]; what calls it, and when, is wave 4
/// (docs/step-7/cell-reminders.md, section 5).
library;

import 'dart:async';

import '../data/db/local_database.dart';
import '../data/format/format_model.dart' show CellTypesFile;
import '../data/repositories/current_cell_types.dart';
import '../data/repositories/run_closer.dart' show runCellOf;
import '../platform/notifications/notifications.dart';
import '../rules/cell_age.dart';
import '../rules/judgement.dart' show Because, NotJudgedReason;
import 'cell_reminder_facts.dart';
import 'cell_reminder_plan.dart';

export 'cell_reminder_facts.dart';

/// What one pass did, and what waits for the diver.
final class CellReminderReport {
  /// The report of a pass.
  const CellReminderReport({
    required this.permitted,
    required this.scheduled,
    required this.shownAtOnce,
    required this.markedShown,
    required this.cancelled,
    required this.leftToThePhone,
    required this.waitingForPermission,
  });

  /// Whether the phone let the application post notifications.
  final bool permitted;

  /// Reminders scheduled, or scheduled again, on a day to come.
  final int scheduled;

  /// Reminders shown at once.
  final int shownAtOnce;

  /// Alarms that fired, now recorded as shown (decision D43 (x)).
  final int markedShown;

  /// Pending notifications cancelled (a cancel of a notification that the
  /// phone did not list, such as one in the shade, is not counted).
  final int cancelled;

  /// Reminders whose moment has passed and whose alarm the phone still
  /// holds: it shows them.
  final int leftToThePhone;

  /// Reminders that would be scheduled or shown if the phone let the
  /// application post notifications (decision D43 (w)).
  final int waitingForPermission;

  /// Whether a screen should explain, in one sentence, and offer to ask for
  /// the permission (decision D40 (l)): reminders wait for it.
  bool get wantsPermission => !permitted && waitingForPermission > 0;

  @override
  bool operator ==(Object other) =>
      other is CellReminderReport &&
      other.permitted == permitted &&
      other.scheduled == scheduled &&
      other.shownAtOnce == shownAtOnce &&
      other.markedShown == markedShown &&
      other.cancelled == cancelled &&
      other.leftToThePhone == leftToThePhone &&
      other.waitingForPermission == waitingForPermission;

  @override
  int get hashCode => Object.hash(
    permitted,
    scheduled,
    shownAtOnce,
    markedShown,
    cancelled,
    leftToThePhone,
    waitingForPermission,
  );

  @override
  String toString() =>
      'CellReminderReport(permitted: $permitted, scheduled: $scheduled, '
      'shownAtOnce: $shownAtOnce, markedShown: $markedShown, '
      'cancelled: $cancelled, leftToThePhone: $leftToThePhone, '
      'waitingForPermission: $waitingForPermission)';
}

/// The scheduler. One object for the life of the application: its passes
/// never overlap.
final class CellReminderScheduler {
  /// A scheduler over [database], [cellTypes] and [notifications]. [texts]
  /// is called at most once at each pass, so that the words are those of the
  /// language of that moment (D40 (l)); [now] is the clock (local time).
  CellReminderScheduler({
    required this._database,
    required this._cellTypes,
    required this._notifications,
    required this._texts,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final LocalDatabase _database;
  final CurrentCellTypes _cellTypes;
  final Notifications _notifications;
  final CellReminderTexts Function() _texts;
  final DateTime Function() _now;

  Future<void> _lock = Future<void>.value();
  Future<CellReminderReport>? _queued;

  /// Runs [body] once every earlier body has ended, failed or not.
  Future<T> _exclusive<T>(Future<T> Function() body) {
    final result = _lock.then((_) => body());
    _lock = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// One whole pass (docs/step-7/cell-reminders.md, section 3). Passes never
  /// overlap: a call during a pass waits for it, and every call made during
  /// one pass shares the one pass that follows it.
  ///
  /// Throws what the database, the notifications or [CurrentCellTypes]
  /// throw; when the cell types file cannot be built, what needs no day is
  /// done first. Every step can be taken again, so the next pass repairs a
  /// pass that stopped half-way. `Refusal.shownAlready` is never thrown: it
  /// means that the reminder was shown.
  Future<CellReminderReport> run() {
    final queued = _queued;
    if (queued != null) return queued;
    final next = _exclusive(() {
      _queued = null;
      return _pass();
    });
    _queued = next;
    return next;
  }

  /// For the screen, after its one sentence of explanation and an action
  /// of the diver (D40 (l); uiux R6.12): asks the phone for the permission,
  /// then runs a pass, which shows what was waiting for it (D41 (l)).
  Future<CellReminderReport> askPermissionAndRun() async {
    await _notifications.start();
    await _notifications.askPermission();
    return run();
  }

  /// Cancels every notification remembered for the cells of the unit
  /// [unitId], pending or in the shade (D41 (g): "It cancels a number
  /// before its row or its cell is deleted"; D43 (ab)). Call it before
  /// `deleteUnit`, which deletes the rows; it changes no row.
  Future<void> releaseUnit(int unitId) => _exclusive(() async {
    await _notifications.start();
    for (final cell in await _database.cellsOf(unitId)) {
      for (final row in await _database.cellNotificationsOf(cell.id)) {
        await _notifications.cancel(NotificationKey(row.id!));
      }
    }
  });

  /// Runs a pass on each change of [changes] that [concernsCellReminders];
  /// the scheduler's own writes are not among them, so it does not loop.
  /// The failure of a pass goes to [onError] (wave 4 logs its type only,
  /// decision D7).
  StreamSubscription<DataChange> followChanges(
    Stream<DataChange> changes, {
    required void Function(Object error, StackTrace stack) onError,
  }) => changes.where(concernsCellReminders).listen((_) {
    run().then<void>((_) {}, onError: onError);
  });

  Future<CellReminderReport> _pass() async {
    await _notifications.start();
    final permitted = await _notifications.isPermitted();
    final pending = [for (final p in await _notifications.pending()) p.key];
    final remembered = await _database.cellNotifications();
    final typeKeys = {
      for (final t in await _database.cellTypes()) t.id: t.typeKey,
    };
    final installed = <(UnitRow, CellRow)>[];
    for (final unit in await _database.units()) {
      if (unit.archived) continue;
      for (final cell in await _database.cellsOf(unit.id)) {
        if (cell.removalDate == null) installed.add((unit, cell));
      }
    }
    CellTypesFile? file;
    (Object, StackTrace)? failure;
    try {
      file = await _cellTypes.asTheyApplyNow();
    } catch (error, stack) {
      failure = (error, stack);
    }
    final now = _now();
    final input = ReminderInput(
      now: now,
      permitted: permitted,
      pending: pending,
      remembered: remembered,
      installed: [
        for (final (unit, cell) in installed)
          ReminderCell(
            unitId: unit.id,
            unitName: unit.name,
            cellId: cell.id,
            position: cell.position,
            typeKey: typeKeys[cell.cellTypeId] ?? '',
            dates: file == null
                ? null
                : switch (typeKeys[cell.cellTypeId]) {
                    final String typeKey => ageLimitDates(
                      runCellOf(cell),
                      typeKey,
                      file,
                      hardwareOptions: unit.hardwareOptions,
                    ),
                    null => CellAgeDates(
                      const [],
                      notDated: const Because(NotJudgedReason.cellTypeUnknown),
                    ),
                  },
          ),
      ],
    );
    final report = await _take(planCellReminders(input), permitted);
    if (failure != null) Error.throwWithStackTrace(failure.$1, failure.$2);
    return report;
  }

  Future<CellReminderReport> _take(
    List<ReminderStep> steps,
    bool permitted,
  ) async {
    var scheduled = 0;
    var shownAtOnce = 0;
    var markedShown = 0;
    var cancelled = 0;
    var leftToThePhone = 0;
    var waiting = 0;
    CellReminderTexts? texts;
    CellReminderTexts wordsOfNow() => texts ??= _texts();

    /// Remembers [facts] as scheduled; null when it was shown already.
    Future<int?> remember(CellReminderFacts facts) async {
      try {
        return await _database.rememberCellNotification(
          CellNotification(
            cellId: facts.cellId,
            levelKey: facts.levelKey,
            nearingStart: facts.day,
            state: NotificationState.scheduled,
          ),
        );
      } on RefusalException catch (e) {
        if (e.refusal == Refusal.shownAlready) return null;
        rethrow;
      }
    }

    Future<void> recordShown(CellReminderFacts facts) =>
        _database.rememberCellNotification(
          CellNotification(
            cellId: facts.cellId,
            levelKey: facts.levelKey,
            nearingStart: facts.day,
            state: NotificationState.shown,
          ),
        );

    /// Shows the reminder [id] of [facts] now; recorded as shown only when
    /// it was (D41 (l)), else forgotten (D43 (w)).
    Future<void> showNow(int id, CellReminderFacts facts) async {
      final outcome = await _notifications.show(
        cellReminderContent(NotificationKey(id), facts, wordsOfNow()),
      );
      if (outcome == ShowOutcome.shown) {
        await recordShown(facts);
        shownAtOnce++;
      } else {
        await _database.forgetScheduledCellNotifications(
          facts.cellId,
          levelKey: facts.levelKey,
        );
      }
    }

    Future<ScheduleOutcome> schedule(int id, CellReminderFacts facts) =>
        _notifications.schedule(
          ScheduledNotification(
            content: cellReminderContent(
              NotificationKey(id),
              facts,
              wordsOfNow(),
            ),
            day: facts.day,
            time: cellReminderTime,
          ),
        );

    for (final step in steps) {
      switch (step) {
        case MarkShown(:final row):
          await _database.rememberCellNotification(
            CellNotification(
              cellId: row.cellId,
              levelKey: row.levelKey,
              nearingStart: row.nearingStart,
              state: NotificationState.shown,
            ),
          );
          markedShown++;
        case CancelKey(:final key, :final wasPending):
          await _notifications.cancel(key);
          if (wasPending) cancelled++;
        case ForgetScheduled(:final cellId, :final levelKey):
          await _database.forgetScheduledCellNotifications(
            cellId,
            levelKey: levelKey,
          );
        case ScheduleAgain(:final rowId, :final facts):
          switch (await schedule(rowId, facts)) {
            case ScheduleOutcome.scheduled:
              scheduled++;
            case ScheduleOutcome.momentPassed:
              // The clock passed the time during the pass: the alarm that
              // the phone holds shows it.
              leftToThePhone++;
          }
        case ScheduleNew(:final facts, :final showIfPassed):
          final id = await remember(facts);
          if (id == null) continue;
          switch (await schedule(id, facts)) {
            case ScheduleOutcome.scheduled:
              scheduled++;
            case ScheduleOutcome.momentPassed:
              if (showIfPassed) {
                await showNow(id, facts);
              } else {
                await _database.forgetScheduledCellNotifications(
                  facts.cellId,
                  levelKey: facts.levelKey,
                );
              }
          }
        case ShowNow(:final facts):
          final id = await remember(facts);
          if (id == null) continue;
          await showNow(id, facts);
        case LeaveToThePhone():
          leftToThePhone++;
        case WaitForPermission():
          waiting++;
      }
    }
    return CellReminderReport(
      permitted: permitted,
      scheduled: scheduled,
      shownAtOnce: shownAtOnce,
      markedShown: markedShown,
      cancelled: cancelled,
      leftToThePhone: leftToThePhone,
      waitingForPermission: waiting,
    );
  }
}
