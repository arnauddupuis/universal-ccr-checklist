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

// Every time in this file is a test fixture, not a shipped value.
//
// The time of a run is editable (plan, default P2: "The date and the time of a
// run are both editable until it is completed."). PLAT-38. REQUIREMENTS.md,
// line 39: "The time of a checklist is written on 24 hours, with no seconds,
// in every language, English included: for example "14:05"." HH:MM on 24
// hours is the format under test here.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';

void main() {
  group('parse accepts HH:MM on 24 hours', () {
    final valid = <String, (int, int)>{
      '00:00': (0, 0),
      '07:05': (7, 5),
      '12:00': (12, 0),
      '23:59': (23, 59),
    };
    valid.forEach((text, hm) {
      test(text, () {
        expect(
          ClockTime.parse(text),
          Parsed<ClockTime, ClockTimeError>(ClockTime(hm.$1, hm.$2)),
        );
      });
    });
  });

  group('parse refuses, with the reason', () {
    final invalid = <String, ClockTimeError>{
      '': ClockTimeError.empty,
      '7:05': ClockTimeError.wrongShape,
      '07:5': ClockTimeError.wrongShape,
      '07h05': ClockTimeError.wrongShape,
      '07.05': ClockTimeError.wrongShape,
      '0705': ClockTimeError.wrongShape,
      '07:05:00': ClockTimeError.wrongShape,
      '7:05 PM': ClockTimeError.wrongShape,
      ' 07:05': ClockTimeError.wrongShape,
      '０７:０５': ClockTimeError.wrongShape,
      '24:00': ClockTimeError.hourOutOfRange,
      '99:00': ClockTimeError.hourOutOfRange,
      '12:60': ClockTimeError.minuteOutOfRange,
    };
    invalid.forEach((text, reason) {
      test('"$text" is ${reason.name}', () {
        expect(
          ClockTime.parse(text),
          Refused<ClockTime, ClockTimeError>(reason),
        );
      });
    });
  });

  test('format writes HH:MM, zero padded, and reads back', () {
    for (var h = 0; h < 24; h++) {
      for (var m = 0; m < 60; m++) {
        final time = ClockTime(h, m);
        expect(time.format(), matches(RegExp(r'^[0-9]{2}:[0-9]{2}$')));
        expect(
          ClockTime.parse(time.format()),
          Parsed<ClockTime, ClockTimeError>(time),
        );
      }
    }
    expect(ClockTime(7, 5).toString(), '07:05');
  });

  test('construction refuses a time that does not exist', () {
    expect(() => ClockTime(24, 0), throwsArgumentError);
    expect(() => ClockTime(-1, 0), throwsArgumentError);
    expect(() => ClockTime(0, 60), throwsArgumentError);
    expect(ClockTime.tryCreate(23, 60), isNull);
    expect(ClockTime.tryCreate(23, 59), ClockTime(23, 59));
  });

  test('fromDateTime keeps hours and minutes and drops seconds', () {
    expect(
      ClockTime.fromDateTime(DateTime(2026, 12, 5, 9, 41, 59)),
      ClockTime(9, 41),
    );
  });

  test('orders by hour then minute; equality and hash by content', () {
    final a = ClockTime(9, 59);
    final b = ClockTime(10, 0);
    expect(([b, a]..sort()), [a, b]);
    expect(ClockTime(10, 1).compareTo(b), greaterThan(0));
    expect(a.isBefore(b), isTrue);
    expect(b.isAfter(a), isTrue);
    expect(a == ClockTime(9, 59), isTrue);
    expect(a.hashCode, ClockTime(9, 59).hashCode);
    expect(a == b, isFalse);
  });
}
