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

import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

/// Whether the phone lets the application post notifications, as the last
/// pass of the reminders read it.
enum ReminderPermission {
  /// No pass has ended yet: not known.
  unknown,

  /// The phone lets the application post notifications.
  permitted,

  /// The phone does not let the application post notifications.
  notPermitted,
}

/// What the reminders of the age of the cells say to a screen, after their
/// last pass.
@immutable
final class ReminderStatus {
  /// A status: [permission], and [waiting] reminders that would be
  /// scheduled or shown if the phone let the application post them.
  const ReminderStatus({required this.permission, required this.waiting});

  /// Before any pass has ended.
  static const ReminderStatus unknown = ReminderStatus(
    permission: ReminderPermission.unknown,
    waiting: 0,
  );

  /// Whether the phone lets the application post notifications.
  final ReminderPermission permission;

  /// How many reminders wait for the permission (decision D43 (w): "the
  /// scheduler reports how many reminders wait for the permission, so that
  /// a screen can explain and ask"). 0 while the permission is given.
  final int waiting;

  /// Whether a screen should explain, in one sentence, and offer to ask for
  /// the permission (decision D40 (l): "The permission is asked when the
  /// first notification would be scheduled, after one sentence of
  /// explanation"): the phone does not permit notifications and reminders
  /// wait for them.
  bool get wantsPermission =>
      permission == ReminderPermission.notPermitted && waiting > 0;

  @override
  bool operator ==(Object other) =>
      other is ReminderStatus &&
      other.permission == permission &&
      other.waiting == waiting;

  @override
  int get hashCode => Object.hash(permission, waiting);

  @override
  String toString() => 'ReminderStatus(${permission.name}, waiting $waiting)';
}

/// The reminders of the age of the cells as the frame and the screens reach
/// them (decision D55 (a): "the permission for the reminders reaches a
/// screen the same way as the deletions: an interface of the frame,
/// implemented by the start-up over the scheduler"). `lib/app.dart`
/// provides one: `context.read<CellReminders>()`.
///
/// In the application it is the object of the start-up
/// (`lib/startup/cell_reminders_wiring.dart`), over the ONE scheduler of the
/// process (decision D45 (s)); the widget tests get [NoCellReminders] unless
/// they give their own. No screen reaches the scheduler, the layer or the
/// phone any other way (docs/step-7/database.md, "How wave 4 wires the
/// scheduler").
///
/// No member throws: a failure is logged by the implementation, by its type
/// (decision D7), and the [status] stays as it was.
///
/// What a screen may do with it:
///
/// - watch [status] (a [ValueListenable]: `ValueListenableBuilder`, or a
///   listener) and draw from it, for instance the sentence of explanation
///   and the button "Allow notifications" while
///   [ReminderStatus.wantsPermission] holds (decision D59 (f));
/// - call [askPermission] from an action of the diver on that button, never
///   by itself (uiux R6.12: "Ask it from a user action");
/// - call [openSystemSettings] from an action of the diver (uiux R6.14).
///
/// What a screen may not do: call [run] (the runner of the frame,
/// `CellRemindersRunner`, is the one caller: once the settings are loaded,
/// on a change of the language shown and on a return to the foreground,
/// decisions D45 (c), D43 (ac)); listen to [unitsTouched] (the runner opens
/// the unit of a touched notification, decision D40 (l)); or wait on a call
/// to draw something: a call can take as long as a pass.
abstract interface class CellReminders {
  /// What the last pass that ended said. [ReminderStatus.unknown] until the
  /// first pass ends. It changes, and tells its listeners, only when a pass
  /// ends with a status that differs from the last one: a pass asked by
  /// [run], by [askPermission], or by a change of the data that concerns
  /// the reminders (a unit, a cell, a level, the shipped content). A pass
  /// that fails leaves it as it was.
  ValueListenable<ReminderStatus> get status;

  /// Runs one pass in the language [shown]: every reminder is scheduled
  /// again, its words in that language (decision D40 (l)). The language is
  /// kept for the passes that the changes of the data bring until the next
  /// call. Completes once the pass has ended, or failed (logged).
  Future<void> run(Locale shown);

  /// Asks the phone, through its own dialog, to let the application post
  /// notifications, then runs a pass, which schedules or shows what waited
  /// for the permission (decision D41 (l)). For a screen, after its one
  /// sentence of explanation and on an action of the diver (decision D40
  /// (l); uiux R6.12). Completes once the pass has ended; [status] then
  /// says what the diver answered.
  Future<void> askPermission();

  /// Opens the settings of the notifications of this application in the
  /// settings of the phone (uiux R6.14; decision D44 (r)). Completes once
  /// the phone has been asked, with true when it was asked without a
  /// failure, and false when it failed (logged) or when nothing can open
  /// them: the screen then says that nothing opened (decisions D62 (d),
  /// D78 (d)). What the diver changes there is read by the pass of the next
  /// return to the foreground.
  Future<bool> openSystemSettings();

  /// The units whose notification the diver touched (decision D40 (l): "A
  /// touch on a notification opens the unit of the cell"), each by its
  /// identifier, the touch that started the application first. A touch
  /// whose notification opens no unit is not given. Touches that come while
  /// no one listens are kept for the next listener. For the runner of the
  /// frame only.
  Stream<int> get unitsTouched;
}

/// [CellReminders] that does nothing: no pass, no permission asked, no
/// settings opened (false), no touch, and a [status] that stays
/// [ReminderStatus.unknown]. What
/// `UniversalCcrChecklistApp` provides when it is given none: the widget
/// tests that do not test the reminders (decision D59 (b)). The application
/// started by `startApplication` always gets the start-up's.
final class NoCellReminders implements CellReminders {
  /// Reminders that do nothing.
  const NoCellReminders();

  @override
  ValueListenable<ReminderStatus> get status => const _UnknownStatus();

  @override
  Future<void> run(Locale shown) async {}

  @override
  Future<void> askPermission() async {}

  @override
  Future<bool> openSystemSettings() async => false;

  @override
  Stream<int> get unitsTouched => const Stream<int>.empty();
}

/// A status that is always [ReminderStatus.unknown] and tells no one.
final class _UnknownStatus implements ValueListenable<ReminderStatus> {
  const _UnknownStatus();

  @override
  ReminderStatus get value => ReminderStatus.unknown;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
