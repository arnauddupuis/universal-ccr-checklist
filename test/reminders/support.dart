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

// Helpers of the tests of the scheduler of the cell reminders. TEST
// FIXTURES, INVENTED: the texts, the cells, the dates and the moments here
// are made up for the tests. No limit, level, duration or word of a
// rebreather comes from here, and none may be copied into lib/ or into a
// shipped file. The days and levels of a reminder are read from
// ageLimitDates of lib/rules on the invented file "F" of
// test/rules/support/trial.dart, or on the shipped file.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as ldb;
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_plan.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminders.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../data/db/support.dart' show openIn, testFolder;
import '../rules/support/trial.dart';

/// Invented texts of the reminders, marked with [tag] so that a test can
/// tell which call of the texts gave them.
class FixtureTexts implements CellReminderTexts {
  FixtureTexts([this.tag = 'A']);

  final String tag;

  /// The facts of every reminder written with these texts, in order.
  final List<CellReminderFacts> written = [];

  @override
  String get channelName => 'Fixture channel $tag';

  @override
  String get channelDescription => 'Fixture channel description $tag';

  @override
  String title(CellReminderFacts facts) {
    written.add(facts);
    return 'Fixture title $tag c${facts.cellId} ${short(facts.levelKey)}';
  }

  @override
  String body(CellReminderFacts facts) =>
      'Fixture body $tag ${facts.day} ${facts.level.wire} '
      'position ${facts.position}';
}

/// [CurrentCellTypes] that gives [file] (a test changes it to edit a
/// level), or throws [failure] when it is set. [onRead] runs at each read,
/// before the answer: a pass reads the cell types after the remembered
/// reminders and before it takes its steps.
class FixtureCellTypes implements CurrentCellTypes {
  FixtureCellTypes(this.file);

  CellTypesFile file;
  Object? failure;
  int reads = 0;
  Future<void> Function()? onRead;

  @override
  Future<CellTypesFile> asTheyApplyNow() async {
    reads++;
    await onRead?.call();
    final f = failure;
    if (f != null) throw f;
    return file;
  }
}

/// The key of a level without the prefix of its file.
String short(String key) =>
    key.startsWith('cell-types.') ? key.substring('cell-types.'.length) : key;

/// The invented time-before level LV21 of "F" with [number] months and the
/// parts given, as R13 of docs/step-7/rules.md changes it.
BoundLimit lv21(
  String number, {
  Decided<LimitSide> side = const Known(LimitSide.high),
  Decided<bool> numberRaises = const Known(true),
  Decided<Hardware>? hardware,
  SourceKind source = SourceKind.requirements,
}) => BoundLimit(
  level: const Known(WarningLevel.critical),
  side: side,
  numberRaises: numberRaises,
  number: Known(n(number)),
  unit: const Known(FormatUnit.months),
  hardware: hardware,
  sources: src(source),
);

/// The cell of the planner for [cell] of type [type] of the unit [unitId],
/// dated with ageLimitDates on [file].
ReminderCell reminderCellOf(
  CellTypesFile file,
  RunCell cell, {
  String type = 'cell-types.CT21',
  Set<String> options = const {},
  int unitId = 1,
  String unitName = 'Fixture unit',
}) => ReminderCell(
  unitId: unitId,
  unitName: unitName,
  cellId: cell.cellId,
  position: cell.position,
  typeKey: type,
  dates: ageLimitDates(cell, type, file, hardwareOptions: options),
);

/// The first day of the time before of the level [levelKey] in [dates].
CalendarDate nearingDayOf(CellAgeDates dates, String levelKey) {
  final s =
      dates.limits.singleWhere((e) => e.levelKey == levelKey).schedule
          as AgeDated;
  return (s.nearingFrom! as AgeDayGiven).day!;
}

/// The day [days] after [day] (before, when negative).
CalendarDate plusDays(CalendarDate day, int days) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + days));

/// [day] at [hour]:[minute], local time.
DateTime at(CalendarDate day, int hour, int minute) =>
    DateTime(day.year, day.month, day.day, hour, minute);

/// One step, as the tables of the tests write it.
String describeStep(ReminderStep step) => switch (step) {
  MarkShown(:final row) => 'mark ${row.id}',
  CancelKey(:final key, :final wasPending) =>
    'cancel ${key.value}${wasPending ? ' pending' : ''}',
  ForgetScheduled(:final cellId, :final levelKey) =>
    'forget c$cellId ${levelKey == null ? 'all' : short(levelKey)}',
  ScheduleAgain(:final rowId, :final facts) =>
    'again $rowId ${short(facts.levelKey)} ${facts.day}',
  ScheduleNew(:final facts, :final showIfPassed) =>
    'new ${short(facts.levelKey)} ${facts.day}'
        '${showIfPassed ? '' : ' (not shown if passed)'}',
  ShowNow(:final facts) => 'show ${short(facts.levelKey)} ${facts.day}',
  WaitForPermission(:final facts) =>
    'wait ${short(facts.levelKey)} ${facts.day}',
};

