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

// The delay of the offer to redo the positive check that the diver set
// (decision D117 (b); lib/rules/redo_offer.dart, withDiversDelay), pure.
//
// REQUIREMENTS.md, line 169: "The offer appears after 6 hours by default (or
// else we might bug the cave divers, who often have a long walk to their
// dive site), on every checklist that has a positive check." Arnaud's answer
// to R18 (docs/step-7/questions-for-arnaud.md, line 41): "a) Yes (up to
// 24h). b) Yes (it's his/her responsibility)".
//
// TEST FIXTURES, INVENTED: the instants, the list "trial" and its rows
// (test/rules/support/trial.dart), the delays of the invented files and the
// numbers of hours handed to the rule (the bounds of a setting are the
// caller's: test/data/settings/phone_settings_test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';

import 'support/shipped.dart';
import 'support/trial.dart';

/// TEST FIXTURE, INVENTED: the instant of the last change.
final DateTime _changed = DateTime.utc(2026, 3, 14, 9, 26, 53);

/// The invented file with the general rule GR3 = [value], or none.
CellTypesFile _withDelay(Decided<RuleValue>? value) {
  final trial = Trial();
  if (value != null) {
    trial.generalRules['cell-types.GR3'] = GeneralRule(
      id: 'cell-types.GR3',
      what: 'an invented rule',
      value: value,
      sources: src(SourceKind.requirements),
    );
  }
  return trial.cellTypes();
}

/// The invented list: a step and a positive check.
ChecklistList _list() => ChecklistList(
  id: 'trial.L1',
  title: txt('Invented checklist'),
  kind: const Known(ListKind.checklist),
  version: 1,
  madeFrom: const [],
  headers: const [],
  sections: [
    Section(
      id: 'trial.S1',
      title: const Known(null),
      rows: [
        Trial.row('R1'),
        Trial.row('R11', roles: const [StepRole.positiveCheck]),
      ],
    ),
  ],
);

RedoOffer? _offerAt(List<PositiveCheckRow> checks, Duration since) =>
    redoOfferAt(
      inProgress: true,
      lastChangedAt: _changed,
      checks: checks,
      now: _changed.add(since),
    );

void main() {
  const second = Duration(seconds: 1);

  group('the delay the diver set takes the place of the general rule GR3', () {
    for (final (what, file) in [
      ('the shipped cell types file', shippedCellTypes()),
      (
        'an invented file whose delay is 11 h',
        _withDelay(Known(NumberRuleValue(n('11'), FormatUnit.hours))),
      ),
    ]) {
      // TEST FIXTURES: whole numbers of hours.
      for (final hours in const [1, 3, 24]) {
        test('$what, the diver set $hours h: no offer one second under it, '
            'the offer at it, its delay in whole hours, with the rule of the '
            'file beside it', () {
          final rows = positiveCheckRowsOf(_list(), const {}, file);
          final checks = withDiversDelay(rows, hours, file);
          expect(checks.map((c) => c.stepKey), rows.map((r) => r.stepKey));
          final length = Duration(hours: hours);
          expect(_offerAt(checks, length - second), isNull);
          final offer = _offerAt(checks, length)!;
          expect(offer.stepKey, 'trial.R11');
          expect(offer.delay.unit, RedoDelayUnit.hours);
          expect(offer.delay.number, ExactDecimal.fromInt(hours));
          expect(offer.delay.length, length);
          final delay = checks.single.delay as RuleUsable<RedoDelay>;
          expect(delay.rule, generalRuleById(file, redoOfferDelayRule));
        });
      }
    }

    test('a rule of the file that is undecided, or of another form (a number '
        'with decimals), gives no offer by itself, and NONE with the '
        'diver\'s delay either: the rows come back unchanged (an undecided '
        'rule still waits for a question to Arnaud; the review of round 1 of '
        'the answers of 2026-12-23, M3)', () {
      for (final value in <Decided<RuleValue>>[
        const Undecided('cell-types.Q99'),
        Known(NumberRuleValue(n('2.5'), FormatUnit.hours)),
      ]) {
        final file = _withDelay(value);
        final rows = positiveCheckRowsOf(_list(), const {}, file);
        expect(_offerAt(rows, const Duration(days: 400)), isNull);
        final checks = withDiversDelay(rows, 2, file);
        expect(checks, same(rows));
        expect(_offerAt(checks, const Duration(hours: 2)), isNull);
        expect(_offerAt(checks, const Duration(days: 400)), isNull);
      }
    });

    test('a file with NO general rule GR3: the rows as they were, no offer, '
        'as before the setting (the diver\'s delay has no rule to stand in '
        'for)', () {
      final file = _withDelay(null);
      final rows = positiveCheckRowsOf(_list(), const {}, file);
      expect(withDiversDelay(rows, 2, file), same(rows));
      expect(_offerAt(rows, const Duration(days: 400)), isNull);
    });

    test('a list with no positive check: nothing to offer', () {
      final file = shippedCellTypes();
      expect(withDiversDelay(const [], 2, file), isEmpty);
    });
  });
}
