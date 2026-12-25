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

// The rule of the offer to redo the positive check (decision D86 (b);
// lib/rules/redo_offer.dart), pure, with a controlled instant.
//
// REQUIREMENTS.md, line 169: "When a checklist is reopened after a long
// pause, the earlier ticks stay as they are, and it reopens where it was
// left. We can offer to redo the positive check (the negative one is going
// to be false, because the unit is still full of oxygen). The offer appears
// after 6 hours by default (or else we might bug the cave divers, who often
// have a long walk to their dive site), on every checklist that has a
// positive check."
//
// The delay is read from the cell types file: from the SHIPPED file
// (assets/checklists/cell-types.json, general rule GR3), and from an
// INVENTED file whose delay is another, so that a number written in the
// code fails one of the two. TEST FIXTURES, INVENTED: the instants, the
// list "trial" and its rows (test/rules/support/trial.dart), the option of
// hardware, and the invented delays; none is a value of a rebreather.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';

import 'support/shipped.dart';
import 'support/trial.dart';

/// TEST FIXTURE, INVENTED: the instant of the last change.
final DateTime _changed = DateTime.utc(2026, 3, 14, 9, 26, 53);

/// TEST FIXTURE, INVENTED: an option of hardware that the unit lacks.
const String _option = 'trial.O9';

/// The invented file F with the general rule GR3 = [value].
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

/// The invented file F with the general rule GR14 = [value] (absent when
/// null).
CellTypesFile _withLargest(Decided<RuleValue>? value) {
  final trial = Trial();
  trial.generalRules.remove(redoOfferLargestDelayRule);
  if (value != null) {
    trial.generalRules[redoOfferLargestDelayRule] = GeneralRule(
      id: redoOfferLargestDelayRule,
      what: 'an invented rule',
      value: value,
      sources: src(SourceKind.arnaud),
    );
  }
  return trial.cellTypes();
}

/// The invented list with [rows].
ChecklistList _list(List<ChecklistRow> rows) => ChecklistList(
  id: 'trial.L1',
  title: txt('Invented checklist'),
  kind: const Known(ListKind.checklist),
  version: 1,
  madeFrom: const [],
  headers: const [],
  sections: [Section(id: 'trial.S1', title: const Known(null), rows: rows)],
);

/// The invented list: a step, a negative check, a positive check.
ChecklistList _withPositiveCheck({Decided<Hardware>? hardware}) => _list([
  Trial.row('R1'),
  Trial.row('R10', roles: const [StepRole.negativeCheck]),
  Trial.row(
    'R11',
    roles: const [StepRole.positiveCheck],
    hardware: hardware ?? const Known(AlwaysHardware()),
  ),
]);

/// The one list of the shipped Sidewinder file, decoded as shipped.
ChecklistList shippedSidewinderList() {
  const folder = 'assets/checklists';
  final cellTypes = shippedCellTypes();
  final appTexts = decodeAppTextsFileText(
    File('$folder/app-texts.json').readAsStringSync(),
  ).file!;
  return decodeModelFileText(
    File('$folder/sidewinder.json').readAsStringSync(),
    origin: ChecklistOrigin.shipped,
    cellTypes: cellTypes,
    appTexts: appTexts,
  ).file!.file.lists.single;
}

/// The reference of the source of [rule] that quotes REQUIREMENTS.md.
String _requirementSource(GeneralRule rule) => rule.sources
    .singleWhere((s) => s.kind == SourceKind.requirements)
    .reference!;

/// The length of the delay of [file], as the rule reads it.
Duration _lengthOf(CellTypesFile file) =>
    (readRedoOfferDelay(file) as RuleUsable<RedoDelay>).value.length;

RedoOffer? _offer(
  ChecklistList list,
  CellTypesFile file,
  Duration since, {
  bool inProgress = true,
  Set<String> options = const {},
}) => redoOfferAt(
  inProgress: inProgress,
  lastChangedAt: _changed,
  checks: positiveCheckRowsOf(list, options, file),
  now: _changed.add(since),
);

