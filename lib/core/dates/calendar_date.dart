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

/// Why a text was refused as a calendar date.
enum CalendarDateError {
  /// The text is empty.
  empty,

  /// The text is not four digits, a hyphen, two digits, a hyphen, two digits.
  wrongShape,

  /// The year is 0000, which is not a year of the calendar.
  yearOutOfRange,

  /// The month is not between 01 and 12.
  monthOutOfRange,

  /// The day does not exist in that month of that year (00, 32, 2026-02-29, ...).
  dayOutOfRange,
}

/// A day of the calendar: a year, a month and a day, with no time and no time zone.
///
/// Its only text form is YYYY-MM-DD in every language (REQUIREMENTS.md,
/// "Platform and distribution": "Dates: YYYY-MM-DD.").
@immutable
class CalendarDate implements Comparable<CalendarDate> {
  const CalendarDate._(this.year, this.month, this.day);

  /// The date [year]-[month]-[day]; throws an [ArgumentError] if that day
  /// does not exist or does not fit in YYYY-MM-DD.
  factory CalendarDate(int year, int month, int day) {
    final error = _check(year, month, day);
    if (error != null) {
      throw ArgumentError(
        '$year-$month-$day is not a calendar date: '
        '${error.name}',
      );
    }
    return CalendarDate._(year, month, day);
  }

  /// The day of [dateTime] as it reads in its own time zone (local or UTC).
  factory CalendarDate.fromDateTime(DateTime dateTime) =>
      CalendarDate(dateTime.year, dateTime.month, dateTime.day);

  /// The first date that YYYY-MM-DD can write.
  static const CalendarDate minimum = CalendarDate._(1, 1, 1);

  /// The last date that YYYY-MM-DD can write.
  static const CalendarDate maximum = CalendarDate._(9999, 12, 31);

  static final RegExp _shape = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$');

  /// The year, from 1 to 9999.
  final int year;

  /// The month, from 1 to 12.
  final int month;

  /// The day of the month, from 1 to the length of the month.
  final int day;

  /// The date if [year]-[month]-[day] exists and fits in YYYY-MM-DD, else null.
  static CalendarDate? tryCreate(int year, int month, int day) =>
      _check(year, month, day) == null
      ? CalendarDate._(year, month, day)
      : null;

  /// Reads exactly YYYY-MM-DD: zero padded, ASCII digits, no space, a real day.
  static ParseResult<CalendarDate, CalendarDateError> parse(String text) {
    if (text.isEmpty) return const Refused(CalendarDateError.empty);
    final match = _shape.firstMatch(text);
    if (match == null) return const Refused(CalendarDateError.wrongShape);
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final error = _check(year, month, day);
    if (error != null) return Refused(error);
    return Parsed(CalendarDate._(year, month, day));
  }

  /// The number of days of [month] in [year], taken from Dart's own calendar
  /// (the proleptic Gregorian calendar of [DateTime]).
  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  static CalendarDateError? _check(int year, int month, int day) {
    if (year < minimum.year || year > maximum.year) {
      return CalendarDateError.yearOutOfRange;
    }
    if (month < 1 || month > 12) return CalendarDateError.monthOutOfRange;
    if (day < 1 || day > daysInMonth(year, month)) {
      return CalendarDateError.dayOutOfRange;
    }
    return null;
  }

  /// Writes the date as YYYY-MM-DD, the same in every language.
  String format() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  /// Local midnight of this day, for widgets that take a [DateTime].
  DateTime toDateTime() => DateTime(year, month, day);

  /// Whether this date comes before [other].
  bool isBefore(CalendarDate other) => compareTo(other) < 0;

  /// Whether this date comes after [other].
  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  /// Whether this date comes before [other].
  bool operator <(CalendarDate other) => compareTo(other) < 0;

  /// Whether this date comes before [other] or is the same day.
  bool operator <=(CalendarDate other) => compareTo(other) <= 0;

  /// Whether this date comes after [other].
  bool operator >(CalendarDate other) => compareTo(other) > 0;

  /// Whether this date comes after [other] or is the same day.
  bool operator >=(CalendarDate other) => compareTo(other) >= 0;

  @override
  int compareTo(CalendarDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => format();
}