/// The steps of [input], described.
List<String> plan(ReminderInput input) =>
    planCellReminders(input).map(describeStep).toList();

/// A real database in a temporary folder of this test, with an invented
/// model, a unit of it, and the two invented cell types of "F" (their keys
/// are those of test/rules/support/trial.dart), the fake phone, invented
/// texts and the scheduler, all on the clock [now].
class Bench {
  Bench._(
    this.db, {
    required this.ct21,
    required this.ct22,
    required this.unitId,
    required this.modelId,
    required this.now,
    required this.types,
  });

  /// Opens a bench at [now] judged with [file] (the invented file "F" by
  /// default); the unit has the hardware options [options].
  static Future<Bench> open(
    DateTime now, {
    CellTypesFile? file,
    Set<String> options = const {},
    bool permitted = true,
  }) async {
    // One open database at a time (drift warns of a second one): a test
    // that opens a second bench closes the first.
    await _lastOpen?._close();
    final database = await openIn(testFolder());
    final modelId = await database.addModel(
      ldb.NewModel(
        modelKey: 'fixture-model',
        name: 'Fixture model',
        origin: ldb.Origin.created,
        cellCounts: {2, 3},
        hardwareOptions: {'trial.O1'},
      ),
    );
    final ct21 = await database.addCellType(
      typeKey: 'cell-types.CT21',
      technology: ldb.CellTechnology.galvanic,
      levels: const [],
    );
    final ct22 = await database.addCellType(
      typeKey: 'cell-types.CT22',
      technology: ldb.CellTechnology.solidState,
      levels: const [],
    );
    final unitId = await database.addUnit(
      ldb.NewUnit(
        modelId: modelId,
        name: 'Fixture unit',
        cellCount: 3,
        hardwareOptions: options,
      ),
    );
    final bench = Bench._(
      database,
      ct21: ct21,
      ct22: ct22,
      unitId: unitId,
      modelId: modelId,
      now: now,
      types: FixtureCellTypes(file ?? Trial().cellTypes()),
    );
    bench.phone.permitted = permitted;
    _lastOpen = bench;
    addTearDown(bench._close);
    return bench;
  }

  static Bench? _lastOpen;
  bool _closed = false;

  Future<void> _close() async {
    if (_closed) return;
    _closed = true;
    await db.close();
  }

  final ldb.LocalDatabase db;
  final int ct21;
  final int ct22;
  final int unitId;
  final int modelId;

  /// The clock of the phone and of the scheduler.
  DateTime now;

  final FixtureCellTypes types;
  late final FakeNotifications phone = FakeNotifications(now: () => now);
  CellReminderTexts texts = FixtureTexts();
  late CellReminderScheduler scheduler = newScheduler();

  /// A scheduler on this bench, over [notifications] (the fake phone by
  /// default).
  CellReminderScheduler newScheduler({Notifications? notifications}) =>
      CellReminderScheduler(
        database: db,
        cellTypes: types,
        notifications: notifications ?? phone,
        texts: () => texts,
        now: () => now,
      );

  /// Adds a cell at [position] of [unit] (this unit by default), of the
  /// type CT21 (CT22 when [solid]), installed on [installed] and made on
  /// [manufactured].
  Future<int> addCell({
    int position = 1,
    String? installed = '2024-06-01',
    ManufactureDate? manufactured,
    bool solid = false,
    int? unit,
  }) => db.addCell(
    ldb.NewCell(
      unitId: unit ?? unitId,
      cellTypeId: solid ? ct22 : ct21,
      position: position,
      installationDate: installed == null ? null : d(installed),
      manufactureDate: manufactured,
    ),
  );

  /// Every remembered reminder, as `c<cell> <level> <day> <state>`.
  Future<List<String>> remembered() async => [
    for (final r in await db.cellNotifications())
      'c${r.cellId} ${short(r.levelKey)} ${r.nearingStart} ${r.state.name}',
  ];

  /// The identifiers of the remembered reminders.
  Future<List<int>> rememberedIds() async => [
    for (final r in await db.cellNotifications()) r.id!,
  ];

  /// The pending notifications of the fake phone, each as its key, its day
  /// and its time.
  List<String> pendingOnPhone() => [
    for (final n in phone.scheduled)
      '${n.content.key.value} ${n.day} '
          '${n.time.hour.toString().padLeft(2, '0')}:'
          '${n.time.minute.toString().padLeft(2, '0')}',
  ];

  /// The keys of the notifications in the shade of the fake phone.
  List<int> shade() => [for (final n in phone.shown) n.key.value];
}

