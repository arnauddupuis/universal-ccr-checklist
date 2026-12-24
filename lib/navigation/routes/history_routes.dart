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

import 'package:material_ui/material_ui.dart';

import '../../ui/history/history_screen.dart';
import '../../ui/history/record_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of the history (task H of the trip build): the past
/// checklists of a unit, and the record of one closed checklist
/// (REQUIREMENTS.md, "Checklists": "List past checklists: each element of
/// the list is clickable and shows a read-only representation of the
/// checklist").
///
/// The screens open each other with the helpers below, never with a name
/// written in a screen. The screen of a unit (task E) opens the list with
/// [unitHistory] and a [UnitRoute]; a run in progress is opened on the
/// screen of a run (`RunRoutes.openRun`), never as a record.
abstract final class HistoryRoutes {
  /// The past checklists of a unit ([UnitRoute]).
  static const String unitHistory = '/unit/history';

  /// The record of a closed run ([RunRecordRoute]).
  static const String record = '/run/record';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    unitHistory: AppScreen<UnitRoute>(
      (context, route) => HistoryScreen(unitId: route.unitId),
    ),
    record: AppScreen<RunRecordRoute>(
      (context, route) => RecordScreen(runId: route.runId),
    ),
  };

  /// Opens the past checklists of the unit [unitId].
  static Future<void> openHistory(BuildContext context, int unitId) =>
      Navigator.of(context)
          .pushNamed<void>(unitHistory, arguments: UnitRoute(unitId));

  /// Opens the record of the closed run [runId].
  static Future<void> openRecord(BuildContext context, int runId) =>
      Navigator.of(context)
          .pushNamed<void>(record, arguments: RunRecordRoute(runId));
}
