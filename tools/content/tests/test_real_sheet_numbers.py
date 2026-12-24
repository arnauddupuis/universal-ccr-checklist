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

"""Every number and every word of a limit, a level, a duration, a formula, a "Shown", a general rule and the Kind of a
cell type of each REAL sheet of docs/content is in the file that tools/content/generate.py writes for it, at the place of its
identifier; and the file holds no such number that the sheet does not write. Run from the repository root:

  python3 -I -B -m unittest discover -s tools/content/tests

Why: plan, gate 1, "The shipped file is generated from the validated sheet by a script, never written by hand."
The other tests of the generator read the sheet through the parser and the patterns of tools/content/sheet.py,
as the generator does, and compare the file with the invented sheets of the fixtures; on the real sheets they
assert only what no answer of Arnaud changes. So a fault of the generator that touches one number of one real
sheet passed every test (docs/step-7/reviews/m2-wave-2b/review-generator-leftovers.md, finding 3: a copy that
wrote a level "12" of the cell types sheet as "13"). This test is the permanent form of the comparison that a
domain-checker made once by hand (docs/step-7/reviews/m2-wave-2a/check-generated-files.md).

The reader below is written apart from generate.py and from sheet.py: it imports neither their patterns nor
their tables. Its grammar is that of docs/content/FORMAT.md ("Limit V1: <level> when <word> <number> <unit>",
"Duration: <number> <s | min>, <minimum | maximum>, keep going <yes | no>", "Formula", "Shown") and its words are
those of docs/step-7/checklist-format.md, "Sheet key, where it goes". It is strict: a line of one of the keys it
reads, in a block where the key carries a value of the file, that it cannot read fails the test, so that a form
it does not know is never skipped. The generator is called only through generate(); GENERATE_UNDER_TEST names a
copy of it with a deliberate fault, as for test_generate.py.

No number is written in this test: every number it compares is read on the sheet.
"""
import copy, importlib.util, json, os, pathlib, re, sys, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SHEETS = ROOT / 'docs/content'
GENERATOR = pathlib.Path(os.environ.get('GENERATE_UNDER_TEST', ROOT / 'tools/content/generate.py'))
_spec = importlib.util.spec_from_file_location('content_generate_for_numbers', GENERATOR)
gen = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(gen)

# ------------------------------------------------------------------ the grammar of the lines (FORMAT.md)
QM = r'\? \(Q\d+\)'


def either(x):
    """x, or "? (Qn)" in its place (FORMAT.md: "each part or QM")."""
    return f'(?:{QM}|{x})'


NUMBER = r'\d+(?:\.\d+)?'
UNIT = r'[^\s,]+'
LEVEL = r'info|warning|critical'
WORD = r'at or below|at or above|below|above'
IDENT = r'[A-Z]+\d+'
# FORMAT.md version 3 (decision D47 (10)): "at ? (Qn) or above" and "at ? (Qn) or below" decide the side, and leave
# to the question Qn whether the number itself raises the level.
BOUND = re.compile(f'(?P<level>{either(LEVEL)}) when (?:(?P<word>{either(WORD)})|at (?P<eq>{QM}) or (?P<es>above|below)) '
                   f'(?P<num>{either(NUMBER)}) (?P<unit>{either(UNIT)})')
TOLERANCE_MORE_THAN = re.compile(
    f'(?P<level>{either(LEVEL)}) when (?P<tw>{either("more than")}) (?P<t>{either(NUMBER)}) (?P<tu>{either(UNIT)}) '
    f'from (?P<c>{either(NUMBER)}) (?P<cu>{either(UNIT)})')
TOLERANCE_OR_MORE = re.compile(
    f'(?P<level>{either(LEVEL)}) when (?P<t>{either(NUMBER)}) (?P<tu>{either(UNIT)}) or more from '
    f'(?P<c>{either(NUMBER)}) (?P<cu>{either(UNIT)})')
