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

/// The interface of the application's local log, and the safe types it takes.
///
/// What may be logged: a message written by a developer in the code, a few
/// [LogField]s, and the type and stack trace of an error. What may never be
/// logged: anything the diver typed or chose (values, names, notes, dates,
/// locations, buddies, checklist texts). The log stays on the phone: nothing
/// is ever sent anywhere.
library;

/// How serious a log entry is.
enum LogLevel {
  /// Detail useful only while developing.
  debug,

  /// A normal event worth keeping (the application started, a file was saved).
  info,

  /// Something unexpected that the application recovered from.
  warning,

  /// An error: something failed.
  error;

  /// The upper-case name written in the log file.
  String get label => name.toUpperCase();
}

/// One structured value attached to a log entry.
///
/// Only the types offered by the constructors are allowed: a count or an
/// identifier, a flag, a value of an enum of the code, and a duration. There
/// is deliberately no constructor for free text or decimals: free text and
/// decimals are what the diver types (values, names, notes). An integer must
/// be a count or a database identifier, never a value the diver entered.
class LogField {
  /// A count or a database identifier, never a value the diver entered.
  LogField.count(String name, int value) : name = _clean(name), text = '$value';

  /// A flag.
  LogField.flag(String name, bool value) : name = _clean(name), text = '$value';

  /// A value of an enum of the code; only its name is written.
  LogField.kind(String name, Enum value)
    : name = _clean(name),
      text = value.name;

  /// A duration measured by the code, such as the time an operation took;
  /// written in milliseconds.
  LogField.duration(String name, Duration value)
    : name = _clean(name),
      text = '${value.inMilliseconds}ms';

  /// The name of the field, written by a developer. Any character other than
  /// a letter, a digit, `_` or `.` is replaced by `_`, so that a line of the
  /// log always reads the same way; building a field never throws.
  final String name;

  /// The value as it is written in the log.
  final String text;

  static final RegExp _notAllowed = RegExp(r'[^A-Za-z0-9_.]');

  static String _clean(String name) =>
      name.isEmpty ? '_' : name.replaceAll(_notAllowed, '_');

  @override
  String toString() => '$name=$text';
}

/// The application's log. Writing must never throw to the caller; a caller
/// that cannot afford an exception (an error handler) still guards the call.
///
/// See the library comment for what may and may not be logged.
abstract interface class AppLog {
  /// Writes one entry, and returns whether it was written to the log's
  /// storage.
  ///
  /// A result of false means that the entry may be lost: a caller that logs
  /// an error must then make it known another way (the error handlers print
  /// it to the console, see `runWithErrorHandlers`).
  ///
  /// [message] is a constant sentence written by a developer; never build it
  /// from what the diver typed. Of [error], only its type is written, because
  /// the text of an error can contain what the diver typed (a parse error
  /// quotes its input). [stackTrace] is written in full: it holds only places
  /// in the code. [time] is when the entry happened, given by a log that
  /// writes entries later (see `DeferredLog`); when it is null, the log takes
  /// the time from its own clock.
  bool log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
    DateTime? time,
  });
}
