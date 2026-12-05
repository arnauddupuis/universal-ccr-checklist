#!/usr/bin/env python3
"""Checks and seals a content sheet. The specification is docs/content/FORMAT.md, format version 2:
its syntax, its tables of keys and its section "What the script checks", whose numbered checks
are implemented below one by one, each under its number.

Run from the repository root:

  python3 -I tools/content/sheet.py check docs/content/<sheet>.md
  python3 -I tools/content/sheet.py seal  docs/content/<sheet>.md --date YYYY-MM-DD --words "<his words>"

check prints one line per failure (file, line, number of the check, block, what is wrong) and exits 0
only when no check fails. It writes nothing. seal refuses what checks 40 to 43 refuse, and otherwise
writes the part "## Validation" at the end of the sheet and adds one line to VALIDATIONS.md.

Where the files are looked for:
  - from the repository root (the current directory): REQUIREMENTS.md, docs/step-5/plan.md,
    docs/step-3/evidence/claims.json, and the paths of the "Transcription" and "File" lines;
  - in the folder of the sheet: cell-types.md, app-texts.md and VALIDATIONS.md. For a real sheet that
    folder is docs/content/, the folder FORMAT.md names.

When check 1 or check 2 fails, the lines cannot be read as a sheet and no later check runs.

One failure, one number. Several checks of FORMAT.md name the same thing (for example check 8 and
check 26 both name "Parent"). The rule used here: the most specific check that names a thing reports
it, and a more general check stays silent on it, so that one fault prints one check number.
  - check 3 (keys of a block) leaves to their own checks: the keys a row needs or may have for its
    kind (15, 24 to 29, 31), the keys of a Column (33), File/Address/SHA-256 (10), the order of History
    against Arnaud (37) and the whole part ## Validation (38);
  - check 4 (grammar) leaves the value of Sheet and Format to 5, the 64 hexadecimal characters of
    SHA-256 to 10, and the form of History lines to 37;
  - check 8 (identifiers exist) reports a battery in a Value, the value of a Label, Option or Limit,
    From, Cell type and the identifiers of a Formula; it leaves Parent to 26, Hardware to 32, Fills and
    Worksheet to 33, Made from and Shown after to 35, About and Questions to 36, the identifiers of a
    Rule to 30, placeholders to 18, ANSWER and MANUAL origins to 17 and source keys in addresses to 11
    and 17;
  - check 11 (addresses) reports the addresses of Source, Item, Printed limit and Printed duration
    lines; a PRINTED origin or a Quote sub-line is check 17, a Printed line is check 14;
  - check 17 (origins present) leaves to their own checks the origins of short texts (16), of Why on a
    changed, merged or new row (15), of Limit V (29), of Rule (30), of Duration, Role and Step (31), of
    Place (34), and a Printed limit or Printed duration whose Limit or Duration lines are all none
    without an origin (21, 22);
  - check 25 leaves a step row in a reminder list to 24; check 24 leaves a header row with Label to 28
    and with Limit, Rule or Duration to 29, and a sub-step without its own tick to 27.
A check that depends on another one (the text of an address that does not resolve, the top parent of
a row whose Parent is missing) is skipped where the other one fails.
"""
import datetime, hashlib, json, pathlib, re, sys

REQ_FILE = 'REQUIREMENTS.md'
PLAN_FILE = 'docs/step-5/plan.md'
CLAIMS_FILE = 'docs/step-3/evidence/claims.json'
VALIDATIONS = 'VALIDATIONS.md'
NOT_SHEETS = ('FORMAT.md', VALIDATIONS)

# ------------------------------------------------------------------ shared grammar (FORMAT.md, "Tables of keys")
QM = r'\? \(Q\d+\)'
NUM = r'\d+(?:\.\d+)?'
DATE = r'\d{4}-\d{2}-\d{2}'
UNIT = r'(?:mV|V|bar|%|s|min|h|months|years)'
LEVEL = r'(?:info|warning|critical)'
WORD = r'(?:at or below|at or above|below|above)'
ROLE = r'(?:negative check|positive check|pre-breathe)'
TYPE = r'(?:number|choice|text|date|cell millivolts in air|cell millivolts in oxygen|battery B\d+)'
KEY = r'[A-Z]+'


def q(x):
    """x, or ? (Qn) in its place."""
    return f'(?:{x}|{QM})'


LIMIT = f'{q(LEVEL)} when {q(WORD)} {q(NUM)} {q(UNIT)}'
VALUE = f'{q(TYPE)}, {q(UNIT + "|none")}, {q("required|optional")}(?:, per cell)?'
HOLDS = f'{q(TYPE + "|linearity")}, {q(UNIT + "|none")}(?:, {q("required|optional")})?'
DURATION = f'(?:{q(NUM)} {q("s|min")}|default), {q("minimum|maximum")}, keep going {q("yes|no")}(?:, for {ROLE})?'
HARDWARE = r'(?:always|O\d+|not O\d+)'


def rule_re(ident):
    i = q(ident)
    return (f'{q(LEVEL)} when (?:{i} {q(WORD)} {i}|{i} more than {q(NUM)} {q(UNIT)} from {i}'
            f'|{i} {q(NUM)} {q(UNIT)} or more from {i})')


ADDRESS = re.compile(r'(?P<key>[A-Z]+) (?:(?P<item>S\d+\.\d+)(?: (?P<form>part|sub) "(?P<t1>.*)"| "(?P<t2>.*)")?'
                     r'|(?P<kind>header|section|table|other) "(?P<t3>.*)")|(?P<m>M\d+)')
ORIGIN = re.compile(r'REQ "(?P<req>.*)"|ANSWER A(?P<a>\d+)(?: (?P<al>[a-z]))?|ANSWER P(?P<p>\d+)|ANSWER Q(?P<q>\d+)'
                    r'|ANSWER (?P<bid>[A-Z]+\d+(?:\.[a-z])?) (?P<bdate>' + DATE + r')|ANSWER (?P<akey>[A-Z]+) "(?P<atext>.*)"'
                    r'|PRINTED (?P<addr>.*)|MANUAL (?P<man>M\d+)|(?P<prop>PROPOSED)')
PLACEHOLDER = re.compile(r'\{([^{}]*)\}')
QM_ANY = re.compile(r'\? \(Q(\d+)\)')

# Kinds of sheet, the codes of their identifiers (order of "Identifiers") and the order of their parts.
CODES = {'unit': ['L', 'S', 'R', 'V', 'Q', 'O', 'B', 'W', 'C', 'M', 'N'],
         'cell types': ['CT', 'LV', 'WD', 'WP', 'GR', 'Q'],
         'application texts': ['TX', 'Q']}
# Headings: regex -> (block type, level, parent block types). The identifier is group 1 when there is one.
HEADINGS = {
    'unit': [(r'# Content sheet: (.+)', 'head', None), (r'## Sources', 'sources', None),
             (r'### Source (\S+)', 'source', 'sources'), (r'### Quote (M\d+)', 'quote', 'sources'),
             (r'## Model', 'model', None), (r'### Option (O\d+)', 'option', 'model'),
             (r'### Battery (B\d+)', 'battery', 'model'), (r'## Worksheet (W\d+)', 'worksheet', None),
             (r'### Column (C\d+)', 'column', 'worksheet'), (r'## List (L\d+)', 'list', None),
             (r'### Section (S\d+)', 'section', 'list'), (r'#### (R\d+)', 'row', 'list section'),
             (r'## Source items that are not a row', 'npart', None), (r'### (N\d+)', 'nblock', 'npart'),
             (r'## Questions for Arnaud', 'qpart', None), (r'### (Q\d+)', 'question', 'qpart'),
             (r'## Validation', 'validation', None)],
    'cell types': [(r'# Content sheet: (.+)', 'head', None), (r'## Cell types', 'ctpart', None),
                   (r'### Cell type (CT\d+)', 'celltype', 'ctpart'), (r'## Levels', 'lvpart', None),
                   (r'### Level (LV\d+)', 'level', 'lvpart'), (r'## Worksheet definition (WD\d+)', 'wd', None),
                   (r'### Part (WP\d+)', 'part', 'wd'), (r'## General rules', 'grpart', None),
                   (r'### General rule (GR\d+)', 'grule', 'grpart'), (r'## Questions for Arnaud', 'qpart', None),
                   (r'### (Q\d+)', 'question', 'qpart'), (r'## Validation', 'validation', None)],
    'application texts': [(r'# Content sheet: (.+)', 'head', None), (r'## Texts', 'txpart', None),
                          (r'### Text (TX\d+)', 'text', 'txpart'), (r'## Questions for Arnaud', 'qpart', None),
                          (r'### (Q\d+)', 'question', 'qpart'), (r'## Validation', 'validation', None)],
}
PART_ORDER = {'unit': r'head sources model (worksheet )*(list )+npart qpart (validation )?',
              'cell types': r'head ctpart lvpart (wd )*grpart qpart (validation )?',
              'application texts': r'head txpart qpart (validation )?'}
BLOCK_CODE = {'list': 'L', 'section': 'S', 'row': 'R', 'question': 'Q', 'option': 'O', 'battery': 'B',
              'worksheet': 'W', 'column': 'C', 'quote': 'M', 'nblock': 'N', 'celltype': 'CT', 'level': 'LV',
              'wd': 'WD', 'part': 'WP', 'grule': 'GR', 'text': 'TX'}
WITH_ARNAUD = {'source', 'model', 'option', 'battery', 'worksheet', 'column', 'list', 'section', 'row', 'nblock',
               'question', 'celltype', 'level', 'wd', 'part', 'grule', 'text'}