RULE_COMPARE = re.compile(f'(?P<level>{either(LEVEL)}) when (?P<a>{either(IDENT)}) (?P<word>{either(WORD)}) '
                          f'(?P<b>{either(IDENT)})')
RULE_MORE_THAN = re.compile(f'(?P<level>{either(LEVEL)}) when (?P<a>{either(IDENT)}) (?P<tw>{either("more than")}) '
                            f'(?P<t>{either(NUMBER)}) (?P<tu>{either(UNIT)}) from (?P<b>{either(IDENT)})')
RULE_OR_MORE = re.compile(f'(?P<level>{either(LEVEL)}) when (?P<a>{either(IDENT)}) (?P<t>{either(NUMBER)}) '
                          f'(?P<tu>{either(UNIT)}) or more from (?P<b>{either(IDENT)})')
ROLE = r'negative check|positive check|pre-breathe'
DURATION = re.compile(f'(?:(?P<n>{either(NUMBER)}) (?P<u>{either("s|min")}), (?P<k>{either("minimum|maximum")}), '
                      f'keep going (?P<kg>{either("yes|no")})|default, keep going (?P<dkg>{either("yes|no")}))'
                      f'(?:, for (?P<role>{ROLE}))?')
FORMULA = re.compile(f'(?P<a>{either(IDENT)}) divided by (?P<b>{either(IDENT)}|{NUMBER})')
SHOWN = re.compile(f'(?P<d>{either(r"\d+")}) decimals, (?P<r>{either("cut|rounded")})')
GR_VALUE = re.compile(f'(?P<num>{NUMBER})(?: (?P<unit>{UNIT}))?|(?P<level>{LEVEL})')

# ------------------------------------------------------------------ the words of the file (checklist-format.md)
# "Limit V<n>": "below → side: low, numberRaises: false; at or below → low, true; above → high, false; at or above →
# high, true". The same words for "equalRaises" of a rule ("Rule (row)": "as for a limit").
SIDES = {'below': ('low', False), 'at or below': ('low', True), 'above': ('high', False), 'at or above': ('high', True)}
# "Role": "negative check → negativeCheck, positive check → positiveCheck, pre-breathe → preBreathe".
ROLES = {'negative check': 'negativeCheck', 'positive check': 'positiveCheck', 'pre-breathe': 'preBreathe'}
# "Cell type, Level, ...": "`Quantity` | `quantity`: `age from installation` → `ageFromInstallation`, `age from
# manufacture` → `ageFromManufacture`, `millivolts in air` → `millivoltsInAir`, `millivolts in oxygen` →
# `millivoltsInOxygen`, `linearity`"; the Kind of a cell type: "(`solid state` → `solidState`)"; "`Cell type` |
# `cellType`: `all` → `"all"`" (and a CT<n> is an identifier of the file, "Identifiers").
QUANTITIES = {'age from installation': 'ageFromInstallation', 'age from manufacture': 'ageFromManufacture',
              'millivolts in air': 'millivoltsInAir', 'millivolts in oxygen': 'millivoltsInOxygen', 'linearity': 'linearity'}
CELL_KINDS = {'galvanic': 'galvanic', 'solid state': 'solidState'}
# "Three files": the identifier before the point of the cell types and application texts files.
FILE_OF_SHEET = {'cell types': 'cell-types', 'application texts': 'app-texts'}
# What the file writes beside a value of these lines and this test does not compare: the origins, the printed
# words and the hardware condition (other tests of test_generate.py compare them).
NOT_COMPARED = ('sources', 'printed', 'hardware')
NUMBER_KEYS = ('number', 'centre', 'distance', 'decimals')

