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

// Test fixtures of the checklist file format. INVENTED: every number, text,
// name and identifier here is made up for the tests. None is the limit,
// duration, procedure or text of any rebreather, cell or checklist, and none
// may be copied into lib/, into a content sheet or into a shipped file. The
// structure follows the content sheets (docs/content/FORMAT.md and the
// Sidewinder draft); the values do not.

import 'dart:convert';

import 'package:universal_ccr_checklist/data/format/format_error.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

/// An invented text in English and French.
Map<String, Object?> txt(String en, [String? fr]) => {'en': en, 'fr': ?fr};

/// An invented undecided marker.
Map<String, Object?> und(String question) => {'undecided': question};

/// An invented source of a limit, a rule or a duration.
List<Object?> src([String kind = 'proposed']) => [
  {'kind': kind, 'reference': 'invented for the tests'},
];

/// The head of an invented file of [kind].
Map<String, Object?> head(String kind, {Map<String, Object?>? sheet}) => {
  'format': 'universal-ccr-checklist',
  'formatVersion': 1,
  'kind': kind,
  'defaultLanguage': 'en',
  'sheet': ?sheet,
};

/// A draft sheet, invented.
Map<String, Object?> draftSheet(String file) => {
  'file': file,
  'state': 'draft',
};

/// A sealed sheet, with an invented fingerprint.
Map<String, Object?> sealedSheet(String file) => {
  'file': file,
  'state': 'sealed',
  'fingerprint': 'sha256:${'0123456789abcdef' * 4}',
  'validatedOn': '2026-12-20',
};

