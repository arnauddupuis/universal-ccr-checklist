#!/usr/bin/env python3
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

"""Generates the checklist files of the application from the content sheets (plan, gate 1: "The shipped
file is generated from the validated sheet by a script, never written by hand.").

The specification is docs/step-7/checklist-format.md: its table "Sheet key, where it goes" says where each
key of a sheet goes in a file; its sections "What a sheet can say and the format cannot yet" and "Refused by
the decoder and by no check of the sheets" say what is left out and what is refused. Standard library only.

Run from the repository root:

  python3 -I -B tools/content/generate.py sheet  <sheet.md> <out.json> [--sealed-only] [--questions <file>]
  python3 -I -B tools/content/generate.py folder <folder of sheets> <out folder> [--sealed-only]

sheet writes the file of one sheet. folder empties the out folder of its *.json files, then writes one file
per sheet of the folder (every *.md but FORMAT.md and VALIDATIONS.md), named like the sheet, tries every
sheet also after one is refused, and exits 1 when one is refused. --sealed-only refuses a sheet that is not
sealed (a public release is built from sealed sheets only, plan, gate 1). --questions replaces
docs/step-7/questions-for-arnaud.md, for the invented sheets of the tests.

A sheet is read with the parser of tools/content/sheet.py, and a sheet that "sheet.py check" refuses is
refused. The forms of the lines that it reads part by part are the patterns of sheet.py itself (LIMIT, rule_re,
DURATION, VALUE, HOLDS, SHOWN, GRULE_VALUE, formula_re, PLACEHOLDER, PLACEHOLDER_FORM), never a copy: this script
has no grammar of its own. Beyond them it only cuts at ", " the lists that the grammar of sheet.py writes so, and
takes the identifiers out of a value that sheet.py has checked (the codes of Shows, Questions and Fills,
"not O<n>", "battery B<n>", the "WP<n>" of a level). Nothing is
written for a refused sheet: the message names the sheet, the line and the reason. A fault of this script on
one sheet is reported with the name of the sheet, never as a traceback, and in the folder mode every other sheet
is still tried.

The output is the canonical text of the format: the bytes that the Dart encoder (format_encoder.dart,
formatJsonText) writes for the file it decodes to. test/data/format/draft_sheets_test.dart holds it.

This script decides no domain value: every number, word and text it writes is read on the sheet.
"""
import hashlib, importlib.util, io, json, pathlib, re, sys

HERE = pathlib.Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location('content_sheet', HERE / 'sheet.py')
sheet = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sheet)

FORMAT_NAME, FORMAT_VERSION = 'universal-ccr-checklist', 1   # lib/data/format/format_values.dart
CELL_TYPES_ID, APP_TEXTS_ID = 'cell-types', 'app-texts'
LANGUAGE = 'en'   # the sheets hold English only (FORMAT.md, "Translations are not in these sheets.")

# Engineering bounds of the format (checklist-format.md, "Numbers"), not domain values.
MAX_DECIMAL_CHARACTERS = 40
MAX_SCALED_INT = 2 ** 63 - 1


# The forms of the lines, with the names of their parts: the patterns of the grammar of tools/content/sheet.py
# itself (its table of grammars uses the same strings), never a copy. A line that "sheet.py check" accepts
# matches its pattern here.
LIMIT_RE = re.compile(sheet.LIMIT)
ROW_RULE_RE, COLUMN_RULE_RE = re.compile(sheet.rule_re(r'V\d+')), re.compile(sheet.rule_re(r'C\d+'))
DURATION_RE = re.compile(sheet.DURATION)
VALUE_RE = re.compile(sheet.VALUE)
HOLDS_RE = re.compile(sheet.HOLDS)
SHOWN_RE = re.compile(sheet.SHOWN)
GRULE_RE = re.compile(sheet.GRULE_VALUE)
FORMULA_RE = {'WP': re.compile(sheet.formula_re(r'WP\d+')), 'C': re.compile(sheet.formula_re(r'C\d+'))}
PLACEHOLDER_RE, PLACEHOLDER_FORM = sheet.PLACEHOLDER, sheet.PLACEHOLDER_FORM
QN = re.compile(r'Q(\d+)')
# An identifier of the sheets, of any code of sheet.py (CODES), whose number starts with a zero ("Q01", "LV01", "R0").
# The format writes the number of an identifier from 1, without a zero in front (checklist-format.md, "What the
# generator refuses"). The longest codes come first, and a letter or digit before the code ends no match, so that
# "CT01" is never read as "T01" and "WP01" never as "P01".
ZERO_CODES = sorted({c for codes in sheet.CODES.values() for c in codes}, key=lambda c: (-len(c), c))
ZERO_IDENT = re.compile(r'(?<![A-Za-z0-9])(?:' + '|'.join(ZERO_CODES) + r')0\d*(?!\d)')
# The keys whose value is not an identifier of the sheets: free text (sheet.is_free), the address of a source and
# its item ("SAMPLE S1.7" is an item of a document, not a section), a file, a fingerprint, a general question, and
# "Last numbers", which counts the numbers given ("M0": no Quote block yet), never names a block.
NOT_IDENT_KEYS = ('Last numbers', 'Source', 'Printed', 'Item', 'Printed limit', 'Printed duration', 'File',
                  'Transcription', 'Address', 'SHA-256', 'Waits for', 'History')

WORDS = {'below': ('low', False), 'at or below': ('low', True), 'above': ('high', False), 'at or above': ('high', True)}
ROLES = {'negative check': 'negativeCheck', 'positive check': 'positiveCheck', 'pre-breathe': 'preBreathe'}
TYPES = {'number': 'number', 'choice': 'choice', 'text': 'text', 'date': 'date',
         'cell millivolts in air': 'cellMillivoltsInAir', 'cell millivolts in oxygen': 'cellMillivoltsInOxygen',
         'hours and minutes': 'hoursAndMinutes', 'cell age from installation': 'cellAgeFromInstallation'}
# A unit that follows the Metric or Imperial setting: "unit": null and "unitBySetting" (checklist-format.md, "Values").
UNIT_BY_SETTING = {'m or ft': 'depth', 'kg or lb': 'weight'}
# The types whose value holds no number that a limit can judge (checklist-format.md, "Values", limits: "only none or
# undecided"): the list of sheet.py, whose check 29 (number-limit) refuses such a limit first (decision D50 (a)).
NO_NUMBER_TYPES = sheet.NO_NUMBER_TYPES
ROW_KINDS = {'step': 'step', 'sub-step': 'subStep', 'note': 'note', 'reminder': 'reminder', 'header': 'header',
             'worksheet': 'worksheet'}