# The keys of a line this reader reads, by the code of the identifier of the block it stands in, where its value
# goes in the object of that identifier ("list" when each line is one entry of a list of the file), and the reader.
READ = {
    'R': {'Limit': ('limitsWithoutValue', 'list', 'limit'), 'Duration': ('durations', 'list', 'duration'),
          'Rule': ('rules', 'list', 'rule')},
    'V': {'Limit': ('limits', 'list', 'limit')},   # "Limit V<n>": the block is the value V<n> of the row
    'LV': {'Cell type': ('cellType', 'one', 'cell_type'), 'Quantity': ('quantity', 'one', 'quantity'),
           'Limit': ('limit', 'one', 'limit')},
    'WP': {'Limit': ('limits', 'list', 'limit'), 'Formula': ('formula', 'one', 'formula'), 'Shown': ('shown', 'one', 'shown')},
    'C': {'Limit': ('limits', 'list', 'limit'), 'Formula': ('formula', 'one', 'formula'), 'Shown': ('shown', 'one', 'shown')},
    'W': {'Rule': ('rules', 'list', 'rule')},
    'GR': {'Value': ('value', 'one', 'gr_value'), 'Kind': ('kind', 'one', 'gr_kind'),
           'Default for': ('defaultFor', 'one', 'default_for')},
    'CT': {'Kind': ('kind', 'one', 'cell_kind')},
}
# Keys that carry a value of the file wherever they stand: none of them may be left unread. "Shown" in a Text block
# of the application texts sheet is free text (FORMAT.md, "`Shown` in a Text block of `app-texts.md` ... hold free
# text"): it is counted as read, and carries no value compared here.
ALWAYS_READ = ('Limit', 'Duration', 'Formula', 'Rule', 'Shown')
FREE_SHOWN = 'TX'
HEADING = re.compile(r'#{1,4} (?:.* )?(?P<ident>[A-Z]+\d+)|#{1,4} .*')
LINE = re.compile(r'- (?P<key>[A-Z][A-Za-z ]*?)(?: (?P<v>V\d+))?: (?P<value>.*)')


class Unread(Exception):
    pass


