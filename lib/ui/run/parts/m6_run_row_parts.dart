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

import '../../../core/time/clock.dart';
import '../../../data/repositories/runs_repository.dart';
import '../../common/timer_alerts.dart';
import '../run_row_parts.dart';
import 'timed_step_part.dart';
import 'worksheet_part.dart';

/// The parts of milestone M6 behind the slot of the run screen
/// ([RunRowParts]): the timer of every timed step ([TimedStepPart]) and the
/// table of every worksheet ([WorksheetPart]). The run screen switches from
/// [PlainRunRowParts] to it where its route is built (task G of the trip
/// build); from then on it draws neither its fallback of a timer nor the
/// fields of the columns of a worksheet.
///
/// It always gives a part: a timer whose duration is not decided, or that
/// this version cannot time, is drawn by the part itself, with its question
/// or its reason and no button.
final class M6RunRowParts implements RunRowParts {
  /// The parts, on the clock [now] and the alerts of the phone [alerts]:
  /// the ones the run screen holds (`systemNow` and the `TimerAlerts` of the
  /// frame in the application).
  const M6RunRowParts({required this.now, required this.alerts});

  /// The clock of the timers.
  final Now now;

  /// The alerts of the phone at the end of a timer.
  final TimerAlerts alerts;

  @override
  Widget? timer(RunPartContext part, RunTimedView timed) => TimedStepPart(
    key: ValueKey<String>('timer:${part.row.key}'),
    part: part,
    timed: timed,
    now: now,
    alerts: alerts,
  );

  @override
  Widget? worksheet(RunPartContext part, RunWorksheetView sheet) =>
      WorksheetPart(
        key: ValueKey<String>('worksheet:${part.row.key}:${sheet.worksheetId}'),
        part: part,
        sheet: sheet,
      );
}
