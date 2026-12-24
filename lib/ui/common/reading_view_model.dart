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

import 'package:material_ui/material_ui.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/repositories/units_repository.dart'
    show CalendarDate, DataChange;
import '../../startup/application_data.dart';

/// Where a screen that reads the diver's data stands.
sealed class ScreenState<T> {
  const ScreenState();
}

/// The first read has not ended yet.
final class ScreenLoading<T> extends ScreenState<T> {
  /// Loading.
  const ScreenLoading();
}

/// The data, as the last read gave it.
final class ScreenReady<T> extends ScreenState<T> {
  /// Ready, with [data].
  const ScreenReady(this.data);

  /// What the last read gave.
  final T data;
}

/// The data of the application could not be opened: the failure screen
/// (`DataFailureView`) stands in place of the screen. Already logged where
/// it happened.
final class ScreenOpenFailed<T> extends ScreenState<T> {
  /// Could not be opened.
  const ScreenOpenFailed();
}

/// The one row that this screen reads (a unit, a cell, a level) is gone:
/// deleted, by this screen or another one. Final: the view model reads it
/// no more, even when a new row later takes the same number (decision D48
/// (d)). Only a view model of one row ([RowReadingViewModel], whose
/// [RowReadingViewModel.isGone] says so) reaches it; the screen says that
/// the row no longer exists (`goneText`).
final class ScreenGone<T> extends ScreenState<T> {
  /// Gone.
  const ScreenGone();
}

/// The data opened, but the read of this screen failed: the screen says so
/// and offers to try again. A failed read after data was shown replaces it:
/// old warnings are never kept on the screen as if they were current
/// (decision D44 (e)).
final class ScreenReadFailed<T> extends ScreenState<T> {
  /// The read failed.
  const ScreenReadFailed();
}

/// The base of the view model of every screen that reads the diver's data:
/// it reads [read] once at [start], again on each change of the database
/// that [concerns] the screen, again when the day changes ([AppDay]), and
/// again at [retry]. A screen of a list extends it; a screen of ONE row (a
/// unit, a cell, a level) extends [RowReadingViewModel], which must say when
/// the row is gone.
///
/// - It subscribes to [changes] BEFORE its first read, so that a write that
///   ends while the first read runs is not lost.
/// - The changes that arrive while a read runs give ONE more read, when it
///   ends, however many they are; the read that ends is shown meanwhile, so
///   that a screen never stays on [ScreenLoading] while changes keep
///   coming.
/// - A new day, [reload] and [retry] start a read at once. Each read has a
///   number; a read that ends after a later one was started is dropped,
///   whether it succeeded or failed, so an old result never replaces a newer
///   one: a read of the day before never shows its warnings after midnight.
/// - [ApplicationDataException] gives [ScreenOpenFailed] (logged where it
///   happened); any other error gives [ScreenReadFailed] and is logged once,
///   with [readFailure] and the error (decision D7: its type, never its
///   text). An error on the change signal is a failed read too, and so is
///   a change signal that closes (logged as a warning: the data closes it
///   when it closes the database): the subscription is cancelled, the
///   running read is dropped, and [retry] or a new day subscribes again
///   before it reads, so that a screen never stays on data that no change
///   can refresh (decision D53 (f)).
/// - A write is never shown by itself: the change signal of the database
///   brings the read that shows it.
/// - A view model of ONE row ([RowReadingViewModel]) says by its
///   [RowReadingViewModel.isGone], which it must write, when a read found
///   the row gone. The base then stops for good: it shows [ScreenGone],
///   cancels the subscription, no longer listens to the day, and reads
///   nothing more, not even at [retry]. The number of a deleted row can be
///   given again to a new row (decision D48 (d)): a screen never shows
///   another row under the number it was opened with. A view model of a
///   list never says gone; it shows what the last read gave.
/// - After [dispose], the subscription is cancelled, the day is no longer
///   listened to, and nothing is notified.
abstract class ReadingViewModel<T> extends ChangeNotifier {
  /// A view model that reads on [day] and logs a failed read to [log].
  ReadingViewModel({required this.day, required this.log});

  /// Today, for every read.
  final AppDay day;

  /// The log of the application.
  final AppLog log;

  ScreenState<T> _state = const ScreenLoading();
  StreamSubscription<DataChange>? _subscription;
  bool _listensToDay = false;
  bool _starting = false;
  bool _disposed = false;
  bool _gone = false;
  bool _changedMeanwhile = false;
  int _asked = 0;
  int _running = 0;

  /// Where the screen stands.
  ScreenState<T> get state => _state;

  /// Whether a read is running: the screen may show what it has meanwhile.
  bool get reading => _running > 0;

  /// The sentence that the log gets when a read fails: fixed, with no value
  /// of the diver in it.
  String get readFailure;

  /// The change signal of the database (`UnitsRepository.changes`, ...).
  /// Throws [ApplicationDataException] when the data cannot be opened.
  Future<Stream<DataChange>> changes();

  /// Whether [change] can change what this screen shows: the screen reads
  /// again only then (decision D45 (l)).
  bool concerns(DataChange change);

  /// Reads what the screen shows on [today].
  Future<T> read(CalendarDate today);

  /// Whether [data] says that the row is gone: never for a list; a
  /// [RowReadingViewModel] asks its own `isGone`.
  bool _goneIn(T data) => false;