class SheetNumbers:
    """What one real sheet writes on the lines of READ: expected[(identifier, key of the file)] = the value of
    the file that the line gives, or the list of them."""

    def __init__(self, path):
        self.path = pathlib.Path(path)
        self.lines = self.path.read_text(encoding='utf-8').split('\n')
        self.m = self.file_id()
        self.expected, self.read, self.forms = {}, 0, {}
        self.always = sum(1 for l in self.lines if re.match(r'- (?:%s)(?: V\d+)?: ' % '|'.join(ALWAYS_READ), l))
        self.scan()

    def file_id(self):
        kind = next(l[len('- Sheet: '):] for l in self.lines if l.startswith('- Sheet: '))
        if kind in FILE_OF_SHEET: return FILE_OF_SHEET[kind]
        return next(l[len('- Id: '):] for l in self.lines if l.startswith('- Id: '))

    def q(self, text):
        return {'undecided': f'{self.m}.Q{re.fullmatch(r"\? \(Q(\d+)\)", text).group(1)}'}

    def val(self, text, known=lambda x: x):
        return self.q(text) if re.fullmatch(QM, text) else known(text)

    def ident(self, code, text):
        """An identifier of the sheet as the file writes it: a part is in the cell types file."""
        return self.val(text, lambda x: f'cell-types.{x}' if x.startswith('WP') else f'{self.m}.{x}')

    def form(self, name):
        self.forms[name] = self.forms.get(name, 0) + 1

    # ---------------------------------------------------------- one line
    def limit(self, v, code):
        if v == 'none': return None
        if re.fullmatch(QM, v): self.form('limit, undecided'); return self.q(v)
        if code == 'LV' and re.fullmatch(r'WP\d+', v): self.form('level, a part'); return {'part': f'cell-types.{v}'}
        m = TOLERANCE_MORE_THAN.fullmatch(v) or TOLERANCE_OR_MORE.fullmatch(v)
        if m:
            units = [u for u in (m.group('tu'), m.group('cu')) if re.fullmatch(QM, u)] or [m.group('tu')]
            raises = self.val(m.group('tw'), lambda x: False) if 'tw' in m.groupdict() else True
            self.form('limit, a tolerance')
            return {'level': self.val(m.group('level')), 'centre': self.val(m.group('c')),
                    'distance': self.val(m.group('t')), 'distanceRaises': raises, 'unit': self.val(units[0])}
        m = BOUND.fullmatch(v)
        if m and m.group('eq'):
            # checklist-format.md, "Limits": "side" from the word, "numberRaises" the marker of the question.
            self.form('limit, a bound whose side alone is decided')
            return {'level': self.val(m.group('level')), 'side': SIDES[m.group('es')][0], 'numberRaises': self.q(m.group('eq')),
                    'number': self.val(m.group('num')), 'unit': self.val(m.group('unit'))}
        if m:
            self.form('limit, a bound')
            return {'level': self.val(m.group('level')), 'side': self.val(m.group('word'), lambda x: SIDES[x][0]),
                    'numberRaises': self.val(m.group('word'), lambda x: SIDES[x][1]), 'number': self.val(m.group('num')),
                    'unit': self.val(m.group('unit'))}
        raise Unread(v)

    def rule(self, v, code):
        if re.fullmatch(QM, v): return self.q(v)
        m = RULE_MORE_THAN.fullmatch(v) or RULE_OR_MORE.fullmatch(v)
        if m:
            self.form('rule, a tolerance')
            return {'level': self.val(m.group('level')), 'first': self.ident(code, m.group('a')),
                    'second': self.ident(code, m.group('b')), 'distance': self.val(m.group('t')),
                    'distanceRaises': self.val(m.group('tw'), lambda x: False) if 'tw' in m.groupdict() else True,
                    'unit': self.val(m.group('tu'))}
        m = RULE_COMPARE.fullmatch(v)
        if m:
            self.form('rule, a comparison')
            return {'level': self.val(m.group('level')), 'first': self.ident(code, m.group('a')),
                    'side': self.val(m.group('word'), lambda x: SIDES[x][0]),
                    'equalRaises': self.val(m.group('word'), lambda x: SIDES[x][1]),
                    'second': self.ident(code, m.group('b'))}
        raise Unread(v)

    def duration(self, v, code):
        if v == 'none': return None
        if re.fullmatch(QM, v): self.form('duration, undecided'); return self.q(v)
        m = DURATION.fullmatch(v)
        if not m: raise Unread(v)
        yes = lambda x: x == 'yes'
        role = {'for': ROLES[m.group('role')]} if m.group('role') else {}
        if m.group('dkg') is not None:
            self.form('duration, the default')
            return {'default': True, 'keepGoing': self.val(m.group('dkg'), yes), **role}
        self.form('duration, a number')
        return {'number': self.val(m.group('n')), 'unit': self.val(m.group('u')), 'kind': self.val(m.group('k')),
                'keepGoing': self.val(m.group('kg'), yes), **role}

    def formula(self, v, code):
        if re.fullmatch(QM, v): self.form('formula, undecided'); return self.q(v)
        m = FORMULA.fullmatch(v)
        if not m: raise Unread(v)
        a, b = m.group('a'), m.group('b')
        asked = sorted({x for x in (a, b) if re.fullmatch(QM, x)})
        if asked:   # checklist-format.md, "The generator": "a whole undecided formula"
            self.form('formula, undecided')
            return self.q(asked[0]) if len(asked) == 1 else {'two questions': asked}
        self.form('formula, a number' if re.fullmatch(NUMBER, b) else 'formula, two identifiers')
        divisor = {'number': b} if re.fullmatch(NUMBER, b) else self.ident(code, b)
        return {'dividend': self.ident(code, a), 'divisor': divisor}

    def shown(self, v, code):
        if re.fullmatch(QM, v): self.form('shown, undecided'); return self.q(v)
        m = SHOWN.fullmatch(v)
        if not m: raise Unread(v)
        self.form('shown')
        return {'decimals': self.val(m.group('d'), lambda x: int(x.lstrip('0') or '0')),
                'rounding': self.val(m.group('r'))}

    def gr_value(self, v, code):
        if re.fullmatch(QM, v): self.form('general rule, undecided'); return self.q(v)
        m = GR_VALUE.fullmatch(v)
        if not m: raise Unread(v)
        if m.group('level'): self.form('general rule, a level'); return {'level': v}
        self.form('general rule, a number')
        return {'number': m.group('num'), **({'unit': m.group('unit')} if m.group('unit') else {})}

    def gr_kind(self, v, code):
        self.form('general rule, a kind')
        return self.val(v)

    def words(self, v, table, form):
        """A word of a table of checklist-format.md, or "? (Qn)"; a word of no table is not read."""
        if not re.fullmatch(QM, v) and v not in table: raise Unread(v)
        self.form(form)
        return self.val(v, lambda x: table[x])

    def default_for(self, v, code):
        return self.words(v, ROLES, 'general rule, a default')

    def quantity(self, v, code):
        return self.words(v, QUANTITIES, 'level, a quantity')

    def cell_kind(self, v, code):
        return self.words(v, CELL_KINDS, 'cell type, a kind')

    def cell_type(self, v, code):
        if v == 'all': self.form('level, all cell types'); return 'all'
        if not re.fullmatch(QM, v) and not re.fullmatch(r'CT\d+', v): raise Unread(v)
        self.form('level, a cell type')
        return self.val(v, lambda x: f'{self.m}.{x}')

    # ---------------------------------------------------------- the sheet, line by line
    def scan(self):
        block = None
        for n, line in enumerate(self.lines, 1):
            h = HEADING.fullmatch(line)
            if line.startswith('#'):
                block = h.group('ident') if h and h.group('ident') else None
                continue
            m = LINE.fullmatch(line)
            if not m or block is None: continue
            key, v, value = m.group('key'), m.group('v'), m.group('value')
            owner = v if v else block
            code = re.fullmatch(r'([A-Z]+)\d+', owner).group(1)
            if v and key != 'Limit': continue   # Value V<n>, Label V<n>, Option V<n>: not read here
            if key == 'Shown' and code == FREE_SHOWN:
                self.read += 1
                continue
            place = READ.get(code, {}).get(key)
            if place is None:
                if key in ALWAYS_READ:
                    raise AssertionError(f'{self.path.name}:{n}: a "{key}" line in a block {owner} that this reader '
                                         'does not know: teach it where the file puts it')
                continue
            field, how, name = place
            try:
                got = getattr(self, name)(value, code)
            except Unread:
                raise AssertionError(f'{self.path.name}:{n}: this reader cannot read "{line}": teach it this form')
            if key in ALWAYS_READ: self.read += 1
            target = (f'{self.m}.{owner}', field)
            if how == 'list':
                self.expected.setdefault(target, [])
                if got is not None: self.expected[target].append(got)
            else:
                assert target not in self.expected, f'{self.path.name}:{n}: a second "{key}" for {owner}'
                self.expected[target] = got


