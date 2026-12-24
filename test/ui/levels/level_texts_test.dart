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

// What the editor of the levels says of a number of months or years, in the
// five languages (lib/ui/levels/level_texts.dart; decision D56 (h)): the
// condition of a level is one text with its number, in the grammar and the
// plural form of each language, never a text of a number put inside
// another text; the unit beside the field takes the plural form of the
// number in it. Engineering of the presentation; no requirement of
// REQUIREMENTS.md is proven here: the texts are drafts. Every number and
// level is a TEST FIXTURE.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/levels/level_texts.dart';

import 'level_fixtures.dart';

/// TEST FIXTURE: a bound of [number] [unit] on [side].
BoundLevel _bound(int number, String unit, LimitSide side, bool raises) =>
    fixtureBound(WarningLevel.warning, side, '$number', unit, raises: raises);

/// [text] with [number] written "N", to compare the words around it.
String _shape(String text, int number) => text.replaceAll('$number', 'N');

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    final texts = lookupAppLocalizations(locale);
    final language = locale.languageCode;

    test('$language: the condition of a level of whole months or years is '
        'the text of its own, for each side and edge', () {
      for (final n in [0, 1, 2, 5, 12, 22]) {
        for (final (side, raises, months, years) in [
          (
            LimitSide.high,
            true,
            texts.levelsAtOrAboveMonths(n),
            texts.levelsAtOrAboveYears(n),
          ),
          (
            LimitSide.high,
            false,
            texts.levelsAboveMonths(n),
            texts.levelsAboveYears(n),
          ),
          (
            LimitSide.low,
            true,
            texts.levelsAtOrBelowMonths(n),
            texts.levelsAtOrBelowYears(n),
          ),
          (
            LimitSide.low,
            false,
            texts.levelsBelowMonths(n),
            texts.levelsBelowYears(n),
          ),
        ]) {
          expect(
            boundCondition(texts, _bound(n, 'months', side, raises), '.'),
            months,
          );
          expect(
            boundCondition(texts, _bound(n, 'years', side, raises), '.'),
            years,
          );
          // The number is in the text, once.
          expect('$months $years'.split('$n').length - 1, 2);
        }
      }
    });

    test('$language: the condition of a level of millivolts or percent '
        'follows the side and the edge that the file gives', () {
      for (final (unit, value) in [
        ('mV', texts.levelsValueMillivolts('9.5')),
        ('%', texts.levelsValuePercent('9.5')),
      ]) {
        BoundLevel bound(LimitSide side, bool raises) => fixtureBound(
          WarningLevel.warning,
          side,
          '9.5',
          unit,
          raises: raises,
        );
        for (final (side, raises, said) in [
          (LimitSide.high, true, texts.levelsAtOrAbove(value)),
          (LimitSide.high, false, texts.levelsAbove(value)),
          (LimitSide.low, true, texts.levelsAtOrBelow(value)),
          (LimitSide.low, false, texts.levelsBelow(value)),
        ]) {
          expect(
            boundCondition(texts, bound(side, raises), '.'),
            said,
            reason: '$unit, $side, $raises',
          );
        }
      }
    });

    test('$language: the unit beside the field of months or years takes the '
        'plural form of the number in it', () {
      for (final n in [1, 2, 5, 22]) {
        expect(unitSuffix(texts, 'months', n), texts.levelsSuffixMonths(n));
        expect(unitSuffix(texts, 'years', n), texts.levelsSuffixYears(n));
      }
    });
  }

  test('the plural forms: one year is never said as five years, nor one '
      'month as five months but in French, whose word does not change; '
      'Polish has three forms, 2 and 22 alike, 5 and 12 alike', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final texts = lookupAppLocalizations(locale);
      expect(
        _shape(texts.levelsAtOrAboveYears(1), 1),
        isNot(_shape(texts.levelsAtOrAboveYears(5), 5)),
        reason: locale.languageCode,
      );
      expect(
        _shape(texts.levelsAtOrAboveMonths(1), 1) !=
            _shape(texts.levelsAtOrAboveMonths(5), 5),
        locale.languageCode != 'fr',
        reason: locale.languageCode,
      );
      expect(
        texts.levelsSuffixMonths(1) != texts.levelsSuffixMonths(5),
        locale.languageCode != 'fr',
        reason: locale.languageCode,
      );
      expect(texts.levelsSuffixYears(1), isNot(texts.levelsSuffixYears(5)));
    }
    final pl = lookupAppLocalizations(const Locale('pl'));
    for (final (String Function(int) said, bool suffix) in [
      (pl.levelsAtOrAboveMonths, false),
      (pl.levelsAboveMonths, false),
      (pl.levelsAtOrBelowMonths, false),
      (pl.levelsBelowMonths, false),
      (pl.levelsAtOrAboveYears, false),
      (pl.levelsAboveYears, false),
      (pl.levelsAtOrBelowYears, false),
      (pl.levelsBelowYears, false),
      (pl.levelsSuffixMonths, true),
      (pl.levelsSuffixYears, true),
    ]) {
      String form(int n) => suffix ? said(n) : _shape(said(n), n);
      expect({form(1), form(2), form(5)}, hasLength(3));
      expect(form(22), form(2));
      expect(form(12), form(5));
    }
  });
}
