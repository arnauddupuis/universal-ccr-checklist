"""Tests of tools/content/generate.py. Run from the repository root:

  python3 -I -B -m unittest discover -s tools/content/tests

The sheets of the fixtures folder are INVENTED (see test_sheet.py): no text, number or rule in them is about
diving. "The workable sample" is a copy of fixtures/sample-unit.md with edits made by these tests: the "Shown" line of
the column C3, filled by the diver, is taken out, and the worksheet W3 gets one column, C6, filled by the row
R14 (as it stands, the sample is refused by the generator for both, tests below); and three forms that no
other sheet has are added: a tolerance "or more" and a tolerance whose number has more digits than a binary
floating point number holds (V2), a worksheet "Printed limit" with its "Rule" (W2), a column "Limit: none"
after a printed limit (C3), and a "MANUAL" origin on a duration (R7). test/data/format/draft_sheets_test.dart makes the same edits.

The real sheets of docs/content are generated too, and only properties that no answer of Arnaud changes are
asserted on them: they are generated, their state is the state of the sheet, no "? (Qn)" is written as a
value, and every question that a carried line of the sheet leaves open is named in the file.

test/data/format/draft_sheets_test.dart decodes what this script writes, with the decoder of the application.
"""
import hashlib, importlib.util, io, json, os, pathlib, re, shutil, subprocess, sys, tempfile, unittest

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
                '- Limit V2: info when more than 0.1234567890123456789 bar from 7 bar\n  - Origin: PROPOSED\n')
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
            'columns': [{'id': f'{P}.C1', 'label': en('Alpha'), 'part': 'cell-types.WP1'},
                        {'id': f'{P}.C2', 'label': None, 'part': und(9)}]})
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
                        'unit': 'bar', 'printed': '(sample bound 7)', 'sources': SRC}]})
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
            {'id': f'{C}.LV5', 'cellType': 'all', 'quantity': 'linearity', 'limit': {'part': f'{C}.WP4'}}])
        # The cell types file has no "questions" (checklist-format.md, "Questions" of every block of the sheet).
        self.assertNotIn('questions', json.dumps(d))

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


class RealSheets(unittest.TestCase):
    """The sheets of docs/content: what no answer of Arnaud changes."""

    def test_every_real_sheet(self):
        sheets = gen.sheets_of(ROOT / 'docs/content')
        self.assertTrue(sheets)
        for p in sheets:
            with self.subTest(sheet=p.name):
                data = json.loads(gen.generate(p, ROOT))
                sealed = '\n## Validation\n' in p.read_text(encoding='utf-8')
                self.assertEqual(data['sheet']['state'], 'sealed' if sealed else 'draft')
                self.assertEqual(data['sheet']['file'], p.name)
                # An undecided value is the marker of the format, never a value.
                self.assertFalse([s for s in strings(data) if re.search(r'\? \(Q\d+\)', s)])
                if data['kind'] != 'model': continue
                s = sheet.Sheet(p, ROOT).check()
                named = named_questions(data)
                m = data['model']['id']
                self.assertTrue(named <= {f'{m}.{b.ident}' for b in s.by_type.get('question', [])})
                self.assertEqual(open_questions(s, m) - named, set())


def open_questions(s, m):
    """The questions that a line of a unit sheet carried in a file leaves open: a "? (Qn)" outside the quoted
    strings of a line that is not free text, and a Questions line."""
    out = set()
    for b in s.blocks:
        if b.btype not in ('source', 'model', 'option', 'battery', 'worksheet', 'column', 'list', 'section', 'row',
                           'nblock'):
            continue
        for l in s.all_lines(b):
            if l.key in sheet.FREE or l.key in ('History', 'Printed'): continue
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

    def test_limit_in_another_unit(self):
        self.case('sample-unit.md', 'Limit V2: warning when above 7 bar', 'Limit V2: warning when above 7 mV',
                  'a limit in mV of something in bar')
        self.case('cell-types.md', '- Limit: critical when below 41 %', '- Limit: critical when below 41 mV',
                  'a limit in mV of something in %')

    def test_limit_with_a_number_on_a_value_without_number(self):
        msg = self.case('sample-unit.md', '- Limit V6: none', '- Limit V6: info when below 7 mV\n  - Origin: PROPOSED',
                        'a limit with a number on a value of type date')
        self.assertIn('a limit in mV of something in no unit', msg)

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
        self.case('cell-types.md', 'Holds: number, mV, required', 'Holds: choice, none, required',
                  '"Holds: choice": the format carries no part that holds a choice or a battery')
        self.case('cell-types.md', 'Holds: number, mV, required', 'Holds: battery B1, V, required', '"Holds: battery B1"')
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