# ------------------------------------------------------------------ the file
FIELDS_OF = {code: {f: how for f, how, _ in keys.values()} for code, keys in READ.items()}


def objects(data, out=None):
    """id -> the object of the file that has that id."""
    out = {} if out is None else out
    if isinstance(data, dict):
        if isinstance(data.get('id'), str): out[data['id']] = data
        for v in data.values(): objects(v, out)
    elif isinstance(data, list):
        for v in data: objects(v, out)
    return out


def code_of(ident):
    m = re.fullmatch(r'[^.]+\.([A-Z]+)\d+', ident)
    return m.group(1) if m else None


def compared(entry):
    """An entry of the file without what this test does not compare."""
    if isinstance(entry, dict): return {k: v for k, v in entry.items() if k not in NOT_COMPARED}
    return entry


def is_none_entry(entry):
    """{"none": true}: a "Limit: none" after a printed limit. It carries no number."""
    return isinstance(entry, dict) and entry.get('none') is True


def differences(sheet_numbers, data):
    """The differences between what the sheet writes and what the file holds, both ways. [] when there is none."""
    out = []
    expected = sheet_numbers.expected
    by_id = objects(data)
    # The sheet in the file: every line at the place of its identifier.
    for (ident, field), want in sorted(expected.items(), key=lambda x: x[0]):
        obj = by_id.get(ident)
        if obj is None:
            if want not in ([], None): out.append(f'{ident}: not in the file, and its sheet writes {field} {want}')
            continue
        got = obj.get(field)
        if isinstance(want, list):
            entries = got if isinstance(got, list) else ([] if got is None else [got])
            for e in entries:
                if is_none_entry(e) and set(e) - {'none', *NOT_COMPARED}:
                    out.append(f'{ident} {field}: a "none" entry holds more: {e}')
            got = [compared(e) for e in entries if not is_none_entry(e)]
        else:
            got = compared(got)
        if got != want:
            out.append(f'{ident} {field}: the sheet writes {want}, the file holds {got}')
    # The file in the sheet: no line of these keys that the sheet does not write.
    for ident, obj in by_id.items():
        for field, how in FIELDS_OF.get(code_of(ident), {}).items():
            if field not in obj or (ident, field) in expected: continue
            got = obj[field] if how == 'one' else [e for e in obj[field] if not is_none_entry(e)]
            if got not in ([], None):
                out.append(f'{ident} {field}: the file holds {got}, and the sheet writes no line for it')
    # No number of a limit, a rule, a duration, a formula, a "Shown" or a general rule anywhere else in the file.
    def walk(x, path, inside):
        if isinstance(x, dict):
            owner = x.get('id') if isinstance(x.get('id'), str) else None
            for k, v in x.items():
                here = inside or (owner is not None and k in FIELDS_OF.get(code_of(owner), {}) and (owner, k) in expected)
                if k in NUMBER_KEYS and not here:
                    out.append(f'{"/".join(path + [k])}: a number {v!r} at no place of a line of the sheet')
                walk(v, path + [k], here)
        elif isinstance(x, list):
            for i, v in enumerate(x): walk(v, path + [str(i)], inside)
    walk(data, [], False)
    return out


