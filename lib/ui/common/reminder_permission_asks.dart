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

import 'cell_reminders.dart';

/// What the diver said, during this run of the application, about the
/// permission of the notifications for the reminders of the age of the
/// cells: in the frame, not in a screen (decision D62 (d): "where 'Not now'
/// lives for the life of the process (in the frame, not in a screen)"),
/// kept in memory only, with no setting and no storage (decision D59 (f):
/// "'Not now' hides the sentence until the next start (kept in memory, no
/// setting)"). `lib/app.dart` provides one, beside the [CellReminders]; it
/// lives as long as the application.
///
/// It holds:
///
/// - [notNow]: the diver touched "Not now" on the notice of a unit;
/// - [askedNotPermitted]: the application asked the phone during this run
///   ([ask]) and the status after the call still did not say "permitted":
///   a refusal, Android that showed nothing (decision D62 (d): "a refusal of
///   the permission looks like 'never asked' in the status, and Android may
///   not show its dialog a second time"), or a request that failed;
/// - [asking]: a call of [ask] runs; a second one asks nothing.
///
/// Those cases cannot be told apart with the interface [CellReminders] as
/// it is: its [CellReminders.status] "changes, and tells its listeners,
/// only when a pass ends with a status that differs from the last one", so
/// a refusal, which leaves the status "not permitted" as it was, tells no
/// one, as a request that failed. So one flag serves for all of them
/// (decision D81, which changes D80 (e)): it hides the notice of every unit
/// until the next start ([noticeHidden]; decision D59 (f): "after a refusal
/// the application asks nothing more by itself"), and it shows the line of
/// the settings under the button, whose words are true in every case: the
/// notifications are still not allowed, and they are turned on in the
/// notification settings of Android. It is not cleared when a new ask
/// starts (the line stays while Android's dialog is up), only by an ask
/// that leaves the status "permitted". The settings keep their button
/// whatever [notNow] is: the diver came to ask (decision D78 (c)).
class ReminderPermissionAsks extends ChangeNotifier {
  bool _notNow = false;
  bool _askedNotPermitted = false;
  bool _asking = false;

  /// Whether the diver touched "Not now" during this run.
  bool get notNow => _notNow;

  /// Whether the application asked the phone during this run and the status
  /// after the last call was not "permitted".
  bool get askedNotPermitted => _askedNotPermitted;

  /// Whether a call of [ask] runs.
  bool get asking => _asking;

  /// Whether the notice of a unit stays hidden until the next start.
  bool get noticeHidden => _notNow || _askedNotPermitted;

  /// The diver touched "Not now": the notice of every unit is hidden until
  /// the next start. Asks nothing of the phone.
  void sayNotNow() {
    if (_notNow) return;
    _notNow = true;
    notifyListeners();
  }

  /// Asks the phone through [reminders] ([CellReminders.askPermission]), on
  /// a touch of the diver on "Allow notifications": once, while no other
  /// call runs (two touches ask once). Completes once the call completes;
  /// [askedNotPermitted] then says whether the status still does not say
  /// "permitted". While the call runs, it keeps what it said before.
  Future<void> ask(CellReminders reminders) async {
    if (_asking) return;
    _asking = true;
    notifyListeners();
    try {
      await reminders.askPermission();
    } finally {
      _asking = false;
      _askedNotPermitted =
          reminders.status.value.permission != ReminderPermission.permitted;
      notifyListeners();
    }
  }
}