/// A full model file, INVENTED, that uses every feature of the format: a
/// draft, so that it holds undecided values too.
Map<String, Object?> fullModelJson() => {
  ...head('model', sheet: draftSheet('trial.md')),
  'model': {
    'id': 'trial',
    'name': txt('Invented rebreather', 'Recycleur inventé'),
    'cellsAllowed': [2, 4],
    'cellsByDefault': 2,
    'options': [
      {'id': 'trial.O1', 'name': txt('Invented controller')},
      {'id': 'trial.O2', 'name': und('trial.Q14')},
    ],
    'batteries': [
      {'id': 'trial.B1', 'name': txt('Invented battery')},
    ],
    'questions': ['trial.Q23'],
  },
  'sources': [
    {
      'key': 'KEYA',
      'document': txt('Invented form A'),
      'revision': txt('Invented revision 7'),
    },
    {'key': 'KEYB', 'document': und('trial.Q1'), 'revision': 'nonePrinted'},
    {
      'key': 'KEYC',
      'document': txt('Invented manual'),
      'revision': und('trial.Q15'),
    },
  ],
  'worksheets': [
    {
      'id': 'trial.W1',
      'title': txt('Invented worksheet'),
      'definition': 'cell-types.WD1',
      'shows': ['app-texts.TX1'],
      'columns': [
        {
          'id': 'trial.C1',
          'label': txt('A'),
          'part': 'cell-types.WP1',
          'limits': [
            {
              'level': 'warning',
              'side': 'high',
              'numberRaises': und('trial.Q41'),
              'number': '12.5',
              'unit': 'mV',
              'sources': src('manual'),
            },
            {'none': true, 'printed': 'invented range words', 'sources': src()},
          ],
        },
        {'id': 'trial.C2', 'label': null, 'part': 'cell-types.WP2'},
        {'id': 'trial.C3', 'label': und('trial.Q16'), 'part': 'cell-types.WP3'},
        {'id': 'trial.C4', 'label': txt('D'), 'part': und('trial.Q2')},
      ],
    },
    {
      'id': 'trial.W2',
      'title': null,
      'definition': 'printedTable',
      'columns': [
        {
          'id': 'trial.C5',
          'label': txt('Invented printed line'),
          'filled': 'printed',
          'content': txt('Invented printed content'),
        },
        {
          'id': 'trial.C6',
          'label': txt('Invented typed line'),
          'filled': 'diver',
          'holds': {
            'type': 'number',
            'unit': 'mV',
            'required': true,
            'maxDecimals': 1,
          },
          'limits': [
            {
              'level': 'warning',
              'side': 'low',
              'numberRaises': false,
              'number': '4.5',
              'unit': 'mV',
              'printed': '(invented >4.5)',
              'sources': src('printed'),
            },
            {'none': true, 'printed': 'invented words', 'sources': src()},
          ],
        },
        {
          'id': 'trial.C7',
          'label': txt('Invented computed line'),
          'filled': 'application',
          'holds': {'type': 'number', 'unit': 'mV'},
          'formula': {
            'dividend': 'trial.C6',
            'divisor': {'number': '0.3'},
            'sources': src('requirements'),
          },
          'shown': {'decimals': 2, 'rounding': 'rounded'},
          'limits': [
            {
              'level': 'info',
              'centre': '20',
              'distance': '1.5',
              'distanceRaises': false,
              'unit': 'mV',
              'sources': src(),
            },
          ],
        },
        {
          'id': 'trial.C8',
          'label': txt('Invented undecided line'),
          'filled': und('trial.Q17'),
          'holds': und('trial.Q17'),
          'formula': und('trial.Q17'),
          'shown': {'decimals': und('trial.Q17'), 'rounding': 'cut'},
        },
      ],
      'rules': [
        {
          'level': 'warning',
          'first': 'trial.C6',
          'side': 'high',
          'equalRaises': true,
          'second': 'trial.C7',
          'printed': '(invented rule)',
          'sources': src('printed'),
        },
        {
          'level': 'critical',
          'first': 'trial.C6',
          'second': 'trial.C7',
          'distance': '3',
          'distanceRaises': true,
          'unit': 'mV',
          'sources': src('arnaud'),
        },
        {'undecided': 'trial.Q18', 'printed': '(invented undecided rule)'},
      ],
    },
  ],
  'lists': [
    {
      'id': 'trial.L1',
      'title': txt('Invented checklist', 'Liste inventée'),
      'kind': 'checklist',
      'version': 2,
      'madeFrom': ['KEYA', 'KEYB', 'KEYC'],
      'headers': [
        {
          'id': 'trial.R1',
          'kind': 'header',
          'text': txt('Invented diver:'),
          'field': 'diver',
        },
        {
          'id': 'trial.R2',
          'kind': 'header',
          'text': txt('Invented date:'),
          'field': 'date',
        },
        {
          'id': 'trial.R3',
          'kind': 'header',
          'text': txt('Invented place:'),
          'field': 'location',
        },
        {
          'id': 'trial.R4',
          'kind': 'header',
          'text': txt('Invented buddy:'),
          'field': 'buddy',
        },
        {
          'id': 'trial.R5',
          'kind': 'header',
          'text': txt('Invented depth:'),
          'field': 'other',
          'values': [
            {
              'id': 'trial.V1',
              'type': 'number',
              'unit': und('trial.Q3'),
              'required': false,
            },
          ],
        },
        {
          'id': 'trial.R41',
          'kind': 'header',
          'text': txt('Invented planned depth:'),
          'field': 'other',
          'values': [
            {
              'id': 'trial.V41',
              'type': 'number',
              'unit': null,
              'unitBySetting': 'depth',
              'required': true,
            },
          ],
        },
      ],
      'sections': [
        {
          'id': 'trial.S1',
          'title': txt('Invented section'),
          'rows': [
            {
              'id': 'trial.R6',
              'kind': 'step',
              'text': txt(
                'Check invented battery: {trial.V2} (>1.5V)',
                'Vérifier la batterie inventée : {trial.V2} (>1.5V)',
              ),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V2',
                  'type': 'battery',
                  'battery': 'trial.B1',
                  'unit': 'V',
                  'required': false,
                  'label': null,
                  'maxDecimals': 2,
                  'limits': [
                    {
                      'level': 'warning',
                      'side': 'low',
                      'numberRaises': false,
                      'number': '1.5',
                      'unit': 'V',
                      'printed': '(>1.5V)',
                      'sources': src('printed'),
                    },
                    {
                      'level': 'critical',
                      'side': 'low',
                      'numberRaises': true,
                      'number': '1.35',
                      'unit': 'V',
                      'hardware': {'option': 'trial.O1'},
                      'sources': src('manual'),
                    },
                    {
                      'undecided': 'trial.Q4',
                      'printed': '(invented printed limit)',
                      'hardware': 'always',
                    },
                    {
                      'none': true,
                      'printed': '(>1.5V)',
                      'hardware': {'notOption': 'trial.O1'},
                      'sources': src('printed'),
                    },
                  ],
                },
              ],
              'hardware': 'always',
              'shows': ['app-texts.TX2'],
              'questions': ['trial.Q24', 'trial.Q25'],
            },
            {
              'id': 'trial.R7',
              'kind': 'subStep',
              'parent': 'trial.R6',
              'text': txt('Invented line under it: {trial.V2}'),
              'tick': 'none',
            },
            {
              'id': 'trial.R8',
              'kind': 'step',
              'text': txt('Invented pre-breathe'),
              'tick': 'optional',
              'roles': ['preBreathe'],
              'values': <Object?>[],
              'durations': [
                {
                  'number': '7',
                  'unit': 'min',
                  'kind': 'minimum',
                  'keepGoing': true,
                  'sources': src('printed'),
                },
              ],
              'printedDurations': ['for at least 7 invented minutes'],
              'hardware': {'notOption': 'trial.O1'},
            },
            {
              'id': 'trial.R9',
              'kind': 'step',
              'text': txt('Invented negative check'),
              'tick': 'mandatory',
              'roles': ['negativeCheck'],
              'values': und('trial.Q5'),
              'limitsWithoutValue': [
                und('trial.Q5'),
                {
                  'none': true,
                  'printed': '(invented printed words)',
                  'sources': src('arnaud'),
                },
              ],
              'durations': [
                {
                  'number': '47',
                  'unit': 's',
                  'kind': 'maximum',
                  'keepGoing': false,
                  'sources': src('manual'),
                },
              ],
              'hardware': 'always',
            },
            {
              'id': 'trial.R10',
              'kind': 'note',
              'parent': 'trial.R9',
              'text': txt('(Invented sentence of a manual.)'),
            },
            {
              'id': 'trial.R11',
              'kind': 'step',
              'text': txt('Invented positive check'),
              'tick': 'mandatory',
              'roles': ['positiveCheck'],
              'values': <Object?>[],
              'durations': [
                {'default': true, 'keepGoing': true, 'sources': src('arnaud')},
              ],
              'hardware': 'always',
            },
            {
              'id': 'trial.R12',
              'kind': 'step',
              'text': txt('Invented double check'),
              'tick': 'mandatory',
              'roles': ['negativeCheck', 'positiveCheck'],
              'values': <Object?>[],
              'durations': [
                {
                  'number': '1.5',
                  'unit': 'min',
                  'kind': 'maximum',
                  'keepGoing': false,
                  'for': 'negativeCheck',
                  'sources': src(),
                },
                {
                  'default': true,
                  'keepGoing': und('trial.Q6'),
                  'for': 'positiveCheck',
                  'sources': src(),
                },
              ],
              'hardware': 'always',
            },
            {
              'id': 'trial.R13',
              'kind': 'step',
              'text': txt(
                'Invented air reading {trial.V3.1}, column {trial.C1}',
              ),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V3',
                  'type': 'cellMillivoltsInAir',
                  'unit': 'mV',
                  'required': true,
                  'perCell': true,
                  'label': txt('Invented label'),
                },
              ],
              'hardware': 'always',
              'fills': [
                {
                  'worksheet': 'trial.W1',
                  'columns': ['trial.C1', 'trial.C2'],
                },
              ],
            },
            {
              'id': 'trial.R14',
              'kind': 'subStep',
              'parent': 'trial.R13',
              'text': txt('Invented choice {trial.V4} after {trial.V3.4}'),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V4',
                  'type': 'choice',
                  'unit': null,
                  'required': true,
                  'label': und('trial.Q7'),
                  'options': [
                    {'id': 'trial.V4.a', 'text': txt('Invented A')},
                    {'id': 'trial.V4.b', 'text': und('trial.Q7')},
                  ],
                  'limits': [und('trial.Q7')],
                },
              ],
              'hardware': 'always',
              'fills': [
                {
                  'worksheet': 'trial.W1',
                  'columns': ['trial.C3'],
                },
              ],
            },
            {
              'id': 'trial.R15',
              'kind': 'step',
              'text': txt('Invented pressures {trial.V5} and {trial.V6}'),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V5',
                  'type': 'number',
                  'unit': 'bar',
                  'required': true,
                  'label': null,
                  'limits': [
                    {
                      'level': 'critical',
                      'centre': '9.1',
                      'distance': '0.4',
                      'distanceRaises': und('trial.Q8'),
                      'unit': 'bar',
                      'printed': '(invented 9.1 ± 0.4)',
                      'sources': src('printed'),
                    },
                  ],
                },
                {
                  'id': 'trial.V6',
                  'type': 'number',
                  'unit': 'bar',
                  'required': true,
                  'label': txt('Invented second'),
                  'hardware': {'option': 'trial.O2'},
                  'limits': [
                    {
                      'level': und('trial.Q9'),
                      'side': und('trial.Q9'),
                      'numberRaises': und('trial.Q9'),
                      'number': '8.25',
                      'unit': 'bar',
                      'sources': src('printed'),
                    },
                  ],
                },
              ],
              'limitsWithoutValue': [
                {
                  'none': true,
                  'printed': '(invented colour words)',
                  'sources': src(),
                },
                {'undecided': 'trial.Q9', 'printed': '(invented state)'},
              ],
              'rules': [
                {
                  'level': 'warning',
                  'first': 'trial.V5',
                  'side': 'low',
                  'equalRaises': false,
                  'second': 'trial.V6',
                  'sources': src('requirements'),
                },
                {
                  'level': 'warning',
                  'first': 'trial.V5',
                  'second': 'trial.V6',
                  'distance': '0.2',
                  'distanceRaises': false,
                  'unit': 'bar',
                  'sources': src('requirements'),
                },
                und('trial.Q10'),
              ],
              'hardware': 'always',
            },
            {
              'id': 'trial.R16',
              'kind': 'step',
              'text': txt('Invented step of undecided parts: {trial.V7}'),
              'tick': und('trial.Q11'),
              'values': [
                {
                  'id': 'trial.V7',
                  'type': 'text',
                  'unit': null,
                  'required': und('trial.Q11'),
                  'label': null,
                },
                {
                  'id': 'trial.V8',
                  'type': 'date',
                  'unit': null,
                  'required': false,
                  'label': null,
                },
                {
                  'id': 'trial.V9',
                  'type': und('trial.Q12'),
                  'unit': und('trial.Q12'),
                  'required': und('trial.Q12'),
                  'label': null,
                },
              ],
              'durations': [und('trial.Q11')],
              'hardware': und('trial.Q11'),
            },
            {
              'id': 'trial.R17',
              'kind': und('trial.Q13'),
              'text': txt('Invented undecided kind'),
            },
            {
              'id': 'trial.R18',
              'kind': 'reminder',
              'text': txt('Invented reminder in place'),
              'shows': ['app-texts.TX2'],
            },
            {'id': 'trial.R19', 'kind': 'worksheet', 'worksheet': 'trial.W1'},
            {
              'id': 'trial.R20',
              'kind': 'step',
              'text': [
                txt('Invented cell one'),
                txt('Invented cell two {trial.C6}'),
              ],
              'tick': 'mandatory',
              'values': <Object?>[],
              'hardware': 'always',
              'fills': [
                {
                  'worksheet': 'trial.W2',
                  'columns': ['trial.C6', 'trial.C7', 'trial.C8'],
                },
                {
                  'worksheet': 'trial.W1',
                  'columns': ['trial.C4'],
                },
              ],
            },
            {
              'id': 'trial.R21',
              'kind': 'step',
              'text': txt('Invented step with an undecided role'),
              'tick': 'mandatory',
              'roles': [und('trial.Q19')],
              'values': <Object?>[],
              'hardware': 'always',
            },
            {'id': 'trial.R22', 'kind': 'note', 'text': und('trial.Q20')},
          ],
          'questions': ['trial.Q26'],
        },
        {
          'id': 'trial.S2',
          'title': null,
          'rows': [
            {
              'id': 'trial.R23',
              'kind': 'step',
              'text': txt('Invented oxygen reading'),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V10',
                  'type': 'cellMillivoltsInOxygen',
                  'unit': 'mV',
                  'required': true,
                  'perCell': true,
                  'label': txt('Invented oxygen label'),
                  'maxDecimals': 1,
                  'limits': [
                    {
                      'level': 'info',
                      'side': 'high',
                      'numberRaises': false,
                      'number': '70',
                      'unit': 'mV',
                      'sources': src('user'),
                    },
                  ],
                },
              ],
              'hardware': 'always',
            },
            {
              'id': 'trial.R42',
              'kind': 'step',
              'text': txt(
                'Invented step for the depth {trial.V41}, a time {trial.V42} '
                'and a weight {trial.V43}',
              ),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V42',
                  'type': 'hoursAndMinutes',
                  'unit': null,
                  'required': false,
                  'label': null,
                  'limits': [
                    {
                      'none': true,
                      'printed': '(invented time words)',
                      'sources': src(),
                    },
                  ],
                },
                {
                  'id': 'trial.V43',
                  'type': 'number',
                  'unit': null,
                  'unitBySetting': 'weight',
                  'required': true,
                  'label': txt('Invented weight'),
                },
              ],
              'hardware': 'always',
            },
            {
              'id': 'trial.R43',
              'kind': 'step',
              'text': txt('Invented step that shows the age of each cell'),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'trial.V44',
                  'type': 'cellAgeFromInstallation',
                  'unit': 'months',
                  'required': false,
                  'perCell': true,
                  'label': null,
                },
              ],
              'hardware': 'always',
            },
          ],
        },
      ],
      'questions': ['trial.Q27'],
    },
    {
      'id': 'trial.L2',
      'title': txt('Invented reminder list'),
      'kind': 'reminder',
      'version': 1,
      'madeFrom': ['KEYA'],
      'shownAfter': ['trial.L1'],
      'sections': [
        {
          'id': 'trial.S3',
          'title': und('trial.Q21'),
          'rows': [
            {
              'id': 'trial.R24',
              'kind': 'reminder',
              'text': txt('Invented reminder'),
            },
            {
              'id': 'trial.R25',
              'kind': 'subStep',
              'parent': 'trial.R24',
              'text': txt('Invented line under the reminder'),
            },
            {'id': 'trial.R26', 'kind': 'note', 'text': txt('Invented note')},
          ],
        },
      ],
    },
    {
      'id': 'trial.L3',
      'title': und('trial.Q22'),
      'kind': und('trial.Q22'),
      'version': 1,
      'madeFrom': <Object?>[],
      'shownAfter': und('trial.Q22'),
      'sections': [
        {
          'id': 'trial.S4',
          'title': txt('Invented other section'),
          'rows': [
            {'id': 'trial.R27', 'kind': 'note', 'text': txt('Invented text')},
          ],
        },
      ],
    },
    {
      'id': 'trial.L4',
      'title': txt('Invented second checklist'),
      'kind': 'checklist',
      'version': 1,
      'madeFrom': ['KEYA'],
      'sections': [
        {
          'id': 'trial.S5',
          'title': null,
          'rows': [
            {
              'id': 'trial.R28',
              'kind': 'step',
              'text': txt('Invented step of the second checklist'),
              'tick': 'mandatory',
              'values': <Object?>[],
              'hardware': 'always',
            },
          ],
        },
      ],
    },
  ],
};

