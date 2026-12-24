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

"""Gate 2 of the plan, first mechanical check: no numeric literal in the folder that holds the rules.

The plan (docs/step-5/plan.md, "Gate 2: no domain value in the code"): "a lint that forbids numeric
literals in the folder that holds the rules". A limit, a level, a duration, a percentage, a divisor, a
number of months or a day of the month that a rule needs comes from the decoded checklist files, never from
the code (docs/step-7/rules.md, 2.7).

What it finds, in every *.dart file under the folder given (lib/rules):
  - a number written in the code: 75, 7_5, 0x4B, 75.0, .75, 7.5e1, also inside an interpolation "${75}";
  - a text that is a number and nothing else once its escapes are read: '75', "7.5", '0x4B', '\x37\x35',
    '\u0037', which ExactDecimal.parse or int.parse would read;
  - a name of DateTime or Duration (DateTime.daysPerWeek, Duration.secondsPerMinute) that ALLOWED_NAMES
    does not list: Dart's own numbers, each a number in disguise;
  - the index of an enum value written by its name (WarningLevel.critical.index), or the number of values
    of an enum (WarningLevel.values.length): a number in disguise too; comparing the indexes of two values
    that the code holds (a.level.index > b.level.index) is not refused;
  - a public constant whose value holds a number, declared in a folder that lib/rules may import
    (IMPORTABLE: the folders that test/rules/pure_rules_test.dart allows), that ALLOWED_CONSTANTS does not
    list; and an import of a file of the application outside those folders, whose constants it cannot read.
Comments are not read, and neither is a text that holds anything beside a number (an identifier such as
'cell-types.GR4'). Out of reach of this lint, and left to the reviewers and to the tests of gate 2: the
length of a text ('aaaa'.length), digits inside a longer text that the code cuts out ('75%'.split('%')),
the code of a character ('K'.codeUnits.first), and a number built from allowed names by arithmetic.

The exceptions are in ALLOWED, ALLOWED_NAMES and ALLOWED_CONSTANTS below, each with why it is not a domain
value; an entry of ALLOWED also gives the file, the whole line as it stands (spaces at both ends taken off)
and the literal. An exception that the code no longer uses is a failure too, so the lists never hold more
than the code needs.

Run from the repository root:  python3 -I tools/lint/no_numeric_literals.py lib/rules
Prints each literal found as <file>:<line>: <literal>: <the line>, and exits 1 when one is not allowed.
"""
import os, pathlib, re, sys

# (file, the line without its spaces at both ends, the literal, why it is not a domain value)
ALLOWED = [
    ('lib/rules/computed.dart', 'final ExactDecimal _perCent = ExactDecimal.fromInt(100);', '100',
     'the hundred of "per cent", the meaning of the unit %: a linearity is the quotient of its formula shown '
     'as a percentage (docs/step-7/checklist-format.md, "Worksheet definitions"); no sheet gives it'),
    ('lib/rules/judge_run.dart', 'if (a == null) return b == null ? 0 : -1;', '0',
     'the result "equal" of a comparison (Comparable.compareTo), which orders the output'),
    ('lib/rules/judge_run.dart', 'if (a == null) return b == null ? 0 : -1;', '1',
     'the result "before" of a comparison, -1, which orders the output'),
    ('lib/rules/judge_run.dart', 'if (b == null) return 1;', '1',
     'the result "after" of a comparison, which orders the output'),
    ('lib/rules/judge_run.dart', 'if (c != 0) return c;', '0',
     'the result "equal" of a comparison, which orders the output'),
    ('lib/rules/judge_run.dart', 'return 0;', '0',
     'the result "equal" of a comparison, which orders the output'),
    ('lib/rules/judge_run.dart', 'int _seq = 0;', '0',
     'the first index of a counter that keeps two entries of one place in the order they were made'),
]

# (the name, as Class.name, why it is not a domain value)
ALLOWED_NAMES = [
    ('DateTime.monthsPerYear', 'the twelve months of a year of the calendar, to add whole months and whole '
     'years to a date (docs/step-7/rules.md, R7; decision E)'),
    ('DateTime.january', 'the number of the first month of a year of the calendar, for the same arithmetic'),
    ('Duration.microsecondsPerSecond', 'the unit s, to compare a duration of the file with a time held '
     '(rules.md, R11, rule 6)'),
    ('Duration.microsecondsPerMinute', 'the unit min, for the same comparison'),
]

