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

// The cases found by the research (plan, gate of M0: "Parser and decimal
// tests cover every case found by the research (comma, point, a value exactly
// on a limit)"): docs/step-5/research/storage.md, section 8, its five
// observations; docs/step-5/research/build-test.md, section 2.4;
// docs/step-5/research/uiux.md, F8.34 and R8.17.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/decimal_formatter.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/core/numbers/typed_decimal_parser.dart';

import 'fixtures.dart';

ExactDecimal d(String text) => ExactDecimal.parse(text);

ExactDecimal typed(String text, {int maxDecimals = 3}) {
  final result = parseTypedDecimal(
    text,
    maxIntegerDigits: testMaxIntegerDigits,
    maxDecimals: maxDecimals,
    allowNegative: false,
  );
  expect(result.isAccepted, isTrue, reason: '"$text" should be accepted');
  return result.value!;
}

/// The linearity of REQUIREMENTS.md, "Linearity worksheet", as a percentage
/// cut at the shown decimals, computed in one division: (O2 x 0.21 x 100) /
/// air.
ExactDecimal linearityShown(ExactDecimal air, ExactDecimal oxygen) =>
    (oxygen * d(linearityAirFraction) * d('100')).divideCut(
      air,
      linearityShownDecimals,
    );

void main() {
  group(
    'storage.md section 8, observation 1: a limit typed like the value',
    () {
      test(
        'each limit typed with a point or a comma equals the data string',
        () {
          for (final limit in observation1Limits) {
            final withComma = limit.replaceAll('.', ',');
            expect(typed(limit), d(limit));
            expect(typed(withComma), d(limit));
            expect(typed(limit).compareTo(d(limit)), 0);
          }
        },
      );
    },
  );

  group('storage.md section 8, observation 2: a value exactly on a tolerance', () {
    test('the double judges 1.05 outside +/- 0.05: the hazard is real', () {
      // The research measured this; it is why no comparison uses double.
      expect((1.05 - 1.0).abs() <= 0.05, isFalse);
    });

    test('1.05 and 0.95 are inside +/- 0.05 around 1.00', () {
      // REQUIREMENTS.md, "Linearity worksheet": "On the FX CCR tables, a
      // reading outside the printed tolerance is a warning, and a value
      // exactly on the tolerance is inside it."
      final expected = d(observation2Expected);
      final tolerance = d(observation2TolerancePo2);
      for (final edge in observation2OnTheEdge) {
        for (final text in [edge, edge.replaceAll('.', ',')]) {
          final deviation = (typed(text) - expected).abs();
          expect(deviation, tolerance, reason: text);
          expect(deviation <= tolerance, isTrue, reason: text);
        }
      }
    });

    test('with the expected value made by an exact division, 1.05 and 0.95 '
        'are still inside', () {
      // storage.md, section 8, observation 5: "With `decimal`:
      // `|1.05 - 0.21/0.21| = 0.05`, within tolerance." The expected value is
      // the quotient 0.21 / 0.21. divideCut cuts toward zero, but here the
      // quotient is exactly 1, so the cut removes nothing: multiplied back by
      // the divisor, it gives the dividend again.
      final fraction = d(linearityAirFraction);
      final tolerance = d(observation2TolerancePo2);
      final expected = fraction.divideCut(fraction, tolerance.scale);
      expect(expected * fraction, fraction);
      expect(expected, d(observation2Expected));
      for (final edge in observation2OnTheEdge) {
        final deviation = (typed(edge) - expected).abs();
        expect(deviation, tolerance, reason: edge);
        expect(deviation <= tolerance, isTrue, reason: edge);
        // The same judgement with no division at all:
        // |typed x 0.21 - 0.21| <= tolerance x 0.21.
        expect(
          (typed(edge) * fraction - fraction).abs() <= tolerance * fraction,
          isTrue,
          reason: edge,
        );
      }
    });

    test('one hundredth beyond the edge is outside', () {
      final expected = d(observation2Expected);
      final tolerance = d(observation2TolerancePo2);
      final step = d('0.01');
      final above = d(observation2OnTheEdge[0]) + step;
      final below = d(observation2OnTheEdge[1]) - step;
      expect((above - expected).abs() <= tolerance, isFalse);
      expect((below - expected).abs() <= tolerance, isFalse);
    });

    test(
      'a millivolt reading exactly 2 mV from the expected one is inside',
      () {
        // Same sentence, for the "+/- 2 mV" of the FX CCR tables. The expected
        // value is a test input.
        final tolerance = d(fxCcrToleranceMv);
        final expected = d('50.4');
        expect((typed('52,4') - expected).abs() <= tolerance, isTrue);
        expect((typed('48.4') - expected).abs() <= tolerance, isTrue);
        expect((typed('52.5') - expected).abs() <= tolerance, isFalse);
      },
    );
  });

  group(
    'storage.md section 8, observation 3: the linearity exactly on 75%',
    () {
      final air = d(observation3AirMv);
      final oxygen = d(observation3OxygenMv);
      final limit = d(linearityLimitPercent);

      test('the double gives 74.99999999999999: the hazard is real', () {
        final percent = 35.0 / (9.8 / 0.21) * 100;
        expect(percent < 75, isTrue);
      });

      test('the shown value is 75.00, and it is not below 75', () {
        // REQUIREMENTS.md, "Linearity worksheet": "The 75% is judged on the
        // value shown with 2 decimals."
        final shown = linearityShown(air, oxygen);
        expect(shown, limit);
        expect(shown < limit, isFalse);
        expect(
          formatDecimal(
            shown,
            decimalMark: '.',
            decimals: linearityShownDecimals,
            display: DecimalDisplay.cut,
          ),
          '75.00',
        );
      });

      test('the cross-multiplication gives exactly the limit', () {
        // storage.md, observation 5: "35.0 / (9.8 / 0.21) < 0.75" becomes
        // "350 x 21 < 75 x 98", that is 7350 < 7350, false.
        final ratio = ExactDecimal.compareRatio(
          oxygen * d(linearityAirFraction) * d('100'),
          air,
          limit,
        );
        expect(ratio, 0);
        expect(350 * 21, 75 * 98);
      });

      test('readings typed with a comma give the same result', () {
        final shown = linearityShown(
          typed(observation3AirMv.replaceAll('.', ',')),
          typed(observation3OxygenMv.replaceAll('.', ',')),
        );
        expect(shown, limit);
      });

      test('over pairs of one-decimal readings, both exact ways agree with an '
          'integer oracle', () {
        // With air = a/10 and oxygen = o/10, the percentage is o x 21 / a, so
        // its hundredths, cut, are (o x 21 x 100) ~/ a.
        var pairs = 0;
        var exactlyOnTheLimit = 0;
        for (var a = loopAirTenthsFrom; a <= loopAirTenthsTo; a++) {
          for (var o = loopOxygenTenthsFrom; o <= loopOxygenTenthsTo; o++) {
            final air = ExactDecimal.fromScaledInt(a, 1);
            final oxygen = ExactDecimal.fromScaledInt(o, 1);
            final shown = linearityShown(air, oxygen);
            expect(shown.toScaledInt(2), o * 21 * 100 ~/ a);
            final belowShown = shown < limit;
            final belowExact =
                ExactDecimal.compareRatio(
                  oxygen * d(linearityAirFraction) * d('100'),
                  air,
                  limit,
                ) <
                0;
            // The limit has no decimal, so the cut value is below it exactly
            // when the exact value is.
            expect(belowShown, belowExact, reason: 'air $air, oxygen $oxygen');
            if (shown == limit) exactlyOnTheLimit++;
            pairs++;
          }
        }
        expect(pairs, greaterThan(0));
        expect(exactlyOnTheLimit, greaterThan(0));
      });
    },
  );

  group('storage.md section 8, observation 4: display is cut, not rounded', () {
    test('1.005 is shown as 1.00 at 2 decimals, and exactly at 3', () {
      final value = d(observation4Value);
      expect(
        formatDecimal(
          value,
          decimalMark: '.',
          decimals: 2,
          display: DecimalDisplay.cut,
        ),
        '1.00',
      );
      expect(
        formatDecimal(
          value,
          decimalMark: ',',
          decimals: 3,
          display: DecimalDisplay.exact,
        ),
        '1,005',
      );
    });

    test('74.996 is shown as 74.99 and is below 75', () {
      // REQUIREMENTS.md, "Linearity worksheet": "That value is cut, not
      // rounded: 74.996 is shown as 74.99 and raises the critical warning."
      final value = d(requirementsCutExample);
      final shown = value.cut(linearityShownDecimals);
      expect(shown, d(requirementsCutExampleShown));
      expect(shown < d(linearityLimitPercent), isTrue);
      expect(
        formatDecimal(
          value,
          decimalMark: '.',
          decimals: linearityShownDecimals,
          display: DecimalDisplay.cut,
        ),
        requirementsCutExampleShown,
      );
    });
  });

  group('build-test.md section 2.4: comma and point in the five languages', () {
    // The table of the research, with `intl`: "0,9" read as 9.0 in English,
    // "0.9" read as 9.0 in Spanish and German, null in French and Polish.
    // Here every language reads both as 0.9.
    for (final language in fiveLanguages) {
      test('$language: "0,9" and "0.9" are both 0.9', () {
        expect(typed('0,9'), d('0.9'));
        expect(typed('0.9'), d('0.9'));
      });
    }

    for (final mark in regionDecimalMarks) {
      test('with the region mark "$mark": 0.9 is shown as 0${mark}90, 1234.5 '
          'as 1234${mark}50', () {
        // The research shows 1234.5 with a thousands separator. None is
        // written here: uiux.md, R3.12, "Grouping separators are neither
        // shown nor expected in entry fields", and the main session decided
        // that the echo of a typed value has none either, so that it can be
        // read back. The display elsewhere is not decided.
        String show(String text) => formatDecimal(
          d(text),
          decimalMark: mark,
          decimals: 2,
          display: DecimalDisplay.exact,
        );
        expect(show('0.9'), '0${mark}90');
        expect(show('1234.5'), '1234${mark}50');
        expect(typed(show('1234.5')), d('1234.5'));
      });
    }
  });

  group('uiux.md F8.34 and R8.17', () {
    test('"10,2" and "10.2" are 10.2; "47,25" and "47.25" are 47.25', () {
      expect(typed('10,2'), d('10.2'));
      expect(typed('10.2'), d('10.2'));
      expect(typed('47,25'), d('47.25'));
      expect(typed('47.25'), d('47.25'));
    });

    test('"1.000,5", "1,000.5" and "10 2" are refused', () {
      for (final text in ['1.000,5', '1,000.5', '10 2']) {
        final result = parseTypedDecimal(
          text,
          maxIntegerDigits: testMaxIntegerDigits,
          maxDecimals: 3,
          allowNegative: false,
        );
        expect(result.isAccepted, isFalse, reason: text);
      }
    });

    test('the stored number is shown back with the mark of the region', () {
      // Plan, default P4: "Numbers are shown with the mark of the phone's
      // region."
      final stored = typed('10.2').toScaledInt(2);
      final back = ExactDecimal.fromScaledInt(stored, 2);
      for (final mark in regionDecimalMarks) {
        expect(
          formatDecimal(
            back,
            decimalMark: mark,
            decimals: 1,
            display: DecimalDisplay.exact,
          ),
          '10${mark}2',
        );
      }
    });
  });
}
