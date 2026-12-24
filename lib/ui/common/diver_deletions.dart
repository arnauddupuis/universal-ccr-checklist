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

import '../../core/log/app_log.dart';
import '../../startup/application_data.dart';

/// The one way the screens delete a unit or a cell (decision D45 (o)): the
/// deletion goes through here, never through `UnitsRepository.deleteUnit`
/// or `deleteCell` called by a screen.
///
/// Two implementations. In the application, the one of the start-up
/// (`StartedCellReminders`, lib/startup/cell_reminders_wiring.dart), which
/// `startApplication` hands to `UniversalCcrChecklistApp`: it deletes
/// THROUGH the one scheduler of the cell reminders, so that the reminders
/// of what is deleted are cancelled once the deletion is kept; each of its
/// calls is `runDeletion(through: (delete) async =>
/// (await scheduler).deleteUnit(unitId, delete), delete: () async =>
/// (await data.units()).deleteUnit(unitId), ...)`, and the same with
/// `deleteCell` (decisions D45 (o), D55 (b)). In the widget tests that give
/// none, the fallback [RepositoryDeletions], which calls the repository and
/// which only `lib/app.dart` builds (decisions D53 (c), D59 (b)); a test of
/// `startApplication` holds that the application never gets it (decision
/// D55 (c)). `lib/app.dart` and the screens import nothing of
/// `lib/reminders` (decision D53 (d); docs/step-7/database.md, "How wave 4
/// wires the scheduler").
///
/// A call RETURNS NORMALLY ONCE THE DELETION IS KEPT, whatever the phone
/// then fails to do: an error that comes after the deletion was kept (the
/// phone that fails to cancel a reminder) is logged by its type and never
/// thrown, so that a screen never says "The change could not be saved." for
/// a deletion that was saved (decision D51 (k)). The scheduler throws such
/// an error on (`CellReminderScheduler.deleteUnit`: "An error of the phone
/// while it cancels goes on too, the deletion kept"): the start-up calls it
/// through [runDeletion], which keeps this promise.
///
/// Before the deletion is kept, a call throws what the repository throws:
/// `DiverRefusedException` (a checklist in progress, recorded checklists,
/// recorded values that point to the cell), `DiverRowGoneException`,
/// `ApplicationDataException`, or a failure of the database; nothing is
/// deleted then. A screen calls it inside `runWrite`.
abstract interface class DiverDeletions {
  /// Deletes the unit [unitId] with its cells (`UnitsRepository.deleteUnit`).
  Future<void> deleteUnit(int unitId);

  /// Deletes the cell [cellId], entered by mistake
  /// (`UnitsRepository.deleteCell`).
  Future<void> deleteCell(int cellId);
}

/// The fallback of the widget tests that give no deletions (decision D59
/// (b)): straight to the repository of the units of [diver]. Nothing is
/// cancelled on the phone: the application gets the start-up's deletions,
/// through the scheduler, in its place. Only `lib/app.dart` builds it: a screen deletes
/// through the instance that the frame provides, never one of its own (the
/// wall test refuses its constructor anywhere else, decision D53 (c)).
final class RepositoryDeletions implements DiverDeletions {
  /// The deletions of [diver].
  const RepositoryDeletions(this._diver);

  final DiverData _diver;

  @override
  Future<void> deleteUnit(int unitId) async =>
      (await _diver.units()).deleteUnit(unitId);

  @override
  Future<void> deleteCell(int cellId) async =>
      (await _diver.units()).deleteCell(cellId);
}

/// Runs a deletion [delete] through [through], and keeps the promise of
/// [DiverDeletions]: it returns normally once [delete] ended, that is once
/// the deletion is kept. [through] is what runs [delete] and then does more
/// (wave 4: `(delete) => scheduler.deleteUnit(unitId, delete)`, which then
/// cancels the reminders of what is deleted). An error that comes after
/// [delete] ended is logged once to [log] with [afterKept], a fixed
/// sentence, and its type (decision D7), and not thrown; an error before
/// [delete] ended, or thrown by it, goes on as it is.
Future<void> runDeletion({
  required Future<void> Function(Future<void> Function() delete) through,
  required Future<void> Function() delete,
  required AppLog log,
  required String afterKept,
}) async {
  var kept = false;
  try {
    await through(() async {
      await delete();
      kept = true;
    });
  } on Object catch (error, stackTrace) {
    if (!kept) rethrow;
    log.log(LogLevel.warning, afterKept, error: error, stackTrace: stackTrace);
  }
}