def real_sheets():
    """Every sheet of docs/content (checklist-format.md, "The generator": "every *.md but FORMAT.md and
    VALIDATIONS.md")."""
    return sorted(p for p in SHEETS.glob('*.md') if p.name not in ('FORMAT.md', 'VALIDATIONS.md'))


class RealSheetNumbers(unittest.TestCase):

    def test_every_number_and_word_of_each_real_sheet_is_in_its_file_at_its_place(self):
        sheets = real_sheets()
        self.assertTrue(sheets)
        numbers = 0
        for p in sheets:
            with self.subTest(sheet=p.name):
                s = SheetNumbers(p)
                # Every line of a key that always carries a value of the file was read.
                self.assertEqual(s.read, s.always, f'{p.name}: lines read')
                data = json.loads(gen.generate(p, ROOT))
                self.assertEqual(differences(s, data), [])
                found = json.dumps(list(s.expected.values()))
                numbers += sum(found.count(f'"{k}": ') for k in NUMBER_KEYS)
                print(f'\n{p.name}: {s.read} lines of Limit, Duration, Formula, Rule and Shown read; forms: '
                      f'{dict(sorted(s.forms.items()))}', file=sys.stderr)
        self.assertGreater(numbers, 0, 'no number of the real sheets was compared')

    def test_a_fault_in_the_file_is_found(self):
        """The comparison itself: each change of one value of a real file, made here on the decoded file, is a
        difference. No value is written: each change is made to the value read in the file."""
        faults = 0
        for p in real_sheets():
            s = SheetNumbers(p)
            data = json.loads(gen.generate(p, ROOT))
            for name, change in FAULTS:
                for i in range(len(list(places(data)))):
                    bad = copy.deepcopy(data)
                    target = list(places(bad))[i]
                    if not change(target): continue
                    with self.subTest(sheet=p.name, fault=name, place=i):
                        self.assertNotEqual(differences(s, bad), [])
                    faults += 1
        self.assertGreater(faults, 0)

    def test_the_reader_refuses_a_form_it_does_not_know(self):
        """A line of a key that it reads and in a form it does not know stops the test, never skipped."""
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            p = pathlib.Path(d) / 'x.md'
            p.write_text('- Sheet: cell types\n\n### Level LV1\n- Limit: warning when beside the moon\n', encoding='utf-8')
            with self.assertRaises(AssertionError) as e:
                SheetNumbers(p)
            self.assertIn('cannot read', str(e.exception))
            p.write_text('- Sheet: cell types\n\n### Cell type CT1\n- Limit: none\n', encoding='utf-8')
            with self.assertRaises(AssertionError) as e:
                SheetNumbers(p)
            self.assertIn('does not know', str(e.exception))
            # "Shown" is in the plain count: in a block where the file carries none, it stops the test.
            p.write_text('- Sheet: cell types\n\n### Cell type CT1\n- Shown: 1 decimals, cut\n', encoding='utf-8')
            with self.assertRaises(AssertionError) as e:
                SheetNumbers(p)
            self.assertIn('does not know', str(e.exception))
            # The side decided alone (decision D47 (10)) is read, in a column that shows a part as anywhere else.
            p.write_text('- Sheet: unit\n- Id: x\n\n### Column C1\n- Limit: warning when at ? (Q3) or above 7 mV\n'
                         '- Limit: info when at ? (Q4) or below 5 mV\n', encoding='utf-8')
            self.assertEqual(SheetNumbers(p).expected[('x.C1', 'limits')], [
                {'level': 'warning', 'side': 'high', 'numberRaises': {'undecided': 'x.Q3'}, 'number': '7', 'unit': 'mV'},
                {'level': 'info', 'side': 'low', 'numberRaises': {'undecided': 'x.Q4'}, 'number': '5', 'unit': 'mV'}])
            p.write_text('- Sheet: unit\n- Id: x\n\n### Column C1\n- Limit: warning when at or ? (Q3) above 7 mV\n',
                         encoding='utf-8')
            with self.assertRaises(AssertionError) as e:
                SheetNumbers(p)
            self.assertIn('cannot read', str(e.exception))
            for line in ('### Level LV1\n- Quantity: a sample word', '### Level LV1\n- Cell type: some', '### Cell type CT1\n- Kind: x',
                         '### General rule GR1\n- Default for: x'):
                p.write_text(f'- Sheet: cell types\n\n{line}\n', encoding='utf-8')
                with self.assertRaises(AssertionError) as e:
                    SheetNumbers(p)
                self.assertIn('cannot read', str(e.exception), line)


