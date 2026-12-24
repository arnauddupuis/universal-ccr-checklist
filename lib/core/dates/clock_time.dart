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

import 'parse_result.dart';

/// Why a text was refused as a time of day.
enum ClockTimeError {
  /// The text is empty.
  empty,

  /// The text is not two digits, a colon, two digits.
  wrongShape,

  /// The hours are not between 00 and 23.
  hourOutOfRange,

  /// The minutes are not between 00 and 59.
  minuteOutOfRange,
}

/// A time of day in hours and minutes, with no date and no time zone.
///
/// Its text form here is HH:MM, on 24 hours, zero padded, the same in every
/// language. That format is a proposal waiting for Arnaud's answer, not a
/// requirement: REQUIREMENTS.md gives a format for dates ("Dates: YYYY-MM-DD.")
/// but none for a time of day, and the plan's default P2 only makes the time
/// of a run editable.
@immutable
class ClockTime implements Comparable<ClockTime> {
  const ClockTime._(this.hour, this.minute);

  /// The time [hour]:[minute]; throws an [ArgumentError] if it does not exist.
  factory ClockTime(int hour, int minute) {
    final error = _check(hour, minute);
    if (error != null) {
      throw ArgumentError('$hour:$minute is not a time of day: ${error.name}');
    }
    return ClockTime._(hour, minute);
  }

  /// The hours and minutes of [dateTime] as they read in its own time zone.
  factory ClockTime.fromDateTime(DateTime dateTime) =>
      ClockTime._(dateTime.hour, dateTime.minute);

  static final RegExp _shape = RegExp(r'^([0-9]{2}):([0-9]{2})$');

  /// The hours, from 0 to 23.
  final int hour;

  /// The minutes, from 0 to 59.
  final int minute;

  /// The time if [hour]:[minute] exists, else null.
  static ClockTime? tryCreate(int hour, int minute) =>
      _check(hour, minute) == null ? ClockTime._(hour, minute) : null;

  /// Reads exactly HH:MM: two ASCII digits each, zero padded, on 24 hours.
  static ParseResult<ClockTime, ClockTimeError> parse(String text) {
    if (text.isEmpty) return const Refused(ClockTimeError.empty);
    final match = _shape.firstMatch(text);
    if (match == null) return const Refused(ClockTimeError.wrongShape);
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final error = _check(hour, minute);
    if (error != null) return Refused(error);
    return Parsed(ClockTime._(hour, minute));
  }

  static ClockTimeError? _check(int hour, int minute) {
    if (hour < 0 || hour >= Duration.hoursPerDay) {
      return ClockTimeError.hourOutOfRange;
    }
    if (minute < 0 || minute >= Duration.minutesPerHour) {
      return ClockTimeError.minuteOutOfRange;
    }
    return null;
  }

  /// Writes the time as HH:MM, the same in every language.
  String format() =>
      '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';

  /// Whether this time comes before [other] in the same day.
  bool isBefore(ClockTime other) => compareTo(other) < 0;

  /// Whether this time comes after [other] in the same day.
  bool isAfter(ClockTime other) => compareTo(other) > 0;

  @override
  int compareTo(ClockTime other) {
    if (hour != other.hour) return hour.compareTo(other.hour);
    return minute.compareTo(other.minute);
  }

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => format();
}