FILLED = {'by the diver': 'diver', 'by the application': 'application', 'printed': 'printed'}
QUANTITIES = {'age from installation': 'ageFromInstallation', 'age from manufacture': 'ageFromManufacture',
              'millivolts in air': 'millivoltsInAir', 'millivolts in oxygen': 'millivoltsInOxygen', 'linearity': 'linearity'}
CELL_KINDS = {'galvanic': 'galvanic', 'solid state': 'solidState'}
SHEET_FILE = re.compile(r'[a-z0-9-]+\.md')
APP_PLACEHOLDER = re.compile(r'[a-z][a-z0-9_]*')

# Dart's String.trim() removes these code points (they count as white space for showsNothing).
_DART_SPACE = {*range(0x09, 0x0E), 0x20, 0x85, 0xA0, 0x1680, *range(0x2000, 0x200B), 0x2028, 0x2029, 0x202F, 0x205F,
               0x3000, 0xFEFF}


def _blank(c):
    """The characters that show nothing (showsNothing of lib/data/format/format_values.dart)."""
    return (c in _DART_SPACE or c in (0x00AD, 0x034F, 0x061C, 0x115F, 0x1160, 0x17B4, 0x17B5, 0x3164, 0xFEFF, 0xFFA0)
            or 0x180B <= c <= 0x180F or 0x200B <= c <= 0x200F or 0x2060 <= c <= 0x206F or 0xFE00 <= c <= 0xFE0F
            or 0x1D173 <= c <= 0x1D17A or 0xE0000 <= c <= 0xE0FFF)


def string_problem(text):
    """Why the decoder refuses this string (checklist-format.md, "Texts and languages"), or None."""
    for ch in text:
        c = ord(ch)
        if 0xD800 <= c <= 0xDFFF: return f'it holds half of a character (U+{c:04X})'
        if (c < 0x20 and c != 0x0A) or 0x7F <= c <= 0x9F: return f'it holds a control character (U+{c:04X})'
        if 0x202A <= c <= 0x202E or 0x2066 <= c <= 0x2069: return f'it holds a character that overrides the direction of the text (U+{c:04X})'
    if all(_blank(ord(ch)) for ch in text): return 'it shows nothing (only spaces or characters that show nothing)'
    return None


def fits_whole(text):
    """Whether a whole number of the sheet fits the 64-bit integer of the format, read without int() on a long
    text (Python refuses to read more than 4300 digits)."""
    digits = text.lstrip('0') or '0'
    return len(digits) <= len(str(MAX_SCALED_INT)) and int(digits) <= MAX_SCALED_INT


def decimal_problem(text):
    """Why the decoder refuses this decimal of the sheet grammar (checklist-format.md, "Numbers"), or None."""
    if len(text) > MAX_DECIMAL_CHARACTERS:
        return f'the number {text[:40]}… has more than {MAX_DECIMAL_CHARACTERS} characters'
    if int(text.replace('.', '')) > MAX_SCALED_INT:
        return f'the digits of the number {text} do not fit a 64-bit integer'
    return None


def quote_of(address):
    """The Quote block that an address of the sheet names as a whole ("M2"), or "" (sheet.ADDRESS)."""
    m = sheet.ADDRESS.fullmatch(address or '')
    return m.group('m') if m is not None and m.group('m') is not None else ''


def canonical_text(data):
    """The bytes of formatJsonText (lib/data/format/format_encoder.dart): two spaces of indent, no escape of
    the characters that are not ASCII, one final line feed."""
    return json.dumps(data, indent=2, ensure_ascii=False) + '\n'


class Refused(Exception):
    """A sheet that cannot give a file. problems: [(line, reason)]."""
    def __init__(self, path, problems):
        self.path, self.problems = pathlib.Path(path), problems
        super().__init__(self.message())

    def message(self):
        return '\n'.join(f'{self.path}:{line}: refused: {reason}' for line, reason in self.problems)


def check_seal(data_bytes, validation, lines, name):
    """The checks of a sealed sheet against docs/content/VALIDATIONS.md (checklist-format.md, "The sheet behind
    a file", the first and third checks). data_bytes: the sheet; validation: (date, fingerprint) of its part
    "## Validation"; lines: the lines of VALIDATIONS.md of this sheet, (text, match of sheet.VLINE); name: the
    sheet. Returns the problems, [(line, reason)]; line 1 stands for the sheet as a whole."""
    date, fp = validation
    out = []
    i = data_bytes.find(b'\n## Validation\n')
    actual = 'sha256:' + hashlib.sha256(data_bytes[:i + 1]).hexdigest() if i >= 0 else None
    if actual != fp:
        out.append((1, f'the fingerprint of the sheet as it stands is {actual}, not the {fp} of its validation'))
    if not lines:
        out.append((1, f'docs/content/VALIDATIONS.md has no line for {name}'))
        return out
    text, m = lines[-1]
    if not m:
        out.append((1, f'the last line of {name} in VALIDATIONS.md does not have its form'))
        return out
    if m.group(3) != fp:
        out.append((1, f'the fingerprint {fp} is not that of the last line of {name} in VALIDATIONS.md ({m.group(3)})'))
    if m.group(2) != date:
        out.append((1, f'the date {date} is not that of the last line of {name} in VALIDATIONS.md ({m.group(2)})'))
    return out


def check_versions(data, line_versions, name):
    """The versions of a file against the versions of the last line of its sheet in VALIDATIONS.md
    (checklist-format.md, the third check): "L<n>=<version>" of each list of a model file, "sheet=<version>" of
    the cell types and application texts files. Returns the problems, [(1, reason)]."""
    if data['kind'] == 'model':
        mine = ' '.join(f'{l["id"].split(".")[-1]}={l["version"]}' for l in data['lists'])
    else:
        mine = f'sheet={data["version"]}'
    if mine != line_versions:
        return [(1, f'the versions of the file ({mine}) are not those of the last line of {name} in VALIDATIONS.md '
                    f'({line_versions})')]
    return []


