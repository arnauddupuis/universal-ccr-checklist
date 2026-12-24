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

"""Coverage gate of tools/check.sh.

Reads the report written by `flutter test --coverage` and fails when:

  1. a Dart file under lib/ is absent from the report (a file that no test loads is not in the
     report at all, so without this check it would raise the percentage instead of lowering it);
  2. the lines covered are below the minimum.

Exclusions are regular expressions in tools/coverage-exclusions.txt, one per line, each with its
reason in a comment. REQUIREMENTS.md asks for 85% ("Coverage expectation: 85%."); default P18 of the
plan measures it on unit and widget tests and excludes generated code.

Run from the repository root:  python3 -I tools/coverage.py [minimum, default 85] [lcov file ...]
"""
import pathlib, re, sys

ROOT = pathlib.Path('.')
EXCLUSIONS = ROOT / 'tools/coverage-exclusions.txt'


def exclusions():
    out = []
    for n, line in enumerate(EXCLUSIONS.read_text(encoding='utf-8').split('\n'), 1):
        if not line.strip() or line.lstrip().startswith('#'): continue
        pattern, sep, reason = re.split(r'(\s+#\s+)', line, maxsplit=1) if re.search(r'\s+#\s+', line) else (line, '', '')
        if not sep or not reason.strip():
            raise SystemExit(f'{EXCLUSIONS}:{n}: every exclusion needs " # " and its reason')
        out.append(re.compile(pattern.strip()))
    return out


def main(argv):
    minimum = float(argv[1]) if len(argv) > 1 else 85.0
    reports = argv[2:] or ['coverage/lcov.info']
    skip = exclusions()
    excluded = lambda path: any(r.search(path) for r in skip)
    lines = {}                                  # file -> {line number: hits}, merged over the reports
    for report in reports:
        current = None
        for raw in pathlib.Path(report).read_text(encoding='utf-8').split('\n'):
            if raw.startswith('SF:'):
                current = raw[3:].strip().replace('\\', '/')
                lines.setdefault(current, {})
            elif raw.startswith('DA:') and current is not None:
                number, hits = raw[3:].split(',')[:2]
                lines[current][int(number)] = lines[current].get(int(number), 0) + int(hits)
    ok = True
    sources = sorted(p.as_posix() for p in (ROOT / 'lib').rglob('*.dart'))
    missing = [s for s in sources if not excluded(s) and s not in lines]
    for s in missing:
        print('not in the coverage report (no test loads it, or it has no executable line): ' + s)
        ok = False
    found = hit = 0
    for path, das in lines.items():
        if not path.startswith('lib/') or excluded(path): continue
        found += len(das); hit += sum(1 for h in das.values() if h > 0)
    percent = 100.0 * hit / found if found else 0.0
    print(f'coverage: {hit} of {found} lines = {percent:.2f}% (minimum {minimum:g}%), '
          f'{len(sources)} files under lib/, {sum(1 for s in sources if excluded(s))} excluded')
    if found == 0 or percent < minimum: ok = False
    return 0 if ok else 1


if __name__ == '__main__':
    sys.exit(main(sys.argv))
