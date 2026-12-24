# Copyright 2026 Arnaud Dupuis
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Tests of tools/content/generate.py. Run from the repository root:

  python3 -I -B -m unittest discover -s tools/content/tests

The sheets of the fixtures folder are INVENTED (see test_sheet.py): no text, number or rule in them is about
diving. "The workable sample" is a copy of fixtures/sample-unit.md with edits made by these tests: the "Shown" line of
the column C3, filled by the diver, is taken out, and the worksheet W3 gets one column, C6, filled by the row
R14 (as it stands, the sample is refused by the generator for both, tests below); and three forms that no
other sheet has are added: a tolerance "or more" and a tolerance whose number has more digits than a binary
floating point number holds (V2), a worksheet "Printed limit" with its "Rule" (W2), a column "Limit: none"
after a printed limit (C3), a "Limit V2: none" after a printed limit with a "Hardware" sub-line (V2), and a
"MANUAL" origin on a duration (R7). test/data/format/draft_sheets_test.dart makes the same edits.

The real sheets of docs/content are generated too, and only properties that no answer of Arnaud changes are
asserted on them: they are generated, their state is the state of the sheet, no "? (Qn)" is written as a
value, and every question that a carried line of the sheet leaves open is named in the file.

test/data/format/draft_sheets_test.dart decodes what this script writes, with the decoder of the application.
"""
import contextlib, hashlib, importlib.util, inspect, io, json, os, pathlib, re, shutil, subprocess, sys, tempfile, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
FIX = HERE / 'fixtures'
QUESTIONS = FIX / 'sample-questions.md'
# A copy of the script with a deliberate fault can be tested instead, as SHEET_UNDER_TEST does for sheet.py.
GENERATOR = pathlib.Path(os.environ.get('GENERATE_UNDER_TEST', ROOT / 'tools/content/generate.py'))
_spec = importlib.util.spec_from_file_location('content_generate', GENERATOR)
gen = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(gen)
sheet = gen.sheet

DATE, WORDS, TODAY = '2026-12-05', 'sample words of a validation, invented for the tests', '2026-12-31'
NAMES = ('sample-unit.md', 'cell-types.md', 'app-texts.md', 'sample-sealable.md')


def once(text, a, b):
    assert text.count(a) == 1, f'{a!r} found {text.count(a)} times'
    return text.replace(a, b)


def workable(text):
    """The two edits that make the sample unit a sheet the format can carry (see the docstring)."""
    text = once(text, '- Shown: 1 decimals, rounded\n  - Origin: PROPOSED\n', '')
    text = once(text, ' C5 M2 N2', ' C6 M2 N2')
    text = once(text, '- Definition: ? (Q9)\n- Arnaud:\n',
                '- Definition: ? (Q9)\n- Arnaud:\n\n### Column C6\n- Label: none\n- Part: ? (Q9)\n- Arnaud:\n')
    text = once(text, '- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n'
                      '- Duration: none\n- Hardware: always\n',
                '- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n'
                '- Duration: none\n- Hardware: always\n- Fills: W3 C6\n')
    text = once(text, '- About: W3, C2, C4\n', '- About: W3, C2, C4, C6\n')
    return added_forms(text)


def added_forms(text):
    """Three forms of the format that no other sheet has (see the docstring)."""
    text = once(text, '- Duration: 11 min, minimum, keep going yes\n  - Origin: PRINTED SAMPLE S1.2 "sample wait 11"\n',
                '- Duration: 11 min, minimum, keep going yes\n  - Origin: PRINTED SAMPLE S1.2 "sample wait 11"\n'
                '  - Origin: MANUAL M2\n')
    text = once(text, '- Limit V2: ? (Q2) when ? (Q2) 7 ? (Q2)\n  - Origin: PROPOSED\n',
                '- Limit V2: ? (Q2) when ? (Q2) 7 ? (Q2)\n  - Origin: PROPOSED\n'
                '- Limit V2: critical when 7 bar or more from 11 bar\n  - Origin: PROPOSED\n'
                '- Limit V2: info when more than 0.1234567890123456789 bar from 7 bar\n  - Origin: PROPOSED\n'
                '- Limit V2: none\n  - Hardware: not O1\n  - Origin: PROPOSED\n')
    text = once(text, '- Definition: printed table\n- Rule: warning when C3 at or above C4\n',
                '- Definition: printed table\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n'
                '- Rule: info when C3 more than 7 mV from C4\n  - Origin: PROPOSED\n'
                '- Rule: warning when C3 at or above C4\n')
    return once(text, '- Limit: info when below 7 mV\n  - Origin: PROPOSED\n- Arnaud:\n',
                '- Limit: info when below 7 mV\n  - Origin: PROPOSED\n'
                '- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: none\n  - Origin: PROPOSED\n- Arnaud:\n')


class Folder:
    """A temporary folder that holds a copy of the invented sheets, as docs/content holds the real ones."""
    def __init__(self, workable_unit=True):
        self.dir = tempfile.TemporaryDirectory()
        self.path = pathlib.Path(self.dir.name)
        for n in NAMES: shutil.copy(FIX / n, self.path / n)
        if workable_unit: self.edit('sample-unit.md', workable)

    def __enter__(self): return self
    def __exit__(self, *a): self.dir.cleanup()

    def edit(self, name, change):
        p = self.path / name
        p.write_text(change(p.read_text(encoding='utf-8')), encoding='utf-8')

    def replace(self, name, a, b):
        self.edit(name, lambda t: once(t, a, b))
        return self.line_of(name, b)

    def line_of(self, name, text):
        """The number of the line where text starts."""
        t = (self.path / name).read_text(encoding='utf-8')
        return t[:t.index(text)].count('\n') + 1

    def generate(self, name, sealed_only=False):
        return gen.generate(self.path / name, ROOT, QUESTIONS, sealed_only)

    def json(self, name):
        return json.loads(self.generate(name))


def find(data, ident):
    """The object of the file whose id is ident."""
    if isinstance(data, dict):
        if data.get('id') == ident: return data
        data = list(data.values())
    if isinstance(data, list):
        for x in data:
            r = find(x, ident)
            if r is not None: return r
    return None


def strings(data):
    if isinstance(data, str): yield data
    elif isinstance(data, dict):
        for k, v in data.items(): yield k; yield from strings(v)
    elif isinstance(data, list):
        for v in data: yield from strings(v)


def named_questions(data):
    """Every question the file names: in an undecided marker or in a list "questions"."""
    out = set()
    if isinstance(data, dict):
        if 'undecided' in data: out.add(data['undecided'])
        out.update(data.get('questions', []))
        for v in data.values(): out |= named_questions(v)
    elif isinstance(data, list):
        for v in data: out |= named_questions(v)
    return out


P = 'sample-unit'
SRC = [{'kind': 'proposed'}]


def und(n, file=P): return {'undecided': f'{file}.Q{n}'}
def en(text): return {'en': text}


class UnitSheet(unittest.TestCase):
    """The workable sample, key by key, as checklist-format.md, "Sheet key, where it goes", says."""

    @classmethod
    def setUpClass(cls):
        with Folder() as f:
            cls.data = f.json('sample-unit.md')

    def test_head(self):
        d = self.data
        self.assertEqual(list(d), ['format', 'formatVersion', 'kind', 'defaultLanguage', 'sheet', 'model', 'sources',
                                   'worksheets', 'lists'])
        self.assertEqual((d['format'], d['formatVersion'], d['kind'], d['defaultLanguage']),
                         ('universal-ccr-checklist', 1, 'model', 'en'))
        self.assertEqual(d['sheet'], {'file': 'sample-unit.md', 'state': 'draft'})

    def test_model(self):
        self.assertEqual(self.data['model'], {
            'id': P, 'name': en('Sample Unit'), 'cellsAllowed': [7, 11], 'cellsByDefault': 7,
            'options': [{'id': f'{P}.O1', 'name': en('Sample option')}, {'id': f'{P}.O2', 'name': und(10)}],
            'batteries': [{'id': f'{P}.B1', 'name': en('Sample battery')}],
            # Questions: Q11, Q1 of the Source SAMPLE, and Kept: ? (Q8) of N1, in the order of their numbers.
            'questions': [f'{P}.Q1', f'{P}.Q8', f'{P}.Q11']})

    def test_sources(self):
        self.assertEqual(self.data['sources'], [
            {'key': 'SAMPLE', 'document': en('Sample Form For The Sheet Tests'), 'revision': en('Sample revision 7')},
            {'key': 'OTHER', 'document': en('MSL 72.161 Jetsam/Orca Spirit manual R.5'), 'revision': 'nonePrinted'}])

    def test_worksheet_of_a_definition(self):
        self.assertEqual(find(self.data, f'{P}.W1'), {
            'id': f'{P}.W1', 'title': en('Sample Grid'), 'definition': 'cell-types.WD1', 'shows': ['app-texts.TX1'],
            'columns': [{'id': f'{P}.C1', 'label': en('Alpha'), 'part': 'cell-types.WP1',
                         # D47 (8) to (10): the limits of the column on the part it shows; the side decided alone.
                         'limits': [{'level': 'warning', 'side': 'high', 'numberRaises': und(13), 'number': '23',
                                     'unit': 'mV', 'sources': SRC},
                                    {'none': True, 'printed': '(sample bound 7)', 'sources': SRC}]},
                        {'id': f'{P}.C2', 'label': None, 'part': und(9)}]})
        # The key order of the Dart encoder: id, label, part, limits (draft_sheets_test.dart holds the bytes).
        self.assertEqual(list(find(self.data, f'{P}.C1')), ['id', 'label', 'part', 'limits'])
        self.assertEqual(list(find(self.data, f'{P}.C2')), ['id', 'label', 'part'])
        self.assertEqual(find(self.data, f'{P}.W3')['title'], und(9))
        self.assertEqual(find(self.data, f'{P}.W3')['definition'], und(9))

    def test_printed_table(self):
        w = find(self.data, f'{P}.W2')
        self.assertEqual(w['definition'], 'printedTable')
        self.assertIsNone(w['title'])
        # Both Rule lines follow the Printed limit: both decide it.
        self.assertEqual(w['rules'], [
            {'level': 'info', 'first': f'{P}.C3', 'second': f'{P}.C4', 'distance': '7', 'distanceRaises': False,
             'unit': 'mV', 'printed': '(sample bound 7)', 'sources': SRC},
            {'level': 'warning', 'first': f'{P}.C3', 'side': 'high', 'equalRaises': True, 'second': f'{P}.C4',
             'printed': '(sample bound 7)', 'sources': SRC}])
        c3, c4, c5 = w['columns']
        self.assertEqual(c3, {'id': f'{P}.C3', 'label': en('Beta'), 'filled': 'diver',
                              'holds': {'type': 'number', 'unit': 'mV', 'required': True},
                              'limits': [{'level': 'info', 'side': 'low', 'numberRaises': False, 'number': '7',
                                          'unit': 'mV', 'printed': '(sample bound 7)', 'sources': SRC},
                                         {'none': True, 'printed': '(sample bound 7)', 'sources': SRC}]})
        self.assertEqual(c4, {'id': f'{P}.C4', 'label': und(9), 'filled': 'application',
                              'holds': {'type': 'linearity', 'unit': '%'},
                              'formula': {'dividend': f'{P}.C3', 'divisor': {'number': '7'}, 'sources': SRC},
                              'shown': {'decimals': und(9), 'rounding': 'cut'}})
        self.assertEqual(c5, {'id': f'{P}.C5', 'label': None, 'filled': 'printed', 'content': en('Alpha')})

    def test_lists(self):
        l1, l2, l3 = self.data['lists']
        self.assertEqual((l1['id'], l1['title'], l1['kind'], l1['version'], l1['madeFrom']),
                         (f'{P}.L1', en('CCR Checklist'), 'checklist', 1, ['SAMPLE', 'OTHER']))
        self.assertNotIn('shownAfter', l1)
        self.assertEqual([r['id'] for r in l1['headers']], [f'{P}.R{n}' for n in range(1, 6)])
        self.assertEqual([s['id'] for s in l1['sections']], [f'{P}.S1', f'{P}.S2'])
        self.assertEqual(l1['sections'][0]['title'], None)
        self.assertEqual(l1['sections'][1]['title'], en('Sample Second Part'))
        self.assertEqual((l2['kind'], l2['version'], l2['shownAfter']), ('reminder', 2, [f'{P}.L1']))
        self.assertEqual(l2['sections'][0]['title'], und(7))
        self.assertEqual(l3['title'], und(12))

    def test_headers(self):
        self.assertEqual(find(self.data, f'{P}.R1'), {'id': f'{P}.R1', 'kind': 'header', 'text': en('Sample name:'),
                                                      'field': 'diver'})
        self.assertEqual(find(self.data, f'{P}.R2')['values'], [
            {'id': f'{P}.V1', 'type': 'text', 'unit': None, 'required': False}])

    def test_step_with_values_limits_rules_and_durations(self):
        r = find(self.data, f'{P}.R7')
        printed = {'kind': 'printed', 'reference': 'SAMPLE S1.2 "(sample bound 7)"'}
        self.assertEqual(r['tick'], 'optional')
        self.assertEqual(r['roles'], ['preBreathe'])
        v2, v3, v4 = r['values']
        self.assertEqual(v2, {
            'id': f'{P}.V2', 'type': 'number', 'unit': 'bar', 'required': False, 'label': en('Sample label'),
            'hardware': {'option': f'{P}.O1'},
            'limits': [{'level': 'warning', 'side': 'high', 'numberRaises': False, 'number': '7', 'unit': 'bar',
                        'printed': '(sample bound 7)', 'hardware': {'notOption': f'{P}.O1'}, 'sources': [printed]},
                       {'level': und(2), 'side': und(2), 'numberRaises': und(2), 'number': '7', 'unit': und(2),
                        'printed': '(sample bound 7)', 'sources': SRC},
                       {'level': 'critical', 'centre': '11', 'distance': '7', 'distanceRaises': True, 'unit': 'bar',
                        'printed': '(sample bound 7)', 'sources': SRC},
                       {'level': 'info', 'centre': '7', 'distance': '0.1234567890123456789', 'distanceRaises': False,
                        'unit': 'bar', 'printed': '(sample bound 7)', 'sources': SRC},
                       # Generator review M2: "Limit V2: none" after a printed limit, with a Hardware sub-line.
                       {'none': True, 'printed': '(sample bound 7)', 'hardware': {'notOption': f'{P}.O1'},
                        'sources': SRC}]})
        # Limit V3: none, after no printed limit: no entry.
        self.assertEqual(v3, {'id': f'{P}.V3', 'type': 'battery', 'battery': f'{P}.B1', 'unit': 'V', 'required': False,
                              'label': None})
        self.assertEqual(v4, {'id': f'{P}.V4', 'type': 'choice', 'unit': None, 'required': und(2), 'label': und(2),
                              'options': [{'id': f'{P}.V4.a', 'text': en('Sample option a')},
                                          {'id': f'{P}.V4.b', 'text': und(2)}],
                              'limits': [und(2)]})
        self.assertEqual(r['rules'], [
            {'level': 'info', 'first': f'{P}.V2', 'side': 'low', 'equalRaises': False, 'second': f'{P}.V3',
             'sources': SRC},
            {'level': und(2), 'first': f'{P}.V2', 'side': und(2), 'equalRaises': und(2), 'second': f'{P}.V3',
             'sources': SRC},
            {'level': 'warning', 'first': f'{P}.V2', 'second': f'{P}.V3', 'distance': '7', 'distanceRaises': False,
             'unit': 'V', 'sources': SRC},
            {'level': 'critical', 'first': f'{P}.V2', 'second': f'{P}.V3', 'distance': '7', 'distanceRaises': True,
             'unit': 'V', 'sources': SRC}])
        self.assertEqual(r['printedDurations'], ['sample wait 11', 'sample wait 17'])
        self.assertEqual(r['durations'], [{'number': '11', 'unit': 'min', 'kind': 'minimum', 'keepGoing': True,
                                           'sources': [{'kind': 'printed', 'reference': 'SAMPLE S1.2 "sample wait 11"'},
                                                       {'kind': 'manual',
                                                        'reference': 'M2, sample page two, invented for the tests'}]}])
        self.assertEqual(r['hardware'], {'option': f'{P}.O1'})
        self.assertEqual(list(r), ['id', 'kind', 'text', 'tick', 'roles', 'values', 'rules', 'durations',
                                   'printedDurations', 'hardware'])

    def test_the_values_of_format_version_3(self):
        """Decision D47: the words of the first round of the task (the keys and words of the Dart encoder, in its key
        order): "m or ft" and "kg or lb" are "unit": null with "unitBySetting"; "hours and minutes"; the age of the
        cells, filled by the application, never required; a placeholder of the value of a header of the list."""
        r = find(self.data, f'{P}.R25')
        self.assertEqual(r['text'], en(f'Sample step of the forms of version 3, with the extra {{{P}.V1}}'))
        v10, v11, v12, v13 = r['values']
        self.assertEqual(v10, {'id': f'{P}.V10', 'type': 'number', 'unit': None, 'unitBySetting': 'depth', 'required': True,
                               'label': None})
        self.assertEqual(v11, {'id': f'{P}.V11', 'type': 'number', 'unit': None, 'unitBySetting': 'weight',
                               'required': False, 'label': en('Sample weight')})
        self.assertEqual(v12, {'id': f'{P}.V12', 'type': 'hoursAndMinutes', 'unit': None, 'required': False, 'label': None,
                               'limits': [und(6)]})
        self.assertEqual(v13, {'id': f'{P}.V13', 'type': 'cellAgeFromInstallation', 'unit': 'months', 'required': False,
                               'perCell': True, 'label': None})
        self.assertEqual([list(v) for v in (v10, v13)], [['id', 'type', 'unit', 'unitBySetting', 'required', 'label'],
                                                         ['id', 'type', 'unit', 'required', 'perCell', 'label']])
        self.assertNotIn('questions', r)   # Q6 is the marker of the limit of V12, not a question of the row

    def test_a_limit_that_decides_its_side_alone(self):
        for word, side in (('above', 'high'), ('below', 'low')):
            with self.subTest(word), Folder() as f:
                f.replace('sample-unit.md', 'Limit V2: warning when above 7 bar', f'Limit V2: warning when at ? (Q2) or {word} 7 bar')
                lim = find(f.json('sample-unit.md'), f'{P}.V2')['limits'][0]
                self.assertEqual({k: lim[k] for k in ('level', 'side', 'numberRaises', 'number', 'unit')},
                                 {'level': 'warning', 'side': side, 'numberRaises': und(2), 'number': '7', 'unit': 'bar'})

    def test_placeholders_roles_and_durations_per_role(self):
        r = find(self.data, f'{P}.R8')
        self.assertEqual(r['text'], en(f'Sample step three with {{{P}.C1}}, {{{P}.C2.2}} and {{{P}.V5.2}}'))
        self.assertEqual(r['roles'], ['negativeCheck', 'positiveCheck'])
        self.assertEqual(r['values'], [{
            'id': f'{P}.V5', 'type': 'cellMillivoltsInAir', 'unit': 'mV', 'required': True, 'perCell': True,
            'label': en('Sample cells'),
            'limits': [{'level': 'info', 'side': 'low', 'numberRaises': True, 'number': '23', 'unit': 'mV',
                        'sources': SRC}]}])
        self.assertEqual(r['durations'], [
            {'default': True, 'keepGoing': False, 'for': 'negativeCheck', 'sources': SRC},
            {'number': und(3), 'unit': 's', 'kind': 'maximum', 'keepGoing': False, 'for': 'positiveCheck',
             'sources': SRC}])
        self.assertEqual(r['hardware'], {'notOption': f'{P}.O1'})
        self.assertEqual(r['fills'], [{'worksheet': f'{P}.W1', 'columns': [f'{P}.C1', f'{P}.C2']}])
        self.assertEqual(r['shows'], ['app-texts.TX2', 'app-texts.TX1'])

    def test_sub_steps(self):
        self.assertEqual(find(self.data, f'{P}.R9'), {'id': f'{P}.R9', 'kind': 'subStep', 'parent': f'{P}.R8',
                                                      'text': en('A. Sample sub one'), 'tick': 'none'})
        r10 = find(self.data, f'{P}.R10')
        self.assertEqual((r10['tick'], r10['values'], r10['hardware']), ('mandatory', [], 'always'))
        self.assertEqual(find(self.data, f'{P}.R11')['tick'], und(3))
        self.assertNotIn('tick', find(self.data, f'{P}.R21'))

    def test_whole_undecided_parts(self):
        r = find(self.data, f'{P}.R12')
        self.assertEqual(r['roles'], [und(4)])
        self.assertEqual(r['values'][1], {
            'id': f'{P}.V7', 'type': 'cellMillivoltsInOxygen', 'unit': 'mV', 'required': True, 'perCell': True,
            'label': None, 'limits': [{'level': 'critical', 'side': 'low', 'numberRaises': False, 'number': '41',
                                       'unit': 'mV', 'sources': SRC}]})
        self.assertEqual(r['values'][0], {'id': f'{P}.V6', 'type': 'date', 'unit': None, 'required': True,
                                          'perCell': True, 'label': en('Sample date')})
        self.assertEqual(r['values'][2], {'id': f'{P}.V8', 'type': und(4), 'unit': und(4), 'required': und(4),
                                          'label': und(4), 'limits': [und(4)]})
        self.assertEqual(r['hardware'], und(4))
        r = find(self.data, f'{P}.R13')
        self.assertEqual(r['text'], [en('Sample cell left'), en('Sample cell right')])
        self.assertEqual((r['values'], r['limitsWithoutValue'], r['durations']), (und(5), [und(5)], [und(5)]))

    def test_printed_limits_that_judge_no_value(self):
        self.assertEqual(find(self.data, f'{P}.R17')['limitsWithoutValue'], [
            {'none': True, 'printed': 'Sample A', 'sources': SRC}, {'none': True, 'printed': 'Sample B', 'sources': SRC}])
        self.assertNotIn('limitsWithoutValue', find(self.data, f'{P}.R6'))

    def test_other_rows(self):
        self.assertEqual(find(self.data, f'{P}.R16'), {'id': f'{P}.R16', 'kind': 'worksheet',
                                                       'hardware': {'option': f'{P}.O1'}, 'worksheet': f'{P}.W1'})
        self.assertEqual(find(self.data, f'{P}.R15'), {'id': f'{P}.R15', 'kind': 'note', 'parent': f'{P}.R14',
                                                       'text': en('Sample quoted sentence of the other document.')})
        self.assertEqual(find(self.data, f'{P}.R20')['kind'], 'reminder')
        # Place: ? (Q6): a question that is not in a value.
        self.assertEqual(find(self.data, f'{P}.R19')['questions'], [f'{P}.Q6'])

    def test_canonical_text(self):
        with Folder() as f:
            text = f.generate('sample-unit.md')
        self.assertEqual(text, json.dumps(json.loads(text), indent=2, ensure_ascii=False) + '\n')
        self.assertTrue(text.endswith('}\n'))


class CellTypesAndTexts(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with Folder() as f:
            cls.ct, cls.at = f.json('cell-types.md'), f.json('app-texts.md')

    def test_cell_types(self):
        d, C = self.ct, 'cell-types'
        self.assertEqual(list(d), ['format', 'formatVersion', 'kind', 'defaultLanguage', 'sheet', 'version', 'cellTypes',
                                   'levels', 'worksheetDefinitions', 'generalRules'])
        self.assertEqual((d['kind'], d['version'], d['sheet']), ('cellTypes', 1, {'file': 'cell-types.md', 'state': 'draft'}))
        self.assertEqual(d['cellTypes'][0], {'id': f'{C}.CT1', 'name': en('Sample cell type one'), 'kind': 'galvanic'})
        self.assertEqual(d['levels'][0], {'id': f'{C}.LV1', 'cellType': f'{C}.CT1', 'quantity': 'millivoltsInAir',
                                          'limit': {'level': 'info', 'side': 'low', 'numberRaises': False, 'number': '7',
                                                    'unit': 'mV', 'sources': SRC}})
        self.assertEqual(d['cellTypes'][1:], [
            {'id': f'{C}.CT2', 'name': und(1, C), 'kind': 'solidState'},
            {'id': f'{C}.CT3', 'name': en('Sample cell type three'), 'kind': und(1, C)}])
        self.assertEqual(d['levels'][1:], [
            {'id': f'{C}.LV2', 'cellType': 'all', 'quantity': 'ageFromInstallation',
             'limit': {'level': 'warning', 'side': 'high', 'numberRaises': True, 'number': '11', 'unit': 'months',
                       'sources': SRC}},
            {'id': f'{C}.LV3', 'cellType': und(1, C), 'quantity': 'ageFromManufacture',
             'limit': {'level': und(1, C), 'side': 'high', 'numberRaises': False, 'number': '17', 'unit': 'years',
                       'sources': SRC}},
            {'id': f'{C}.LV4', 'cellType': f'{C}.CT2', 'quantity': 'millivoltsInOxygen', 'limit': und(1, C)},
            {'id': f'{C}.LV5', 'cellType': 'all', 'quantity': 'linearity', 'limit': {'part': f'{C}.WP4'},
             # Check of the generated files, finding 2: the Questions line of a level is carried.
             'questions': [f'{C}.Q1']}])
        # LV5 is the only block of the sample with a Questions line.
        self.assertEqual(json.dumps(d).count('"questions"'), 1)

    def test_worksheet_definition(self):
        C = 'cell-types'
        wd = self.ct['worksheetDefinitions'][0]
        self.assertEqual((wd['id'], wd['what'], wd['shows']),
                         (f'{C}.WD1', 'a sample worksheet definition, invented for the tests', ['app-texts.TX1']))
        wp1, wp2, wp3, wp4, wp5 = wd['parts']
        self.assertEqual(wp1, {'id': f'{C}.WP1', 'filled': 'diver', 'holds': {'type': 'number', 'unit': 'mV', 'required': True}})
        self.assertEqual(wp2, {'id': f'{C}.WP2', 'filled': 'application', 'holds': {'type': 'number', 'unit': 'mV'},
                               'formula': {'dividend': f'{C}.WP1', 'divisor': {'number': '7'}, 'sources': SRC},
                               'shown': {'decimals': 1, 'rounding': 'rounded'}})
        self.assertEqual(wp3, {'id': f'{C}.WP3', 'filled': und(2, C),
                               'holds': {'type': 'number', 'unit': und(2, C), 'required': und(2, C)}})
        self.assertEqual(wp4['formula'], {'dividend': f'{C}.WP2', 'divisor': f'{C}.WP1', 'sources': SRC})
        self.assertEqual(wp4['limits'], [{'level': 'critical', 'side': 'low', 'numberRaises': False, 'number': '41',
                                          'unit': '%', 'sources': SRC}, und(2, C)])
        self.assertEqual(wp5, {'id': f'{C}.WP5', 'filled': 'application', 'holds': und(2, C), 'formula': und(2, C),
                               'shown': und(2, C)})

    def test_general_rules(self):
        C = 'cell-types'
        self.assertEqual([r['value'] for r in self.ct['generalRules']], [
            {'number': '17', 'unit': 'min'}, {'number': '23', 'unit': 's'}, {'level': 'warning'}, {'number': '43'},
            und(2, C), {'number': '7', 'unit': 'h'}])
        gr1 = self.ct['generalRules'][0]
        self.assertEqual(gr1, {'id': f'{C}.GR1', 'what': 'a sample default duration, invented for the tests',
                               'value': {'number': '17', 'unit': 'min'}, 'kind': 'maximum',
                               'defaultFor': 'negativeCheck', 'sources': SRC})
        self.assertNotIn('sources', self.ct['generalRules'][4])

    def test_app_texts(self):
        A = 'app-texts'
        self.assertEqual(self.at, {
            'format': 'universal-ccr-checklist', 'formatVersion': 1, 'kind': 'appTexts', 'defaultLanguage': 'en',
            'sheet': {'file': 'app-texts.md', 'state': 'draft'}, 'version': 1,
            'texts': [{'id': f'{A}.TX1', 'text': en('CCR Checklist')},
                      {'id': f'{A}.TX2', 'text': en('Sample text with {limit} inside'),
                       'placeholders': {'limit': 'a sample value, invented for the tests'}},
                      {'id': f'{A}.TX3', 'text': und(1, A)}]})


class Placeholders(unittest.TestCase):
    def test_the_placeholders_of_a_text_sorted_by_name(self):
        with Folder() as f:
            f.replace('app-texts.md', '"Sample text with {limit} inside"', '"Sample text with {limit} inside {alpha}"')
            f.replace('app-texts.md', '- Placeholder {limit}: a sample value, invented for the tests\n',
                      '- Placeholder {limit}: a sample value, invented for the tests\n'
                      '- Placeholder {alpha}: a second sample value, invented for the tests\n')
            self.assertEqual(list(f.json('app-texts.md')['texts'][1]['placeholders']), ['alpha', 'limit'])


class InterfaceTexts(unittest.TestCase):
    """The part "## Interface texts" of the application texts sheet and the Key lines (decision D115 (c) (1)): the
    generator does not carry them, so that the file of the application texts is byte for byte the file of the sheet
    without them. The fixture holds a plain text (TX5) and a plural (TX6) in that part, and a Key line on TX1."""

    def without(self, text):
        """The sheet without its part "## Interface texts" (its blocks listed as removed) and without Key lines: the
        sheet as it was written before the part existed."""
        start, end = text.index('\n## Interface texts\n'), text.index('\n## Questions for Arnaud\n')
        text = text[:start] + text[end:]
        text = once(text, '- Removed: TX4\n', '- Removed: TX4, TX5, TX6\n')
        return re.sub(r'(?m)^- Key: .*\n', '', text)

    def test_the_part_and_the_key_lines_are_not_carried(self):
        with Folder() as f:
            with_part = f.generate('app-texts.md')
            self.assertEqual([t['id'] for t in json.loads(with_part)['texts']], ['app-texts.TX1', 'app-texts.TX2', 'app-texts.TX3'])
            self.assertNotIn('commonTryAgain', with_part)
            self.assertNotIn('applicationName', with_part)
            f.edit('app-texts.md', self.without)
            self.assertNotIn('## Interface texts', (f.path / 'app-texts.md').read_text(encoding='utf-8'))
            self.assertEqual(f.generate('app-texts.md'), with_part)

    def test_a_name_that_the_file_refuses_is_not_refused_in_the_part(self):
        # The file of the application texts refuses a placeholder that is not small letters, digits and "_" (its
        # decoder too): a text of the part is never written there, whatever its arguments.
        with Folder() as f:
            before = f.generate('app-texts.md')
            f.replace('app-texts.md', '"{count, plural, =1{1 sample} other{{count} samples}}"',
                      '"{sampleCount, plural, =1{1 sample} other{{sampleCount} samples}}"')
            f.replace('app-texts.md', '- Placeholder {count}:', '- Placeholder {sampleCount}:')
            self.assertEqual(f.generate('app-texts.md'), before)
            # The same name in "## Texts" is refused, as before.
            f.replace('app-texts.md', '"Sample text with {limit} inside"', '"Sample text with {sampleLimit} inside"')
            f.replace('app-texts.md', '- Placeholder {limit}:', '- Placeholder {sampleLimit}:')
            with self.assertRaises(gen.Refused) as e:
                f.generate('app-texts.md')
            self.assertIn('the placeholder {sampleLimit}', e.exception.message())

    def test_the_real_sheet_carries_its_part_texts_only_and_no_key_line_changes_its_file(self):
        p = ROOT / 'docs/content/app-texts.md'
        s = sheet.Sheet(p, ROOT).check()
        text = gen.generate(p, ROOT)
        self.assertEqual([t['id'] for t in json.loads(text)['texts']], [f'app-texts.{b.ident}' for b in s.texts('txpart')])
        self.assertFalse({f'app-texts.{b.ident}' for b in s.texts('itpart')} & {t['id'] for t in json.loads(text)['texts']})
        # The real sheet without its Key lines in "## Texts" gives the same bytes: the file generated before they were
        # written (decision D115 (c): "app-texts.json stays byte for byte").
        keys = [b for b in s.texts('txpart') if b.one('Key')]
        self.assertTrue(keys)
        with tempfile.TemporaryDirectory() as d:
            copy = pathlib.Path(d) / 'app-texts.md'
            lines = p.read_text(encoding='utf-8').split('\n')
            drop = {b.one('Key').n for b in keys}
            copy.write_text('\n'.join(l for n, l in enumerate(lines, 1) if n not in drop), encoding='utf-8')
            self.assertEqual(gen.generate(copy, ROOT), text)


class RealSheets(unittest.TestCase):
    """The sheets of docs/content: what no answer of Arnaud changes."""

    def test_every_real_sheet(self):
        sheets = gen.sheets_of(ROOT / 'docs/content')
        self.assertTrue(sheets)
        for p in sheets:
            with self.subTest(sheet=p.name):
                text = gen.generate(p, ROOT)
                data = json.loads(text)
                # The bytes written are the canonical text of what they hold.
                self.assertEqual(text, gen.canonical_text(data))
                sealed = '\n## Validation\n' in p.read_text(encoding='utf-8')
                self.assertEqual(data['sheet']['state'], 'sealed' if sealed else 'draft')
                self.assertEqual(data['sheet']['file'], p.name)
                # An undecided value is the marker of the format, never a value.
                self.assertFalse([s for s in strings(data) if re.search(r'\? \(Q\d+\)', s)])
                s = sheet.Sheet(p, ROOT).check()
                named = named_questions(data)
                m = data['model']['id'] if data['kind'] == 'model' else {'cellTypes': 'cell-types',
                                                                         'appTexts': 'app-texts'}[data['kind']]
                self.assertTrue(named <= {f'{m}.{b.ident}' for b in s.by_type.get('question', [])})
                # Check of the generated files, finding 2: in the three files, every question that a carried line
                # leaves open is named.
                self.assertEqual(open_questions(s, m) - named, set())

    def test_the_origins_of_a_general_rule(self):
        """Check of the generated files, finding 1: every origin of the Value and of the Kind of a general rule
        of the real cell types sheet is a source of the rule ("minimum" of GR2 has only ANSWER P30)."""
        p = ROOT / 'docs/content/cell-types.md'
        s = sheet.Sheet(p, ROOT).check()
        rules = {r['id']: r for r in json.loads(gen.generate(p, ROOT))['generalRules']}
        seen = 0
        for b in s.by_type.get('grule', []):
            got = rules[f'cell-types.{b.ident}'].get('sources', [])
            for key in ('Value', 'Kind'):
                for o in s.origins(b.one(key)) if b.one(key) else []:
                    want = ({'kind': 'requirements', 'reference': o.value[len('REQ "'):-1]} if o.value.startswith('REQ ')
                            else {'kind': 'arnaud', 'reference': o.value[len('ANSWER '):]} if o.value.startswith('ANSWER ')
                            else {'kind': 'proposed'} if o.value == 'PROPOSED' else None)
                    self.assertIsNotNone(want, o.value)
                    self.assertIn(want, got, f'{b.ident} {key}: {o.value}')
                    seen += 1
        self.assertGreater(seen, 0)
        self.assertIn({'kind': 'arnaud', 'reference': 'P30'}, rules['cell-types.GR2']['sources'])


# The blocks of each kind of sheet whose lines a file carries (checklist-format.md, "Sheet key, where it goes").
CARRIED_BLOCKS = ('source', 'model', 'option', 'battery', 'worksheet', 'column', 'list', 'section', 'row', 'nblock',
                  'celltype', 'level', 'wd', 'part', 'grule', 'text')


def open_questions(s, m):
    """The questions that a line of a sheet carried in a file leaves open: a "? (Qn)" outside the quoted strings
    of a line that is not free text, and a Questions line."""
    out = set()
    for b in s.blocks:
        # A Text block of "## Interface texts" is not carried (decision D115 (c) (1)).
        if b.btype not in CARRIED_BLOCKS or s.interface(b):
            continue
        for l in s.all_lines(b):
            if l.key in sheet.FREE or l.key in ('History', 'Printed'): continue
            if b.btype == 'text' and l.key == 'Shown': continue   # free text in a Text block
            out.update(f'{m}.Q{n}' for n in re.findall(r'\? \(Q(\d+)\)', sheet.outside(l.value)))
            if l.key == 'Questions': out.update(f'{m}.{x}' for x in re.findall(r'Q\d+', l.value))
    return out


class Refusals(unittest.TestCase):
    """What the decoder refuses and no check of the sheets refuses: the generator stops with the sheet, the
    line and the reason, and writes nothing. Each case was decoded by the Dart decoder, which refused it."""

    def refused(self, f, name, line, words):
        with self.assertRaises(gen.Refused) as e:
            f.generate(name)
        msg = e.exception.message()
        self.assertIn(f'{f.path / name}:{line}: refused: ', msg)
        self.assertIn(words, msg)
        return msg

    def case(self, name, a, b, words):
        with Folder() as f:
            line = f.replace(name, a, b)
            return self.refused(f, name, line, words)

    def test_the_sample_unit_as_it_stands(self):
        with Folder(workable_unit=False) as f:
            msg = self.refused(f, 'sample-unit.md', f.line_of('sample-unit.md', '- Shown: 1 decimals, rounded'),
                               '"Shown" on a part filled by the diver')
            self.assertIn(f'{f.path / "sample-unit.md"}:{f.line_of("sample-unit.md", "## Worksheet W3")}: refused: '
                          'the worksheet W3 has no column', msg)
            out = io.StringIO()
            self.assertEqual(gen.generate_folder(f.path, f.path / 'out', ROOT, QUESTIONS, out=out), 1)
            self.assertFalse((f.path / 'out/sample-unit.json').exists())

    def test_shown_on_a_part_filled_by_the_diver(self):
        self.case('cell-types.md', '- Arnaud:\n\n### Part WP2',
                  '- Shown: 1 decimals, cut\n  - Origin: PROPOSED\n- Arnaud:\n\n### Part WP2',
                  '"Shown" on a part')

    def by_check(self, name, a, b, part):
        """A sheet that "sheet.py check" refuses for one part, at the line changed: nothing is written."""
        with Folder() as f:
            line = f.replace(name, a, b)
            msg = self.refused(f, name, 1, '"sheet.py check" refuses the sheet')
            self.assertIn(f'{f.path / name}:{line}: check {part}', msg)
            return msg

    def test_limit_in_another_unit(self):
        # Decision D47 (12): check 29 (limit-unit) of sheet.py refuses it, before the generator reads the sheet.
        self.by_check('sample-unit.md', 'Limit V2: warning when above 7 bar', 'Limit V2: warning when above 7 mV', '29.limit-unit')
        self.by_check('cell-types.md', '- Limit: critical when below 41 %', '- Limit: critical when below 41 mV', '29.limit-unit')
        msg = self.by_check('sample-unit.md', '- Limit V6: none', '- Limit V6: info when below 7 mV\n  - Origin: PROPOSED',
                            '29.limit-unit')
        self.assertIn('a limit in mV of V6, which holds a number without unit', msg)

    def test_limit_with_a_number_on_a_value_without_number(self):
        # Check 29 (number-limit) of sheet.py refuses these first (decision D50 (a)). Decision D29: the generator
        # refuses them too, so here checks 1 to 28 only run and the generator refuses each by itself.
        for at, line, words in (('- Limit V6: none', '- Limit V6: info when below 7 ? (Q4)\n  - Origin: PROPOSED', 'date'),
                                ('- Limit V12: ? (Q6)', '- Limit V12: info when below 7 ? (Q6)\n  - Origin: PROPOSED',
                                 'hours and minutes'),
                                ('- Limit V13: none', '- Limit V13: warning when above 7 months\n  - Origin: PROPOSED',
                                 'cell age from installation')):
            with self.subTest(words), Folder() as f:
                n = f.replace('sample-unit.md', at, line)
                g = gen.Generator(f.path / 'sample-unit.md', ROOT, QUESTIONS)
                g.s.check = lambda g=g: sheet.Sheet.check(g.s, upto=28)
                with self.assertRaises(gen.Refused) as e:
                    g.generate()
                self.assertIn(f':{n}: refused: a limit with a number on a value of type {words}', e.exception.message())
            with self.subTest(words + ', the whole check'), Folder() as f:
                n = f.replace('sample-unit.md', at, line)
                msg = self.refused(f, 'sample-unit.md', 1, '"sheet.py check" refuses the sheet')
                self.assertIn(f':{n}: check 29.number-limit [', msg)

    def test_zero(self):
        self.case('sample-unit.md', '- Duration: 11 min, minimum', '- Duration: 0 min, minimum', 'the duration is zero')
        self.case('cell-types.md', 'Formula: WP1 divided by 7', 'Formula: WP1 divided by 0', 'the divisor of the formula is zero')
        self.case('sample-unit.md', 'Formula: C3 divided by 7', 'Formula: C3 divided by 0', 'the divisor of the formula is zero')

    def test_numbers_too_long_or_too_large(self):
        self.case('sample-unit.md', 'warning when above 7 bar', 'warning when above 1' + '2' * 40 + ' bar',
                  'has more than 40 characters')
        self.case('sample-unit.md', 'warning when above 7 bar', 'warning when above 99999999999999999999 bar',
                  'do not fit a 64-bit integer')
        self.case('sample-unit.md', '- Version: 2', '- Version: 99999999999999999999', 'the version: the whole number')
        self.case('cell-types.md', 'Shown: 1 decimals, rounded', 'Shown: 99999999999999999999 decimals, rounded',
                  'the number of decimals: the whole number')

    def test_a_long_number_that_fits_is_written(self):
        with Folder() as f:
            f.replace('sample-unit.md', 'warning when above 7 bar', 'warning when above 0.' + '0' * 37 + '1 bar')
            self.assertEqual(find(f.json('sample-unit.md'), f'{P}.V2')['limits'][0]['number'], '0.' + '0' * 37 + '1')

    def test_cells(self):
        self.case('sample-unit.md', '- Cells allowed: 7, 11', '- Cells allowed: 7, 0', 'a number of cells below 1')
        self.case('sample-unit.md', '- Cells allowed: 7, 11', '- Cells allowed: 7, 7', 'a number of cells given twice')
        self.case('sample-unit.md', '{V5.2}', '{V5.12}', 'beyond the largest number of cells allowed (11)')
        self.case('sample-unit.md', '{V5.2}', '{V5.0}', 'the cells are counted from 1')

    def test_identifiers_and_names(self):
        self.case('sample-unit.md', '- Id: sample-unit', '- Id: cell-types', 'the identifier of another file')
        with Folder() as f:
            shutil.copy(f.path / 'sample-unit.md', f.path / 'Sample_unit.md')
            self.refused(f, 'Sample_unit.md', 1, 'the name of a sheet is small letters')

    def test_texts_that_the_decoder_refuses(self):
        self.case('sample-unit.md', '- Name: "Sample option"', '- Name: " "', 'the name: it shows nothing')
        self.case('cell-types.md', '- What: a sample number, invented for the tests', '- What: a sample\x07number',
                  'it holds a control character (U+0007)')
        self.case('cell-types.md', '- What: a sample number, invented for the tests', '- What: a ‮ sample',
                  'overrides the direction')
        self.case('app-texts.md', '- Placeholder {limit}: a sample value, invented for the tests',
                  '- Placeholder {limit}: ​', 'it shows nothing')

    def test_placeholder_names(self):
        with Folder() as f:
            f.edit('app-texts.md', lambda t: t.replace('{limit}', '{Limit}'))
            self.refused(f, 'app-texts.md', f.line_of('app-texts.md', '- Placeholder {Limit}'),
                         'the placeholder {Limit}: a name of small letters')

    def test_what_a_part_holds(self):
        # Decision D47 (18): what a part holds is a list of its own, the types of the format; check 4 refuses another.
        self.by_check('cell-types.md', 'Holds: number, mV, required', 'Holds: choice, none, required', '4.grammar')
        self.by_check('cell-types.md', 'Holds: number, mV, required', 'Holds: battery B1, V, required', '4.grammar')
        self.case('cell-types.md', '- Holds: number, mV\n- Formula: WP1', '- Holds: number, mV, required\n- Formula: WP1',
                  '"required" on a part filled by the application')
        self.case('cell-types.md', 'Holds: number, mV, required', 'Holds: number, mV',
                  'a part filled by the diver says whether it is required')
        with Folder() as f:
            line = f.replace('sample-unit.md', '- Content: "Alpha"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n',
                             '- Content: "Alpha"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n- Holds: number, mV\n')
            self.refused(f, 'sample-unit.md', line + 2, '"Holds" on a part that the form prints')

    def test_default_durations(self):
        for value in ('17 mV', 'warning', '0 min', '17'):
            self.case('cell-types.md', '- Value: 17 min', f'- Value: {value}', 'a default duration is a number above zero')

    def test_a_worksheet_or_a_definition_without_its_columns_or_parts(self):
        with Folder() as f:
            f.replace('cell-types.md', 'CT3 LV5 WD1 WP5', 'CT3 LV5 WD2 WP5')
            line = f.replace('cell-types.md', '\n## General rules\n',
                             '\n## Worksheet definition WD2\n- What: empty, invented\n- Arnaud:\n\n## General rules\n') + 1
            self.refused(f, 'cell-types.md', line, 'the worksheet definition WD2 has no part')

    def test_hardware_on_a_limit_that_judges_no_value(self):
        with Folder() as f:
            line = f.replace('sample-unit.md', '- Printed limit: OTHER S1.2 "Sample A"\n- Limit: none\n',
                             '- Printed limit: OTHER S1.2 "Sample A"\n- Limit: none\n  - Hardware: O1\n') + 1
            self.refused(f, 'sample-unit.md', line, 'a hardware condition on a limit that judges no value')

    def test_a_sheet_that_check_refuses(self):
        with Folder() as f:
            f.replace('sample-unit.md', '- Cells by default: 7', '- Cells by default: 3')
            msg = self.refused(f, 'sample-unit.md', 1, '"sheet.py check" refuses the sheet')
            self.assertIn('check 35.cells-default', msg)

    def test_nothing_is_written_for_a_refused_sheet(self):
        with Folder(workable_unit=False) as f:
            out = f.path / 'out.json'
            r = subprocess.run([sys.executable, '-I', '-B', str(GENERATOR), 'sheet', str(f.path / 'sample-unit.md'),
                                str(out), '--questions', str(QUESTIONS)], cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 1)
            self.assertIn('refused', r.stdout)
            self.assertFalse(out.exists())


class Undecided(unittest.TestCase):
    """What the format has no place for is undecided as a whole, never guessed."""

    def test_a_formula_with_one_part_undecided(self):
        with Folder() as f:
            f.replace('cell-types.md', 'Formula: WP2 divided by WP1', 'Formula: ? (Q2) divided by WP1')
            self.assertEqual(f.json('cell-types.md')['worksheetDefinitions'][0]['parts'][3]['formula'], und(2, 'cell-types'))

    def test_a_tolerance_with_one_unit_undecided(self):
        with Folder() as f:
            f.replace('sample-unit.md', 'Limit V2: warning when above 7 bar', 'Limit V2: warning when more than 7 ? (Q2) from 9 bar')
            lim = find(f.json('sample-unit.md'), f'{P}.V2')['limits'][0]
            self.assertEqual((lim['centre'], lim['distance'], lim['distanceRaises'], lim['unit']), ('9', '7', False, und(2)))

    def test_questions_named_twice(self):
        with Folder() as f:
            f.replace('sample-unit.md', '- Questions: Q11, Q1', '- Questions: Q11, Q1, Q1')
            self.assertEqual(f.json('sample-unit.md')['model']['questions'], [f'{P}.Q1', f'{P}.Q8', f'{P}.Q11'])


class Sealed(unittest.TestCase):
    def sealed(self, f):
        out = io.StringIO()
        self.assertEqual(sheet.seal(f.path / 'sample-sealable.md', DATE, WORDS, root=ROOT, out=out, questions=QUESTIONS,
                                    today=TODAY), 0, out.getvalue())

    def test_a_sealed_sheet_gives_a_sealed_file(self):
        with Folder() as f:
            self.sealed(f)
            data = f.json('sample-sealable.md')
            body = (f.path / 'sample-sealable.md').read_bytes()
            fp = 'sha256:' + hashlib.sha256(body[:body.index(b'\n## Validation\n') + 1]).hexdigest()
            self.assertEqual(data['sheet'], {'file': 'sample-sealable.md', 'state': 'sealed', 'fingerprint': fp,
                                             'validatedOn': DATE})
            self.assertEqual(f.json('sample-sealable.md'), data)
            self.assertEqual(f.generate('sample-sealable.md', sealed_only=True), f.generate('sample-sealable.md'))

    def test_sealed_only_refuses_a_draft(self):
        with Folder() as f:
            with self.assertRaises(gen.Refused) as e:
                f.generate('sample-sealable.md', sealed_only=True)
            self.assertIn('the sheet is a draft, and --sealed-only refuses drafts', e.exception.message())
            out = io.StringIO()
            self.assertEqual(gen.generate_folder(f.path, f.path / 'out', ROOT, QUESTIONS, sealed_only=True, out=out), 1)
            self.assertEqual(list((f.path / 'out').iterdir()), [])
            self.sealed(f)
            self.assertIn('"state": "sealed"', f.generate('sample-sealable.md', sealed_only=True))

    def test_sealed_only_on_the_command_line(self):
        with Folder() as f:
            def run(*args):
                return subprocess.run([sys.executable, '-I', '-B', str(GENERATOR), *args, '--questions', str(QUESTIONS)],
                                      cwd=ROOT, capture_output=True, text=True)
            out = f.path / 'small.json'
            r = run('sheet', str(f.path / 'sample-sealable.md'), str(out), '--sealed-only')
            self.assertEqual(r.returncode, 1)
            self.assertIn('--sealed-only refuses drafts', r.stdout)
            self.assertFalse(out.exists())
            r = run('folder', str(f.path), str(f.path / 'o'), '--sealed-only')
            self.assertEqual((r.returncode, list((f.path / 'o').iterdir())), (1, []))
            self.sealed(f)
            r = run('sheet', str(f.path / 'sample-sealable.md'), str(out), '--sealed-only')
            self.assertEqual(r.returncode, 0, r.stdout)
            self.assertEqual(json.loads(out.read_text(encoding='utf-8'))['sheet']['state'], 'sealed')

    def test_an_unsealed_sheet_is_a_draft_again(self):
        with Folder() as f:
            self.sealed(f)
            self.assertEqual(sheet.unseal(f.path / 'sample-sealable.md', out=io.StringIO()), 0)
            self.assertEqual(f.json('sample-sealable.md')['sheet'], {'file': 'sample-sealable.md', 'state': 'draft'})

    def test_check_seal(self):
        """Checks 38 and 39 of sheet.py refuse these sheets first: the check is proven here on its own."""
        with Folder() as f:
            self.sealed(f)
            s = sheet.Sheet(f.path / 'sample-sealable.md', ROOT, QUESTIONS).check()
            v = s.validation
            good = (v.val('Validated by Arnaud on'), v.val('Fingerprint'))
            lines = s.validation_lines()
            self.assertEqual(gen.check_seal(s.data, good, lines, s.name), [])
            changed = s.data.replace(b'Small sample step', b'Small sample stop')
            self.assertIn('the fingerprint of the sheet as it stands is', gen.check_seal(changed, good, lines, s.name)[0][1])
            other = 'sha256:' + '0' * 64
            msgs = ' '.join(m for _, m in gen.check_seal(s.data, (good[0], other), lines, s.name))
            self.assertIn(f'is not that of the last line of {s.name}', msgs)
            msgs = ' '.join(m for _, m in gen.check_seal(s.data, ('2026-12-04', good[1]), lines, s.name))
            self.assertIn('the date 2026-12-04 is not that of the last line', msgs)
            self.assertIn('has no line for', gen.check_seal(s.data, good, [], s.name)[0][1])
            self.assertIn('does not have its form', gen.check_seal(s.data, good, [('- x', None)], s.name)[0][1])
            unsealed = s.data[:s.data.index(b'\n## Validation\n') + 1]
            self.assertIn('as it stands is None', gen.check_seal(unsealed, good, lines, s.name)[0][1])

    def test_check_versions(self):
        """Check 39 of sheet.py compares the sheet with its line; this compares the file that is written."""
        model = {'kind': 'model', 'lists': [{'id': 'm.L1', 'version': 2}, {'id': 'm.L3', 'version': 1}]}
        self.assertEqual(gen.check_versions(model, 'L1=2 L3=1', 'm.md'), [])
        self.assertIn('the versions of the file (L1=2 L3=1) are not those', gen.check_versions(model, 'L1=1 L3=1', 'm.md')[0][1])
        self.assertTrue(gen.check_versions(model, 'L1=2', 'm.md'))
        texts = {'kind': 'appTexts', 'version': 3}
        self.assertEqual(gen.check_versions(texts, 'sheet=3', 'app-texts.md'), [])
        self.assertTrue(gen.check_versions(texts, 'sheet=2', 'app-texts.md'))

    def test_the_seal_is_checked_when_a_file_is_written(self):
        """Check 39 of sheet.py refuses this sheet first: the generator runs here with checks 1 to 37 only."""
        with Folder() as f:
            self.sealed(f)
            v = f.path / 'VALIDATIONS.md'
            v.write_text(re.sub('sha256:[0-9a-f]{64}', 'sha256:' + '0' * 64, v.read_text(encoding='utf-8')),
                         encoding='utf-8')
            g = gen.Generator(f.path / 'sample-sealable.md', ROOT, QUESTIONS)
            g.s.check = lambda: sheet.Sheet.check(g.s, upto=37)
            with self.assertRaises(gen.Refused) as e:
                g.generate()
            self.assertIn('is not that of the last line of sample-sealable.md in VALIDATIONS.md', e.exception.message())

    def test_versions_are_checked_when_a_file_is_written(self):
        with Folder() as f:
            self.sealed(f)
            g = gen.Generator(f.path / 'sample-sealable.md', ROOT, QUESTIONS)
            g.model_file = lambda: {**gen.Generator.model_file(g), 'lists': [{'id': 'small-sample.L1', 'version': 9}]}
            with self.assertRaises(gen.Refused) as e:
                g.generate()
            self.assertIn('the versions of the file (L1=9)', e.exception.message())


class FolderMode(unittest.TestCase):
    def test_one_file_per_sheet_and_the_stale_ones_removed(self):
        with Folder() as f:
            out = f.path / 'out'
            out.mkdir()
            (out / 'removed-sheet.json').write_text('{}', encoding='utf-8')
            (out / 'kept.txt').write_text('', encoding='utf-8')
            printed = io.StringIO()
            self.assertEqual(gen.generate_folder(f.path, out, ROOT, QUESTIONS, out=printed), 0, printed.getvalue())
            self.assertEqual(sorted(p.name for p in out.iterdir()),
                             ['app-texts.json', 'cell-types.json', 'kept.txt', 'sample-sealable.json', 'sample-unit.json'])
            self.assertEqual((out / 'app-texts.json').read_text(encoding='utf-8'), f.generate('app-texts.md'))

    def test_every_sheet_is_tried_after_one_is_refused(self):
        with Folder(workable_unit=False) as f:
            out, printed = f.path / 'out', io.StringIO()
            self.assertEqual(gen.generate_folder(f.path, out, ROOT, QUESTIONS, out=printed), 1)
            self.assertEqual(sorted(p.name for p in out.iterdir()), ['app-texts.json', 'cell-types.json', 'sample-sealable.json'])
            self.assertIn('sample-unit.md', printed.getvalue())

    def test_the_command_line(self):
        with Folder() as f:
            r = subprocess.run([sys.executable, '-I', '-B', str(GENERATOR), 'folder', str(f.path), str(f.path / 'o'),
                                '--questions', str(QUESTIONS)], cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            self.assertEqual(len(list((f.path / 'o').glob('*.json'))), 4)
            r = subprocess.run([sys.executable, '-I', '-B', str(GENERATOR), 'folder', str(f.path)],
                               cwd=ROOT, capture_output=True, text=True)
            self.assertNotEqual(r.returncode, 0)


class CorrectionRound(unittest.TestCase):
    """The findings of the reviews of M2, second wave, part a (docs/step-7/reviews/m2-wave-2a): the generator
    review (M1 to M4, S1, S3) and the check of the generated files (1, 2). The cases of M1, M3, M4, S1 and of
    the findings 1 and 2 fail on the generator as reviewed (b5ffa93); the cases of S3, of a plain "none" with
    Hardware and of one question named twice pin what it already did (each fails when its refusal is taken
    out of a copy of the generator)."""
    refused, case, by_check = Refusals.refused, Refusals.case, Refusals.by_check

    # ---------------------------------------------------------------- M1
    def test_m1_a_cell_written_with_a_leading_zero(self):
        self.case('sample-unit.md', '{V5.2}', '{V5.02}', 'writes its cell with a leading zero')

    def test_m1_a_cell_too_long_to_be_read(self):
        self.case('sample-unit.md', '{V5.2}', '{V5.' + '9' * 5000 + '}', 'the cells are counted from 1, and their number')

    # ---------------------------------------------------------------- M2
    def test_m2_a_plain_limit_none_with_hardware_gives_no_entry(self):
        """checklist-format.md, "What a sheet can say and the format cannot yet": a "Limit V<n>: none" that
        decides no printed limit gives no entry, and its hardware condition is not carried."""
        with Folder() as f:
            f.replace('sample-unit.md', '- Limit V3: none\n  - Origin: PROPOSED\n',
                      '- Limit V3: none\n  - Hardware: O1\n  - Origin: PROPOSED\n')
            self.assertNotIn('limits', find(f.json('sample-unit.md'), f'{P}.V3'))

    # ---------------------------------------------------------------- M3
    def test_m3_whole_numbers_of_any_length(self):
        self.case('sample-unit.md', '- Version: 2', '- Version: 1' + '0' * 5000, 'the version: the whole number 1000')
        self.case('sample-unit.md', '- Cells allowed: 7, 11', '- Cells allowed: 7, 1' + '0' * 5000,
                  'a number of cells: the whole number')
        self.case('cell-types.md', '- Version: 1', '- Version: 1' + '0' * 5000, 'the version: the whole number')

    def test_m3_the_command_line_never_ends_with_a_traceback(self):
        with Folder() as f:
            f.replace('cell-types.md', '- Version: 1', '- Version: 1' + '0' * 5000)
            for args in (['sheet', str(f.path / 'cell-types.md'), str(f.path / 'ct.json')],
                         ['folder', str(f.path), str(f.path / 'o')]):
                r = subprocess.run([sys.executable, '-I', '-B', str(GENERATOR), *args, '--questions', str(QUESTIONS)],
                                   cwd=ROOT, capture_output=True, text=True)
                self.assertEqual(r.returncode, 1, r.stdout + r.stderr)
                self.assertNotIn('Traceback', r.stderr)
                self.assertIn('cell-types.md:5: refused: the version: the whole number', r.stdout)
            self.assertEqual(sorted(x.name for x in (f.path / 'o').iterdir()),
                             ['app-texts.json', 'sample-sealable.json', 'sample-unit.json'])

    def test_m3_a_fault_of_the_generator_on_one_sheet(self):
        """Any error on one sheet: the sheet is named, every other sheet is still tried, the exit code says it."""
        def fault(self): raise RuntimeError('a fault planted by the test')
        with Folder() as f, mock_attr(gen.Generator, 'cell_types_file', fault):
            printed = io.StringIO()
            self.assertEqual(gen.generate_folder(f.path, f.path / 'out', ROOT, QUESTIONS, out=printed), 1)
            self.assertIn(f'{f.path / "cell-types.md"}: refused: the generator failed on this sheet (RuntimeError: '
                          'a fault planted by the test)', printed.getvalue())
            self.assertEqual(sorted(x.name for x in (f.path / 'out').iterdir()),
                             ['app-texts.json', 'sample-sealable.json', 'sample-unit.json'])
            printed = io.StringIO()
            with contextlib.redirect_stdout(printed):
                code = gen.main(['generate.py', 'sheet', str(f.path / 'cell-types.md'), str(f.path / 'ct.json'),
                                 '--questions', str(QUESTIONS)])
            self.assertEqual(code, 1)
            self.assertIn('refused: the generator failed on this sheet (RuntimeError', printed.getvalue())
            self.assertFalse((f.path / 'ct.json').exists())

    # ---------------------------------------------------------------- M4
    def test_m3_a_file_that_cannot_be_written(self):
        """The folder of the files holds a folder where one file goes: that sheet is named, the others written."""
        with Folder() as f:
            out = f.path / 'out'
            (out / 'cell-types.json').mkdir(parents=True)
            printed = io.StringIO()
            self.assertEqual(gen.generate_folder(f.path, out, ROOT, QUESTIONS, out=printed), 1)
            self.assertIn(f'{f.path / "cell-types.md"}: refused: the generator failed on this sheet (IsADirectoryError',
                          printed.getvalue())
            self.assertTrue((out / 'sample-unit.json').is_file())
            r = subprocess.run([sys.executable, '-I', '-B', str(GENERATOR), 'sheet', str(f.path / 'app-texts.md'),
                                str(out / 'cell-types.json'), '--questions', str(QUESTIONS)], cwd=ROOT,
                               capture_output=True, text=True)
            self.assertEqual(r.returncode, 1)
            self.assertNotIn('Traceback', r.stderr)
            self.assertIn('refused: the generator failed on this sheet (IsADirectoryError', r.stdout)
            printed = io.StringIO()
            (f.path / 'a-file').write_text('', encoding='utf-8')
            self.assertEqual(gen.generate_folder(f.path, f.path / 'a-file' / 'out', ROOT, QUESTIONS, out=printed), 1)
            self.assertIn('the folder of the files cannot be prepared', printed.getvalue())

    def test_m4_the_patterns_are_those_of_sheet_py(self):
        for mine, theirs in ((gen.LIMIT_RE, sheet.LIMIT), (gen.ROW_RULE_RE, sheet.rule_re(r'V\d+')),
                             (gen.COLUMN_RULE_RE, sheet.rule_re(r'C\d+')), (gen.DURATION_RE, sheet.DURATION),
                             (gen.VALUE_RE, sheet.VALUE), (gen.HOLDS_RE, sheet.HOLDS), (gen.SHOWN_RE, sheet.SHOWN),
                             (gen.GRULE_RE, sheet.GRULE_VALUE), (gen.FORMULA_RE['WP'], sheet.formula_re(r'WP\d+')),
                             (gen.FORMULA_RE['C'], sheet.formula_re(r'C\d+'))):
            self.assertEqual(mine.pattern, theirs)
        self.assertIs(gen.PLACEHOLDER_RE, sheet.PLACEHOLDER)
        self.assertIs(gen.PLACEHOLDER_FORM, sheet.PLACEHOLDER_FORM)
        # The other names of generate.py that could hold a grammar of their own: none is left.
        for name in ('NUM', 'UNIT', 'LEVEL', 'WORD', 'ROLE', 'TYPE', 'QM'):
            self.assertFalse(hasattr(gen, name), name)
        # No pattern written in generate.py reads a "? (Qn)" or a form of a line: only sheet.py's.
        source = GENERATOR.read_text(encoding='utf-8')
        self.assertNotIn(r'\? \(Q', source)

    def test_m4_sheet_py_checks_a_line_with_the_same_patterns(self):
        grammar = inspect.getsource(sheet.Sheet.grammar)
        for used in ("q(LIMIT + '|none')", "q(LIMIT + r'|WP\\d+')", 'q(VALUE)', 'q(HOLDS)', '{DURATION}',
                     "q(rule_re(r'V\\d+'))", "q(rule_re(r'C\\d+'))", 'GRULE_VALUE', '= SHOWN',
                     'q(formula_re(ident))'):
            self.assertIn(used, grammar)
        self.assertIn('PLACEHOLDER_FORM.fullmatch(ph)', inspect.getsource(sheet.Sheet.check_18))

    def test_m4_every_line_of_every_sheet_is_read_by_the_pattern_of_its_key(self):
        patterns = {('row', 'Limit V'): gen.LIMIT_RE, ('column', 'Limit'): gen.LIMIT_RE, ('part', 'Limit'): gen.LIMIT_RE,
                    ('level', 'Limit'): gen.LIMIT_RE, ('row', 'Rule'): gen.ROW_RULE_RE,
                    ('worksheet', 'Rule'): gen.COLUMN_RULE_RE, ('row', 'Duration'): gen.DURATION_RE,
                    ('row', 'Value V'): gen.VALUE_RE, ('part', 'Holds'): gen.HOLDS_RE, ('column', 'Holds'): gen.HOLDS_RE,
                    ('part', 'Shown'): gen.SHOWN_RE, ('column', 'Shown'): gen.SHOWN_RE, ('grule', 'Value'): gen.GRULE_RE,
                    ('part', 'Formula'): gen.FORMULA_RE['WP'], ('column', 'Formula'): gen.FORMULA_RE['C']}
        read = 0
        sheets = [FIX / n for n in NAMES] + gen.sheets_of(ROOT / 'docs/content')
        for p in sheets:
            s = sheet.Sheet(p, ROOT, QUESTIONS).check()
            for b in s.blocks:
                for l in b.lines:
                    rx = patterns.get((b.btype, l.key))
                    if rx is None or l.value == 'none' or sheet.is_qm(l.value) or re.fullmatch(r'WP\d+', l.value):
                        continue
                    self.assertIsNotNone(rx.fullmatch(l.value), f'{p.name}:{l.n}: {l.value}')
                    read += 1
        self.assertGreater(read, 50)

    def test_m4_a_line_the_pattern_does_not_read_is_refused_never_a_crash(self):
        with Folder() as f:
            g = gen.Generator(f.path / 'sample-unit.md', ROOT, QUESTIONS)
            line = g.s.check().by_type['row'][0].one('Kind')
            self.assertIsNone(g.match(gen.LIMIT_RE, line))
            self.assertEqual(g.problems, [(line.n, '"Kind" does not have the grammar of tools/content/sheet.py: the '
                                                  'generator cannot read it')])

    # ---------------------------------------------------------------- S1
    def test_s1_two_questions_in_one_formula(self):
        with Folder() as f:
            f.replace('cell-types.md', '- About: CT2, CT3, LV3, LV4, LV5\n', '- About: CT2, CT3, LV3, LV4, LV5, WP4\n')
            line = f.replace('cell-types.md', 'Formula: WP2 divided by WP1', 'Formula: ? (Q1) divided by ? (Q2)')
            self.refused(f, 'cell-types.md', line, 'the formula waits for two different questions (? (Q1) and ? (Q2))')

    def test_s1_two_questions_in_the_unit_of_one_tolerance(self):
        with Folder() as f:
            about = (f.path / 'sample-unit.md').read_text(encoding='utf-8').split('### Q5\n- About: ', 1)[1].split('\n', 1)[0]
            f.replace('sample-unit.md', f'### Q5\n- About: {about}\n', f'### Q5\n- About: {about}, R7\n')
            line = f.replace('sample-unit.md', 'Limit V2: warning when above 7 bar',
                             'Limit V2: warning when more than 7 ? (Q2) from 9 ? (Q5)')
            self.refused(f, 'sample-unit.md', line,
                         'the two units of the tolerance wait for two different questions (? (Q2) and ? (Q5))')

    def test_s1_one_question_twice_is_one_question(self):
        with Folder() as f:
            f.replace('cell-types.md', 'Formula: WP2 divided by WP1', 'Formula: ? (Q2) divided by ? (Q2)')
            self.assertEqual(f.json('cell-types.md')['worksheetDefinitions'][0]['parts'][3]['formula'], und(2, 'cell-types'))
            f.replace('sample-unit.md', 'Limit V2: warning when above 7 bar', 'Limit V2: warning when more than 7 ? (Q2) from 9 ? (Q2)')
            self.assertEqual(find(f.json('sample-unit.md'), f'{P}.V2')['limits'][0]['unit'], und(2))

    # ---------------------------------------------------------------- S3
    def test_s3_shown_on_a_printed_column(self):
        with Folder() as f:
            line = f.replace('sample-unit.md', '- Content: "Alpha"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n',
                             '- Content: "Alpha"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n'
                             '- Shown: 1 decimals, cut\n  - Origin: PROPOSED\n')
            self.refused(f, 'sample-unit.md', line + 2, '"Shown" on a part that the form prints')

    def test_s3_a_number_of_cells_beyond_a_64_bit_integer(self):
        self.case('sample-unit.md', '- Cells allowed: 7, 11', '- Cells allowed: 7, 99999999999999999999',
                  'a number of cells: the whole number 99999999999999999999 does not fit a 64-bit integer')

    def test_s3_the_model_identifier_of_the_texts_file(self):
        self.case('sample-unit.md', '- Id: sample-unit', '- Id: app-texts', 'the identifier of another file')

    def test_s3_a_column_limit_in_another_unit(self):
        Refusals.by_check(self, 'sample-unit.md', '- Limit: info when below 7 mV\n  - Origin: PROPOSED\n- Printed limit',
                          '- Limit: info when below 7 bar\n  - Origin: PROPOSED\n- Printed limit', '29.limit-unit')
        # Decision D47 (12): a limit of a column that shows a part, in another unit than that part of cell-types.md.
        Refusals.by_check(self, 'sample-unit.md', 'or above 23 mV', 'or above 23 bar', '29.limit-unit')

    def test_the_unit_of_a_column_that_shows_a_part_is_compared_by_the_generator_too(self):
        """Decision D29: the generator never writes a file the decoder refuses, also if sheet.py did not refuse it:
        here checks 1 to 28 only run, and the generator refuses the unit of the column C1 against WP1 itself."""
        with Folder() as f:
            line = f.replace('sample-unit.md', 'or above 23 mV', 'or above 23 bar')
            g = gen.Generator(f.path / 'sample-unit.md', ROOT, QUESTIONS)
            g.s.check = lambda: sheet.Sheet.check(g.s, upto=28)
            with self.assertRaises(gen.Refused) as e:
                g.generate()
            self.assertIn(f':{line}: refused: a limit in bar of something in mV', e.exception.message())

    def test_the_limits_of_a_column_without_cell_types(self):
        """Without cell-types.md the unit of a column that shows a part, and who fills that part, are "not checked"
        by sheet.py, and the generator cannot read them either: it refuses the limit in place of writing a file
        that the decoder may refuse (decisions D29 and D50 (a); review-sheets.md, S3)."""
        with Folder() as f:
            (f.path / 'cell-types.md').unlink()
            line = f.line_of('sample-unit.md', '- Limit: warning when at ? (Q13) or above 23 mV')
            self.refused(f, 'sample-unit.md', line, 'a limit of the column C1 on WP1, which cell-types.md holds, and '
                                                    'there is no cell-types.md beside the sheet')
            self.assertFalse((f.path / 'out/sample-unit.json').exists())

    def test_a_column_that_shows_a_part_without_limits_is_written_without_cell_types(self):
        """The refusal above is about the limits only: a column that shows a part and has no limit of its own is
        written as before."""
        with Folder() as f:
            (f.path / 'cell-types.md').unlink()
            f.replace('sample-unit.md', '- Limit: warning when at ? (Q13) or above 23 mV\n  - Origin: PROPOSED\n'
                                        '- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: none\n  - Origin: PROPOSED\n', '')
            c1 = find(f.json('sample-unit.md'), f'{P}.C1')
            self.assertNotIn('limits', c1)
            self.assertEqual(c1['part'], 'cell-types.WP1')

    def test_s3_strings_of_printed_words_and_of_references(self):
        """Printed words resolve in the transcription of their source, which a test cannot change: the address
        that the generator reads is given a refused character here. The page of a Quote block is free text,
        and becomes the reference of a MANUAL origin."""
        with Folder() as f:
            f.replace('sample-unit.md', '- Page: sample page two, invented for the tests', '- Page: sample page two, \u202e invented')
            self.refused(f, 'sample-unit.md', f.line_of('sample-unit.md', '  - Origin: MANUAL M2'),
                         'the reference of an origin: it holds a character that overrides the direction')
        # Each refusal is looked for on its own line: a limit of a value, a limit of a column, a rule of a
        # worksheet, a printed duration.
        for at, words in (('- Limit V2: warning when above 7 bar', 'the printed words'),
                          ('- Limit: info when below 7 mV', 'the printed words'),
                          ('- Rule: warning when C3 at or above C4', 'the printed words'),
                          ('- Printed duration: SAMPLE S1.2 "sample wait 11"', 'the printed duration')):
            with Folder() as f:
                g = gen.Generator(f.path / 'sample-unit.md', ROOT, QUESTIONS)
                address, check = g.s.address, g.s.check

                def checked_then_changed():
                    # The sheet is checked as it is; then the words the generator reads get a refused character.
                    result = check()
                    g.s.address = lambda v: {**address(v), 'text': address(v)['text'] + '\u202e'} \
                        if address(v) and address(v)['text'] else address(v)
                    return result
                g.s.check = checked_then_changed
                with self.assertRaises(gen.Refused) as e:
                    g.generate()
                self.assertIn(f'{f.path / "sample-unit.md"}:{f.line_of("sample-unit.md", at)}: refused: {words}: it holds a '
                              'character that overrides the direction', e.exception.message(), at)

    # ---------------------------------------------------------------- the generated files, 1 and 2
    def test_files_1_the_origins_of_the_kind_of_a_general_rule(self):
        with Folder() as f:
            f.replace('cell-types.md', '- Kind: minimum\n  - Origin: PROPOSED\n', '- Kind: minimum\n  - Origin: ANSWER P30\n')
            rules = f.json('cell-types.md')['generalRules']
            self.assertEqual(rules[1]['sources'], [{'kind': 'proposed'}, {'kind': 'arnaud', 'reference': 'P30'}])
            # GR1: the Value and the Kind both say PROPOSED: one source.
            self.assertEqual(rules[0]['sources'], SRC)

    def test_files_1_a_decided_kind_of_an_undecided_value(self):
        with Folder() as f:
            f.replace('cell-types.md', '- Value: 17 min\n  - Origin: PROPOSED\n', '- Value: ? (Q2)\n')
            f.replace('cell-types.md', '- About: WP3, WP4, WP5, GR5\n', '- About: WP3, WP4, WP5, GR5, GR1\n')
            rule = f.json('cell-types.md')['generalRules'][0]
            self.assertEqual((rule['value'], rule['kind'], rule['sources']), (und(2, 'cell-types'), 'maximum', SRC))

    def test_files_2_the_questions_of_every_block_of_the_cell_types_and_texts_sheets(self):
        C, A = 'cell-types', 'app-texts'
        with Folder() as f:
            for block, end in (('### Cell type CT3', '- Kind: ? (Q1)\n'), ('## Worksheet definition WD1', '- Shows: TX1\n'),
                               ('### Part WP1', '- Holds: number, mV, required\n'),
                               ('### General rule GR3', '- Value: warning\n  - Origin: PROPOSED\n')):
                f.edit('cell-types.md', lambda t, b=block, e=end: t.replace(b + t.split(b, 1)[1].split(e, 1)[0] + e,
                                                                          b + t.split(b, 1)[1].split(e, 1)[0] + e + '- Questions: Q2\n', 1))
            f.replace('cell-types.md', '- About: WP3, WP4, WP5, GR5\n', '- About: WP3, WP4, WP5, GR5, CT3, WD1, WP1, GR3\n')
            f.replace('app-texts.md', '- Placeholder {limit}: a sample value, invented for the tests\n',
                      '- Placeholder {limit}: a sample value, invented for the tests\n- Questions: Q1\n')
            f.replace('app-texts.md', '- About: TX3\n', '- About: TX3, TX2\n')
            ct, at = f.json('cell-types.md'), f.json('app-texts.md')
        q2 = [f'{C}.Q2']
        self.assertEqual(ct['cellTypes'][2]['questions'], q2)
        self.assertEqual(list(ct['cellTypes'][2])[-1], 'questions')
        wd = ct['worksheetDefinitions'][0]
        self.assertEqual((wd['questions'], list(wd)[-1]), (q2, 'questions'))
        self.assertEqual((wd['parts'][0]['questions'], list(wd['parts'][0])[-1]), (q2, 'questions'))
        self.assertEqual((ct['generalRules'][2]['questions'], list(ct['generalRules'][2])[-1]), (q2, 'questions'))
        self.assertEqual((at['texts'][1]['questions'], list(at['texts'][1])[-1]), ([f'{A}.Q1'], 'questions'))
        self.assertNotIn('questions', at['texts'][0])


class CorrectionReviewLeftovers(unittest.TestCase):
    """The review of the correction round (docs/step-7/reviews/m2-wave-2a/correction-review-generator.md, "Does not
    block the merge", 1): a whole number written with zeros in front. Each key of a sheet that the generator reads
    as a whole number is tried with 5000 zeros in front, more than the 4300 digits that int() reads."""
    refused = Refusals.refused
    ZEROS = '0' * 5000

    def same_file(self, name, a, b, prepare=None):
        """The sheet with a, then with b in its place, gives the same file."""
        with Folder() as f:
            if prepare: prepare(f)
            f.replace(name, a, a)   # a is in the sheet once
            before = f.generate(name)
            f.replace(name, a, b)
            self.assertEqual(f.generate(name), before)
            return json.loads(before)

    def test_1_the_decimals_of_shown_on_a_part(self):
        data = self.same_file('cell-types.md', '- Shown: 1 decimals, rounded\n',
                              f'- Shown: {self.ZEROS}1 decimals, rounded\n')
        self.assertEqual(data['worksheetDefinitions'][0]['parts'][1]['shown'], {'decimals': 1, 'rounding': 'rounded'})

    def test_1_the_decimals_of_shown_on_a_column(self):
        def decided(f):
            f.replace('sample-unit.md', '- Shown: ? (Q9) decimals, cut\n', '- Shown: 2 decimals, cut\n')
        data = self.same_file('sample-unit.md', '- Shown: 2 decimals, cut\n', f'- Shown: {self.ZEROS}2 decimals, cut\n',
                              decided)
        self.assertEqual(find(data, f'{P}.C4')['shown'], {'decimals': 2, 'rounding': 'cut'})

    def test_1_cells_allowed_and_cells_by_default(self):
        # "Cells by default" is one of "Cells allowed" as written (check 35 of sheet.py): both get the same zeros.
        data = self.same_file('sample-unit.md', '- Cells allowed: 7, 11\n  - Origin: PROPOSED\n- Cells by default: 7\n',
                              f'- Cells allowed: {self.ZEROS}7, {self.ZEROS}11\n  - Origin: PROPOSED\n'
                              f'- Cells by default: {self.ZEROS}7\n')
        self.assertEqual((data['model']['cellsAllowed'], data['model']['cellsByDefault']), ([7, 11], 7))
        with Folder() as f:
            line = f.replace('sample-unit.md', '- Cells allowed: 7, 11', f'- Cells allowed: 7, {self.ZEROS}7')
            self.refused(f, 'sample-unit.md', line, 'a number of cells given twice')
        with Folder() as f:
            line = f.replace('sample-unit.md', '- Cells allowed: 7, 11', f'- Cells allowed: 7, {self.ZEROS}0')
            self.refused(f, 'sample-unit.md', line, 'a number of cells below 1')

    def test_1_zeros_in_front_of_a_number_too_large(self):
        for name, a, b, words in (
                ('sample-unit.md', '- Cells allowed: 7, 11', f'- Cells allowed: 7, {self.ZEROS}99999999999999999999',
                 'a number of cells: the whole number'),
                ('cell-types.md', '- Shown: 1 decimals, rounded', f'- Shown: {self.ZEROS}99999999999999999999 decimals, '
                 'rounded', 'the number of decimals: the whole number')):
            with Folder() as f:
                line = f.replace(name, a, b)
                self.refused(f, name, line, words)

    def test_1_a_version_with_zeros_in_front_is_refused_by_sheet_py(self):
        """The grammar of "Version" is [1-9]\\d* (sheet.py): "sheet.py check" refuses the sheet, with the line."""
        for name, a in (('sample-unit.md', '- Version: 2'), ('cell-types.md', '- Version: 1'),
                        ('app-texts.md', '- Version: 1')):
            with Folder() as f:
                line = f.replace(name, a, a.replace(': ', ': ' + self.ZEROS))
                with self.assertRaises(gen.Refused) as e:
                    f.generate(name)
                msg = e.exception.message()
                self.assertIn('"sheet.py check" refuses the sheet', msg)
                self.assertIn(f':{line}:', msg)


def zeros(text, code):
    """text with every identifier of the code written with a zero in front: "LV4" -> "LV04". An item of a source
    ("SAMPLE S1.7") is not a section: an "S" followed by a point and a digit is left as it is."""
    tail = r'(?!\d)' + (r'(?!\.\d)' if code == 'S' else '')
    return re.sub(r'(?<![A-Za-z0-9])' + code + r'([1-9]\d*)' + tail, code + r'0\1', text)


class GeneratorLeftoversReview(unittest.TestCase):
    """The review of the generator leftovers (docs/step-7/reviews/m2-wave-2b/review-generator-leftovers.md,
    findings 1 and 2): where "sheet.py check" and the generator read the digits of one line differently."""

    Q01 = ('### Q01\n- About: LV4, LV5\n- Question: Sample question zero one, invented for the tests?\n- Arnaud:\n\n')

    ZERO = 'with a zero in front: the format writes the number of an identifier from 1, without a zero in front'

    def zero_refusals(self, f, name):
        """The lines that the generator refuses for an identifier with a zero in front, after "sheet.py check"
        accepted the sheet; and no other reason."""
        self.assertEqual(sheet.Sheet(f.path / name, ROOT, QUESTIONS).check().failures, [], name)
        with self.assertRaises(gen.Refused) as e:
            f.generate(name)
        msg = e.exception.message()
        self.assertNotIn('"sheet.py check" refuses the sheet', msg)
        lines = msg.split('\n')
        self.assertTrue(all(self.ZERO in l for l in lines), msg)
        return {int(l.split(f'{f.path / name}:', 1)[1].split(':', 1)[0]) for l in lines}, msg

    def test_1_an_identifier_written_with_a_zero_in_front_is_refused(self):
        """checklist-format.md, "What the generator refuses": the format has one spelling for an identifier, its
        number without a zero in front, and the decoder refuses "cell-types.Q01" and "cell-types.LV04".
        "sheet.py check" accepts both; the generator refuses each where the sheet writes it: the heading of a
        block, a marker "? (Qn)", a Questions line, a list of identifiers (About)."""
        with Folder() as f:
            heading = f.replace('cell-types.md', '### Q2\n', self.Q01 + '### Q2\n')
            marker = f.replace('cell-types.md', '- Quantity: millivolts in oxygen\n- Limit: ? (Q1)\n',
                               '- Quantity: millivolts in oxygen\n- Limit: ? (Q01)\n') + 1
            questions = f.replace('cell-types.md', '- Limit: WP4\n- Questions: Q1\n', '- Limit: WP4\n- Questions: Q01, Q1\n') + 1
            lines, msg = self.zero_refusals(f, 'cell-types.md')
            self.assertEqual(lines, {heading, marker, questions})
            self.assertIn(f'{f.path / "cell-types.md"}:{heading}: refused: the heading writes the identifier Q01 {self.ZERO}', msg)
            self.assertIn(f':{marker}: refused: "Limit" writes the identifier Q01 ', msg)
            self.assertIn(f':{questions}: refused: "Questions" writes the identifier Q01 ', msg)
        with Folder() as f:
            f.edit('cell-types.md', lambda t: zeros(t, 'LV'))
            lines, msg = self.zero_refusals(f, 'cell-types.md')
            self.assertIn(f.line_of('cell-types.md', '### Level LV04\n'), lines)
            self.assertIn(f.line_of('cell-types.md', '- About: CT2, CT3, LV03, LV04, LV05\n'), lines)
            self.assertIn('the heading writes the identifier LV04 ', msg)
            self.assertIn('"About" writes the identifier LV05 ', msg)

    def test_1_no_kind_of_identifier_with_a_zero_in_front_reaches_a_file(self):
        """Each kind of identifier rewritten with a zero in front in every invented sheet, one kind at a time
        (references from another sheet included: a unit sheet names WD, WP and TX): "sheet.py check" accepts every
        sheet so rewritten, and the generator refuses each one that the rewrite changed, at every line where an
        identifier of the kind stands outside a quoted text, and at no other line. So no sheet that the
        generator accepts gives an identifier that the decoder refuses for its spelling ([1-9][0-9]*,
        lib/data/format/format_values.dart, isBlockId)."""
        tried = set()
        for code in gen.ZERO_CODES:
            with self.subTest(code=code), Folder() as f:
                texts = {}
                for name in NAMES:   # every sheet first: a sheet names identifiers of another
                    before = (f.path / name).read_text(encoding='utf-8')
                    texts[name] = (before, zeros(before, code))
                    (f.path / name).write_text(texts[name][1], encoding='utf-8')
                for name, (before, after) in texts.items():
                    if after == before: continue
                    lines, msg = self.zero_refusals(f, name)
                    pairs = list(enumerate(zip(before.split('\n'), after.split('\n')), 1))
                    changed = {n for n, (a, b) in pairs if a != b}
                    # Every line that writes the kind outside a quoted text, but the counter "Last numbers".
                    named = {n for n, (a, b) in pairs if sheet.outside(a) != sheet.outside(b)
                             and not a.startswith('- Last numbers: ')}
                    self.assertTrue(named, (code, name))
                    self.assertLessEqual(named, lines, (code, name))
                    self.assertLessEqual(lines, changed, (code, name))
                    if code == 'V' and name == 'sample-unit.md':
                        self.assertIn('the placeholder {V05.2} writes the identifier V05 with a zero in front', msg)
                    tried.add(code)
        self.assertEqual(tried, set(gen.ZERO_CODES))
        self.assertEqual(tried, {'Q', 'L', 'S', 'R', 'V', 'O', 'B', 'W', 'C', 'M', 'N', 'CT', 'LV', 'WD', 'WP', 'GR', 'TX'})

    def test_1_the_order_of_questions_is_by_number_then_text_without_int(self):
        g = gen.Generator(FIX / 'cell-types.md', ROOT, QUESTIONS)
        g.m = 'x'
        many = '9' * 5000   # more digits than int() reads
        self.assertEqual(g.questions(['Q10, Q2, Q02', None, f'Q{many}, Q1', 'Q2']),
                         ['x.Q1', 'x.Q02', 'x.Q2', 'x.Q10', f'x.Q{many}'])

    def test_2_check_35_compares_the_numbers_of_cells_as_written(self):
        """checklist-format.md, "The generator": "007" is the number 7 for the generator, but check 35 of sheet.py
        compares "Cells by default" with "Cells allowed" as written, so both cases of the review are refused by the
        checker, and so by the generator, before a number is read."""
        for allowed, default in (('007, 11', '7'), ('7, 11', '007')):
            with self.subTest(allowed=allowed, default=default), Folder() as f:
                f.replace('sample-unit.md', '- Cells allowed: 7, 11\n', f'- Cells allowed: {allowed}\n')
                line = f.replace('sample-unit.md', '- Cells by default: 7\n', f'- Cells by default: {default}\n')
                s = sheet.Sheet(f.path / 'sample-unit.md', ROOT, QUESTIONS).check()
                out = io.StringIO()
                s.report(out)
                self.assertIn(f':{line}: check 35.cells-default ', out.getvalue())
                with self.assertRaises(gen.Refused) as e:
                    f.generate('sample-unit.md')
                self.assertIn('"sheet.py check" refuses the sheet', e.exception.message())
                self.assertIn('"Cells by default" is not one of "Cells allowed"', e.exception.message())


@contextlib.contextmanager
def mock_attr(owner, name, value):
    old = getattr(owner, name)
    setattr(owner, name, value)
    try:
        yield
    finally:
        setattr(owner, name, old)


class SmallFunctions(unittest.TestCase):
    def test_string_problem(self):
        self.assertIsNone(gen.string_problem('a text\nwith a line feed, a zero​width space inside'))
        for bad in ('\x00', 'a\x1fb', 'a\x7f', 'a\x9f', 'a‪b', 'a⁩', ' ', ' ​️', '\U000e0001'):
            self.assertIsNotNone(gen.string_problem(bad), repr(bad))

    def test_decimal_problem(self):
        self.assertIsNone(gen.decimal_problem('9223372036854775807'))
        self.assertIsNone(gen.decimal_problem('922337203685477580.7'))
        self.assertIsNotNone(gen.decimal_problem('9223372036854775808'))
        self.assertIsNone(gen.decimal_problem('0.' + '0' * 37 + '1'))
        self.assertIsNotNone(gen.decimal_problem('0.' + '0' * 38 + '1'))

    def test_canonical_text_keeps_the_characters(self):
        self.assertEqual(gen.canonical_text({'a': ['é‐’'], 'b': [], 'c': 'x "y"'}),
                         '{\n  "a": [\n    "é‐’"\n  ],\n  "b": [],\n  "c": "x \\"y\\""\n}\n')


if __name__ == '__main__':
    unittest.main()
