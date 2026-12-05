#!/usr/bin/env python3
"""Shows that every part of every check of tools/content/sheet.py has a test that fails without it.

  python3 -I tools/content/mutation.py

For each place where sheet.py reports a failure (a call to self.fail, a refusal of seal, a refusal kept by
seal_refusals), it writes a copy of sheet.py in a temporary folder with that one report removed, runs the
tests of tools/content/tests against the copy (the tests read the environment variable SHEET_UNDER_TEST),
and expects at least one test to fail. It prints the places where every test still passes, and exits 1
when there is one. It writes nothing in the repository. It is slow (one run of the tests per place), so
tools/check.sh does not run it.
"""
import os, pathlib, re, subprocess, sys, tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
SCRIPT = ROOT / 'tools/content/sheet.py'
SITES = re.compile(r"self\.fail\(|refuse\.append\(|out\.append\(\('|print\(f'\{path\}: check 4[0-4]\.")


def mutants(lines):
    for i, line in enumerate(lines):
        for m in SITES.finditer(line):
            s = m.group(0)
            if s.startswith('self.fail('): new = line[:m.start()] + '(lambda *a: None)(' + line[m.end():]
            elif s.startswith('refuse.append('): new = line[:m.start()] + '(lambda *a: None)(' + line[m.end():]
            elif s.startswith('out.append'): new = line[:m.start()] + "(lambda *a: None)(('" + line[m.end():]
            else: new = line[:m.start()] + "(lambda *a, **k: None)(f'{path}: check 4" + line[m.end() - 2:]
            yield i + 1, line.strip(), lines[:i] + [new] + lines[i + 1:]


def main():
    lines = SCRIPT.read_text(encoding='utf-8').split('\n')
    survivors, total = [], 0
    with tempfile.TemporaryDirectory() as d:
        for n, text, mutated in mutants(lines):
            if 'def fail(' in text: continue
            total += 1
            copy = pathlib.Path(d) / 'sheet.py'
            copy.write_text('\n'.join(mutated), encoding='utf-8')
            r = subprocess.run([sys.executable, '-I', '-m', 'unittest', 'discover', '-s', 'tools/content/tests'],
                               cwd=ROOT, capture_output=True, text=True, env={**os.environ, 'SHEET_UNDER_TEST': str(copy)})
            if r.returncode == 0: survivors.append((n, text))
            print(f'{n}: {"SURVIVED" if r.returncode == 0 else "killed"}', flush=True)
    print(f'{total} places, {total - len(survivors)} caught by a test, {len(survivors)} not caught')
    for n, text in survivors: print(f'  line {n}: {text}')
    return 1 if survivors else 0


if __name__ == '__main__':
    sys.exit(main())
