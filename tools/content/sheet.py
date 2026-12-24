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

"""Checks, seals, unseals and shows a content sheet. The specification is docs/content/FORMAT.md, format
version 3 (version 2 as corrected after the trial on real forms, grown by decision D47): its syntax, its tables of keys and its section
"What the script checks", whose numbered checks are implemented below one by one, each under its number.

Run from the repository root:

  python3 -I tools/content/sheet.py check  docs/content/<sheet>.md
  python3 -I tools/content/sheet.py seal   docs/content/<sheet>.md --date YYYY-MM-DD --words "<his words>"
  python3 -I tools/content/sheet.py unseal docs/content/<sheet>.md
  python3 -I tools/content/sheet.py view   docs/content/<sheet>.md <out.md>

check prints one line per failure (file, line, number of the check, part of the check, block, what is
wrong) and exits 0 only when no check fails. It writes nothing. seal refuses what checks 40 to 44
refuse, otherwise writes the part "## Validation" and one line of VALIDATIONS.md, then checks the result
and restores both files if the result fails. unseal removes the part "## Validation", and only it.
view writes a Markdown view of a sheet for reading; nothing reads it back.

Where the files are looked for:
  - from the repository root (the current directory): REQUIREMENTS.md, docs/step-5/plan.md,
    docs/step-3/evidence/claims.json, docs/step-7/questions-for-arnaud.md, and the paths of the
    "Transcription" and "File" lines;
  - in the folder of the sheet: cell-types.md, app-texts.md and VALIDATIONS.md;
  - from the repository root too: lib/l10n/app_en.arb, the English texts of the application, whose keys the "Key"
    lines of app-texts.md name (decision D115 (c)).

When check 1 or check 2 fails, the lines cannot be read as a sheet and no later check runs.

One failure, one number. Several checks name the same thing; the most specific check reports it and a
more general one stays silent (FORMAT.md, "What the script checks"). Each failure also names its part:
the part codes are the keys of PARTS below, and every part has a test (tools/content/tests).
"""
import datetime, hashlib, json, pathlib, re, sys

REQ_FILE = 'REQUIREMENTS.md'
PLAN_FILE = 'docs/step-5/plan.md'
CLAIMS_FILE = 'docs/step-3/evidence/claims.json'
QUESTIONS_FILE = 'docs/step-7/questions-for-arnaud.md'
VALIDATIONS = 'VALIDATIONS.md'
NOT_SHEETS = ('FORMAT.md', VALIDATIONS)
# The English texts of the application (lib/l10n, the template of "flutter gen-l10n"): a "Key" line of a Text block
# names one of its keys (FORMAT.md, "The application texts sheet"; decision D115 (c)).
ARB_FILE = 'lib/l10n/app_en.arb'
ARB_KEY = r'[a-z][A-Za-z0-9_]*'
REQ_MIN = 15          # FORMAT.md, "Origins": a REQ origin quotes at least a whole clause
GENERAL = 'GENERAL'   # ANSWER GENERAL F2: a question of docs/step-7/questions-for-arnaud.md

# ------------------------------------------------------------------ shared grammar (FORMAT.md, "Tables of keys")
QM = r'\? \(Q\d+\)'
NUM = r'(?:0|[1-9]\d*)(?:\.\d*[1-9])?'
DATE = r'\d{4}-\d{2}-\d{2}'
UNIT = r'(?:mV|V|bar|%|s|min|h|months|years)'
# The unit of a typed number that follows the Metric or Imperial setting (FORMAT.md version 3, decision D47 (2) to
# (4)): written on a value of type number only, never in a limit, a level, a part, a general rule or a tolerance.
SETTING_UNIT = r'(?:m or ft|kg or lb)'
LEVEL = r'(?:info|warning|critical)'
WORD = r'(?:at or below|at or above|below|above)'
ROLE = r'(?:negative check|positive check|pre-breathe)'
TYPE = (r'(?:number|choice|text|date|cell millivolts in air|cell millivolts in oxygen|battery B\d+|hours and minutes'
        r'|cell age from installation)')
# What a part of a worksheet, or a column of a printed table, can hold: a list of its own (decision D47 (18)), the
# types of the format (checklist-format.md, "Parts", holds).
HOLDS_TYPE = r'(?:number|text|date|cell millivolts in air|cell millivolts in oxygen|linearity)'
# The third word of a value that the application fills and the diver never types (decision D47 (6)): only the type
# "cell age from installation" takes it, and it takes no other.
FILLED_BY_APP = 'filled by the application'
KEY = r'[A-Z]+'
LABEL = r'[A-Z]\d+(?:\.\d+)?'
QUOTED = r'"[^\n]*"'


def q(x):
    """x, or ? (Qn) in its place."""
    return f'(?:{x}|{QM})'


def named(name, x):
    """x as a named group: tools/content/generate.py reads the parts of a line through these names, so that
    it reads a line with this grammar and no other. A name changes nothing of what a pattern matches."""
    return f'(?P<{name}>{x})'


TOL = (f'{named("tw", f"more than|{QM}")} {named("t1", q(NUM))} {named("t1u", q(UNIT))} from {named("c1", q(NUM))} {named("c1u", q(UNIT))}'
       f'|{named("t2", q(NUM))} {named("t2u", q(UNIT))} or more from {named("c2", q(NUM))} {named("c2u", q(UNIT))}')
# The word of a limit; "at ? (Qn) or above" decides the side while whether the number itself raises the level is the
# question Qn (decision D47 (10)).
LIMIT_WORD = f'{q(WORD)}|at {named("eq", QM)} or {named("eqside", "above|below")}'
LIMIT = f'{named("level", q(LEVEL))} when (?:{named("word", LIMIT_WORD)} {named("num", q(NUM))} {named("unit", q(UNIT))}|{TOL})'
VALUE = (f'{named("type", q(TYPE))}, {named("unit", q(UNIT + "|" + SETTING_UNIT + "|none"))}, '
         f'{named("req", q("required|optional|" + FILLED_BY_APP))}{named("pc", ", per cell")}?')
HOLDS = f'{named("type", q(HOLDS_TYPE))}, {named("unit", q(UNIT + "|none"))}(?:, {named("req", q("required|optional"))})?'
DURATION = (f'(?:{named("n", q(NUM))} {named("u", q("s|min"))}, {named("k", q("minimum|maximum"))}, keep going {named("kg", q("yes|no"))}'
             f'|default, keep going {named("dkg", q("yes|no"))})(?:, for {named("role", ROLE)})?')
HARDWARE = r'(?:always|O\d+|not O\d+)'
SHOWN = f'{QM}|{named("d", q(r"\d+"))} decimals, {named("r", q("cut|rounded"))}'
GRULE_VALUE = q(f'{named("num", NUM)}(?: {named("unit", UNIT)})?|{named("level", LEVEL)}')


def rule_re(ident):
    i = q(ident)
    return (f'{named("level", q(LEVEL))} when (?:{named("a", i)} {named("word", q(WORD))} {named("b", i)}'
            f'|{named("a1", i)} {named("tw", f"more than|{QM}")} {named("t1", q(NUM))} {named("t1u", q(UNIT))} from {named("b1", i)}'
            f'|{named("a2", i)} {named("t2", q(NUM))} {named("t2u", q(UNIT))} or more from {named("b2", i)})')


def formula_re(ident):
    return f'{named("dividend", q(ident))} divided by {named("divisor", f"{q(ident)}|{NUM}")}'


ADDRESS = re.compile(r'(?P<key>[A-Z]+) (?:(?P<item>S\d+\.\d+)(?: (?P<form>part|sub) "(?P<t1>.+)"| "(?P<t2>.+)")?'
                     r'|(?P<kind>header|section|table|other) "(?P<t3>.+)")|(?P<m>M\d+)')
ORIGIN = re.compile(r'REQ "(?P<req>.+)"|ANSWER A(?P<a>\d+)(?: (?P<al>[a-z]))?|ANSWER P(?P<p>\d+)|ANSWER Q(?P<q>\d+)'
                    r'|ANSWER GENERAL (?P<gen>' + LABEL + r')'
                    r'|ANSWER (?P<bid>[A-Z]+\d+(?:\.[a-z])?) (?P<bdate>' + DATE + r')|ANSWER (?P<akey>[A-Z]+) "(?P<atext>.+)"'
                    r'|PRINTED (?P<addr>.+)|MANUAL (?P<man>M\d+)|(?P<prop>PROPOSED)')
PLACEHOLDER = re.compile(r'\{([^{}]*)\}')
# What a placeholder of the Text of a row holds (check 18); generate.py reads it through these names.
PLACEHOLDER_FORM = re.compile(r'(?P<ident>V\d+|C\d+)(?:\.(?P<cell>\d+))?')
QM_ANY = re.compile(r'\? \(Q(\d+)\)')


# ------------------------------------------------------------------ a text of the part "## Interface texts"
# A text of that part is written as the ARB file writes it: an ICU message (FORMAT.md, "The application texts
# sheet"; decision D115 (c) (3)). The reader below knows what "flutter gen-l10n" reads in lib/l10n, whose l10n.yaml
# does not set use-escaping, so that an apostrophe is a plain character: plain text; an argument "{name}"; and an
# argument "{name, plural, ...}", "{name, select, ...}" or "{name, selectordinal, ...}" whose forms are
# "<selector>{<message>}", "other" among them. A placeholder of such a text is an argument of the message,
# whatever the depth at which it stands.
class NotAMessage(Exception):
    pass


ICU_NAME = r'[A-Za-z_][A-Za-z0-9_]*'
_ICU_ARG = re.compile(r'\{\s*(' + ICU_NAME + r')\s*([},])')
_ICU_KIND = re.compile(r'\s*(plural|selectordinal|select)\s*,')
_ICU_FORM = re.compile(r'\s*(=\d+|' + ICU_NAME + r')\s*\{')


def icu_message(text):
    """The parts of an ICU message, or NotAMessage. A part is a string of plain text, ('arg', name) for "{name}", or
    ('choice', name, kind, [(selector, raw text of the form, parts of the form)]) for a plural or a select."""
    parts, i = _icu_parts(text, 0)
    if i != len(text): raise NotAMessage(f'a "}}" without its "{{" at character {i + 1}')
    return parts


def _icu_parts(s, i):
    parts, start = [], i
    while i < len(s):
        c = s[i]
        if c == '}': break
        if c != '{': i += 1; continue
        if i > start: parts.append(s[start:i])
        m = _ICU_ARG.match(s, i)
        if not m: raise NotAMessage(f'a "{{" at character {i + 1} that opens no argument')
        name = m.group(1)
        if m.group(2) == '}':
            parts.append(('arg', name)); i = start = m.end(); continue
        k = _ICU_KIND.match(s, m.end())
        if not k: raise NotAMessage(f'the argument {{{name}, ...}} is not a plural nor a select')
        j, forms = k.end(), []
        while True:
            while j < len(s) and s[j].isspace(): j += 1
            if j < len(s) and s[j] == '}': break
            f = _ICU_FORM.match(s, j)
            if not f: raise NotAMessage(f'the argument {{{name}, {k.group(1)}, ...}} has a form that is not "<selector>{{...}}"')
            sub, e = _icu_parts(s, f.end())
            if e >= len(s): raise NotAMessage(f'a form of {{{name}, {k.group(1)}, ...}} is not closed')
            forms.append((f.group(1), s[f.end():e], sub))
            j = e + 1
        sels = [x[0] for x in forms]
        if 'other' not in sels or len(set(sels)) != len(sels):
            raise NotAMessage(f'the argument {{{name}, {k.group(1)}, ...}} has no form "other", or a form twice')
        parts.append(('choice', name, k.group(1), forms))
        i = start = j + 1
    if i > start: parts.append(s[start:i])
    return parts, i


def icu_arguments(parts):
    """The names of the arguments of a message read by icu_message, each once, in the order of the text."""
    out = []
    for p in parts:
        if isinstance(p, str): continue
        if p[1] not in out: out.append(p[1])
        if p[0] == 'choice':
            for _, _, sub in p[3]:
                for x in icu_arguments(sub):
                    if x not in out: out.append(x)
    return out


ELLIPSIS = ('…', '...')
VERSIONS = r'(?:L\d+=\d+(?: L\d+=\d+)*|sheet=\d+)'
VLINE = re.compile(r'- (\S+\.md), (' + DATE + r'), (sha256:[0-9a-f]{64}), (' + VERSIONS + r'), "(.*)"')

# Kinds of sheet, the codes of their identifiers (order of "Identifiers") and the order of their parts.
CODES = {'unit': ['L', 'S', 'R', 'V', 'Q', 'O', 'B', 'W', 'C', 'M', 'N'],
         'cell types': ['CT', 'LV', 'WD', 'WP', 'GR', 'Q'],
         'application texts': ['TX', 'Q']}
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
    # Two parts of Text blocks (decision D115 (c) (1)): "## Texts", which the generator carries into the file of the
    # application texts, and "## Interface texts", the texts of lib/l10n, which it does not carry.
    'application texts': [(r'# Content sheet: (.+)', 'head', None), (r'## Texts', 'txpart', None),
                          (r'## Interface texts', 'itpart', None),
                          (r'### Text (TX\d+)', 'text', 'txpart itpart'), (r'## Questions for Arnaud', 'qpart', None),
                          (r'### (Q\d+)', 'question', 'qpart'), (r'## Validation', 'validation', None)],
}
PART_ORDER = {'unit': r'head sources model (worksheet )*(list )+npart qpart (validation )?',
              'cell types': r'head ctpart lvpart (wd )*grpart qpart (validation )?',
              'application texts': r'head txpart (itpart )?qpart (validation )?'}
BLOCK_CODE = {'list': 'L', 'section': 'S', 'row': 'R', 'question': 'Q', 'option': 'O', 'battery': 'B',
              'worksheet': 'W', 'column': 'C', 'quote': 'M', 'nblock': 'N', 'celltype': 'CT', 'level': 'LV',
              'wd': 'WD', 'part': 'WP', 'grule': 'GR', 'text': 'TX'}
WITH_ARNAUD = {'source', 'model', 'option', 'battery', 'worksheet', 'column', 'list', 'section', 'row', 'nblock',
               'question', 'celltype', 'level', 'wd', 'part', 'grule', 'text'}

# ------------------------------------------------------------------ tables of keys
# Each key: (name, rank, origin, repeated). Keys of equal rank may alternate; their order is then checked by
# a rule of its own (the value part of a row, Source and Printed). origin is one of:
#   'no'      no Origin sub-line;              'yes'   at least one, unless the value is a whole ? (Qn);
#   'text'    a short text: check 16;          'value' Value: none of a row (check 23);
#   'limit'   Limit lines (checks 21, 29, 17); 'duration' (checks 22, 31); 'moved' (34); 'optional' (31);
#   'kept'    Kept: no (17).
# A key named 'X V' carries a value identifier. Questions, History and Arnaud close every block with Arnaud.
T = {
    'head': [('Sheet', 0, 'no', 0), ('Format', 1, 'no', 0), ('Version', 2, 'no', 0), ('Last numbers', 3, 'no', 0),
             ('Removed', 4, 'no', 0)],
    'source': [('Document', 0, 'text', 0), ('Revision', 1, 'text', 0), ('File', 2, 'no', 0), ('Address', 3, 'no', 0),
               ('SHA-256', 4, 'no', 0), ('Transcription', 5, 'no', 0)],
    'quote': [('From', 0, 'no', 0), ('Page', 1, 'no', 0), ('Text', 2, 'no', 0), ('Evidence', 3, 'no', 0)],
    'model': [('Id', 0, 'no', 0), ('Name', 1, 'text', 0), ('Cells allowed', 2, 'yes', 0),
              ('Cells by default', 3, 'yes', 0)],
    'option': [('Name', 0, 'text', 0)], 'battery': [('Name', 0, 'text', 0)],
    'worksheet': [('Title', 0, 'text', 0), ('Definition', 1, 'no', 0), ('Printed limit', 2, 'no', 1),
                  ('Rule', 2, 'yes', 1), ('Shows', 3, 'no', 0)],
    'column': [('Label', 0, 'text', 0), ('Part', 1, 'yes', 0), ('Filled', 2, 'yes', 0), ('Content', 3, 'text', 0),
               ('Holds', 4, 'no', 0), ('Formula', 5, 'yes', 0), ('Shown', 6, 'yes', 0),
               ('Printed limit', 7, 'no', 1), ('Limit', 7, 'limit', 1)],
    'list': [('Title', 0, 'text', 0), ('Kind', 1, 'no', 0), ('Version', 2, 'no', 0), ('Made from', 3, 'no', 0),
             ('Shown after', 4, 'yes', 0)],
    'section': [('Title', 0, 'text', 0)],
    'row': [('Kind', 0, 'no', 0), ('Parent', 1, 'no', 0), ('Text', 2, 'no', 1), ('Source', 3, 'no', 1),
            ('Printed', 3, 'no', 1), ('Why', 4, 'yes', 0), ('Place', 5, 'moved', 0), ('Field', 6, 'no', 0),
            ('Step', 7, 'optional', 0), ('Role', 8, 'yes', 1),
            ('Value', 9, 'value', 1), ('Value V', 9, 'yes', 1), ('Label V', 9, 'text', 1), ('Option V', 9, 'text', 1),
            ('Printed limit', 9, 'no', 1), ('Limit', 9, 'limit', 1), ('Limit V', 9, 'limit', 1), ('Rule', 9, 'yes', 1),
            ('Printed duration', 10, 'no', 1), ('Duration', 11, 'duration', 1), ('Hardware', 12, 'no', 0),
            ('Fills', 13, 'no', 1), ('Worksheet', 14, 'no', 0), ('Shows', 15, 'no', 0)],
    'nblock': [('Item', 0, 'no', 0), ('Printed', 1, 'no', 0), ('Kept', 2, 'kept', 0)],
    'question': [('About', 0, 'no', 0), ('Question', 1, 'no', 0), ('Waits for', 2, 'no', 0)],
    'validation': [('Validated by Arnaud on', 0, 'no', 0), ('His words', 1, 'no', 0), ('Fingerprint', 2, 'no', 0)],
    'celltype': [('Name', 0, 'text', 0), ('Kind', 1, 'yes', 0)],
    'level': [('Cell type', 0, 'no', 0), ('Quantity', 1, 'no', 0), ('Limit', 2, 'limit', 0)],
    'wd': [('What', 0, 'no', 0), ('Shows', 1, 'no', 0)],
    'part': [('Filled', 0, 'yes', 0), ('Content', 1, 'text', 0), ('Holds', 2, 'no', 0), ('Formula', 3, 'yes', 0),
             ('Shown', 4, 'yes', 0), ('Limit', 5, 'limit', 1)],
    'grule': [('What', 0, 'no', 0), ('Value', 1, 'yes', 0), ('Kind', 2, 'yes', 0), ('Default for', 3, 'no', 0)],
    'text': [('Key', 0, 'no', 0), ('Text', 1, 'text', 0), ('Shown', 2, 'no', 0), ('Placeholder', 3, 'no', 1)],
}
for _b in WITH_ARNAUD:
    if _b != 'question':
        T[_b] = T[_b] + [('Questions', 90, 'no', 0)]
    T[_b] = T[_b] + [('History', 91, 'no', 1), ('Arnaud', 91, 'no', 0)]