# The folders whose files lib/rules may import (test/rules/pure_rules_test.dart pins the same list).
IMPORTABLE = ('lib/core/numbers', 'lib/core/dates', 'lib/data/format')

# (a public constant of those folders whose value holds a number, as Class.name or name, why lib/rules may
# use it)
ALLOWED_CONSTANTS = [
    ('ExactDecimal.zero', 'zero, at no decimal: the scale of a whole number when a number is cut to whole '
     'units, and the sign of a duration (a duration above zero); not a value of a sheet'),
    ('CalendarDate.minimum', 'the first date that YYYY-MM-DD writes: its day, the first day of a month, and '
     'its year, the first year the calendar counts'),
    ('CalendarDate.maximum', 'the last date that YYYY-MM-DD writes: its year, the last year the calendar '
     'counts'),
]

_IDENT = re.compile(r'[A-Za-z0-9_$]')
_NUMBER = re.compile(
    r'0[xX][0-9A-Fa-f_]+'                                   # hexadecimal
    r'|(?:[0-9][0-9_]*(?:\.[0-9][0-9_]*)?|\.[0-9][0-9_]*)'  # decimal, with digit separators
    r'(?:[eE][+-]?[0-9][0-9_]*)?')                          # exponent
_NUMERIC_TEXT = re.compile(r'\s*[+-]?(?:0[xX][0-9A-Fa-f_]+|(?:[0-9][0-9_]*(?:\.[0-9]+)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?)\s*')
_ESCAPES = {'n': '\n', 'r': '\r', 't': '\t', 'b': '\b', 'f': '\f', 'v': '\v'}


def _unescape(escape):
    """The character that an escape of a Dart text gives: \\x37, \\u0037, \\u{37}, \\n, or the character itself."""
    body = escape[1:]
    m = re.fullmatch(r'x([0-9A-Fa-f]{2})|u([0-9A-Fa-f]{4})|u\{([0-9A-Fa-f]{1,6})\}', body)
    if m:
        return chr(int(next(g for g in m.groups() if g), 16))
    return _ESCAPES.get(body, body)


class _Scanner:
    """Reads Dart source and collects (offset, literal) of every number of the code and of every text that is
    a number. Strings, raw or not, single or triple quoted, with their interpolations, and comments, nested
    block comments included, are told apart from the code."""

    def __init__(self, text):
        self.text = text
        self.found = []
        self.blank = []  # (start, end) of every comment and of every text outside its interpolations

    def code(self, i, closing=None):
        """Scans code from i; when closing is '}', stops at the brace that ends an interpolation."""
        t, depth = self.text, 0
        while i < len(t):
            c = t[i]
            if t.startswith('//', i):
                end = t.find('\n', i)
                end = len(t) if end < 0 else end
                self.blank.append((i, end))
                i = end
            elif t.startswith('/*', i):
                end = self._block_comment(i)
                self.blank.append((i, end))
                i = end
            elif c in 'rR' and i + 1 < len(t) and t[i + 1] in '\'"' and (i == 0 or not _IDENT.match(t[i - 1])):
                i = self._string(i + 1, raw=True)
            elif c in '\'"':
                i = self._string(i, raw=False)
            elif closing and c == '{':
                depth += 1
                i += 1
            elif closing and c == '}':
                if depth == 0:
                    return i + 1
                depth -= 1
                i += 1
            elif (c.isdigit() or (c == '.' and i + 1 < len(t) and t[i + 1].isdigit())) and (
                    i == 0 or not (_IDENT.match(t[i - 1]) or (c == '.' and t[i - 1] in ')]'))):
                m = _NUMBER.match(t, i)
                self.found.append((i, m.group(0)))
                i = m.end()
            elif _IDENT.match(c):
                while i < len(t) and _IDENT.match(t[i]):
                    i += 1
            else:
                i += 1
        return i

    def _block_comment(self, i):
        t, depth = self.text, 0
        while i < len(t):
            if t.startswith('/*', i):
                depth += 1
                i += 2
            elif t.startswith('*/', i):
                depth -= 1
                i += 2
                if depth == 0:
                    return i
            else:
                i += 1
        return i

    def _string(self, i, raw):
        t = self.text
        quote = t[i:i + 3] if t[i:i + 3] in ("'''", '"""') else t[i]
        start = i
        segment = i
        i += len(quote)
        content = []
        while i < len(t) and not t.startswith(quote, i):
            if not raw and t[i] == '\\':
                m = re.compile(r'\\(?:x[0-9A-Fa-f]{2}|u[0-9A-Fa-f]{4}|u\{[0-9A-Fa-f]{1,6}\}|.)', re.S).match(t, i)
                content.append(_unescape(m.group(0)))
                i = m.end()
            elif not raw and t.startswith('${', i):
                content.append('\0')  # an interpolation is not part of a number
                self.blank.append((segment, i))
                i = self.code(i + 2, closing='}')
                segment = i
            else:
                content.append(t[i])
                i += 1
        self.blank.append((segment, i + len(quote)))
        if _NUMERIC_TEXT.fullmatch(''.join(content)):
            self.found.append((start, t[start:i + len(quote)]))
        return i + len(quote)


