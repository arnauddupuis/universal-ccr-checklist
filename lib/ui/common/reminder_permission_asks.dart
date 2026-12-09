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
///   ([ask]) and a pass of the reminders that ENDED during that call said
///   "not permitted": Android was reached and did not allow them (decision
///   D80 (e)). Never after a request that failed, which runs no pass;
/// - [asking]: a call of [ask] runs; a second one asks nothing.
///
/// How a pass that ended is known, with the interface [CellReminders] as it
/// is: its [CellReminders.status] "changes, and tells its listeners, only
/// when a pass ends with a status that differs from the last one". So [ask]
/// listens to the status during the call: a status told during the call is
/// a pass that ended. A pass that ends with the SAME status as before (not
/// permitted, the same reminders waiting) tells no one, and cannot be told
/// apart from a request that failed and ran no pass: in that case nothing
/// is known, and [askedNotPermitted] keeps what it said before the call
/// (decision D80 (e): "if it cannot be known without changing it, show
/// nothing in that case").
///
/// After "Not now", or after any ask that left the status not permitted
/// (a refusal, Android that showed nothing, or a request that failed), the
/// notice of every unit is hidden until the next start ([noticeHidden];
/// decision D59 (f): "after a refusal the application asks nothing more by
/// itself"). The settings keep their button whatever [notNow] is: the diver
/// came to ask (decision D78 (c)).
class ReminderPermissionAsks extends ChangeNotifier {
  bool _notNow = false;
  bool _askedNotPermitted = false;
  bool _askedLeftNotPermitted = false;
  bool _asking = false;

  /// Whether the diver touched "Not now" during this run.
  bool get notNow => _notNow;

  /// Whether the application asked the phone during this run and a pass
  /// that ended during the call said "not permitted" (the last such call
  /// that told something).
  bool get askedNotPermitted => _askedNotPermitted;

  /// Whether a call of [ask] runs.
  bool get asking => _asking;

  /// Whether the notice of a unit stays hidden until the next start.
  bool get noticeHidden => _notNow || _askedLeftNotPermitted;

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
  /// [askedNotPermitted] then says whether a pass that ended during the
  /// call said "not permitted", and keeps what it said when no pass told
  /// anything.
  Future<void> ask(CellReminders reminders) async {
    if (_asking) return;
    _asking = true;
    notifyListeners();
    // A status told during the call: a pass that ended.
    var passEnded = false;
    void listen() => passEnded = true;
    reminders.status.addListener(listen);
    try {
      await reminders.askPermission();
    } finally {
      reminders.status.removeListener(listen);
      _asking = false;
      final after = reminders.status.value.permission;
      _askedLeftNotPermitted = after != ReminderPermission.permitted;
      if (passEnded || after == ReminderPermission.permitted) {
        _askedNotPermitted = after == ReminderPermission.notPermitted;
      }
      notifyListeners();
    }
  }
}