REQUIRED = {'head': ['Sheet', 'Format', 'Last numbers', 'Removed'],
            'source': ['Document', 'Revision'], 'quote': ['From', 'Page', 'Text', 'Evidence'],
            'model': ['Id', 'Name', 'Cells allowed', 'Cells by default'], 'option': ['Name'], 'battery': ['Name'],
            'worksheet': ['Title', 'Definition'], 'column': ['Label'], 'list': ['Title', 'Kind', 'Version', 'Made from'],
            'section': ['Title'], 'row': ['Kind'], 'nblock': ['Item', 'Kept'], 'question': ['About', 'Question'],
            'celltype': ['Name', 'Kind'], 'level': ['Cell type', 'Quantity', 'Limit'], 'wd': ['What'], 'part': ['Filled'],
            'grule': ['What', 'Value'], 'text': ['Text', 'Shown'], 'validation': []}
for _b in WITH_ARNAUD:
    REQUIRED[_b] = REQUIRED[_b] + ['Arnaud']
# Free text (FORMAT.md, "Texts, ? and none"): a "?" in it is text. Shown is free only in a Text block.
FREE = {'Question', 'Why', 'What', 'Page', 'Placeholder', 'Arnaud'}
TEXT_KEYS = {'Document', 'Revision', 'Name', 'Title', 'Label', 'Label V', 'Option V', 'Content'}
VALUE_PART = {'Value', 'Value V', 'Label V', 'Option V', 'Printed limit', 'Limit', 'Limit V', 'Rule'}
# Keys of a row that only a step, or a sub-step with its own tick, may have (FORMAT.md, "Sub-steps").
TICK_KEYS = ['Role', 'Value', 'Value V', 'Label V', 'Option V', 'Printed limit', 'Limit', 'Limit V', 'Rule',
             'Printed duration', 'Duration']
ROW_KINDS_OF = {'Parent': {'sub-step', 'note', '?'}, 'Text': 'not worksheet', 'Source': 'not worksheet',
                'Printed': 'not worksheet', 'Why': 'not worksheet', 'Place': 'not header', 'Field': {'header'},
                'Hardware': 'not header', 'Worksheet': {'worksheet'}, 'Shows': 'not header',
                'Fills': {'step', 'sub-step'}}
QUANTITY_UNITS = {'age from installation': ('months', 'years'), 'age from manufacture': ('months', 'years'),
                  'millivolts in air': ('mV',), 'millivolts in oxygen': ('mV',), 'linearity': ('%',)}
SETTING_UNITS = SETTING_UNIT[3:-1].split('|')
TYPE_UNITS = {'number': UNIT[3:-1].split('|') + SETTING_UNITS + ['none'], 'choice': ['none'], 'text': ['none'],
              'date': ['none'], 'cell millivolts in air': ['mV'], 'cell millivolts in oxygen': ['mV'], 'battery': ['V', '%'],
              'hours and minutes': ['none'],
              'cell age from installation': list(QUANTITY_UNITS['age from installation'])}
# The types that are never "per cell" (check 28, never-per-cell), and the type that always is and that the
# application fills (age-per-cell, filled-by-application).
NEVER_PER_CELL = ('choice', 'text', 'hours and minutes')
CELL_AGE = 'cell age from installation'
# The types whose value holds no number that a limit can judge: a limit on such a value is "none" or "? (Qn)",
# never a limit with a number (check 29, number-limit). The decoder refuses a number in a limit of every type that
# is not a number, the two cell millivolts or a battery (checklist-format.md, "Values"; decision D50 (a)).
# tools/content/generate.py imports it.
NO_NUMBER_TYPES = ('choice', 'text', 'date', 'hours and minutes', CELL_AGE)

# ------------------------------------------------------------------ the parts of each check
# (check, part) -> what the part refuses. Every failure the script prints names one of these, and the
# tests hold one sheet per part that fails that part and nothing else.
PARTS = {
    (1, 'utf8'): 'the bytes are not valid UTF-8', (1, 'bom'): 'byte order mark', (1, 'cr'): 'carriage return',
    (1, 'tab'): 'tab', (1, 'trailing-space'): 'space at the end of a line', (1, 'final-lf'): 'not one final line feed',
    (2, 'line'): 'a line that is not empty, a heading, a key line or a sub-line',
    (2, 'sub-line'): 'a sub-line that follows no key line',
    (3, 'heading'): 'a heading of no form of the format', (3, 'orphan'): 'a key line outside a block with keys',
    (3, 'parts'): 'the parts out of the order of the format', (3, 'outside-part'): 'a block outside its part',
    (3, 'quote-order'): 'a Source block after a Quote block', (3, 'option-order'): 'an Option block after a Battery block',
    (3, 'unknown-key'): 'a key of no table', (3, 'key-ident'): 'a key with a wrong identifier',
    (3, 'order'): 'keys out of the order of the table', (3, 'repeated'): 'a key repeated where the table does not allow it',
    (3, 'required'): 'a required key is missing', (3, 'sub-line'): 'a sub-line not allowed under its key',
    (3, 'sub-order'): 'a Hardware sub-line after an Origin sub-line',
    (3, 'label-after-value'): 'a Label line not directly after its Value line',
    (3, 'option-after-label'): 'an Option line not after the Label line of its value',
    (3, 'limit-in-group'): 'a Limit line outside the lines of its value',
    (3, 'value-after-trailing'): 'a Value line after the limits that belong to no value',
    (3, 'shown-after'): 'a reminder list without Shown after', (3, 'n-printed'): 'an N block of a whole item without Printed',
    (3, 'holds'): 'a part not printed without Holds', (3, 'grule-kind'): 'Kind without Default for, or the reverse',
    (3, 'rule-printed-table'): 'Rule or Printed limit in a worksheet that is not a printed table',
    (3, 'placeholder-missing'): 'a placeholder of a text without its Placeholder line',
    (3, 'placeholder-extra'): 'a Placeholder line that names no placeholder of the text',
    (4, 'grammar'): 'a value without the grammar of its table',
    (4, 'after-quote'): 'something follows the quoted string, or a double quote is alone',
    (4, 'empty-quote'): 'an empty quoted string', (4, 'ellipsis'): 'a text that is only an ellipsis',
    (4, 'question-mark'): 'a "?" outside quoted strings that is not "? (Q<number>)"',
    (4, 'origin-grammar'): 'an origin of no form of the format', (4, 'quote-proposed'): 'a Quote sub-line that is PROPOSED',
    (4, 'hardware-sub'): 'a Hardware sub-line without its grammar',
    (4, 'part-only-citing'): 'a part address outside a Source or Item line',
    (4, 'tolerance-units'): 'a tolerance whose two units differ', (4, 'level-unit'): 'a unit not of the quantity',
    (4, 'level-linearity'): 'a linearity level that does not cite its part, or a part cited by another level',
    (4, 'last-numbers'): 'Last numbers without the codes of the sheet in their order',
    (4, 'message'): 'a text of the part Interface texts that is not an ICU message',
    (5, 'sheet'): 'Sheet not the kind of the file', (5, 'format'): 'Format not 3',
    (5, 'version'): 'Version in a unit sheet, or missing in a sheet without lists',
    (6, 'block'): 'an identifier heads two blocks', (6, 'value'): 'an identifier heads two Value lines',
    (6, 'source-key'): 'two Source blocks have one key', (6, 'key-form'): 'a source key that is not three capital letters or more, or GENERAL',
    (6, 'key-twice'): 'a key of app_en.arb named by the Key lines of two Text blocks',
    (7, 'used-and-removed'): 'a number used and removed', (7, 'not-every-number'): 'not every number from 1 to the last one',
    (7, 'option-used-and-removed'): 'an option letter used and removed', (7, 'option-letters'): 'not every letter from a to the last one',
    (8, 'battery'): 'a battery that does not exist', (8, 'value'): 'the value of a Label, Option or Limit does not exist',
    (8, 'from'): 'From names no Source block', (8, 'cell-type'): 'a cell type that does not exist',
    (8, 'formula'): 'an identifier of a Formula that does not exist', (8, 'level-part'): 'a level cites no part with a Limit',
    (9, 'missing'): 'an identifier of another sheet that does not exist there',
    (9, 'key'): 'a Key that lib/l10n/app_en.arb does not have',
    (9, 'interface-text'): 'a Shows that names a text of the part Interface texts',
    (10, 'transcription-missing'): 'no Transcription line, and no Address with SHA-256',
    (10, 'transcription-file'): 'the file of Transcription does not exist', (10, 'file'): 'the file of File does not exist',
    (10, 'file-and-address'): 'File with Address or SHA-256', (10, 'no-file'): 'neither File nor Address with SHA-256',
    (10, 'sha'): 'SHA-256 not 64 hexadecimal digits',
    (11, 'resolve'): 'an address that does not resolve', (11, 'no-transcription'): 'an address in a source without transcription',
    (12, 'claims'): 'no verified claim holds the text', (12, 'transcription'): 'the text is not in the transcription',
    (13, 'text'): 'the text of an as printed row is not the text of its address',
    (13, 'blanks'): 'the placeholders are not as many as the runs of underscores',
    (14, 'address'): 'Printed without the address of the line before it', (14, 'text'): 'Printed is not the text of its address',
    (15, 'new-alone'): 'new with another Source line', (15, 'as-printed-once'): 'more than one as printed line',
    (15, 'printed-follows'): 'a changed, merged or undecided whole item not followed by its Printed line',
    (15, 'why'): 'a changed, merged or new row without a Why with an origin',
    (15, 'merged-origin'): 'a merged row whose Why has no REQ or ANSWER origin',
    (15, 'manual-status'): 'a Quote block cited with changed or merged',
    (15, 'why-kind'): 'a reminder in a checklist, or a note of an item, without a Why with an origin',
    (16, 'no-origin'): 'a short text without an origin', (16, 'not-found'): 'a short text that is not the text of its origin',
    (16, 'table-cell'): 'a cell of a table cited by another address than its table',
    (16, 'changed-reason'): 'a changed printed text without the REQ or ANSWER that asks for it',
    (17, 'req'): 'a REQ text not in one line of REQUIREMENTS.md', (17, 'req-short'): 'a REQ text shorter than a clause',
    (17, 'answer-plan'): 'an answer that is not in the plan', (17, 'default-plan'): 'a proposed default that is not in the plan',
    (17, 'answer-q'): 'ANSWER Q of a question that does not exist or is not answered',
    (17, 'history'): 'ANSWER of a block without a History line of that date',
    (17, 'answer-key'): 'an answer that is not in the answers of the transcription',
    (17, 'general'): 'ANSWER GENERAL of a general question that does not exist or is not answered',
    (17, 'printed'): 'a PRINTED origin whose address does not resolve', (17, 'manual'): 'MANUAL of a Quote block that does not exist',
    (17, 'needed'): 'a line without the origin that its table asks for', (17, 'kept-no'): 'Kept: no without a REQ or ANSWER origin',
    (17, 'origin-on-qm'): 'an origin under a value that is a whole ? (Qn)',
    (18, 'form'): 'a placeholder that is not a value or a column',
    (18, 'value'): 'a placeholder that names no value of the row, of a row above it or of a header of its list',
    (18, 'per-cell'): 'a cell of a value that is not per cell', (18, 'per-cell-index'): 'a per cell value without its cell',
    (18, 'column'): 'a placeholder of a column that the row does not fill',
    (18, 'filled-by-application'): 'a placeholder of a value that the application fills',
    (19, 'whole-and-piece'): 'an item cited as a whole and by a piece', (19, 'twice'): 'an item cited as a whole twice',
    (19, 'nowhere'): 'an item cited nowhere', (19, 'left'): 'a piece of an item left on no row and in no N block',
    (20, 'header'): 'a header field cited nowhere', (20, 'sub'): 'a sub-item of a cited item cited nowhere',
    (21, 'entry'): 'a printed limit without its Printed limit line',
    (21, 'decision-line'): 'a Printed limit line not directly followed by its decision line',
    (21, 'none-origin'): 'a none decision of a printed limit without an origin',
    (22, 'entry'): 'a printed duration without its Printed duration line',
    (22, 'none-origin'): 'Duration: none without an origin on a row with a Printed duration',
    (23, 'no-value'): 'an item with values to write and a row without a value',
    (24, 'reminder-list-kind'): 'a row of a reminder list that is not a reminder, note or sub-step',
    (24, 'header-place'): 'a header row that is not under its list', (24, 'not-in-section'): 'a row that is not a header outside a section',
    (24, 'key-kind'): 'a key that the kind of the row does not have',
    (24, 'required'): 'a key that the kind of the row requires is missing',
    (24, 'sub-address-kind'): 'a row that cites a sub-item and is not a sub-step',
    (25, 'missing'): 'a step without Step, Value, Limit, Duration or Hardware',
    (26, 'parent'): 'Parent that is not a row of the same section before', (26, 'no-parent'): 'a sub-step without Parent',
    (26, 'step-missing'): 'a sub-step under a step without Step', (26, 'step-extra'): 'a sub-step not under a step with Step',
    (27, 'tick-key'): 'a sub-step without its own tick with a key of a tick',
    (27, 'like-step'): 'a sub-step with its own tick not written like a step',
    (28, 'mix'): 'a mix of Value lines', (28, 'header-label'): 'a header row with a Label',
    (28, 'label-count'): 'a value without exactly one Label', (28, 'choice-options'): 'a choice with fewer than two options',
    (28, 'options-not-choice'): 'options on a value that is not a choice', (28, 'unit'): 'a unit not of the type',
    (28, 'mv-per-cell'): 'a millivolt value not per cell',
    (28, 'never-per-cell'): 'a choice, text, battery or hours and minutes per cell',
    (28, 'setting-unit'): 'a unit that follows the Metric or Imperial setting on a value whose type is not decided',
    (28, 'age-per-cell'): 'a cell age from installation that is not per cell',
    (28, 'filled-by-application'): '"filled by the application" on another type, or a cell age from installation without it',
    (28, 'label-other-row'): 'a Label of a value of another row', (28, 'header-value'): 'a header row with a Value but not Field: other',
    (28, 'header-one-value'): 'Field: other without exactly one Value',
    (29, 'plain-limit'): 'a row without values whose Limit lines are not one per printed limit, or one',
    (29, 'value-limit'): 'a value without a Limit line', (29, 'limit-without-id'): 'a Limit line without identifier not after a Printed limit',
    (29, 'limit-origin'): 'a Limit of a value without an origin', (29, 'header'): 'a header row with a Limit, Rule or Duration',
    (29, 'limit-unit'): 'a limit in another unit than what it judges',
    (29, 'number-limit'): 'a limit with a number on a value whose type holds no number',
    (29, 'setting-limit'): 'a limit with a number on a value whose unit follows the Metric or Imperial setting',
    (30, 'origin'): 'a rule without an origin', (30, 'values'): 'a rule of a row on identifiers that are not values',
    (30, 'first-row'): 'a rule not on the row of its first value', (30, 'columns'): 'a rule of a worksheet not on its columns',
    (31, 'role-origin'): 'a Role without an origin', (31, 'optional-origin'): 'Step: optional without an origin',
    (31, 'max-keep-going'): 'a maximum with keep going yes', (31, 'duration-origin'): 'a Duration without an origin',
    (31, 'default-role'): 'default without a negative or positive check role',
    (31, 'default-rule'): 'not exactly one general rule for the default of the role',
    (31, 'default-keep-going'): 'keep going yes on a default whose general rule is a maximum',
    (31, 'for-role'): 'several Duration lines not each for a different role of the row',
    (31, 'single-for'): 'one Duration line that ends with , for <role>',
    (31, 'pre-breathe'): 'a pre-breathe step that is mandatory',
    (32, 'option'): 'a Hardware that names no option of the Model part',
    (33, 'fills-worksheet'): 'Fills names no worksheet', (33, 'fills-column'): 'Fills names a column of another worksheet',
    (33, 'fills-twice'): 'two Fills lines of one row name one worksheet', (33, 'unfilled'): 'a column filled at no step',
    (33, 'part-and-own'): 'a column with Part and keys of its own', (33, 'part-missing'): 'a column of a definition without Part',
    (33, 'own-missing'): 'a column of a printed table without Filled and Holds',
    (33, 'formula'): 'a part filled by the application without Formula, or another part with one',
    (33, 'worksheet-row'): 'a worksheet row that names no worksheet',
    (33, 'fills-printed-limit'): 'a Printed limit on a row that only fills columns',
    (33, 'content'): 'Content without Filled: printed, or the reverse',
    (33, 'shown'): 'a part filled by the application without Shown',
    (33, 'column-limit'): 'limits on a column whose part is not known to be filled by the diver',
    (34, 'order'): 'rows that go back in the order of their source', (34, 'moved-origin'): 'Place: moved without an origin',
    (35, 'no-section'): 'a list without a section', (35, 'empty-section'): 'a section without a row',
    (35, 'made-from-source'): 'Made from names no Source block', (35, 'made-from-cited'): 'a source cited by a row and not in Made from',
    (35, 'shown-after-kind'): 'Shown after on a list that is not a reminder', (35, 'shown-after-list'): 'Shown after names no checklist list',
    (35, 'cells-default'): 'Cells by default not one of Cells allowed',
    (35, 'one-section-title'): 'the one section of a list repeats the title of the list',
    (36, 'missing-q'): 'a ? (Qn) or Questions line of a question that does not exist',
    (36, 'about'): 'a question whose About does not name the block', (36, 'about-exists'): 'an About that names nothing',
    (36, 'about-removed'): 'an open question whose About names a removed block',
    (36, 'questions-and-marker'): 'a Questions line that names a question the block already shows',
    (36, 'waits-for'): 'Waits for names no general question',
    (37, 'ok-with-marker'): 'ok on a block that holds a ? (Qn)', (37, 'history-form'): 'a History line without its form',
    (37, 'history-after'): 'a History line after the Arnaud line', (37, 'ok-date'): 'an ok whose date is not a date',
    (38, 'keys'): 'the validation part without its three keys', (38, 'part-bytes'): 'the validation part not as seal writes it',
    (38, 'fingerprint'): 'the fingerprint is not that of the bytes before the part',
    (38, 'refusal'): 'a sealed sheet that seal would refuse',
    (39, 'no-line'): 'VALIDATIONS.md has no line for the sheet', (39, 'line-form'): 'the line of VALIDATIONS.md without its form',
    (39, 'differs'): 'the line of VALIDATIONS.md differs from the part',
    (40, 'sealed'): 'seal of a sheet already sealed', (41, 'checks'): 'seal of a sheet that fails a check or is not checked',
    (42, 'marker'): 'seal of a sheet that holds a ? (Qn)', (42, 'not-ok'): 'seal of a sheet with an Arnaud line that is not ok',
    (42, 'unanswered'): 'seal of a sheet with an unanswered question',
    (43, 'line-form'): 'seal over a line of VALIDATIONS.md without its form',
    (43, 'down'): 'seal of a list or sheet version that went down', (43, 'unchanged-version'): 'seal of a changed sheet whose versions did not go up',
    (44, 'date'): 'seal with a date that is not a date, before an ok of the sheet or after today',
    (44, 'words'): 'seal with empty words or words on several lines', (44, 'recheck'): 'seal whose result fails check',
}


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