/// [Notifications] over [inner] that counts each display of a key, by the
/// alarm of the phone ([fire]) or by a show, and whose calls can throw:
/// [failWith] is asked before each call that changes the phone, with the
/// call written as `schedule <key>`, `show <key>` or `cancel <key>`, and the
/// call throws what it returns, unless it returns null. [now] is the clock
/// of [inner].
class CountingNotifications implements Notifications {
  CountingNotifications(this.inner, {required this.now});

  final FakeNotifications inner;
  final DateTime Function() now;

  /// The number of displays of each key.
  final Map<int, int> displays = {};

  /// The calls that changed the phone or were refused, in order.
  final List<String> calls = [];
  Object? Function(String call)? failWith;

  /// Every display of every key.
  int get total => displays.values.fold(0, (a, b) => a + b);

  void _count(int key) => displays[key] = (displays[key] ?? 0) + 1;

  void _call(String call) {
    calls.add(call);
    final error = failWith?.call(call);
    if (error != null) throw error;
  }

  /// The alarms whose moment has passed ring, as [FakeNotifications.fire].
  void fire() {
    if (inner.permitted) {
      for (final n in inner.scheduled) {
        if (!n.localMoment.isAfter(now())) _count(n.content.key.value);
      }
    }
    inner.fire();
  }

  @override
  Future<void> start() => inner.start();

  @override
  Future<List<ExactAlarmSetAgain>> setAgainAtStart() => inner.setAgainAtStart();

  @override
  Future<bool> isPermitted() => inner.isPermitted();

  @override
  Future<bool> askPermission() => inner.askPermission();

  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) async {
    _call('schedule ${notification.content.key.value}');
    return inner.schedule(notification);
  }

  @override
  Future<ShowOutcome> show(NotificationContent content) async {
    _call('show ${content.key.value}');
    final outcome = await inner.show(content);
    if (outcome == ShowOutcome.shown) _count(content.key.value);
    return outcome;
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    _call('cancel ${key.value}');
    return inner.cancel(key);
  }

  @override
  Future<void> cancelAll() => inner.cancelAll();

  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) async {
    _call('scheduleExact ${content.key.value}');
    return inner.scheduleExact(content, instant);
  }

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
  Stream<NotificationTouch> get touches => inner.touches;
}

/// [Notifications] that passes every call to [inner] and writes it down.
/// [beforeCall] runs before each call that changes the phone, with the call
/// as written down (a test reads the database at that moment);
/// [afterIsPermitted] runs after each answer of isPermitted (a test uses it
/// to take the permission away during a pass).
class RecordingNotifications implements Notifications {
  RecordingNotifications(this.inner);

  final FakeNotifications inner;
  final List<String> calls = [];
  void Function()? afterIsPermitted;
  Future<void> Function(String call)? beforeCall;

  Future<void> _note(String call) async {
    calls.add(call);
    await beforeCall?.call(call);
  }

  @override
  Future<void> start() {
    calls.add('start');
    return inner.start();
  }

  @override
  Future<List<ExactAlarmSetAgain>> setAgainAtStart() {
    calls.add('setAgainAtStart');
    return inner.setAgainAtStart();
  }

  @override
  Future<bool> isPermitted() async {
    calls.add('isPermitted');
    final answer = await inner.isPermitted();
    afterIsPermitted?.call();
    return answer;
  }

  @override
  Future<bool> askPermission() async {
    await _note('askPermission');
    return inner.askPermission();
  }

  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) async {
    await _note('schedule ${notification.content.key.value}');
    return inner.schedule(notification);
  }

  @override
  Future<ShowOutcome> show(NotificationContent content) async {
    await _note('show ${content.key.value}');
    return inner.show(content);
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    await _note('cancel ${key.value}');
    return inner.cancel(key);
  }

  @override
  Future<void> cancelAll() async {
    await _note('cancelAll');
    return inner.cancelAll();
  }

  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) async {
    await _note('scheduleExact ${content.key.value}');
    return inner.scheduleExact(content, instant);
  }

  @override
  Future<bool> canScheduleExact() {
    calls.add('canScheduleExact');
    return inner.canScheduleExact();
  }

  @override
  Future<void> openExactAlarmSettings() async {
    await _note('openExactAlarmSettings');
    return inner.openExactAlarmSettings();
  }

  @override
  Future<List<PendingNotification>> pending() {
    calls.add('pending');
    return inner.pending();
  }

  @override
  Future<List<ShadeNotification>> active() {
    calls.add('active');
    return inner.active();
  }

  @override
  Future<void> openSettings() async {
    await _note('openSettings');
    return inner.openSettings();
  }

  @override
  Stream<NotificationTouch> get touches => inner.touches;
}
