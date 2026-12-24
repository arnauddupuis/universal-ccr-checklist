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

import '../../core/dates/calendar_date.dart';
import '../../core/dates/parse_result.dart';

/// The manufacture date of a cell: a month, with or without a day.
///
/// REQUIREMENTS.md, "O2 cells": "On my cells the manufacture date is just a
/// year and a month, with no day (for example `2026-08`)." Its text form is
/// YYYY-MM, or YYYY-MM-DD when the day is known. What a missing day means for
/// a limit is a rule of milestone M3, not of this class.
@immutable
class ManufactureDate {
  const ManufactureDate._(this.year, this.month, this.day);

  /// A month with no day; throws an [ArgumentError] if it does not exist.
  factory ManufactureDate.month(int year, int month) {
    // The first day of the month exists exactly when the month does.
    CalendarDate(year, month, 1);
    return ManufactureDate._(year, month, null);
  }

  /// A full date.
  factory ManufactureDate.day(CalendarDate date) =>
      ManufactureDate._(date.year, date.month, date.day);

  static final RegExp _month = RegExp(r'^([0-9]{4})-([0-9]{2})$');

  /// The year.
  final int year;

  /// The month, from 1 to 12.
  final int month;

  /// The day of the month, or null when only the month is known.
  final int? day;

  /// The full date, or null when only the month is known.
  CalendarDate? get date =>
      day == null ? null : CalendarDate(year, month, day!);

  /// Reads YYYY-MM or YYYY-MM-DD; null for anything else.
  static ManufactureDate? tryParse(String text) {
    final month = _month.firstMatch(text);
    if (month != null) {
      final y = int.parse(month.group(1)!);
      final m = int.parse(month.group(2)!);
      if (CalendarDate.tryCreate(y, m, 1) == null) return null;
      return ManufactureDate._(y, m, null);
    }
    final parsed = CalendarDate.parse(text);
    return switch (parsed) {
      Parsed(:final value) => ManufactureDate.day(value),
      Refused() => null,
    };
  }

  /// YYYY-MM, or YYYY-MM-DD when the day is known.
  String format() {
    final d = date;
    if (d != null) return d.format();
    return '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}';
  }

  @override
  bool operator ==(Object other) =>
      other is ManufactureDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => format();
}