def outside(v):
    """The value with its quoted string (from the first double quote to the last one) taken out."""
    v = v or ''
    i, j = v.find('"'), v.rfind('"')
    return v if i < 0 else v[:i] + v[j + 1:]


def is_qm(v):
    return re.fullmatch(QM, v or '') is not None


def first_quoted(s):
    """In a transcription, a quoted string runs from a double quote to the next one."""
    m = re.search(r'"([^"]*)"', s)
    return m.group(1) if m else None


def valid_date(s):
    if not re.fullmatch(DATE, s or ''): return False
    try: datetime.date.fromisoformat(s)
    except ValueError: return False
    return True


def white(s):
    """Every run of white space, line feeds included, as one space (Evidence: claims only)."""
    return re.sub(r'\s+', ' ', s)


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
        self.section_titles = [re.sub(r' \((?:page|pages) [^)]*\)$', '', l[len('## Section: '):].rstrip())
                               for l in L if l.startswith('## Section: ')]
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
        cur, keep = None, []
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

    def cells(self):
        return {c for _, cs in self.tables for c in cs if c}


def read_general(text):
    """The labels of docs/step-7/questions-for-arnaud.md: label -> his answer, '' when his line is empty,
    None when the label has no Arnaud line (a bullet of part 3)."""
    out = {}
    if text is None: return out
    L = text.split('\n')
    for i, l in enumerate(L):
        m = re.match(r'(?:- )?\*\*(' + LABEL + r')\.', l)
        if not m: continue
        ans = None
        for k in L[i + 1:]:
            if re.match(r'(?:- )?\*\*' + LABEL + r'[. ]', k) or k.startswith('#'): break
            if k.startswith('- Arnaud:'):
                ans = k[len('- Arnaud:'):].strip(); break
        out.setdefault(m.group(1), ans)
    return out


def answered(ans):
    """True when an "Arnaud:" line of a question holds an answer.

    An empty line, a lone "?", and words that are empty or only "?" once the quotes and the
    "(chat, <date>)" or "(<date>)" ending are taken away, are not an answer.
    """
    if ans is None: return False
    words = re.sub(r'\s*\((?:chat, )?\d{4}-\d{2}-\d{2}\)\s*$', '', ans.strip()).strip()
    if len(words) >= 2 and words[0] == '"' and words[-1] == '"': words = words[1:-1].strip()
    return words not in ('', '?')


