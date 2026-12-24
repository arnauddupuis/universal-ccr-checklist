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

// Every date in this file is a test fixture, not a shipped value.
//
// PLAT-14. REQUIREMENTS.md, "Platform and distribution": "Dates: YYYY-MM-DD."
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';

ParseResult<CalendarDate, CalendarDateError> refused(CalendarDateError e) =>
    Refused<CalendarDate, CalendarDateError>(e);

ParseResult<CalendarDate, CalendarDateError> parsed(int y, int m, int d) =>
    Parsed<CalendarDate, CalendarDateError>(CalendarDate(y, m, d));

void main() {
  group('parse accepts real dates written YYYY-MM-DD', () {
    final valid = <String, (int, int, int)>{
      '2026-12-05': (2026, 12, 5),
      '2026-01-01': (2026, 1, 1),
      '2026-12-31': (2026, 12, 31),
      '2026-01-31': (2026, 1, 31),
      '2026-04-30': (2026, 4, 30),
      '2026-02-28': (2026, 2, 28),
      '2024-02-29': (2024, 2, 29), // divisible by 4
      '2000-02-29': (2000, 2, 29), // divisible by 400
      '0001-01-01': (1, 1, 1),
      '9999-12-31': (9999, 12, 31),
    };
    valid.forEach((text, ymd) {
      test(text, () {
        expect(CalendarDate.parse(text), parsed(ymd.$1, ymd.$2, ymd.$3));
      });
    });
  });

  group('parse refuses, with the reason', () {
    final invalid = <String, CalendarDateError>{
      '': CalendarDateError.empty,
      '2026-2-5': CalendarDateError.wrongShape,
      '2026-02-5': CalendarDateError.wrongShape,
      '26-02-05': CalendarDateError.wrongShape,
      '02/12/2026': CalendarDateError.wrongShape,
      '2026/12/02': CalendarDateError.wrongShape,
      '2.12.2026': CalendarDateError.wrongShape,
      '12/2/2026': CalendarDateError.wrongShape,
      '20261202': CalendarDateError.wrongShape,
      ' 2026-12-02': CalendarDateError.wrongShape,
      '2026-12-02 ': CalendarDateError.wrongShape,
      '2026-12-02T10:00': CalendarDateError.wrongShape,
      '+2026-12-02': CalendarDateError.wrongShape,
      '12026-12-02': CalendarDateError.wrongShape,
      '2026-012-02': CalendarDateError.wrongShape,
      '２０２６-１２-０２': CalendarDateError.wrongShape, // full-width digits
      '٢٠٢٦-١٢-٠٢': CalendarDateError.wrongShape, // Arabic-Indic digits
      '0000-01-01': CalendarDateError.yearOutOfRange,
      '2026-00-10': CalendarDateError.monthOutOfRange,
      '2026-13-10': CalendarDateError.monthOutOfRange,
      '2026-02-30': CalendarDateError.dayOutOfRange,
      '2026-02-29': CalendarDateError.dayOutOfRange, // not a leap year
      '1900-02-29': CalendarDateError.dayOutOfRange, // divisible by 100 only
      '2026-04-31': CalendarDateError.dayOutOfRange,
      '2026-06-31': CalendarDateError.dayOutOfRange,
      '2026-09-31': CalendarDateError.dayOutOfRange,
      '2026-11-31': CalendarDateError.dayOutOfRange,
      '2026-01-32': CalendarDateError.dayOutOfRange,
      '2026-01-00': CalendarDateError.dayOutOfRange,
    };
    invalid.forEach((text, reason) {
      test('"$text" is ${reason.name}', () {
        expect(CalendarDate.parse(text), refused(reason));
      });
    });
  });

  group('format', () {
    test('writes YYYY-MM-DD, zero padded', () {
      expect(CalendarDate(2026, 2, 5).format(), '2026-02-05');
      expect(CalendarDate(1, 1, 1).format(), '0001-01-01');
      expect(CalendarDate(987, 10, 10).format(), '0987-10-10');
      expect(CalendarDate(2026, 12, 31).toString(), '2026-12-31');
    });

    test(
      'reads back what it writes, on every day of a leap and a common year',
      () {
        for (final year in [2024, 2026]) {
          var day = DateTime.utc(year, 1, 1);
          while (day.year == year) {
            final date = CalendarDate.fromDateTime(day);
            expect(
              CalendarDate.parse(date.format()),
              Parsed<CalendarDate, CalendarDateError>(date),
            );
            day = day.add(const Duration(days: 1));
          }
        }
      },
    );
  });

  group('construction', () {
    test('the constructor refuses a day that does not exist', () {
      expect(() => CalendarDate(2026, 2, 30), throwsArgumentError);
      expect(() => CalendarDate(10000, 1, 1), throwsArgumentError);
      expect(() => CalendarDate(0, 1, 1), throwsArgumentError);
      expect(() => CalendarDate(2026, 13, 1), throwsArgumentError);
    });

    test('tryCreate gives null for a day that does not exist', () {
      expect(CalendarDate.tryCreate(2026, 2, 30), isNull);
      expect(CalendarDate.tryCreate(2024, 2, 29), CalendarDate(2024, 2, 29));
    });

    test('daysInMonth follows the calendar', () {
      expect(CalendarDate.daysInMonth(2026, 2), 28);
      expect(CalendarDate.daysInMonth(2024, 2), 29);
      expect(CalendarDate.daysInMonth(1900, 2), 28);
      expect(CalendarDate.daysInMonth(2000, 2), 29);
      expect(CalendarDate.daysInMonth(2026, 12), 31);
      expect(CalendarDate.daysInMonth(2026, 11), 30);
    });

    test(
      'fromDateTime keeps the day as read, local or UTC, and drops time',
      () {
        expect(
          CalendarDate.fromDateTime(DateTime(2026, 12, 5, 23, 59, 59)),
          CalendarDate(2026, 12, 5),
        );
        expect(
          CalendarDate.fromDateTime(DateTime.utc(2026, 12, 5, 0, 0, 1)),
          CalendarDate(2026, 12, 5),
        );
      },
    );

    test('toDateTime gives local midnight of the day', () {
      expect(CalendarDate(2026, 3, 29).toDateTime(), DateTime(2026, 3, 29));
    });

    test('minimum and maximum are the ends of YYYY-MM-DD', () {
      expect(CalendarDate.minimum.format(), '0001-01-01');
      expect(CalendarDate.maximum.format(), '9999-12-31');
    });
  });

  group('comparison and equality', () {
    final a = CalendarDate(2026, 1, 31);
    final b = CalendarDate(2026, 2, 1);
    final c = CalendarDate(2027, 1, 1);

    test('orders by year, then month, then day', () {
      final list = [c, b, a]..sort();
      expect(list, [a, b, c]);
      expect(CalendarDate(2026, 2, 2).compareTo(b), greaterThan(0));
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.isAfter(a), isFalse);
      expect(a < b, isTrue);
      expect(a <= a, isTrue);
      expect(c > b, isTrue);
      expect(b >= b, isTrue);
      expect(b >= c, isFalse);
    });

    test('two dates of the same day are equal and hash the same', () {
      expect(CalendarDate(2026, 1, 31), a);
      expect(CalendarDate(2026, 1, 31).hashCode, a.hashCode);
      expect(a == b, isFalse);
    });
  });

  test('parse results print and compare by content', () {
    expect(CalendarDate.parse('2026-12-05').toString(), 'Parsed(2026-12-05)');
    expect(CalendarDate.parse('').toString(), 'Refused(empty)');
    expect(
      CalendarDate.parse('2026-12-05').hashCode,
      CalendarDate.parse('2026-12-05').hashCode,
    );
    expect(CalendarDate.parse('x').hashCode, CalendarDate.parse('y').hashCode);
  });
}
