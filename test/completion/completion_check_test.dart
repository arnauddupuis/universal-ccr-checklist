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

// The completion check of lib/rules/completion.dart (docs/step-7/rules.md,
// section 10, "Completion"; decisions D46 (a), D61 (b) and (g)).
//
// Two parts:
// - the decision table of section 10, on an INVENTED model "inv" (below):
//   each row runs here, and the last test compares, row by row, what ran
//   with the lines of the document, word for word, as
//   test/rules/table_sync_test.dart does for the tables of section 3;
// - the REAL generated Sidewinder file of assets/checklists/, decoded as
//   shipped: its optional steps and its required values are read from the
//   lines of its sheet (docs/content/sidewinder.md, and the parts of the
//   worksheet in docs/content/cell-types.md), never typed here. The sheet
//   is a DRAFT, not validated: these tests hold what it says today.
//
// TEST FIXTURES, INVENTED: the model "inv", its identifiers, the cells, the
// numbers and texts typed, the dates and the questions are made up for the
// tests. None is a limit, level, duration or rule of any rebreather, cell
// or checklist, and none may be copied into lib/, into a content sheet or
// into a shipped file. The cell types file is the invented file "F" of
// rules.md, section 3 (test/rules/support/trial.dart).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/rules/completion.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../rules/support/trial.dart' show Trial, d, expectQuoted, n, txt;

// ------------------------------------------------- sentences of the rules

const field30 =
    'L84: "a checklist cannot be completed while a mandatory value is '
    'missing."';
const field59 =
    'L84: "A mandatory value of an optional step is needed only when the '
    'step is ticked."';
const field31 =
    'L85: "a checklist can be completed with a step left unanswered if and '
    'only if that step is marked optional."';
const field36 =
    'L86: "An optional step left unanswered when the checklist is completed '
    'is recorded as skipped."';
// Its requirement is one of M5 (the run screen offers no "skipped" on
// such a step): quoted here beside what the completion does, and not named.
const notSkippable = 'L86: "A step that is not optional cannot be skipped."';
const mandatoryValue =
    'L84: "If a field is marked mandatory, a value is needed to move '
    'forward"';
const hardwareItems =
    'L90: "some items only apply when the unit is equipped with specific '
    'hardware"';
const field12 =
    'L93: "The step can stay unticked when the checklist is completed"';
const field46 =
    'L93: "A pre-breathe left unticked appears in the record as skipped: we '
    'have no way of knowing if it has been done or not."';
const reminderRows =
    'L100: "steps that happen at or after entering the water are shown as a '
    'reminder only."';
const millivoltsWritten =
    'L99: "for the millivolts of the O2 sensors, in air and in oxygen, a '
    'tick is not enough, the value must be written."';

// --------------------------------------------- the invented model "inv"

/// The invented model "inv" of rules.md, section 10, as fields that a row
/// of the table may change before [model] builds it.
class Inv {
  /// The invented cell types file "F" of rules.md, section 3: its
  /// worksheet definition WD21 (WP21 and WP23 filled by the diver,
  /// required; WP22 and WP24 computed).
  final Trial f = Trial();

  Decided<Tick> r2Tick = const Known(Tick.mandatory);
  Decided<Tick>? r3Tick = const Known(Tick.optional);
  Decided<RowKind> r3Kind = const Known(RowKind.step);
  Decided<Tick> r4Tick = const Known(Tick.mandatory);
  Decided<RowKind> r4Kind = const Known(RowKind.step);
  Decided<bool> v4Required = const Known(true);
  Decided<List<RowValue>>? r4Values;
  Decided<Hardware> r9Hardware = const Known(
    OptionHardware('inv.O1', present: true),
  );
  Decided<Hardware>? v9Hardware;
  Decided<String?> w1Definition = const Known('cell-types.WD21');
  List<Fill> r12Fills = const [];
  Map<String, Decided<String>> w1Columns = {
    'inv.C1': const Known('cell-types.WP21'),
    'inv.C2': const Known('cell-types.WP22'),
    'inv.C3': const Known('cell-types.WP23'),
  };

  static RowValue value(
    String id,
    ValueType type, {
    Decided<bool> required = const Known(true),
    bool perCell = false,
    Decided<Hardware>? hardware,
    List<ChoiceOption> options = const [],
    bool header = false,
  }) => RowValue(
    id: 'inv.$id',
    type: Known(type),
    unit: Known(switch (type) {
      ValueType.number => FormatUnit.bar,
      ValueType.cellMillivoltsInAir => FormatUnit.millivolts,
      _ => null,
    }),
    required: required,
    perCell: perCell,
    label: header ? null : const Known(null),
    options: options,
    hardware: hardware,
  );

  static ChecklistRow step(
    String id, {
    Decided<RowKind> kind = const Known(RowKind.step),
    Decided<Tick>? tick = const Known(Tick.mandatory),
    String? parent,
    Decided<List<RowValue>>? values = const Known([]),
    List<Fill> fills = const [],
    Decided<Hardware>? hardware = const Known(AlwaysHardware()),
  }) => ChecklistRow(
    id: 'inv.$id',
    kind: kind,
    parent: parent == null ? null : 'inv.$parent',
    text: [txt('Invented step')],
    tick: tick,
    values: values,
    fills: fills,
    hardware: hardware,
  );

  List<ChecklistRow> rows() => [
    step('R2', tick: r2Tick),
    step('R3', kind: r3Kind, tick: r3Tick),
    step(
      'R4',
      kind: r4Kind,
      tick: r4Tick,
      values:
          r4Values ??
          Known([
            value('V4', ValueType.number, required: v4Required),
            value('V5', ValueType.number, required: const Known(false)),
          ]),
    ),
    step(
      'R5',
      tick: const Known(Tick.optional),
      values: Known([value('V6', ValueType.text)]),
    ),
    step(
      'R6',
      values: Known([
        value('V7', ValueType.cellMillivoltsInAir, perCell: true),
      ]),
    ),
    step(
      'R7',
      fills: [
        Fill(worksheet: 'inv.W1', columns: ['inv.C1', 'inv.C2']),
      ],
    ),
    step(
      'R8',
      kind: const Known(RowKind.subStep),
      tick: const Known(Tick.none),
      parent: 'R7',
      values: null,
      hardware: null,
      fills: [
        Fill(worksheet: 'inv.W1', columns: ['inv.C3']),
      ],
    ),
    step(
      'R9',
      hardware: r9Hardware,
      values: Known([value('V9', ValueType.number, hardware: v9Hardware)]),
    ),
    step('R10', kind: const Known(RowKind.reminder), tick: null, values: null),
    step(
      'R11',
      kind: const Known(RowKind.note),
      tick: null,
      values: null,
      hardware: null,
    ),
    step(
      'R12',
      values: Known([
        value(
          'V12',
          ValueType.choice,
          options: [
            ChoiceOption(id: 'inv.V12.a', text: txt('Invented option')),
            ChoiceOption(id: 'inv.V12.b', text: txt('Invented option')),
          ],
        ),
      ]),
      fills: r12Fills,
    ),
  ];

  ChecklistList list() => ChecklistList(
    id: 'inv.L1',
    title: txt('Invented checklist'),
    kind: const Known(ListKind.checklist),
    version: 1,
    madeFrom: const [],
    headers: [
      ChecklistRow(
        id: 'inv.R1',
        kind: const Known(RowKind.header),
        text: [txt('Invented header')],
        field: HeaderField.other,
        values: Known([value('V1', ValueType.number, header: true)]),
      ),
    ],
    sections: [Section(id: 'inv.S1', title: const Known(null), rows: rows())],
  );