void main() {
  const second = Duration(seconds: 1);

  group('CHK-29 "The offer appears after 6 hours by default (or else we '
      'might bug the cave divers, who often have a long walk to their dive '
      'site)" (REQUIREMENTS.md, line 169), counted from the last change '
      'made in the checklist (plan, P29)', () {
    final files = {
      'the shipped cell types file': shippedCellTypes(),
      // TEST FIXTURE, INVENTED: a delay that no sheet gives.
      'an invented file whose delay is 13 min': _withDelay(
        Known(NumberRuleValue(n('13'), FormatUnit.minutes)),
      ),
      // TEST FIXTURE, INVENTED: another delay in hours.
      'an invented file whose delay is 11 h': _withDelay(
        Known(NumberRuleValue(n('11'), FormatUnit.hours)),
      ),
    };
    for (final MapEntry(key: name, value: file) in files.entries) {
      final delay = _lengthOf(file);
      test('$name: one second under the delay, no offer', () {
        expect(_offer(_withPositiveCheck(), file, delay - second), isNull);
      });
      test('$name: at the delay exactly, the offer (decision D86 (b): '
          '"after 6 hours" read as "6 hours or more")', () {
        final offer = _offer(_withPositiveCheck(), file, delay);
        expect(offer?.stepKey, 'trial.R11');
        expect(offer?.delay, (readRedoOfferDelay(file) as RuleUsable).value);
      });
      test('$name: long after the delay, the offer', () {
        expect(
          _offer(_withPositiveCheck(), file, delay * 3)?.stepKey,
          'trial.R11',
        );
      });
    }

    test('the delay of the shipped file is the one of the sentence of '
        'REQUIREMENTS.md that the file quotes as its origin, read from the '
        'file and never from the code', () {
      final rule = generalRuleById(shippedCellTypes(), redoOfferDelayRule)!;
      expect(
        rule.sources.map((s) => s.reference),
        contains(
          'The offer appears after 6 hours by default (or else we might bug '
          'the cave divers, who often have a long walk to their dive site), '
          'on every checklist that has a positive check.',
        ),
      );
      final read = readRedoOfferDelay(shippedCellTypes());
      final value = (read as RuleUsable<RedoDelay>).value;
      expect(value.unit, RedoDelayUnit.hours);
      // The number of the sentence, read from it, not written here.
      final quoted = RegExp(r'after (\d+) hours by default')
          .firstMatch(_requirementSource(rule))!
          .group(1)!;
      expect(value.number, n(quoted));
      expect(value.length, Duration(hours: int.parse(quoted)));
    });

    test('the two files give different delays: a number written in the '
        'code would fail one of them', () {
      expect(
        _lengthOf(shippedCellTypes()),
        isNot(_lengthOf(files['an invented file whose delay is 13 min']!)),
      );
    });

    test('a clock that moved back (now before the last change): no offer', () {
      expect(_offer(_withPositiveCheck(), shippedCellTypes(), -second), isNull);
    });
  });

  group('CHK-28 "We can offer to redo the positive check" (REQUIREMENTS.md, '
      'line 169): only while the checklist is in progress', () {
    test('a run that is closed (completed or aborted) gets no offer, long '
        'after the delay', () {
      final file = shippedCellTypes();
      expect(
        _offer(
          _withPositiveCheck(),
          file,
          _lengthOf(file) * 2,
          inProgress: false,
        ),
        isNull,
      );
    });

    test('with several rows of the positive check, the first in the order '
        'of the list', () {
      final file = shippedCellTypes();
      final list = _list([
        Trial.row('R1'),
        Trial.row('R12', roles: const [StepRole.positiveCheck]),
        Trial.row('R11', roles: const [StepRole.positiveCheck]),
      ]);
      expect(positiveCheckRowsOf(list, const {}, file).map((c) => c.stepKey), [
        'trial.R12',
        'trial.R11',
      ]);
      expect(_offer(list, file, _lengthOf(file))?.stepKey, 'trial.R12');
    });

    group('a general rule that cannot be read gives no offer, and nothing '
        'is guessed in its place', () {
      final cases = <String, (CellTypesFile, Why)>{
        'absent': (
          _withDelay(null),
          const Because(NotJudgedReason.generalRuleMissing),
        ),
        'undecided': (
          _withDelay(const Undecided('cell-types.Q99')),
          const WaitsFor('cell-types.Q99'),
        ),
        'with no unit': (
          _withDelay(Known(NumberRuleValue(n('7')))),
          const Because(NotJudgedReason.generalRuleForm),
        ),
        'in months': (
          _withDelay(Known(NumberRuleValue(n('7'), FormatUnit.months))),
          const Because(NotJudgedReason.generalRuleForm),
        ),
        // A delay with decimals: Dart's Duration takes a whole number in
        // its unit, and no number of the code converts a unit.
        'with decimals': (
          _withDelay(Known(NumberRuleValue(n('2.5'), FormatUnit.hours))),
          const Because(NotJudgedReason.generalRuleForm),
        ),
        'zero': (
          _withDelay(Known(NumberRuleValue(n('0'), FormatUnit.hours))),
          const Because(NotJudgedReason.generalRuleForm),
        ),
        'a level': (
          _withDelay(const Known(LevelRuleValue(WarningLevel.info))),
          const Because(NotJudgedReason.generalRuleForm),
        ),
      };
      for (final MapEntry(key: name, value: (file, why)) in cases.entries) {
        test(name, () {
          expect(readRedoOfferDelay(file), RuleNotUsable<RedoDelay>(why));
          expect(
            _offer(_withPositiveCheck(), file, const Duration(days: 400)),
            isNull,
          );
        });
      }
    });
  });

  group('CHK-30 "on every checklist that has a positive check" '
      '(REQUIREMENTS.md, line 169)', () {
    test('the shipped Sidewinder list has one: its row R37 (sidewinder.md: '
        '"Role: positive check", "Perform positive check. Check that cells '
        'maintain above 1.00")', () {
      final file = shippedCellTypes();
      final list = shippedSidewinderList();
      final checks = positiveCheckRowsOf(list, const {}, file);
      expect(checks.map((c) => c.stepKey), ['sidewinder.R37']);
      expect(_offer(list, file, _lengthOf(file))?.stepKey, 'sidewinder.R37');
    });

    test('an invented list with no positive check: never an offer', () {
      final file = shippedCellTypes();
      final list = _list([
        Trial.row('R1'),
        Trial.row('R10', roles: const [StepRole.negativeCheck]),
      ]);
      expect(positiveCheckRowsOf(list, const {}, file), isEmpty);
      for (final since in [
        _lengthOf(file),
        _lengthOf(file) * 10,
        const Duration(days: 4000),
      ]) {
        expect(_offer(list, file, since), isNull);
      }
    });

    test('a positive check on a row that does not apply to the unit: no '
        'offer; on a unit to which it applies, the offer', () {
      final file = shippedCellTypes();
      final list = _withPositiveCheck(
        hardware: const Known(OptionHardware(_option, present: true)),
      );
      expect(_offer(list, file, _lengthOf(file) * 2), isNull);
      expect(
        _offer(list, file, _lengthOf(file) * 2, options: {_option})?.stepKey,
        'trial.R11',
      );
    });

    test('a positive check under a parent that does not apply: no offer', () {
      final file = shippedCellTypes();
      final list = _list([
        Trial.row(
          'R1',
          hardware: const Known(OptionHardware(_option, present: true)),
        ),
        ChecklistRow(
          id: 'trial.R11',
          kind: const Known(RowKind.step),
          text: [txt('Invented step')],
          tick: const Known(Tick.mandatory),
          parent: 'trial.R1',
          roles: const [Known(StepRole.positiveCheck)],
        ),
      ]);
      expect(positiveCheckRowsOf(list, const {}, file), isEmpty);
    });

    test('a row whose hardware is not decided is shown and counts as '
        'applying (decision D61 (g)): the offer', () {
      final file = shippedCellTypes();
      final list = _withPositiveCheck(
        hardware: const Undecided<Hardware>('trial.Q98'),
      );
      expect(_offer(list, file, _lengthOf(file))?.stepKey, 'trial.R11');
    });

    test('a row whose role waits for a question is not known to be a '
        'positive check: no offer', () {
      final file = shippedCellTypes();
      final list = _list([
        ChecklistRow(
          id: 'trial.R11',
          kind: const Known(RowKind.step),
          text: [txt('Invented step')],
          tick: const Known(Tick.mandatory),
          roles: const [Undecided<StepRole>('trial.Q97')],
        ),
      ]);
      expect(positiveCheckRowsOf(list, const {}, file), isEmpty);
    });
  });

  group('R18 (a), "Yes (up to 24h)" (docs/step-7/questions-for-arnaud.md, '
      'line 41): the largest delay a diver may set is the general rule GR14, '
      'read in whole hours by one reader; nothing is guessed', () {
    test('the shipped file: usable, the number of its rule, in hours', () {
      final file = shippedCellTypes();
      final rule = generalRuleById(file, redoOfferLargestDelayRule)!;
      final value = rule.value.valueOrNull! as NumberRuleValue;
      expect(value.unit, FormatUnit.hours);
      expect(
        readRedoOfferLargestHours(file),
        RuleUsable(wholeNumber(value.number)!.toInt(), rule),
      );
    });

    // TEST FIXTURES, INVENTED: the numbers 11 and 11.0, which are not the
    // shipped one, so that a number written in the code fails.
    test('an invented file: its own number, a whole number of hours, also '
        'written with zero decimals', () {
      for (final text in ['11', '11.0']) {
        final file = _withLargest(
          Known(NumberRuleValue(n(text), FormatUnit.hours)),
        );
        expect(
          (readRedoOfferLargestHours(file) as RuleUsable<int>).value,
          11,
          reason: text,
        );
      }
    });

    final cases = <String, (CellTypesFile, Why)>{
      'absent': (
        _withLargest(null),
        const Because(NotJudgedReason.generalRuleMissing),
      ),
      'undecided': (
        _withLargest(const Undecided('cell-types.Q99')),
        const WaitsFor('cell-types.Q99'),
      ),
      'with no unit': (
        _withLargest(Known(NumberRuleValue(n('7')))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      // No unit is converted: the setting counts in whole hours.
      'in minutes': (
        _withLargest(Known(NumberRuleValue(n('420'), FormatUnit.minutes))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      'in seconds': (
        _withLargest(Known(NumberRuleValue(n('7'), FormatUnit.seconds))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      'in months': (
        _withLargest(Known(NumberRuleValue(n('7'), FormatUnit.months))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      'with decimals': (
        _withLargest(Known(NumberRuleValue(n('2.5'), FormatUnit.hours))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      'zero': (
        _withLargest(Known(NumberRuleValue(n('0'), FormatUnit.hours))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      'too large for a duration': (
        _withLargest(
          Known(NumberRuleValue(n('9223372036854775807'), FormatUnit.hours)),
        ),
        const Because(NotJudgedReason.generalRuleForm),
      ),
      'a level': (
        _withLargest(const Known(LevelRuleValue(WarningLevel.info))),
        const Because(NotJudgedReason.generalRuleForm),
      ),
    };
    for (final MapEntry(key: name, value: (file, why)) in cases.entries) {
      test('not usable: $name', () {
        expect(readRedoOfferLargestHours(file), RuleNotUsable<int>(why));
      });
    }

    test('the rule of the delay by default (GR3) is not the largest delay: '
        'the shipped file without GR14 has no largest delay, and its GR3 '
        'is still read', () {
      final shipped = shippedCellTypes();
      final file = CellTypesFile(
        defaultLanguage: shipped.defaultLanguage,
        sheet: shipped.sheet,
        version: shipped.version,
        cellTypes: shipped.cellTypes,
        levels: shipped.levels,
        definitions: shipped.definitions,
        generalRules: [
          for (final g in shipped.generalRules)
            if (g.id != redoOfferLargestDelayRule) g,
        ],
      );
      expect(readRedoOfferDelay(file), readRedoOfferDelay(shipped));
      expect(readRedoOfferDelay(file), isA<RuleUsable<RedoDelay>>());
      expect(
        readRedoOfferLargestHours(file),
        const RuleNotUsable<int>(Because(NotJudgedReason.generalRuleMissing)),
      );
    });
  });
}