# ------------------------------------------------------------------ tables of keys
# Each key: (name, rank, origin, repeated). Keys of equal rank may alternate. origin is one of
# 'no', 'yes', 'quoted' (when quoted), 'unless_qm', 'unless_whole_qm', 'moved', 'optional', 'none_printed',
# 'not_qm', 'kept'. A key named 'X V' carries a value identifier. Questions, History and Arnaud are
# added to every block that has an Arnaud: line.
T = {
    'head': [('Sheet', 0, 'no', 0), ('Format', 1, 'no', 0), ('Last numbers', 2, 'no', 0), ('Removed', 3, 'no', 0)],
    'source': [('Document', 0, 'yes', 0), ('Revision', 1, 'quoted', 0), ('File', 2, 'no', 0), ('Address', 3, 'no', 0),
               ('SHA-256', 4, 'no', 0), ('Transcription', 5, 'no', 0)],
    'quote': [('From', 0, 'no', 0), ('Page', 1, 'no', 0), ('Text', 2, 'no', 0), ('Evidence', 3, 'no', 0)],
    'model': [('Id', 0, 'no', 0), ('Name', 1, 'yes', 0), ('Cells allowed', 2, 'unless_qm', 0),
              ('Cells by default', 3, 'unless_qm', 0)],
    'option': [('Name', 0, 'yes', 0)], 'battery': [('Name', 0, 'yes', 0)],
    'worksheet': [('Title', 0, 'quoted', 0), ('Definition', 1, 'no', 0), ('Rule', 2, 'yes', 1), ('Shows', 3, 'no', 0)],
    'column': [('Label', 0, 'quoted', 0), ('Part', 1, 'yes', 0), ('Filled', 2, 'unless_qm', 0), ('Holds', 3, 'no', 0),
               ('Formula', 4, 'unless_qm', 0), ('Shown', 5, 'unless_qm', 0), ('Printed limit', 6, 'no', 1),
               ('Limit', 7, 'unless_whole_qm', 1)],
    'list': [('Title', 0, 'quoted', 0), ('Kind', 1, 'no', 0), ('Version', 2, 'no', 0), ('Made from', 3, 'no', 0),
             ('Shown after', 4, 'not_qm', 0)],
    'section': [('Title', 0, 'quoted', 0)],
    'row': [('Kind', 0, 'no', 0), ('Parent', 1, 'no', 0), ('Text', 2, 'no', 1), ('Source', 3, 'no', 1),
            ('Printed', 3, 'no', 1), ('Why', 4, 'yes', 0), ('Place', 5, 'moved', 0), ('Field', 6, 'no', 0),
            ('Step', 7, 'optional', 0), ('Role', 8, 'unless_qm', 1), ('Value', 9, 'no', 1), ('Value V', 9, 'unless_whole_qm', 1),
            ('Label V', 9, 'quoted', 1), ('Option V', 9, 'yes', 1), ('Printed limit', 10, 'no', 1),
            ('Limit', 11, 'none_printed', 1), ('Limit V', 11, 'limit_v', 1), ('Rule', 12, 'yes', 1),
            ('Printed duration', 13, 'no', 1), ('Duration', 14, 'duration', 1), ('Hardware', 15, 'no', 0),
            ('Fills', 16, 'no', 0), ('Worksheet', 17, 'no', 0), ('Shows', 18, 'no', 0)],
    'nblock': [('Item', 0, 'no', 0), ('Printed', 1, 'no', 0), ('Kept', 2, 'kept', 0)],
    'question': [('About', 0, 'no', 0), ('Question', 1, 'no', 0)],
    'validation': [('Validated by Arnaud on', 0, 'no', 0), ('His words', 1, 'no', 0), ('Fingerprint', 2, 'no', 0)],
    'celltype': [('Name', 0, 'yes', 0), ('Kind', 1, 'unless_qm', 0)],
    'level': [('Cell type', 0, 'no', 0), ('Quantity', 1, 'no', 0), ('Limit', 2, 'unless_whole_qm', 0)],
    'wd': [('What', 0, 'no', 0), ('Shows', 1, 'no', 0)],
    'part': [('Filled', 0, 'unless_qm', 0), ('Holds', 1, 'no', 0), ('Formula', 2, 'unless_qm', 0),
             ('Shown', 3, 'unless_qm', 0), ('Limit', 4, 'unless_whole_qm', 1)],
    'grule': [('What', 0, 'no', 0), ('Value', 1, 'unless_qm', 0), ('Kind', 2, 'unless_qm', 0), ('Default for', 3, 'no', 0)],
    'text': [('Text', 0, 'yes', 0), ('Shown', 1, 'no', 0), ('Placeholder', 2, 'no', 1)],
}
for _b in WITH_ARNAUD:
    if _b != 'question':
        T[_b] = T[_b] + [('Questions', 90, 'no', 0)]
    T[_b] = T[_b] + [('History', 91, 'no', 1), ('Arnaud', 92, 'no', 0)]
REQUIRED = {'head': ['Sheet', 'Format', 'Last numbers', 'Removed'],
            'source': ['Document', 'Revision', 'Transcription'], 'quote': ['From', 'Page', 'Text', 'Evidence'],
            'model': ['Id', 'Name', 'Cells allowed', 'Cells by default'], 'option': ['Name'], 'battery': ['Name'],
            'worksheet': ['Title', 'Definition'], 'column': ['Label'], 'list': ['Title', 'Kind', 'Version', 'Made from'],
            'section': ['Title'], 'row': ['Kind'], 'nblock': ['Item', 'Kept'], 'question': ['About', 'Question'],
            'celltype': ['Name', 'Kind'], 'level': ['Cell type', 'Quantity', 'Limit'], 'wd': ['What'], 'part': ['Filled'],
            'grule': ['What', 'Value'], 'text': ['Text', 'Shown'], 'validation': []}
for _b in WITH_ARNAUD:
    REQUIRED[_b] = REQUIRED[_b] + ['Arnaud']
# Free text: the script reads nothing in it (FORMAT.md, "Texts, ? and none"). Shown is free only where its
# table says "free text" (the Text block); in a Part or a Column it has a grammar.
FREE = {'Question', 'Why', 'What', 'Page', 'Placeholder', 'Arnaud'}
SUB_KEYS = ('Origin', 'Hardware', 'Quote')
# Keys of a row that only a step, or a sub-step with its own tick, may have (FORMAT.md, "Sub-steps").
TICK_KEYS = ['Role', 'Value', 'Value V', 'Label V', 'Option V', 'Printed limit', 'Limit', 'Limit V', 'Rule',
             'Printed duration', 'Duration', 'Fills']
ROW_KINDS_OF = {'Parent': {'sub-step', 'note'}, 'Text': 'not worksheet', 'Source': 'not worksheet',
                'Printed': 'not worksheet', 'Why': 'not worksheet', 'Place': 'not header', 'Field': {'header'},
                'Hardware': 'not header', 'Worksheet': {'worksheet'}, 'Shows': 'not header'}
QUANTITY_UNITS = {'age from installation': ('months', 'years'), 'age from manufacture': ('months', 'years'),
                  'millivolts in air': ('mV',), 'millivolts in oxygen': ('mV',), 'linearity': ('%',)}
TYPE_UNITS = {'number': UNIT[3:-1].split('|') + ['none'], 'choice': ['none'], 'text': ['none'], 'date': ['none'],
              'cell millivolts in air': ['mV'], 'cell millivolts in oxygen': ['mV'], 'battery': ['V', '%']}


# ------------------------------------------------------------------ reading a sheet
class Line:
    def __init__(self, n, raw):
        self.n, self.raw, self.subs = n, raw, []
        self.key = self.ident = self.value = None


class Block:
    def __init__(self, btype, ident, n, raw, parent):
        self.btype, self.ident, self.n, self.raw, self.parent = btype, ident, n, raw, parent
        self.lines, self.children = [], []

    @property
    def name(self):
        if self.btype == 'source': return f'Source {self.ident}'
        if self.btype == 'model': return 'Model'
        if self.btype in BLOCK_CODE: return self.ident
        return self.raw

    def get(self, key):
        return [l for l in self.lines if l.key == key]

    def one(self, key):
        x = self.get(key)
        return x[0] if x else None

    def val(self, key):
        x = self.one(key)
        return x.value if x else None


def split_key(text):
    for pat, name in ((r'(Value|Label|Limit) (V\d+)', None), (r'Option (V\d+\.[a-z])', 'Option'),
                      (r'Placeholder (\{[^{}]*\})', 'Placeholder')):
        m = re.fullmatch(pat, text)
        if m:
            if name == 'Option': return 'Option V', m.group(1)
            if name == 'Placeholder': return 'Placeholder', m.group(1)
            return m.group(1) + ' V', m.group(2)
    return text, None


def unquote(v):
    m = re.fullmatch(r'"(.*)"', v or '')
    return m.group(1) if m else None


def first_quoted(s):
    """In a transcription, a quoted string runs from a double quote to the next one."""
    m = re.search(r'"([^"]*)"', s)
    return m.group(1) if m else None


def valid_date(s):
    if not re.fullmatch(DATE, s or ''): return False
    try: datetime.date.fromisoformat(s)
    except ValueError: return False
    return True


# ------------------------------------------------------------------ reading a transcription
class Transcription:
    def __init__(self, path):
        raw = path.read_text(encoding='utf-8').replace('`', '')
        self.text = raw
        L = self.lines = raw.split('\n')
        self.items, self.order = {}, []
        heads = [i for i, l in enumerate(L) if l.startswith('#')]
        for k, i in enumerate(heads):
            m = re.fullmatch(r'### (S\d+\.\d+)\s*', L[i])
            if not m: continue
            end = heads[k + 1] if k + 1 < len(heads) else len(L)
            body = L[i + 1:end]
            text = next((first_quoted(l) for l in body if l.startswith('- Text:')), None)
            self.items[m.group(1)] = {'body': body, 'text': text, 'sub': self._subs(body),
                                      'limits': self._entries(body, ('- Printed limits:', '- Accepted range in the page script:')),
                                      'durations': self._entries(body, ('- Printed durations:',)),
                                      'values': self._entries(body, ('- Values to write:',))}
            self.order.append(m.group(1))
        parts = self._parts()
        self.header = '\n'.join(parts.get('## Header fields', []))
        self.header_labels = [first_quoted(l) for l in parts.get('## Header fields', []) if l.startswith('- "')]
        self.answers = '\n'.join(parts.get('## Answers from Arnaud', []))
        self.sections = [l for l in L if l.startswith('## Section:')]
        self.tables = self._tables()
        self.other = self._other(parts)

    def _parts(self):
        out, cur = {}, None
        for l in self.lines:
            if l.startswith('## ') or l.startswith('# '):
                cur = l.strip(); out.setdefault(cur, []); continue
            if cur: out[cur].append(l)
        return out

    @staticmethod
    def _subs(body):
        out, inside = [], False
        for l in body:
            if l.startswith('- '):
                inside = l.startswith('- Sub-items'); continue
            if inside and l.lstrip().startswith('- "'):
                out.append(first_quoted(l))
        return out

    @staticmethod
    def _entries(body, prefixes):
        for k, l in enumerate(body):
            p = next((p for p in prefixes if l.startswith(p)), None)
            if p is None: continue
            v = l[len(p):].strip()
            if v.startswith('none'): return []
            if v: return [v]
            out = []
            for x in body[k + 1:]:
                if x.startswith('- '): break
                if x.startswith('  - '): out.append(x[4:])
            return out
        return []

    def _tables(self):
        out, L = [], self.lines
        for i, l in enumerate(L):
            if not l.startswith('Table'): continue
            titles = re.findall(r'"([^"]*)"', l)
            k = i + 1
            while k < len(L) and L[k].strip() == '': k += 1
            cells = []
            while k < len(L) and L[k].startswith('|'):
                row = [c.strip() for c in L[k].strip().strip('|').split('|')]
                if not all(re.fullmatch(r':?-+:?', c) for c in row): cells += row
                k += 1
            out.append((titles, cells))
        return out

    def _other(self, parts):
        L, regions = self.lines, []
        first = next((i for i, l in enumerate(L) if l.startswith('## Section:')), len(L))
        cur = None
        keep = []
        for l in L[:first]:
            if l.startswith('## '): cur = l.strip()
            if cur != '## Header fields': keep.append(l)
        regions.append('\n'.join(keep))
        for i, l in enumerate(L):
            if l.startswith('## Section:'):
                k, chunk = i + 1, []
                while k < len(L) and not re.match(r'#{2,3} ', L[k]): chunk.append(L[k]); k += 1
                regions.append('\n'.join(chunk))
        for p in ('## Printed calculations', '## Other printed text'):
            regions.append('\n'.join(parts.get(p, [])))
        return regions

    def table(self, title):
        return [t for t in self.tables if title in t[0]]