class Generator:
    def __init__(self, path, root='.', questions=None):
        self.path = pathlib.Path(path)
        self.s = sheet.Sheet(self.path, root, questions)
        self.problems = []

    # -------------------------------------------------- refusals
    def refuse(self, line, reason):
        n = line.n if hasattr(line, 'n') else line
        self.problems.append((n, reason))

    def string(self, text, line, what):
        p = string_problem(text)
        if p: self.refuse(line, f'{what}: {p}')
        return text

    def whole(self, text, line, what):
        """A whole number of the sheet: a count, a version, a number of decimals. Its digits are counted
        before it is read, so that a number of any length is refused, never a crash. Zeros in front, which the
        grammar of sheet.py allows in "Cells allowed", "Cells by default" and the decimals of "Shown", are read
        without them ("007" is 7), so that no zero in front, however many, reaches int()."""
        if not fits_whole(text):
            self.refuse(line, f'{what}: the whole number {text[:40]}{"…" if len(text) > 40 else ""} does not fit a '
                              '64-bit integer')
            return None   # refused: the file is not written
        return int(text.lstrip('0') or '0')

    def match(self, rx, line, value=None):
        """The parts of a line read with a pattern of sheet.py. A line that "sheet.py check" accepted always
        matches; if one does not, the sheet is refused with its line, never a crash."""
        m = rx.fullmatch(line.value if value is None else value)
        if m is None:
            self.refuse(line, f'"{line.key}" does not have the grammar of tools/content/sheet.py: the generator cannot '
                              'read it')
        return m

    def decimal(self, text, line, what, zero=False):
        p = decimal_problem(text)
        if p: self.refuse(line, f'{what}: {p}')
        elif zero and text == '0': self.refuse(line, f'{what} is zero, which the format refuses')
        return text

    # -------------------------------------------------- small values
    def und(self, v):
        """The marker of the format for a value "? (Qn)" of the sheet."""
        return {'undecided': f'{self.m}.Q{sheet.QM_ANY.fullmatch(v).group(1)}'}

    def dec(self, v, known):
        return self.und(v) if sheet.is_qm(v) else known(v)

    def text(self, v, line, what='the text'):
        """A quoted text of the sheet, or "? (Qn)"."""
        return self.dec(v, lambda x: {LANGUAGE: self.string(sheet.unquote(x), line, what)})

    def text_or_none(self, v, line, what='the text'):
        return None if v == 'none' else self.text(v, line, what)

    def idents(self, v, code_re=r'[A-Z]+\d+'):
        return re.findall(code_re, v)

    def block_questions(self, b):
        """{"questions": [...]} of a block of the cell types or application texts sheet: its Questions line
        (checklist-format.md, "Questions that are not in a value"), or nothing."""
        qs = self.questions([b.val('Questions')])
        return {'questions': qs} if qs else {}

    def zero_identifiers(self):
        """Refuses every identifier that the sheet writes with a zero in front ("Q01", "LV01", "{V07}"): the
        identifier of a block, of a value or an option, and every reference to one, in a value, a marker "? (Qn)"
        or a sub-line (checklist-format.md, "What the generator refuses"). The format has one spelling for an
        identifier, its number from 1 without a zero in front: the decoder refuses any other."""
        def look(text, line, where):
            for found in dict.fromkeys(ZERO_IDENT.findall(text or '')):
                self.refuse(line, f'{where} writes the identifier {found[:40]}{"…" if len(found) > 40 else ""} with a zero '
                                  'in front: the format writes the number of an identifier from 1, without a zero in '
                                  'front ("Q1", never "Q01")')
        for b in self.s.blocks:
            if b.btype == 'validation': continue
            if b.btype in sheet.BLOCK_CODE: look(b.ident, b.n, 'the heading')
            for l in b.lines:
                if l.ident is not None and l.key != 'Placeholder': look(l.ident, l, f'"{l.key[:-2]} {l.ident}"')
                if self.s.is_free(b, l):
                    pass
                elif l.key in NOT_IDENT_KEYS:
                    # Its question markers ("Source: ? (Qn), <address>") and a Quote block as a whole address
                    # ("Source: as printed, M2").
                    v = l.value.split(', ', 1)[1] if l.key == 'Source' and ', ' in l.value else l.value
                    look(' '.join([f'Q{n}' for n in sheet.QM_ANY.findall(sheet.outside(l.value))] + [quote_of(v)]),
                         l, f'"{l.key}"')
                else:
                    look(sheet.outside(l.value), l, f'"{l.key}"')
                for s in l.subs:
                    if s.key == 'Hardware': look(s.value, s, '"Hardware"')
                    elif s.key in ('Origin', 'Quote'):
                        m = sheet.ORIGIN.fullmatch(s.value)
                        if m is None: continue   # check 4 refused it already
                        for g, form in (('bid', 'ANSWER {}'), ('q', 'ANSWER Q{}'), ('man', 'MANUAL {}'),
                                        ('addr', 'PRINTED {}')):
                            if m.group(g) is not None:
                                look(form.format(quote_of(m.group(g)) if g == 'addr' else m.group(g)), s, f'"{s.key}"')

    def questions(self, values):
        """The questions named by the lines of values, each once, in the order of their numbers. A question is
        named as the sheet writes it, in a list as in a marker (und), and a repeat is found by the text of the
        identifier. A question written with a zero in front ("Q01") is refused before (zero_identifiers). The
        order is by the number, then by the text, read without int() (the digits may be many)."""
        found = set()
        for v in values:
            if v: found.update(QN.findall(v))
        def order(n):
            d = n.lstrip('0') or '0'
            return len(d), d, n
        return [f'{self.m}.Q{n}' for n in sorted(found, key=order)]

    def sources(self, *lines):
        """One source per Origin sub-line of the lines (checklist-format.md, "Sheet key, where it goes", Origin),
        in their order; a source that two lines give alike is written once."""
        out = []
        for o in (o for line in lines if line is not None for o in self.s.origins(line)):
            m = sheet.ORIGIN.fullmatch(o.value)
            if m is None: continue   # check 4 refused it already
            if m.group('req') is not None: s = {'kind': 'requirements', 'reference': m.group('req')}
            elif m.group('addr') is not None: s = {'kind': 'printed', 'reference': m.group('addr')}
            elif m.group('man') is not None:
                quote = self.s.ids.get(m.group('man'))
                page = quote.val('Page') if quote is not None else None
                s = {'kind': 'manual', 'reference': f'{m.group("man")}, {page}' if page else m.group('man')}
            elif m.group('prop') is not None: s = {'kind': 'proposed'}
            else: s = {'kind': 'arnaud', 'reference': o.value[len('ANSWER '):]}
            if 'reference' in s: self.string(s['reference'], o, 'the reference of an origin')
            if s not in out: out.append(s)
        return {'sources': out} if out else {}

    def hardware(self, v):
        def known(x):
            if x == 'always': return 'always'
            if x.startswith('not '): return {'notOption': f'{self.m}.{x[4:]}'}
            return {'option': f'{self.m}.{x}'}
        return self.dec(v, known)

    def sub_hardware(self, line):
        h = [x for x in line.subs if x.key == 'Hardware']
        return {'hardware': self.hardware(h[0].value)} if h else {}

    def placeholders(self, text, line):
        """{V7} -> {<m>.V7}, {V7.2} -> {<m>.V7.2}, {C1} -> {<m>.C1} (checklist-format.md, Row, Text). The
        placeholders are found and read as check 18 of sheet.py finds and reads them (PLACEHOLDER,
        PLACEHOLDER_FORM)."""
        def one(found):
            m = PLACEHOLDER_FORM.fullmatch(found.group(1))
            if m is None:   # check 18 (form) refused it already
                self.refuse(line, f'the placeholder {found.group(0)} is not a value or a column')
                return found.group(0)
            cell, allowed = m.group('cell'), self.cells_allowed
            if ZERO_IDENT.fullmatch(m.group('ident')):
                self.refuse(line, f'the placeholder {found.group(0)} writes the identifier {m.group("ident")} with a zero '
                                  'in front: the format writes the number of an identifier from 1, without a zero in '
                                  'front ("{V7}", never "{V07}")')
            if cell is not None:
                if len(cell) > 1 and cell.startswith('0'):
                    self.refuse(line, f'the placeholder {found.group(0)} writes its cell with a leading zero: the format '
                                      'writes a cell number without one ("{V7.2}", never "{V7.02}")')
                elif not fits_whole(cell) or int(cell) < 1:
                    self.refuse(line, f'the placeholder {found.group(0)} names cell {cell[:40]}: the cells are counted '
                                      'from 1, and their number fits a 64-bit integer')
                elif allowed and int(cell) > max(allowed):
                    self.refuse(line, f'the placeholder {found.group(0)} names cell {cell}, beyond the largest number of '
                                      f'cells allowed ({max(allowed)})')
            return '{' + f'{self.m}.{m.group("ident")}' + (f'.{cell}' if cell is not None else '') + '}'
        return PLACEHOLDER_RE.sub(one, text)

    def row_text(self, line):
        def known(x):
            return {LANGUAGE: self.placeholders(self.string(sheet.unquote(x), line, 'the text'), line)}
        return self.dec(line.value, known)

    # -------------------------------------------------- limits, rules, durations
    def limit(self, line, unit_of=None, printed=None, hardware=True):
        """One limit of the sheet grammar, or None for "none" without printed words. unit_of: the unit of what
        it judges, "none" or a "? (Qn)", or None when it is not known here."""
        v = line.value
        extra = {}
        if printed is not None: extra['printed'] = self.string(printed, line, 'the printed words')
        if hardware: extra.update(self.sub_hardware(line))
        if v == 'none':
            if printed is None: return None
            return {'none': True, **extra, **self.sources(line)}
        if sheet.is_qm(v):
            return {**self.und(v), **extra}
        m = self.match(LIMIT_RE, line)
        if m is None: return None
        level = self.dec(m.group('level'), lambda x: x)
        if m.group('word') is not None:
            unit = m.group('unit')
            word = m.group('word')
            if m.group('eq') is not None:
                # "at ? (Qn) or above": the side is decided, whether the number itself raises the level is Qn.
                side, raises = WORDS[m.group('eqside')][0], self.und(m.group('eq'))
            else:
                side = self.dec(word, lambda x: WORDS[x][0])
                raises = self.dec(word, lambda x: WORDS[x][1])
            number = self.dec(m.group('num'), lambda x: self.decimal(x, line, 'the number of the limit'))
            out = {'level': level, 'side': side, 'numberRaises': raises, 'number': number, 'unit': self.dec(unit, lambda x: x)}
        else:
            t, tu, c, cu = (m.group('t1'), m.group('t1u'), m.group('c1'), m.group('c1u')) if m.group('t1') is not None \
                else (m.group('t2'), m.group('t2u'), m.group('c2'), m.group('c2u'))
            raises = self.dec(m.group('tw'), lambda x: False) if m.group('t1') is not None else True
            # The two units of a tolerance are one unit of the format: check 4 (tolerance-units) asks that they are
            # the same. Where one of them is still "? (Qn)", the unit is not decided. The format names one question
            # per undecided unit: two different questions are refused, never one of them dropped.
            if sheet.is_qm(tu) and sheet.is_qm(cu) and tu != cu:
                self.refuse(line, f'the two units of the tolerance wait for two different questions ({tu} and {cu}): '
                                  'the format names one question for the one unit of a tolerance')
            unit = tu if sheet.is_qm(tu) else cu
            out = {'level': level,
                   'centre': self.dec(c, lambda x: self.decimal(x, line, 'the centre of the tolerance')),
                   'distance': self.dec(t, lambda x: self.decimal(x, line, 'the tolerance')),
                   'distanceRaises': raises, 'unit': self.dec(unit, lambda x: x)}
        if unit_of is not None and not sheet.is_qm(unit) and not sheet.is_qm(unit_of) and unit != unit_of:
            # Check 29 (limit-unit) of sheet.py refuses it first (decision D47 (12)); kept here, so that no such file
            # is ever written (decision D29).
            # Listed in checklist-format.md, "Refused by the decoder and by no check of the sheets".
            judged = 'no unit' if unit_of == 'none' else unit_of
            self.refuse(line, f'a limit in {unit} of something in {judged}: the format refuses a limit in another unit '
                              'than what it judges')
        return {**out, **extra, **self.sources(line)}

    def rule(self, line, code, printed=None):
        v = line.value
        extra = {'printed': self.string(printed, line, 'the printed words')} if printed is not None else {}
        if sheet.is_qm(v): return {**self.und(v), **extra}
        m = self.match(ROW_RULE_RE if code == 'V' else COLUMN_RULE_RE, line)
        if m is None: return {}
        ident = lambda x: self.dec(x, lambda y: f'{self.m}.{y}')
        level = self.dec(m.group('level'), lambda x: x)
        if m.group('a') is not None:
            word = m.group('word')
            out = {'level': level, 'first': ident(m.group('a')), 'side': self.dec(word, lambda x: WORDS[x][0]),
                   'equalRaises': self.dec(word, lambda x: WORDS[x][1]), 'second': ident(m.group('b'))}
        else:
            one = m.group('a1') is not None
            a, t, tu, b = (m.group('a1'), m.group('t1'), m.group('t1u'), m.group('b1')) if one \
                else (m.group('a2'), m.group('t2'), m.group('t2u'), m.group('b2'))
            out = {'level': level, 'first': ident(a), 'second': ident(b),
                   'distance': self.dec(t, lambda x: self.decimal(x, line, 'the tolerance of the rule')),
                   'distanceRaises': self.dec(m.group('tw'), lambda x: False) if one else True,
                   'unit': self.dec(tu, lambda x: x)}
        return {**out, **extra, **self.sources(line)}

    def duration(self, line):
        v = line.value
        if v == 'none': return None
        if sheet.is_qm(v): return self.und(v)
        m = self.match(DURATION_RE, line)
        if m is None: return None
        role = {'for': ROLES[m.group('role')]} if m.group('role') else {}
        yes = lambda x: x == 'yes'
        if m.group('dkg') is not None:
            return {'default': True, 'keepGoing': self.dec(m.group('dkg'), yes), **role, **self.sources(line)}
        return {'number': self.dec(m.group('n'), lambda x: self.decimal(x, line, 'the duration', zero=True)),
                'unit': self.dec(m.group('u'), lambda x: x), 'kind': self.dec(m.group('k'), lambda x: x),
                'keepGoing': self.dec(m.group('kg'), yes), **role, **self.sources(line)}

    # -------------------------------------------------- parts of a worksheet definition, columns of a printed table
    def body(self, b, code):
        """The keys of a part (cell types sheet) or of a column of a printed table (unit sheet)."""
        out = {}
        filled = b.val('Filled')
        out['filled'] = self.dec(filled, lambda x: FILLED[x])
        if b.one('Content'):
            out['content'] = self.text(b.val('Content'), b.one('Content'), 'the content')
        holds_unit = None
        if b.one('Holds'):
            hl = b.one('Holds')
            if sheet.is_qm(hl.value):
                out['holds'] = self.und(hl.value)
            elif (m := self.match(HOLDS_RE, hl)) is not None:
                t = m.group('type')
                # The types a part holds are those of the format: the grammar of sheet.py (HOLDS) allows no other.
                holds_unit = m.group('unit')
                h = {'type': self.dec(t, lambda x: TYPES.get(x, x)),
                     'unit': self.dec(holds_unit, lambda x: None if x == 'none' else x)}
                req = m.group('req')
                if req is not None:
                    h['required'] = self.dec(req, lambda x: x == 'required')
                if filled == 'by the diver' and req is None:
                    self.refuse(hl, 'a part filled by the diver says whether it is required or optional in the format')
                if filled in ('by the application', 'printed') and req is not None:
                    self.refuse(hl, f'"{req}" on a part filled {filled}: the format says it only of a part the diver fills')
                out['holds'] = h
        if filled == 'printed':
            # "Formula" on a printed part is refused by check 33 (formula) of sheet.py already.
            for k in ('Holds', 'Shown'):
                if b.one(k): self.refuse(b.one(k), f'"{k}" on a part that the form prints: the format refuses it')
        if b.one('Formula'):
            fl = b.one('Formula')
            v = fl.value
            if sheet.is_qm(v):
                out['formula'] = self.und(v)
            elif (m := self.match(FORMULA_RE[code], fl)) is not None:
                dividend, divisor = m.group('dividend'), m.group('divisor')
                asked = sorted({x for x in (dividend, divisor) if sheet.is_qm(x)})
                if len(asked) > 1:
                    # The format names one question for an undecided formula: two are refused, never one dropped.
                    self.refuse(fl, f'the formula waits for two different questions ({asked[0]} and {asked[1]}): the '
                                    'format names one question for an undecided formula')
                elif asked:
                    # One identifier of the formula is undecided: the format has no marker for a part of a formula,
                    # so the whole formula is undecided.
                    out['formula'] = self.und(asked[0])
                else:
                    if re.fullmatch(sheet.NUM, divisor):
                        d = {'number': self.decimal(divisor, fl, 'the divisor of the formula', zero=True)}
                    else:
                        d = self.ref(divisor, code)
                    out['formula'] = {'dividend': self.ref(dividend, code), 'divisor': d, **self.sources(fl)}
        if b.one('Shown'):
            sl = b.one('Shown')
            if filled == 'by the diver':
                # Listed in checklist-format.md, "Refused by the decoder and by no check of the sheets".
                self.refuse(sl, '"Shown" on a part filled by the diver: the format refuses it (diverPartComputed)')
            if sheet.is_qm(sl.value):
                out['shown'] = self.und(sl.value)
            else:
                m = self.match(SHOWN_RE, sl)
                if m is not None:
                    out['shown'] = {'decimals': self.dec(m.group('d'), lambda x: self.whole(x, sl, 'the number of decimals')),
                                    'rounding': self.dec(m.group('r'), lambda x: x)}
        limits = self.block_limits(b, holds_unit)
        if limits: out['limits'] = limits
        return out

    def block_limits(self, b, unit_of):
        """The Limit lines of a part or of a column, each with the words of the Printed limit before it."""
        limits, printed = [], None
        for l in b.lines:
            if l.key == 'Printed limit':
                printed = self.s.address(l.value)['text']
            elif l.key == 'Limit':
                # A Hardware sub-line under the Limit of a part or of a column is refused by check 3 (sub-line).
                x = self.limit(l, unit_of=unit_of, printed=printed, hardware=False)
                if x is not None: limits.append(x)
            else:
                printed = None
        return limits

    def ref(self, ident, code):
        """An identifier of a part (cell types sheet) or of a column (unit sheet)."""
        return f'{CELL_TYPES_ID}.{ident}' if code == 'WP' else f'{self.m}.{ident}'

    # ================================================== a unit sheet
    def model_file(self):
        s = self.s
        mb = s.model
        self.m = mb.val('Id')
        if self.m in (CELL_TYPES_ID, APP_TEXTS_ID):
            self.refuse(mb.one('Id'), f'the model identifier "{self.m}" is the identifier of another file of the format')
        cl = mb.one('Cells allowed')
        self.cells_allowed = None
        if sheet.is_qm(cl.value):
            cells = self.und(cl.value)
        else:
            cells = [self.whole(x, cl, 'a number of cells') for x in cl.value.split(', ')]
            if any(x is not None and x < 1 for x in cells): self.refuse(cl, 'a number of cells below 1')
            if len(set(cells)) != len(cells): self.refuse(cl, 'a number of cells given twice')
            self.cells_allowed = [x for x in cells if x is not None]
        model = {'id': self.m, 'name': self.text(mb.val('Name'), mb.one('Name'), 'the name'),
                 'cellsAllowed': cells,
                 'cellsByDefault': self.dec(mb.val('Cells by default'), lambda x: self.whole(x, mb.one('Cells by default'), 'the number of cells by default'))}
        options = [{'id': f'{self.m}.{b.ident}', 'name': self.text(b.val('Name'), b.one('Name'), 'the name')}
                   for b in mb.children if b.btype == 'option']
        batteries = [{'id': f'{self.m}.{b.ident}', 'name': self.text(b.val('Name'), b.one('Name'), 'the name')}
                     for b in mb.children if b.btype == 'battery']
        if options: model['options'] = options
        if batteries: model['batteries'] = batteries
        # checklist-format.md, "Questions that are not in a value": the model holds the questions of the blocks that
        # are outside every list.
        outside = [mb.val('Questions')]
        for b in s.blocks:
            if b.btype in ('source', 'option', 'battery', 'worksheet', 'column', 'nblock'):
                outside.append(b.val('Questions'))
            if b.btype == 'nblock' and sheet.is_qm(b.val('Kept')):
                outside.append(b.val('Kept'))
        qs = self.questions(outside)
        if qs: model['questions'] = qs

        sources = []
        for b in s.by_type.get('source', []):
            rev = b.val('Revision')
            sources.append({'key': b.ident, 'document': self.text(b.val('Document'), b.one('Document'), 'the document'),
                            'revision': 'nonePrinted' if rev == 'none printed'
                            else self.text(rev, b.one('Revision'), 'the revision')})
        worksheets = [self.worksheet(b) for b in s.by_type.get('worksheet', [])]
        lists = [self.checklist(b) for b in s.by_type.get('list', [])]
        return {**self.head('model'), 'model': model, 'sources': sources, 'worksheets': worksheets, 'lists': lists}

    def worksheet(self, b):
        d = b.val('Definition')
        out = {'id': f'{self.m}.{b.ident}', 'title': self.dec(b.val('Title'), lambda x: self.text_or_none(x, b.one('Title'), 'the title')),
               'definition': self.dec(d, lambda x: 'printedTable' if x == 'printed table' else f'{CELL_TYPES_ID}.{x}')}
        if b.val('Shows'): out['shows'] = [f'{APP_TEXTS_ID}.{x}' for x in self.idents(b.val('Shows'))]
        columns = []
        for c in b.children:
            col = {'id': f'{self.m}.{c.ident}',
                   'label': self.dec(c.val('Label'), lambda x: self.text_or_none(x, c.one('Label'), 'the label'))}
            if c.one('Part'):
                col['part'] = self.dec(c.val('Part'), lambda x: f'{CELL_TYPES_ID}.{x}')
                # The limits of this checklist on the part the column shows (decision D47 (8), (9)), in the unit of what
                # that part holds in cell-types.md.
                part = self.s.cell_part(c.val('Part')) if not sheet.is_qm(c.val('Part')) else None
                unit_of = None
                if part is None and not sheet.is_qm(c.val('Part')) and c.get('Limit'):
                    # Without cell-types.md beside the sheet, sheet.py says "not checked" (checks 29 and 33), and the
                    # generator cannot read what the part holds nor who fills it: a file whose column limit the decoder
                    # may refuse is never written (decisions D29 and D50 (a)).
                    self.refuse(c.get('Limit')[0], f'a limit of the column {c.ident} on {c.val("Part")}, which cell-types.md '
                                                   'holds, and there is no cell-types.md beside the sheet: the unit of the '
                                                   'part and who fills it cannot be read')
                if part not in (None, 'missing') and part.one('Holds') is not None:
                    unit_of = self.s.holds_unit(part.one('Holds').value) or None
                limits = self.block_limits(c, unit_of)
                if limits: col['limits'] = limits
            if c.one('Filled'):
                col.update(self.body(c, 'C'))
            columns.append(col)
        if not columns:
            self.refuse(b, f'the worksheet {b.ident} has no column: the format needs one column or more')
        out['columns'] = columns
        rules, printed = [], None
        for l in b.lines:
            if l.key == 'Printed limit': printed = self.s.address(l.value)['text']
            elif l.key == 'Rule': rules.append(self.rule(l, 'C', printed))
            else: printed = None
        if rules: out['rules'] = rules
        return out

    def checklist(self, b):
        rows = [r for r in self.s.rows() if self.s.row_list(r) is b]
        headers = [self.row(r) for r in rows if r.parent is b]
        out = {'id': f'{self.m}.{b.ident}', 'title': self.text(b.val('Title'), b.one('Title'), 'the title'),
               'kind': self.dec(b.val('Kind'), lambda x: x), 'version': self.whole(b.val('Version'), b.one('Version'), 'the version'),
               'madeFrom': [x for x in b.val('Made from').split(', ')]}
        if b.one('Shown after'):
            out['shownAfter'] = self.dec(b.val('Shown after'), lambda x: [f'{self.m}.{y}' for y in x.split(', ')])
        if headers: out['headers'] = headers
        sections = []
        for sec in b.children:
            if sec.btype != 'section': continue
            so = {'id': f'{self.m}.{sec.ident}',
                  'title': self.dec(sec.val('Title'), lambda x: self.text_or_none(x, sec.one('Title'), 'the title')),
                  'rows': [self.row(r) for r in sec.children]}
            qs = self.questions([sec.val('Questions')])
            if qs: so['questions'] = qs
            sections.append(so)
        out['sections'] = sections
        qs = self.questions([b.val('Questions')])
        if qs: out['questions'] = qs
        return out

    def row(self, r):
        s = self.s
        kind = r.val('Kind')
        out = {'id': f'{self.m}.{r.ident}', 'kind': self.dec(kind, lambda x: ROW_KINDS[x])}
        if r.val('Parent'): out['parent'] = f'{self.m}.{r.val("Parent")}'
        texts = [self.row_text(l) for l in r.get('Text')]
        if len(texts) == 1: out['text'] = texts[0]
        elif texts: out['text'] = texts
        if r.val('Field'): out['field'] = r.val('Field')
        if r.one('Step'): out['tick'] = self.dec(r.val('Step'), lambda x: x)
        roles = [self.dec(l.value, lambda x: ROLES[x]) for l in r.get('Role')]
        if roles: out['roles'] = roles
        # The value part (FORMAT.md, "Values and their limits"): the decision lines of each printed limit.
        _, printed = s.value_part(r)
        printed_of = {x.n: s.address(p.value)['text'] for p, run in printed for x in run}
        values = [self.value(r, l, printed_of) for l in r.get('Value V')]
        if values: out['values'] = values
        elif r.one('Value'): out['values'] = [] if r.val('Value') == 'none' else self.und(r.val('Value'))
        without = []
        for l in r.get('Limit'):
            x = self.limit(l, printed=printed_of.get(l.n))
            if any(sl.key == 'Hardware' for sl in l.subs):
                self.refuse(l, 'a hardware condition on a limit that judges no value: the format puts it on the limit '
                               'of a value only')
            if x is not None: without.append(x)
        if without: out['limitsWithoutValue'] = without
        rules = [self.rule(l, 'V') for l in r.get('Rule')]
        if rules: out['rules'] = rules
        durations = [d for d in (self.duration(l) for l in r.get('Duration')) if d is not None]
        if durations: out['durations'] = durations
        pd = [self.string(s.address(l.value)['text'], l, 'the printed duration') for l in r.get('Printed duration')]
        if pd: out['printedDurations'] = pd
        if r.one('Hardware'): out['hardware'] = self.hardware(r.val('Hardware'))
        fills = []
        for l in r.get('Fills'):
            w, cols = l.value.split(' ', 1)
            fills.append({'worksheet': f'{self.m}.{w}', 'columns': [f'{self.m}.{c}' for c in cols.split(', ')]})
        if fills: out['fills'] = fills
        if r.val('Worksheet'): out['worksheet'] = f'{self.m}.{r.val("Worksheet")}'
        if r.val('Shows'): out['shows'] = [f'{APP_TEXTS_ID}.{x}' for x in self.idents(r.val('Shows'))]
        # checklist-format.md, "Questions that are not in a value": the Questions line of the row, and the
        # "? (Qn)" of its Source and Place lines.
        qs = self.questions([r.val('Questions')] + [sheet.outside(l.value) for l in r.get('Source') + r.get('Place')])
        if qs: out['questions'] = qs
        return out

    def value(self, r, l, printed_of):
        v = l.value
        out = {'id': f'{self.m}.{l.ident}'}
        if sheet.is_qm(v):
            u = self.und(v)
            out.update({'type': u, 'unit': u, 'required': u})
            unit, vtype = v, v
        else:
            m = self.match(VALUE_RE, l)
            if m is None: return out
            vtype, unit = m.group('type'), m.group('unit')
            if vtype.startswith('battery '):
                out['type'] = 'battery'
                out['battery'] = f'{self.m}.{vtype.split(" ")[1]}'
            else:
                out['type'] = self.dec(vtype, lambda x: TYPES[x])
            out['unit'] = self.dec(unit, lambda x: None if x in ('none', *UNIT_BY_SETTING) else x)
            if unit in UNIT_BY_SETTING: out['unitBySetting'] = UNIT_BY_SETTING[unit]
            # "filled by the application": the diver never types it, so it is never required.
            out['required'] = self.dec(m.group('req'), lambda x: x == 'required')
            if m.group('pc'): out['perCell'] = True
        lab = next((x for x in r.get('Label V') if x.ident == l.ident), None)
        if lab is not None:
            out['label'] = self.dec(lab.value, lambda x: self.text_or_none(x, lab, 'the label'))
        options = [{'id': f'{self.m}.{o.ident}', 'text': self.text(o.value, o, 'the option')}
                   for o in r.get('Option V') if o.ident.split('.')[0] == l.ident]
        if options: out['options'] = options
        out.update(self.sub_hardware(l))
        limits = []
        for x in r.get('Limit V'):
            if x.ident != l.ident: continue
            lim = self.limit(x, unit_of=unit, printed=printed_of.get(x.n))
            if lim is None: continue
            if vtype in NO_NUMBER_TYPES and ('side' in lim or 'centre' in lim):
                # Check 29 (number-limit) of sheet.py refuses it first (decision D50 (a)); kept here, so that no
                # such file is ever written (decision D29).
                self.refuse(x, f'a limit with a number on a value of type {vtype}: the format allows only "none" or '
                               '"? (Qn)" there')
            limits.append(lim)
        if limits: out['limits'] = limits
        return out

    # ================================================== the cell types sheet
    def cell_types_file(self):
        s, self.m = self.s, CELL_TYPES_ID
        cell_types = [{'id': f'{self.m}.{b.ident}', 'name': self.text(b.val('Name'), b.one('Name'), 'the name'),
                       'kind': self.dec(b.val('Kind'), lambda x: CELL_KINDS[x]), **self.block_questions(b)}
                      for b in s.by_type.get('celltype', [])]
        levels = []
        for b in s.by_type.get('level', []):
            ll = b.one('Limit')
            if re.fullmatch(r'WP\d+', ll.value): limit = {'part': f'{self.m}.{ll.value}'}
            else:
                limit = self.limit(ll, hardware=False)   # check 3 (sub-line) refuses Hardware under it
            levels.append({'id': f'{self.m}.{b.ident}',
                           'cellType': self.dec(b.val('Cell type'), lambda x: 'all' if x == 'all' else f'{self.m}.{x}'),
                           'quantity': QUANTITIES[b.val('Quantity')], 'limit': limit, **self.block_questions(b)})
        definitions = []
        for b in s.by_type.get('wd', []):
            d = {'id': f'{self.m}.{b.ident}', 'what': self.string(b.val('What'), b.one('What'), 'What')}
            if b.val('Shows'): d['shows'] = [f'{APP_TEXTS_ID}.{x}' for x in self.idents(b.val('Shows'))]
            d['parts'] = [{'id': f'{self.m}.{p.ident}', **self.body(p, 'WP'), **self.block_questions(p)} for p in b.children]
            if not d['parts']: self.refuse(b, f'the worksheet definition {b.ident} has no part: the format needs one or more')
            d.update(self.block_questions(b))
            definitions.append(d)
        rules = []
        for b in s.by_type.get('grule', []):
            vl = b.one('Value')
            if sheet.is_qm(vl.value): value = self.und(vl.value)
            else:
                m = self.match(GRULE_RE, vl)
                if m is None: value = {}
                elif m.group('level'): value = {'level': m.group('level')}
                else:
                    value = {'number': self.decimal(m.group('num'), vl, 'the value')}
                    if m.group('unit'): value['unit'] = m.group('unit')
            rule = {'id': f'{self.m}.{b.ident}', 'what': self.string(b.val('What'), b.one('What'), 'What'), 'value': value}
            if b.one('Kind'): rule['kind'] = self.dec(b.val('Kind'), lambda x: x)
            if b.val('Default for'):
                rule['defaultFor'] = ROLES[b.val('Default for')]
                if 'undecided' not in value and (value.get('unit') not in ('s', 'min') or value.get('number') == '0'):
                    self.refuse(vl, 'a default duration is a number above zero in s or min in the format')
            # The origins of the Value and of the Kind: "minimum" or "maximum" of a default has its own.
            rule.update(self.sources(vl, b.one('Kind')))
            rule.update(self.block_questions(b))
            rules.append(rule)
        return {**self.head('cellTypes'), 'version': self.whole(s.head.val('Version'), s.head.one('Version'), 'the version'), 'cellTypes': cell_types,
                'levels': levels, 'worksheetDefinitions': definitions, 'generalRules': rules}

    # ================================================== the application texts sheet
    def app_texts_file(self):
        s, self.m = self.s, APP_TEXTS_ID
        texts = []
        # Only the part "## Texts": the part "## Interface texts" holds the texts of lib/l10n, which the application
        # does not read from this file, and is not carried; nor is the Key line of any block (FORMAT.md, "The
        # application texts sheet"; decision D115 (c) (1)).
        for b in s.texts('txpart'):
            t = {'id': f'{self.m}.{b.ident}', 'text': self.text(b.val('Text'), b.one('Text'))}
            ph = {}
            for l in b.get('Placeholder'):
                name = l.ident[1:-1]
                if not APP_PLACEHOLDER.fullmatch(name):
                    self.refuse(l, f'the placeholder {l.ident}: a name of small letters, digits and "_", starting with '
                                   'a letter, in the format')
                ph[name] = self.string(l.value, l, 'what the application puts in the placeholder')
            if ph: t['placeholders'] = {k: ph[k] for k in sorted(ph)}
            t.update(self.block_questions(b))
            texts.append(t)
        return {**self.head('appTexts'), 'version': self.whole(s.head.val('Version'), s.head.one('Version'), 'the version'), 'texts': texts}

    # ================================================== the whole file
    def head(self, kind):
        h = {'format': FORMAT_NAME, 'formatVersion': FORMAT_VERSION, 'kind': kind, 'defaultLanguage': LANGUAGE,
             'sheet': self.link}
        return h

    def generate(self, sealed_only=False):
        """The canonical text of the file of the sheet. Raises Refused."""
        s = self.s
        out = io.StringIO()
        s.check()
        if s.failures:
            s.report(out)
            lines = [x for x in out.getvalue().split('\n') if x and ': check ' in x and ': not checked' not in x
                     and ': info' not in x]
            raise Refused(self.path, [(1, '"sheet.py check" refuses the sheet:\n  ' + '\n  '.join(lines))])
        if not SHEET_FILE.fullmatch(self.path.name):
            raise Refused(self.path, [(1, 'the name of a sheet is small letters, digits and hyphens, then ".md", in '
                                          'the format')])
        v = s.validation
        if v is None:
            if sealed_only:
                raise Refused(self.path, [(1, 'the sheet is a draft, and --sealed-only refuses drafts (a public release '
                                              'is built from sealed sheets only)')])
            self.link = {'file': self.path.name, 'state': 'draft'}
        else:
            date, fp = v.val('Validated by Arnaud on'), v.val('Fingerprint')
            self.link = {'file': self.path.name, 'state': 'sealed', 'fingerprint': fp, 'validatedOn': date}
            self.problems += check_seal(s.data, (date, fp), s.validation_lines(), self.path.name)
        self.zero_identifiers()
        data = {'unit': self.model_file, 'cell types': self.cell_types_file,
                'application texts': self.app_texts_file}[s.kind]()
        if v is not None:
            lines = s.validation_lines()
            if lines and lines[-1][1]:
                self.problems += check_versions(data, lines[-1][1].group(4), self.path.name)
        if self.problems:
            raise Refused(self.path, sorted(set(self.problems), key=lambda p: p[0]))
        return canonical_text(data)


