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

import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/units_repository.dart'
    show CalendarDate, DataArea, DataChange;
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';

/// Whether [change] can change a reminder list as a unit sees it: the
/// shipped catalogue (its lists), or a unit (its model, its hardware, its
/// deletion).
bool _concernsReminders(DataChange change) =>
    change.areas.contains(DataArea.catalogue) ||
    change.areas.contains(DataArea.units);

/// The view model of the screen of ONE reminder list, as the unit [unitId]
/// sees it (`CatalogueRepository.reminderListOfUnit`): read again when the
/// catalogue or a unit changes, and on a new day. A null read is the list
/// or the unit gone: the base then reads nothing more (decision D48 (d)).
///
/// It writes nothing (REQUIREMENTS.md, line 100: "nothing is recorded for
/// it").
class ReminderListViewModel extends RowReadingViewModel<ReminderList?> {
  /// The reminder list of the stored definition [definitionId] of [data],
  /// for the unit [unitId]; the change signal comes from [diver].
  ReminderListViewModel({
    required this.data,
    required this.diver,
    required this.definitionId,
    required this.unitId,
    required super.day,
    required super.log,
  });

  /// What the application ships.
  final ApplicationData data;

  /// The diver's data, for the change signal of the database.
  final DiverData diver;

  /// The stored definition of the list.
  final int definitionId;

  /// The unit it is shown for.
  final int unitId;

  @override
  String get readFailure => 'A reminder list could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => _concernsReminders(change);

  @override
  Future<ReminderList?> read(CalendarDate today) async =>
      (await data.catalogue()).reminderListOfUnit(definitionId, unitId);

  @override
  bool isGone(ReminderList? data) => data == null;
}

/// The view model of the rows of the screen of a unit that open its
/// reminder lists (`CatalogueRepository.reminderListsOfUnit`): null when
/// the unit is gone (the screen of the unit says so itself). Writes nothing.
class UnitReminderListsViewModel extends ReadingViewModel<List<ReminderList>?> {
  /// The reminder lists of the unit [unitId].
  UnitReminderListsViewModel({
    required this.data,
    required this.diver,
    required this.unitId,
    required super.day,
    required super.log,
  });

  /// What the application ships.
  final ApplicationData data;

  /// The diver's data, for the change signal of the database.
  final DiverData diver;

  /// The unit.
  final int unitId;

  @override
  String get readFailure => 'The reminder lists of a unit could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) => _concernsReminders(change);

  @override
  Future<List<ReminderList>?> read(CalendarDate today) async =>
      (await data.catalogue()).reminderListsOfUnit(unitId);
}

/// The view model of the reminder lists shown after the completion of the
/// run [runId] (`CatalogueRepository.remindersAfterCompletion`). Writes
/// nothing.
class RemindersAfterCompletionViewModel
    extends ReadingViewModel<List<ReminderList>> {
  /// The reminder lists that follow the run [runId].
  RemindersAfterCompletionViewModel({
    required this.data,
    required this.diver,
    required this.runId,
    required super.day,
    required super.log,
  });

  /// What the application ships.
  final ApplicationData data;

  /// The diver's data, for the change signal of the database.
  final DiverData diver;

  /// The completed run.
  final int runId;

  @override
  String get readFailure =>
      'The reminder lists after a completion could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.units()).changes();

  @override
  bool concerns(DataChange change) =>
      change.areas.contains(DataArea.catalogue) ||
      change.areas.contains(DataArea.runs);

  @override
  Future<List<ReminderList>> read(CalendarDate today) async =>
      (await data.catalogue()).remindersAfterCompletion(runId);
}