# ------------------------------------------------------------------ the sheet
class Sheet:
    def __init__(self, path, root='.', questions=None):
        self.path = pathlib.Path(path)
        self.root = pathlib.Path(root)
        self.questions_path = pathlib.Path(questions) if questions else self.root / QUESTIONS_FILE
        self.name = self.path.name
        self.kind = {'cell-types.md': 'cell types', 'app-texts.md': 'application texts'}.get(self.name, 'unit')
        self.failures, self.notes = [], []
        self._cache = {}

    # -------------------------------------------------- output
    def fail(self, n, part, line, block, msg):
        assert (n, part) in PARTS, (n, part)
        self.failures.append((n, line, block.name if isinstance(block, Block) else (block or '-'), msg, part))

    def note(self, n, line, block, msg, kind='not checked'):
        self.notes.append((kind, n, line, block.name if isinstance(block, Block) else (block or '-'), msg))

    def report(self, out=sys.stdout):
        for kind, n, line, b, msg in self.notes:
            print(f'{self.path}:{line}: {kind}: check {n} [{b}]: {msg}', file=out)
        for n, line, b, msg, part in sorted(self.failures, key=lambda f: (f[1], f[0])):
            print(f'{self.path}:{line}: check {n}.{part} [{b}]: {msg}', file=out)

    # -------------------------------------------------- files of the repository
    def rfile(self, rel):
        if rel not in self._cache:
            p = self.root / rel
            self._cache[rel] = p.read_text(encoding='utf-8') if p.is_file() else None
        return self._cache[rel]

    def general(self):
        if 'general' not in self._cache:
            p = self.questions_path
            self._cache['general'] = read_general(p.read_text(encoding='utf-8') if p.is_file() else None)
        return self._cache['general']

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
                s = Sheet(p, self.root, self.questions_path)
                s.raw_lines = p.read_text(encoding='utf-8').split('\n')
                s.parse()
                self._cache[ck] = s
        return self._cache[ck]

    # -------------------------------------------------- run
    def load(self):
        data = self.path.read_bytes()
        self.data = data
        self.check_1(data)
        if self.failures: return False
        self.raw_lines = data.decode('utf-8').split('\n')[:-1]
        self.check_2()
        if self.failures: return False
        self.parse()
        return True

    def check(self, upto=39):
        if not self.load(): return self
        for n in range(3, upto + 1):
            getattr(self, f'check_{n}')()
        self.infos()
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
                                                           'qpart', 'ctpart', 'lvpart', 'wd', 'grpart', 'txpart', 'itpart')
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
        self._vp = {}

    # -------------------------------------------------- helpers
    def rows(self):
        return self.by_type.get('row', [])

    def kind_of(self, r):
        k = r.val('Kind')
        return '?' if is_qm(k) else k

    def row_list(self, r):
        p = r.parent
        while p is not None and p.btype != 'list': p = p.parent
        return p

    def header_rows(self, lst):
        """The header rows of a list: the rows written under the list, before its first section (check 24). The
        generator puts these, and only these, in the headers of the list."""
        return [x for x in self.rows() if lst is not None and x.parent is lst]

    def removed(self):
        """The identifiers that the head lists in Removed."""
        h = self.head
        v = h.val('Removed') if h else None
        return set() if v in (None, 'none') else set(v.split(', '))

    # -------------------------------------------------- the two parts of Text blocks (decision D115 (c))
    @staticmethod
    def interface(b):
        """Whether a block is a Text block of the part "## Interface texts", which the generator does not carry."""
        return b.btype == 'text' and b.parent is not None and b.parent.btype == 'itpart'

    def texts(self, part):
        """The Text blocks of one part, in the order of the sheet: part is 'txpart' ("## Texts", the texts that
        tools/content/generate.py carries into the file) or 'itpart' ("## Interface texts", not carried)."""
        return [b for b in self.by_type.get('text', []) if b.parent is not None and b.parent.btype == part]

    def message(self, b):
        """The parts of the ICU message of a Text block of "## Interface texts" (icu_message), or None when its Text
        is not quoted. Raises NotAMessage."""
        t = unquote(b.val('Text'))
        return None if t is None else icu_message(t)

    def arb(self):
        """The keys of lib/l10n/app_en.arb (the keys that do not start with "@"), or None when the file does not
        exist or is not a JSON object."""
        if 'arb' not in self._cache:
            raw = self.rfile(ARB_FILE)
            try: data = json.loads(raw) if raw is not None else None
            except ValueError: data = None
            self._cache['arb'] = {k for k in data if not k.startswith('@')} if isinstance(data, dict) else None
        return self._cache['arb']

    def cell_part(self, ident):
        """The Part block WP<n> of the sibling cell-types.md: None when the sheet is cell-types.md, when the sibling
        does not exist (the caller prints "not checked"), or 'missing' when it has no such part (check 9 reports)."""
        if self.name == 'cell-types.md': return None
        ct = self.sibling('cell-types.md')
        if ct is None: return None
        p = ct.ids.get(ident)
        return p if p is not None and p.btype == 'part' else 'missing'

    def ancestors(self, r):
        rows = {x.ident: x for x in self.rows()}
        out, seen = [], {r.ident}
        while r.val('Parent'):
            nxt = rows.get(r.val('Parent'))
            if nxt is None or nxt.ident in seen: return out, False
            seen.add(nxt.ident); out.append(nxt); r = nxt
        return out, True

    def top_parent(self, r):
        anc, ok = self.ancestors(r)
        if not ok: return None
        return anc[-1] if anc else r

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

    def markers(self, b, seal=False):
        """(line, question number) of every ? (Qn) of a block outside quoted strings. Question lines are
        never read; Arnaud and History lines only for the seal."""
        for l in [x for y in b.lines for x in [y] + y.subs]:
            if l.key == 'Question' or (not seal and l.key in ('Arnaud', 'History')): continue
            free = self.is_free(b, l) and l.key not in ('Arnaud', 'History')   # no quoted string rule: read it all
            for n in QM_ANY.findall(l.value if free else outside(l.value)):
                yield l, n

    def address(self, s):
        m = ADDRESS.fullmatch(s or '')
        if not m: return None
        d = m.groupdict()
        d['text'] = d['t1'] if d['t1'] is not None else d['t2'] if d['t2'] is not None else d['t3']
        return d

    def no_transcription(self, key):
        b = self.sources.get(key)
        return b is not None and b.one('Transcription') is None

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
        if k == 'section': return None if x in t.section_titles else f'no section is titled "{x}"'
        if k == 'table': return None if t.table(x) else f'no table titled "{x}"'
        return None if any(x in r for r in t.other) else f'"{x}" is not in the other printed text'

    def address_text(self, a):
        if a['m']:
            q_ = self.ids.get(a['m'])
            return unquote(q_.val('Text')) if q_ else None
        if a['item'] and a['text'] is None:
            t = self.transcription(a['key'])
            it = t.items.get(a['item']) if t else None
            return it['text'] if it else None
        return a['text']

    def source_lines(self, r):
        """(line, status, parsed address or None) for each Source line of a row. status '?' is undecided."""
        out = []
        for l in r.get('Source'):
            m = re.fullmatch(r'(as printed|changed|merged|' + QM + r'), (.*)', l.value)
            if m: out.append((l, '?' if is_qm(m.group(1)) else m.group(1), self.address(m.group(2))))
            elif l.value == 'new': out.append((l, 'new', None))
        return out

    def all_lines(self, block):
        for l in block.lines:
            yield l
            yield from l.subs

    # -------------------------------------------------- the value part of a row (checks 3, 21, 29)
    def value_part(self, b):
        """Reads the Value, Label, Option, Printed limit, Limit and Rule lines of a row, the Printed limit,
        Limit and Rule lines of a Column or a Worksheet. Returns (problems, printed): problems are
        (check, part, line, message); printed is a list of (Printed limit line, its decision lines)."""
        if b.n in self._vp: return self._vp[b.n]
        lines, probs, printed = b.lines, [], []
        follow = {'row': ('Limit V', 'Limit'), 'column': ('Limit',), 'part': ('Limit',), 'worksheet': ('Rule',)}
        allowed = follow.get(b.btype, ())
        after_p = set()
        for i, l in enumerate(lines):
            if l.key != 'Printed limit': continue
            nxt = lines[i + 1] if i + 1 < len(lines) else None
            if nxt is None or nxt.key not in allowed:
                probs.append((21, 'decision-line', l.n, 'a "Printed limit" line not directly followed by its decision line'))
                printed.append((l, [])); continue
            run = []
            for x in lines[i + 1:]:
                if x.key != nxt.key or x.ident != nxt.ident or (x.key == 'Limit' and b.btype == 'row' and run): break
                run.append(x)
            after_p.update(x.n for x in run)
            printed.append((l, run))
        if b.btype == 'row':
            vp = [l for l in lines if l.key in VALUE_PART]
            valued = bool(b.get('Value V'))
            cur, trailing = None, False
            for i, l in enumerate(vp):
                prev = vp[i - 1] if i else None
                k = l.key
                if k == 'Value V':
                    if trailing: probs.append((3, 'value-after-trailing', l.n, f'"Value {l.ident}" after the limits that belong to no value'))
                    cur = l.ident
                elif k == 'Label V':
                    if not (prev and prev.key == 'Value V' and prev.ident == l.ident):
                        probs.append((3, 'label-after-value', l.n, f'"Label {l.ident}" is not directly after its Value line'))
                elif k == 'Option V':
                    v = l.ident.split('.')[0]
                    if not (prev and prev.key in ('Label V', 'Option V') and prev.ident.split('.')[0] == v):
                        probs.append((3, 'option-after-label', l.n, f'"Option {l.ident}" is not after the Label line of its value'))
                elif k == 'Limit V':
                    if l.ident != cur or trailing:
                        probs.append((3, 'limit-in-group', l.n, f'"Limit {l.ident}" is not among the lines of {l.ident}'))
                elif k == 'Limit' and valued:
                    if l.n not in after_p:
                        probs.append((29, 'limit-without-id', l.n, '"Limit" without a value identifier is only the decision of a "Printed limit"'))
                    trailing = True
                elif k == 'Rule' and valued:
                    trailing = True
            if not valued and (b.get('Limit') or b.get('Limit V')):
                lim = b.get('Limit')
                free = [l for l in lim if l.n not in after_p]
                np_ = len([p for p, run in printed if run and run[0].key == 'Limit'])
                if b.get('Limit V') or (np_ == 0 and len(lim) != 1) or (np_ and free):
                    probs.append((29, 'plain-limit', (lim or b.get('Limit V') or [b])[0].n,
                                  'a row with "Value: none" or "? (Qn)" has one "Limit" line, or one after each "Printed limit"'))
                elif any(not re.fullmatch(f'none|{QM}', l.value) for l in lim):
                    probs.append((29, 'plain-limit', lim[0].n, '"Limit" without a value identifier is "none" or "? (Qn)"'))
        self._vp[b.n] = (probs, printed)
        return probs, printed

    def _report_vp(self, n):
        for b in self.blocks:
            if b.btype not in ('row', 'column', 'worksheet', 'part'): continue
            if n == 3 and b.btype != 'row': continue
            for c, part, line, msg in self.value_part(b)[0]:
                if c == n: self.fail(c, part, line, b, msg)

    # ================================================== The file
    def check_1(self, data):
        try:
            text = data.decode('utf-8')
        except UnicodeDecodeError as e:
            self.fail(1, 'utf8', 1, None, f'not valid UTF-8 ({e})'); return
        if text.startswith('﻿'): self.fail(1, 'bom', 1, None, 'byte order mark')
        for n, l in enumerate(text.split('\n'), 1):
            if '\r' in l: self.fail(1, 'cr', n, None, 'carriage return')
            if '\t' in l: self.fail(1, 'tab', n, None, 'tab')
            if l.endswith(' '): self.fail(1, 'trailing-space', n, None, 'space at the end of the line')
        if not text.endswith('\n') or text.endswith('\n\n'):
            self.fail(1, 'final-lf', text.count('\n') + 1, None, 'the file does not end with exactly one line feed')

    def check_2(self):
        prev = 'empty'
        for n, l in enumerate(self.raw_lines, 1):
            if l == '': kind = 'empty'
            elif re.fullmatch(r'#{1,6} \S.*', l): kind = 'heading'
            elif re.fullmatch(r'- [^:]+:(?: .*)?', l): kind = 'key'
            elif re.fullmatch(r'  - [^:]+:(?: .*)?', l):
                kind = 'sub'
                if prev not in ('key', 'sub'): self.fail(2, 'sub-line', n, None, 'a sub-line that follows no key line')
            else:
                kind = 'bad'; self.fail(2, 'line', n, None, 'neither empty, a heading, a key line nor a sub-line')
            prev = kind

    def check_3(self):
        for n, raw in self.unknown_headings: self.fail(3, 'heading', n, None, f'heading not of a form of the format: {raw}')
        for l in self.orphans: self.fail(3, 'orphan', l.n, None, f'key line outside any block that has keys: {l.raw}')
        tops = [b for b in self.blocks if HEADINGS_PARENT(self.kind, b.btype) is None]
        seq = ''.join(b.btype + ' ' for b in tops)
        if not re.fullmatch(PART_ORDER[self.kind], seq):
            self.fail(3, 'parts', 1, None, f'the parts are not in the order of the format: {seq.strip()}')
        for b in self.blocks:
            if HEADINGS_PARENT(self.kind, b.btype) and b.parent is None:
                self.fail(3, 'outside-part', b.n, b, f'a {b.btype} block outside its part')
        for b in self.by_type.get('sources', []):
            seen_q = False
            for c in b.children:
                if c.btype == 'quote': seen_q = True
                elif seen_q: self.fail(3, 'quote-order', c.n, c, 'a Source block after a Quote block')
        for b in self.by_type.get('model', []):
            seen_b = False
            for c in b.children:
                if c.btype == 'battery': seen_b = True
                elif seen_b: self.fail(3, 'option-order', c.n, c, 'an Option block after a Battery block')
        for b in self.blocks:
            if b.btype not in T:
                for l in b.lines: self.fail(3, 'unknown-key', l.n, b, f'this part has no keys: {l.key}')
                continue
            if b.btype == 'validation': continue   # check 38
            self._keys_of_block(b)
        self._report_vp(3)

    def _keys_of_block(self, b):
        table = {k: (rank, origin, rep) for k, rank, origin, rep in T[b.btype]}
        last, counts = -1, {}
        for l in b.lines:
            if l.key not in table:
                self.fail(3, 'unknown-key', l.n, b, f'key "{l.key}" is not in the table of this block'); continue
            if (l.ident is not None) != (l.key.endswith(' V') or l.key == 'Placeholder'):
                self.fail(3, 'key-ident', l.n, b, f'key "{l.key}" with a wrong identifier'); continue
            rank, origin, rep = table[l.key]
            if rank < last: self.fail(3, 'order', l.n, b, f'key "{l.key}" out of the order of the table')
            last = max(last, rank)
            counts[l.key] = counts.get(l.key, 0) + 1
            last_sub = ''
            for s in l.subs:
                ok = ((s.key == 'Origin' and origin != 'no')
                      or (s.key == 'Hardware' and b.btype == 'row' and l.key in ('Value V', 'Limit', 'Limit V'))
                      or (s.key == 'Quote' and b.btype == 'question' and l.key == 'Question'))
                if not ok: self.fail(3, 'sub-line', s.n, b, f'sub-line "{s.key}" is not allowed under "{l.key}"')
                if s.key == 'Hardware' and last_sub == 'Origin':
                    self.fail(3, 'sub-order', s.n, b, 'a Hardware sub-line after an Origin sub-line')
                last_sub = s.key
        counted_elsewhere = {'Limit', 'Duration', 'Label V', 'Value', 'Value V'}
        for k, c in counts.items():
            if c > 1 and not table[k][2] and not (b.btype == 'row' and k in counted_elsewhere):
                self.fail(3, 'repeated', b.get(k)[1].n, b, f'key "{k}" is repeated')
        for k in REQUIRED.get(b.btype, []):
            if k not in counts: self.fail(3, 'required', b.n, b, f'required key "{k}" is missing')
        if b.btype == 'list' and b.val('Kind') == 'reminder' and 'Shown after' not in counts:
            self.fail(3, 'shown-after', b.n, b, 'a reminder list without "Shown after"')
        if b.btype == 'nblock':
            a = self.address(b.val('Item'))
            if a and a['item'] and a['text'] is None and 'Printed' not in counts:
                self.fail(3, 'n-printed', b.n, b, 'a whole item without its "Printed" line')
        if b.btype == 'part' and b.val('Filled') != 'printed' and 'Holds' not in counts:
            self.fail(3, 'holds', b.n, b, 'required key "Holds" is missing')
        if b.btype == 'grule' and bool(b.get('Kind')) != bool(b.get('Default for')):
            self.fail(3, 'grule-kind', b.n, b, '"Kind" is written exactly when "Default for" is')
        if b.btype == 'worksheet' and (b.get('Rule') or b.get('Printed limit')) and b.val('Definition') != 'printed table':
            self.fail(3, 'rule-printed-table', (b.get('Rule') + b.get('Printed limit'))[0].n, b,
                      '"Rule" and "Printed limit" are only allowed with "printed table"')
        if b.btype == 'text':
            if self.interface(b):
                # A text of the application in lib/l10n: its Key is required (decision D115 (c) (1)), and its
                # placeholders are the arguments of its ICU message (D115 (c) (3)). A text that is not a message
                # is check 4 (message), and its placeholders are then not read.
                if 'Key' not in counts: self.fail(3, 'required', b.n, b, 'required key "Key" is missing in the part "## Interface texts"')
                try: parts = self.message(b)
                except NotAMessage: return
                names = icu_arguments(parts or [])
            else:
                names = PLACEHOLDER.findall(unquote(b.val('Text')) or '')
            have = [l.ident for l in b.get('Placeholder')]
            for x in names:
                if '{' + x + '}' not in have: self.fail(3, 'placeholder-missing', b.n, b, f'no "Placeholder {{{x}}}" line')
            for h in have:
                if h and h[1:-1] not in names: self.fail(3, 'placeholder-extra', b.n, b, f'"Placeholder {h}" names no placeholder of the text')

    # -------------------------------------------------- 4: grammar
    def grammar(self, b, l):
        k, v, bt = l.key, l.value, b.btype
        qt = q(QUOTED)
        g = {
            ('head', 'Sheet'): '(?:unit|cell types|application texts)', ('head', 'Format'): r'\d+',
            ('head', 'Version'): r'[1-9]\d*',
            ('head', 'Removed'): r'none|[A-Z]+\d+(?:\.[a-z])?(?:, [A-Z]+\d+(?:\.[a-z])?)*',
            ('source', 'Document'): qt, ('source', 'Revision'): q(f'{QUOTED}|none printed'),
            ('source', 'File'): r'[^/\s].*', ('source', 'Address'): r'https?://\S+', ('source', 'SHA-256'): r'.+',
            ('source', 'Transcription'): r'[^/\s].*',
            ('quote', 'From'): KEY, ('quote', 'Text'): QUOTED, ('quote', 'Evidence'): r'claims [a-z0-9-]+|transcription',
            ('model', 'Id'): r'[a-z][a-z0-9-]*', ('model', 'Name'): qt,
            ('model', 'Cells allowed'): q(r'\d+(?:, \d+)*'), ('model', 'Cells by default'): q(r'\d+'),
            ('option', 'Name'): qt, ('battery', 'Name'): qt,
            ('worksheet', 'Title'): q(QUOTED + '|none'), ('worksheet', 'Definition'): q(r'WD\d+|printed table'),
            ('worksheet', 'Rule'): q(rule_re(r'C\d+')),
            ('column', 'Label'): q(QUOTED + '|none'), ('column', 'Part'): q(r'WP\d+'),
            ('list', 'Title'): qt, ('list', 'Kind'): q('checklist|reminder'), ('list', 'Version'): r'[1-9]\d*',
            ('list', 'Made from'): f'{KEY}(?:, {KEY})*', ('list', 'Shown after'): q(r'L\d+(?:, L\d+)*'),
            ('section', 'Title'): q(QUOTED + '|none'),
            ('row', 'Kind'): q('step|sub-step|note|reminder|header|worksheet'), ('row', 'Parent'): r'R\d+',
            ('row', 'Text'): qt, ('row', 'Printed'): KEY + r' S\d+\.\d+ ".+"', ('row', 'Place'): q('moved'),
            ('row', 'Field'): 'diver|date|location|buddy|other', ('row', 'Role'): q(ROLE),
            ('row', 'Value'): q('none'), ('row', 'Value V'): q(VALUE), ('row', 'Label V'): q(QUOTED + '|none'),
            ('row', 'Option V'): qt, ('row', 'Limit'): q('none'), ('row', 'Limit V'): q(LIMIT + '|none'),
            ('row', 'Rule'): q(rule_re(r'V\d+')), ('row', 'Duration'): f'none|{QM}|{DURATION}',
            ('row', 'Hardware'): q(HARDWARE), ('row', 'Fills'): r'W\d+ C\d+(?:, C\d+)*', ('row', 'Worksheet'): r'W\d+',
            ('nblock', 'Printed'): KEY + r' S\d+\.\d+ ".+"', ('nblock', 'Kept'): q('no'),
            ('question', 'Waits for'): LABEL,
            ('validation', 'Validated by Arnaud on'): DATE, ('validation', 'His words'): QUOTED,
            ('validation', 'Fingerprint'): r'sha256:[0-9a-f]{64}',
            ('celltype', 'Name'): qt, ('celltype', 'Kind'): q('galvanic|solid state'),
            ('level', 'Cell type'): q(r'CT\d+|all'),
            ('level', 'Quantity'): '|'.join(QUANTITY_UNITS), ('level', 'Limit'): q(LIMIT + r'|WP\d+'),
            ('grule', 'Value'): GRULE_VALUE, ('grule', 'Kind'): q('minimum|maximum'),
            ('grule', 'Default for'): 'negative check|positive check', ('text', 'Text'): qt, ('text', 'Key'): ARB_KEY,
        }
        for part_bt in ('part', 'column'):
            ident = r'WP\d+' if part_bt == 'part' else r'C\d+'
            g[(part_bt, 'Filled')] = q('by the diver|by the application|printed')
            g[(part_bt, 'Content')] = qt
            g[(part_bt, 'Holds')] = q(HOLDS)
            g[(part_bt, 'Formula')] = q(formula_re(ident))
            g[(part_bt, 'Shown')] = SHOWN
            g[(part_bt, 'Limit')] = q(LIMIT + '|none')
        if k == 'Questions': return re.fullmatch(r'Q\d+(?:, Q\d+)*', v)
        if k == 'Shows': return re.fullmatch(r'TX\d+(?:, TX\d+)*', v)
        if k == 'Step':
            ok = q('mandatory|optional') if self.kind_of(b) != 'sub-step' else q('mandatory|optional|none')
            return re.fullmatch(ok, v)
        if k == 'Source':
            return re.fullmatch(r'new', v) or ((m := re.fullmatch(r'(?:as printed|changed|merged|' + QM + r'), (.*)', v))
                                               and self.address(m.group(1)))
        if k == 'Item': return (a := self.address(v)) and not a['m']
        if k in ('Printed limit', 'Printed duration'):
            a = self.address(v)
            return a and not a['m'] and a['text'] is not None and a['kind'] not in ('table', 'section')
        if bt == 'question' and k == 'About':
            return re.fullmatch(r'(?:Model|[A-Z]+\d+(?:\.[a-z])?|[A-Z]+)(?:, (?:Model|[A-Z]+\d+(?:\.[a-z])?|[A-Z]+))*', v)
        if bt == 'head' and k == 'Last numbers':
            return re.fullmatch(r'(?:[A-Z]+\d+)(?: [A-Z]+\d+)*', v)
        if bt in ('part', 'column') and k == 'Limit' and v == 'none':
            i = b.lines.index(l)
            return i > 0 and b.lines[i - 1].key == 'Printed limit'
        pat = g.get((bt, k))
        if pat is None: return True
        return re.fullmatch(pat, v)

    def check_4(self):
        for b in self.blocks:
            if b.btype not in T: continue
            keys = {x[0] for x in T[b.btype]}
            for l in b.lines:
                free = self.is_free(b, l)
                if l.key == 'History': continue   # check 37
                bad = not free and self._quotes_and_qm(b, l)
                if not free and not bad and l.key in keys and not self.grammar(b, l):
                    self.fail(4, 'grammar', l.n, b, f'"{l.key}" does not have the grammar of its table: {l.value}')
                self._special(b, l)
                for s in l.subs:
                    if s.key in ('Origin', 'Quote'):
                        m = ORIGIN.fullmatch(s.value)
                        if not m or (m.group('addr') is not None and not self.address(m.group('addr'))):
                            self.fail(4, 'origin-grammar', s.n, b, f'"{s.key}" is not an origin of the format: {s.value}')
                        elif s.key == 'Quote' and m.group('prop'):
                            self.fail(4, 'quote-proposed', s.n, b, 'a "Quote" sub-line is never PROPOSED')
                        elif m.group('addr') is not None and self.address(m.group('addr'))['form'] == 'part':
                            self.fail(4, 'part-only-citing', s.n, b, '"part" is written only on Source and Item lines')
                    elif s.key == 'Hardware' and not re.fullmatch(q(HARDWARE), s.value):
                        self.fail(4, 'hardware-sub', s.n, b, f'"Hardware" does not have its grammar: {s.value}')
                    self._quotes_and_qm(b, s)
        # A text of "## Interface texts" is an ICU message, as the ARB file writes it (decision D115 (c) (3)).
        for b in self.texts('itpart'):
            try: self.message(b)
            except NotAMessage as e: self.fail(4, 'message', b.one('Text').n, b, f'the text is not an ICU message: {e}')
        h = self.head
        if h and h.one('Last numbers') and re.fullmatch(r'(?:[A-Z]+\d+)(?: [A-Z]+\d+)*', h.val('Last numbers')):
            codes = [re.fullmatch(r'([A-Z]+)\d+', t).group(1) for t in h.val('Last numbers').split(' ')]
            if codes != CODES[self.kind]:
                self.fail(4, 'last-numbers', h.one('Last numbers').n, h, f'"Last numbers" gives {" ".join(codes)}, not {" ".join(CODES[self.kind])}')

    def _special(self, b, l):
        v = l.value
        if l.key in ('Printed limit',) and (a := self.address(v)) and a['form'] == 'part':
            self.fail(4, 'part-only-citing', l.n, b, '"part" is written only on Source and Item lines')
        for m in re.finditer(r'(?:more than|' + QM + r'|^\S+ when) ?(?:' + QM + r' )?(' + NUM + r') (' + UNIT + r') (?:or more )?from (' + NUM + r') (' + UNIT + r')', v):
            if m.group(2) != m.group(4) and l.key in ('Limit', 'Limit V'):
                self.fail(4, 'tolerance-units', l.n, b, 'the two numbers of a tolerance have the same unit')
        if b.btype == 'level' and l.key == 'Limit':
            qty = b.val('Quantity')
            if (qty == 'linearity') != bool(re.fullmatch(r'WP\d+', v)) and not is_qm(v):
                self.fail(4, 'level-linearity', l.n, b, 'a linearity level cites its part ("Limit: WP<n>"), and only it')
            elif re.fullmatch(LIMIT, v) and qty in QUANTITY_UNITS:
                for u in re.findall(r' (' + UNIT + r')(?= from|$)', v):
                    if u not in QUANTITY_UNITS[qty]:
                        self.fail(4, 'level-unit', l.n, b, f'{u} is not a unit of {qty}'); break

    def _quotes_and_qm(self, b, l):
        """Check 4 on the quoted string and the question marks of a line. True when it failed."""
        v = l.value
        if '"' in v:
            if v.count('"') < 2 or not v.endswith('"'):
                self.fail(4, 'after-quote', l.n, b, 'something follows the quoted string, or a double quote is alone'); return True
            inner = v[v.find('"') + 1:-1]
            if inner == '':
                self.fail(4, 'empty-quote', l.n, b, 'an empty quoted string'); return True
            if inner in ELLIPSIS and l.key not in ('Origin', 'Quote'):
                self.fail(4, 'ellipsis', l.n, b, 'a text not drafted yet is "? (Q<number>)", never an ellipsis'); return True
        if b.btype == 'validation': return False
        out = outside(v)
        for m in re.finditer(r'\?', out):
            if not re.match(QM, out[m.start():]):
                self.fail(4, 'question-mark', l.n, b, '"?" outside a quoted string not followed by " (Q<number>)"'); return True
        return False

    # -------------------------------------------------- 5
    def check_5(self):
        h = self.head
        if not h: return
        if h.val('Sheet') is not None and h.val('Sheet') != self.kind:
            self.fail(5, 'sheet', h.one('Sheet').n, h, f'"Sheet" must be "{self.kind}" in {self.name}')
        if h.val('Format') is not None and h.val('Format') != '3':
            self.fail(5, 'format', h.one('Format').n, h, '"Format" must be 3')
        if (self.kind == 'unit') == bool(h.get('Version')):
            self.fail(5, 'version', h.n, h, '"Version" is in the head of a sheet without lists, and only there')

    # ================================================== Identifiers
    def check_6(self):
        seen = {}
        for b in self.blocks:
            if b.btype in BLOCK_CODE and b.ident:
                if b.ident in seen: self.fail(6, 'block', b.n, b, f'{b.ident} heads two blocks')
                seen[b.ident] = b
        vals = {}
        for r in self.rows():
            for l in r.get('Value V'):
                if l.ident in vals or l.ident in seen: self.fail(6, 'value', l.n, r, f'{l.ident} heads two Value lines')
                vals[l.ident] = l
        keys = {}
        for b in self.by_type.get('source', []):
            if b.ident in keys: self.fail(6, 'source-key', b.n, b, f'two Source blocks have the key {b.ident}')
            keys[b.ident] = b
            if not re.fullmatch(r'[A-Z]{3,}', b.ident) or b.ident == GENERAL:
                self.fail(6, 'key-form', b.n, b, f'source key {b.ident} is not three capital letters or more, or is {GENERAL}')
        # A key of lib/l10n/app_en.arb is named by one Text block at most, in both parts (decision D115 (c) (2)).
        named = {}
        for b in self.by_type.get('text', []):
            l = b.one('Key')
            if l is None: continue
            if l.value in named:
                self.fail(6, 'key-twice', l.n, b, f'the key {l.value} is already named by {named[l.value].ident}')
            else: named[l.value] = b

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
            if both: self.fail(7, 'used-and-removed', line, h, f'{code}: used and removed: {sorted(both)}')
            want = set(range(1, last.get(code, 0) + 1))
            have = set(nums) | set(r)
            if have != want:
                self.fail(7, 'not-every-number', line, h, f'{code}: the numbers used and removed are {sorted(have)}, '
                                                         f'not every number from 1 to {last.get(code, 0)}')
        for v in set(options) | set(removed_letters):
            u, r = options.get(v, []), removed_letters.get(v, [])
            if set(u) & set(r): self.fail(7, 'option-used-and-removed', line, h, f'options of {v}: used and removed')
            have = sorted(set(u) | set(r))
            if have and have != [chr(ord('a') + i) for i in range(len(have))]:
                self.fail(7, 'option-letters', line, h, f'options of {v}: the letters are not every letter from a to the last one')

    def check_8(self):
        def need(ident, b, l, part, what):
            if ident not in self.ids and ident not in self.values:
                self.fail(8, part, l.n, b, f'{what} {ident} does not exist in the sheet')
        for r in self.rows():
            for l in r.get('Value V'):
                m = re.match(r'battery (B\d+)', l.value)
                if m and (m.group(1) not in self.ids or self.ids[m.group(1)].btype != 'battery'):
                    self.fail(8, 'battery', l.n, r, f'battery {m.group(1)} does not exist in the sheet')
            for k in ('Label V', 'Limit V', 'Option V'):
                for l in r.get(k):
                    if l.ident.split('.')[0] not in self.values:
                        self.fail(8, 'value', l.n, r, f'value {l.ident.split(".")[0]} does not exist in the sheet')
        for b in self.by_type.get('quote', []):
            f = b.val('From')
            if f and f not in self.sources: self.fail(8, 'from', b.one('From').n, b, f'source {f} does not exist in the sheet')
        for b in self.by_type.get('level', []):
            c = b.val('Cell type')
            if c and re.fullmatch(r'CT\d+', c): need(c, b, b.one('Cell type'), 'cell-type', 'cell type')
            lim = b.val('Limit') or ''
            if re.fullmatch(r'WP\d+', lim):
                p = self.ids.get(lim)
                if p is None or p.btype != 'part' or not [x for x in p.get('Limit') if re.fullmatch(LIMIT, x.value)]:
                    self.fail(8, 'level-part', b.one('Limit').n, b, f'{lim} is not a part with a "Limit" line')
        for b in self.by_type.get('part', []) + self.by_type.get('column', []):
            l = b.one('Formula')
            if l:
                for x in re.findall(r'\b(?:WP|C)\d+\b', l.value): need(x, b, l, 'formula', 'identifier')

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
            elif ident not in s.ids: self.fail(9, 'missing', l.n, b, f'{ident} does not exist in {other}')
            elif self.interface(s.ids[ident]):
                # The generator does not carry the part "## Interface texts" (decision D115 (c) (1)): a text that a
                # row or a worksheet shows is a text of "## Texts".
                self.fail(9, 'interface-text', l.n, b, f'{ident} is a text of the part "## Interface texts" of {other}, '
                                                       'which the file of the application texts does not hold')
        # A Key names a key of lib/l10n/app_en.arb (decision D115 (c)), read from the repository root.
        keys = [(b, b.one('Key')) for b in self.by_type.get('text', []) if b.one('Key') is not None]
        if keys:
            arb = self.arb()
            for b, l in keys:
                if not re.fullmatch(ARB_KEY, l.value): continue   # check 4
                if arb is None: self.note(9, l.n, b, f'{ARB_FILE} cannot be read: {l.value}')
                elif l.value not in arb: self.fail(9, 'key', l.n, b, f'{ARB_FILE} has no key {l.value}')

    # ================================================== Sources and texts
    def check_10(self):
        for b in self.by_type.get('source', []):
            t = b.val('Transcription')
            f, a, s = b.one('File'), b.one('Address'), b.one('SHA-256')
            if t is None and not (a and s and not f):
                self.fail(10, 'transcription-missing', b.n, b, 'no "Transcription": only a source with "Address" and "SHA-256" may have none')
            if t and not (self.root / t).is_file():
                self.fail(10, 'transcription-file', b.one('Transcription').n, b, f'transcription {t} not found')
            if f:
                if a or s: self.fail(10, 'file-and-address', b.n, b, '"File" and "Address" or "SHA-256" together')
                if not (self.root / f.value).is_file(): self.fail(10, 'file', f.n, b, f'file {f.value} not found')
            elif a and s:
                if not re.fullmatch(r'[0-9a-f]{64}', s.value): self.fail(10, 'sha', s.n, b, '"SHA-256" is not 64 hexadecimal digits')
            else:
                self.fail(10, 'no-file', b.n, b, 'neither "File" nor "Address" with "SHA-256"')

    def address_lines(self):
        """(block, line, parsed address) of the addresses of Source, Item, Printed limit and Printed duration lines."""
        for b in self.blocks:
            for l in b.lines:
                if b.btype == 'row' and l.key == 'Source':
                    m = re.fullmatch(r'(?:as printed|changed|merged|' + QM + r'), (.*)', l.value)
                    a = self.address(m.group(1)) if m else None
                elif (b.btype == 'nblock' and l.key == 'Item') or l.key in ('Printed limit', 'Printed duration'):
                    a = self.address(l.value)
                else:
                    continue
                if a: yield b, l, a

    def check_11(self):
        for b, l, a in self.address_lines():
            if a['key'] and self.no_transcription(a['key']):
                self.fail(11, 'no-transcription', l.n, b, f'{a["key"]} has no transcription: only its Quote blocks can be cited'); continue
            err = self.resolve(a)
            if err: self.fail(11, 'resolve', l.n, b, f'the address does not resolve: {err}')

    def check_12(self):
        for b in self.by_type.get('quote', []):
            text, ev = unquote(b.val('Text')), b.val('Evidence') or ''
            if not text: continue
            l = b.one('Evidence')
            m = re.fullmatch(r'claims ([a-z0-9-]+)', ev)
            if m:
                raw = self.rfile(CLAIMS_FILE)
                entries = [e for e in json.loads(raw) if e.get('slug') == m.group(1)] if raw else []
                hit = [c for e in entries for c in e.get('result', {}).get('claims', [])
                       if c.get('quote_found') is True and white(text) in white(c.get('quote') or '')]
                if not hit: self.fail(12, 'claims', l.n, b, f'no verified claim of "{m.group(1)}" holds the text')
                else: self.note(12, l.n, b, f'found in claims of {m.group(1)}: source_id {hit[0].get("source_id")}, '
                                            f'locator {hit[0].get("locator")}', kind='info')
            elif ev == 'transcription':
                if b.val('From') not in self.sources: continue   # check 8
                t = self.transcription(b.val('From'))
                if t is None or text not in t.text: self.fail(12, 'transcription', l.n, b, 'the text is not in the transcription of the source')

    @staticmethod
    def match_blanks(text, printed):
        """Check 13: each placeholder stands for one or more underscores, every other character for itself."""
        parts = re.split(r'\{(?:V|C)\d+(?:\.\d+)?\}', text)
        pat = '_+'.join(re.escape(p) for p in parts)
        return re.fullmatch(pat, printed) is not None, len(parts) - 1 == len(re.findall(r'_+', printed))

    def check_13(self):
        for r in self.rows():
            texts = [unquote(l.value) for l in r.get('Text')]
            if not texts or None in texts: continue
            joined = ' | '.join(texts)
            for l, st, a in self.source_lines(r):
                if st != 'as printed' or not a or self.resolve(a): continue
                at = self.address_text(a)
                if at is None: continue
                same, count = self.match_blanks(joined, at)
                if not same: self.fail(13, 'text', l.n, r, f'the text of the row is not the text of the address: "{at}"')
                elif not count: self.fail(13, 'blanks', l.n, r, 'the placeholders are not as many as the runs of underscores')

    def check_14(self):
        for b in self.blocks:
            if b.btype not in ('row', 'nblock'): continue
            prev = None
            for l in b.lines:
                if l.key in ('Source', 'Item'): prev = l; continue
                if l.key != 'Printed': continue
                m = re.fullmatch(r'([A-Z]+ S\d+\.\d+) "(.+)"', l.value)
                if not m: continue
                pa = None
                if prev is not None:
                    pm = re.fullmatch(r'(?:(?:as printed|changed|merged|' + QM + r'), )?(.*)', prev.value)
                    pa = pm.group(1)
                if pa != m.group(1):
                    self.fail(14, 'address', l.n, b, '"Printed" does not have the address of the line before it'); continue
                a = self.address(pa)
                if a and not self.resolve(a) and self.address_text(a) != m.group(2):
                    self.fail(14, 'text', l.n, b, f'"Printed" is not the text of {pa}: "{self.address_text(a)}"')

    def check_15(self):
        for r in self.rows():
            sl = self.source_lines(r)
            sts = [s for _, s, _ in sl]
            if sl:
                if 'new' in sts and len(sts) > 1: self.fail(15, 'new-alone', sl[0][0].n, r, '"new" with another Source line')
                if sts.count('as printed') > 1: self.fail(15, 'as-printed-once', sl[0][0].n, r, 'more than one "as printed" line')
                lines = r.lines
                for l, st, a in sl:
                    if st in ('changed', 'merged') and a and a['m']:
                        self.fail(15, 'manual-status', l.n, r, f'a Quote block is cited "as printed" only; a row that rewrites it is "new"')
                    if st in ('changed', 'merged', '?') and a and a['item'] and a['text'] is None:
                        i = lines.index(l)
                        if i + 1 >= len(lines) or lines[i + 1].key != 'Printed':
                            self.fail(15, 'printed-follows', l.n, r, f'a "{st}" line of a whole item is not followed by its "Printed" line')
            why = r.one('Why')
            if set(sts) & {'changed', 'merged', 'new'}:
                if not why or not self.has_origin(why):
                    self.fail(15, 'why', (why or r).n, r, 'a changed, merged or new row needs a "Why" with an origin')
                elif 'merged' in sts and not any(re.match(r'(REQ|ANSWER) ', o.value) for o in self.origins(why)):
                    self.fail(15, 'merged-origin', why.n, r, 'a merged row needs a "Why" whose origin is a REQ or an ANSWER')
                continue
            lst = self.row_list(r)
            k = self.kind_of(r)
            item = any(a and a['item'] and a['form'] != 'sub' for _, _, a in sl)
            if (k == 'reminder' and lst is not None and lst.val('Kind') == 'checklist') or (k == 'note' and item):
                if not why or not self.has_origin(why):
                    self.fail(15, 'why-kind', (why or r).n, r, f'a {k} row of this kind needs a "Why" with an origin')

    def short_texts(self):
        for b in self.blocks:
            for l in b.lines:
                if (l.key in TEXT_KEYS or (self.kind == 'application texts' and b.btype == 'text' and l.key == 'Text')) \
                        and unquote(l.value):
                    yield b, l

    def check_16(self):
        for b, l in self.short_texts():
            text = unquote(l.value)
            os_ = self.origins(l)
            if not os_:
                self.fail(16, 'no-origin', l.n, b, f'the quoted text of "{l.key}" has no origin'); continue
            parsed = [ORIGIN.fullmatch(o.value) for o in os_]
            if not all(parsed): continue
            proposed = any(m.group('prop') for m in parsed)
            ok, unresolved, printed_texts = False, False, []
            for m in parsed:
                if m.group('req') is not None:
                    ok |= text in m.group('req')
                elif m.group('man'):
                    q_ = self.ids.get(m.group('man'))
                    if q_ is None: unresolved = True
                    else: ok |= unquote(q_.val('Text')) == text
                elif m.group('addr') is not None:
                    a = self.address(m.group('addr'))
                    if not a or a['key'] and self.no_transcription(a['key']) or self.resolve(a): unresolved = True; continue
                    if a['kind'] == 'table':
                        t = self.transcription(a['key'])
                        hit = any(text == a['text'] or text in cells for _, cells in t.table(a['text']))
                        printed_texts.append(hit); ok |= hit
                    else:
                        at = self.address_text(a)
                        printed_texts.append(at == text); ok |= at == text
                        t = self.transcription(a['key']) if a['key'] else None
                        if at == text and t is not None and text in t.cells():
                            self.fail(16, 'table-cell', o_line(os_, m).n, b, f'"{text}" is a cell of a table: cite it with its "table" address')
            if unresolved: continue
            if proposed:
                if printed_texts and not any(printed_texts) and not any(m.group('req') is not None or
                                                                        (m.group(0).startswith('ANSWER')) for m in parsed):
                    self.fail(16, 'changed-reason', l.n, b, 'a changed printed text needs the REQ or ANSWER origin that asks for the change')
                continue
            if not ok:
                self.fail(16, 'not-found', l.n, b, f'"{text}" is not the text of a PRINTED or MANUAL origin, nor in a REQ quote')

    def check_origin(self, b, s):
        """None, or (part, what is wrong) when the origin (or Quote) fails the check of its kind."""
        m = ORIGIN.fullmatch(s.value)
        if not m: return None   # check 4
        if m.group('req') is not None:
            if len(m.group('req')) < REQ_MIN: return 'req-short', f'a REQ origin quotes at least {REQ_MIN} characters, a whole clause'
            req = self.rfile(REQ_FILE) or ''
            return None if any(m.group('req') in line for line in req.split('\n')) else ('req', 'the REQ text is not in one line of REQUIREMENTS.md')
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
            return None if ok else ('answer-plan', f'no answer A{n}{" " + letter if letter else ""} in the plan')
        if m.group('p'):
            plan = self.rfile(PLAN_FILE) or ''
            return None if any(x.startswith(f'| P{m.group("p")} |') for x in plan.split('\n')) else ('default-plan', 'no such proposed default in the plan')
        if m.group('q'):
            qb = self.ids.get('Q' + m.group('q'))
            if qb is None or qb.btype != 'question': return 'answer-q', f'no block Q{m.group("q")}'
            return None if answered(qb.val('Arnaud')) else ('answer-q', f'Q{m.group("q")} is not answered')
        if m.group('gen'):
            g = self.general()
            if m.group('gen') not in g: return 'general', f'{m.group("gen")} is not a question of {QUESTIONS_FILE}'
            return None if answered(g[m.group('gen')]) else ('general', f'{m.group("gen")} is not answered in {QUESTIONS_FILE}')
        if m.group('bid'):
            blk = self.ids.get(m.group('bid'))
            if blk is None: return 'history', f'no block {m.group("bid")}'
            return None if any(h.value.startswith(m.group('bdate')) for h in blk.get('History')) \
                else ('history', f'{m.group("bid")} has no History line of {m.group("bdate")}')
        if m.group('akey'):
            t = self.transcription(m.group('akey'))
            if t is None: return 'answer-key', f'no transcription for {m.group("akey")}'
            return None if m.group('atext') in t.answers else ('answer-key', 'the text is not in the answers of the transcription')
        if m.group('addr') is not None:
            a = self.address(m.group('addr'))
            if not a: return None
            if a['key'] and self.no_transcription(a['key']): return 'printed', f'{a["key"]} has no transcription'
            err = self.resolve(a)
            return ('printed', err) if err else None
        if m.group('man'):
            return None if m.group('man') in self.ids else ('manual', f'no Quote block {m.group("man")}')
        return None

    def origin_needed(self, b, l, rule):
        """For check 17: is an origin required by the table, where no more specific check names it?"""
        if is_qm(l.value): return False
        if rule == 'yes':
            if l.key == 'Why' and b.btype == 'row': return False   # 15
            if l.key in ('Rule', 'Role'): return False   # 30, 31
            return True
        if rule == 'kept': return l.value == 'no'
        if rule == 'limit':
            if b.btype in ('row',): return False   # 21, 29
            if l.value == 'none': return False      # 21
            if b.btype == 'level' and re.fullmatch(r'WP\d+', l.value): return False
            return True
        return False   # text: 16; value: 23; moved: 34; optional, duration: 31

    def check_17(self):
        # The questions of which a "? (Qn)" is still written in the sheet, his own lines included: not answered yet.
        marked = {'Q' + n for b in self.blocks for _, n in self.markers(b, seal=True)}
        for b in self.blocks:
            if b.btype not in T: continue
            table = {k: o for k, _, o, _ in T[b.btype]}
            for l in b.lines:
                for s in l.subs:
                    if s.key in ('Origin', 'Quote'):
                        err = self.check_origin(b, s)
                        if err and err[0] == 'req' and s.key == 'Quote' and b.btype == 'question' \
                                and self.question_answered(b) and b.ident not in marked:
                            # The quote of an answered question is a record of what he was asked: REQUIREMENTS.md
                            # may have been corrected since, often by that very answer. The script cannot tell
                            # such a sentence from one that was never there: FORMAT.md leaves it to the checker.
                            self.note(17, s.n, b, 'a sentence that this answered question quotes is not in REQUIREMENTS.md; '
                                                  'the quote is kept as the record of what he was asked', kind='info')
                        elif err: self.fail(17, err[0], s.n, b, err[1])
                if is_qm(l.value) and self.has_origin(l):
                    self.fail(17, 'origin-on-qm', l.n, b, f'"{l.key}" is a whole "? (Qn)": nothing is decided, so it has no origin')
                if l.key in table and not self.has_origin(l) and self.origin_needed(b, l, table[l.key]):
                    self.fail(17, 'needed', l.n, b, f'"{l.key}" needs an origin')
                if b.btype == 'nblock' and l.key == 'Kept' and l.value == 'no' and self.has_origin(l) and \
                        not any(re.match(r'(REQ|ANSWER) ', o.value) for o in self.origins(l)):
                    self.fail(17, 'kept-no', l.n, b, '"Kept: no" needs a REQ or an ANSWER origin')

    def check_18(self):
        for r in self.rows():
            anc, _ = self.ancestors(r) if self.kind_of(r) == 'sub-step' else ([], True)
            vals = {}
            # The values of the row, of the rows above it for a sub-step, and of the header rows of its list
            # (decision D47 (2): one value shared by a header field and a step).
            for x in [r] + anc + self.header_rows(self.row_list(r)):
                for l in x.get('Value V'): vals.setdefault(l.ident, l)
            cols = set()
            for x in [r] + anc:
                for f in x.get('Fills'): cols.update(re.findall(r'C\d+', f.value))
            for l in r.get('Text'):
                for ph in PLACEHOLDER.findall(outside(l.value) if False else (unquote(l.value) or '')):
                    m = PLACEHOLDER_FORM.fullmatch(ph)
                    if not m: self.fail(18, 'form', l.n, r, f'placeholder {{{ph}}} is not a value or a column'); continue
                    i = m.group(1)
                    if i.startswith('V'):
                        vl = vals.get(i)
                        if vl is None:
                            self.fail(18, 'value', l.n, r, f'placeholder {{{ph}}} names no value of the row, of the rows above it '
                                                           'or of a header of its list'); continue
                        per_cell = vl.value.endswith(', per cell')
                        if f', {FILLED_BY_APP}' in vl.value:
                            # Decision D47 (7): the application shows such a value in a field under the sentence,
                            # never inside it (FORMAT.md, "Blanks in a sentence"; decision D50 (a)).
                            self.fail(18, 'filled-by-application', l.n, r, f'{{{ph}}}: {i} is "{FILLED_BY_APP}": '
                                                                           'it is shown under the sentence, never in it')
                            continue
                        if m.group(2) and not per_cell: self.fail(18, 'per-cell', l.n, r, f'{{{ph}}}: {i} is not "per cell"')
                        if not m.group(2) and per_cell: self.fail(18, 'per-cell-index', l.n, r, f'{{{ph}}}: {i} is "per cell", write {{{i}.<cell>}}')
                    elif i not in cols:
                        self.fail(18, 'column', l.n, r, f'placeholder {{{ph}}} names no column of a "Fills" line')

    # ================================================== Nothing dropped
    def citing_lines(self):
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
                if w and p: self.fail(19, 'whole-and-piece', w[0][1].n, w[0][0], f'{key} {item} is cited as a whole and by a piece')
                elif len(w) > 1: self.fail(19, 'twice', w[1][1].n, w[1][0], f'{key} {item} is cited as a whole more than once')
                elif not w and not p: self.fail(19, 'nowhere', line, self.sources[key], f'{key} {item} is cited nowhere')
                elif p:
                    text = t.items[item]['text'] or ''
                    mask = list(text)
                    for piece in p:
                        i = text.find(piece)
                        if i >= 0:
                            for j in range(i, i + len(piece)): mask[j] = ' '
                    left = ''.join(mask)
                    if left.strip(' '):
                        self.fail(19, 'left', line, self.sources[key], f'{key} {item}: left on no row and in no N block: "{left.strip()}"')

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
                if (key, lab) not in headers: self.fail(20, 'header', b.n, b, f'header field "{lab}" of {key} is cited nowhere')
            for (k, item) in sorted(cited):
                if k != key or item not in t.items: continue
                for s in t.items[item]['sub']:
                    if (key, item, s) not in subs: self.fail(20, 'sub', b.n, b, f'sub-item "{s}" of {key} {item} is cited nowhere')

    def _entries(self, n, entry_key, printed_key):
        cites = {}
        for r in self.rows():
            if self.kind_of(r) != 'step': continue
            for l, st, a in self.source_lines(r):
                if a and a['item']: cites.setdefault((a['key'], a['item']), []).append((r, l))
        printed = []
        for b in self.blocks:
            for l in (b.get(printed_key) if b.btype in T else []):
                a = self.address(l.value)
                if a and a['item']: printed.append((a['key'], a['item'], a['text']))
        for (key, item), rl in cites.items():
            t = self.transcription(key)
            if t is None or item not in t.items: continue
            for e in t.items[item][entry_key]:
                if not any(k == key and i == item and x is not None and x in e for k, i, x in printed):
                    self.fail(n, 'entry', rl[0][1].n, rl[0][0], f'no "{printed_key}" line of {key} {item} for: {e}')

    def check_21(self):
        self._entries(21, 'limits', 'Printed limit')
        self._report_vp(21)
        for b in self.blocks:
            if b.btype not in ('row', 'column', 'worksheet'): continue
            for p, run in self.value_part(b)[1]:
                for x in run:
                    if x.value == 'none' and not self.has_origin(x):
                        self.fail(21, 'none-origin', x.n, b, f'the decision of a printed limit is "none" without an origin')

    def check_22(self):
        self._entries(22, 'durations', 'Printed duration')
        for r in self.rows():
            if not r.get('Printed duration'): continue
            for l in r.get('Duration'):
                if l.value == 'none' and not self.has_origin(l):
                    self.fail(22, 'none-origin', l.n, r, '"Duration: none" on a row with a "Printed duration" needs an origin')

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
            if not ok: self.fail(23, 'no-value', rows[0].n, rows[0], f'{key} {item} has values to write and the row has no value')

    # ================================================== Rows
    def check_24(self):
        for r in self.rows():
            k = self.kind_of(r)
            if k is None or k not in ('step', 'sub-step', 'note', 'reminder', 'header', 'worksheet', '?'): continue
            lst = self.row_list(r)
            reminder_list = lst is not None and lst.val('Kind') == 'reminder'
            if reminder_list and k not in ('reminder', 'note', 'sub-step', '?'):
                self.fail(24, 'reminder-list-kind', r.n, r, f'a "{k}" row in a reminder list')
            under_list = r.parent is not None and r.parent.btype == 'list'
            if k == 'header' and not under_list:
                self.fail(24, 'header-place', r.n, r, 'a header row must be under its list, before its first section')
            elif k != 'header' and under_list:
                self.fail(24, 'not-in-section', r.n, r, 'a row that is not a header is not in a section')
            no_tick = k in ('reminder', 'note', '?') or reminder_list
            for l in r.lines:
                allowed = ROW_KINDS_OF.get(l.key)
                if l.key == 'Fills': ok = k in ('step', 'sub-step') and not reminder_list
                elif allowed == 'not worksheet': ok = k != 'worksheet'
                elif allowed == 'not header': ok = k != 'header'
                elif allowed is not None: ok = k in allowed
                elif l.key == 'Step': ok = k in ('step', 'sub-step') and not reminder_list
                elif l.key in TICK_KEYS:
                    if k == 'header': ok = l.key in ('Value', 'Value V', 'Option V', 'Limit', 'Limit V', 'Rule', 'Duration', 'Label V')
                    elif no_tick: ok = False
                    elif k == 'sub-step': ok = r.get('Step') != []   # check 27 for a sub-step without its own tick
                    else: ok = k == 'step'
                else: ok = True
                if not ok: self.fail(24, 'key-kind', l.n, r, f'a "{k}" row has no "{l.key}"' + (' in a reminder list' if reminder_list else ''))
            for key in ('Text', 'Source'):
                if k != 'worksheet' and not r.get(key): self.fail(24, 'required', r.n, r, f'required key "{key}" is missing')
            if k == 'header' and not r.get('Field'): self.fail(24, 'required', r.n, r, 'required key "Field" is missing')
            if k == 'worksheet' and not r.get('Worksheet'): self.fail(24, 'required', r.n, r, 'required key "Worksheet" is missing')
            if k not in ('sub-step', '?') and any(a and a['form'] == 'sub' for _, _, a in self.source_lines(r)):
                self.fail(24, 'sub-address-kind', r.n, r, 'a row that cites a sub-item is a "sub-step"')

    def _tick_required(self, n, part, r):
        for key in ('Step', 'Value', 'Limit', 'Duration', 'Hardware'):
            have = r.get(key) or (key == 'Value' and r.get('Value V')) or (key == 'Limit' and r.get('Limit V'))
            if not have: self.fail(n, part, r.n, r, f'"{key}" is missing')

    def check_25(self):
        for r in self.rows():
            lst = self.row_list(r)
            if lst is not None and lst.val('Kind') == 'reminder': continue   # check 24
            if self.kind_of(r) == 'step': self._tick_required(25, 'missing', r)

    def check_26(self):
        rows = self.rows()
        for r in rows:
            p = r.val('Parent')
            if p:
                target = next((x for x in rows if x.ident == p), None)
                if target is None or target.parent is not r.parent or target.n > r.n:
                    self.fail(26, 'parent', r.one('Parent').n, r, f'{p} is not a row of the same section that comes before')
            if self.kind_of(r) != 'sub-step': continue
            if not p: self.fail(26, 'no-parent', r.n, r, 'a sub-step without "Parent"'); continue
            top = self.top_parent(r)
            if top is None: continue
            if self.kind_of(top) == 'step' and not r.get('Step'):
                self.fail(26, 'step-missing', r.n, r, 'a sub-step under a step without "Step"')
            if self.kind_of(top) != 'step' and r.get('Step'):
                self.fail(26, 'step-extra', r.one('Step').n, r, 'a sub-step that is not under a step has "Step"')

    def check_27(self):
        for r in self.rows():
            if self.kind_of(r) != 'sub-step': continue
            s = r.val('Step')
            if s is None: continue
            if s == 'none' or is_qm(s):
                for l in r.lines:
                    if l.key in TICK_KEYS: self.fail(27, 'tick-key', l.n, r, f'a sub-step without its own tick has "{l.key}"')
            elif s in ('mandatory', 'optional'):
                self._tick_required(27, 'like-step', r)

    def check_28(self):
        for r in self.rows():
            k = self.kind_of(r)
            plain, ided = r.get('Value'), r.get('Value V')
            if (plain and ided) or len(plain) > 1: self.fail(28, 'mix', (plain or ided)[0].n, r, 'a mix of Value lines')
            labels = {}
            for l in r.get('Label V'): labels.setdefault(l.ident, []).append(l)
            for l in ided:
                if k == 'header':
                    if l.ident in labels: self.fail(28, 'header-label', labels[l.ident][0].n, r, 'a header row has no "Label"')
                elif len(labels.get(l.ident, [])) != 1:
                    self.fail(28, 'label-count', l.n, r, f'{l.ident} has {len(labels.get(l.ident, []))} "Label" lines, not one')
                parts = l.value.split(', ')
                typ = parts[0]
                opts = [o for o in r.get('Option V') if o.ident.split('.')[0] == l.ident]
                if typ == 'choice' and len(opts) < 2: self.fail(28, 'choice-options', l.n, r, 'a choice with fewer than two options')
                if typ != 'choice' and not is_qm(typ) and opts: self.fail(28, 'options-not-choice', opts[0].n, r, 'options on a value that is not a choice')
                if len(parts) >= 2 and not is_qm(typ) and not is_qm(parts[1]):
                    base = 'battery' if typ.startswith('battery') else typ
                    if base in TYPE_UNITS and parts[1] not in TYPE_UNITS[base]:
                        self.fail(28, 'unit', l.n, r, f'unit {parts[1]} is not allowed for {typ}')
                if len(parts) >= 2 and is_qm(typ) and parts[1] in SETTING_UNITS:
                    # The decoder refuses "unitBySetting" on a type that is not decided (checklist-format.md, "Values").
                    self.fail(28, 'setting-unit', l.n, r, f'{parts[1]} follows the Metric or Imperial setting: it is the unit '
                                                          'of a "number" only, and the type is not decided')
                per_cell = l.value.endswith(', per cell')
                if typ.startswith('cell millivolts') and not per_cell: self.fail(28, 'mv-per-cell', l.n, r, 'a millivolt value that is not "per cell"')
                if (typ in NEVER_PER_CELL or typ.startswith('battery')) and per_cell:
                    self.fail(28, 'never-per-cell', l.n, r, f'{typ} is never "per cell"')
                if typ == CELL_AGE and not per_cell:
                    self.fail(28, 'age-per-cell', l.n, r, f'{CELL_AGE} is always "per cell": the age of each cell')
                if len(parts) >= 3 and (parts[2] == FILLED_BY_APP) != (typ == CELL_AGE):
                    self.fail(28, 'filled-by-application', l.n, r, f'"{FILLED_BY_APP}" is the third word of a "{CELL_AGE}", '
                                                                   'and that type takes no other')
            for ident, ls in labels.items():
                if ident not in {l.ident for l in ided} and ident in self.values:
                    self.fail(28, 'label-other-row', ls[0].n, r, f'"Label {ident}" on a row that does not hold {ident}')
            if k == 'header':
                if (plain or ided) and r.val('Field') != 'other': self.fail(28, 'header-value', (plain or ided)[0].n, r, 'a header row has a Value line only with "Field: other"')
                if r.val('Field') == 'other' and len(plain) + len(ided) != 1: self.fail(28, 'header-one-value', r.n, r, 'a header row with "Field: other" has exactly one Value line')

    def check_29(self):
        for r in self.rows():
            k = self.kind_of(r)
            if k == 'header':
                for l in r.lines:
                    if l.key in ('Limit', 'Limit V', 'Rule', 'Duration'): self.fail(29, 'header', l.n, r, f'a header row has no "{l.key}"')
                continue
            ided, limv = r.get('Value V'), r.get('Limit V')
            for c, part, line, msg in self.value_part(r)[0]:
                if c == 29: self.fail(c, part, line, r, msg)
            for v in ided:
                if not any(l.ident == v.ident for l in limv): self.fail(29, 'value-limit', v.n, r, f'{v.ident} has no "Limit {v.ident}" line')
            for l in limv:
                if l.value != 'none' and not is_qm(l.value) and not self.has_origin(l):
                    self.fail(29, 'limit-origin', l.n, r, f'"Limit {l.ident}" needs an origin')
                if l.ident in self.values and self.values[l.ident][0] is r:
                    vline = self.values[l.ident][1].value
                    if self._limit_unit(r, l, self.value_unit(vline), f'{l.ident}'): continue
                    self._number_limit(r, l, vline)
        # The limits of a part, of a column of a printed table, and of a column that shows a part of cell-types.md.
        for b in self.by_type.get('part', []) + self.by_type.get('column', []):
            lims = [l for l in b.get('Limit') if re.fullmatch(LIMIT, l.value)]
            if not lims: continue
            if b.get('Holds'):
                judged, what = self.holds_unit(b.one('Holds').value), f'{b.ident} ("Holds")'
            elif b.btype == 'column' and b.get('Part') and re.fullmatch(r'WP\d+', b.val('Part')):
                part = self.cell_part(b.val('Part'))
                if part is None:
                    self.note(29, lims[0].n, b, f'cell-types.md does not exist yet: the unit of the limits of {b.ident} is not checked')
                    continue
                if part == 'missing' or not part.get('Holds'): continue   # check 9; a printed part holds nothing
                judged, what = self.holds_unit(part.one('Holds').value), f'{b.val("Part")} of cell-types.md'
            else:
                continue
            for l in lims: self._limit_unit(b, l, judged, what)

    @staticmethod
    def value_unit(v):
        """The unit of a Value line ("none" included), or None when it is not decided."""
        m = re.fullmatch(VALUE, v or '')
        return None if m is None or is_qm(m.group('unit')) else m.group('unit')

    @staticmethod
    def holds_unit(v):
        m = re.fullmatch(HOLDS, v or '')
        return None if m is None or is_qm(m.group('unit')) else m.group('unit')

    def _limit_unit(self, b, l, judged, what):
        """Check 29, limit-unit: the unit of a limit is the unit of what it judges (decision D47 (12)). A unit that is
        "? (Qn)" on either side is not compared; a tolerance whose two units differ is check 4 (tolerance-units).
        True when it failed."""
        m = re.fullmatch(LIMIT, l.value)
        if m is None or judged is None: return False
        units = {m.group(g) for g in ('unit', 't1u', 'c1u', 't2u', 'c2u') if m.group(g) is not None and not is_qm(m.group(g))}
        if len(units) != 1: return False
        u = units.pop()
        if u != judged:
            self.fail(29, 'limit-unit', l.n, b, f'a limit in {u} of {what}, which holds '
                                                f'{"a number without unit" if judged == "none" else judged}: '
                                                'a limit is in the unit of what it judges')
            return True
        return False

    def _number_limit(self, r, l, vline):
        """Check 29, number-limit and setting-limit (decision D50 (a)): a limit with a number, whose unit limit-unit
        did not refuse (the unit of the value, or "? (Qn)"), on a value that no number can judge."""
        if re.fullmatch(LIMIT, l.value) is None: return   # "none", "? (Qn)", or check 4
        m = re.fullmatch(VALUE, vline or '')
        if m is None: return
        typ, unit = m.group('type'), m.group('unit')
        if typ in NO_NUMBER_TYPES:
            self.fail(29, 'number-limit', l.n, r, f'{l.ident} is a "{typ}", which holds no number that a limit judges: '
                                                  'its limit is "none" or "? (Qn)"')
        elif unit in SETTING_UNITS:
            # No unit can ever be written in this limit: a limit is never in "m or ft" or "kg or lb" (check 4), and
            # every other unit is not the unit of the value (limit-unit).
            self.fail(29, 'setting-limit', l.n, r, f'{l.ident} is in {unit}, which follows the Metric or Imperial setting: '
                                                   'its limit is "none" or "? (Qn)"')

    def check_30(self):
        for b in self.rows() + self.by_type.get('worksheet', []):
            for l in b.get('Rule'):
                ids = re.findall(r'\b([VC]\d+)\b', l.value)
                if not self.has_origin(l) and not is_qm(l.value): self.fail(30, 'origin', l.n, b, 'a rule without an origin')
                if len(ids) != 2: continue
                if b.btype == 'row':
                    if not all(i in self.values for i in ids): self.fail(30, 'values', l.n, b, 'both identifiers of a rule must be values')
                    elif self.values[ids[0]][0] is not b: self.fail(30, 'first-row', l.n, b, f'a rule on values is on the row of {ids[0]}')
                else:
                    cols = {c.ident for c in b.children}
                    if not all(i in cols for i in ids): self.fail(30, 'columns', l.n, b, 'both identifiers must be columns of this worksheet')

    def check_31(self):
        ct = None
        for r in self.rows():
            roles = [l.value for l in r.get('Role')]
            for l in r.get('Role'):
                if not is_qm(l.value) and not self.has_origin(l): self.fail(31, 'role-origin', l.n, r, '"Role" needs an origin')
            st = r.one('Step')
            if st and st.value == 'optional' and not self.has_origin(st): self.fail(31, 'optional-origin', st.n, r, '"Step: optional" needs an origin')
            if 'pre-breathe' in roles and st is not None and st.value == 'mandatory':
                self.fail(31, 'pre-breathe', st.n, r, 'a pre-breathe step "can stay unticked": its "Step" is "optional"')
            durs = r.get('Duration')
            for l in durs:
                v = l.value
                if re.search(r'maximum, keep going yes', v): self.fail(31, 'max-keep-going', l.n, r, 'a maximum never offers "keep going"')
                if v != 'none' and not is_qm(v) and not self.has_origin(l):
                    self.fail(31, 'duration-origin', l.n, r, '"Duration" needs an origin')
                m = re.match(r'default, keep going (yes|no|' + QM + r')', v)
                if m:
                    fr = re.search(f', for ({ROLE})$', v)
                    want = [fr.group(1)] if fr else [x for x in roles if x in ('negative check', 'positive check')]
                    if not want or (fr and fr.group(1) not in ('negative check', 'positive check')):
                        self.fail(31, 'default-role', l.n, r, '"default" needs a Role "negative check" or "positive check"'); continue
                    if self.name == 'cell-types.md': continue
                    ct = ct or self.sibling('cell-types.md')
                    if ct is None: self.note(31, l.n, r, 'cell-types.md does not exist yet: "default" not checked'); continue
                    for role in want:
                        g = [b for b in ct.by_type.get('grule', []) if b.val('Default for') == role]
                        if len(g) != 1: self.fail(31, 'default-rule', l.n, r, f'cell-types.md has {len(g)} General rule blocks for {role}, not one')
                        elif g[0].val('Kind') == 'maximum' and m.group(1) == 'yes':
                            self.fail(31, 'default-keep-going', l.n, r, f'{g[0].ident} of cell-types.md is a maximum: no "keep going"')
            if self.own_tick(r) and len(durs) > 1:
                fors = [re.search(f', for ({ROLE})$', l.value) for l in durs]
                if not all(fors) or len({f.group(1) for f in fors}) != len(fors) or not all(f.group(1) in roles for f in fors):
                    self.fail(31, 'for-role', durs[1].n, r, 'several "Duration" lines must each end with ", for <role>", one per Role')
            elif self.own_tick(r) and len(durs) == 1 and re.search(', for ', durs[0].value):
                self.fail(31, 'single-for', durs[0].n, r, 'one "Duration" line does not end with ", for <role>"')

    def check_32(self):
        options = {b.ident for b in self.by_type.get('option', [])}
        for b in self.rows():
            for l in self.all_lines(b):
                if l.key != 'Hardware': continue
                m = re.fullmatch(r'(?:not )?(O\d+)', l.value)
                if m and m.group(1) not in options: self.fail(32, 'option', l.n, b, f'{m.group(1)} is not an option of the Model part')

    def check_33(self):
        ws = {b.ident: b for b in self.by_type.get('worksheet', [])}
        filled = set()
        for r in self.rows():
            seen = set()
            for f in r.get('Fills'):
                m = re.fullmatch(r'(W\d+) (C\d+(?:, C\d+)*)', f.value)
                if not m: continue
                w = ws.get(m.group(1))
                if w is None: self.fail(33, 'fills-worksheet', f.n, r, f'{m.group(1)} is not a worksheet'); continue
                if m.group(1) in seen: self.fail(33, 'fills-twice', f.n, r, f'two "Fills" lines of this row name {m.group(1)}')
                seen.add(m.group(1))
                cols = {c.ident for c in w.children}
                for c in m.group(2).split(', '):
                    if c not in cols: self.fail(33, 'fills-column', f.n, r, f'{c} is not a column of {m.group(1)}')
                    filled.add(c)
            w = r.one('Worksheet')
            if w and w.value not in ws: self.fail(33, 'worksheet-row', w.n, r, f'{w.value} is not a worksheet')
            if r.get('Fills') and r.val('Value') == 'none' and r.get('Printed limit'):
                self.fail(33, 'fills-printed-limit', r.get('Printed limit')[0].n, r,
                          'the printed limit of a worksheet line is written in its Column or Worksheet block')
        for w in ws.values():
            printed_table = w.val('Definition') == 'printed table'
            with_def = re.fullmatch(r'WD\d+', w.val('Definition') or '') is not None
            for c in w.children:
                if c.ident not in filled and c.val('Filled') != 'printed':
                    self.fail(33, 'unfilled', c.n, c, f'{c.ident} is filled at no step')
                has_part, has_fh = bool(c.get('Part')), bool(c.get('Filled') and (c.get('Holds') or c.val('Filled') == 'printed'))
                # A column that shows a part may carry limits of its own on that part (decision D47 (8), (9)), so its
                # "Printed limit" and "Limit" lines are not keys of a part of its own, unless its worksheet is a
                # printed table.
                keys = ('Filled', 'Content', 'Holds', 'Formula', 'Shown') + \
                    (() if has_part and not printed_table else ('Printed limit', 'Limit'))
                own = [k for k in keys if c.get(k)]
                if has_part and own: self.fail(33, 'part-and-own', c.n, c, 'a column has "Part" or its own keys, never both')
                elif with_def and not has_part: self.fail(33, 'part-missing', c.n, c, 'a column of a worksheet with a definition has "Part"')
                elif printed_table and not has_fh: self.fail(33, 'own-missing', c.n, c, 'a column of a printed table has "Filled" and "Holds"')
                elif has_part and c.get('Limit'):
                    self._column_limits(w, c)
        for b in self.by_type.get('part', []) + self.by_type.get('column', []):
            if not b.get('Filled'): continue
            app = b.val('Filled') == 'by the application'
            if app != bool(b.get('Formula')):
                self.fail(33, 'formula', b.n, b, 'a part filled by the application has a "Formula", and no other part has one')
            if (b.val('Filled') == 'printed') != bool(b.get('Content')):
                self.fail(33, 'content', b.n, b, 'a part printed already filled has "Content", and no other part has one')
            if app and not b.get('Shown'):
                self.fail(33, 'shown', b.n, b, 'a part filled by the application has "Shown"')

    def _column_limits(self, w, c):
        """Check 33, column-limit: a column limits the part it shows only where the diver fills that part (decision
        D47 (8)): its part and the definition of its worksheet are decided, and the part is filled "by the diver" in
        cell-types.md. Without cell-types.md, "not checked"."""
        line = c.get('Limit')[0].n
        why = None
        if is_qm(c.val('Part')): why = 'the part it shows is not decided'
        elif is_qm(w.val('Definition')): why = 'the definition of its worksheet is not decided'
        else:
            part = self.cell_part(c.val('Part'))
            if part is None:
                self.note(33, line, c, f'cell-types.md does not exist yet: whether the diver fills {c.val("Part")} is not checked')
                return
            if part == 'missing': return   # check 9
            filled = part.val('Filled')
            if filled != 'by the diver':
                why = f'{c.val("Part")} of cell-types.md is filled {"? (not decided)" if is_qm(filled) else filled}'
        if why: self.fail(33, 'column-limit', line, c, f'a column has limits of its own only on a part that the diver fills: {why}')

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
                    if i < last: self.fail(34, 'order', r.n, r, f'{key} {first["item"]} comes back in the order of {key}')
                    last = max(last, i)
        for r in self.rows():
            p = r.one('Place')
            if p and p.value == 'moved' and not self.has_origin(p): self.fail(34, 'moved-origin', p.n, r, '"Place: moved" needs an origin')

    def check_35(self):
        lists = {b.ident: b for b in self.by_type.get('list', [])}
        for lst in lists.values():
            secs = [c for c in lst.children if c.btype == 'section']
            if not secs: self.fail(35, 'no-section', lst.n, lst, 'a list without a section')
            for s in secs:
                if not any(c.btype == 'row' for c in s.children): self.fail(35, 'empty-section', s.n, s, 'a section without a row')
            if len(secs) == 1 and unquote(secs[0].val('Title')) and secs[0].val('Title') == lst.val('Title'):
                self.fail(35, 'one-section-title', secs[0].n, secs[0], 'the one section of a list has "Title: none": the title is on the list')
            mf = lst.one('Made from')
            names = mf.value.split(', ') if mf else []
            for x in names:
                if x not in self.sources: self.fail(35, 'made-from-source', mf.n, lst, f'{x} is not a Source block')
            cited = set()
            for r in self.rows():
                if self.row_list(r) is not lst: continue
                for l, st, a in self.source_lines(r):
                    if a and a['key']: cited.add(a['key'])
                    elif a and a['m'] and a['m'] in self.ids and self.ids[a['m']].val('From') in self.sources:
                        cited.add(self.ids[a['m']].val('From'))
            for x in sorted(c for c in cited if c):
                if mf and x not in names: self.fail(35, 'made-from-cited', mf.n, lst, f'{x} is cited by a row and not in "Made from"')
            sa = lst.one('Shown after')
            if sa:
                if lst.val('Kind') != 'reminder': self.fail(35, 'shown-after-kind', sa.n, lst, '"Shown after" on a list that is not a reminder')
                elif not is_qm(sa.value):
                    for x in sa.value.split(', '):
                        if x not in lists or lists[x].val('Kind') != 'checklist': self.fail(35, 'shown-after-list', sa.n, lst, f'{x} is not a checklist list')
        m = self.model
        if m:
            a, d = m.val('Cells allowed'), m.val('Cells by default')
            if a and d and re.fullmatch(r'\d+(?:, \d+)*', a) and re.fullmatch(r'\d+', d) and d not in a.split(', '):
                self.fail(35, 'cells-default', m.one('Cells by default').n, m, '"Cells by default" is not one of "Cells allowed"')

    # ================================================== Questions and answers
    def block_names(self, b):
        names = {b.name}
        if b.btype == 'source': names.add(b.ident)
        return names

    def check_36(self):
        qs = {}
        for b in self.by_type.get('question', []): qs.setdefault(b.ident, b)
        about = {i: set((b.val('About') or '').split(', ')) for i, b in qs.items()}
        for b in self.blocks:
            if b.btype not in T or b.btype in ('question', 'head', 'validation'): continue
            shown = set()
            for l, n in self.markers(b):
                qid = 'Q' + n
                shown.add(qid)
                if qid not in qs: self.fail(36, 'missing-q', l.n, b, f'{qid} does not exist')
                elif not (self.block_names(b) & about[qid]): self.fail(36, 'about', l.n, b, f'the "About" of {qid} does not name {b.name}')
            ql = b.one('Questions')
            if ql:
                for qid in ql.value.split(', '):
                    if qid not in qs: self.fail(36, 'missing-q', ql.n, b, f'{qid} does not exist')
                    elif not (self.block_names(b) & about[qid]): self.fail(36, 'about', ql.n, b, f'the "About" of {qid} does not name {b.name}')
                    if qid in shown: self.fail(36, 'questions-and-marker', ql.n, b, f'{qid} is already shown by a "? ({qid})" of the block')
        removed = self.removed()
        marked = {'Q' + n for b in self.blocks for _, n in self.markers(b, seal=True)}
        for qid, b in qs.items():
            for x in about[qid]:
                if not x or x == 'Model' or x in self.ids or x in self.values or x in self.sources: continue
                if x not in removed:
                    self.fail(36, 'about-exists', b.one('About').n, b, f'{x} in "About" does not exist')
                elif not self.question_answered(b) or qid in marked:
                    # An answered question keeps its About as the record of what he was asked (FORMAT.md, "Questions");
                    # an open one would ask him about a block he can no longer read.
                    self.fail(36, 'about-removed', b.one('About').n, b, f'{x} in "About" was removed, and {qid} is still open')
            w = b.one('Waits for')
            if w and w.value not in self.general():
                self.fail(36, 'waits-for', w.n, b, f'{w.value} is not a question of {QUESTIONS_FILE}')

    def check_37(self):
        for b in self.blocks:
            if b.btype not in WITH_ARNAUD: continue
            a = b.one('Arnaud')
            if a and b.btype != 'question' and a.value.startswith('ok (') and not self.accepted(a):
                self.fail(37, 'ok-date', a.n, b, 'an "ok" is "ok (<date>)" or "ok (chat, <date>)" with a real date')
            if a and b.btype != 'question' and any(True for _ in self.markers(b)) and self.accepted(a):
                self.fail(37, 'ok-with-marker', a.n, b, 'a block that holds a "? (Qn)" cannot be accepted')
            for h in b.get('History'):
                m = re.fullmatch(r'(' + DATE + r'), ([^"]*), Arnaud: "(.*)"', h.value)
                if not m or not valid_date(m.group(1)): self.fail(37, 'history-form', h.n, b, 'a History line does not have its form')
                if a is None or h.n > a.n: self.fail(37, 'history-after', h.n, b, 'a History line after the Arnaud line')

    # ================================================== The seal
    def accepted(self, a):
        m = re.fullmatch(r'ok \((?:chat, )?(' + DATE + r')\)', a.value or '')
        return m is not None and valid_date(m.group(1))

    def question_answered(self, b):
        if answered(b.val('Arnaud')): return True
        w = b.val('Waits for')
        return bool(w) and answered(self.general().get(w))

    def seal_refusals(self):
        """What seal refuses (check 42), also asked by check 38 on a sealed sheet: (part, line, block, message)."""
        out = []
        for b in self.blocks:
            if b.btype not in T or b.btype == 'validation': continue
            for l, n in self.markers(b, seal=True):
                out.append(('marker', l.n, b, f'the sheet holds "? (Q{n})"'))
            a = b.one('Arnaud')
            if a is None: continue
            if b.btype == 'question':
                if not self.question_answered(b):
                    w = b.val('Waits for')
                    out.append(('unanswered', a.n, b, f'a question that is not answered' + (f' (it waits for {w})' if w else '')))
            elif not self.accepted(a):
                out.append(('not-ok', a.n, b, 'an Arnaud line that is not an "ok" with its date'))
        return out

    def prefix(self):
        i = self.data.find(b'\n## Validation\n')
        return self.data[:i + 1] if i >= 0 else None

    def check_38(self):
        v = self.validation
        if not v: return
        keys = [l.key for l in v.lines]
        if keys != ['Validated by Arnaud on', 'His words', 'Fingerprint']:
            self.fail(38, 'keys', v.n, v, 'the part does not have its three keys, in order'); return
        i = self.data.find(b'\n## Validation\n')
        want = validation_part(v.val('Validated by Arnaud on'), v.val('His words')[1:-1] if len(v.val('His words')) > 1 else '',
                               v.val('Fingerprint'))
        if i < 0 or self.data[i + 1:] != want.encode('utf-8'):
            self.fail(38, 'part-bytes', v.n, v, 'the part is not exactly what seal writes')
        fp = v.val('Fingerprint')
        pre = self.prefix()
        if fp and pre is not None and fp != 'sha256:' + hashlib.sha256(pre).hexdigest():
            self.fail(38, 'fingerprint', v.one('Fingerprint').n, v, 'the fingerprint is not that of the bytes before "## Validation"')
        for part, n, b, msg in self.seal_refusals():
            self.fail(38, 'refusal', n, b, f'sealed, but {msg}')

    def versions(self):
        ls = self.by_type.get('list', [])
        if ls: return ' '.join(f'{b.ident}={b.val("Version")}' for b in ls)
        return f'sheet={self.head.val("Version") if self.head else None}'

    def validation_lines(self):
        p = self.path.parent / VALIDATIONS
        if not p.is_file(): return []
        out = []
        for l in p.read_text(encoding='utf-8').split('\n'):
            if l.startswith(f'- {self.name}, '): out.append((l, VLINE.fullmatch(l)))
        return out

    def check_39(self):
        v = self.validation
        if not v or [l.key for l in v.lines] != ['Validated by Arnaud on', 'His words', 'Fingerprint']: return   # 38
        ls = self.validation_lines()
        if not ls: self.fail(39, 'no-line', v.n, v, f'{VALIDATIONS} has no line for {self.name}'); return
        line, m = ls[-1]
        if not m: self.fail(39, 'line-form', v.n, v, f'the last line of {self.name} in {VALIDATIONS} does not have its form'); return
        for what, mine, theirs in (('date', v.val('Validated by Arnaud on'), m.group(2)),
                                   ('words', (v.val('His words') or '')[1:-1], m.group(5)),
                                   ('fingerprint', v.val('Fingerprint'), m.group(3)),
                                   ('versions', self.versions(), m.group(4))):
            if mine != theirs: self.fail(39, 'differs', v.n, v, f'the {what} differ from the last line of {VALIDATIONS}')

    def infos(self):
        """Lines that fail nothing: a general question that is answered, a sheet sealed before and a draft again."""
        g = self.general() if self.by_type.get('question') else {}
        left = {'Q' + n for b in self.blocks for _, n in self.markers(b)}
        for b in self.by_type.get('question', []):
            w = b.val('Waits for')
            # Only while a "? (Qn)" of the question is left: once it is written, there is nothing to do.
            if w and answered(g.get(w)) and b.ident in left:
                self.note(36, b.one('Waits for').n, b, f'{w} is answered: write its answer in place of "? ({b.ident})" '
                                                       f'with the origin "ANSWER GENERAL {w}"', kind='info')
        if not self.validation and self.validation_lines():
            self.note(39, 1, None, f'{VALIDATIONS} holds a seal of {self.name}: the sheet is a draft again until it is sealed', kind='info')


