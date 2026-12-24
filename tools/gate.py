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

"""Says, for a milestone, which of its requirements has a proof, and fails when one has none.

The requirements of a milestone are those that docs/step-5/requirements-coverage.md gives to it
(generated from the reading of REQUIREMENTS.md, docs/step-7/requirements-reading.json). A requirement
is proven when its number, for example INT-09, is written:

  1. in a test: a file named *_test.dart under test/ or integration_test/ (in the name of the test or
     in a comment beside the sentence of REQUIREMENTS.md that the test quotes);
  2. or in tools/check.sh, in the comment that follows the command which checks a fact of the project;
  3. or in tools/gate-exceptions.txt, with the reason why no test can prove it.

This script does not run the tests: tools/check.sh does, and tools/test_report.py fails when a test
file is not run or a test is skipped. That a test which names a requirement really proves it is
judged by the reviewer of the milestone, not by this script. A milestone meets its gate when
tools/check.sh exits 0 and this script exits 0 for it. tools/check.sh runs this script for every
milestone listed in tools/gates-done.txt, so that a proof cannot disappear later.

Run from the repository root:  python3 -I tools/gate.py M0 [M2 ...]
"""
import pathlib, re, sys

ROOT = pathlib.Path('.')
COVERAGE = ROOT / 'docs/step-5/requirements-coverage.md'
EXCEPTIONS = ROOT / 'tools/gate-exceptions.txt'
TEST_DIRS = ('test', 'integration_test')
ID = r'(?:INT|STEP|PLAT|TOOL|DATA|MOD|FIELD|LIN|CELL|BAK|CHK|IMP|PRE|STAT|TEST|GLO|OPEN)-\d+[a-z]?'


def requirements(milestone):
    """[(id, text)] of the section of the coverage table for this milestone."""
    out, inside = [], False
    for line in COVERAGE.read_text(encoding='utf-8').split('\n'):
        if line.startswith('## '):
            inside = line.startswith(f'## {milestone}:')
        elif inside:
            m = re.match(r'\| *(%s) *\| *(.*?) *\| *REQ' % ID, line)
            if m: out.append((m.group(1), m.group(2)))
    return out


def mentions(paths):
    """id -> sorted files that write the id as a whole word."""
    found = {}
    for path in paths:
        try:
            text = path.read_text(encoding='utf-8')
        except (UnicodeDecodeError, OSError):
            continue
        for i in set(re.findall(r'(?<![A-Za-z0-9_-])(%s)(?![A-Za-z0-9_])' % ID, text)):
            found.setdefault(i, set()).add(path.as_posix())
    return {i: sorted(v) for i, v in found.items()}


def check_script_mentions():
    """id -> ['tools/check.sh'] for the numbers written after a command of tools/check.sh.

    A number in a line that is only a comment proves nothing: the command it spoke of may be gone.
    """
    found = {}
    for line in (ROOT / 'tools/check.sh').read_text(encoding='utf-8').split('\n'):
        if line.lstrip().startswith('#') or '#' not in line: continue
        comment = line.rsplit('#', 1)[1]
        for i in set(re.findall(r'(?<![A-Za-z0-9_-])(%s)(?![A-Za-z0-9_])' % ID, comment)):
            found[i] = ['tools/check.sh']
    return found


def exceptions():
    out = {}
    if EXCEPTIONS.exists():
        for line in EXCEPTIONS.read_text(encoding='utf-8').split('\n'):
            line = line.strip()
            if not line or line.startswith('#'): continue
            m = re.match(r'(%s)\s*:\s*(\S.*)$' % ID, line)
            if not m: raise SystemExit(f'tools/gate-exceptions.txt: cannot read the line {line!r}')
            out[m.group(1)] = m.group(2)
    return out


def main(argv):
    if len(argv) < 2: raise SystemExit(__doc__)
    # Only files that the test runner loads count: a fixture, or a test file renamed so that it no
    # longer ends with _test.dart, proves nothing.
    tests = mentions(p for d in TEST_DIRS for p in sorted((ROOT / d).rglob('*_test.dart')) if p.is_file())
    checks = check_script_mentions()
    excused = exceptions()
    ok = True
    for milestone in argv[1:]:
        reqs = requirements(milestone)
        if not reqs:
            print(f'{milestone}: no requirement found in {COVERAGE}'); ok = False; continue
        missing = 0
        for i, text in reqs:
            if i in tests: where = f'{len(tests[i])} test file(s): ' + ', '.join(tests[i][:3]) + (' …' if len(tests[i]) > 3 else '')
            elif i in checks: where = 'tools/check.sh'
            elif i in excused: where = 'no test, by exception: ' + excused[i]
            else: where = 'NOT PROVEN'; missing += 1
            print(f'{milestone} {i}: {where}')
        print(f'{milestone}: {len(reqs)} requirements, {missing} not proven')
        if missing: ok = False
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