  ModelFile model() => ModelFile(
    defaultLanguage: 'en',
    model: ModelHead(
      id: 'inv',
      name: txt('Invented rebreather'),
      cellsAllowed: const Known([3]),
      cellsByDefault: const Known(3),
      options: [
        NamedThing(id: 'inv.O1', name: txt('Invented option')),
        NamedThing(id: 'inv.O2', name: txt('Invented option')),
      ],
      batteries: const [],
    ),
    sources: const [],
    worksheets: [
      Worksheet(
        id: 'inv.W1',
        title: const Known(null),
        definition: w1Definition,
        columns: [
          for (final MapEntry(:key, :value) in w1Columns.entries)
            WorksheetColumn(id: key, label: const Known(null), part: value),
        ],
      ),
      Worksheet(
        id: 'inv.W2',
        title: const Known(null),
        definition: const Known(null),
        columns: [
          WorksheetColumn(
            id: 'inv.C5',
            label: const Known(null),
            own: PartBody(
              filled: const Known(FilledBy.diver),
              holds: const Known(
                Holds(
                  type: Known(PartType.number),
                  unit: Known(FormatUnit.millivolts),
                  required: Known(true),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
    lists: [list()],
  );
}

/// A run of the list of "inv": by default COMPLETE, every step with a tick
/// passed and every required value typed; a row of the table takes things
/// out of it.
class Done {
  Done() {
    for (final code in const [
      'R2',
      'R3',
      'R4',
      'R5',
      'R6',
      'R7',
      'R9',
      'R12',
    ]) {
      answer(code, AnswerState.passed);
    }
    type('R1', 'V1', '3.5');
    type('R4', 'V4', '7.25');
    text('R5', 'V6', 'Invented text');
    for (final cell in cells.keys) {
      type('R6', 'V7', '41.5', cell: cell);
      type('R7', 'C1', '42.5', cell: cell);
      type('R8', 'C3', '91.5', cell: cell);
    }
    type('R9', 'V9', '2.5');
    text('R12', 'V12', 'inv.V12.a');
  }

  Set<String> options = {'inv.O1'};
  int cellCount = 3;

  /// The cells of the unit: invented identifiers 21, 22, 23 at the
  /// positions 1, 2, 3.
  final Map<int, RunCell> cells = {
    21: RunCell(cellId: 21, position: 1, installationDate: d('2024-06-01')),
    22: RunCell(cellId: 22, position: 2, installationDate: d('2024-06-01')),
    23: RunCell(cellId: 23, position: 3, installationDate: d('2024-06-01')),
  };

  final Map<String, AnswerState> _states = {};
  final List<RunValue> _values = [];
  final Map<int, String> _texts = {};
  int _lastId = 0;

  int _answerId(String code) => int.parse(code.substring(1)) * 10;

  /// The answer of the row [code] (without its prefix).
  void answer(String code, AnswerState state) => _states[code] = state;

  /// No answer at all for [code].
  void unanswer(String code) => _states.remove(code);

  void _add(
    String code,
    String key,
    ExactDecimal? number,
    String? text,
    int? cell,
  ) {
    _states.putIfAbsent(code, () => AnswerState.notAnswered);
    final id = ++_lastId;
    _values.add(
      RunValue(
        valueId: id,
        answerId: _answerId(code),
        stepKey: 'inv.$code',
        valueKey: 'inv.$key',
        subject: cell == null ? const AboutNothing() : AboutCell(cell),
        number: number,
        cellTypeKey: cell == null ? null : 'cell-types.CT21',
      ),
    );
    if (text != null) _texts[id] = text;
  }

  /// A number typed for [key] at [code], about [cell].
  void type(String code, String key, String number, {int? cell}) =>
      _add(code, key, n(number), null, cell);

  /// A text stored for [key] at [code] with no number: a text or a choice,
  /// or a number half typed (decision D61 (b)).
  void text(String code, String key, String text, {int? cell}) =>
      _add(code, key, null, text, cell);

  /// Takes out every value stored for [key] at [code] (about [cell] only,
  /// when given).
  void remove(String code, String key, {int? cell}) {
    final gone = _values
        .where(
          (v) =>
              v.stepKey == 'inv.$code' &&
              v.valueKey == 'inv.$key' &&
              (cell == null || v.subject == AboutCell(cell)),
        )
        .toList();
    for (final v in gone) {
      _values.remove(v);
      _texts.remove(v.valueId);
    }
  }

  /// Replaces what is stored for [key] at [code] by the text [typed] with
  /// no number.
  void halfType(String code, String key, String typed, {int? cell}) {
    remove(code, key, cell: cell);
    text(code, key, typed, cell: cell);
  }

  CompletionInput input(Inv inv) => CompletionInput(
    run: RunJudgementInput(
      list: inv.list(),
      model: inv.model(),
      cellTypes: inv.f.cellTypes(),
      date: d('2024-06-15'),
      hardwareOptions: options,
      answers: [
        for (final MapEntry(:key, :value) in _states.entries)
          RunAnswer(
            answerId: _answerId(key),
            stepKey: 'inv.$key',
            state: value,
          ),
      ],
      values: _values,
      cells: cells,
    ),
    cellCount: cellCount,
    texts: _texts,
  );
}

String _short(String key) => key.startsWith('inv.') ? key.substring(4) : key;

/// "kind @row.value pN cN ?question" for a reason; "skip @row" for a step
/// that the closing records as skipped.
List<String> summarise(CompletionCheck check) => [
  for (final b in check.blockers)
    [
      '${b.kind.name} @${_short(b.stepKey)}',
      if (b.valueKey != null) '.${_short(b.valueKey!)}',
      if (b.position != null) ' p${b.position}',
      if (b.cellId != null) ' c${b.cellId}',
      if (b.question != null) ' ?${_short(b.question!)}',
    ].join(),
  for (final s in check.skippedAtCompletion) 'skip @${_short(s)}',
];

// ------------------------------------------------------- the table rows

/// One row of the table of rules.md, section 10: its number, the
/// requirement it proves ("none" when it proves none: a decision of the
/// main session), the part of the sentence it proves when it proves one
/// part, the sentence of REQUIREMENTS.md it quotes, its input and expected
/// words as the document writes them, what it changes in the complete run,
/// and the result it expects.
class CompletionRow {
  const CompletionRow(
    this.id,
    this.requirement,
    this.sentence,
    this.input,
    this.words,
    this.setup,
    this.expected, {
    this.part,
  });

  final String id;
  final String requirement;
  final String sentence;
  final String input;
  final String words;
  final void Function(Inv inv, Done run) setup;
  final List<String> expected;
  final String? part;

  /// Its line of the document.
  String get line =>
      '| $id | $requirement | $input | $words | '
      '${expected.isEmpty ? 'none' : expected.map((e) => '`$e`').join('; ')} |';
}

const _failed = AnswerState.failed;
const _skipped = AnswerState.skipped;
const _notAnswered = AnswerState.notAnswered;

final List<CompletionRow> rows = [
  CompletionRow(
    'CP.1',
    'none',
    field31,
    'the complete run, from which every other row starts: every step with a '
        'tick passed, every required value typed',
    'none: the baseline of the table; the reminder R10, the note R11, the '
        'computed column C2 and the optional V5 ask nothing',
    (inv, run) {},
    const [],
  ),
  CompletionRow(
    'CP.2',
    'FIELD-31',
    field31,
    'R2 (mandatory) not answered: no answer at all',
    'refused at R2',
    (inv, run) => run.unanswer('R2'),
    const ['mandatoryStepUnanswered @R2'],
  ),
  CompletionRow(
    'CP.3',
    'FIELD-31',
    field31,
    'R2 (mandatory) with an answer `notAnswered`',
    'refused at R2',
    (inv, run) => run.answer('R2', _notAnswered),
    const ['mandatoryStepUnanswered @R2'],
  ),
  CompletionRow(
    'CP.4',
    'FIELD-31',
    field31,
    'R3 (optional) not answered',
    'completes; R3 is listed to be recorded as skipped',
    (inv, run) => run.unanswer('R3'),
    const ['skip @R3'],
  ),
  CompletionRow(
    'CP.5',
    'FIELD-36',
    field36,
    'R3 and R5 (optional) not answered, V6 empty',
    'completes; both are listed, in the order of the list',
    (inv, run) {
      run.unanswer('R3');
      run.unanswer('R5');
      run.remove('R5', 'V6');
    },
    const ['skip @R3', 'skip @R5'],
    part:
        'which steps the completion lists to be recorded as skipped; the '
        'recording is the closing\'s',
  ),
  CompletionRow(
    'CP.6',
    'none',
    notSkippable,
    'R2 (mandatory) skipped',
    'refused at R2, and R2 is not listed as skipped',
    (inv, run) => run.answer('R2', _skipped),
    const ['mandatoryStepSkipped @R2'],
  ),
  CompletionRow(
    'CP.7',
    'none',
    field31,
    'R3 (optional) skipped',
    'completes; nothing to list: it is skipped already',
    (inv, run) => run.answer('R3', _skipped),
    const [],
  ),
  CompletionRow(
    'CP.8',
    'none',
    field31,
    'R2 (mandatory) failed',
    'completes: a failed step is answered (its warning is the rules\', R10)',
    (inv, run) => run.answer('R2', _failed),
    const [],
  ),
  CompletionRow(
    'CP.9',
    'FIELD-30',
    field30,
    'R4 passed, V4 (required) not stored',
    'refused at V4',
    (inv, run) => run.remove('R4', 'V4'),
    const ['requiredValueMissing @R4.V4'],
  ),
  CompletionRow(
    'CP.10',
    'FIELD-30',
    field30,
    'R4 passed, V4 stored as the text "7," with no number (half typed)',
    'refused at V4: what is judged is what the screen shows (decision D61 '
        '(b))',
    (inv, run) => run.halfType('R4', 'V4', '7,'),
    const ['requiredValueMissing @R4.V4'],
  ),
  CompletionRow(
    'CP.11',
    'none',
    field30,
    'R4 passed, V5 (optional) not stored',
    'none',
    (inv, run) => run.remove('R4', 'V5'),
    const [],
  ),
  CompletionRow(
    'CP.12',
    'FIELD-30',
    field30,
    'R4 (mandatory) failed, V4 not stored',
    'refused at V4: a failed mandatory step still asks its required values '
        '(decision D63 (a))',
    (inv, run) {
      run.answer('R4', _failed);
      run.remove('R4', 'V4');
    },
    const ['requiredValueMissing @R4.V4'],
  ),
  CompletionRow(
    'CP.13',
    'FIELD-59',
    field59,
    'R5 (optional) passed, V6 (required) not stored',
    'refused at V6',
    (inv, run) => run.remove('R5', 'V6'),
    const ['requiredValueMissing @R5.V6'],
  ),
  CompletionRow(
    'CP.14',
    'FIELD-59',
    field59,
    'R5 (optional) not answered, V6 not stored',
    'completes; R5 is listed to be recorded as skipped',
    (inv, run) {
      run.unanswer('R5');
      run.remove('R5', 'V6');
    },
    const ['skip @R5'],
  ),
  CompletionRow(
    'CP.15',
    'FIELD-59',
    field59,
    'R5 (optional) skipped, V6 not stored',
    'completes: no value is asked on a skipped step (decision D46 (a))',
    (inv, run) {
      run.answer('R5', _skipped);
      run.remove('R5', 'V6');
    },
    const [],
  ),
  CompletionRow(
    'CP.16',
    'none',
    field59,
    'R5 (optional) failed, V6 not stored',
    'completes: a failed optional step is not ticked, and asks no value '
        '(decision D63 (a))',
    (inv, run) {
      run.answer('R5', _failed);
      run.remove('R5', 'V6');
    },
    const [],
  ),
  CompletionRow(
    'CP.17',
    'FIELD-30',
    field30,
    'R5 passed, V6 stored as three spaces',
    'refused at V6: a text of spaces is no text',
    (inv, run) => run.halfType('R5', 'V6', '   '),
    const ['requiredValueMissing @R5.V6'],
  ),
  CompletionRow(
    'CP.18',
    'FIELD-30',
    field30,
    'R6 passed, V7 (per cell) not stored for cell 22',
    'refused at V7, position 2',
    (inv, run) => run.remove('R6', 'V7', cell: 22),
    const ['requiredValueMissing @R6.V7 p2'],
  ),
  CompletionRow(
    'CP.19',
    'FIELD-30',
    field30,
    'R6 passed, V7 stored for cell 21 only',
    'refused at V7, positions 2 and 3: one cell is not every cell',
    (inv, run) {
      run.remove('R6', 'V7', cell: 22);
      run.remove('R6', 'V7', cell: 23);
    },
    const ['requiredValueMissing @R6.V7 p2', 'requiredValueMissing @R6.V7 p3'],
  ),
  CompletionRow(
    'CP.20',
    'FIELD-30',
    field30,
    'R6 passed, V7 of cell 23 stored as the text "41," with no number',
    'refused at V7, position 3, cell 23',
    (inv, run) => run.halfType('R6', 'V7', '41,', cell: 23),
    const ['requiredValueMissing @R6.V7 p3 c23'],
  ),
  CompletionRow(
    'CP.21',
    'FIELD-30',
    field30,
    'the run froze 2 cells; V7, C1 and C3 of cell 23 (position 3) not stored',
    'none: position 3 is no blank of this run',
    (inv, run) {
      run.cellCount = 2;
      run.remove('R6', 'V7', cell: 23);
      run.remove('R7', 'C1', cell: 23);
      run.remove('R8', 'C3', cell: 23);
    },
    const [],
  ),
  CompletionRow(
    'CP.22',
    'FIELD-30',
    field30,
    'R7 passed, C1 (part WP21, filled by the diver, required) not stored for '
        'cell 21',
    'refused at C1, position 1',
    (inv, run) => run.remove('R7', 'C1', cell: 21),
    const ['requiredValueMissing @R7.C1 p1'],
  ),
  CompletionRow(
    'CP.23',
    'FIELD-30',
    field30,
    'R7 passed, C3 (filled at the sub-step R8, which has no tick) not stored '
        'for cell 22',
    'refused at C3 of R8, position 2: asked as the step that holds the tick, '
        'R7, is passed',
    (inv, run) => run.remove('R8', 'C3', cell: 22),
    const ['requiredValueMissing @R8.C3 p2'],
  ),
  CompletionRow(
    'CP.24',
    'FIELD-30',
    field30,
    'R7 (mandatory) failed; C1 and C3 not stored',
    'refused at C1 and at C3 of its sub-step R8, at every position: a failed '
        'mandatory step still asks its columns (decision D63 (a))',
    (inv, run) {
      run.answer('R7', _failed);
      run.remove('R7', 'C1');
      run.remove('R8', 'C3');
    },
    const [
      'requiredValueMissing @R7.C1 p1',
      'requiredValueMissing @R7.C1 p2',
      'requiredValueMissing @R7.C1 p3',
      'requiredValueMissing @R8.C3 p1',
      'requiredValueMissing @R8.C3 p2',
      'requiredValueMissing @R8.C3 p3',
    ],
  ),
  CompletionRow(
    'CP.25',
    'FIELD-30',
    field30,
    'V1 of the header R1 (required) not stored',
    'refused at V1: a value of a header has no step, it is always asked',
    (inv, run) => run.remove('R1', 'V1'),
    const ['requiredValueMissing @R1.V1'],
  ),
  CompletionRow(
    'CP.26',
    'none',
    hardwareItems,
    'the unit has no option; R9 (with `inv.O1`) not answered, V9 not stored',
    'completes: R9 does not apply, it asks nothing and is not listed',
    (inv, run) {
      run.options = {};
      run.unanswer('R9');
      run.remove('R9', 'V9');
    },
    const [],
  ),
  CompletionRow(
    'CP.27',
    'none',
    hardwareItems,
    'R9 with hardware undecided (`inv.Q9`), not answered',
    'refused at R9: a row whose hardware is not decided is shown, and asks '
        'what it asks (rules.md, O6)',
    (inv, run) {
      inv.r9Hardware = const Undecided('inv.Q9');
      run.unanswer('R9');
    },
    const ['mandatoryStepUnanswered @R9'],
  ),
  CompletionRow(
    'CP.28',
    'none',
    hardwareItems,
    'V9 with `inv.O2`, which the unit does not have; R9 passed, V9 not stored',
    'completes: V9 does not apply',
    (inv, run) {
      inv.v9Hardware = const Known(OptionHardware('inv.O2', present: true));
      run.remove('R9', 'V9');
    },
    const [],
  ),
  CompletionRow(
    'CP.29',
    'none',
    field31,
    'R3 with its tick undecided (`inv.Q3`), not answered',
    'refused, with the question: mandatory under one answer; not listed as '
        'skipped (decision D61 (g))',
    (inv, run) {
      inv.r3Tick = const Undecided('inv.Q3');
      run.unanswer('R3');
    },
    const ['notDecided @R3 ?Q3'],
  ),
  CompletionRow(
    'CP.30',
    'none',
    notSkippable,
    'R3 with its tick undecided (`inv.Q3`), skipped',
    'refused, with the question',
    (inv, run) {
      inv.r3Tick = const Undecided('inv.Q3');
      run.answer('R3', _skipped);
    },
    const ['notDecided @R3 ?Q3'],
  ),
  CompletionRow(
    'CP.31',
    'none',
    field31,
    'R3 with its tick undecided (`inv.Q3`), passed',
    'none: every answer of the tick accepts a passed step',
    (inv, run) => inv.r3Tick = const Undecided('inv.Q3'),
    const [],
  ),
  CompletionRow(
    'CP.32',
    'none',
    field30,
    'V4 with `required` undecided (`inv.Q4`); R4 passed, V4 not stored',
    'refused, with the question',
    (inv, run) {
      inv.v4Required = const Undecided('inv.Q4');
      run.remove('R4', 'V4');
    },
    const ['notDecided @R4.V4 ?Q4'],
  ),
  CompletionRow(
    'CP.33',
    'none',
    field30,
    'V4 with `required` undecided (`inv.Q4`); R4 passed, V4 typed',
    'none',
    (inv, run) => inv.v4Required = const Undecided('inv.Q4'),
    const [],
  ),
  CompletionRow(
    'CP.34',
    'none',
    field30,
    'the values of R4 undecided (`inv.Q40`); R4 passed',
    'refused, with the question: one answer may give R4 a required value',
    (inv, run) => inv.r4Values = const Undecided('inv.Q40'),
    const ['notDecided @R4 ?Q40'],
  ),
  CompletionRow(
    'CP.35',
    'none',
    millivoltsWritten,
    'WP21 with `required` undecided (`cell-types.Q21`); C1 not stored for '
        'cell 21',
    'refused at C1, position 1, with the question',
    (inv, run) {
      inv.f.changePart(
        'WP21',
        (b) => PartBody(
          filled: b.filled,
          holds: Known(
            Holds(
              type: b.holds!.valueOrNull!.type,
              unit: b.holds!.valueOrNull!.unit,
              required: const Undecided('cell-types.Q21'),
            ),
          ),
        ),
      );
      run.remove('R7', 'C1', cell: 21);
    },
    const ['notDecided @R7.C1 p1 ?cell-types.Q21'],
  ),
  CompletionRow(
    'CP.36',
    'none',
    millivoltsWritten,
    'the definition of W1 undecided (`inv.Q50`); C1 not stored for cell 21',
    'refused at C1, position 1, and at C2, never stored, at every position, '
        'with the question: with the definition open, what C2 holds is open '
        'too',
    (inv, run) {
      inv.w1Definition = const Undecided('inv.Q50');
      run.remove('R7', 'C1', cell: 21);
    },
    const [
      'notDecided @R7.C1 p1 ?Q50',
      'notDecided @R7.C2 p1 ?Q50',
      'notDecided @R7.C2 p2 ?Q50',
      'notDecided @R7.C2 p3 ?Q50',
    ],
  ),
  CompletionRow(
    'CP.37',
    'none',
    millivoltsWritten,
    'C1 shows a part that WD21 does not have (`cell-types.WP99`, a file that '
        'the decoder refuses); C1 not stored for cell 21',
    'refused at C1, position 1: what it holds cannot be read',
    (inv, run) {
      inv.w1Columns['inv.C1'] = const Known('cell-types.WP99');
      run.remove('R7', 'C1', cell: 21);
    },
    const ['notReadable @R7.C1 p1'],
  ),
  CompletionRow(
    'CP.38',
    'FIELD-30',
    field30,
    'R12 passed, V12 (a choice, required) stored as the text "inv.V12.c", '
        'which is not one of its options',
    'refused at V12',
    (inv, run) => run.halfType('R12', 'V12', 'inv.V12.c'),
    const ['requiredValueMissing @R12.V12'],
  ),
  CompletionRow(
    'CP.39',
    'none',
    reminderRows,
    'an answer `notAnswered` on the reminder R10 and on the note R11',
    'none: a row without tick asks nothing',
    (inv, run) {
      run.answer('R10', _notAnswered);
      run.answer('R11', _notAnswered);
    },
    const [],
  ),
  CompletionRow(
    'CP.40',
    'FIELD-31',
    field31,
    'R2 not answered, R3 not answered, V4 not stored, V7 of cell 23 not stored',
    'every reason, in the order of the list, then the steps to record as '
        'skipped',
    (inv, run) {
      run.unanswer('R2');
      run.unanswer('R3');
      run.remove('R4', 'V4');
      run.remove('R6', 'V7', cell: 23);
    },
    const [
      'mandatoryStepUnanswered @R2',
      'requiredValueMissing @R4.V4',
      'requiredValueMissing @R6.V7 p3',
      'skip @R3',
    ],
  ),
  CompletionRow(
    'CP.41',
    'FIELD-30',
    field30,
    'R12 also fills C5 of the printed table `inv.W2` (filled by the diver, '
        'required); C5 stored for cell 21 only',
    'refused at C5, positions 2 and 3',
    (inv, run) {
      inv.r12Fills = [
        Fill(worksheet: 'inv.W2', columns: ['inv.C5']),
      ];
      run.type('R12', 'C5', '12.5', cell: 21);
    },
    const [
      'requiredValueMissing @R12.C5 p2',
      'requiredValueMissing @R12.C5 p3',
    ],
  ),
  CompletionRow(
    'CP.42',
    'none',
    millivoltsWritten,
    'what WP21 holds undecided (`cell-types.Q23`); C1 not stored for cell 21',
    'refused at C1, position 1, with the question',
    (inv, run) {
      inv.f.changePart(
        'WP21',
        (b) => PartBody(
          filled: b.filled,
          holds: const Undecided('cell-types.Q23'),
        ),
      );
      run.remove('R7', 'C1', cell: 21);
    },
    const ['notDecided @R7.C1 p1 ?cell-types.Q23'],
  ),
  CompletionRow(
    'CP.43',
    'none',
    millivoltsWritten,
    'who fills WP21 undecided (`cell-types.Q24`), its `required` true; C1 not '
        'stored for cell 21',
    'refused at C1, position 1, with the question',
    (inv, run) {
      inv.f.changePart(
        'WP21',
        (b) =>
            PartBody(filled: const Undecided('cell-types.Q24'), holds: b.holds),
      );
      run.remove('R7', 'C1', cell: 21);
    },
    const ['notDecided @R7.C1 p1 ?cell-types.Q24'],
  ),
  CompletionRow(
    'CP.44',
    'none',
    millivoltsWritten,
    'who fills WP21 undecided (`cell-types.Q24`), its `required` false; C1 '
        'not stored for cell 21',
    'none: no answer asks it',
    (inv, run) {
      inv.f.changePart(
        'WP21',
        (b) => PartBody(
          filled: const Undecided('cell-types.Q24'),
          holds: Known(
            Holds(
              type: b.holds!.valueOrNull!.type,
              unit: b.holds!.valueOrNull!.unit,
              required: const Known(false),
            ),
          ),
        ),
      );
      run.remove('R7', 'C1', cell: 21);
    },
    const [],
  ),
  CompletionRow(
    'CP.45',
    'none',
    millivoltsWritten,
    'WP21 filled by the diver with no `required` (a file that the decoder '
        'refuses); C1 not stored for cell 21',
    'refused at C1, position 1: what it asks cannot be read',
    (inv, run) {
      inv.f.changePart(
        'WP21',
        (b) => PartBody(
          filled: b.filled,
          holds: Known(
            Holds(
              type: b.holds!.valueOrNull!.type,
              unit: b.holds!.valueOrNull!.unit,
            ),
          ),
        ),
      );
      run.remove('R7', 'C1', cell: 21);
    },
    const ['notReadable @R7.C1 p1'],
  ),
  CompletionRow(
    'CP.46',
    'none',
    field31,
    'R3 with its tick undecided (`inv.Q3`), failed',
    'none: every answer of the tick accepts a failed step, and R3 has no '
        'value',
    (inv, run) {
      inv.r3Tick = const Undecided('inv.Q3');
      run.answer('R3', _failed);
    },
    const [],
  ),
  CompletionRow(
    'CP.47',
    'none',
    field30,
    'R4 with its tick undecided (`inv.Q41`), failed, V4 not stored',
    'refused at V4: under the answer `mandatory` a failed step asks its '
        'values (decisions D61 (g), D63 (a))',
    (inv, run) {
      inv.r4Tick = const Undecided('inv.Q41');
      run.answer('R4', _failed);
      run.remove('R4', 'V4');
    },
    const ['requiredValueMissing @R4.V4'],
  ),
  CompletionRow(
    'CP.48',
    'FIELD-31',
    field31,
    'R4 (mandatory) not answered, V4 not stored',
    'refused at R4 only: the step refuses, and its values are not listed '
        'beside it',
    (inv, run) {
      run.unanswer('R4');
      run.remove('R4', 'V4');
    },
    const ['mandatoryStepUnanswered @R4'],
  ),
  CompletionRow(
    'CP.49',
    'none',
    field36,
    'R5 (optional) not answered, V6 typed',
    'completes; R5 is listed to be recorded as skipped; the value typed is '
        'not read',
    (inv, run) => run.unanswer('R5'),
    const ['skip @R5'],
  ),
  CompletionRow(
    'CP.50',
    'FIELD-30',
    field30,
    'R6 passed, V7 (per cell) not stored for any cell',
    'refused at V7, at every position',
    (inv, run) => run.remove('R6', 'V7'),
    const [
      'requiredValueMissing @R6.V7 p1',
      'requiredValueMissing @R6.V7 p2',
      'requiredValueMissing @R6.V7 p3',
    ],
  ),
  CompletionRow(
    'CP.51',
    'none',
    field31,
    'R3 with its kind undecided (`inv.Q42`), its tick optional, not answered',
    'refused, with the question of its kind: a row that may be a step is '
        'not left unanswered in silence, and is not listed as skipped '
        '(decision D63 (b))',
    (inv, run) {
      inv.r3Kind = const Undecided('inv.Q42');
      run.unanswer('R3');
    },
    const ['notDecided @R3 ?Q42'],
  ),
  CompletionRow(
    'CP.52',
    'none',
    notSkippable,
    'R4 with its kind undecided (`inv.Q43`), skipped, V4 not stored',
    'refused at R4, with the question of its kind; its values are not '
        'listed beside it',
    (inv, run) {
      inv.r4Kind = const Undecided('inv.Q43');
      run.answer('R4', _skipped);
      run.remove('R4', 'V4');
    },
    const ['notDecided @R4 ?Q43'],
  ),
  CompletionRow(
    'CP.53',
    'none',
    field30,
    'R4 with its kind undecided (`inv.Q43`), passed, V4 not stored',
    'refused at V4: the values of the row follow its own answer',
    (inv, run) {
      inv.r4Kind = const Undecided('inv.Q43');
      run.remove('R4', 'V4');
    },
    const ['requiredValueMissing @R4.V4'],
  ),
  CompletionRow(
    'CP.54',
    'none',
    field30,
    'R4 with its kind undecided (`inv.Q43`), failed, V4 not stored',
    'refused at V4: with its kind, its tick is not decided, and under one '
        'answer a failed step asks its values (decision D63 (a))',
    (inv, run) {
      inv.r4Kind = const Undecided('inv.Q43');
      run.answer('R4', _failed);
      run.remove('R4', 'V4');
    },
    const ['requiredValueMissing @R4.V4'],
  ),
  CompletionRow(
    'CP.55',
    'none',
    field30,
    'R4 with its kind undecided (`inv.Q43`), passed, V4 typed',
    'none: every answer accepts a passed row with its values',
    (inv, run) => inv.r4Kind = const Undecided('inv.Q43'),
    const [],
  ),
  CompletionRow(
    'CP.56',
    'FIELD-31',
    field31,
    'R7 (mandatory) not answered; C1 and C3 not stored',
    'refused at R7 only: the columns of R7 and of its sub-step R8 are not '
        'listed beside the step',
    (inv, run) {
      run.unanswer('R7');
      run.remove('R7', 'C1');
      run.remove('R8', 'C3');
    },
    const ['mandatoryStepUnanswered @R7'],
  ),
  CompletionRow(
    'CP.57',
    'none',
    field31,
    'R3 with its kind undecided (`inv.Q44`) and no tick, not answered',
    'refused, with the question of its kind: a row that may be a step is '
        'never passed in silence (decision D63 (b))',
    (inv, run) {
      inv.r3Kind = const Undecided('inv.Q44');
      inv.r3Tick = null;
      run.unanswer('R3');
    },
    const ['notDecided @R3 ?Q44'],
  ),
  CompletionRow(
    'CP.58',
    'none',
    field31,
    'R3 with its kind undecided (`inv.Q45`) and the tick `none`, not '
        'answered',
    'refused, with the question of its kind, as CP.57',
    (inv, run) {
      inv.r3Kind = const Undecided('inv.Q45');
      inv.r3Tick = const Known(Tick.none);
      run.unanswer('R3');
    },
    const ['notDecided @R3 ?Q45'],
  ),
];

/// The title of the test of [row]: its number, its requirement (with the
/// part it proves) when it names one, and the sentence it quotes.
String rowTitle(CompletionRow row) {
  final named = switch (row.requirement) {
    'none' => '',
    final id => ' $id${row.part == null ? '' : ' (part: ${row.part})'}',
  };
  return '${row.id}$named ${row.sentence} ${row.words}';
}

final _rowLine = RegExp(r'^\| (CP\.\d+) \|');

// ------------------------------------------------ the real Sidewinder

const _folder = 'assets/checklists';
final List<String> _sheet = File('docs/content/sidewinder.md')
    .readAsLinesSync();
final List<String> _typesSheet = File('docs/content/cell-types.md')
    .readAsLinesSync();

/// The one line of the block [heading] of [sheet] that starts with
/// [start].
String _blockLine(List<String> sheet, String heading, String start) {
  final at = sheet.indexOf(heading);
  expect(at, isNonNegative, reason: 'no block "$heading"');
  final found = sheet
      .skip(at + 1)
      .takeWhile((l) => !l.startsWith('#'))
      .where((l) => l.startsWith(start))
      .toList();
  expect(found, hasLength(1), reason: '"$heading": "$start"');
  return found.single;
}

String sheetLine(String code, String start) =>
    _blockLine(_sheet, '#### $code', start);

/// The code of [id] on its sheet: `sidewinder.R17` is `R17`.
String codeOf(String id) => id.split('.').last;

void main() {
  group('the table of rules.md, section 10', () {
    for (final row in rows) {
      test(rowTitle(row), () {
        expectQuoted(row.sentence);
        final inv = Inv();
        final run = Done();
        row.setup(inv, run);
        final check = checkCompletion(run.input(inv));
        expect(summarise(check), row.expected);
        expect(check.canComplete, check.blockers.isEmpty);
        expect(run.input(inv), run.input(inv), reason: 'one input');
        expect(
          checkCompletion(run.input(inv)),
          check,
          reason: 'the same twice',
        );
      });
    }

    test('the rows that ran are the rows of section 10 of rules.md, each '
        'with its line, its requirement and its expected result', () {
      final lines = File('docs/step-7/rules.md').readAsLinesSync();
      final document = <String, String>{};
      for (final line in lines) {
        final m = _rowLine.firstMatch(line);
        if (m == null) continue;
        expect(document.containsKey(m.group(1)), isFalse, reason: line);
        document[m.group(1)!] = line;
      }
      expect(document.keys.toList(), [for (final r in rows) r.id]);
      for (final row in rows) {
        expect(document[row.id], row.line, reason: row.id);
      }
    });
  });

  group('the functions the screens share', () {
    test('rowApplies: a row follows its hardware, or its parent\'s; null '
        'when the hardware is not decided', () {
      expectQuoted(hardwareItems);
      final inv = Inv()..r9Hardware = const Undecided('inv.Q9');
      final list = inv.list();
      final byId = rowsByIdOf(list);
      expect(rowApplies(byId['inv.R8']!, byId, {}), isTrue);
      expect(rowApplies(byId['inv.R9']!, byId, {}), isNull);
      final withOption = Inv();
      final byId2 = rowsByIdOf(withOption.list());
      expect(rowApplies(byId2['inv.R9']!, byId2, {'inv.O1'}), isTrue);
      expect(rowApplies(byId2['inv.R9']!, byId2, {}), isFalse);
      // A sub-step without hardware follows its parent.
      final child = Inv.step('R13', parent: 'R9', hardware: null);
      expect(rowApplies(child, {...byId2, child.id: child}, {}), isFalse);
      expect(
        rowApplies(child, {...byId2, child.id: child}, {'inv.O1'}),
        isTrue,
      );
      // A loop of parents is for every unit, and ends.
      final a = Inv.step('R14', parent: 'R15', hardware: null);
      final b = Inv.step('R15', parent: 'R14', hardware: null);
      expect(rowApplies(a, {a.id: a, b.id: b}, {}), isTrue);
    });

    test('valuesAskedIn: a passed step asks its values; a failed step asks '
        'them when its tick is mandatory or not decided (decision D63 (a)); '
        'a step left unanswered or skipped asks none', () {
      expectQuoted(field30);
      expectQuoted(field59);
      const ticks = <Decided<Tick>?>[
        Known(Tick.mandatory),
        Known(Tick.optional),
        Undecided('inv.Q3'),
        Known(Tick.none),
        null,
      ];
      expect(
        {
          for (final tick in ticks)
            '$tick': [
              for (final s in AnswerState.values)
                if (valuesAskedIn(tick, s)) s,
            ],
        },
        {
          '${ticks[0]}': [AnswerState.passed, AnswerState.failed],
          '${ticks[1]}': [AnswerState.passed],
          '${ticks[2]}': [AnswerState.passed, AnswerState.failed],
          '${ticks[3]}': [AnswerState.passed],
          '${ticks[4]}': [AnswerState.passed],
        },
      );
    });

    test('valuePresent and partValuePresent, by type: a number half typed '
        'is missing (decision D61 (b))', () {
      expectQuoted(field30);
      RowValue of(Decided<ValueType> type, {List<ChoiceOption>? options}) =>
          RowValue(
            id: 'inv.V1',
            type: type,
            unit: const Known(null),
            required: const Known(true),
            label: const Known(null),
            options: options ?? const [],
          );
      final number = n('1.5');
      for (final t in [
        ValueType.number,
        ValueType.cellMillivoltsInAir,
        ValueType.cellMillivoltsInOxygen,
        ValueType.battery,
        ValueType.hoursAndMinutes,
      ]) {
        expect(
          valuePresent(of(Known(t)), number: number),
          isTrue,
          reason: '$t',
        );
        expect(valuePresent(of(Known(t)), text: '1,'), isFalse, reason: '$t');
        expect(valuePresent(of(Known(t))), isFalse, reason: '$t');
      }
      for (final t in [ValueType.text, ValueType.date]) {
        expect(valuePresent(of(Known(t)), text: 'x'), isTrue, reason: '$t');
        expect(valuePresent(of(Known(t)), text: ' '), isFalse, reason: '$t');
        expect(valuePresent(of(Known(t)), number: number), isFalse);
      }
      final choice = of(
        const Known(ValueType.choice),
        options: [ChoiceOption(id: 'inv.V1.a', text: txt('Invented'))],
      );
      expect(valuePresent(choice, text: 'inv.V1.a'), isTrue);
      expect(valuePresent(choice, text: 'inv.V1.b'), isFalse);
      expect(
        valuePresent(of(const Known(ValueType.cellAgeFromInstallation))),
        isTrue,
      );
      final open = of(const Undecided('inv.Q1'));
      expect(valuePresent(open, number: number), isTrue);
      expect(valuePresent(open, text: 'x'), isTrue);
      expect(valuePresent(open, text: ' '), isFalse);
      for (final t in PartType.values) {
        final isText = t == PartType.text || t == PartType.date;
        expect(
          partValuePresent(Known(t), number: number),
          !isText,
          reason: '$t',
        );
        expect(partValuePresent(Known(t), text: 'x'), isText, reason: '$t');
      }
      expect(partValuePresent(null, number: number), isTrue);
      expect(partValuePresent(const Undecided('inv.Q1'), text: 'x'), isTrue);
      expect(partValuePresent(null), isFalse);
    });
  });

  group('on the real Sidewinder file (draft sheet, not validated)', () {
    final cellTypes = decodeCellTypesFileText(
      File('$_folder/cell-types.json').readAsStringSync(),
    ).file!;
    final appTexts = decodeAppTextsFileText(
      File('$_folder/app-texts.json').readAsStringSync(),
    ).file!;
    final sidewinder = decodeModelFileText(
      File('$_folder/sidewinder.json').readAsStringSync(),
      origin: ChecklistOrigin.shipped,
      cellTypes: cellTypes,
      appTexts: appTexts,
    ).file!.file;
    final list = sidewinder.lists.single;
    final rows = rowsOfList(list);

    // The number of cells of the run: the sheet line "- Cells by default:".
    final cellsLine = _sheet.singleWhere(
      (l) => l.startsWith('- Cells by default: '),
    );
    final cellCount = int.parse(cellsLine.split(': ').last);

    /// The tick of each row with a tick, as its sheet line "- Step:" says.
    Map<String, Tick> ticksOfSheet() => {
      for (final row in rows)
        if (row.tick != null)
          row.id: Tick.values.singleWhere(
            (t) => '- Step: ${t.wire}' == sheetLine(codeOf(row.id), '- Step: '),
          ),
    };

    /// Whether the value [value] of [row] is required, as its sheet line
    /// "- Value Vn: <type>, <unit>, <required or optional>[, per cell]"
    /// says (FORMAT.md, "Values").
    bool requiredOnSheet(ChecklistRow row, RowValue value) {
      final line = sheetLine(codeOf(row.id), '- Value ${codeOf(value.id)}: ');
      final m = RegExp(
        r', (required|optional|filled by the application)(, per cell)?$',
      ).firstMatch(line);
      expect(m, isNotNull, reason: line);
      return m![1] == 'required';
    }

    /// Whether the column [columnKey] is required, as the sheet lines of
    /// its part in docs/content/cell-types.md say: "- Filled: by the
    /// diver" and "- Holds: ..., required".
    bool columnRequiredOnSheet(String columnKey) {
      final column = sidewinder.worksheets
          .expand((w) => w.columns)
          .singleWhere((c) => c.id == columnKey);
      final part = codeOf(column.part!.valueOrNull!);
      final filled = _blockLine(_typesSheet, '### Part $part', '- Filled: ');
      final holds = _blockLine(_typesSheet, '### Part $part', '- Holds: ');
      return filled == '- Filled: by the diver' && holds.endsWith(', required');
    }

    late final ticks = ticksOfSheet();
    late final mandatory = [
      for (final r in rows)
        if (ticks[r.id] == Tick.mandatory) r.id,
    ];
    late final optional = [
      for (final r in rows)
        if (ticks[r.id] == Tick.optional) r.id,
    ];

    /// The required values of each row, from the sheet: (row, value key,
    /// per cell, type).
    late final requiredValues = [
      for (final r in rows)
        for (final v in r.values?.valueOrNull ?? const <RowValue>[])
          if (requiredOnSheet(r, v)) (row: r.id, value: v),
    ];
    late final requiredColumns = [
      for (final r in rows)
        for (final f in r.fills)
          for (final c in f.columns)
            if (columnRequiredOnSheet(c)) (row: r.id, column: c),
    ];

    /// The invented cells of the run: identifiers 31, 32, ... at the
    /// positions 1 to [cellCount].
    final cells = {
      for (var p = 1; p <= cellCount; p++)
        30 + p: RunCell(cellId: 30 + p, position: p),
    };

    /// A run of the real list: [states] by row; the values of [typed] and
    /// the columns of [typedColumns] stored for every cell, but those of
    /// [leaveOut] (row, key, position or null for all).
    CompletionInput runOf({
      required Map<String, AnswerState> states,
      List<({String row, RowValue value})>? typed,
      List<({String row, String column})>? typedColumns,
      Set<(String, String, int?)> leaveOut = const {},
      Map<(String, String), String> halfTyped = const {},
    }) {
      final values = <RunValue>[];
      final texts = <int, String>{};
      var id = 0;
      int answerOf(String row) => rows.indexWhere((r) => r.id == row) + 1;
      void store(String row, String key, ValueType? type, int? cell) {
        final position = cell == null ? null : cells[cell]!.position;
        if (leaveOut.contains((row, key, position)) ||
            leaveOut.contains((row, key, null))) {
          return;
        }
        id++;
        final half = halfTyped[(row, key)];
        final isText = type == ValueType.text;
        values.add(
          RunValue(
            valueId: id,
            answerId: answerOf(row),
            stepKey: row,
            valueKey: key,
            subject: cell == null ? const AboutNothing() : AboutCell(cell),
            // INVENTED number: only its presence counts here.
            number: half != null || isText ? null : n('2.75'),
          ),
        );
        if (half != null) {
          texts[id] = half;
        } else if (isText) {
          texts[id] = 'Invented text';
        }
      }

      for (final t in typed ?? requiredValues) {
        final type = t.value.type.valueOrNull;
        if (t.value.perCell) {
          for (final c in cells.keys) {
            store(t.row, t.value.id, type, c);
          }
        } else {
          store(t.row, t.value.id, type, null);
        }
      }
      for (final t in typedColumns ?? requiredColumns) {
        for (final c in cells.keys) {
          store(t.row, t.column, null, c);
        }
      }
      return CompletionInput(
        run: RunJudgementInput(
          list: list,
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [
            for (final MapEntry(:key, :value) in states.entries)
              RunAnswer(answerId: answerOf(key), stepKey: key, state: value),
          ],
          values: values,
          cells: cells,
        ),
        cellCount: cellCount,
        texts: texts,
      );
    }

    Map<String, AnswerState> mandatoryPassed() => {
      for (final s in mandatory) s: AnswerState.passed,
    };

    test('the file gives every tick and every required value as the lines '
        'of the sheet say, and the run of these tests is the shape of its '
        'list', () {
      for (final row in rows) {
        if (row.tick != null) {
          expect(row.tick, Known(ticks[row.id]!), reason: row.id);
        }
        for (final v in row.values?.valueOrNull ?? const <RowValue>[]) {
          expect(v.required, Known(requiredOnSheet(row, v)), reason: v.id);
        }
      }
      for (final c in requiredColumns) {
        final column = sidewinder.worksheets
            .expand((w) => w.columns)
            .singleWhere((x) => x.id == c.column);
        final part = cellTypes.definitions
            .expand((d) => d.parts)
            .singleWhere((p) => p.id == column.part!.valueOrNull);
        expect(part.body.filled, const Known(FilledBy.diver));
        expect(part.body.holds!.valueOrNull!.required, const Known(true));
      }
      expect(sidewinder.model.cellsByDefault, Known(cellCount));
      // The sheet has mandatory steps, optional steps, required values and
      // required columns: each test below has something to hold.
      expect(mandatory, isNotEmpty);
      expect(optional, isNotEmpty);
      expect(requiredValues, isNotEmpty);
      expect(requiredColumns, isNotEmpty);
    });

    test('FIELD-31 $field31 FIELD-36 (part: which steps the completion lists '
        'to be recorded as skipped; the recording is the closing\'s) '
        '$field36 FIELD-12 $field12 FIELD-46 (part: the pre-breathe is listed '
        'to be recorded as skipped; the recording is the closing\'s) '
        '$field46 A run with every mandatory step of the sheet passed, every '
        'required value and column typed, and every optional step left '
        'unanswered, the pre-breathe R46 among them, completes, and lists '
        'exactly the optional steps, in the order of the list', () {
      for (final s in [field31, field36, field12, field46]) {
        expectQuoted(s);
      }
      // R46 is the pre-breathe, and optional, as its sheet lines say.
      final preBreathe = rows.singleWhere(
        (r) => r.roles.contains(const Known(StepRole.preBreathe)),
      );
      expect(
        sheetLine(codeOf(preBreathe.id), '- Role: '),
        '- Role: pre-breathe',
      );
      expect(optional, contains(preBreathe.id));
      final check = checkCompletion(runOf(states: mandatoryPassed()));
      expect(check.blockers, isEmpty);
      expect(check.canComplete, isTrue);
      expect(check.skippedAtCompletion, optional);
    });

    test('FIELD-31 $field31 Each mandatory step of the sheet left '
        'unanswered in turn refuses the completion with that step, and only '
        'it (its values are not asked); skipped, it refuses it too '
        '($notSkippable)', () {
      expectQuoted(field31);
      expectQuoted(notSkippable);
      for (final step in mandatory) {
        final unanswered = checkCompletion(
          runOf(states: mandatoryPassed()..remove(step)),
        );
        expect(unanswered.blockers, [
          CompletionBlocker(
            kind: CompletionBlockerKind.mandatoryStepUnanswered,
            stepKey: step,
          ),
        ], reason: step);
        expect(unanswered.skippedAtCompletion, optional, reason: step);
        final skipped = checkCompletion(
          runOf(states: mandatoryPassed()..[step] = AnswerState.skipped),
        );
        expect(skipped.blockers, [
          CompletionBlocker(
            kind: CompletionBlockerKind.mandatoryStepSkipped,
            stepKey: step,
          ),
        ], reason: step);
        expect(skipped.skippedAtCompletion, isNot(contains(step)));
      }
    });

    test('FIELD-30 $field30 Each required value of a mandatory step of the '
        'sheet left empty in turn, or stored half typed when it is a number, '
        'refuses the completion with that value; its '
        'step marked failed, it refuses it the same, and with the value typed '
        'it completes (decision D63 (a))', () {
      expectQuoted(field30);
      final ofMandatory = [
        for (final t in requiredValues)
          if (mandatory.contains(t.row)) t,
      ];
      expect(ofMandatory, isNotEmpty);
      for (final t in ofMandatory) {
        expect(t.value.perCell, isFalse, reason: t.value.id);
        final empty = checkCompletion(
          runOf(
            states: mandatoryPassed(),
            leaveOut: {(t.row, t.value.id, null)},
          ),
        );
        expect(empty.blockers, [
          CompletionBlocker(
            kind: CompletionBlockerKind.requiredValueMissing,
            stepKey: t.row,
            valueKey: t.value.id,
          ),
        ], reason: t.value.id);
        final failed = checkCompletion(
          runOf(
            states: mandatoryPassed()..[t.row] = AnswerState.failed,
            leaveOut: {(t.row, t.value.id, null)},
          ),
        );
        expect(failed.blockers, empty.blockers, reason: t.value.id);
        // With its value typed, the failed step completes: its warning is
        // the rules' (rules.md, R10), not the completion's.
        final failedTyped = checkCompletion(
          runOf(states: mandatoryPassed()..[t.row] = AnswerState.failed),
        );
        expect(failedTyped.blockers, isEmpty, reason: t.value.id);
        if (t.value.type.valueOrNull?.isNumeric ?? false) {
          final half = checkCompletion(
            runOf(
              states: mandatoryPassed(),
              halfTyped: {(t.row, t.value.id): '2,'},
            ),
          );
          expect(half.blockers, empty.blockers, reason: t.value.id);
        }
      }
    });

    test('FIELD-59 $field59 FIELD-30 $field30 Each optional step of the sheet '
        'whose value is required (R15 and R17 today): passed with its value '
        'empty, refused with that value; left unanswered without its value, '
        'it completes and is listed to be recorded as skipped; skipped or '
        'failed without its value, it completes (decisions D46 (a), D60 (e), '
        'D63 (a))', () {
      expectQuoted(field59);
      expectQuoted(field30);
      final ofOptional = [
        for (final t in requiredValues)
          if (optional.contains(t.row)) t,
      ];
      expect([
        for (final t in ofOptional) codeOf(t.row),
      ], containsAll(['R15', 'R17']));
      for (final t in ofOptional) {
        final without = {(t.row, t.value.id, null)};
        final passed = checkCompletion(
          runOf(
            states: mandatoryPassed()..[t.row] = AnswerState.passed,
            leaveOut: without,
          ),
        );
        expect(passed.blockers, [
          CompletionBlocker(
            kind: CompletionBlockerKind.requiredValueMissing,
            stepKey: t.row,
            valueKey: t.value.id,
          ),
        ], reason: t.value.id);
        final spaces = checkCompletion(
          runOf(
            states: mandatoryPassed()..[t.row] = AnswerState.passed,
            halfTyped: {(t.row, t.value.id): '  '},
          ),
        );
        expect(spaces.blockers, passed.blockers, reason: t.value.id);
        final typed = checkCompletion(
          runOf(states: mandatoryPassed()..[t.row] = AnswerState.passed),
        );
        expect(typed.blockers, isEmpty, reason: t.value.id);
        expect(typed.skippedAtCompletion, isNot(contains(t.row)));
        final unanswered = checkCompletion(
          runOf(states: mandatoryPassed(), leaveOut: without),
        );
        expect(unanswered.blockers, isEmpty, reason: t.value.id);
        expect(unanswered.skippedAtCompletion, contains(t.row));
        for (final state in [AnswerState.skipped, AnswerState.failed]) {
          final closed = checkCompletion(
            runOf(
              states: mandatoryPassed()..[t.row] = state,
              leaveOut: without,
            ),
          );
          expect(closed.blockers, isEmpty, reason: '${t.value.id} $state');
          expect(closed.skippedAtCompletion, isNot(contains(t.row)));
        }
      }
    });

    test('FIELD-30 $field30 $millivoltsWritten The millivolts of one cell '
        'missing in a required column of the worksheet, at each position in '
        'turn, refuse the completion with that column and that position, '
        'its step passed or failed; failed with every cell typed, it '
        'completes (decision D63 (a))', () {
      expectQuoted(field30);
      expectQuoted(millivoltsWritten);
      for (final c in requiredColumns) {
        // The columns are filled at a mandatory step, which holds their
        // tick, as the sheet line "- Step:" of the row says.
        expect(ticks[c.row], Tick.mandatory, reason: c.row);
        for (final state in [AnswerState.passed, AnswerState.failed]) {
          for (final cell in cells.values) {
            final check = checkCompletion(
              runOf(
                states: mandatoryPassed()..[c.row] = state,
                leaveOut: {(c.row, c.column, cell.position)},
              ),
            );
            expect(check.blockers, [
              CompletionBlocker(
                kind: CompletionBlockerKind.requiredValueMissing,
                stepKey: c.row,
                valueKey: c.column,
                position: cell.position,
              ),
            ], reason: '${c.column} ${cell.position} $state');
          }
        }
        final failedTyped = checkCompletion(
          runOf(states: mandatoryPassed()..[c.row] = AnswerState.failed),
        );
        expect(failedTyped.blockers, isEmpty, reason: c.column);
      }
    });

    test('$reminderRows The reminders and the notes of the list ask nothing: '
        'an answer left on them changes nothing', () {
      expectQuoted(reminderRows);
      final noTick = [
        for (final r in rows)
          if (r.tick == null && r.kind.valueOrNull != RowKind.header) r.id,
      ];
      expect(noTick, isNotEmpty);
      final check = checkCompletion(
        runOf(
          states: {
            ...mandatoryPassed(),
            for (final r in noTick) r: AnswerState.notAnswered,
          },
        ),
      );
      expect(check.blockers, isEmpty);
      expect(check.skippedAtCompletion, optional);
    });
  });

  test('FIELD-30 $field30 Decision D91 on the invented model "inv", whose '
      'R4 is given a REQUIRED value in hours and minutes (INVENTED: no '
      'shipped list has one; the Sidewinder V15 is optional): a duration '
      'not complete yet, stored as its text "1:75" with no number, stops the '
      'completion; once it is a duration, its whole number of minutes at '
      'scale 0 (90), it does not; emptied, it stops it again', () {
    expectQuoted(field30);
    final inv = Inv()
      ..r4Values = Known([Inv.value('V4', ValueType.hoursAndMinutes)]);
    final run = Done()..halfType('R4', 'V4', '1:75');
    const missing = ['requiredValueMissing @R4.V4'];
    expect(summarise(checkCompletion(run.input(inv))), missing);
    run
      ..remove('R4', 'V4')
      ..type('R4', 'V4', '90');
    expect(checkCompletion(run.input(inv)).blockers, isEmpty);
    run.remove('R4', 'V4');
    expect(summarise(checkCompletion(run.input(inv))), missing);
  });
}