def validation_part(date, words, fp):
    return f'## Validation\n\n- Validated by Arnaud on: {date}\n- His words: "{words}"\n- Fingerprint: {fp}\n'


def HEADINGS_PARENT(kind, btype):
    for pat, bt, par in HEADINGS[kind]:
        if bt == btype: return par
    return None


def o_line(lines, m):
    for l in lines:
        if ORIGIN.fullmatch(l.value) is m or l.value == m.group(0): return l
    return lines[0]


# ------------------------------------------------------------------ seal (checks 40 to 44), unseal
def seal(path, date, words, root='.', out=sys.stdout, questions=None, today=None):
    path = pathlib.Path(path)
    data = path.read_bytes()
    if b'\n## Validation\n' in data or data.startswith(b'## Validation\n'):
        print(f'{path}: check 40.sealed: refused: the sheet already has a part "## Validation"', file=out); return 1
    s = Sheet(path, root, questions).check(upto=37)
    if s.failures or any(k == 'not checked' for k, *_ in s.notes):
        s.report(out)
        print(f'{path}: check 41.checks: refused: a check fails or printed "not checked"', file=out); return 1
    refuse = [f'{path}:{n}: check 42.{part} [{b.name}]: refused: {msg}' for part, n, b, msg in s.seal_refusals()]
    today = today or datetime.date.today().isoformat()
    oks = [re.search(DATE, a.value).group(0) for b in s.blocks for a in b.get('Arnaud') if b.btype != 'question' and s.accepted(a)]
    if not valid_date(date) or date > today or (oks and date < max(oks)):
        refuse.append(f'{path}: check 44.date: refused: --date {date!r} is not a date YYYY-MM-DD, not after the last "ok" of the sheet, not after today')
    if not words or not words.strip() or '\n' in words:
        refuse.append(f'{path}: check 44.words: refused: --words must be his words, on one line')
    body = data + b'\n'
    fp = 'sha256:' + hashlib.sha256(body).hexdigest()
    prev = s.validation_lines()
    if prev:
        line, m = prev[-1]
        if not m: refuse.append(f'{path}: check 43.line-form: refused: the last line of {path.name} in {VALIDATIONS} does not have its form')
        else:
            old = dict(x.split('=') for x in m.group(4).split(' '))
            new = dict(x.split('=') for x in s.versions().split(' '))
            higher = False
            for k, n in new.items():
                o = old.get(k)
                if o is not None and int(n) < int(o): refuse.append(f'{path}: check 43.down: refused: the version of {k} went down from {o}')
                if o is not None and int(n) > int(o): higher = True
            if fp != m.group(3) and not higher:
                refuse.append(f'{path}: check 43.unchanged-version: refused: the sheet changed since its last validation and no version is higher')
    if refuse:
        print('\n'.join(refuse), file=out); return 1
    vline = f'- {path.name}, {date}, {fp}, {s.versions()}, "{words}"\n'
    vpath = path.parent / VALIDATIONS
    existed = vpath.is_file()
    old = vpath.read_bytes() if existed else b''
    sep = b'\n' if old and not old.endswith(b'\n') else b''
    path.write_bytes(body + validation_part(date, words, fp).encode('utf-8'))
    vpath.write_bytes(old + sep + vline.encode('utf-8'))
    after = Sheet(path, root, questions).check()
    if after.failures:
        path.write_bytes(data)
        if existed: vpath.write_bytes(old)
        else: vpath.unlink()
        after.report(out)
        print(f'{path}: check 44.recheck: refused: the sealed sheet would fail check; both files are restored', file=out)
        return 1
    print(f'{path}: sealed, {fp}', file=out)
    return 0