def places(data):
    """Every object of the file that holds a value of one of the lines this test reads."""
    def walk(x, inside):
        if isinstance(x, dict):
            if inside: yield x
            owner = x.get('id') if isinstance(x.get('id'), str) else None
            for k, v in x.items():
                yield from walk(v, inside or (owner is not None and k in FIELDS_OF.get(code_of(owner), {})))
        elif isinstance(x, list):
            for v in x: yield from walk(v, inside)
    yield from walk(data, False)


def other(word, words):
    return next(w for w in words if w != word)


def _number(o):
    if isinstance(o.get('number'), str): o['number'] += '1'; return True
    return False


def _side(o):
    if isinstance(o.get('numberRaises'), bool): o['numberRaises'] = not o['numberRaises']; return True
    return False


def _level(o):
    if o.get('level') in ('info', 'warning', 'critical'):
        o['level'] = other(o['level'], ('info', 'warning', 'critical')); return True
    return False


def _unit(o):
    if isinstance(o.get('unit'), str) and 'level' in o: o['unit'] = o['unit'] + 'x'; return True
    return False


def _duration(o):
    if 'keepGoing' in o and isinstance(o.get('number'), str): o['number'] = o['number'] + '0'; return True
    return False


def _marker(o):
    """A question of the sheet becomes a number in the file."""
    for k, v in list(o.items()):
        if isinstance(v, dict) and set(v) == {'undecided'}: o[k] = '1'; return True
    return False