# ------------------------------------------------------------------ the sheet
class Sheet:
    def __init__(self, path, root='.'):
        self.path = pathlib.Path(path)
        self.root = pathlib.Path(root)
        self.name = self.path.name
        self.kind = {'cell-types.md': 'cell types', 'app-texts.md': 'application texts'}.get(self.name, 'unit')
        self.failures, self.notes = [], []
        self._cache = {}

    # -------------------------------------------------- output
    def fail(self, n, line, block, msg):
        self.failures.append((n, line, block.name if isinstance(block, Block) else (block or '-'), msg))

    def note(self, n, line, block, msg, kind='not checked'):
        self.notes.append((kind, n, line, block.name if isinstance(block, Block) else (block or '-'), msg))

    def report(self, out=sys.stdout):
        for kind, n, line, b, msg in self.notes:
            print(f'{self.path}:{line}: {kind}: check {n} [{b}]: {msg}', file=out)
        for n, line, b, msg in sorted(self.failures, key=lambda f: (f[1], f[0])):
            print(f'{self.path}:{line}: check {n} [{b}]: {msg}', file=out)

    # -------------------------------------------------- files of the repository
    def rfile(self, rel):
        if rel not in self._cache:
            p = self.root / rel
            self._cache[rel] = p.read_text(encoding='utf-8') if p.is_file() else None
        return self._cache[rel]

    def transcription(self, key):
        b = self.sources.get(key)
        if not b: return None
        rel = b.val('Transcription')
        if not rel: return None
        ck = ('T', rel)
        if ck not in self._cache:
            p = self.root / rel
            self._cache[ck] = Transcription(p) if p.is_file() else None
        return self._cache[ck]

    def sibling(self, name):
        ck = ('S', name)
        if ck not in self._cache:
            p = self.path.parent / name
            if not p.is_file(): self._cache[ck] = None
            else:
                s = Sheet(p, self.root)
                s.raw_lines = p.read_text(encoding='utf-8').split('\n')
                s.parse()
                self._cache[ck] = s
        return self._cache[ck]

    # -------------------------------------------------- run
    def check(self, upto=39):
        data = self.path.read_bytes()
        self.data = data
        self.check_1(data)
        if self.failures: return self
        self.raw_lines = data.decode('utf-8').split('\n')[:-1]
        self.check_2()
        if self.failures: return self
        self.parse()
        for n in range(3, upto + 1):
            getattr(self, f'check_{n}')()
        return self

    # -------------------------------------------------- parsing
    def parse(self):
        self.blocks, self.lines_by_n = [], {}
        heads = HEADINGS[self.kind]
        cur, parents = None, {}
        self.unknown_headings, self.orphans = [], []
        for n, raw in enumerate(self.raw_lines, 1):
            if raw.startswith('#'):
                for pat, bt, par in heads:
                    m = re.fullmatch(pat, raw)
                    if m:
                        ident = m.group(1) if m.groups() else None
                        p = None
                        if par:
                            p = next((parents[x] for x in ('section', 'list', 'worksheet', 'model', 'sources', 'npart',
                                                           'qpart', 'ctpart', 'lvpart', 'wd', 'grpart', 'txpart')
                                      if x in par.split() and x in parents), None)
                        cur = Block(bt, ident, n, raw, p)
                        if p: p.children.append(cur)
                        self.blocks.append(cur)
                        if par is None:
                            parents = {bt: cur}
                        elif bt in ('list', 'section', 'worksheet', 'model', 'wd'):
                            parents[bt] = cur
                        if bt == 'list': parents.pop('section', None)
                        if bt == 'section': parents['section'] = cur
                        break
                else:
                    self.unknown_headings.append((n, raw))
                    cur = None
                continue
            if raw == '': continue
            sub = raw.startswith('  - ')
            m = re.fullmatch(r'(?:  )?- ([^:]+):(?: (.*))?', raw)
            if m is None: continue   # check 2
            line = Line(n, raw)
            line.key, line.ident = split_key(m.group(1)) if not sub else (m.group(1), None)
            line.value = m.group(2) if m.group(2) is not None else ''
            line.sub = sub
            self.lines_by_n[n] = line
            if cur is None:
                self.orphans.append(line); continue
            if sub:
                if cur.lines: cur.lines[-1].subs.append(line)
                else: self.orphans.append(line)
            else:
                cur.lines.append(line)
        self.by_type = {}
        for b in self.blocks: self.by_type.setdefault(b.btype, []).append(b)
        self.sources = {}
        for b in self.by_type.get('source', []): self.sources.setdefault(b.ident, b)
        self.ids = {}
        for b in self.blocks:
            if b.btype in BLOCK_CODE and b.ident: self.ids.setdefault(b.ident, b)
        self.values = {}   # V<n> -> (row, line)
        for r in self.by_type.get('row', []):
            for l in r.get('Value V'):
                self.values.setdefault(l.ident, (r, l))
        self.head = (self.by_type.get('head') or [None])[0]
        self.model = (self.by_type.get('model') or [None])[0]
        self.validation = (self.by_type.get('validation') or [None])[0]

    # -------------------------------------------------- helpers
    def rows(self):
        return self.by_type.get('row', [])

    def kind_of(self, r):
        return r.val('Kind')

    def row_list(self, r):
        p = r.parent
        while p is not None and p.btype != 'list': p = p.parent
        return p

    def top_parent(self, r, seen=None):
        rows = {x.ident: x for x in self.rows()}
        seen = set()
        while r.val('Parent') and r.ident not in seen:
            seen.add(r.ident)
            nxt = rows.get(r.val('Parent'))
            if nxt is None: return None
            r = nxt
        return r

    def own_tick(self, r):
        k = self.kind_of(r)
        if k == 'step': return True
        return k == 'sub-step' and r.val('Step') in ('mandatory', 'optional')

    def has_origin(self, l):
        return any(s.key == 'Origin' for s in l.subs)

    def origins(self, l):
        return [s for s in l.subs if s.key == 'Origin']

    def is_free(self, block, line):
        if line.key in FREE: return True
        return line.key == 'Shown' and block.btype == 'text'

    def address(self, s):
        m = ADDRESS.fullmatch(s or '')
        if not m: return None
        d = m.groupdict()
        d['text'] = d['t1'] if d['t1'] is not None else d['t2'] if d['t2'] is not None else d['t3']
        return d

    def resolve(self, a):
        """None when the address resolves, else what is wrong. a is a parsed address."""
        if a['m']:
            return None if a['m'] in self.ids and self.ids[a['m']].btype == 'quote' else f'no Quote block {a["m"]}'
        if a['key'] not in self.sources: return f'no Source block {a["key"]}'
        t = self.transcription(a['key'])
        if t is None: return f'the transcription of {a["key"]} is missing'
        x = a['text']
        if a['item']:
            it = t.items.get(a['item'])
            if it is None: return f'{a["key"]} has no item {a["item"]}'
            if a['form'] == 'part':
                return None if it['text'] is not None and x in it['text'] else f'"{x}" is not in the text of {a["item"]}'
            if a['form'] == 'sub':
                return None if x in it['sub'] else f'"{x}" is not a sub-item of {a["item"]}'
            if x is not None:
                return None if x in '\n'.join(it['body']) else f'"{x}" is not in the block of {a["item"]}'
            return None if it['text'] is not None else f'{a["item"]} has no Text line'
        k = a['kind']
        if k == 'header': return None if x in t.header else f'"{x}" is not in the header fields'
        if k == 'section': return None if any(x in h for h in t.sections) else f'no section heading holds "{x}"'
        if k == 'table': return None if t.table(x) else f'no table titled "{x}"'
        if k == 'other': return None if any(x in r for r in t.other) else f'"{x}" is not in the other printed text'
        return 'unknown address'

    def address_text(self, a):
        """The string the address names (FORMAT.md, "What the script checks")."""
        if a['m']:
            q = self.ids.get(a['m'])
            return unquote(q.val('Text')) if q else None
        if a['item'] and a['text'] is None:
            t = self.transcription(a['key'])
            it = t.items.get(a['item']) if t else None
            return it['text'] if it else None
        return a['text']

    def source_lines(self, r):
        """(line, status, parsed address or None) for each Source line of a row."""
        out = []
        for l in r.get('Source'):
            m = re.fullmatch(r'(as printed|changed|merged), (.*)', l.value)
            if m: out.append((l, m.group(1), self.address(m.group(2))))
            elif l.value == 'new': out.append((l, 'new', None))
        return out

    def all_lines(self, block):
        for l in block.lines:
            yield l
            yield from l.subs

    # ================================================== The file
    def check_1(self, data):
        try:
            text = data.decode('utf-8')
        except UnicodeDecodeError as e:
            self.fail(1, 1, None, f'not valid UTF-8 ({e})'); return
        if text.startswith('\ufeff'): self.fail(1, 1, None, 'byte order mark')
        for n, l in enumerate(text.split('\n'), 1):
            if '\r' in l: self.fail(1, n, None, 'carriage return')
            if '\t' in l: self.fail(1, n, None, 'tab')
            if l.endswith(' '): self.fail(1, n, None, 'space at the end of the line')
        if not text.endswith('\n') or text.endswith('\n\n'):
            self.fail(1, text.count('\n') + 1, None, 'the file does not end with exactly one line feed')

    def check_2(self):
        prev = 'empty'
        for n, l in enumerate(self.raw_lines, 1):
            if l == '': kind = 'empty'
            elif re.fullmatch(r'#{1,6} \S.*', l): kind = 'heading'
            elif re.fullmatch(r'- [^:]+:(?: .*)?', l): kind = 'key'
            elif re.fullmatch(r'  - [^:]+:(?: .*)?', l):
                kind = 'sub'
                if prev not in ('key', 'sub'): self.fail(2, n, None, 'a sub-line that follows no key line')
            else:
                kind = 'bad'; self.fail(2, n, None, 'neither empty, a heading, a key line nor a sub-line')
            prev = kind

    def check_3(self):
        for n, raw in self.unknown_headings: self.fail(3, n, None, f'heading not of a form of the format: {raw}')
        for l in self.orphans: self.fail(3, l.n, None, f'key line outside any block that has keys: {l.raw}')
        tops = [b for b in self.blocks if b.parent is None and HEADINGS_PARENT(self.kind, b.btype) is None]
        seq = ''.join(b.btype + ' ' for b in tops)
        if not re.fullmatch(PART_ORDER[self.kind], seq):
            self.fail(3, 1, None, f'the parts are not in the order of the format: {seq.strip()}')
        for b in self.blocks:
            par = HEADINGS_PARENT(self.kind, b.btype)
            if par and b.parent is None:
                self.fail(3, b.n, b, f'a {b.btype} block outside its part')
        # Quotes after Sources, Options before Batteries
        for b in self.by_type.get('sources', []):
            seen_q = False
            for c in b.children:
                if c.btype == 'quote': seen_q = True
                elif seen_q: self.fail(3, c.n, c, 'a Source block after a Quote block')
        for b in self.by_type.get('model', []):
            seen_b = False
            for c in b.children:
                if c.btype == 'battery': seen_b = True
                elif seen_b: self.fail(3, c.n, c, 'an Option block after a Battery block')
        for b in self.blocks:
            if b.btype not in T:
                for l in b.lines: self.fail(3, l.n, b, f'this part has no keys: {l.key}')
                continue
            if b.btype == 'validation': continue   # check 38
            self._keys_of_block(b)

    def _keys_of_block(self, b):
        table = {k: (rank, origin, rep) for k, rank, origin, rep in T[b.btype]}
        last, counts = -1, {}
        for l in b.lines:
            if l.key not in table:
                self.fail(3, l.n, b, f'key "{l.key}" is not in the table of this block'); continue
            if (l.ident is not None) != l.key.endswith(' V') and l.key != 'Placeholder':
                self.fail(3, l.n, b, f'key "{l.key}" with a wrong identifier'); continue
            rank, origin, rep = table[l.key]
            if l.key != 'History':
                if rank < last: self.fail(3, l.n, b, f'key "{l.key}" out of the order of the table')
                last = max(last, rank)
            elif any(x.key != 'Arnaud' and x.n > l.n for x in b.lines if x.key != 'History'):
                self.fail(3, l.n, b, 'History before another key of the block')
            counts[l.key] = counts.get(l.key, 0) + 1
            # sub-lines
            last_sub = ''
            for s in l.subs:
                ok = ((s.key == 'Origin' and (origin != 'no' or (b.btype == 'row' and l.key == 'Value' and l.value == 'none')))
                      or (s.key == 'Hardware' and b.btype == 'row' and l.key in ('Value V', 'Limit', 'Limit V'))
                      or (s.key == 'Quote' and b.btype == 'question' and l.key == 'Question'))
                if not ok: self.fail(3, s.n, b, f'sub-line "{s.key}" is not allowed under "{l.key}"')
                if s.key == 'Hardware' and last_sub == 'Origin':
                    self.fail(3, s.n, b, 'a Hardware sub-line after an Origin sub-line')
                last_sub = s.key
        counted_elsewhere = {'Limit', 'Duration', 'Label V', 'Value', 'Value V', 'History'}
        for k, c in counts.items():
            if c > 1 and not table[k][2] and not (b.btype == 'row' and k in counted_elsewhere):
                self.fail(3, b.get(k)[1].n, b, f'key "{k}" is repeated')
        if b.btype == 'row':
            self._value_group(b)
        for k in REQUIRED.get(b.btype, []):
            if k not in counts: self.fail(3, b.n, b, f'required key "{k}" is missing')
        # conditional requirements that no later check names
        if b.btype == 'list' and b.val('Kind') == 'reminder' and 'Shown after' not in counts:
            self.fail(3, b.n, b, 'a reminder list without "Shown after"')
        if b.btype == 'nblock':
            a = self.address(b.val('Item'))
            if a and a['item'] and a['text'] is None and 'Printed' not in counts:
                self.fail(3, b.n, b, 'a whole item without its "Printed" line')
        if b.btype == 'part' and b.val('Filled') != 'printed' and 'Holds' not in counts:
            self.fail(3, b.n, b, 'required key "Holds" is missing')
        if b.btype == 'grule':
            v = b.val('Value') or ''
            if (re.fullmatch(f'{NUM} (s|min)', v) or b.one('Default for')) and 'Kind' not in counts:
                self.fail(3, b.n, b, 'a duration without "Kind"')
        if b.btype == 'worksheet' and b.get('Rule') and b.val('Definition') != 'printed table':
            self.fail(3, b.get('Rule')[0].n, b, '"Rule" is only allowed with "printed table"')
        if b.btype == 'text':
            names = PLACEHOLDER.findall(unquote(b.val('Text')) or '')
            have = [l.ident for l in b.get('Placeholder')]
            for x in names:
                if '{' + x + '}' not in have: self.fail(3, b.n, b, f'no "Placeholder {{{x}}}" line')
            for h in have:
                if h[1:-1] not in names: self.fail(3, b.n, b, f'"Placeholder {h}" names no placeholder of the text')

    def _value_group(self, b):
        cur, label_seen = None, False
        for l in b.lines:
            if l.key == 'Value V': cur, label_seen = l.ident, False
            elif l.key == 'Label V':
                if l.ident != cur: self.fail(3, l.n, b, f'"Label {l.ident}" is not directly after its Value line')
                label_seen = True
            elif l.key == 'Option V':
                if l.ident.split('.')[0] != cur or not label_seen:
                    self.fail(3, l.n, b, f'"Option {l.ident}" is not after the Label line of its value')

    # -------------------------------------------------- 4: grammar
    def grammar(self, b, l):
        k, v, bt = l.key, l.value, b.btype
        QMf = f'(?:{QM})'
        quoted = r'".*"'
        g = {
            ('head', 'Sheet'): '(?:unit|cell types|application texts)', ('head', 'Format'): r'\d+',
            ('head', 'Removed'): r'none|[A-Z]+\d+(?:\.[a-z])?(?:, [A-Z]+\d+(?:\.[a-z])?)*',
            ('source', 'Document'): quoted, ('source', 'Revision'): f'{quoted}|none printed',
            ('source', 'File'): r'[^/\s].*', ('source', 'Address'): r'https?://\S+', ('source', 'SHA-256'): r'.+',
            ('source', 'Transcription'): r'[^/\s].*',
            ('quote', 'From'): KEY, ('quote', 'Text'): quoted, ('quote', 'Evidence'): r'claims [a-z0-9-]+|transcription',
            ('model', 'Id'): r'[a-z][a-z0-9-]*', ('model', 'Name'): quoted,
            ('model', 'Cells allowed'): q(r'\d+(?:, \d+)*'), ('model', 'Cells by default'): q(r'\d+'),
            ('option', 'Name'): q(quoted), ('battery', 'Name'): q(quoted),
            ('worksheet', 'Title'): q(quoted + '|none'), ('worksheet', 'Definition'): q(r'WD\d+|printed table'),
            ('worksheet', 'Rule'): q(rule_re(r'C\d+')),
            ('column', 'Label'): q(quoted + '|none'), ('column', 'Part'): q(r'WP\d+'),
            ('column', 'Rule'): q(rule_re(r'C\d+')),
            ('list', 'Title'): q(quoted), ('list', 'Kind'): q('checklist|reminder'), ('list', 'Version'): r'[1-9]\d*',
            ('list', 'Made from'): f'{KEY}(?:, {KEY})*', ('list', 'Shown after'): q(r'L\d+(?:, L\d+)*'),
            ('section', 'Title'): q(quoted + '|none'),
            ('row', 'Kind'): 'step|sub-step|note|reminder|header|worksheet', ('row', 'Parent'): r'R\d+',
            ('row', 'Text'): quoted, ('row', 'Printed'): KEY + r' S\d+\.\d+ ".*"', ('row', 'Place'): q('moved'),
            ('row', 'Field'): 'diver|date|location|buddy|other', ('row', 'Role'): q(ROLE),
            ('row', 'Value'): q('none'), ('row', 'Value V'): q(VALUE), ('row', 'Label V'): q(quoted + '|none'),
            ('row', 'Option V'): q(quoted), ('row', 'Limit'): q('none'), ('row', 'Limit V'): q(LIMIT + '|none'),
            ('row', 'Rule'): q(rule_re(r'V\d+')), ('row', 'Duration'): f'none|{QM}|{DURATION}',
            ('row', 'Hardware'): q(HARDWARE), ('row', 'Fills'): r'W\d+ C\d+(?:, C\d+)*', ('row', 'Worksheet'): r'W\d+',
            ('nblock', 'Printed'): KEY + r' S\d+\.\d+ ".*"', ('nblock', 'Kept'): q('no'),
            ('validation', 'Validated by Arnaud on'): DATE, ('validation', 'His words'): quoted,
            ('validation', 'Fingerprint'): r'sha256:[0-9a-f]{64}',
            ('celltype', 'Name'): q(quoted), ('celltype', 'Kind'): q('galvanic|solid state'),
            ('level', 'Cell type'): q(r'CT\d+|all'),
            ('level', 'Quantity'): '|'.join(QUANTITY_UNITS), ('level', 'Limit'): q(LIMIT),
            ('grule', 'Value'): q(f'{NUM} {UNIT}|{NUM}|{LEVEL}'), ('grule', 'Kind'): q('minimum|maximum'),
            ('grule', 'Default for'): 'negative check|positive check', ('text', 'Text'): q(quoted),
        }
        for part_bt in ('part', 'column'):
            ident = r'WP\d+' if part_bt == 'part' else r'C\d+'
            g[(part_bt, 'Filled')] = q('by the diver|by the application|printed')
            g[(part_bt, 'Holds')] = q(HOLDS)
            g[(part_bt, 'Formula')] = q(f'{q(ident)} divided by (?:{q(ident)}|{NUM})')
            g[(part_bt, 'Shown')] = f'{q(r"\d+")} decimals, {q("cut|rounded")}'
            g[(part_bt, 'Limit')] = q(LIMIT)
        if k in ('Questions',): return re.fullmatch(r'Q\d+(?:, Q\d+)*', v)
        if k == 'Shows': return re.fullmatch(r'TX\d+(?:, TX\d+)*', v)
        if k == 'Step':
            ok = q('mandatory|optional') if self.kind_of(b) != 'sub-step' else q('mandatory|optional|none')
            return re.fullmatch(ok, v)
        if k == 'Source': return re.fullmatch(r'new', v) or ((m := re.fullmatch(r'(?:as printed|changed|merged), (.*)', v))
                                                           and self.address(m.group(1)))
        if k == 'Item': return (a := self.address(v)) and not a['m']
        if k in ('Printed limit', 'Printed duration'):
            a = self.address(v)
            return a and not a['m'] and a['text'] is not None and a['kind'] not in ('table', 'section')
        if bt == 'question' and k == 'About':
            return re.fullmatch(r'(?:Model|[A-Z]+\d+(?:\.[a-z])?|[A-Z]+)(?:, (?:Model|[A-Z]+\d+(?:\.[a-z])?|[A-Z]+))*', v)
        if bt == 'head' and k == 'Last numbers':
            toks = v.split(' ')
            codes = [re.fullmatch(r'([A-Z]+)(\d+)', t) for t in toks]
            return all(codes) and [c.group(1) for c in codes] == CODES[self.kind]
        if bt == 'level' and k == 'Limit' and re.fullmatch(LIMIT, v):
            m = re.fullmatch(f'.* ({UNIT})', v)
            qty = b.val('Quantity')
            if m and qty in QUANTITY_UNITS and m.group(1) not in QUANTITY_UNITS[qty]: return False
        pat = g.get((bt, k))
        if pat is None: return True
        return re.fullmatch(pat, v)

    def check_4(self):
        for b in self.blocks:
            if b.btype not in T: continue
            for l in b.lines:
                free = self.is_free(b, l)
                if l.key == 'History': continue   # check 37
                if not free and l.key in dict((x[0], 1) for x in T[b.btype]) and not self.grammar(b, l):
                    self.fail(4, l.n, b, f'"{l.key}" does not have the grammar of its table: {l.value}')
                if not free: self._quotes_and_qm(b, l)
                for s in l.subs:
                    if s.key in ('Origin', 'Quote'):
                        m = ORIGIN.fullmatch(s.value)
                        if not m or (m.group('addr') is not None and not self.address(m.group('addr'))) \
                                or (s.key == 'Quote' and m.group('prop')):
                            self.fail(4, s.n, b, f'"{s.key}" is not an origin of the format: {s.value}')
                    elif s.key == 'Hardware' and not re.fullmatch(q(HARDWARE), s.value):
                        self.fail(4, s.n, b, f'"Hardware" does not have its grammar: {s.value}')
                    self._quotes_and_qm(b, s)

    def _quotes_and_qm(self, b, l):
        v = l.value
        if '"' in v and (v.count('"') < 2 or not v.endswith('"')):
            self.fail(4, l.n, b, 'something follows the quoted string, or a double quote is alone')
        if b.btype == 'validation' and l.key == 'His words': return
        for m in re.finditer(r'\?', v):
            if not re.match(r'\? \(Q\d+\)', v[m.start():]):
                self.fail(4, l.n, b, '"?" not followed by " (Q<number>)"'); break

    # -------------------------------------------------- 5
    def check_5(self):
        h = self.head
        if not h: return
        if h.val('Sheet') is not None and h.val('Sheet') != self.kind:
            self.fail(5, h.one('Sheet').n, h, f'"Sheet" must be "{self.kind}" in {self.name}')
        if h.val('Format') is not None and h.val('Format') != '2':
            self.fail(5, h.one('Format').n, h, '"Format" must be 2')

    # ================================================== Identifiers
    def check_6(self):
        seen = {}
        for b in self.blocks:
            if b.btype in BLOCK_CODE and b.ident:
                if b.ident in seen: self.fail(6, b.n, b, f'{b.ident} heads two blocks')
                seen[b.ident] = b
        vals = {}
        for r in self.rows():
            for l in r.get('Value V'):
                if l.ident in vals or l.ident in seen: self.fail(6, l.n, r, f'{l.ident} heads two Value lines')
                vals[l.ident] = l
        keys = {}
        for b in self.by_type.get('source', []):
            if b.ident in keys: self.fail(6, b.n, b, f'two Source blocks have the key {b.ident}')
            keys[b.ident] = b
            if not re.fullmatch(r'[A-Z]{3,}', b.ident): self.fail(6, b.n, b, f'source key {b.ident} is not three capital letters or more')

    def check_7(self):
        h = self.head
        if not h: return
        last = {}
        for t in (h.val('Last numbers') or '').split(' '):
            m = re.fullmatch(r'([A-Z]+)(\d+)', t)
            if m: last[m.group(1)] = int(m.group(2))
        rem = [] if h.val('Removed') in (None, 'none') else h.val('Removed').split(', ')
        used = {}
        for b in self.blocks:
            if b.btype in BLOCK_CODE and b.ident: used.setdefault(BLOCK_CODE[b.btype], []).append(b.ident)
        options = {}
        for r in self.rows():
            for l in r.get('Value V'): used.setdefault('V', []).append(l.ident)
            for l in r.get('Option V'):
                v, letter = l.ident.split('.'); options.setdefault(v, []).append(letter)
        removed, removed_letters = {}, {}
        for x in rem:
            m = re.fullmatch(r'([A-Z]+?)(\d+)(?:\.([a-z]))?', x)
            if not m: continue
            if m.group(3): removed_letters.setdefault(f'V{m.group(2)}', []).append(m.group(3))
            else: removed.setdefault(m.group(1), []).append(int(m.group(2)))
        line = h.one('Last numbers').n if h.one('Last numbers') else h.n
        for code in CODES[self.kind]:
            nums = [int(re.fullmatch(r'[A-Z]+?(\d+)', x).group(1)) for x in used.get(code, [])
                    if re.fullmatch(code + r'\d+', x)]
            r = removed.get(code, [])
            both = set(nums) & set(r)
            if both: self.fail(7, line, h, f'{code}: used and removed: {sorted(both)}')
            want = set(range(1, last.get(code, 0) + 1))
            have = set(nums) | set(r)
            if have != want:
                self.fail(7, line, h, f'{code}: the numbers used and removed are {sorted(have)}, '
                                      f'not every number from 1 to {last.get(code, 0)}')
        for v in set(options) | set(removed_letters):
            u, r = options.get(v, []), removed_letters.get(v, [])
            if set(u) & set(r): self.fail(7, line, h, f'options of {v}: used and removed')
            have = sorted(set(u) | set(r))
            if have and have != [chr(ord('a') + i) for i in range(len(have))]:
                self.fail(7, line, h, f'options of {v}: the letters are not every letter from a to the last one')

    def check_8(self):
        """Existence of what no more specific check names (see "One failure, one number" above)."""
        def need(ident, b, l, what):
            if ident not in self.ids and ident not in self.values:
                self.fail(8, l.n, b, f'{what} {ident} does not exist in the sheet')
        for r in self.rows():
            for l in r.get('Value V'):
                m = re.match(r'battery (B\d+)', l.value)
                if m and (m.group(1) not in self.ids or self.ids[m.group(1)].btype != 'battery'):
                    self.fail(8, l.n, r, f'battery {m.group(1)} does not exist in the sheet')
            for k in ('Label V', 'Limit V', 'Option V'):
                for l in r.get(k):
                    if l.ident.split('.')[0] not in self.values:
                        self.fail(8, l.n, r, f'value {l.ident.split(".")[0]} does not exist in the sheet')
        for b in self.by_type.get('quote', []):
            f = b.val('From')
            if f and f not in self.sources: self.fail(8, b.one('From').n, b, f'source {f} does not exist in the sheet')
        for b in self.by_type.get('level', []):
            c = b.val('Cell type')
            if c and re.fullmatch(r'CT\d+', c): need(c, b, b.one('Cell type'), 'cell type')
        for b in self.by_type.get('part', []) + self.by_type.get('column', []):
            l = b.one('Formula')
            if l:
                for x in re.findall(r'\b(?:WP|C)\d+\b', l.value): need(x, b, l, 'identifier')

    def check_9(self):
        refs = []
        for b in self.by_type.get('worksheet', []):
            d = b.val('Definition')
            if d and re.fullmatch(r'WD\d+', d): refs.append(('cell-types.md', d, b, b.one('Definition')))
        for b in self.by_type.get('column', []):
            p = b.val('Part')
            if p and re.fullmatch(r'WP\d+', p): refs.append(('cell-types.md', p, b, b.one('Part')))
        for b in self.blocks:
            l = b.one('Shows') if b.btype in T else None
            if l:
                for x in l.value.split(', '): refs.append(('app-texts.md', x, b, l))
        for other, ident, b, l in refs:
            if other == self.name: continue
            s = self.sibling(other)
            if s is None: self.note(9, l.n, b, f'{other} does not exist yet: {ident}')
            elif ident not in s.ids: self.fail(9, l.n, b, f'{ident} does not exist in {other}')

    # ================================================== Sources and texts
    def check_10(self):
        for b in self.by_type.get('source', []):
            t = b.val('Transcription')
            if t and not (self.root / t).is_file(): self.fail(10, b.one('Transcription').n, b, f'transcription {t} not found')
            f, a, s = b.one('File'), b.one('Address'), b.one('SHA-256')
            if f:
                if a or s: self.fail(10, b.n, b, '"File" and "Address" or "SHA-256" together')
                if not (self.root / f.value).is_file(): self.fail(10, f.n, b, f'file {f.value} not found')
            elif a and s:
                if not re.fullmatch(r'[0-9a-f]{64}', s.value): self.fail(10, s.n, b, '"SHA-256" is not 64 hexadecimal digits')
            else:
                self.fail(10, b.n, b, 'neither "File" nor "Address" with "SHA-256"')

    def address_lines(self):
        """(block, line, parsed address) of the addresses of Source, Item, Printed limit and Printed duration lines."""
        for b in self.blocks:
            for l in b.lines:
                if b.btype == 'row' and l.key == 'Source':
                    m = re.fullmatch(r'(?:as printed|changed|merged), (.*)', l.value)
                    a = self.address(m.group(1)) if m else None
                elif (b.btype == 'nblock' and l.key == 'Item') or l.key in ('Printed limit', 'Printed duration'):
                    a = self.address(l.value)
                else:
                    continue
                if a: yield b, l, a

    def check_11(self):
        for b, l, a in self.address_lines():
            err = self.resolve(a)
            if err: self.fail(11, l.n, b, f'the address does not resolve: {err}')

    def check_12(self):
        for b in self.by_type.get('quote', []):
            text, ev = unquote(b.val('Text')), b.val('Evidence') or ''
            if text is None: continue
            l = b.one('Evidence')
            m = re.fullmatch(r'claims ([a-z0-9-]+)', ev)
            if m:
                raw = self.rfile(CLAIMS_FILE)
                entries = [e for e in json.loads(raw) if e.get('slug') == m.group(1)] if raw else []
                hit = [c for e in entries for c in e.get('result', {}).get('claims', [])
                       if c.get('quote_found') is True and text in (c.get('quote') or '')]
                if not hit: self.fail(12, l.n, b, f'no verified claim of "{m.group(1)}" holds the text')
                else: self.note(12, l.n, b, f'found in claims of {m.group(1)}: source_id {hit[0].get("source_id")}, '
                                            f'locator {hit[0].get("locator")}', kind='info')
            elif ev == 'transcription':
                t = self.transcription(b.val('From'))
                if t is None or text not in t.text: self.fail(12, l.n, b, 'the text is not in the transcription of the source')

    @staticmethod
    def match_blanks(text, printed):
        """Check 13: each placeholder stands for one or more underscores, every other character for itself."""
        parts = re.split(r'\{(?:V|C)\d+(?:\.\d+)?\}', text)
        pat = '_+'.join(re.escape(p) for p in parts)
        return re.fullmatch(pat, printed) is not None and len(parts) - 1 == len(re.findall(r'_+', printed))

    def check_13(self):
        for r in self.rows():
            texts = [unquote(l.value) for l in r.get('Text')]
            if not texts or None in texts: continue
            joined = ' | '.join(texts)
            for l, st, a in self.source_lines(r):
                if st != 'as printed' or not a or self.resolve(a): continue
                at = self.address_text(a)
                if at is not None and not self.match_blanks(joined, at):
                    self.fail(13, l.n, r, f'the text of the row is not the text of the address: "{at}"')

    def check_14(self):
        for b in self.blocks:
            if b.btype not in ('row', 'nblock'): continue
            prev = None
            for l in b.lines:
                if l.key in ('Source', 'Item'): prev = l; continue
                if l.key != 'Printed': continue
                m = re.fullmatch(r'([A-Z]+ S\d+\.\d+) "(.*)"', l.value)
                if not m: continue
                pa = None
                if prev is not None:
                    pm = re.fullmatch(r'(?:(?:as printed|changed|merged), )?(.*)', prev.value)
                    pa = pm.group(1)
                if pa != m.group(1):
                    self.fail(14, l.n, b, f'"Printed" does not have the address of the line before it'); continue
                a = self.address(pa)
                if a and not self.resolve(a) and self.address_text(a) != m.group(2):
                    self.fail(14, l.n, b, f'"Printed" is not the text of {pa}: "{self.address_text(a)}"')

    def check_15(self):
        for r in self.rows():
            sl = self.source_lines(r)
            if not sl: continue
            sts = [s for _, s, _ in sl]
            if 'new' in sts and len(sts) > 1: self.fail(15, sl[0][0].n, r, '"new" with another Source line')
            if sts.count('as printed') > 1: self.fail(15, sl[0][0].n, r, 'more than one "as printed" line')
            lines = r.lines
            for l, st, a in sl:
                if st in ('changed', 'merged') and a and a['item'] and a['text'] is None:
                    i = lines.index(l)
                    if i + 1 >= len(lines) or lines[i + 1].key != 'Printed':
                        self.fail(15, l.n, r, f'a "{st}" line of a whole item is not followed by its "Printed" line')
            if set(sts) & {'changed', 'merged', 'new'}:
                why = r.one('Why')
                if not why or not self.has_origin(why):
                    self.fail(15, (why or r).n, r, 'a changed, merged or new row needs a "Why" with an origin')
                elif 'merged' in sts and not any(re.match(r'(REQ|ANSWER) ', o.value) for o in self.origins(why)):
                    self.fail(15, why.n, r, 'a merged row needs a "Why" whose origin is a REQ or an ANSWER')

    def short_texts(self):
        keys = {'Document', 'Revision', 'Name', 'Title', 'Label V', 'Option V', 'Label'}
        for b in self.blocks:
            for l in b.lines:
                if (l.key in keys or (self.kind == 'application texts' and b.btype == 'text' and l.key == 'Text')) \
                        and unquote(l.value) is not None:
                    yield b, l

    def check_16(self):
        for b, l in self.short_texts():
            text = unquote(l.value)
            os_ = self.origins(l)
            if not os_:
                self.fail(16, l.n, b, f'the quoted text of "{l.key}" has no origin'); continue
            parsed = [ORIGIN.fullmatch(o.value) for o in os_]
            if any(m and m.group('prop') for m in parsed) or not all(parsed): continue
            ok, unresolved = False, False
            for m in parsed:
                if m.group('req') is not None:
                    ok |= text in m.group('req')
                elif m.group('man'):
                    q_ = self.ids.get(m.group('man'))
                    if q_ is None: unresolved = True
                    else: ok |= unquote(q_.val('Text')) == text
                elif m.group('addr') is not None:
                    a = self.address(m.group('addr'))
                    if not a or self.resolve(a): unresolved = True; continue
                    if a['kind'] == 'table':
                        t = self.transcription(a['key'])
                        ok |= any(text == a['text'] or text in cells for _, cells in t.table(a['text']))
                    else:
                        ok |= self.address_text(a) == text
            if not ok and not unresolved:
                self.fail(16, l.n, b, f'"{text}" is not the text of a PRINTED or MANUAL origin, nor in a REQ quote')

    def check_origin(self, b, s):
        """None when the origin (or Quote) passes the check of its kind, else what is wrong."""
        m = ORIGIN.fullmatch(s.value)
        if not m: return None   # check 4
        if m.group('req') is not None:
            req = self.rfile(REQ_FILE) or ''
            return None if any(m.group('req') in line for line in req.split('\n')) else 'the REQ text is not in one line of REQUIREMENTS.md'
        if m.group('a'):
            plan = self.rfile(PLAN_FILE) or ''
            i = plan.find('\n## Answers from Arnaud')
            lines = plan[i:].split('\n') if i >= 0 else []
            n, letter = m.group('a'), m.group('al')
            if letter is None:
                ok = any(x.startswith(f'- **A{n}.') for x in lines)
            else:
                ok = any((x.startswith(f'- **A{n}.') and f'({letter})' in x) or x.startswith(f'- **A{n} ({letter}).**')
                         for x in lines)
            return None if ok else f'no answer A{n}{" " + letter if letter else ""} in the plan'
        if m.group('p'):
            plan = self.rfile(PLAN_FILE) or ''
            return None if any(x.startswith(f'| P{m.group("p")} |') for x in plan.split('\n')) else 'no such proposed default in the plan'
        if m.group('q'):
            qb = self.ids.get('Q' + m.group('q'))
            if qb is None or qb.btype != 'question': return f'no block Q{m.group("q")}'
            return None if qb.val('Arnaud') else f'Q{m.group("q")} is not answered'
        if m.group('bid'):
            blk = self.ids.get(m.group('bid'))
            if blk is None: return f'no block {m.group("bid")}'
            return None if any(h.value.startswith(m.group('bdate')) for h in blk.get('History')) \
                else f'{m.group("bid")} has no History line of {m.group("bdate")}'
        if m.group('akey'):
            t = self.transcription(m.group('akey'))
            if t is None: return f'no transcription for {m.group("akey")}'
            return None if m.group('atext') in t.answers else 'the text is not in the answers of the transcription'
        if m.group('addr') is not None:
            a = self.address(m.group('addr'))
            return self.resolve(a) if a else None
        if m.group('man'):
            return None if m.group('man') in self.ids else f'no Quote block {m.group("man")}'
        return None

    def origin_needed(self, b, l, rule):
        """For check 17: is an origin required by the table, where no more specific check names it?"""
        v = l.value
        whole_qm = re.fullmatch(QM, v) is not None
        if rule == 'yes':
            if l.key in ('Document', 'Name', 'Label V', 'Option V', 'Text') and unquote(v) is not None: return False  # 16
            if l.key == 'Why' and b.btype == 'row' and any(s in ('changed', 'merged', 'new') for _, s, _ in self.source_lines(b)):
                return False  # 15
            if l.key == 'Rule': return False  # 30
            return True
        if rule == 'unless_qm': return not whole_qm and l.key != 'Role'   # Role: check 31
        if rule == 'unless_whole_qm': return not whole_qm
        if rule == 'not_qm': return not whole_qm
        if rule == 'kept': return v == 'no'
        if rule in ('none_printed', 'limit_v'):
            if v == 'none' and b.get('Printed limit'):
                return not self._all_none_no_origin(b, 'Limit')   # check 21 owns the case where every one is
            return False   # the others: check 29
        if rule == 'duration':
            if v == 'none' and b.get('Printed duration'):
                return not self._all_none_no_origin(b, 'Duration')
            return False   # check 31
        return False   # quoted: 16; moved: 34; optional: 31

    def _all_none_no_origin(self, b, key):
        ls = b.get(key) + (b.get('Limit V') if key == 'Limit' else [])
        return bool(ls) and all(x.value == 'none' and not self.has_origin(x) for x in ls)

    def check_17(self):
        for b in self.blocks:
            if b.btype not in T: continue
            table = {k: o for k, _, o, _ in T[b.btype]}
            for l in b.lines:
                for s in l.subs:
                    if s.key in ('Origin', 'Quote'):
                        err = self.check_origin(b, s)
                        if err: self.fail(17, s.n, b, err)
                if l.key in table and not self.has_origin(l) and self.origin_needed(b, l, table[l.key]):
                    self.fail(17, l.n, b, f'"{l.key}" needs an origin')
                if b.btype == 'nblock' and l.key == 'Kept' and l.value == 'no' and self.has_origin(l) and \
                        not any(re.match(r'(REQ|ANSWER) ', o.value) for o in self.origins(l)):
                    self.fail(17, l.n, b, '"Kept: no" needs a REQ or an ANSWER origin')

    def check_18(self):
        for r in self.rows():
            own = {l.ident: l for l in r.get('Value V')}
            parent = None
            if self.kind_of(r) == 'sub-step' and r.val('Parent'):
                parent = self.ids.get(r.val('Parent'))
            up = {l.ident: l for l in parent.get('Value V')} if parent and parent.btype == 'row' else {}
            fills = r.val('Fills') or ''
            cols = re.findall(r'C\d+', fills)
            for l in r.get('Text'):
                for ph in PLACEHOLDER.findall(l.value):
                    m = re.fullmatch(r'(V\d+|C\d+)(?:\.(\d+))?', ph)
                    if not m: self.fail(18, l.n, r, f'placeholder {{{ph}}} is not a value or a column'); continue
                    i = m.group(1)
                    if i.startswith('V'):
                        vl = own.get(i) or up.get(i)
                        if vl is None: self.fail(18, l.n, r, f'placeholder {{{ph}}} names no value of the row'); continue
                        if m.group(2) and not vl.value.endswith(', per cell'):
                            self.fail(18, l.n, r, f'{{{ph}}}: {i} is not "per cell"')
                    elif i not in cols:
                        self.fail(18, l.n, r, f'placeholder {{{ph}}} names no column of the "Fills" line')

    # ================================================== Nothing dropped
    def citing_lines(self):
        """(block, line, parsed address) of the Source lines of rows and the Item lines of N blocks."""
        for b, l, a in self.address_lines():
            if l.key in ('Source', 'Item'): yield b, l, a

    def check_19(self):
        whole, parts = {}, {}
        for b, l, a in self.citing_lines():
            if not a['item']: continue
            k = (a['key'], a['item'])
            if a['text'] is None: whole.setdefault(k, []).append((b, l))
            elif a['form'] == 'part': parts.setdefault(k, []).append(a['text'])
        for key in self.sources:
            t = self.transcription(key)
            if t is None: continue
            line = self.sources[key].n
            for item in t.order:
                k = (key, item)
                w, p = whole.get(k, []), parts.get(k, [])
                if w and p: self.fail(19, w[0][1].n, w[0][0], f'{key} {item} is cited as a whole and by a piece')
                elif len(w) > 1: self.fail(19, w[1][1].n, w[1][0], f'{key} {item} is cited as a whole more than once')
                elif not w and not p: self.fail(19, line, self.sources[key], f'{key} {item} is cited nowhere')
                elif p:
                    text = t.items[item]['text'] or ''
                    mask = list(text)
                    for piece in p:
                        i = text.find(piece)
                        if i >= 0:
                            for j in range(i, i + len(piece)): mask[j] = ' '
                    left = ''.join(mask)
                    if left.strip(' '):
                        self.fail(19, line, self.sources[key], f'{key} {item}: left on no row and in no N block: "{left.strip()}"')

    def check_20(self):
        headers, subs, cited = set(), set(), set()
        for b, l, a in self.citing_lines():
            if a['kind'] == 'header': headers.add((a['key'], a['text']))
            if a['item'] and a['form'] == 'sub': subs.add((a['key'], a['item'], a['text']))
            if a['item'] and b.btype == 'row': cited.add((a['key'], a['item']))
        for key, b in self.sources.items():
            t = self.transcription(key)
            if t is None: continue
            for lab in t.header_labels:
                if (key, lab) not in headers: self.fail(20, b.n, b, f'header field "{lab}" of {key} is cited nowhere')
            for (k, item) in sorted(cited):
                if k != key or item not in t.items: continue
                for s in t.items[item]['sub']:
                    if (key, item, s) not in subs: self.fail(20, b.n, b, f'sub-item "{s}" of {key} {item} is cited nowhere')

    def _printed(self, n, entry_key, printed_key, limit_key):
        cites = {}
        for r in self.rows():
            if self.kind_of(r) != 'step': continue
            for l, st, a in self.source_lines(r):
                if a and a['item']: cites.setdefault((a['key'], a['item']), []).append((r, l))
        printed = []
        for r in self.blocks:   # "a Printed limit line of the sheet": a row or a Column block
            for l in (r.get(printed_key) if r.btype in T else []):
                a = self.address(l.value)
                if a and a['item']: printed.append((a['key'], a['item'], a['text']))
        for (key, item), rl in cites.items():
            t = self.transcription(key)
            if t is None or item not in t.items: continue
            for e in t.items[item][entry_key]:
                if not any(k == key and i == item and x is not None and x in e for k, i, x in printed):
                    self.fail(n, rl[0][1].n, rl[0][0], f'no "{printed_key}" line of {key} {item} for: {e}')
        if limit_key:
            for r in self.rows():
                if r.get(printed_key) and self._all_none_no_origin(r, limit_key):
                    self.fail(n, r.get(printed_key)[0].n, r, f'"{printed_key}" with only "{limit_key}" lines that are none without an origin')
        return cites

    def check_21(self):
        self._printed(21, 'limits', 'Printed limit', 'Limit')

    def check_22(self):
        self._printed(22, 'durations', 'Printed duration', 'Duration')

    def check_23(self):
        cites = {}
        for r in self.rows():
            if self.kind_of(r) != 'step': continue
            for l, st, a in self.source_lines(r):
                if a and a['item']: cites.setdefault((a['key'], a['item']), []).append(r)
        for (key, item), rows in cites.items():
            t = self.transcription(key)
            if t is None or item not in t.items or not t.items[item]['values']: continue
            ok = all(r.get('Value V') or r.get('Fills') for r in rows) or \
                any(r.val('Value') == 'none' and self.has_origin(r.one('Value')) for r in rows)
            if not ok: self.fail(23, rows[0].n, rows[0], f'{key} {item} has values to write and the row has no value')

    # ================================================== Rows
    def check_24(self):
        for r in self.rows():
            k = self.kind_of(r)
            if k is None or not re.fullmatch('step|sub-step|note|reminder|header|worksheet', k): continue
            lst = self.row_list(r)
            if lst is not None and lst.val('Kind') == 'reminder' and k not in ('reminder', 'note', 'sub-step'):
                self.fail(24, r.n, r, f'a "{k}" row in a reminder list')
            under_list = r.parent is not None and r.parent.btype == 'list'
            if (k == 'header') != under_list:
                self.fail(24, r.n, r, 'a header row must be under its list before its first section, and only a header row'
                          if k == 'header' else 'a row that is not a header is not in a section')
            elif under_list and any(c.btype == 'section' and c.n < r.n for c in r.parent.children):
                self.fail(24, r.n, r, 'a header row after the first section of its list')
            no_tick = k in ('reminder',) or (lst is not None and lst.val('Kind') == 'reminder')
            for l in r.lines:
                allowed = ROW_KINDS_OF.get(l.key)
                if allowed == 'not worksheet': ok = k != 'worksheet'
                elif allowed == 'not header': ok = k != 'header'
                elif allowed is not None: ok = k in allowed
                elif l.key == 'Step': ok = k in ('step', 'sub-step') and not no_tick
                elif l.key in TICK_KEYS:
                    if no_tick: ok = False
                    elif k == 'header': ok = l.key in ('Value', 'Value V', 'Option V', 'Limit', 'Limit V', 'Rule', 'Duration', 'Label V')
                    elif k == 'sub-step': ok = r.get('Step') != []   # check 27 for a sub-step without its own tick
                    else: ok = k == 'step'
                else: ok = True
                if not ok: self.fail(24, l.n, r, f'a "{k}" row has no "{l.key}"' + (' in a reminder list' if no_tick else ''))
            for key, kinds in (('Text', 'not worksheet'), ('Source', 'not worksheet')):
                if k != 'worksheet' and not r.get(key): self.fail(24, r.n, r, f'required key "{key}" is missing')
            if k == 'header' and not r.get('Field'): self.fail(24, r.n, r, 'required key "Field" is missing')
            if k == 'worksheet' and not r.get('Worksheet'): self.fail(24, r.n, r, 'required key "Worksheet" is missing')

    def _tick_required(self, n, r):
        for key in ('Step', 'Value', 'Limit', 'Duration', 'Hardware'):
            have = r.get(key) or (key == 'Value' and r.get('Value V')) or (key == 'Limit' and r.get('Limit V'))
            if not have: self.fail(n, r.n, r, f'"{key}" is missing')

    def check_25(self):
        for r in self.rows():
            lst = self.row_list(r)
            if lst is not None and lst.val('Kind') == 'reminder': continue   # a step in a reminder list: check 24
            if self.kind_of(r) == 'step': self._tick_required(25, r)

    def check_26(self):
        rows = self.rows()
        for r in rows:
            p = r.val('Parent')
            if p:
                target = next((x for x in rows if x.ident == p), None)
                if target is None or target.parent is not r.parent or target.n > r.n:
                    self.fail(26, r.one('Parent').n, r, f'{p} is not a row of the same section that comes before')
            if self.kind_of(r) != 'sub-step': continue
            if not p: self.fail(26, r.n, r, 'a sub-step without "Parent"'); continue
            top = self.top_parent(r)
            if top is None: continue
            if self.kind_of(top) == 'step' and not r.get('Step'):
                self.fail(26, r.n, r, 'a sub-step under a step without "Step"')
            if self.kind_of(top) != 'step' and r.get('Step'):
                self.fail(26, r.one('Step').n, r, 'a sub-step that is not under a step has "Step"')

    def check_27(self):
        for r in self.rows():
            if self.kind_of(r) != 'sub-step': continue
            s = r.val('Step')
            if s is None: continue
            if s == 'none' or re.fullmatch(QM, s):
                for l in r.lines:
                    if l.key in TICK_KEYS: self.fail(27, l.n, r, f'a sub-step without its own tick has "{l.key}"')
            elif s in ('mandatory', 'optional'):
                self._tick_required(27, r)

    def check_28(self):
        for r in self.rows():
            k = self.kind_of(r)
            plain, ided = r.get('Value'), r.get('Value V')
            if (plain and ided) or len(plain) > 1: self.fail(28, (plain or ided)[0].n, r, 'a mix of Value lines')
            labels = {}
            for l in r.get('Label V'): labels.setdefault(l.ident, []).append(l)
            for l in ided:
                if k == 'header':
                    if l.ident in labels: self.fail(28, labels[l.ident][0].n, r, 'a header row has no "Label"')
                elif len(labels.get(l.ident, [])) != 1:
                    self.fail(28, l.n, r, f'{l.ident} has {len(labels.get(l.ident, []))} "Label" lines, not one')
                parts = l.value.split(', ')
                typ = parts[0]
                opts = [o for o in r.get('Option V') if o.ident.split('.')[0] == l.ident]
                if typ == 'choice' and len(opts) < 2: self.fail(28, l.n, r, 'a choice with fewer than two options')
                if typ != 'choice' and not re.fullmatch(QM, typ) and opts: self.fail(28, opts[0].n, r, 'options on a value that is not a choice')
                if len(parts) >= 2 and not re.fullmatch(QM, typ) and not re.fullmatch(QM, parts[1]):
                    base = 'battery' if typ.startswith('battery') else typ
                    if base in TYPE_UNITS and parts[1] not in TYPE_UNITS[base]:
                        self.fail(28, l.n, r, f'unit {parts[1]} is not allowed for {typ}')
                per_cell = l.value.endswith(', per cell')
                if typ.startswith('cell millivolts') and not per_cell: self.fail(28, l.n, r, 'a millivolt value that is not "per cell"')
                if (typ in ('choice', 'text') or typ.startswith('battery')) and per_cell:
                    self.fail(28, l.n, r, f'{typ} is never "per cell"')
            for ident, ls in labels.items():
                if ident not in {l.ident for l in ided} and ident in self.values:
                    self.fail(28, ls[0].n, r, f'"Label {ident}" on a row that does not hold {ident}')
            if k == 'header':
                if (plain or ided) and r.val('Field') != 'other': self.fail(28, (plain or ided)[0].n, r, 'a header row has a Value line only with "Field: other"')
                if r.val('Field') == 'other' and len(plain) + len(ided) != 1: self.fail(28, r.n, r, 'a header row with "Field: other" has exactly one Value line')

    def check_29(self):
        for r in self.rows():
            k = self.kind_of(r)
            if k == 'header':
                for l in r.lines:
                    if l.key in ('Limit', 'Limit V', 'Rule', 'Duration'): self.fail(29, l.n, r, f'a header row has no "{l.key}"')
                continue
            plain, ided = r.val('Value'), r.get('Value V')
            lim, limv = r.get('Limit'), r.get('Limit V')
            if not lim and not limv: pass   # checks 25 and 27
            elif plain is not None:
                if len(lim) != 1 or limv or not re.fullmatch(f'none|{QM}', lim[0].value):
                    self.fail(29, (lim or limv or [r])[0].n, r, 'a row with "Value: none" or "? (Qn)" has one "Limit: none" or "Limit: ? (Qn)"')
            elif ided:
                for v in ided:
                    if not any(l.ident == v.ident for l in limv): self.fail(29, v.n, r, f'{v.ident} has no "Limit {v.ident}" line')
                for l in lim: self.fail(29, l.n, r, '"Limit" without a value identifier on a row that has values')
            for l in limv:
                if l.value != 'none' and not re.fullmatch(QM, l.value) and not self.has_origin(l):
                    self.fail(29, l.n, r, f'"Limit {l.ident}" needs an origin')
            pl = r.get('Printed limit')
            if pl and any(l.n < pl[-1].n for l in lim + limv):
                self.fail(29, pl[-1].n, r, '"Printed limit" after a "Limit" line')

    def check_30(self):
        for b in self.rows() + self.by_type.get('worksheet', []):
            for l in b.get('Rule'):
                ids = re.findall(r'\b([VC]\d+)\b', l.value)
                if not self.has_origin(l): self.fail(30, l.n, b, 'a rule without an origin')
                if len(ids) != 2: continue
                if b.btype == 'row':
                    if not all(i in self.values for i in ids): self.fail(30, l.n, b, 'both identifiers of a rule must be values')
                    elif self.values[ids[0]][0] is not b: self.fail(30, l.n, b, f'a rule on values is on the row of {ids[0]}')
                else:
                    cols = {c.ident for c in b.children}
                    if not all(i in cols for i in ids): self.fail(30, l.n, b, 'both identifiers must be columns of this worksheet')

    def check_31(self):
        ct = None
        for r in self.rows():
            roles = [l.value for l in r.get('Role')]
            for l in r.get('Role'):
                if not re.fullmatch(QM, l.value) and not self.has_origin(l): self.fail(31, l.n, r, '"Role" needs an origin')
            st = r.one('Step')
            if st and st.value == 'optional' and not self.has_origin(st): self.fail(31, st.n, r, '"Step: optional" needs an origin')
            durs = r.get('Duration')
            for l in durs:
                v = l.value
                if 'maximum, keep going yes' in v: self.fail(31, l.n, r, 'a maximum never offers "keep going"')
                if v != 'none' and not re.fullmatch(QM, v) and not self.has_origin(l):
                    self.fail(31, l.n, r, '"Duration" needs an origin')
                m = re.match(r'default, (.+?), keep going', v)
                if m:
                    fr = re.search(f', for ({ROLE})$', v)
                    want = [fr.group(1)] if fr else [x for x in roles if x in ('negative check', 'positive check')]
                    if not want or (fr and fr.group(1) not in ('negative check', 'positive check')):
                        self.fail(31, l.n, r, '"default" needs a Role "negative check" or "positive check"'); continue
                    if self.name == 'cell-types.md': continue
                    ct = ct or self.sibling('cell-types.md')
                    if ct is None: self.note(31, l.n, r, 'cell-types.md does not exist yet: "default" not checked'); continue
                    for role in want:
                        g = [b for b in ct.by_type.get('grule', []) if b.val('Default for') == role]
                        if len(g) != 1: self.fail(31, l.n, r, f'cell-types.md has {len(g)} General rule blocks for {role}, not one')
                        elif g[0].val('Kind') != m.group(1): self.fail(31, l.n, r, f'the kind is not that of {g[0].ident} of cell-types.md')
            if self.own_tick(r) and len(durs) > 1:
                fors = [re.search(f', for ({ROLE})$', l.value) for l in durs]
                if not all(fors) or len({f.group(1) for f in fors}) != len(fors) or not all(f.group(1) in roles for f in fors):
                    self.fail(31, durs[1].n, r, 'several "Duration" lines must each end with ", for <role>", one per Role')
            elif self.own_tick(r) and len(durs) == 1 and re.search(', for ', durs[0].value):
                self.fail(31, durs[0].n, r, 'one "Duration" line does not end with ", for <role>"')

    def check_32(self):
        options = {b.ident for b in self.by_type.get('option', [])}
        for b in self.rows():
            for l in self.all_lines(b):
                if l.key != 'Hardware': continue
                m = re.fullmatch(r'(?:not )?(O\d+)', l.value)
                if m and m.group(1) not in options: self.fail(32, l.n, b, f'{m.group(1)} is not an option of the Model part')

    def check_33(self):
        ws = {b.ident: b for b in self.by_type.get('worksheet', [])}
        filled = set()
        for r in self.rows():
            f = r.one('Fills')
            if f:
                m = re.fullmatch(r'(W\d+) (C\d+(?:, C\d+)*)', f.value)
                if not m: continue
                w = ws.get(m.group(1))
                if w is None: self.fail(33, f.n, r, f'{m.group(1)} is not a worksheet'); continue
                cols = {c.ident for c in w.children}
                for c in m.group(2).split(', '):
                    if c not in cols: self.fail(33, f.n, r, f'{c} is not a column of {m.group(1)}')
                    filled.add(c)
            w = r.one('Worksheet')
            if w and w.value not in ws: self.fail(33, w.n, r, f'{w.value} is not a worksheet')
        for w in ws.values():
            printed_table = w.val('Definition') == 'printed table'
            with_def = re.fullmatch(r'WD\d+', w.val('Definition') or '') is not None
            for c in w.children:
                if c.ident not in filled and c.val('Filled') != 'printed':
                    self.fail(33, c.n, c, f'{c.ident} is filled at no step')
                has_part, has_fh = bool(c.get('Part')), bool(c.get('Filled') and (c.get('Holds') or c.val('Filled') == 'printed'))
                own = [k for k in ('Filled', 'Holds', 'Formula', 'Shown', 'Printed limit', 'Limit') if c.get(k)]
                if has_part and own: self.fail(33, c.n, c, 'a column has "Part" or its own keys, never both')
                elif with_def and not has_part: self.fail(33, c.n, c, 'a column of a worksheet with a definition has "Part"')
                elif printed_table and not has_fh: self.fail(33, c.n, c, 'a column of a printed table has "Filled" and "Holds"')
        for b in self.by_type.get('part', []) + self.by_type.get('column', []):
            app = b.val('Filled') == 'by the application'
            if app != bool(b.get('Formula')) and (b.get('Filled') or b.get('Formula')):
                self.fail(33, b.n, b, 'a part filled by the application has a "Formula", and no other part has one')

    def check_34(self):
        for lst in self.by_type.get('list', []):
            rows = [r for r in self.rows() if self.row_list(r) is lst and not r.get('Place')]
            for key in self.sources:
                t = self.transcription(key)
                if t is None: continue
                last = -1
                for r in rows:
                    first = next((a for _, st, a in self.source_lines(r)
                                  if st in ('as printed', 'changed') and a and a['key'] == key and a['item']), None)
                    if first is None or first['item'] not in t.order: continue
                    i = t.order.index(first['item'])
                    if i < last: self.fail(34, r.n, r, f'{key} {first["item"]} comes back in the order of {key}')
                    last = max(last, i)
        for r in self.rows():
            p = r.one('Place')
            if p and p.value == 'moved' and not self.has_origin(p): self.fail(34, p.n, r, '"Place: moved" needs an origin')

    def check_35(self):
        lists = {b.ident: b for b in self.by_type.get('list', [])}
        for lst in lists.values():
            secs = [c for c in lst.children if c.btype == 'section']
            if not secs: self.fail(35, lst.n, lst, 'a list without a section')
            for s in secs:
                if not any(c.btype == 'row' for c in s.children): self.fail(35, s.n, s, 'a section without a row')
            mf = lst.one('Made from')
            names = mf.value.split(', ') if mf else []
            for x in names:
                if x not in self.sources: self.fail(35, mf.n, lst, f'{x} is not a Source block')
            cited = set()
            for r in self.rows():
                if self.row_list(r) is not lst: continue
                for l, st, a in self.source_lines(r):
                    if a and a['key']: cited.add(a['key'])
                    elif a and a['m'] and a['m'] in self.ids: cited.add(self.ids[a['m']].val('From'))
            for x in sorted(c for c in cited if c):
                if mf and x not in names: self.fail(35, mf.n, lst, f'{x} is cited by a row and not in "Made from"')
            sa = lst.one('Shown after')
            if sa:
                if lst.val('Kind') != 'reminder': self.fail(35, sa.n, lst, '"Shown after" on a list that is not a reminder')
                elif not re.fullmatch(QM, sa.value):
                    for x in sa.value.split(', '):
                        if x not in lists or lists[x].val('Kind') != 'checklist': self.fail(35, sa.n, lst, f'{x} is not a checklist list')
        m = self.model
        if m:
            a, d = m.val('Cells allowed'), m.val('Cells by default')
            if a and d and re.fullmatch(r'\d+(?:, \d+)*', a) and re.fullmatch(r'\d+', d) and d not in a.split(', '):
                self.fail(35, m.one('Cells by default').n, m, '"Cells by default" is not one of "Cells allowed"')

    # ================================================== Questions and answers
    def block_names(self, b):
        names = {b.name}
        if b.btype == 'source': names.add(b.ident)
        return names

    def check_36(self):
        qs = {b.ident: b for b in self.by_type.get('question', [])}
        about = {i: set((b.val('About') or '').split(', ')) for i, b in qs.items()}
        for b in self.blocks:
            if b.btype not in T or b.btype in ('question', 'head', 'validation'): continue
            for l in self.all_lines(b):
                if self.is_free(b, l) or l.key == 'History': continue
                for n in QM_ANY.findall(l.value):
                    qid = 'Q' + n
                    if qid not in qs: self.fail(36, l.n, b, f'{qid} does not exist')
                    elif not (self.block_names(b) & about[qid]): self.fail(36, l.n, b, f'the "About" of {qid} does not name {b.name}')
            ql = b.one('Questions')
            if ql:
                for qid in ql.value.split(', '):
                    if qid not in qs: self.fail(36, ql.n, b, f'{qid} does not exist')
                    elif not (self.block_names(b) & about[qid]): self.fail(36, ql.n, b, f'the "About" of {qid} does not name {b.name}')
        for qid, b in qs.items():
            for x in about[qid]:
                if x and x != 'Model' and x not in self.ids and x not in self.values and x not in self.sources:
                    self.fail(36, b.one('About').n, b, f'{x} in "About" does not exist')

    def check_37(self):
        for b in self.blocks:
            if b.btype not in WITH_ARNAUD: continue
            a = b.one('Arnaud')
            qm = any(QM_ANY.search(l.value) for l in self.all_lines(b) if not self.is_free(b, l) and l.key != 'History')
            if a and b.btype != 'question' and qm and re.fullmatch(r'ok \((?:chat, )?' + DATE + r'\)', a.value):
                self.fail(37, a.n, b, 'a block that holds a "? (Qn)" cannot be accepted')
            for h in b.get('History'):
                m = re.fullmatch(r'(' + DATE + r'), ([^"]*), Arnaud: "(.*)"', h.value)
                if not m or not valid_date(m.group(1)): self.fail(37, h.n, b, 'a History line does not have its form')
                if a is None or h.n > a.n: self.fail(37, h.n, b, 'a History line after the Arnaud line')

    # ================================================== The seal
    def accepted(self, a):
        m = re.fullmatch(r'ok \((?:chat, )?(' + DATE + r')\)', a.value or '')
        return m is not None and valid_date(m.group(1))

    def seal_refusals(self):
        """What seal refuses (check 42), also asked by check 38 on a sealed sheet."""
        out = []
        for b in self.blocks:
            if b.btype not in T or b.btype in ('validation',): continue
            for l in self.all_lines(b):
                if self.is_free(b, l): continue
                v = l.value
                if l.key == 'History':
                    m = re.fullmatch(r'(.*?), Arnaud: ".*"', v)
                    v = m.group(1) if m else v
                if '?' in v: out.append((l.n, b, 'the sheet holds a "?"'))
            a = b.one('Arnaud')
            if a is None: continue
            if b.btype == 'question':
                if not a.value: out.append((a.n, b, 'a question whose Arnaud line is empty'))
            elif not self.accepted(a):
                out.append((a.n, b, 'an Arnaud line that is not an "ok" with its date'))
        return out

    def prefix(self):
        i = self.data.find(b'\n## Validation\n')
        return self.data[:i + 1] if i >= 0 else None

    def check_38(self):
        v = self.validation
        if not v: return
        keys = [l.key for l in v.lines]
        if keys != ['Validated by Arnaud on', 'His words', 'Fingerprint']:
            self.fail(38, v.n, v, 'the part does not have its three keys, in order')
        tail_ok = bool(v.lines) and v is self.blocks[-1] and not any(l.subs for l in v.lines) and \
            self.data.endswith(('\n' + v.lines[-1].raw + '\n').encode('utf-8'))
        if not tail_ok:
            self.fail(38, v.n, v, 'something follows the three keys of the part')
        fp = v.val('Fingerprint')
        pre = self.prefix()
        if fp and pre is not None and fp != 'sha256:' + hashlib.sha256(pre).hexdigest():
            self.fail(38, v.one('Fingerprint').n, v, 'the fingerprint is not that of the bytes before "## Validation"')
        for n, b, msg in self.seal_refusals():
            self.fail(38, n, b, f'sealed, but {msg}')

    def versions(self):
        ls = self.by_type.get('list', [])
        return ' '.join(f'{b.ident}={b.val("Version")}' for b in ls) if ls else '-'

    def validation_lines(self):
        p = self.path.parent / VALIDATIONS
        if not p.is_file(): return []
        out = []
        for l in p.read_text(encoding='utf-8').split('\n'):
            m = re.fullmatch(r'- (\S+), (' + DATE + r'), (sha256:[0-9a-f]{64}), (-|\S+(?: \S+)*), "(.*)"', l)
            if l.startswith(f'- {self.name}, '): out.append((l, m))
        return out

    def check_39(self):
        v = self.validation
        if not v: return
        ls = self.validation_lines()
        if not ls: self.fail(39, v.n, v, f'{VALIDATIONS} has no line for {self.name}'); return
        line, m = ls[-1]
        if not m: self.fail(39, v.n, v, f'the last line of {self.name} in {VALIDATIONS} does not have its form'); return
        for what, mine, theirs in (('date', v.val('Validated by Arnaud on'), m.group(2)),
                                   ('words', unquote(v.val('His words')), m.group(5)),
                                   ('fingerprint', v.val('Fingerprint'), m.group(3)),
                                   ('list versions', self.versions(), m.group(4))):
            if mine != theirs: self.fail(39, v.n, v, f'the {what} differ from the last line of {VALIDATIONS}')