def literals(text):
    """[(line number, literal, the line)] of the Dart source text."""
    s = _Scanner(text)
    s.code(0)
    lines = text.split('\n')
    out = []
    for offset, literal in sorted(s.found):
        n = text.count('\n', 0, offset)
        out.append((n + 1, literal, lines[n]))
    return out


def code_only(text):
    """The Dart source text with its comments and its texts (but not their interpolations) made spaces,
    lines kept: what is left is code."""
    s = _Scanner(text)
    s.code(0)
    chars = list(text)
    for start, end in s.blank:
        for k in range(start, min(end, len(chars))):
            if chars[k] != '\n':
                chars[k] = ' '
    return ''.join(chars)


_DECLARED = re.compile(r'^(?P<static>[ \t]*static\s+)?(?:const|final|var)\s+(?:[\w<>?,. ]+\s+)?(?P<name>[A-Za-z]\w*)\s*='
                       r'|^(?P<gstatic>[ \t]*static\s+)?(?:[\w<>?]+\s+)?get\s+(?P<getter>[A-Za-z]\w*)\s*=>', re.M)
_CLASS = re.compile(r'^(?:abstract\s+|final\s+|sealed\s+|base\s+|interface\s+|mixin\s+)*(?:class|enum|extension|mixin)\s+(\w+)', re.M)


def numeric_constants(folders, root=pathlib.Path('.')):
    """{name: 'file:line'} of the public constants of folders whose value holds a number: a top-level const,
    final or var (named name), a static one of a class (named Class.name), or such a getter."""
    out = {}
    for folder in folders:
        for path in sorted((root / folder).rglob('*.dart')):
            text = path.read_text(encoding='utf-8')
            numbers = {offset for offset, _ in _scan(text)}
            classes = [(m.start(), m.group(1)) for m in _CLASS.finditer(text)]
            for m in _DECLARED.finditer(text):
                name = m.group('name') or m.group('getter')
                static = m.group('static') or m.group('gstatic')
                top = m.group(0)[0] not in ' \t'
                if name.startswith('_') or not (static or top):
                    continue
                end = text.find(';', m.end())
                if not any(m.end() <= o < end for o in numbers):
                    continue
                if static:
                    owner = [c for at, c in classes if at < m.start()]
                    name = f'{owner[-1]}.{name}' if owner else name
                out[name] = f'{path.relative_to(root).as_posix()}:{text.count(chr(10), 0, m.start()) + 1}'
    return out


def _scan(text):
    s = _Scanner(text)
    s.code(0)
    return s.found


_IMPORT = re.compile(r"""^\s*import\s+['"]([^'"]+)['"]""", re.M)


