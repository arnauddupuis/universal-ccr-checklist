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

TypedDecimalResult parse(
  String text, {
  int maxIntegerDigits = testMaxIntegerDigits,
  int maxDecimals = 3,
  bool allowNegative = false,
}) => parseTypedDecimal(
  text,
  maxIntegerDigits: maxIntegerDigits,
  maxDecimals: maxDecimals,
  allowNegative: allowNegative,
);

void main() {
  group('accepted', () {
    const cases = {
      '0': '0',
      '7': '7',
      '10': '10',
      '0,9': '0.9',
      '0.9': '0.9',
      '12,345': '12.345',
      '007,5': '7.5',
      '1,50': '1.50',
    };
    cases.forEach((text, expected) {
      test('"$text" is $expected', () {
        final result = parse(text);
        expect(result.isAccepted, isTrue);
        expect(result.refusal, isNull);
        expect(result.value, ExactDecimal.parse(expected));
        expect(result.toString(), 'accepted($expected)');
      });
    });

    test('the decimals are kept as typed', () {
      final value = parse('1,50').value!;
      expect(value.scale, 2);
      expect(value.toString(), '1.50');
      expect(value, ExactDecimal.parse('1.5'));
    });
  });

  group('refused', () {
    const cases = {
      '': TypedDecimalRefusal.empty,
      ' ': TypedDecimalRefusal.invalidCharacter,
      ' 10': TypedDecimalRefusal.invalidCharacter,
      '10 ': TypedDecimalRefusal.invalidCharacter,
      '10 2': TypedDecimalRefusal.invalidCharacter,
      '1\t0': TypedDecimalRefusal.invalidCharacter,
      '10\n': TypedDecimalRefusal.invalidCharacter,
      '1 000': TypedDecimalRefusal.invalidCharacter,
      '1 000': TypedDecimalRefusal.invalidCharacter,
      "1'000": TypedDecimalRefusal.invalidCharacter,
      '1_000': TypedDecimalRefusal.invalidCharacter,
      '1e3': TypedDecimalRefusal.invalidCharacter,
      '1E3': TypedDecimalRefusal.invalidCharacter,
      '1.5e2': TypedDecimalRefusal.invalidCharacter,
      'abc': TypedDecimalRefusal.invalidCharacter,
      '10a': TypedDecimalRefusal.invalidCharacter,
      '0x10': TypedDecimalRefusal.invalidCharacter,
      'NaN': TypedDecimalRefusal.invalidCharacter,
      'Infinity': TypedDecimalRefusal.invalidCharacter,
      '+5': TypedDecimalRefusal.invalidCharacter,
      '−5': TypedDecimalRefusal.invalidCharacter,
      '--5': TypedDecimalRefusal.invalidCharacter,
      '5-': TypedDecimalRefusal.invalidCharacter,
      '٣': TypedDecimalRefusal.invalidCharacter,
      '５': TypedDecimalRefusal.invalidCharacter,
      '1٫5': TypedDecimalRefusal.invalidCharacter,
      '1.2.3': TypedDecimalRefusal.moreThanOneMark,
      '1,2,3': TypedDecimalRefusal.moreThanOneMark,
      '1.000,5': TypedDecimalRefusal.moreThanOneMark,
      '1,000.5': TypedDecimalRefusal.moreThanOneMark,
      '1..5': TypedDecimalRefusal.moreThanOneMark,
      '.': TypedDecimalRefusal.digitMissing,
      ',': TypedDecimalRefusal.digitMissing,
      '.5': TypedDecimalRefusal.digitMissing,
      ',5': TypedDecimalRefusal.digitMissing,
      '5.': TypedDecimalRefusal.digitMissing,
      '5,': TypedDecimalRefusal.digitMissing,
      '-': TypedDecimalRefusal.digitMissing,
      '1234567': TypedDecimalRefusal.tooLarge,
      '0000001': TypedDecimalRefusal.tooLarge,
      '1.2345': TypedDecimalRefusal.tooManyDecimals,
      '-5': TypedDecimalRefusal.negativeNotAllowed,
      '-0': TypedDecimalRefusal.negativeNotAllowed,
    };
    cases.forEach((text, refusal) {
      test('"${Uri.encodeComponent(text)}" is refused: ${refusal.name}', () {
        final result = parse(text);
        expect(result.isAccepted, isFalse);
        expect(result.value, isNull);
        expect(result.refusal, refusal);
        expect(result.toString(), 'refused(${refusal.name})');
      });
    });

    test('with negatives allowed, a sign with no digit is still refused', () {
      expect(
        parse('-', allowNegative: true).refusal,
        TypedDecimalRefusal.digitMissing,
      );
      expect(
        parse('-.5', allowNegative: true).refusal,
        TypedDecimalRefusal.digitMissing,
      );
      expect(
        parse('-5.', allowNegative: true).refusal,
        TypedDecimalRefusal.digitMissing,
      );
    });
  });

  group('the maximum number of decimals is the caller\'s', () {
    test('exactly the maximum is accepted, one more is refused', () {
      for (var max = 0; max <= 6; max++) {
        final within = max == 0 ? '12' : '12.${'3' * max}';
        final beyond = '12,${'3' * (max + 1)}';
        expect(parse(within, maxDecimals: max).isAccepted, isTrue);
        expect(
          parse(beyond, maxDecimals: max).refusal,
          TypedDecimalRefusal.tooManyDecimals,
        );
      }
    });

    test('a trailing zero counts as a decimal', () {
      expect(
        parse('10.0', maxDecimals: 0).refusal,
        TypedDecimalRefusal.tooManyDecimals,
      );
      expect(
        parse('1.50', maxDecimals: 1).refusal,
        TypedDecimalRefusal.tooManyDecimals,
      );
    });

    test('a negative maximum is a programming error', () {
      expect(() => parse('1', maxDecimals: -1), throwsArgumentError);
    });
  });

  group('the maximum number of integer digits is the caller\'s', () {
    test('exactly the maximum is accepted, one more is refused', () {
      for (var max = 1; max <= 20; max++) {
        expect(parse('9' * max, maxIntegerDigits: max).isAccepted, isTrue);
        expect(
          parse('9' * (max + 1), maxIntegerDigits: max).refusal,
          TypedDecimalRefusal.tooLarge,
        );
        expect(
          parse(
            '-${'9' * (max + 1)},5',
            allowNegative: true,
            maxIntegerDigits: max,
          ).refusal,
          TypedDecimalRefusal.tooLarge,
        );
      }
    });

    test('a key held down is refused, not accepted then thrown on save', () {
      // The review of wave 1 found 400 nines accepted, and toScaledInt then
      // threw.
      expect(parse('9' * 400).refusal, TypedDecimalRefusal.tooLarge);
    });

    test('the order of the reasons when a text breaks several rules', () {
      expect(parse('1234567,').refusal, TypedDecimalRefusal.digitMissing);
      expect(parse('1234567,1234').refusal, TypedDecimalRefusal.tooLarge);
      expect(
        parse('-1234567', allowNegative: false).refusal,
        TypedDecimalRefusal.tooLarge,
      );
      expect(
        parse('-1,2345', allowNegative: false).refusal,
        TypedDecimalRefusal.tooManyDecimals,
      );
    });

    test('a maximum below 1 is a programming error', () {
      expect(() => parse('1', maxIntegerDigits: 0), throwsArgumentError);
    });

    test('property: with a budget of digits that fits, every accepted value '
        'can be stored without an error', () {
      // The caller checks once that the largest accepted value fits its
      // scale; then no accepted text can fail on the save path.
      final random = Random(99);
      for (var i = 0; i < 2000; i++) {
        final maxIntegerDigits = 1 + random.nextInt(18);
        final maxDecimals = random.nextInt(19 - maxIntegerDigits);
        final largest = ExactDecimal.parse(
          maxDecimals == 0
              ? '9' * maxIntegerDigits
              : '${'9' * maxIntegerDigits}.${'9' * maxDecimals}',
        );
        expect(largest.fitsScaledInt(maxDecimals), isTrue);
        expect((-largest).fitsScaledInt(maxDecimals), isTrue);
        final integer = List.generate(
          1 + random.nextInt(maxIntegerDigits + 2),
          (_) => random.nextInt(10),
        ).join();
        final fraction = List.generate(
          random.nextInt(maxDecimals + 1),
          (_) => random.nextInt(10),
        ).join();
        final text =
            '${random.nextBool() ? '-' : ''}$integer'
            '${fraction.isEmpty ? '' : ',$fraction'}';
        final result = parse(
          text,
          maxIntegerDigits: maxIntegerDigits,
          maxDecimals: maxDecimals,
          allowNegative: true,
        );
        if (integer.length > maxIntegerDigits) {
          expect(result.refusal, TypedDecimalRefusal.tooLarge, reason: text);
        } else {
          expect(
            result.value!.fitsScaledInt(maxDecimals),
            isTrue,
            reason: text,
          );
          expect(() => result.value!.toScaledInt(maxDecimals), returnsNormally);
        }
      }
    });
  });

  group('negative values', () {
    test('are accepted when the caller allows them', () {
      expect(
        parse('-1,5', allowNegative: true).value,
        ExactDecimal.parse('-1.5'),
      );
      expect(parse('-0', allowNegative: true).value, ExactDecimal.zero);
    });

    test('a refusal for a wrong character wins over the sign', () {
      expect(parse('-1x').refusal, TypedDecimalRefusal.invalidCharacter);
    });
  });

  group('properties', () {
    test('every value, written with either mark, is read back exactly', () {
      final random = Random(20261205);
      for (var i = 0; i < 5000; i++) {
        final scale = random.nextInt(4);
        final unscaled = random.nextInt(1 << 31) - (1 << 30);
        final value = ExactDecimal.fromScaledInt(unscaled, scale);
        for (final mark in ['.', ',']) {
          final text = formatDecimal(
            value,
            decimalMark: mark,
            decimals: scale,
            display: DecimalDisplay.exact,
          );
          final result = parseTypedDecimal(
            text,
            maxIntegerDigits: 10,
            maxDecimals: scale,
            allowNegative: true,
          );
          expect(result.value, value, reason: text);
          expect(result.value!.toScaledInt(scale), unscaled, reason: text);
        }
      }
    });

    test('any text with a character outside the alphabet is refused', () {
      final random = Random(42);
      const alphabet = '0123456789.,-';
      for (var i = 0; i < 2000; i++) {
        final unit = random.nextInt(0x3000);
        final char = String.fromCharCode(unit);
        if (alphabet.contains(char)) continue;
        final text = '1${char}2';
        expect(
          parse(text).refusal,
          TypedDecimalRefusal.invalidCharacter,
          reason: 'U+${unit.toRadixString(16)}',
        );
      }
    });
  });

  // Arnaud's answer U3 (docs/step-7/questions-for-arnaud.md): "Refuse and
  // show a message. The exception is the correclty formatted number with 2
  // decimal, we should just silently drop the extra decimal and accept the
  // value."; his "yes" to FU9 there: "the field takes 2 decimals and you
  // type 10.2399. The application keeps 10.23 (cut, not rounded)". The
  // numbers below are his example and INVENTED test fixtures; the number of
  // decimals is the caller's (here 2, as in his example).
  group('cutExtraDecimals (U3, FU9)', () {
    String? cut(
      String text, {
      int maxDecimals = 2,
      bool allowNegative = false,
      int maxIntegerDigits = testMaxIntegerDigits,
    }) => cutExtraDecimals(
      text,
      maxIntegerDigits: maxIntegerDigits,
      maxDecimals: maxDecimals,
      allowNegative: allowNegative,
    );

    test('FU9: 10.2399 is cut to 10.23, and the cut text is accepted', () {
      expect(cut('10.2399'), '10.23');
      expect(parse('10.23', maxDecimals: 2).value, ExactDecimal.parse('10.23'));
    });

    test('cut, never rounded: 9.999 gives 9.99; the comma stays a comma', () {
      expect(cut('9.999'), '9.99');
      expect(cut('9,999'), '9,99');
      expect(cut('0.005'), '0.00');
      expect(cut('-9.999', allowNegative: true), '-9.99');
    });

    test('a text the field already takes, or that is not a number yet, is '
        'left as it is (null)', () {
      for (final text in ['', '10', '10.2', '10.23', '10,23', '10.', ',5']) {
        expect(cut(text), isNull, reason: text);
      }
    });

    test('U3: a number with something around it is not cut (it stays '
        'refused, with its message)', () {
      for (final text in [
        ' 10.2399',
        '10.2399 ',
        '10.2399mV',
        '10.2399 mV',
        '+10.2399',
        '1.0.2399',
        '1,000.2399',
        '10.2a99',
      ]) {
        expect(cut(text), isNull, reason: text);
      }
    });

    test('a refusal that comes before the decimals is not cut: too many '
        'digits before the mark; a sign where none is allowed', () {
      expect(cut('1234567.123'), isNull);
      expect(cut('-9.999'), isNull);
    });

    test('the number of decimals is the caller\'s: with none, the mark goes '
        'too; with one, one is kept', () {
      expect(cut('12.5', maxDecimals: 0), '12');
      expect(cut('1.25', maxDecimals: 1), '1.2');
      expect(cut('1.25', maxDecimals: 3), isNull);
    });
  });
}
