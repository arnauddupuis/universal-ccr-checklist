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

import '../../ui/run_closing/closing_texts.dart' show closingRunsOf;
import '../../ui/run_closing/completed_screen.dart';
import '../../ui/run_closing/confirmation_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';
import 'units_routes.dart';

/// The routes of the closing of a run (task C of the trip build;
/// docs/step-7/reviews/m5/map-m7.md, W4): the final confirmation and the
/// screen after a completion, each with the [RunRoute] of its run.
///
/// The screens open each other with the helpers below, never with a name
/// written in a screen. A run is opened again only through
/// `RunRoutes.openRun`, which brings the screen of the run back on top
/// (decision D65 (d)).
abstract final class RunClosingRoutes {
  /// The final confirmation of a run in progress ([RunRoute]).
  static const String confirm = '/run/confirm';

  /// The screen after a completion ([RunRoute]): the two closing lines.
  static const String completed = '/run/completed';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    confirm: AppScreen<RunRoute>(
      (context, route) => RunConfirmationScreen(
        runId: route.runId,
        runs: closingRunsOf(context),
      ),
    ),
    completed: AppScreen<RunRoute>(
      (context, route) =>
          RunCompletedScreen(runId: route.runId, runs: closingRunsOf(context)),
    ),
  };

  /// Opens the final confirmation of the run [runId] above the screen of
  /// the run; the future ends when it is left.
  static Future<void> openConfirmation(BuildContext context, int runId) =>
      Navigator.of(context)
          .pushNamed<void>(confirm, arguments: RunRoute(runId));

  /// After a completion: the screen of the two closing lines, alone above
  /// the home screen, so that back never returns to the run (rule R5.22 of
  /// docs/step-5/research/uiux.md).
  static Future<void> showCompleted(NavigatorState navigator, int runId) =>
      navigator.pushNamedAndRemoveUntil<void>(
        completed,
        (route) => route.isFirst,
        arguments: RunRoute(runId),
      );

  /// After a closing: the screen of the unit [unitId], alone above the home
  /// screen; nothing of the run is left under it.
  static Future<void> toUnit(NavigatorState navigator, int unitId) =>
      navigator.pushNamedAndRemoveUntil<void>(
        UnitsRoutes.unit,
        (route) => route.isFirst,
        arguments: UnitRoute(unitId),
      );

  /// After a cancel, or a run gone: the home screen.
  static void toHome(NavigatorState navigator) =>
      navigator.popUntil((route) => route.isFirst);
}