def names(folder, files, root, allowed_names, allowed_constants, importable):
    """(messages, the allowed names and constants used) for the names in disguise of the files."""
    constants = numeric_constants(importable, root)
    allowed_n = {n for n, _ in allowed_names}
    allowed_c = {n for n, _ in allowed_constants}
    used, messages = set(), []
    for path in files:
        name = path.relative_to(root).as_posix()
        text = path.read_text(encoding='utf-8')
        for m in _IMPORT.finditer(text):
            target = m.group(1)
            if target.startswith('dart:'):
                continue
            if target.startswith('package:'):
                parts = target.split('/', 1)
                resolved = pathlib.PurePosixPath('lib', parts[1]) if len(parts) == 2 else None
            else:
                resolved = pathlib.PurePosixPath(os.path.normpath((pathlib.PurePosixPath(name).parent / target).as_posix()))
            inside = resolved is not None and any(
                resolved.as_posix().startswith(f'{f}/') for f in (folder, *importable))
            if not inside:
                messages.append(f'{name}: imports {target}, outside the folders whose constants this lint reads '
                                f'({", ".join(importable)})')
        code = code_only(text)
        lines = text.split('\n')

        def at(offset):
            n = code.count('\n', 0, offset)
            return f'{name}:{n + 1}', lines[n].strip()

        for m in re.finditer(r'\b(DateTime|Duration)\s*\.\s*([A-Za-z_]\w*)', code):
            full = f'{m.group(1)}.{m.group(2)}'
            if full in allowed_n:
                used.add(full)
                continue
            place, line = at(m.start())
            messages.append(f'{place}: {full}, a name of Dart that is a number and not in ALLOWED_NAMES: {line}')
        for m in re.finditer(r'\b[A-Z]\w*\s*\.\s*(?:[a-z]\w*\s*\.\s*index|values\s*\.\s*length)\b', code):
            place, line = at(m.start())
            messages.append(f'{place}: {re.sub(r"\s", "", m.group(0))}, a number taken from an enum by its '
                            f'name: {line}')
        for constant, where in constants.items():
            if '.' in constant:
                owner, member = constant.split('.')
                pattern = rf'\b{owner}\s*\.\s*{member}\b'
            else:
                pattern = rf'(?<![\w$.]){constant}\b'
            for m in re.finditer(pattern, code):
                if constant in allowed_c:
                    used.add(constant)
                    continue
                place, line = at(m.start())
                messages.append(f'{place}: {constant}, a public constant that holds a number ({where}) and is not '
                                f'in ALLOWED_CONSTANTS: {line}')
    return messages, used


def check(folder, allowed=ALLOWED, root=pathlib.Path('.'), allowed_names=ALLOWED_NAMES,
          allowed_constants=ALLOWED_CONSTANTS, importable=IMPORTABLE):
    """(messages, ok) for every *.dart file under folder."""
    files = sorted((root / folder).rglob('*.dart'))
    if not files:
        return ([f'no Dart file found under {folder}: nothing was checked'], False)
    left = {}
    for a in allowed:
        left[a[:3]] = left.get(a[:3], 0) + 1
    messages, ok = [], True
    for path in files:
        name = path.relative_to(root).as_posix()
        for line, literal, text in literals(path.read_text(encoding='utf-8')):
            key = (name, text.strip(), literal)
            if left.get(key, 0) > 0:
                left[key] -= 1
                continue
            messages.append(f'{name}:{line}: {literal}: {text.strip()}')
            ok = False
    for key, count in left.items():
        if count > 0:
            messages.append(f'an allowed literal that no line holds any more: {key[0]}: {key[2]} in {key[1]!r}')
            ok = False
    more, used = names(folder, files, root, allowed_names, allowed_constants, importable)
    messages += more
    ok = ok and not more
    for n, _ in (*allowed_names, *allowed_constants):
        if n not in used:
            messages.append(f'an allowed name that the code no longer uses: {n}')
            ok = False
    return (messages, ok)


def main(argv):
    if len(argv) != 2:
        raise SystemExit(__doc__)
    messages, ok = check(argv[1])
    for m in messages:
        print(m)
    if not ok:
        print(f'numbers in {argv[1]}: a number that a rule needs comes from the decoded files '
              f'(docs/step-7/rules.md, 2.7); an exception is an entry of ALLOWED, ALLOWED_NAMES or ALLOWED_CONSTANTS '
              f'in {pathlib.Path(__file__).as_posix()}, with its reason')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