def HEADINGS_PARENT(kind, btype):
    for pat, bt, par in HEADINGS[kind]:
        if bt == btype: return par
    return None


# ------------------------------------------------------------------ seal (checks 40 to 44)
def seal(path, date, words, root='.', out=sys.stdout):
    path = pathlib.Path(path)
    data = path.read_bytes()
    refuse = []
    if b'\n## Validation\n' in data or data.startswith(b'## Validation\n'):
        print(f'{path}: check 40: refused: the sheet already has a part "## Validation"', file=out); return 1
    s = Sheet(path, root).check(upto=37)
    if s.failures or any(k == 'not checked' for k, *_ in s.notes):
        s.report(out)
        print(f'{path}: check 41: refused: a check fails or printed "not checked"', file=out); return 1
    for n, b, msg in s.seal_refusals():
        refuse.append(f'{path}:{n}: check 42 [{b.name}]: refused: {msg}')
    if not valid_date(date): refuse.append(f'{path}: refused: --date {date!r} is not a date YYYY-MM-DD')
    if not words or '\n' in words: refuse.append(f'{path}: refused: --words must be his words, on one line')
    body = data + b'\n'
    fp = 'sha256:' + hashlib.sha256(body).hexdigest()
    prev = s.validation_lines()
    if prev:
        line, m = prev[-1]
        if not m: refuse.append(f'{path}: check 43: refused: the last line of {path.name} in {VALIDATIONS} does not have its form')
        else:
            old = dict(x.split('=') for x in m.group(4).split(' ')) if m.group(4) != '-' else {}
            higher = False
            for b in s.by_type.get('list', []):
                o, n = old.get(b.ident), int(b.val('Version'))
                if o is not None and n < int(o): refuse.append(f'{path}:{b.n}: check 43 [{b.ident}]: refused: the version went down from {o}')
                if o is not None and n > int(o): higher = True
            if fp != m.group(3) and not higher:
                refuse.append(f'{path}: check 43: refused: the sheet changed since its last validation and no list has a higher version')
    if refuse:
        print('\n'.join(refuse), file=out); return 1
    # 44
    vline = f'- {path.name}, {date}, {fp}, {s.versions()}, "{words}"\n'
    part = f'## Validation\n\n- Validated by Arnaud on: {date}\n- His words: "{words}"\n- Fingerprint: {fp}\n'
    vpath = path.parent / VALIDATIONS
    old = vpath.read_bytes() if vpath.is_file() else b''
    if old and not old.endswith(b'\n'): old += b'\n'
    path.write_bytes(body + part.encode('utf-8'))
    vpath.write_bytes(old + vline.encode('utf-8'))
    print(f'{path}: sealed, {fp}', file=out)
    return 0


def main(argv):
    if len(argv) == 3 and argv[1] == 'check':
        p = pathlib.Path(argv[2])
        if p.name in NOT_SHEETS: raise SystemExit(f'{p} is not a sheet')
        s = Sheet(p).check()
        s.report()
        return 1 if s.failures else 0
    if len(argv) == 7 and argv[1] == 'seal' and argv[3] == '--date' and argv[5] == '--words':
        return seal(argv[2], argv[4], argv[6])
    raise SystemExit(__doc__)


if __name__ == '__main__':
    sys.exit(main(sys.argv))
