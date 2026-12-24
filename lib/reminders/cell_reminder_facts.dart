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

/// What a reminder of the age of a cell is about, and the few fixed choices
/// that every reminder shares: its channel, its time of day, what a touch on
/// it opens, and which changes of the data call for a new pass of the
/// scheduler (docs/step-7/cell-reminders.md).
///
/// No word that a diver reads is written here: the texts are given from
/// outside, in the language of the moment ([CellReminderTexts]).
///
/// No plugin and no widget: the notifications are reached through our
/// interface only.
library;

import '../core/dates/calendar_date.dart';
import '../core/dates/clock_time.dart';
import '../data/db/local_database.dart' show DataArea, DataChange;
import '../data/format/format_model.dart' show Quantity, WarningLevel;
import '../data/format/format_values.dart';
import '../platform/notifications/notifications.dart';
import '../rules/cell_age.dart' show AgeDay;
import '../rules/judgement.dart' show Why;

/// The identifier of the channel of the reminders of the age of the cells
/// (decision D43 (ae)). Frozen once a build that notifies is given to a
/// diver: Android keeps the first channel of an identifier
/// ([NotificationChannel.id]).
const String cellAgeChannelId = 'cell-age';

/// The importance of that channel: the default one of Android (decision
/// D41 (j): "The importance of the channel of the cell age is the default
/// one of Android"; "The channel takes its importance explicitly").
const NotificationImportance cellAgeImportance =
    NotificationImportance.defaultImportance;

/// The time of day of a reminder, in the time zone of the phone (decision
/// D40 (l): "on the day the time before the limit starts, at 09:00 local
/// time"; the hour is a choice of the main session with no source, D40).
final ClockTime cellReminderTime = ClockTime(9, 0);

/// The moment of a reminder on [day] at [cellReminderTime], in the local
/// time zone of this process: what "has its moment passed" is judged on,
/// as [ScheduledNotification.localMoment] judges it.
DateTime reminderMoment(CalendarDate day) => DateTime(
  day.year,
  day.month,
  day.day,
  cellReminderTime.hour,
  cellReminderTime.minute,
);

const String _unitPrefix = 'unit/';
final RegExp _unitPayload = RegExp(r'^unit/([1-9][0-9]{0,17})$');

/// What a touch on a reminder of a cell of the unit [unitId] opens: the
/// unit of the cell (decision D40 (l): "A touch on a notification opens the
/// unit of the cell"; the form `unit/<id>` is decision D43 (ae), frozen
/// once a build that notifies is given to a diver).
String opensUnit(int unitId) {
  if (unitId < 1) {
    throw ArgumentError.value(
      unitId,
      'unitId',
      'a unit identifier is 1 or more',
    );
  }
  return '$_unitPrefix$unitId';
}

/// The unit that [opens] (from [NotificationTouch.opens]) names, or null for
/// anything that [opensUnit] does not write: a notification of another kind
/// (the end of a timer, whose text starts with `timer/`,
/// lib/startup/timer_alerts_wiring.dart), a text from an older build. (The
/// probe of wave 1 is gone: integration_test/cell_notification_test.dart
/// took its place and runs the application's own reminders.)
int? unitOpenedBy(String opens) {
  final m = _unitPayload.firstMatch(opens);
  return m == null ? null : int.parse(m.group(1)!);
}

/// The areas whose writes can change which reminder is due: a unit (added,
/// corrected, archived, brought back, deleted), its cells, the levels of the
/// cell types (an edit moves a day), and the catalogue (a seeding writes the
/// shipped levels). The scheduler's own writes ([DataArea.cellNotifications])
/// are not among them, so that a pass never calls the next one.
const Set<DataArea> _areasOfTheReminders = {
  DataArea.units,
  DataArea.cells,
  DataArea.levels,
  DataArea.catalogue,
};

/// Whether [change] calls for a new pass of the scheduler.
bool concernsCellReminders(DataChange change) =>
    change.areas.any(_areasOfTheReminders.contains);

/// Everything a reminder of one age limit of one cell is about, as the
/// rules gave it ([AgeDated] of `ageLimitDates`) and as the data holds it.
/// No domain value is added: each field is the rules' or the data's.
final class CellReminderFacts extends FormatValue {
  /// The facts of the reminder of the level [levelKey] of the cell [cellId].
  CellReminderFacts({
    required this.unitId,
    required this.unitName,
    required this.cellId,
    required this.position,
    required this.typeKey,
    required this.levelKey,
    required this.quantity,
    required this.day,
    required this.level,
    required List<Why> levelMayBeHigher,
    required this.limitDate,
    required this.reachedFrom,
    required this.editedByUser,
  }) : levelMayBeHigher = List.unmodifiable(levelMayBeHigher);

  /// The unit of the cell; a touch opens it.
  final int unitId;

  /// The name of that unit, as the diver typed it.
  final String unitName;

  /// The cell.
  final int cellId;

  /// Its position in the unit, in the order of the dive computer.
  final int position;

  /// The key of its cell type in the cell types file.
  final String typeKey;

  /// The key of the age level, as the cell types file names it.
  final String levelKey;

  /// The age it counts: from installation or from manufacture.
  final Quantity quantity;

  /// The first day of the time before the limit: the day of the reminder.
  final CalendarDate day;

  /// The level of the warning of the time before the limit (the level of
  /// the general rule of the file that gives it).
  final WarningLevel level;

  /// The questions whose answers may make [level] higher: not empty when
  /// the warning means "at least" [level] (decision D37 (c)).
  final List<Why> levelMayBeHigher;

  /// The limit date of the level.
  final CalendarDate limitDate;

  /// The first day the level is reached, or not decided when the sheet left
  /// the edge of the level open (decision D41 (h)).
  final AgeDay reachedFrom;

  /// Whether the number of the level is an edit of the diver.
  final bool editedByUser;

  @override
  List<Object?> get props => [
    unitId,
    unitName,
    cellId,
    position,
    typeKey,
    levelKey,
    quantity,
    day,
    level,
    levelMayBeHigher,
    limitDate,
    reachedFrom,
    editedByUser,
  ];
}

/// The words of the reminders, in the language of the moment they are
/// asked: wave 4 builds them from the translation files. Every text that a
/// diver reads of a reminder comes from here.
abstract interface class CellReminderTexts {
  /// The name of the channel, as the settings of the phone show it.
  String get channelName;

  /// What the channel is for, as the settings of the phone show it.
  String get channelDescription;

  /// The title of the reminder of [facts].
  String title(CellReminderFacts facts);

  /// The text of the reminder of [facts].
  String body(CellReminderFacts facts);
}

/// The channel of the reminders, named by [texts].
NotificationChannel cellAgeChannel(CellReminderTexts texts) =>
    NotificationChannel(
      id: cellAgeChannelId,
      name: texts.channelName,
      description: texts.channelDescription,
      importance: cellAgeImportance,
    );

/// The content of the reminder [key] of [facts], in the words of [texts].
NotificationContent cellReminderContent(
  NotificationKey key,
  CellReminderFacts facts,
  CellReminderTexts texts,
) => NotificationContent(
  key: key,
  title: texts.title(facts),
  body: texts.body(facts),
  opens: opensUnit(facts.unitId),
  channel: cellAgeChannel(texts),
);