  bool get _stopped => _disposed || _gone;

  /// Subscribes to [changes], then listens to the day, then reads. Never
  /// throws: a failure is a [state]. Called once, when the view model is
  /// created; [retry] calls it again when the subscription failed.
  Future<void> start() async {
    if (_stopped || _starting) return;
    if (_subscription == null) {
      _starting = true;
      final Stream<DataChange> stream;
      try {
        stream = await changes();
      } on Object catch (error, stackTrace) {
        _starting = false;
        _fail(error, stackTrace);
        return;
      }
      _starting = false;
      if (_stopped) return;
      _subscription = stream.listen(
        (change) {
          if (concerns(change)) _changed();
        },
        onError: (Object error, StackTrace stackTrace) =>
            _signalFailed(error, stackTrace),
        // A signal that closes brings no more change: what the screen
        // shows could stay old for ever (decision D53 (f)).
        onDone: () => _signalFailed(
          const ChangeSignalClosed(),
          StackTrace.current,
          level: LogLevel.warning,
        ),
      );
    }
    if (!_listensToDay) {
      day.addListener(_onDay);
      _listensToDay = true;
    }
    await reload();
  }

  /// A new day: a read on it, after subscribing again when the change
  /// signal had failed or closed, so that the screen does not show the new
  /// day with no change ever read again (decision D53 (f)).
  void _onDay() => unawaited(_subscription == null ? start() : reload());

  /// A change that concerns the screen: a read now, or one more read when
  /// the running ones end.
  void _changed() {
    if (_stopped) return;
    if (_running > 0) {
      _changedMeanwhile = true;
      return;
    }
    unawaited(reload());
  }

  /// The change signal failed or closed: what the screen shows may be old.
  /// The running read is dropped, the subscription cancelled; [retry] and
  /// a new day subscribe again.
  ///
  /// A signal that closes is logged as a warning, not an error: the data
  /// closes it when it closes the database, which is not a failure of the
  /// screen (the end of a run of the application, a test).
  void _signalFailed(
    Object error,
    StackTrace stackTrace, {
    LogLevel level = LogLevel.error,
  }) {
    if (_stopped) return;
    _asked++;
    _changedMeanwhile = false;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _fail(error, stackTrace, level: level);
  }

  /// Reads now. The result of a read that ends after a later read was
  /// started is dropped. Never throws.
  Future<void> reload() async {
    if (_stopped) return;
    final number = ++_asked;
    // This read sees every change kept until now.
    _changedMeanwhile = false;
    _running++;
    try {
      final data = await read(day.today);
      if (_stopped || number != _asked) return;
      if (_goneIn(data)) {
        _stop();
        _set(const ScreenGone());
        return;
      }
      _set(ScreenReady(data));
    } on Object catch (error, stackTrace) {
      if (_stopped || number != _asked) return;
      _fail(error, stackTrace);
    } finally {
      _running--;
      if (_changedMeanwhile && _running == 0 && !_stopped) {
        unawaited(reload());
      }
    }
  }

  /// Tries again after a failure: subscribes when that had failed, then
  /// reads.
  Future<void> retry() async {
    if (_stopped) return;
    _set(const ScreenLoading());
    await start();
  }

  void _fail(
    Object error,
    StackTrace stackTrace, {
    LogLevel level = LogLevel.error,
  }) {
    if (_stopped) return;
    if (error is ApplicationDataException) {
      // Logged where it happened, with its stage.
      _set(const ScreenOpenFailed());
      return;
    }
    log.log(level, readFailure, error: error, stackTrace: stackTrace);
    _set(const ScreenReadFailed());
  }

  void _set(ScreenState<T> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  /// Stops reading for good: no change, no day, no retry reads again.
  void _stop() {
    _gone = true;
    _changedMeanwhile = false;
    unawaited(_subscription?.cancel());
    _subscription = null;
    if (_listensToDay) day.removeListener(_onDay);
    _listensToDay = false;
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    _subscription = null;
    if (_listensToDay) day.removeListener(_onDay);
    _listensToDay = false;
    super.dispose();
  }
}

/// The view model of a screen of ONE row (a unit, a cell, a level): a
/// [ReadingViewModel] that MUST say when a read found its row gone
/// ([isGone]), so that a deleted row is never shown as data, nor a new row
/// that took its number in its place (decisions D48 (d), D53 (h)). Once a
/// read says gone, the base shows [ScreenGone] and reads nothing more.
abstract class RowReadingViewModel<T> extends ReadingViewModel<T> {
  /// A view model of one row that reads on [day] and logs a failed read to
  /// [log].
  RowReadingViewModel({required super.day, required super.log});

  /// Whether [data], what a read gave, says that the one row this screen
  /// reads is gone: a null from `UnitsRepository.unit` or `cell`, or a
  /// value that [read] gives for a `DiverRowGoneException` of that row (the
  /// editor of the levels throws it for a level that is gone).
  bool isGone(T data);

  @override
  bool _goneIn(T data) => isGone(data);
}

/// What the log gets when the change signal of a screen closes: no change
/// can reach the screen any more (decision D53 (f)).
final class ChangeSignalClosed implements Exception {
  /// The signal closed.
  const ChangeSignalClosed();

  @override
  String toString() => 'ChangeSignalClosed';
}