def generate(path, root='.', questions=None, sealed_only=False):
    return Generator(path, root, questions).generate(sealed_only)


def sheets_of(folder):
    return sorted(p for p in pathlib.Path(folder).glob('*.md') if p.name not in sheet.NOT_SHEETS)


def failure(path, e):
    """The message for a sheet on which the generator itself failed (not a refusal): the sheet and the error,
    never a traceback."""
    return f'{path}: refused: the generator failed on this sheet ({type(e).__name__}: {str(e)[:200]})'


def generate_folder(folder, out_dir, root='.', questions=None, sealed_only=False, out=sys.stdout):
    out_dir = pathlib.Path(out_dir)
    try:
        out_dir.mkdir(parents=True, exist_ok=True)
        for old in out_dir.glob('*.json'):
            if old.is_file(): old.unlink()
    except OSError as e:
        print(f'{out_dir}: the folder of the files cannot be prepared ({type(e).__name__}: {e})', file=out)
        return 1
    failed = 0
    for p in sheets_of(folder):
        target = out_dir / (p.stem + '.json')
        try:
            text = generate(p, root, questions, sealed_only)
            target.write_text(text, encoding='utf-8')
        except Refused as e:
            print(e.message(), file=out); failed = 1; continue
        except Exception as e:   # a fault on this sheet: it is named, every other sheet is still tried
            print(failure(p, e), file=out); failed = 1; continue
        print(f'{target}: written from {p}', file=out)
    return failed


def main(argv):
    args = argv[1:]
    sealed_only = '--sealed-only' in args
    args = [a for a in args if a != '--sealed-only']
    questions = None
    if '--questions' in args:
        i = args.index('--questions')
        if i + 1 >= len(args): raise SystemExit(__doc__)
        questions = args[i + 1]
        del args[i:i + 2]
    if len(args) == 3 and args[0] == 'sheet':
        try:
            text = generate(args[1], '.', questions, sealed_only)
            pathlib.Path(args[2]).write_text(text, encoding='utf-8')
        except Refused as e:
            print(e.message()); return 1
        except Exception as e:
            print(failure(args[1], e)); return 1
        print(f'{args[2]}: written from {args[1]}')
        return 0
    if len(args) == 3 and args[0] == 'folder':
        return generate_folder(args[1], args[2], '.', questions, sealed_only)
    raise SystemExit(__doc__)


if __name__ == '__main__':
    sys.exit(main(sys.argv))
