#!/usr/bin/env python3
"""Gate 2 of the plan, first mechanical check: no numeric literal in the folder that holds the rules.

The plan (docs/step-5/plan.md, "Gate 2: no domain value in the code"): "a lint that forbids numeric
literals in the folder that holds the rules". A limit, a level, a duration, a percentage, a divisor, a
number of months or a day of the month that a rule needs comes from the decoded checklist files, never from
the code (docs/step-7/rules.md, 2.7).

What it finds, in every *.dart file under the folder given (lib/rules):
  - a number written in the code: 75, 7_5, 0x4B, 75.0, .75, 7.5e1, also inside an interpolation "${75}";
  - a text that is a number and nothing else: '75', "7.5", which ExactDecimal.parse or int.parse would read.
Comments are not read, and neither is a text that holds anything beside a number (an identifier such as
'cell-types.GR4'). Out of reach of this lint, and left to the reviewers and to the tests of gate 2: a number
built from names that Dart gives (Duration.secondsPerMinute), the length of a text, or digits inside a
longer text that the code cuts out.

The exceptions are in ALLOWED below, each with the file, the whole line as it stands (spaces at both ends
taken off), the literal, and why it is not a domain value. An exception that no longer matches a line is a
failure too, so the list never holds more than the code needs.

Run from the repository root:  python3 -I tools/lint/no_numeric_literals.py lib/rules
Prints each literal found as <file>:<line>: <literal>: <the line>, and exits 1 when one is not allowed.
"""
import pathlib, re, sys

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

_IDENT = re.compile(r'[A-Za-z0-9_$]')
_NUMBER = re.compile(
    r'0[xX][0-9A-Fa-f_]+'                                   # hexadecimal
    r'|(?:[0-9][0-9_]*(?:\.[0-9][0-9_]*)?|\.[0-9][0-9_]*)'  # decimal, with digit separators
    r'(?:[eE][+-]?[0-9][0-9_]*)?')                          # exponent
_NUMERIC_TEXT = re.compile(r'\s*[+-]?(?:[0-9][0-9_]*(?:\.[0-9]+)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?\s*')


class _Scanner:
    """Reads Dart source and collects (offset, literal) of every number of the code and of every text that is
    a number. Strings, raw or not, single or triple quoted, with their interpolations, and comments, nested
    block comments included, are told apart from the code."""

    def __init__(self, text):
        self.text = text
        self.found = []

    def code(self, i, closing=None):
        """Scans code from i; when closing is '}', stops at the brace that ends an interpolation."""
        t, depth = self.text, 0
        while i < len(t):
            c = t[i]
            if t.startswith('//', i):
                end = t.find('\n', i)
                i = len(t) if end < 0 else end
            elif t.startswith('/*', i):
                i = self._block_comment(i)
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
        i += len(quote)
        content = []
        while i < len(t) and not t.startswith(quote, i):
            if not raw and t[i] == '\\':
                content.append(t[i:i + 2])
                i += 2
            elif not raw and t.startswith('${', i):
                content.append('\0')  # an interpolation is not part of a number
                i = self.code(i + 2, closing='}')
            else:
                content.append(t[i])
                i += 1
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


def check(folder, allowed=ALLOWED, root=pathlib.Path('.')):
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
    return (messages, ok)


def main(argv):
    if len(argv) != 2:
        raise SystemExit(__doc__)
    messages, ok = check(argv[1])
    for m in messages:
        print(m)
    if not ok:
        print(f'numeric literals in {argv[1]}: a number that a rule needs comes from the decoded files '
              f'(docs/step-7/rules.md, 2.7); an exception is a line of ALLOWED in {pathlib.Path(__file__).as_posix()}')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
