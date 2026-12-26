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

import 'package:flutter/widgets.dart';

import 'calendar_date.dart';

/// The day of today for every screen (decision D43 (k): "the date of today
/// is given by the caller"): the one place of the screens that reads the
/// clock. A screen reads [today] and listens to it; it never reads
/// `DateTime.now()` itself.
///
/// It notifies when the day changes: at local midnight while the
/// application runs (a timer set to just after the next midnight, set again
/// each time it fires), and when the application comes back to the
/// foreground on another day (a timer of Dart can be late while the phone
/// sleeps, so the day is always checked again on a return). A change of the
/// time zone or of the clock of the phone that gives another day, earlier
/// or later, is a new day too.
///
/// The next midnight is computed on the calendar in local time
/// (`DateTime(year, month, day + 1)`), so a change of summer time needs no
/// special case.
class AppDay extends ChangeNotifier with WidgetsBindingObserver {
  /// The day of [now], the clock of the phone by default; tests give a
  /// clock of their own.
  AppDay({DateTime Function() now = DateTime.now})
    : _now = now,
      _today = CalendarDate.fromDateTime(now());

  final DateTime Function() _now;
  CalendarDate _today;
  Timer? _timer;
  bool _started = false;
  bool _disposed = false;

  /// What is added to the next local midnight before the day is read
  /// again, so that the timer never fires on the last instant of the day
  /// before: an engineering margin, not a value of the domain.
  static const Duration afterMidnight = Duration(seconds: 1);

  /// Today, in the local time of the phone.
  CalendarDate get today => _today;

  /// The clock of the screens, read now: one instant. A checklist is
  /// started at such an instant, which gives its date, its time and the
  /// moment of its start alike (`RunsRepository.startAt`), never at
  /// [today], which is read again only at midnight and on a return to the
  /// foreground and can lag behind the clock: a home screen left open
  /// across midnight, a change of the time zone while the application stays
  /// in front (review of round B of his answers of 2026-12-25, S1).
  DateTime now() => _now();

  /// Starts to follow the day: listens to the return of the application to
  /// the foreground and sets the timer of the next midnight. Once only.
  void start() {
    if (_started || _disposed) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  /// Reads the day again: notifies when it changed, then sets the timer of
  /// the next midnight again.
  void _check() {
    if (_disposed) return;
    final now = _now();
    final day = CalendarDate.fromDateTime(now);
    final changed = day != _today;
    _today = day;
    _timer?.cancel();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(midnight.difference(now) + afterMidnight, _check);
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    if (_started) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
