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
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';

ExactDecimal d(String text) => ExactDecimal.parse(text);

/// A random value with up to 4 decimals, from a seeded generator.
ExactDecimal randomValue(Random random) => ExactDecimal.fromScaledInt(
  random.nextInt(1 << 30) - (1 << 29),
  random.nextInt(5),
);

/// The oracle: [value] as an integer at scale 8, which holds every value of
/// the property loops exactly.
BigInt at8(ExactDecimal value) =>
    value.unscaled * BigInt.from(10).pow(8 - value.scale);

void main() {
  group('building', () {
    test('from a data string', () {
      expect(d('8.5').unscaled, BigInt.from(85));
      expect(d('8.5').scale, 1);
      expect(d('-0.05').toString(), '-0.05');
      expect(d('12').toString(), '12');
      expect(d('007.50').toString(), '7.50');
    });

    test('a data string is canonical: point only, digits on both sides', () {
      for (final text in [
        '',
        '-',
        '.5',
        '5.',
        '1,5',
        '+1',
        ' 1',
        '1e3',
        '0x10',
        '1.2.3',
        '--1',
      ]) {
        expect(() => d(text), throwsFormatException, reason: text);
      }
    });

    test('from a scaled integer, a BigInt, an int', () {
      expect(ExactDecimal.fromScaledInt(105, 2), d('1.05'));
      expect(ExactDecimal.fromBigInt(BigInt.from(-5), 3), d('-0.005'));
      expect(ExactDecimal.fromInt(42), d('42'));
      expect(() => ExactDecimal.fromScaledInt(1, -1), throwsArgumentError);
    });

    test('from digits, which must be ASCII digits', () {
      expect(
        ExactDecimal.fromDigits(
          integerPart: '3',
          fractionPart: '',
          negative: true,
        ),
        d('-3'),
      );
      expect(
        () => ExactDecimal.fromDigits(
          integerPart: '',
          fractionPart: '5',
          negative: false,
        ),
        throwsArgumentError,
      );
      expect(
        () => ExactDecimal.fromDigits(
          integerPart: '1',
          fractionPart: 'x',
          negative: false,
        ),
        throwsArgumentError,
      );
    });
  });

  group('equality and order are by value', () {
    test('1.50 equals 1.5, with the same hash code', () {
      expect(d('1.50'), d('1.5'));
      expect(d('1.50').hashCode, d('1.5').hashCode);
      expect(d('1.50').scale, 2);
    });

    test('0, 0.00 and -0 are one value', () {
      final zeros = [d('0'), d('0.00'), d('-0'), ExactDecimal.zero];
      for (final z in zeros) {
        expect(z, ExactDecimal.zero);
        expect(z.hashCode, ExactDecimal.zero.hashCode);
        expect(z.isZero, isTrue);
        expect(z.isNegative, isFalse);
      }
      expect(d('-0').toString(), '0');
    });

    test('operators', () {
      expect(d('1.05') > d('1.0499'), isTrue);
      expect(d('1.05') >= d('1.050'), isTrue);
      expect(d('-2') < d('-1.99'), isTrue);
      expect(d('0.95') <= d('0.95'), isTrue);
      expect(d('1') == Object(), isFalse);
    });

    test('property: the order agrees with the oracle', () {
      final random = Random(1);
      for (var i = 0; i < 5000; i++) {
        final a = randomValue(random);
        final b = randomValue(random);
        expect(
          a.compareTo(b).sign,
          at8(a).compareTo(at8(b)).sign,
          reason: '$a $b',
        );
        if (a == b) expect(a.hashCode, b.hashCode);
      }
    });
  });

  group('arithmetic is exact', () {
    test('examples', () {
      expect(d('1.05') - d('1.00'), d('0.05'));
      expect(d('0.95') - d('1.00'), d('-0.05'));
      expect((d('0.95') - d('1.00')).abs(), d('0.05'));
      expect(d('0.1') + d('0.2'), d('0.3'));
      expect(d('35.0') * d('0.21'), d('7.35'));
      expect(-d('2.5'), d('-2.5'));
      expect(d('2.5').abs(), d('2.5'));
    });

    test('property: +, -, * and abs agree with the oracle', () {
      final random = Random(2);
      for (var i = 0; i < 5000; i++) {
        final a = randomValue(random);
        final b = randomValue(random);
        expect(at8(a + b), at8(a) + at8(b));
        expect(at8(a - b), at8(a) - at8(b));
        expect(at8(a.abs()), at8(a).abs());
        final product = a * b;
        expect(product.scale, a.scale + b.scale);
        expect(
          product.unscaled * BigInt.from(10).pow(16 - product.scale),
          at8(a) * at8(b),
        );
        expect(at8(a + b - b), at8(a));
      }
    });
  });

  group('division is cut toward zero', () {
    test('examples', () {
      expect(d('2').divideCut(d('3'), 2), d('0.66'));
      expect(d('-2').divideCut(d('3'), 2), d('-0.66'));
      expect(d('2').divideCut(d('-3'), 2), d('-0.66'));
      expect(d('-2').divideCut(d('-3'), 2), d('0.66'));
      // REQUIREMENTS.md, "Linearity worksheet": "That value is cut, not
      // rounded: 74.996 is shown as 74.99 and raises the critical warning."
      expect(d('74.996').cut(2), d('74.99'));
      expect(d('-1.239').cut(2), d('-1.23'));
      expect(d('1.5').cut(3).scale, 3);
      expect(d('10').divideCut(d('4'), 0), d('2'));
    });

    test('a zero divisor or negative decimals are refused', () {
      expect(() => d('1').divideCut(d('0.00'), 2), throwsArgumentError);
      expect(() => d('1').divideCut(d('3'), -1), throwsArgumentError);
    });

    test('property: the oracle, and less than one unit removed', () {
      final random = Random(3);
      for (var i = 0; i < 5000; i++) {
        final a = randomValue(random);
        var b = randomValue(random);
        if (b.isZero) b = d('1');
        final decimals = random.nextInt(4);
        final q = a.divideCut(b, decimals);
        // a / b * 10^decimals = at8(a) * 10^decimals / at8(b).
        final oracle = at8(a) * BigInt.from(10).pow(decimals) ~/ at8(b);
        expect(q.unscaled, oracle, reason: '$a / $b at $decimals');
        expect(q.scale, decimals);
      }
    });

    test('property: for a bound with no more decimals than the cut, the cut '
        'value is below it exactly when the value is', () {
      final random = Random(4);
      for (var i = 0; i < 5000; i++) {
        final x = randomValue(random);
        final decimals = random.nextInt(4);
        final bound = ExactDecimal.fromScaledInt(
          random.nextInt(1 << 20) - (1 << 19),
          random.nextInt(decimals + 1),
        );
        final value = x.cut(decimals);
        // A cut toward zero moves a negative value up, so the rule is
        // stated for values that are not negative, as the percentages are.
        if (!x.isNegative) {
          expect(value < bound, x < bound, reason: '$x $bound $decimals');
        }
      }
    });
  });

  group('ratio against a bound, by cross-multiplication', () {
    test('examples', () {
      expect(ExactDecimal.compareRatio(d('1'), d('3'), d('0.33')), 1);
      expect(ExactDecimal.compareRatio(d('1'), d('4'), d('0.25')), 0);
      expect(ExactDecimal.compareRatio(d('1'), d('4'), d('0.26')), -1);
      expect(ExactDecimal.compareRatio(d('1'), d('-4'), d('-0.25')), 0);
      expect(ExactDecimal.compareRatio(d('1'), d('-4'), d('-0.3')), 1);
      expect(ExactDecimal.compareRatio(d('-1'), d('-4'), d('0.3')), -1);
    });

    test('a zero denominator is refused', () {
      expect(
        () => ExactDecimal.compareRatio(d('1'), d('0'), d('1')),
        throwsArgumentError,
      );
    });

    test('property: the oracle', () {
      final random = Random(5);
      for (var i = 0; i < 5000; i++) {
        final n = randomValue(random);
        var den = randomValue(random);
        if (den.isZero) den = d('-1');
        final bound = randomValue(random);
        // n / den compared with bound, all at scale 8:
        // sign(n - bound * den) * sign(den).
        final lhs = at8(n) * BigInt.from(10).pow(8);
        final rhs = at8(bound) * at8(den);
        final oracle = (lhs - rhs).sign * at8(den).sign;
        expect(ExactDecimal.compareRatio(n, den, bound), oracle);
      }
    });
  });

  group('scaled integers for the database', () {
    test('a value that fits the scale', () {
      expect(d('10.2').toScaledInt(2), 1020);
      expect(d('1.50').toScaledInt(1), 15);
      expect(d('-0.05').toScaledInt(2), -5);
      expect(d('7').toScaledInt(0), 7);
    });

    test('a value that does not fit the scale exactly is refused', () {
      expect(() => d('1.25').toScaledInt(1), throwsArgumentError);
      expect(() => d('0.001').toScaledInt(2), throwsArgumentError);
      expect(() => d('1').toScaledInt(-1), throwsArgumentError);
      expect(d('1.25').fitsScale(1), isFalse);
      expect(d('1.20').fitsScale(1), isTrue);
    });

    test('a value beyond 64 bits is refused', () {
      expect(d('9223372036854775807').toScaledInt(0), 9223372036854775807);
      expect(
        () => d('9223372036854775808').toScaledInt(0),
        throwsArgumentError,
      );
      expect(
        () => d('922337203685477580.8').toScaledInt(2),
        throwsArgumentError,
      );
    });

    test('fitsScaledInt answers without throwing, at both 64-bit edges', () {
      expect(d('9223372036854775807').fitsScaledInt(0), isTrue);
      expect(d('9223372036854775808').fitsScaledInt(0), isFalse);
      expect(d('-9223372036854775808').fitsScaledInt(0), isTrue);
      expect(
        d('-9223372036854775808').toScaledInt(0),
        -9223372036854775807 - 1,
      );
      expect(d('-9223372036854775809').fitsScaledInt(0), isFalse);
      expect(d('922337203685477580.7').fitsScaledInt(1), isTrue);
      expect(d('922337203685477580.7').fitsScaledInt(2), isFalse);
      expect(d('9' * 400).fitsScaledInt(0), isFalse);
      expect(d('1.25').fitsScaledInt(1), isFalse);
      expect(d('1.25').fitsScaledInt(2), isTrue);
      expect(() => d('1').fitsScaledInt(-1), throwsArgumentError);
    });

    test(
      'property: fitsScaledInt is true exactly when toScaledInt returns',
      () {
        final random = Random(9);
        for (var i = 0; i < 2000; i++) {
          final digits = 1 + random.nextInt(25);
          final text = List.generate(digits, (_) => random.nextInt(10)).join();
          final scale = random.nextInt(4);
          final at = random.nextInt(4);
          final value = ExactDecimal.fromBigInt(BigInt.parse(text), scale);
          bool returns;
          try {
            value.toScaledInt(at);
            returns = true;
          } on ArgumentError {
            returns = false;
          }
          expect(value.fitsScaledInt(at), returns, reason: '$value at $at');
        }
      },
    );

    test('the errors name the value, not "Instance of"', () {
      Matcher names(String text) => throwsA(
        isA<ArgumentError>().having(
          (e) => e.toString(),
          'message',
          allOf(contains(text), isNot(contains('Instance of'))),
        ),
      );
      expect(() => d('1.25').toScaledInt(1), names('1.25'));
      expect(
        () => d('9223372036854775808').toScaledInt(0),
        names('9223372036854775808'),
      );
      expect(() => d('1').divideCut(d('0.00'), 2), names('0.00'));
      expect(
        () => ExactDecimal.compareRatio(d('1'), d('0.0'), d('1')),
        names('0.0'),
      );
    });

    test('property: string, decimal, scaled integer and back', () {
      final random = Random(6);
      for (var i = 0; i < 5000; i++) {
        final scale = random.nextInt(5);
        final stored = random.nextInt(1 << 31) - (1 << 30);
        final value = ExactDecimal.fromScaledInt(stored, scale);
        final text = value.toString();
        final read = d(text);
        expect(read, value, reason: text);
        expect(read.toString(), text);
        expect(read.toScaledInt(scale), stored);
        expect(
          ExactDecimal.fromScaledInt(read.toScaledInt(scale), scale),
          read,
        );
        // A wider scale keeps the value.
        expect(
          ExactDecimal.fromScaledInt(read.toScaledInt(scale + 2), scale + 2),
          read,
        );
      }
    });
  });

  test('the double is for charts only, and close to the value', () {
    expect(d('9.8').toDoubleForChartsOnly(), closeTo(9.8, 1e-12));
    expect(d('-0.05').toDoubleForChartsOnly(), closeTo(-0.05, 1e-12));
    expect(d('12').toDoubleForChartsOnly(), 12.0);
  });
}