/// A small sealed model file, INVENTED, with nothing undecided.
Map<String, Object?> sealedModelJson() => {
  ...head('model', sheet: sealedSheet('mini.md')),
  'model': {
    'id': 'mini',
    'name': txt('Invented small rebreather'),
    'cellsAllowed': [2],
    'cellsByDefault': 2,
  },
  'sources': [
    {
      'key': 'MINI',
      'document': txt('Invented small form'),
      'revision': 'nonePrinted',
    },
  ],
  'worksheets': <Object?>[],
  'lists': [
    {
      'id': 'mini.L1',
      'title': txt('Invented small checklist'),
      'kind': 'checklist',
      'version': 1,
      'madeFrom': ['MINI'],
      'sections': [
        {
          'id': 'mini.S1',
          'title': null,
          'rows': [
            {
              'id': 'mini.R1',
              'kind': 'step',
              'text': txt('Invented step {mini.V1}'),
              'tick': 'mandatory',
              'values': [
                {
                  'id': 'mini.V1',
                  'type': 'number',
                  'unit': 'V',
                  'required': true,
                  'label': null,
                  'limits': [
                    {
                      'level': 'warning',
                      'side': 'low',
                      'numberRaises': false,
                      'number': '3.5',
                      'unit': 'V',
                      'sources': src('printed'),
                    },
                  ],
                },
              ],
              'durations': [
                {
                  'number': '2',
                  'unit': 'min',
                  'kind': 'minimum',
                  'keepGoing': true,
                  'sources': src(),
                },
              ],
              'hardware': 'always',
            },
          ],
        },
      ],
    },
  ],
};

