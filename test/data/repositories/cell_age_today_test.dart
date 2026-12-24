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

// The age of a cell sorted for a screen (docs/step-7/rules.md, 2.9;
// decisions D40 (k), D43 (o)): a warning beside an entry not judged that
// asks whether it is higher means "at least" its level; the levels left
// open and what cannot be judged for another reason are kept apart; nothing
// is dropped.
//
// TEST FIXTURES, INVENTED: every key, question and cell here is made up; no
// level, limit or question of a real sheet.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/cell_age_today.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart'
    show LimitForm, RunJudgement;

JudgedWarning _warning(int cell, String key, {WarningLevel? level}) =>
    JudgedWarning(
      level: level ?? WarningLevel.warning,
      cause: WarningCause.cellAge,
      place: RunPlace(cellId: cell),
      limit: AppliedLimitSpec(key: key, form: LimitForm.bound),
    );

NotJudged _open(int cell, String? what, Why why, {bool wouldRaise = false}) =>
    NotJudged(
      place: RunPlace(cellId: cell),
      what: what,
      why: why,
      wouldRaise: wouldRaise,
    );

const _q1 = WaitsFor('invented.Q1');
const _q2 = WaitsFor('invented.Q2');
const _unknown = Because(NotJudgedReason.cellTypeUnknown);
const _missing = Because(NotJudgedReason.generalRuleMissing);

void main() {
  test('a warning beside an entry that would raise it, about the same cell '
      'and the same key, means "at least" its level, with the question of '
      'that entry, which is not listed again', () {
    final sorted = classifyCellAge(
      RunJudgement(
        warnings: [_warning(1, 'invented.LV1')],
        notJudged: [_open(1, 'invented.LV1', _q1, wouldRaise: true)],
      ),
    );
    expect(sorted.warnings.single.warning, _warning(1, 'invented.LV1'));
    expect(sorted.warnings.single.atLeast, isTrue);
    expect(sorted.warnings.single.mayBeHigher, [_q1]);
    expect(sorted.notDecided, isEmpty);
    expect(sorted.cannotJudge, isEmpty);
  });

  test('an entry of another key, of another cell, or that would not raise '
      'it, leaves the warning decided and is listed apart, by the kind of '
      'its reason', () {
    final entries = [
      _open(1, 'invented.LV2', _q1, wouldRaise: true),
      _open(2, 'invented.LV1', _q2, wouldRaise: true),
      _open(1, 'invented.LV1', _q1),
      _open(1, null, _unknown),
      _open(1, 'invented.GR1', _missing, wouldRaise: true),
    ];
    final sorted = classifyCellAge(
      RunJudgement(warnings: [_warning(1, 'invented.LV1')], notJudged: entries),
    );
    expect(sorted.warnings.single.atLeast, isFalse);
    expect(sorted.warnings.single.mayBeHigher, isEmpty);
    expect(sorted.notDecided, [entries[0], entries[1], entries[2]]);
    expect(sorted.cannotJudge, [entries[3], entries[4]]);
  });

  test('two warnings of one cell, one paired: only that one is "at least"; '
      'the order of the rules is kept', () {
    final sorted = classifyCellAge(
      RunJudgement(
        warnings: [
          _warning(1, 'invented.LV1', level: WarningLevel.info),
          _warning(1, 'invented.LV2', level: WarningLevel.critical),
        ],
        notJudged: [
          _open(1, 'invented.LV2', _q2, wouldRaise: true),
          _open(1, 'invented.LV2', _unknown, wouldRaise: true),
        ],
      ),
    );
    expect(sorted.warnings.map((w) => w.warning.limit.key), [
      'invented.LV1',
      'invented.LV2',
    ]);
    expect(sorted.warnings.map((w) => w.atLeast), [false, true]);
    expect(sorted.warnings.last.mayBeHigher, [_q2, _unknown]);
    expect(sorted.notDecided, isEmpty);
    expect(sorted.cannotJudge, isEmpty);
  });

  test(
    'nothing is dropped: every entry is a reason of a warning, or listed '
    'once; an entry that would raise a warning that is not there is kept',
    () {
      final entries = [
        _open(3, 'invented.LV9', _q1, wouldRaise: true),
        _open(3, 'invented.LV9', _missing, wouldRaise: true),
        _open(3, null, _unknown),
        _open(3, null, _unknown),
      ];
      final sorted = classifyCellAge(RunJudgement(notJudged: entries));
      expect(sorted.warnings, isEmpty);
      expect(sorted.notDecided, [entries[0]]);
      expect(sorted.cannotJudge, [entries[1], entries[2], entries[3]]);
      expect(
        sorted,
        CellAgeJudged(
          notDecided: [entries[0]],
          cannotJudge: entries.sublist(1),
        ),
      );
      expect(classifyCellAge(RunJudgement()), CellAgeJudged());
      expect(const CellAgeNotJudged(), isNot(CellAgeJudged()));
    },
  );
}
