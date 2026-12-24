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

import 'package:flutter/foundation.dart';

import '../../navigation/route_arguments.dart';

/// The alerts of the phone at the end of a timer (REQUIREMENTS.md, "End of
/// a timer": "the application shows it, vibrates and plays a sound [...]
/// The phone also alerts when the application is in the background or the
/// phone is locked"), behind a frame interface that the screens hold
/// (decision D55: a screen imports no platform code; the start-up builds
/// the implementation over the notifications of the phone and hands it to
/// the frame, task A).
///
/// The screens never compute a key of a notification: they name a timer by
/// its [TimerAlert.slot], and the implementation maps it into the range of
/// keys kept for timers (`NotificationKey.othersMinimum` and above:
/// decision D41 (f)). Every text the diver reads (title, body) is given by
/// the caller, from the texts of the application.
abstract interface class TimerAlerts {
  /// What the phone can do now. Read again by [refresh] (the screen calls it
  /// when the application comes back to the front: the diver may have
  /// changed a permission in the settings of the phone).
  ValueListenable<TimerAlertReach> get reach;

  /// Reads again what the phone permits, and updates [reach].
  Future<void> refresh();

  /// Asks the phone to alert at [alert]'s end: the notification is shown,
  /// with its sound and its vibration, at [TimerAlert.endsAt], also when the
  /// application is in the background or the phone is locked when
  /// [TimerAlertReach.alertsWhenLocked] holds. A second call for the same
  /// slot replaces the first. Never throws for a refusal of the phone: it
  /// says what it did.
  Future<TimerAlertScheduled> scheduleEnd(TimerAlert alert);

  /// Shows [alert] now, with its sound and its vibration (the end of a
  /// timer reached while the screen is in front). Returns whether the phone
  /// took it.
  Future<bool> showNow(TimerAlert alert);

  /// Cancels what was scheduled or shown for [slot]; nothing when there is
  /// none.
  Future<void> cancel(int slot);

  /// Cancels every alert of every timer: at the closing of a run (complete,
  /// abort, cancel).
  Future<void> cancelAll();

  /// Asks the diver for the permission to show notifications, then updates
  /// [reach].
  Future<void> askNotifications();

  /// Opens the screen of the phone where the diver allows the alarms at an
  /// exact time; [reach] is read again on [refresh].
  Future<void> openExactAlarmSettings();
}

/// What the phone can do at the end of a timer.
enum TimerAlertReach {
  /// What the phone does at the end of a timer is not known: this build
  /// alerts through nothing of the phone ([NoTimerAlerts]), or the first
  /// read of the permissions of the phone has not answered yet, or it
  /// failed (lib/startup/timer_alerts_wiring.dart). The screen says that the
  /// application does not know whether the phone will sound, vibrate or
  /// alert at the end of a timer, and that the end is shown on the screen
  /// (timerReachNotAvailable).
  notAvailable,

  /// The diver has not permitted notifications: no alert outside the
  /// screen.
  notificationsRefused,

  /// Notifications are permitted, alarms at an exact time are not: the
  /// phone may alert late, when the application is in the background or
  /// the phone is locked. The screen says so.
  exactAlarmsRefused,

  /// The phone alerts at the end, also in the background and locked.
  alertsWhenLocked,
}

/// What [TimerAlerts.scheduleEnd] did.
enum TimerAlertScheduled {
  /// Scheduled at the exact instant.
  exact,

  /// Scheduled, but the phone may deliver it late.
  inexact,

  /// Not scheduled: nothing of the phone will alert (not permitted, not
  /// available, or [TimerAlert.endsAt] already passed).
  notScheduled,
}

/// One alert of the end of a timer.
@immutable
final class TimerAlert {
  /// The alert of the timer [slot], at [endsAt].
  const TimerAlert({
    required this.slot,
    required this.endsAt,
    required this.title,
    required this.body,
  });

  /// Which timer: the NUMBER OF ITS ROW in the view of the run,
  /// `RunRowView.number` (every timed step has one: a step is numbered
  /// among the steps and reminders of the frozen list, from 1, the same on
  /// every screen). One run is in progress at a time, so the number names
  /// one timer. The caller takes it from the view and never computes it;
  /// the implementation maps it to a key of the phone. **A timed row whose
  /// number is null gets no alert:** the caller makes no [TimerAlert] for
  /// it, schedules and shows nothing, and never invents a slot.
  final int slot;

  /// When the timer ends, as an instant (stored and compared in UTC).
  final DateTime endsAt;

  /// The title of the notification, in the language of the application.
  final String title;

  /// Its body.
  final String body;

  @override
  bool operator ==(Object other) =>
      other is TimerAlert &&
      other.slot == slot &&
      other.endsAt.isAtSameMomentAs(endsAt) &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode =>
      Object.hash(slot, endsAt.microsecondsSinceEpoch, title, body);

  @override
  String toString() => 'TimerAlert($slot, ${endsAt.toUtc()})';
}

/// The alerts of a build that alerts through nothing of the phone: the
/// default of the frame and of the widget tests, until task A gives the
/// implementation over the notifications. It says so ([reach] is
/// [TimerAlertReach.notAvailable]), schedules nothing, shows nothing.
final class NoTimerAlerts implements TimerAlerts {
  /// No alerts.
  NoTimerAlerts();

  final ValueNotifier<TimerAlertReach> _reach = ValueNotifier(
    TimerAlertReach.notAvailable,
  );

  @override
  ValueListenable<TimerAlertReach> get reach => _reach;

  @override
  Future<void> refresh() async {}

  @override
  Future<TimerAlertScheduled> scheduleEnd(TimerAlert alert) async =>
      TimerAlertScheduled.notScheduled;

  @override
  Future<bool> showNow(TimerAlert alert) async => false;

  @override
  Future<void> cancel(int slot) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> askNotifications() async {}

  @override
  Future<void> openExactAlarmSettings() async {}
}

/// The touches of the diver on the alerts of the timers, as the frame
/// reaches them (decision D62 (e): the ONE dispatcher of the touches of the
/// start-up hands the touches of the timer alerts to their implementation,
/// task A). Added by task A beside [TimerAlerts], whose members it does not
/// change: the start-up gives the same object as both.
abstract interface class TimerAlertTouches {
  /// The run whose timer alert the diver touched, as the route of its
  /// screen: given only while that run is the run in progress (a touch on
  /// the alert of a run that is closed or gone gives nothing). The code of
  /// the frame that opens it (task G, which owns the route of the run
  /// screen) listens once for the life of the application; each touch is
  /// given to one listener only, and a touch that comes while nothing
  /// listens (the touch that launched the application) is kept for the
  /// next listener.
  Stream<RunRoute> get runsTouched;
}

/// No touches: the default of the frame and of the widget tests.
final class NoTimerAlertTouches implements TimerAlertTouches {
  /// No touches.
  const NoTimerAlertTouches();

  @override
  Stream<RunRoute> get runsTouched => const Stream<RunRoute>.empty();
}
