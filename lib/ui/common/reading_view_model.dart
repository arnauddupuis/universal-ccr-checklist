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
/// again at [retry].
///
/// - It subscribes to [changes] BEFORE its first read, so that a write that
///   ends while the first read runs is not lost: it asks a second read.
/// - Each read has a number; a read that ends after a later one was asked
///   is dropped, so an old result never replaces a newer one.
/// - [ApplicationDataException] gives [ScreenOpenFailed] (logged where it
///   happened); any other error gives [ScreenReadFailed] and is logged once,
///   with [readFailure] and the error (decision D7: its type, never its
///   text).
/// - A write is never shown by itself: the change signal of the database
///   brings the read that shows it. A screen keeps no number of a cell or
///   of a unit across a deletion (decision D48 (d)): it shows what the last
///   read gave.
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

  /// Subscribes to [changes], then listens to the day, then reads. Never
  /// throws: a failure is a [state]. Called once, when the view model is
  /// created; [retry] calls it again when the subscription failed.
  Future<void> start() async {
    if (_disposed || _starting) return;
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
      if (_disposed) return;
      _subscription = stream.listen((change) {
        if (concerns(change)) unawaited(reload());
      });
    }
    if (!_listensToDay) {
      day.addListener(_onDay);
      _listensToDay = true;
    }
    await reload();
  }

  void _onDay() => unawaited(reload());

  /// Reads again. The result of a read that ends after a later read was
  /// asked is dropped. Never throws.
  Future<void> reload() async {
    if (_disposed) return;
    final number = ++_asked;
    _running++;
    try {
      final data = await read(day.today);
      if (_disposed || number != _asked) return;
      _set(ScreenReady(data));
    } on Object catch (error, stackTrace) {
      if (_disposed || number != _asked) return;
      _fail(error, stackTrace);
    } finally {
      _running--;
    }
  }

  /// Tries again after a failure: subscribes when that had failed, then
  /// reads.
  Future<void> retry() async {
    if (_disposed) return;
    _set(const ScreenLoading());
    await start();
  }

  void _fail(Object error, StackTrace stackTrace) {
    if (_disposed) return;
    if (error is ApplicationDataException) {
      // Logged where it happened, with its stage.
      _set(const ScreenOpenFailed());
      return;
    }
    log.log(LogLevel.error, readFailure, error: error, stackTrace: stackTrace);
    _set(const ScreenReadFailed());
  }

  void _set(ScreenState<T> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    _subscription = null;
    if (_listensToDay) day.removeListener(_onDay);
    super.dispose();
  }
}
