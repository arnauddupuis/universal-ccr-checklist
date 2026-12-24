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

/// The alerts of the phone that can cancel, at the join, the timer alerts of
/// a run that no timer of it may still ring for (round K18; the review of
/// K17, "Should be corrected" 3: a Stop saved, the process killed before
/// its cancel, leaves an alarm pending, which since K17 the start of a new
/// process may also set again). Added beside [TimerAlerts]
/// (lib/ui/common/timer_alerts.dart), whose members it does not change: the
/// start-up gives the same object as both (`StartedTimerAlerts`); alerts
/// that are not one (`NoTimerAlerts`, a double of the tests) are asked
/// nothing more.
///
/// A seam of the frame, beside the others of lib/ui/common, so that the
/// start-up implements it without importing a file of a screen (moved here
/// from lib/ui/run/run_join.dart by the round K20; the review of K18, S5).
/// The run screen asks it (`RunTimersJoin.settle`), which re-exports it.
library;

import 'timer_alerts.dart';

/// See the library comment.
abstract interface class StaleTimerAlerts {
  /// Cancels every timer alert that the phone lists PENDING, that opens the
  /// run [runId], and whose slot is not in [keptSlots]; never one that the
  /// phone shows in the shade, never one that this process asked for and has
  /// not cancelled since (a timer started while the join ran), never an
  /// alert of another run or of no known run, never a notification that is
  /// not a timer alert. Never throws.
  Future<void> cancelStale({required int runId, required Set<int> keptSlots});
}

/// Asks [alerts] to cancel the stale timer alerts of the run [runId]
/// ([StaleTimerAlerts.cancelStale] with [keptSlots]) when they can; alerts
/// that are not [StaleTimerAlerts] are asked nothing. What the join of the
/// run screen calls (`RunTimersJoin.settle`). Never throws when
/// [StaleTimerAlerts.cancelStale] does not.
Future<void> cancelStaleTimerAlerts(
  TimerAlerts alerts, {
  required int runId,
  required Set<int> keptSlots,
}) async {
  if (alerts case final StaleTimerAlerts stale) {
    await stale.cancelStale(runId: runId, keptSlots: keptSlots);
  }
}
