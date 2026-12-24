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

/// Whole months and whole years on the calendar, with no clock
/// (docs/step-7/rules.md, R7; decision E of milestone M3).
///
/// When the day reached does not exist in its month (a start on the 31st
/// plus a number of months that reaches a month of 30 days), the date is the
/// last day of that month: the earlier of the two candidates, so that a
/// warning never comes late. The number of months in a year and the length
/// of each month are Dart's own calendar.
library;

import '../core/dates/calendar_date.dart';
import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'general_rules.dart';

/// A whole number of months or of years.
final class CalendarCount extends FormatValue {
  /// [count] months, or years when [years].
  const CalendarCount(this.count, {required this.years});

  /// [number] in [unit] when it is a whole number of months or of years;
  /// null otherwise.
  static CalendarCount? of(ExactDecimal number, FormatUnit unit) {
    if (unit != FormatUnit.months && unit != FormatUnit.years) return null;
    final whole = wholeNumber(number);
    if (whole == null) return null;
    return CalendarCount(whole, years: unit == FormatUnit.years);
  }

  /// The number.
  final BigInt count;

  /// Years when true, months when false.
  final bool years;

  /// The same count, backwards.
  CalendarCount operator -() => CalendarCount(-count, years: years);

  @override
  List<Object?> get props => [count, years];
}

/// [start] plus [count] on the calendar, or null when the date reached is
/// outside the dates that YYYY-MM-DD can write.
CalendarDate? addCount(CalendarDate start, CalendarCount count) {
  final perYear = BigInt.from(DateTime.monthsPerYear);
  final first = BigInt.from(DateTime.january);
  var months = BigInt.from(start.year) * perYear + BigInt.from(start.month);
  months -= first;
  months += count.years ? count.count * perYear : count.count;
  if (months.isNegative) return null;
  final year = months ~/ perYear;
  final month = (months % perYear + first).toInt();
  if (year < BigInt.from(CalendarDate.minimum.year) ||
      year > BigInt.from(CalendarDate.maximum.year)) {
    return null;
  }
  return lastDayAtMost(year.toInt(), month, BigInt.from(start.day));
}

/// The day after [date] on the calendar, or null after the last date that
/// YYYY-MM-DD can write. One day is the step of the calendar itself, not a
/// value of a sheet: written [BigInt.one], as the one of a fraction is
/// (rules.md, 2.7).
CalendarDate? dayAfter(CalendarDate date) {
  final length = CalendarDate.daysInMonth(date.year, date.month);
  if (date.day < length) {
    return lastDayAtMost(
      date.year,
      date.month,
      BigInt.from(date.day) + BigInt.one,
    );
  }
  // The last day of its month: the first day of the month after it.
  return addCount(
    CalendarDate(date.year, date.month, CalendarDate.minimum.day),
    CalendarCount(BigInt.one, years: false),
  );
}

/// The date [year]-[month]-[day], or the last day of that month when it has
/// fewer days than [day]. [day] must be one or more.
CalendarDate lastDayAtMost(int year, int month, BigInt day) {
  final length = CalendarDate.daysInMonth(year, month);
  final kept = day < BigInt.from(length) ? day.toInt() : length;
  return CalendarDate(year, month, kept);
}
