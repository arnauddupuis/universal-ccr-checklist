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

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/decimal_formatter.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/core/numbers/typed_decimal_parser.dart';

import 'fixtures.dart';

String show(
  String value, {
  String mark = ',',
  required int decimals,
  DecimalDisplay display = DecimalDisplay.cut,
}) => formatDecimal(
  ExactDecimal.parse(value),
  decimalMark: mark,
  decimals: decimals,
  display: display,
);

void main() {
  group('cut', () {
    const cases = <(String, int, String)>[
      // REQUIREMENTS.md, "Linearity worksheet": "That value is cut, not
      // rounded: 74.996 is shown as 74.99 and raises the critical warning."
      ('74.996', 2, '74,99'),
      ('1.999', 2, '1,99'),
      ('1.999', 0, '1'),
      ('-1.239', 2, '-1,23'),
      ('-0.004', 2, '0,00'),
      ('-0.999', 0, '0'),
      ('0.9', 2, '0,90'),
      ('12', 1, '12,0'),
      ('1234567.5', 1, '1234567,5'),
      ('0.05', 2, '0,05'),
    ];
    for (final (value, decimals, expected) in cases) {
      test('$value at $decimals decimals is $expected', () {
        expect(show(value, decimals: decimals), expected);
      });
    }
  });

  group('exact', () {
    test('pads, and refuses a value that needs more decimals', () {
      expect(show('1.5', decimals: 3, display: DecimalDisplay.exact), '1,500');
      expect(show('1.50', decimals: 1, display: DecimalDisplay.exact), '1,5');
      expect(
        () => show('1.25', decimals: 1, display: DecimalDisplay.exact),
        throwsArgumentError,
      );
    });

    test('the error names the value, not "Instance of"', () {
      expect(
        () => show('1.25', decimals: 1, display: DecimalDisplay.exact),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.toString(),
            'message',
            allOf(contains('1.25'), isNot(contains('Instance of'))),
          ),
        ),
      );
    });
  });

  group('the decimal mark is the caller\'s', () {
    test('a comma or a point', () {
      expect(show('3.25', mark: '.', decimals: 2), '3.25');
      expect(show('3.25', mark: ',', decimals: 2), '3,25');
    });

    test('no mark when there is no decimal', () {
      expect(show('3.25', mark: '.', decimals: 0), '3');
    });

    test('any other mark is a programming error, since the parser could '
        'not read it back', () {
      for (final mark in [
        '',
        '..',
        ',,',
        '5',
        '-',
        ' ',
        '+',
        '\u0301',
        '\u0663',
        '\u066B',
        '\u00A0',
      ]) {
        expect(() => show('1', mark: mark, decimals: 1), throwsArgumentError);
      }
    });

    test('negative decimals are a programming error', () {
      expect(() => show('1', decimals: -1), throwsArgumentError);
    });
  });

  test('property: everything written, with either region mark, is read '
      'back by the parser', () {
    final random = Random(8);
    for (var i = 0; i < 5000; i++) {
      final decimals = random.nextInt(4);
      final value = ExactDecimal.fromScaledInt(
        random.nextInt(1 << 30),
        random.nextInt(5),
      );
      for (final mark in regionDecimalMarks) {
        final text = formatDecimal(
          value,
          decimalMark: mark,
          decimals: decimals,
          display: DecimalDisplay.cut,
        );
        final read = parseTypedDecimal(
          text,
          maxIntegerDigits: 10,
          maxDecimals: decimals,
          allowNegative: false,
        );
        expect(read.value, value.cut(decimals), reason: text);
      }
    }
  });

  test('property: the cut display never shows more than the value', () {
    final random = Random(7);
    for (var i = 0; i < 5000; i++) {
      final scale = random.nextInt(5);
      final decimals = random.nextInt(4);
      final value = ExactDecimal.fromScaledInt(
        random.nextInt(1 << 30) - (1 << 29),
        scale,
      );
      final text = formatDecimal(
        value,
        decimalMark: '.',
        decimals: decimals,
        display: DecimalDisplay.cut,
      );
      final shown = ExactDecimal.parse(text);
      expect(shown.abs() <= value.abs(), isTrue, reason: '$value -> $text');
      // The cut removes less than one unit of the last decimal shown.
      final unit = ExactDecimal.fromScaledInt(1, decimals);
      expect((value - shown).abs() < unit, isTrue, reason: '$value -> $text');
      expect(text.contains(','), isFalse);
      final point = text.indexOf('.');
      expect(point < 0 ? 0 : text.length - point - 1, decimals);
    }
  });
}