def _extra(o):
    """A limit or a duration that the sheet does not write."""
    for k in ('limits', 'limitsWithoutValue', 'durations'):
        kept = [e for e in o.get(k) or [] if not is_none_entry(e)] if isinstance(o.get(k), list) else []
        if kept: o[k].append(copy.deepcopy(kept[-1])); return True
    return False


FAULTS = (('a number', _number), ('a side', _side), ('a level', _level), ('a unit', _unit),
          ('a duration', _duration), ('a marker', _marker))


class InventedSample(unittest.TestCase):
    def test_the_workable_sample_with_the_forms_of_version_3(self):
        """The real sheets do not write every form yet (decision D47: a content-drafter writes them after this task),
        so the same comparison runs on the invented sample of the fixtures, as test_generate.py makes it workable: its
        column C1 holds a limit whose side alone is decided, on a part of the worksheet definition."""
        spec = importlib.util.spec_from_file_location('content_generate_tests', HERE / 'test_generate.py')
        tg = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(tg)
        with tg.Folder() as f:
            s = SheetNumbers(f.path / 'sample-unit.md')
            data = json.loads(gen.generate(f.path / 'sample-unit.md', ROOT, tg.QUESTIONS))
        self.assertEqual(s.read, s.always)
        self.assertEqual(s.forms.get('limit, a bound whose side alone is decided'), 1)
        self.assertEqual(differences(s, data), [])
        # The comparison sees a fault of the new form: its question dropped, or its side turned.
        for change in (lambda lim: lim.update(numberRaises=True), lambda lim: lim.update(side='low')):
            bad = copy.deepcopy(data)
            change(objects(bad)['sample-unit.C1']['limits'][0])
            self.assertNotEqual(differences(s, bad), [])


class FileFaults(unittest.TestCase):
    def test_an_entry_that_the_sheet_does_not_write_is_found(self):
        seen = 0
        for p in real_sheets():
            s = SheetNumbers(p)
            data = json.loads(gen.generate(p, ROOT))
            for ident, obj in objects(data).items():
                bad = copy.deepcopy(data)
                if not _extra(objects(bad)[ident]): continue
                seen += 1
                with self.subTest(sheet=p.name, ident=ident):
                    self.assertNotEqual(differences(s, bad), [])
        self.assertGreater(seen, 0)

    def test_a_change_of_what_a_level_judges_of_a_kind_or_of_a_default_is_found(self):
        """The cell type and the quantity of a level, the Kind of a cell type and the role a general rule is the
        default for (docs/step-7/reviews/m2-wave-2b/correction-review-generator.md, "Blocks the merge", 2): each
        changed on the decoded file to every other word of the tables above, or to another cell type of the
        file, or "all", or dropped, is a difference. No value is written: the words are those of
        checklist-format.md, the cell types those of the file."""
        seen = set()
        for p in real_sheets():
            s = SheetNumbers(p)
            data = json.loads(gen.generate(p, ROOT))
            cell_types = [c['id'] for c in data.get('cellTypes', [])]
            choices = {('LV', 'cellType'): ['all'] + cell_types, ('LV', 'quantity'): list(QUANTITIES.values()),
                       ('CT', 'kind'): list(CELL_KINDS.values()), ('GR', 'defaultFor'): list(ROLES.values())}
            for ident, obj in objects(data).items():
                for (code, field), words in choices.items():
                    if code_of(ident) != code or field not in obj: continue
                    for new in [w for w in words if w != obj[field]] + [None]:
                        bad = copy.deepcopy(data)
                        if new is None: del objects(bad)[ident][field]
                        else: objects(bad)[ident][field] = new
                        with self.subTest(sheet=p.name, ident=ident, field=field, new=new):
                            self.assertNotEqual(differences(s, bad), [])
                    seen.add((code, field))
        self.assertEqual(seen, {('LV', 'cellType'), ('LV', 'quantity'), ('CT', 'kind'), ('GR', 'defaultFor')})


if __name__ == '__main__':
    unittest.main()
