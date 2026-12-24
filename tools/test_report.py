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

"""Reads the report of `flutter test --file-reporter json:<file>` and fails when a test did not run.

tools/check.sh runs it after the unit and widget tests. It fails when:

  1. a test was skipped, unless its full name is in tools/skipped-tests-allowed.txt with a reason;
  2. a name of that list matches no skipped test any more (the list must not keep dead lines);
  3. a file test/**/*_test.dart is not a suite of the report;
  4. a Dart file under test/ declares tests (test(, testWidgets(, group() but is not named *_test.dart,
     so that the runner never loads it.

Without this, a test that is renamed, or given `skip:`, stops running and nothing notices.

Run from the repository root:  python3 -I tools/test_report.py build/test-report.json
"""
import json, pathlib, re, sys

ROOT = pathlib.Path('.')
ALLOWED = ROOT / 'tools/skipped-tests-allowed.txt'


def allowed():
    """{full test name: reason}. One per line: <full name of the test> # <reason>."""
    out = {}
    for n, line in enumerate(ALLOWED.read_text(encoding='utf-8').split('\n'), 1):
        if not line.strip() or line.lstrip().startswith('#'): continue
        name, sep, reason = line.partition(' # ')
        if not sep or not reason.strip():
            raise SystemExit(f'{ALLOWED}:{n}: every line needs " # " and its reason')
        out[name.strip()] = reason.strip()
    return out


def main(argv):
    if len(argv) != 2: raise SystemExit(__doc__)
    suites, names, skipped = set(), {}, []
    for raw in pathlib.Path(argv[1]).read_text(encoding='utf-8').split('\n'):
        if not raw.strip(): continue
        e = json.loads(raw)
        if e.get('type') == 'suite':
            suites.add(pathlib.Path(e['suite']['path']).resolve())
        elif e.get('type') == 'testStart':
            names[e['test']['id']] = e['test']['name']
        elif e.get('type') == 'testDone' and e.get('skipped'):
            skipped.append(names.get(e['testID'], '?'))
    ok, allow = True, allowed()
    for name in skipped:
        if name not in allow:
            print(f'skipped, and not in {ALLOWED}: {name}'); ok = False
    for name in allow:
        if name not in skipped:
            print(f'{ALLOWED} names a test that is no longer skipped, or no longer exists: {name}'); ok = False
    declares = re.compile(r'^\s*(?:test|testWidgets|group)\(', re.M)
    for path in sorted((ROOT / 'test').rglob('*.dart')):
        if path.name.endswith('_test.dart'):
            if path.resolve() not in suites:
                print(f'not run: {path.as_posix()} is not a suite of the report'); ok = False
        elif declares.search(path.read_text(encoding='utf-8')):
            print(f'never run: {path.as_posix()} declares tests but its name does not end with _test.dart'); ok = False
    print(f'test report: {len(suites)} suites, {len(skipped)} skipped test(s), {len(allow)} allowed')
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
