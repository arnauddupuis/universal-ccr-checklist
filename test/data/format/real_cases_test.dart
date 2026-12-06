// The hardest blocks of the content sheets, written in the format.
//
// KEPT from docs/content/sidewinder.md (rows R4, R11, R20, R22, R35, R37,
// R40, R42, R46, R47): the kind of each row, its keys, which parts are
// undecided and the number of the question that each waits for, the
// identifiers of the values (V1, V14, V15, V18), the roles, the ticks, the
// printed limits and durations as decisions, and the questions that are not
// in a value (the `Questions` line and the `? (Qn)` of `Source` and `Place`)
// in `questions`, also on the list L1 (Q30, Q40); the kinds of the sources.
// CHANGED: the model identifier ("cases"), every text and printed word
// (invented), every number (invented), most references of the sources
// (invented); the rows that are not tested here are left out. Nothing is
// added: no rule, limit or duration that the sheet does not write.
//
// KEPT from tools/content/tests/fixtures/cell-types.md (parts WP1 to WP5,
// levels LV3 to LV5, general rules GR1 and GR2), itself a sample invented
// for the tests of the sheet script: who fills each part, what it holds,
// what is undecided, the formulas, the levels and the kinds of the default
// durations. CHANGED: every number and text. The `Questions` line of LV5 is
// not carried: questions are carried on a model, a list, a section and a
// row only.
//
// Also a model built in Dart, which never went through the decoder.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

Map<String, Object?> step(String id, String text, Map<String, Object?> rest) =>
    {'id': id, 'kind': 'step', 'text': txt(text), ...rest};