/// The invented model file of a user: no sheet, no sources.
Map<String, Object?> userModelJson() {
  final json = sealedModelJson()..remove('sheet');
  final row = at(json, r'$.lists[0].sections[0].rows[0]') as Map;
  ((row['values'] as List)[0] as Map)['limits'] = [
    {
      'level': 'warning',
      'side': 'low',
      'numberRaises': false,
      'number': '3.5',
      'unit': 'V',
    },
  ];
  row['durations'] = [
    {'number': '2', 'unit': 'min', 'kind': 'minimum', 'keepGoing': true},
  ];
  return json;
}

/// A cell types file, INVENTED, that uses every feature of the format.
Map<String, Object?> cellTypesJson() => {
  ...head('cellTypes', sheet: draftSheet('cell-types.md')),
  'version': 3,
  'cellTypes': [
    {
      'id': 'cell-types.CT1',
      'name': txt('Invented galvanic type'),
      'kind': 'galvanic',
    },
    {
      'id': 'cell-types.CT2',
      'name': txt('Invented solid type'),
      'kind': 'solidState',
      'questions': ['cell-types.Q5'],
    },
    {
      'id': 'cell-types.CT3',
      'name': und('cell-types.Q1'),
      'kind': und('cell-types.Q1'),
    },
  ],
  'levels': [
    {
      'id': 'cell-types.LV1',
      'cellType': 'cell-types.CT1',
      'quantity': 'millivoltsInAir',
      'limit': {
        'level': 'info',
        'side': 'low',
        'numberRaises': false,
        'number': '7.5',
        'unit': 'mV',
        'sources': src(),
      },
    },
    {
      'id': 'cell-types.LV2',
      'cellType': 'all',
      'quantity': 'ageFromInstallation',
      'limit': {
        'level': 'warning',
        'side': 'high',
        'numberRaises': true,
        'number': '11',
        'unit': 'months',
        'sources': src('requirements'),
      },
      'questions': ['cell-types.Q5'],
    },
    {
      'id': 'cell-types.LV3',
      'cellType': 'cell-types.CT2',
      'quantity': 'linearity',
      'limit': {'part': 'cell-types.WP4'},
    },
    {
      'id': 'cell-types.LV4',
      'cellType': und('cell-types.Q2'),
      'quantity': 'millivoltsInOxygen',
      'limit': und('cell-types.Q2'),
    },
    {
      'id': 'cell-types.LV5',
      'cellType': 'cell-types.CT1',
      'quantity': 'ageFromManufacture',
      'limit': {
        'level': 'info',
        'side': 'high',
        'numberRaises': true,
        'number': '3',
        'unit': 'years',
        'sources': src(),
      },
    },
  ],
  'worksheetDefinitions': [
    {
      'id': 'cell-types.WD1',
      'what': 'an invented worksheet definition',
      'shows': ['app-texts.TX1'],
      'parts': [
        {
          'id': 'cell-types.WP1',
          'filled': 'diver',
          'holds': {
            'type': 'cellMillivoltsInAir',
            'unit': 'mV',
            'required': true,
            'maxDecimals': 1,
          },
          'questions': ['cell-types.Q5', 'cell-types.Q6'],
        },
        {
          'id': 'cell-types.WP2',
          'filled': 'application',
          'holds': {'type': 'number', 'unit': 'mV'},
          'formula': {
            'dividend': 'cell-types.WP1',
            'divisor': {'number': '0.3'},
            'sources': src(),
          },
          'shown': {'decimals': 1, 'rounding': 'rounded'},
        },
        {
          'id': 'cell-types.WP3',
          'filled': 'diver',
          'holds': {
            'type': 'cellMillivoltsInOxygen',
            'unit': 'mV',
            'required': und('cell-types.Q3'),
          },
        },
        {
          'id': 'cell-types.WP4',
          'filled': 'application',
          'holds': {'type': 'linearity', 'unit': '%'},
          'formula': {
            'dividend': 'cell-types.WP3',
            'divisor': 'cell-types.WP2',
            'sources': src('requirements'),
          },
          'shown': {'decimals': 2, 'rounding': 'cut'},
          'limits': [
            {
              'level': 'critical',
              'side': 'low',
              'numberRaises': false,
              'number': '41',
              'unit': '%',
              'sources': src(),
            },
          ],
        },
        {
          'id': 'cell-types.WP5',
          'filled': und('cell-types.Q3'),
          'holds': und('cell-types.Q3'),
          'shown': und('cell-types.Q3'),
        },
      ],
      'questions': ['cell-types.Q6'],
    },
  ],
  'generalRules': [
    {
      'id': 'cell-types.GR1',
      'what': 'an invented default for the negative check',
      'value': {'number': '17', 'unit': 's'},
      'kind': 'maximum',
      'defaultFor': 'negativeCheck',
      'sources': src('requirements'),
    },
    {
      'id': 'cell-types.GR2',
      'what': 'an invented default for the positive check',
      'value': {'number': '4', 'unit': 'min'},
      'kind': 'minimum',
      'defaultFor': 'positiveCheck',
      'sources': src('requirements'),
    },
    {
      'id': 'cell-types.GR3',
      'what': 'an invented delay',
      'value': {'number': '5.5', 'unit': 'h'},
      'sources': src(),
      'questions': ['cell-types.Q5'],
    },
    {
      'id': 'cell-types.GR4',
      'what': 'an invented level',
      'value': {'level': 'info'},
      'sources': src(),
    },
    {
      'id': 'cell-types.GR5',
      'what': 'an invented undecided rule',
      'value': und('cell-types.Q4'),
    },
    {
      'id': 'cell-types.GR6',
      'what': 'an invented number without unit',
      'value': {'number': '27'},
      'sources': src(),
    },
  ],
};

