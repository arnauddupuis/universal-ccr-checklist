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

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/time/clock.dart';
import '../../data/settings/settings_repository.dart';
import '../../startup/application_data.dart';
import '../../ui/common/timer_alerts.dart';
import '../../ui/run/parts/m6_run_row_parts.dart';
import '../../ui/run/run_places.dart';
import '../../ui/run/run_screen.dart';
import '../app_screen.dart';
import '../route_arguments.dart';

/// The routes of a run (task S of the trip build; joined by task G).
///
/// The screens open each other with the helpers below, never with a name
/// written in a screen. The screen of a run reads it again on each change
/// and keeps no number across a cancel (decision D48 (d)).
abstract final class RunRoutes {
  /// The screen of a run ([RunRoute]).
  static const String run = '/run';

  /// The screens of these routes, by name.
  static final Map<String, AppScreen<Object?>> screens = {
    run: AppScreen<RunRoute>(runScreenOf),
  };

  /// The screen of the run of [route]: the runs repository of the diver's
  /// data, the alerts of the frame, the places where a run was left kept in
  /// the settings of the phone (decision D65 (k): found again after the
  /// application was stopped), and the parts of milestone M6 (the timer
  /// of a timed step and the table of a worksheet) on the same alerts and
  /// the same clock [now] (the clock of the phone; a test gives its own).
  static Widget runScreenOf(
    BuildContext context,
    RunRoute route, {
    Now now = systemNow,
  }) {
    final alerts = context.read<TimerAlerts>();
    return RunScreen(
      runId: route.runId,
      focusStepKey: route.focusStepKey,
      runs: context.read<DiverData>().runs,
      places: SettingsRunPlaces(context.read<SettingsRepository>()),
      alerts: alerts,
      now: now,
      parts: M6RunRowParts(now: now, alerts: alerts),
    );
  }

  /// Opens the screen of the run [runId], at the row [focusStepKey] when it
  /// is given: the way every screen opens a run (the blockers of the final
  /// confirmation, "Continue" on the home screen, the touch of a timer
  /// alert), never a route pushed by hand.
  ///
  /// ONE screen per run (decision D65 (d)): when a screen of that run is
  /// already in the navigator, every route above it is removed and that
  /// SAME screen, with its state, its queue of writes and its holder of the
  /// "keep going" choices, is on top again, with the row asked brought into
  /// view; otherwise the screen is pushed. The future ends when the screen
  /// pushed is closed, or at once when the screen was brought back.
  ///
  /// A screen pushed is known to [ShownRunScreens] only once it is built, at
  /// the next frame. Until that frame has ended, a second opening of the
  /// same run on the same navigator pushes nothing and gets the future of
  /// the screen being pushed: the opening at the start of the process and
  /// the touch that launched the application, which both open the run after
  /// the same first frames, give ONE screen (task E of the trip build). The
  /// row that such a second opening asks is kept, and brought into view
  /// once the screen is built (the last row asked wins, as on a screen
  /// already shown: docs/step-7/reviews/m5/wave-3-round-review-e.md,
  /// "Should" 1).
  static Future<void> openRun(
    BuildContext context,
    int runId, {
    String? focusStepKey,
  }) {
    final navigator = Navigator.of(context);
    if (ShownRunScreens.bringBack(
      navigator,
      runId,
      focusStepKey: focusStepKey,
    )) {
      return Future<void>.value();
    }
    final pushing = _pushing[runId];
    if (pushing != null && pushing.navigator == navigator) {
      if (focusStepKey != null) pushing.focusStepKey = focusStepKey;
      return pushing.closed;
    }
    final closed = navigator.pushNamed<void>(
      run,
      arguments: RunRoute(runId, focusStepKey: focusStepKey),
    );
    final entry = _Pushing(navigator, closed, focusStepKey);
    _pushing[runId] = entry;
    void done() {
      if (identical(_pushing[runId], entry)) _pushing.remove(runId);
    }

    // After the frame that builds the screen pushed, [ShownRunScreens]
    // knows it (or it found its run gone, and stands for nothing): a row
    // asked by a later opening meanwhile is brought into view there.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      done();
      final asked = entry.focusStepKey;
      if (asked != null && asked != focusStepKey) {
        ShownRunScreens.bringBack(navigator, runId, focusStepKey: asked);
      }
    });
    unawaited(closed.whenComplete(done));
    return closed;
  }

  /// The screens of runs pushed by [openRun] and not built yet, by run.
  static final Map<int, _Pushing> _pushing = {};
}

/// A screen of a run pushed by [RunRoutes.openRun] and not built yet: its
/// navigator, the future that ends when it is closed, and the last row an
/// opening asked of it.
final class _Pushing {
  _Pushing(this.navigator, this.closed, this.focusStepKey);

  final NavigatorState navigator;
  final Future<void> closed;
  String? focusStepKey;
}
