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

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'app_log.dart';

/// Gives the current time; injected so that tests control it.
typedef LogClock = DateTime Function();

/// An [AppLog] that appends lines to a file of a directory given by the
/// caller, capped in size and rotated.
///
/// The current file is [fileName]; when the next entry would make it larger
/// than [maxFileBytes], it becomes `<fileName>.1`, the older files move one
/// number up, and the file numbered past [backupFiles] is deleted. The log
/// therefore never holds more than about `maxFileBytes * (backupFiles + 1)`
/// bytes. An entry larger than [maxFileBytes] on its own is cut to fit.
///
/// Writes are synchronous, so that an entry is on disk before a crash that
/// follows it, and never throw: [log] returns false, the failure is counted
/// in [failedWrites], kept in [lastFailure] and, in debug, printed to the
/// console. A rotation that fails (an older file cannot be moved or deleted)
/// does not stop the log: the current file is deleted and the log starts it
/// again; such failures are counted in [failedRotations]. Nothing is ever
/// sent anywhere. What may be logged is said in `app_log.dart`.
class FileLog implements AppLog {
  /// Creates a log in [directory], which is created on the first write if it
  /// does not exist. [clock] gives the time written on each entry.
  ///
  /// The sizes are engineering defaults for a phone, not values of the
  /// checklist: 256 KiB per file and two older files.
  FileLog({
    required this.directory,
    required this.clock,
    this.fileName = 'app.log',
    this.maxFileBytes = 256 * 1024,
    this.backupFiles = 2,
    this.debugMode = kDebugMode,
    void Function(String message)? console,
  }) : _console = console ?? debugPrint {
    // Real checks, not asserts: asserts are removed from a release build, and
    // a cap that cannot hold the cut marker would lose every long entry.
    if (maxFileBytes <= _cutMarker.length) {
      throw ArgumentError.value(
        maxFileBytes,
        'maxFileBytes',
        'must be larger than ${_cutMarker.length}',
      );
    }
    if (backupFiles < 0) {
      throw ArgumentError.value(backupFiles, 'backupFiles', 'must be >= 0');
    }
  }

  /// The directory that holds the log files.
  final Directory directory;

  /// Gives the time of each entry.
  final LogClock clock;

  /// The name of the current file; older files add `.1`, `.2`, and so on.
  final String fileName;

  /// The largest size of one file, in bytes.
  final int maxFileBytes;

  /// How many older files are kept.
  final int backupFiles;

  /// Whether a failure to write is also printed to the console.
  final bool debugMode;

  final void Function(String message) _console;

  int _failedWrites = 0;
  int _failedRotations = 0;
  Object? _lastFailure;

  static const String _cutMarker = ' [cut]\n';

  /// How many entries could not be written since this log was created.
  int get failedWrites => _failedWrites;

  /// How many rotations failed since this log was created; after each one,
  /// the current file was started again and the older entries it held lost.
  int get failedRotations => _failedRotations;

  /// The last error met while writing or rotating, or null if there was none.
  Object? get lastFailure => _lastFailure;

  /// The current file of the log.
  File get currentFile => _file(0);

  File _file(int index) => File(
    '${directory.path}${Platform.pathSeparator}$fileName'
    '${index == 0 ? '' : '.$index'}',
  );

  @override
  bool log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
    DateTime? time,
  }) {
    try {
      final bytes = _fit(
        utf8.encode(
          formatEntry(
            time ?? clock(),
            level,
            message,
            fields: fields,
            error: error,
            stackTrace: stackTrace,
          ),
        ),
      );
      final file = currentFile;
      final size = file.existsSync() ? file.lengthSync() : 0;
      if (size > 0 && size + bytes.length > maxFileBytes) {
        _rotateOrStartAgain();
      }
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }
      currentFile.writeAsBytesSync(bytes, mode: FileMode.append, flush: true);
      return true;
    } catch (failure) {
      _failedWrites++;
      _lastFailure = failure;
      if (debugMode) {
        _console('FileLog: could not write an entry: $failure');
      }
      return false;
    }
  }

  void _rotateOrStartAgain() {
    try {
      _rotate();
    } catch (failure) {
      _failedRotations++;
      _lastFailure = failure;
      if (debugMode) {
        _console(
          'FileLog: could not rotate, starting the file again: $failure',
        );
      }
      // If the current file cannot be deleted either, the write that follows
      // fails and is counted in failedWrites.
      final file = currentFile;
      if (file.existsSync()) {
        file.deleteSync();
      }
    }
  }

  List<int> _fit(List<int> bytes) {
    if (bytes.length <= maxFileBytes) {
      return bytes;
    }
    final marker = utf8.encode(_cutMarker);
    var end = maxFileBytes - marker.length;
    // Never cut inside a UTF-8 sequence: continuation bytes are 10xxxxxx.
    while (end > 0 && (bytes[end] & 0xC0) == 0x80) {
      end--;
    }
    return [...bytes.sublist(0, end), ...marker];
  }

  void _rotate() {
    if (backupFiles == 0) {
      currentFile.deleteSync();
      return;
    }
    final oldest = _file(backupFiles);
    if (oldest.existsSync()) {
      oldest.deleteSync();
    }
    for (var index = backupFiles - 1; index >= 0; index--) {
      final file = _file(index);
      if (file.existsSync()) {
        file.renameSync(_file(index + 1).path);
      }
    }
  }

  /// Returns the whole log as text, oldest entry first.
  ///
  /// Missing files count as empty, and so does a directory that is missing or
  /// is not a directory: an empty or short result does not prove that nothing
  /// else was logged, since the files may have been removed, or the writes
  /// may have failed. A screen that shows the log must also show
  /// [failedWrites] and [failedRotations]. A log file that exists but cannot
  /// be read throws a [FileSystemException].
  String readAll() {
    final text = StringBuffer();
    for (var index = backupFiles; index >= 0; index--) {
      final file = _file(index);
      if (FileSystemEntity.typeSync(file.path) !=
          FileSystemEntityType.notFound) {
        text.write(utf8.decode(file.readAsBytesSync(), allowMalformed: true));
      }
    }
    return text.toString();
  }

  /// Formats one entry as written in the file: a first line with the time in
  /// UTC (ISO 8601), the level, the message with its line breaks escaped, the
  /// fields and the type of the error; then the stack trace, each of its
  /// lines indented by two spaces.
  @visibleForTesting
  static String formatEntry(
    DateTime time,
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
  }) {
    final line = StringBuffer()
      ..write(time.toUtc().toIso8601String())
      ..write(' ')
      ..write(level.label)
      ..write(' ')
      ..write(_oneLine(message));
    for (final field in fields) {
      line
        ..write(' ')
        ..write(field);
    }
    if (error != null) {
      line
        ..write(' error=')
        ..write(error.runtimeType);
    }
    line.write('\n');
    if (stackTrace != null) {
      for (final frame in const LineSplitter().convert('$stackTrace')) {
        if (frame.isNotEmpty) {
          line
            ..write('  ')
            ..write(frame)
            ..write('\n');
        }
      }
    }
    return line.toString();
  }

  static String _oneLine(String text) => text
      .replaceAll('\\', r'\\')
      .replaceAll('\r', r'\r')
      .replaceAll('\n', r'\n');
}