/// An application texts file, INVENTED.
Map<String, Object?> appTextsJson() => {
  ...head('appTexts', sheet: draftSheet('app-texts.md')),
  'version': 4,
  'texts': [
    {
      'id': 'app-texts.TX1',
      'text': txt('Invented warning at {limit}.', 'Alerte inventée à {limit}.'),
      'placeholders': {'limit': 'an invented number'},
    },
    {
      'id': 'app-texts.TX2',
      'text': txt('Invented notice.'),
      'questions': ['app-texts.Q2'],
    },
    {'id': 'app-texts.TX3', 'text': und('app-texts.Q1')},
  ],
};

/// A deep copy of [json].
Object? copy(Object? json) => jsonDecode(jsonEncode(json));

final RegExp _step = RegExp(r'\.([A-Za-z]+)|\[(\d+)\]');

/// The value at [path] of [json], a path as the decoder writes it.
Object? at(Object? json, String path) {
  var current = json;
  for (final m in _step.allMatches(path)) {
    current = m.group(1) != null
        ? (current as Map)[m.group(1)]
        : (current as List)[int.parse(m.group(2)!)];
  }
  return current;
}

/// Marks a key to remove, for [mutate].
const Object remove = _Remove();

final class _Remove {
  const _Remove();
}

/// A copy of [json] in which the value at [path] is [value], or removed when
/// [value] is [remove].
Map<String, Object?> mutate(
  Map<String, Object?> json,
  String path,
  Object? value,
) {
  final out = copy(json) as Map<String, Object?>;
  final steps = _step.allMatches(path).toList();
  Object? parent = out;
  for (final m in steps.take(steps.length - 1)) {
    parent = m.group(1) != null
        ? (parent as Map)[m.group(1)]
        : (parent as List)[int.parse(m.group(2)!)];
  }
  final last = steps.last;
  if (last.group(1) != null) {
    if (identical(value, remove)) {
      (parent as Map).remove(last.group(1));
    } else {
      (parent as Map)[last.group(1)!] = value;
    }
  } else {
    (parent as List)[int.parse(last.group(2)!)] = value;
  }
  return out;
}

/// The invented cell types file, decoded.
CellTypesFile cellTypesFile() => decodeCellTypesFile(cellTypesJson()).file!;

/// The invented application texts file, decoded.
AppTextsFile appTextsFile() => decodeAppTextsFile(appTextsJson()).file!;

/// Decodes a model file of [origin] through the one entry point, with the
/// invented cell types and application texts files.
FormatResult<LoadedModelFile> decodeWithFiles(
  Map<String, Object?> json, {
  ChecklistOrigin origin = ChecklistOrigin.shipped,
}) => decodeModelFile(
  json,
  origin: origin,
  cellTypes: cellTypesFile(),
  appTexts: appTextsFile(),
);