/// The rows of the Sidewinder draft that a format must be able to say,
/// with invented values.
Map<String, Object?> sheetCasesJson() => {
  ...head('model', sheet: draftSheet('cases.md')),
  'model': {
    'id': 'cases',
    'name': txt('Invented unit of the hard cases'),
    'cellsAllowed': [2],
    'cellsByDefault': 2,
    'batteries': [
      {'id': 'cases.B1', 'name': txt('Invented computer battery')},
    ],
  },
  'sources': [
    {
      'key': 'KEYA',
      'document': txt('Invented form'),
      'revision': 'nonePrinted',
    },
    {
      'key': 'KEYB',
      'document': und('cases.Q1'),
      'revision': txt('Invented manual R.0'),
    },
  ],
  'worksheets': [
    {
      'id': 'cases.W1',
      'title': txt('Invented Worksheet'),
      'definition': 'cell-types.WD1',
      'shows': ['app-texts.TX1', 'app-texts.TX2'],
      'columns': [
        for (var i = 1; i <= 4; i++)
          {
            'id': 'cases.C$i',
            'label': txt('Invented $i'),
            'part': 'cell-types.WP$i',
          },
      ],
    },
  ],
  'lists': [
    {
      'id': 'cases.L1',
      'title': und('cases.Q2'),
      'kind': 'checklist',
      'version': 1,
      'madeFrom': ['KEYA', 'KEYB'],
      'questions': ['cases.Q30', 'cases.Q40'],
      'headers': [
        // R4: a header of field "other" whose unit and requirement wait;
        // its `Questions` line names Q6.
        {
          'id': 'cases.R4',
          'kind': 'header',
          'text': txt('Invented Depth:'),
          'field': 'other',
          'values': [
            {
              'id': 'cases.V1',
              'type': 'number',
              'unit': und('cases.Q9'),
              'required': und('cases.Q10'),
            },
          ],
          'questions': ['cases.Q6'],
        },
      ],
      'sections': [
        {
          'id': 'cases.S1',
          'title': null,
          'rows': [
            // R11: a step that only fills worksheet columns; `Source: ?
            // (Q12)`, `Place: ? (Q12)` and `Questions: Q31`.
            step('cases.R11', 'Invented: fill in column 1 and 2', {
              'tick': 'mandatory',
              'values': <Object?>[],
              'hardware': 'always',
              'fills': [
                {
                  'worksheet': 'cases.W1',
                  'columns': ['cases.C1', 'cases.C2'],
                },
              ],
              'questions': ['cases.Q12', 'cases.Q31'],
            }),
            // R20: a battery value, its label waiting, and a printed limit
            // whose word waits: "warning when ? (Q17) <n> V"; `Source: ?
            // (Q16)` and `Place: ? (Q16)`.
            step('cases.R20', 'Check invented battery (>1.35V)', {
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'cases.V14',
                  'type': 'battery',
                  'battery': 'cases.B1',
                  'unit': 'V',
                  'required': false,
                  'label': und('cases.Q18'),
                  'limits': [
                    {
                      'level': 'warning',
                      'side': und('cases.Q17'),
                      'numberRaises': und('cases.Q17'),
                      'number': '1.35',
                      'unit': 'V',
                      'printed': '(>1.35V)',
                      'sources': [
                        {
                          'kind': 'printed',
                          'reference': 'KEYA S1.2 "(>1.35V)"',
                        },
                        {'kind': 'requirements', 'reference': 'invented'},
                      ],
                    },
                  ],
                },
              ],
              'hardware': 'always',
              'questions': ['cases.Q16'],
            }),
            // R22: "Value V15: ? (Q19)", a value whose parts all wait;
            // `Questions: Q10`.
            step('cases.R22', 'Note invented interval: {cases.V15}', {
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'cases.V15',
                  'type': und('cases.Q19'),
                  'unit': und('cases.Q19'),
                  'required': und('cases.Q19'),
                  'label': null,
                },
              ],
              'hardware': 'always',
              'questions': ['cases.Q10'],
            }),
            // R35: "Value: ? (Q22)", two printed limits whose decisions
            // wait, a maximum duration from REQUIREMENTS.md and a manual;
            // `Source: ? (Q21)` and `Place: ? (Q21)`.
            step('cases.R35', 'Perform invented negative check', {
              'tick': 'mandatory',
              'roles': ['negativeCheck'],
              'values': und('cases.Q22'),
              'limitsWithoutValue': [
                {'undecided': 'cases.Q22', 'printed': '(should hold invented)'},
                {'undecided': 'cases.Q34', 'printed': 'it holds invented'},
              ],
              'durations': [
                {
                  'number': '47',
                  'unit': 's',
                  'kind': 'maximum',
                  'keepGoing': false,
                  'sources': [
                    {'kind': 'requirements', 'reference': 'invented'},
                    {'kind': 'manual', 'reference': 'M2'},
                  ],
                },
              ],
              'hardware': 'always',
              'questions': ['cases.Q21'],
            }),
            // R37: a positive check whose values wait (Q22), two printed
            // limits whose decisions wait (Q22, Q34), the one `Duration:
            // default` of the sheet, keep going; `Source: ? (Q23)` and
            // `Place: ? (Q24)`.
            step('cases.R37', 'Perform invented positive check', {
              'tick': 'mandatory',
              'roles': ['positiveCheck'],
              'values': und('cases.Q22'),
              'limitsWithoutValue': [
                {'undecided': 'cases.Q22', 'printed': 'invented maintain'},
                {'undecided': 'cases.Q34', 'printed': 'invented pressure'},
              ],
              'durations': [
                {
                  'default': true,
                  'keepGoing': true,
                  'sources': [
                    {'kind': 'requirements', 'reference': 'invented'},
                    {'kind': 'arnaud', 'reference': 'P30'},
                  ],
                },
              ],
              'hardware': 'always',
              'questions': ['cases.Q23', 'cases.Q24'],
            }),
            // R40: a value with no limit, then a printed limit that judges
            // no typed number, whose decision waits; `Questions: Q9, Q38`.
            step('cases.R40', 'Invented cylinder is full: {cases.V18} BAR', {
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'cases.V18',
                  'type': 'number',
                  'unit': 'bar',
                  'required': und('cases.Q10'),
                  'label': null,
                },
              ],
              'limitsWithoutValue': [
                {
                  'undecided': 'cases.Q34',
                  'printed': 'invented cylinder is full.',
                },
              ],
              'hardware': 'always',
              'questions': ['cases.Q9', 'cases.Q38'],
            }),
            // R42: the oxygen flush fills the two other columns; `Source: ?
            // (Q26)`, `Place: ? (Q26)` and `Questions: Q31, Q24`.
            step('cases.R42', 'Invented: fill column 3 and 4', {
              'tick': 'mandatory',
              'values': <Object?>[],
              'hardware': 'always',
              'fills': [
                {
                  'worksheet': 'cases.W1',
                  'columns': ['cases.C3', 'cases.C4'],
                },
              ],
              'questions': ['cases.Q24', 'cases.Q26', 'cases.Q31'],
            }),
            // R46: the tick and the role wait; a printed minimum whose
            // "keep going" waits; `Questions: Q38`.
            step('cases.R46', 'Pre-breathe for at least 7 invented minutes', {
              'tick': und('cases.Q27'),
              'roles': [und('cases.Q27')],
              'values': <Object?>[],
              'printedDurations': ['for at least 7 invented minutes'],
              'durations': [
                {
                  'number': '7',
                  'unit': 'min',
                  'kind': 'minimum',
                  'keepGoing': und('cases.Q28'),
                  'sources': [
                    {'kind': 'printed', 'reference': 'KEYB S2.10'},
                  ],
                },
              ],
              'hardware': 'always',
              'questions': ['cases.Q38'],
            }),
            // R47: the kind waits; `Questions: Q38`.
            {
              'id': 'cases.R47',
              'kind': und('cases.Q29'),
              'text': txt('Invented double check before the water'),
              'questions': ['cases.Q38'],
            },
          ],
        },
      ],
    },
  ],
};