def unseal(path, out=sys.stdout):
    path = pathlib.Path(path)
    data = path.read_bytes()
    i = data.find(b'\n## Validation\n')
    if i < 0:
        print(f'{path}: refused: the sheet has no part "## Validation"', file=out); return 1
    path.write_bytes(data[:i])
    print(f'{path}: unsealed; its line of {VALIDATIONS} stays', file=out)
    return 0


# ------------------------------------------------------------------ view
def cell(s):
    return (s or '').replace('|', '\\|')


def plain_duration(v):
    if v == 'none': return 'no timer'
    if is_qm(v): return f'timer {v}'
    m = re.fullmatch(r'(.+?), (\S+(?: \(Q\d+\))?), keep going (\S+(?: \(Q\d+\))?)((?:, for .*)?)', v)
    if m:
        keep = {'yes': 'the diver may keep going', 'no': 'the diver cannot keep going'}.get(m.group(3), f'keep going {m.group(3)}')
        return f'timer {m.group(1)}, {m.group(2)}, {keep}{m.group(4)}'
    m = re.fullmatch(r'default, keep going (\S+(?: \(Q\d+\))?)((?:, for .*)?)', v)
    if m:
        keep = {'yes': 'the diver may keep going', 'no': 'the diver cannot keep going'}.get(m.group(1), f'keep going {m.group(1)}')
        return f'timer: the default duration{m.group(2)}, {keep}'
    return f'timer {v}'