/// The structure of the parts WP3 to WP5 and the levels LV3 to LV5 of
/// tools/content/tests/fixtures/cell-types.md, with invented values.
Map<String, Object?> cellCasesJson() => {
  ...head('cellTypes', sheet: draftSheet('cell-types.md')),
  'version': 1,
  'cellTypes': [
    {'id': 'cell-types.CT1', 'name': txt('Invented one'), 'kind': 'galvanic'},
    {
      'id': 'cell-types.CT2',
      'name': und('cell-types.Q1'),
      'kind': 'solidState',
    },
  ],
  'levels': [
    {
      'id': 'cell-types.LV3',
      'cellType': und('cell-types.Q1'),
      'quantity': 'ageFromManufacture',
      'limit': {
        'level': und('cell-types.Q1'),
        'side': 'high',
        'numberRaises': false,
        'number': '19',
        'unit': 'years',
        'sources': [
          {'kind': 'proposed'},
        ],
      },
    },
    {
      'id': 'cell-types.LV4',
      'cellType': 'cell-types.CT2',
      'quantity': 'millivoltsInOxygen',
      'limit': und('cell-types.Q1'),
    },
    {
      'id': 'cell-types.LV5',
      'cellType': 'all',
      'quantity': 'linearity',
      'limit': {'part': 'cell-types.WP4'},
    },
  ],
  'worksheetDefinitions': [
    {
      'id': 'cell-types.WD1',
      'what': 'an invented definition',
      'shows': ['app-texts.TX1'],
      'parts': [
        {
          'id': 'cell-types.WP1',
          'filled': 'diver',
          'holds': {'type': 'number', 'unit': 'mV', 'required': true},
        },
        {
          'id': 'cell-types.WP2',
          'filled': 'application',
          'holds': {'type': 'number', 'unit': 'mV'},
          'formula': {
            'dividend': 'cell-types.WP1',
            'divisor': {'number': '6.5'},
            'sources': [
              {'kind': 'proposed'},
            ],
          },
          'shown': {'decimals': 1, 'rounding': 'rounded'},
        },
        // WP3: "Filled: ? (Q2)" with "Holds: number, ? (Q2), ? (Q2)".
        {
          'id': 'cell-types.WP3',
          'filled': und('cell-types.Q2'),
          'holds': {
            'type': 'number',
            'unit': und('cell-types.Q2'),
            'required': und('cell-types.Q2'),
          },
        },
        // WP4: "Shown: ? (Q2) decimals, cut", a limit and an undecided one.
        {
          'id': 'cell-types.WP4',
          'filled': 'application',
          'holds': {'type': 'linearity', 'unit': '%'},
          'formula': {
            'dividend': 'cell-types.WP2',
            'divisor': 'cell-types.WP1',
            'sources': [
              {'kind': 'proposed'},
            ],
          },
          'shown': {'decimals': und('cell-types.Q2'), 'rounding': 'cut'},
          'limits': [
            {
              'level': 'critical',
              'side': 'low',
              'numberRaises': false,
              'number': '43',
              'unit': '%',
              'sources': [
                {'kind': 'proposed'},
              ],
            },
            und('cell-types.Q2'),
          ],
        },
        // WP5: filled by the application; what it holds, its formula and
        // how it is shown wait.
        {
          'id': 'cell-types.WP5',
          'filled': 'application',
          'holds': und('cell-types.Q2'),
          'formula': und('cell-types.Q2'),
          'shown': und('cell-types.Q2'),
        },
      ],
    },
  ],
  'generalRules': [
    {
      'id': 'cell-types.GR1',
      'what': 'an invented default',
      'value': {'number': '19', 'unit': 's'},
      'kind': 'maximum',
      'defaultFor': 'negativeCheck',
      'sources': [
        {'kind': 'proposed'},
      ],
    },
    {
      'id': 'cell-types.GR2',
      'what': 'an invented second default',
      'value': {'number': '29', 'unit': 's'},
      'kind': 'minimum',
      'defaultFor': 'positiveCheck',
      'sources': [
        {'kind': 'proposed'},
      ],
    },
  ],
};

void main() {
  test('the hard rows of the Sidewinder draft can be written', () {
    final cells = decodeCellTypesFile(cellCasesJson());
    expect(cells.errors, isEmpty);
    final result = decodeModelFile(
      sheetCasesJson(),
      origin: ChecklistOrigin.shipped,
      cellTypes: cells.file!,
      appTexts: appTextsFile(),
    );
    expect(result.errors, isEmpty);
    final file = result.file!.file;
    expect(deepEquals(copy(encodeModelFile(file)), sheetCasesJson()), isTrue);
    final rows = {
      for (final r in file.lists.single.sections.single.rows) r.id: r,
    };
    // R37: the default duration of the role, kept going, and its open
    // questions of source and place.
    final r37 = rows['cases.R37']!;
    expect(r37.durations.single, isA<DefaultDuration>());
    expect(r37.questions, ['cases.Q23', 'cases.Q24']);
    expect(r37.values, const Undecided<List<RowValue>>('cases.Q22'));
    // R40 writes no rule, as the sheet.
    expect(rows['cases.R40']!.rules, isEmpty);
    expect(rows['cases.R40']!.questions, ['cases.Q9', 'cases.Q38']);
  });

  test('the hard blocks of the cell types sheet can be written', () {
    final result = decodeCellTypesFile(cellCasesJson());
    expect(result.errors, isEmpty);
    final parts = result.file!.definitions.single.parts;
    expect(parts[2].body.filled.isKnown, isFalse);
    expect(parts[2].body.holds!.valueOrNull!.required, isA<Undecided<bool>>());
    expect(parts[4].body.filled, const Known(FilledBy.application));
    expect(parts[4].body.holds, const Undecided<Holds>('cell-types.Q2'));
    expect(
      deepEquals(copy(encodeCellTypesFile(result.file!)), cellCasesJson()),
      isTrue,
    );
  });

  test('a model built in Dart, never decoded, survives the round trip', () {
    final built = ModelFile(
      defaultLanguage: 'en',
      model: ModelHead(
        id: 'built',
        name: Known(LocalizedText.english('Invented built unit')),
        cellsAllowed: const Known([2]),
        cellsByDefault: const Known(2),
        options: [
          NamedThing(id: 'built.O1', name: Known(LocalizedText.english('X'))),
        ],
        batteries: const [],
      ),
      sources: const [],
      worksheets: const [],
      lists: [
        ChecklistList(
          id: 'built.L1',
          title: Known(LocalizedText.english('Invented built list')),
          kind: const Known(ListKind.checklist),
          version: 1,
          madeFrom: const [],
          headers: const [],
          sections: [
            Section(
              id: 'built.S1',
              title: const Known(null),
              rows: [
                ChecklistRow(
                  id: 'built.R1',
                  kind: const Known(RowKind.step),
                  text: [Known(LocalizedText.english('Invented {built.V1}'))],
                  tick: const Known(Tick.optional),
                  values: Known([
                    RowValue(
                      id: 'built.V1',
                      type: const Known(ValueType.number),
                      unit: const Known(FormatUnit.bar),
                      required: const Known(true),
                      label: const Known(null),
                      maxDecimals: 1,
                      hardware: const Known(
                        OptionHardware('built.O1', present: true),
                      ),
                      limits: [
                        ToleranceLimit(
                          level: const Known(WarningLevel.warning),
                          centre: Known(ExactDecimal.parse('5.20')),
                          distance: Known(ExactDecimal.parse('0.30')),
                          distanceRaises: const Known(false),
                          unit: const Known(FormatUnit.bar),
                        ),
                      ],
                    ),
                  ]),
                  durations: [
                    TimedDuration(
                      number: Known(ExactDecimal.parse('2.50')),
                      unit: const Known(DurationUnit.minutes),
                      kind: const Known(DurationKind.minimum),
                      keepGoing: const Known(true),
                    ),
                  ],
                  hardware: const Known(AlwaysHardware()),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    final result = decodeModelFileAlone(
      encodeModelFile(built),
      origin: ChecklistOrigin.created,
    );
    expect(result.errors, isEmpty);
    expect(result.file!.file, built);
    expect(result.file!.file.hashCode, built.hashCode);
  });
}