def plain_limit(v):
    """A limit in plain words: the side that a question leaves open on the number itself is said in words; every other
    form is read as written."""
    m = re.fullmatch(LIMIT, v or '')
    if m is None or m.group('eq') is None: return v
    n, u = m.group('num'), m.group('unit')
    return f'{m.group("level")} when {m.group("eqside")} {n} {u} (exactly {n} {u}: {m.group("eq")})'


# What a value line says in plain words, beside the line itself (FORMAT.md version 3, decision D47).
PLAIN_VALUE = {'m or ft': 'in m or ft, as the Metric or Imperial setting says',
               'kg or lb': 'in kg or lb, as the Metric or Imperial setting says',
               'hours and minutes': 'a duration typed in hours and minutes',
               CELL_AGE: 'not typed: the application shows the age of each cell from its installation date'}


def plain_value(v):
    m = re.fullmatch(VALUE, v or '')
    if m is None: return v
    words = [PLAIN_VALUE[x] for x in (m.group('type'), m.group('unit')) if x in PLAIN_VALUE]
    return v + ''.join(f' ({w})' for w in words)


def view(path, out_path, root='.'):
    path, out_path = pathlib.Path(path), pathlib.Path(out_path)
    parts = out_path.resolve().parts
    if any(parts[i:i + 2] == ('docs', 'content') for i in range(len(parts) - 1)):
        print(f'{out_path}: refused: a view is never written inside docs/content/', file=sys.stderr); return 1
    if out_path.resolve() == path.resolve():
        print(f'{out_path}: refused: the view would replace the sheet', file=sys.stderr); return 1
    s = Sheet(path, root)
    if not s.load():
        s.report(sys.stderr); return 1
    lines = [f'Generated from {path.name} by tools/content/sheet.py view. A reading copy: the sheet is the source, '
             f'nothing reads this file back, and it holds nothing that is not in the sheet, with one exception: whether a general question '
             f'that a question waits for is answered, and that answer, come from {QUESTIONS_FILE}.', '']
    head = s.head
    lines += [head.raw if head else f'# {path.name}', '']

    def qs(b):
        found = []
        for _, n in s.markers(b):
            if 'Q' + n not in found: found.append('Q' + n)
        for x in (b.val('Questions') or '').split(', '):
            if x and x not in found: found.append(x)
        return ', '.join(found)

    def arn(b):
        a = b.val('Arnaud') or ''
        h = len(b.get('History'))
        return a + (f' (History: {h})' if h else '')

    def txt(b, key='Text'):
        return ' \\| '.join(l.value for l in b.get(key))

    def origin_words(l):
        return '; '.join(o.value for o in s.origins(l))

    if s.kind == 'unit':
        src = s.by_type.get('source', [])
        if src:
            lines += ['## Sources', '', '| Key | Document | Revision | Transcription | Questions | Arnaud |', '|---|---|---|---|---|---|']
            for b in src:
                lines.append(f'| {b.ident} | {cell(b.val("Document"))} | {cell(b.val("Revision"))} | {cell(b.val("Transcription") or "none")} '
                             f'| {qs(b)} | {cell(arn(b))} |')
            for b in s.by_type.get('quote', []):
                lines.append(f'\n{b.ident}, from {b.val("From")}, {cell(b.val("Page"))}: {b.val("Text")}')
            lines.append('')
        if s.model:
            m = s.model
            lines += ['## Model', '', f'- {m.val("Name")}, id {m.val("Id")}; cells allowed {m.val("Cells allowed")}, by default '
                      f'{m.val("Cells by default")}. Questions: {qs(m) or "none"}. Arnaud: {arn(m)}']
            for b in s.by_type.get('option', []) + s.by_type.get('battery', []):
                lines.append(f'- {b.ident}: {b.val("Name")}. Questions: {qs(b) or "none"}. Arnaud: {arn(b)}')
            lines.append('')
        for w in s.by_type.get('worksheet', []):
            cols = w.children
            lines += [f'## Worksheet {w.ident}: {w.val("Title")} ({w.val("Definition")})', '']
            for p, run in s.value_part(w)[1]:
                lines.append(f'- printed {p.value} → ' + '; '.join(r.value for r in run))
            for r in w.get('Rule'):
                if not any(r in run for _, run in s.value_part(w)[1]): lines.append(f'- rule: {r.value}')
            lines.append(f'- Questions: {qs(w) or "none"}. Arnaud: {arn(w)}')
            lines.append('')
            lines.append('| | ' + ' | '.join(f'{c.ident} {cell(c.val("Label"))}' for c in cols) + ' |')
            lines.append('|---|' + '---|' * len(cols))
            for key in ('Part', 'Filled', 'Content', 'Holds', 'Formula', 'Shown'):
                if any(c.get(key) for c in cols):
                    lines.append(f'| {key} | ' + ' | '.join(cell(c.val(key) or '') for c in cols) + ' |')
            if any(c.get('Limit') or c.get('Printed limit') for c in cols):
                def lims(c):
                    out = []
                    for l in c.lines:
                        if l.key == 'Printed limit': out.append(f'printed {l.value} →')
                        elif l.key == 'Limit': out.append('no limit' if l.value == 'none' else plain_limit(l.value))
                    return cell(' '.join(out))
                lines.append('| Limits | ' + ' | '.join(lims(c) for c in cols) + ' |')
            lines.append('| Questions | ' + ' | '.join(qs(c) for c in cols) + ' |')
            lines.append('| Arnaud | ' + ' | '.join(cell(arn(c)) for c in cols) + ' |')
            lines.append('')
        for lst in s.by_type.get('list', []):
            extra = f', shown after {lst.val("Shown after")}' if lst.get('Shown after') else ''
            lines += [f'## List {lst.ident}: {lst.val("Title")} ({lst.val("Kind")}, version {lst.val("Version")}, made from {lst.val("Made from")}{extra})',
                      '', f'Questions: {qs(lst) or "none"}. Arnaud: {arn(lst)}', '',
                      '| Row | Kind | Text | Typed | Limits and durations | Questions | Arnaud |', '|---|---|---|---|---|---|---|']
            rows = [r for r in s.rows() if s.row_list(r) is lst]
            for r in rows:
                sec = r.parent if r.parent is not None and r.parent.btype == 'section' else None
                if sec is not None and r is next(c for c in sec.children if c.btype == 'row'):
                    lines.append(f'| {sec.ident} | section | {cell(sec.val("Title"))} | | | {qs(sec)} | {cell(arn(sec))} |')
                anc, _ = s.ancestors(r)
                ident = '↳' * len(anc) + (' ' if anc else '') + r.ident
                k = r.val('Kind') or ''
                if r.get('Step'): k += f', tick {r.val("Step")}'
                for l in r.get('Role'): k += f', {l.value}'
                if r.get('Field'): k += f', field {r.val("Field")}'
                if r.get('Place'): k += f', place {r.val("Place")}'
                if r.get('Hardware') and r.val('Hardware') != 'always': k += f', hardware {r.val("Hardware")}'
                text = txt(r) if r.get('Text') else f'worksheet {r.val("Worksheet")}'
                srcs = []
                for l in r.lines:
                    if l.key == 'Source': srcs.append(l.value)
                    elif l.key == 'Printed': srcs.append(f'printed {l.value.split(" ", 2)[2]}')
                    elif l.key == 'Why': srcs.append(f'why: {l.value}')
                text = f'{text}<br>({"; ".join(srcs)})' if srcs else text
                typed, limits = [], []
                # A placeholder of the value of a header of the list (decision D47 (2)): the step shows that field.
                heads = {x.ident: h.ident for h in s.header_rows(s.row_list(r)) if h is not r for x in h.get('Value V')}
                for ph in dict.fromkeys(PLACEHOLDER.findall(' '.join(l.value for l in r.get('Text')))):
                    if ph in heads: typed.append(f'shows {{{ph}}}, the value of the header {heads[ph]}')
                for l in r.lines:
                    if l.key == 'Value' and l.value == 'none':
                        if not r.get('Fills'): typed.append('nothing typed')
                    elif l.key == 'Value': typed.append(l.value)
                    elif l.key == 'Value V':
                        hw = ''.join(f' (hardware {x.value})' for x in l.subs if x.key == 'Hardware')
                        typed.append(f'{l.ident}: {plain_value(l.value)}{hw}')
                    elif l.key == 'Label V': typed.append(f'label {l.value}')
                    elif l.key == 'Option V': typed.append(f'{l.ident} {l.value}')
                    elif l.key == 'Fills': typed.append(f'fills {l.value}')
                    elif l.key == 'Printed limit': limits.append(f'printed {l.value.split(" ", 2)[-1] if l.value.count(" ") >= 2 else l.value} →')
                    elif l.key == 'Limit V': limits.append(f'{l.ident}: {plain_limit(l.value)}' + ''.join(f' (hardware {x.value})' for x in l.subs if x.key == 'Hardware'))
                    elif l.key == 'Limit':
                        # A decided "no limit" is always shown: it must not look like a missing one.
                        limits.append(('no limit' if l.value == 'none' else plain_limit(l.value))
                                      + ''.join(f' (hardware {x.value})' for x in l.subs if x.key == 'Hardware'))
                    elif l.key == 'Rule': limits.append(f'rule: {l.value}')
                    elif l.key == 'Printed duration': limits.append(f'printed {l.value.split(" ", 2)[-1]}')
                    elif l.key == 'Duration': limits.append(plain_duration(l.value))
                if r.get('Shows'): typed.append(f'shows {r.val("Shows")}')
                lines.append(f'| {ident} | {cell(k)} | {cell(text)} | {cell("<br>".join(typed))} '
                             f'| {cell("<br>".join(limits))} | {qs(r)} | {cell(arn(r))} |')
            lines.append('')
        ns = s.by_type.get('nblock', [])
        lines += ['## Source items that are not a row', '']
        if ns:
            lines += ['| Id | Item | Kept | Questions | Arnaud |', '|---|---|---|---|---|']
            for b in ns:
                item = b.val('Item') + (f'<br>printed {b.val("Printed").split(" ", 2)[2]}' if b.get('Printed') else '')
                lines.append(f'| {b.ident} | {cell(item)} | {cell(b.val("Kept"))} | {qs(b)} | {cell(arn(b))} |')
        else:
            lines.append('None.')
        lines.append('')
    elif s.kind == 'cell types':
        lines += ['## Cell types', '', '| Id | Name | Kind | Questions | Arnaud |', '|---|---|---|---|---|']
        for b in s.by_type.get('celltype', []):
            lines.append(f'| {b.ident} | {cell(b.val("Name"))} | {cell(b.val("Kind"))} | {qs(b)} | {cell(arn(b))} |')
        lines += ['', '## Levels', '', '| Id | Cell type | Quantity | Limit | Questions | Arnaud |', '|---|---|---|---|---|---|']
        for b in s.by_type.get('level', []):
            lines.append(f'| {b.ident} | {b.val("Cell type")} | {b.val("Quantity")} | {cell(plain_limit(b.val("Limit")))} | {qs(b)} | {cell(arn(b))} |')
        for w in s.by_type.get('wd', []):
            ps = w.children
            lines += ['', f'## Worksheet definition {w.ident}: {w.val("What")}' + (f', shows {w.val("Shows")}' if w.get('Shows') else ''), '',
                      '| | ' + ' | '.join(p.ident for p in ps) + ' |', '|---|' + '---|' * len(ps)]
            for key in ('Filled', 'Content', 'Holds', 'Formula', 'Shown'):
                if any(p.get(key) for p in ps): lines.append(f'| {key} | ' + ' | '.join(cell(p.val(key) or '') for p in ps) + ' |')
            lines.append('| Limits | ' + ' | '.join(cell('; '.join(plain_limit(l.value) for l in p.get('Limit'))) for p in ps) + ' |')
            lines.append('| Questions | ' + ' | '.join(qs(p) for p in ps) + ' |')
            lines.append('| Arnaud | ' + ' | '.join(cell(arn(p)) for p in ps) + ' |')
        lines += ['', '## General rules', '', '| Id | What | Value | Kind | Default for | Questions | Arnaud |', '|---|---|---|---|---|---|---|']
        for b in s.by_type.get('grule', []):
            lines.append(f'| {b.ident} | {cell(b.val("What"))} | {cell(b.val("Value"))} | {cell(b.val("Kind") or "")} '
                         f'| {cell(b.val("Default for") or "")} | {qs(b)} | {cell(arn(b))} |')
        lines.append('')
    else:
        def forms(b):
            """Each form of a plural or a select of a text of "## Interface texts" on a line of its own, as the text
            writes it (decision D115 (c) (3)): "{count} =1: 1 month"."""
            try: parts = s.message(b) if s.interface(b) else None
            except NotAMessage: parts = None
            return ''.join(f'<br>{{{p[1]}}} {sel}: {raw}' for p in parts or [] if not isinstance(p, str) and p[0] == 'choice'
                           for sel, raw, _ in p[3])

        # Two parts (decision D115 (c) (1)): the texts that the file of the application texts carries, then the
        # texts of the application in lib/l10n, each with the key that it names.
        for part, title in (('txpart', '## Texts'), ('itpart', '## Interface texts')):
            blocks = s.texts(part)
            lines += [title, '']
            if not blocks:
                lines += ['None.', '']
                continue
            lines += ['| Id | Key | Text | Where the words come from | Shown | Questions | Arnaud |', '|---|---|---|---|---|---|---|']
            for b in blocks:
                t = b.val('Text') + forms(b) + ''.join(f'<br>{{{p.ident[1:-1]}}}: {p.value}' for p in b.get('Placeholder'))
                # Arnaud must see which words are his and which are a proposal: every origin of the text.
                origins = [x.value for l in b.get('Text') for x in l.subs if x.key == 'Origin']
                proposed = any(o == 'PROPOSED' for o in origins)
                rest = [o for o in origins if o != 'PROPOSED']
                where = ('**proposed wording**' if proposed else 'given words') + ''.join(f'<br>{o}' for o in rest)
                lines.append(f'| {b.ident} | {cell(b.val("Key") or "")} | {cell(t)} | {cell(where)} | {cell(b.val("Shown"))} '
                             f'| {qs(b)} | {cell(arn(b))} |')
            lines.append('')
    # The questions that are still open first, whole; then the answered ones, one table line each.
    # Still open: no answer of his (FORMAT.md, "The Arnaud: line and History:"), or a "? (Qn)" with its
    # number is left in a block of the sheet. The markers are read as seal reads them, his lines included,
    # so that a question the view calls answered is never one that seal refuses.
    left = {}
    for b in s.blocks:
        for _, n in s.markers(b, seal=True):
            if b.name not in left.setdefault('Q' + n, []): left['Q' + n].append(b.name)
    questions = s.by_type.get('question', [])
    still_open = [b for b in questions if not s.question_answered(b) or b.ident in left]
    done = [b for b in questions if b not in still_open]
    removed = s.removed()
    lines += [f'## Questions for Arnaud: still open ({len(still_open)})', '']
    if not still_open: lines += ['None.', '']
    for b in still_open:
        lines.append(f'### {b.ident} (about {b.val("About")})')
        lines.append('')
        lines.append(b.val('Question') or '')
        for l in b.get('Question'):
            for x in l.subs: lines.append(f'- {x.value}')
        if b.get('Waits for'): lines.append(f'- Waits for {b.val("Waits for")}')
        if s.question_answered(b):
            lines.append(f'- Answered, and "? ({b.ident})" is still written in: {", ".join(left[b.ident])}')
        lines.append(f'- Arnaud: {arn(b)}')
        lines.append('')
    lines += [f'## Questions for Arnaud: answered ({len(done)})', '']
    if done:
        lines += ['| Question | About | His answer |', '|---|---|---|']
        for b in done:
            a = arn(b)
            if not answered(b.val('Arnaud')):
                # Answered through the general question it waits for: his answer there is what is shown.
                w, h = b.val('Waits for'), len(b.get('History'))
                a = f'{s.general().get(w)} (his answer to {w} in the general list)' + (f' (History: {h})' if h else '')
            # A block that was removed since he answered is said so (decision D47 (13), (14)).
            about = ', '.join(x + (' (removed)' if x in removed else '') for x in (b.val('About') or '').split(', '))
            lines.append(f'| {b.ident} | {cell(about)} | {cell(a)} |')
    else:
        lines.append('None.')
    lines.append('')
    if s.validation:
        v = s.validation
        lines += ['## Validation', '', f'Validated by Arnaud on {v.val("Validated by Arnaud on")}: {v.val("His words")}', '']
    out_path.write_text('\n'.join(lines).rstrip('\n') + '\n', encoding='utf-8')
    print(f'{out_path}: written', file=sys.stdout)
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
    if len(argv) == 3 and argv[1] == 'unseal':
        return unseal(argv[2])
    if len(argv) == 4 and argv[1] == 'view':
        return view(argv[2], argv[3])
    raise SystemExit(__doc__)


if __name__ == '__main__':
    sys.exit(main(sys.argv))
