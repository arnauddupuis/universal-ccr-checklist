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

"""Checks, compares and renders a line by line reading of REQUIREMENTS.md.

A reading is a JSON file:

  {
    "rows": [
      {"id": "FIELD-10", "text": "...", "quotes": ["exact text copied from one line of REQUIREMENTS.md", ...],
       "status": "same" | "reworded" | "corrected" | "changed" | "new", "note": "..."}
    ],
    "withdrawn": [{"id": "OPEN-02", "reason": "..."}],
    "not_requirements": [{"quote": "exact text", "reason": "..."}]
  }

The reading of 2026-12-02 (docs/step-5/research/requirements-trace.md, section 1) gave the
numbers. A number is kept for as long as its requirement exists:

  same      the sentences behind the row did not change; "text" is the text of 2026-12-02, unchanged
  reworded  the sentences were edited but say the same thing; "note" says what moved
  corrected the sentences did not change, but the row of 2026-12-02 said more or less than they do,
            alone or beside the sentences added since; "text" is corrected and "note" says how
  changed   the requirement of that number now says something else; "note" says what
  new       no row of 2026-12-02 says it; the number was never used before

A quote is copied character for character from ONE line of REQUIREMENTS.md, markup included,
and must be found in exactly one line. Line numbers are computed, never typed.

Run from the repository root:

  python3 -I tools/requirements-reading/reading.py check   READING.json
  python3 -I tools/requirements-reading/reading.py compare A.json B.json
  python3 -I tools/requirements-reading/reading.py render  READING.json OUT.md
  python3 -I tools/requirements-reading/reading.py stamp   READING.json   (after REQUIREMENTS.md changed
                                                            and the rows were corrected)
"""
import hashlib, json, pathlib, re, subprocess, sys

ROOT = pathlib.Path('.')
REQ = ROOT / 'REQUIREMENTS.md'
OLD_TRACE = ROOT / 'docs/step-5/research/requirements-trace.md'
OLD_COMMIT = '6cd2e307c62b7563b8546d06f2ddbb00a1dc6612'      # the REQUIREMENTS.md that the reading of 2026-12-02 read
ID = re.compile(r'^(INT|STEP|PLAT|TOOL|DATA|MOD|FIELD|LIN|CELL|BAK|CHK|IMP|PRE|STAT|TEST|GLO|OPEN)-\d+[a-z]?$')
STATUSES = ('same', 'reworded', 'corrected', 'changed', 'new')
MIN_SPAN = 12               # an uncovered piece of a line shorter than this is not reported
SECTIONS = [('INT', 'Introduction'), ('STEP', 'Project steps'), ('PLAT', 'Platform and distribution'),
            ('TOOL', 'Tooling'), ('DATA', 'Data'), ('MOD', 'Models, units and checklists'), ('FIELD', 'Fields'),
            ('LIN', 'Linearity worksheet'), ('CELL', 'O2 cells'), ('BAK', 'Backup and sharing'),
            ('CHK', 'Features: checklists'), ('IMP', 'Import of a manual checklist'),
            ('PRE', 'Pre-configured checklists'), ('STAT', 'Statistics'),
            ('TEST', 'Testing and definition of done'), ('GLO', 'Glossary'), ('OPEN', 'Open points')]


def old_rows():
    text = OLD_TRACE.read_text(encoding='utf-8')
    a = text.index('## 1. Numbered requirements'); b = text.index('## 2. Contradictions')
    rows = re.findall(r'^\| *([A-Z]+-\d+[a-z]?) *\| *(.*?) *\| *(REQ[^|]*?) *\|$', text[a:b], re.M)
    assert len(rows) == 221, len(rows)
    return {i: (s, l) for i, s, l in rows}, [i for i, _, _ in rows]


def old_requirements():
    return subprocess.run(['git', 'show', OLD_COMMIT + ':REQUIREMENTS.md'], capture_output=True, text=True,
                          check=True).stdout.split('\n')


def requirements_sha256():
    return hashlib.sha256(REQ.read_bytes()).hexdigest()


def stamp(path):
    """Records in the reading the exact REQUIREMENTS.md it follows, once every other check passes."""
    d = json.loads(pathlib.Path(path).read_text(encoding='utf-8'))
    d['requirements_sha256'] = requirements_sha256()
    text = json.dumps(d, indent=1, ensure_ascii=False) + '\n'
    before = pathlib.Path(path).read_text(encoding='utf-8')
    pathlib.Path(path).write_text(text, encoding='utf-8')
    if check(path)[2]:
        pathlib.Path(path).write_text(before, encoding='utf-8')
        raise SystemExit('not stamped: the reading has errors')
    print('stamped', d['requirements_sha256'][:12])


def find(quote, lines):
    """Numbers (from 1) of the lines that contain the quote."""
    return [n for n, l in enumerate(lines, 1) if quote in l]


def load(path):
    d = json.loads(pathlib.Path(path).read_text(encoding='utf-8'))
    d.setdefault('withdrawn', []); d.setdefault('not_requirements', [])
    return d


def check(path, quiet=False):
    d = load(path)
    cur = REQ.read_text(encoding='utf-8').split('\n')
    old_lines = old_requirements()
    old, _ = old_rows()
    errors, cover = [], {n: [] for n in range(1, len(cur) + 1)}
    seen, row_lines = set(), {}
    for r in d['rows']:
        i = r.get('id', '?')
        if not ID.match(i): errors.append(f'{i}: not a valid number'); continue
        if i in seen: errors.append(f'{i}: appears twice')
        seen.add(i)
        st, text, note = r.get('status'), r.get('text', '').strip(), r.get('note', '').strip()
        if st not in STATUSES: errors.append(f'{i}: status {st!r} is not one of {STATUSES}')
        if not text: errors.append(f'{i}: no text')
        if '|' in text or '\n' in text: errors.append(f'{i}: the text contains "|" or a line break')
        if not r.get('quotes'): errors.append(f'{i}: no quote')
        if st == 'new' and i in old: errors.append(f'{i}: status "new" but the number exists in the reading of 2026-12-02')
        if st in ('same', 'reworded', 'corrected', 'changed') and i not in old:
            errors.append(f'{i}: status {st!r} but the number is not in the reading of 2026-12-02')
        if st == 'same' and i in old and text != old[i][0]:
            errors.append(f'{i}: status "same" but the text differs from the text of 2026-12-02')
        if st in ('reworded', 'corrected', 'changed', 'new') and not note: errors.append(f'{i}: status {st!r} needs a note')
        if st in ('changed', 'corrected') and i in old and text == old[i][0]:
            errors.append(f'{i}: status {st!r} but the text is the text of 2026-12-02')
        ls = []
        for q in r.get('quotes', []):
            hit = find(q, cur)
            if len(hit) != 1:
                errors.append(f'{i}: quote found in {len(hit)} lines of REQUIREMENTS.md (must be 1): {q[:70]!r}')
                continue
            n = hit[0]; ls.append(n)
            s = cur[n - 1].index(q); cover[n].append((s, s + len(q)))
            if st == 'same' and not find(q, old_lines):
                errors.append(f'{i}: status "same" but this quote is not in REQUIREMENTS.md of 2026-12-02: {q[:70]!r}')
        row_lines[i] = sorted(set(ls))
    for w in d['withdrawn']:
        i = w.get('id', '?')
        if i not in old: errors.append(f'{i}: withdrawn but not in the reading of 2026-12-02')
        if i in seen: errors.append(f'{i}: both a row and withdrawn')
        if not w.get('reason', '').strip(): errors.append(f'{i}: withdrawn without a reason')
        seen.add(i)
    for i in old:
        if i not in seen: errors.append(f'{i}: a number of 2026-12-02 that is neither a row nor withdrawn')
    for x in d['not_requirements']:
        q = x.get('quote', ''); hit = find(q, cur)
        if len(hit) != 1 or not x.get('reason', '').strip():
            errors.append(f'not_requirements: quote found in {len(hit)} lines, or no reason: {q[:70]!r}'); continue
        s = cur[hit[0] - 1].index(q); cover[hit[0]].append((s, s + len(q)))
    # every piece of every line is behind a row, or declared not to be a requirement
    gaps = []
    for n, line in enumerate(cur, 1):
        if not line.strip() or line.lstrip().startswith('#'): continue
        mask = [False] * len(line)
        for s, e in cover[n]:
            for k in range(s, e): mask[k] = True
        k = 0
        while k < len(line):
            if mask[k]: k += 1; continue
            e = k
            while e < len(line) and not mask[e]: e += 1
            piece = re.sub(r'^[\s\-\*\d\.\,;:()]+|[\s\.\,;:()\*]+$', '', line[k:e])
            if len(piece) >= MIN_SPAN: gaps.append((n, piece))
            k = e
    for n, piece in gaps: errors.append(f'line {n}: not behind any row: {piece[:110]!r}')
    # The checks above let a short addition through (a piece under MIN_SPAN characters, a heading).
    # So the reading also records the exact file it read: any change of REQUIREMENTS.md, however
    # small, fails here until someone has read the change, corrected the rows and run "stamp".
    if d.get('requirements_sha256') != requirements_sha256():
        errors.append('REQUIREMENTS.md is not the file this reading was made from: read its diff, correct '
                      'the rows and their quotes, then run "reading.py stamp"')
    if not quiet:
        counts = {s: sum(1 for r in d['rows'] if r.get('status') == s) for s in STATUSES}
        print(f'{path}: {len(d["rows"])} rows {counts}, {len(d["withdrawn"])} withdrawn, '
              f'{len(d["not_requirements"])} pieces declared not requirements')
        for e in errors: print('  ERROR', e)
        print('  result:', 'FAIL, %d errors' % len(errors) if errors else 'OK')
    return d, row_lines, errors


def compare(pa, pb):
    da, la, _ = check(pa, quiet=True); db, lb, _ = check(pb, quiet=True)
    ra = {r['id']: r for r in da['rows']}; rb = {r['id']: r for r in db['rows']}
    old, _ = old_rows()
    out = []
    for i in sorted(set(ra) | set(rb), key=sort_key):
        if i in old:
            if i not in ra or i not in rb:
                wa = i in {w['id'] for w in da['withdrawn']}; wb = i in {w['id'] for w in db['withdrawn']}
                out.append(f'{i}: row in {"A" if i in ra else "B"} only (withdrawn in A: {wa}, in B: {wb})'); continue
            a, b = ra[i], rb[i]
            if a['status'] != b['status']: out.append(f'{i}: status A={a["status"]} B={b["status"]}')
            elif a['status'] != 'same' and a['text'] != b['text']:
                out.append(f'{i}: text differs\n      A: {a["text"]}\n      B: {b["text"]}')
            if la.get(i) != lb.get(i): out.append(f'{i}: lines A={la.get(i)} B={lb.get(i)}')
    # new rows: the numbers may differ between the two readers, so compare by line
    cur_n = len(REQ.read_text(encoding='utf-8').split('\n'))
    for n in range(1, cur_n + 1):
        na = [r for r in da['rows'] if r['status'] == 'new' and n in la.get(r['id'], [])]
        nb = [r for r in db['rows'] if r['status'] == 'new' and n in lb.get(r['id'], [])]
        if na or nb:
            out.append(f'line {n}: new rows A={len(na)} B={len(nb)}')
            for r in na: out.append(f'      A {r["id"]}: {r["text"]}')
            for r in nb: out.append(f'      B {r["id"]}: {r["text"]}')
    wa = {w['id'] for w in da['withdrawn']}; wb = {w['id'] for w in db['withdrawn']}
    if wa != wb: out.append(f'withdrawn: only in A {sorted(wa - wb)}, only in B {sorted(wb - wa)}')
    print('\n'.join(out) if out else 'no difference')


def sort_key(i):
    p, n, s = re.match(r'([A-Z]+)-(\d+)([a-z]?)', i).groups()
    return ([x for x, _ in SECTIONS].index(p), int(n), s)


def spans(ns):
    out, k = [], 0
    while k < len(ns):
        e = k
        while e + 1 < len(ns) and ns[e + 1] == ns[e] + 1: e += 1
        out.append(f'L{ns[k]}' if e == k else f'L{ns[k]}-{ns[e]}'); k = e + 1
    return 'REQ ' + ', '.join(out)


def render(path, out):
    d, row_lines, errors = check(path)
    if errors: raise SystemExit('not rendered: the reading has errors')
    counts = {s: sum(1 for r in d['rows'] if r['status'] == s) for s in STATUSES}
    head = requirements_sha256()[:12]
    L = ['# Requirements reading for step 7', '',
         f'Generated by `tools/requirements-reading/reading.py render` from [{pathlib.Path(path).name}]({pathlib.Path(path).name}). Do not edit by hand: change the JSON file and render again.', '',
         f'REQUIREMENTS.md read line by line; the file read has the SHA-256 `{head}…`. It replaces, for step 7, section 1 of [the reading of 2026-12-02](../step-5/research/requirements-trace.md), which stays as the record the plan cites. A number of 2026-12-02 is kept for as long as its requirement exists, since the plan names requirements by number.', '',
         f'{len(d["rows"])} requirements: {counts["same"]} unchanged since 2026-12-02, {counts["reworded"]} reworded, {counts["corrected"]} corrected (the sentence did not change, the row did), {counts["changed"]} changed, {counts["new"]} new. {len(d["withdrawn"])} numbers withdrawn.', '',
         'The script checks that every quote behind a row is in REQUIREMENTS.md, word for word, and that every piece of every line is behind a row. When REQUIREMENTS.md changes, the check fails until this reading follows. "REQ L" is the line of REQUIREMENTS.md, computed from the quotes.', '']
    for p, title in SECTIONS:
        rows = [r for r in d['rows'] if r['id'].startswith(p + '-')]
        if not rows: continue
        rows.sort(key=lambda r: (row_lines[r['id']][0], sort_key(r['id'])))
        L += [f'## {title} ({p})', '', '| ID | Requirement | Lines | Since 2026-12-02 |', '|---|---|---|---|']
        for r in rows:
            since = r['status'] if r['status'] == 'same' else f'{r["status"]}: {r["note"].replace("|", "/")}'
            L.append(f'| {r["id"]} | {r["text"]} | {spans(row_lines[r["id"]])} | {since} |')
        L.append('')
    if d['withdrawn']:
        L += ['## Withdrawn numbers', '', 'Not used again.', '', '| ID | Text of 2026-12-02 | Why |', '|---|---|---|']
        old, _ = old_rows()
        for w in sorted(d['withdrawn'], key=lambda w: sort_key(w['id'])):
            L.append(f'| {w["id"]} | {old[w["id"]][0]} | {w["reason"].replace("|", "/")} |')
        L.append('')
    pathlib.Path(out).write_text('\n'.join(L), encoding='utf-8')
    print('rendered', out)


if __name__ == '__main__':
    cmd = sys.argv[1:2]
    if cmd == ['check'] and len(sys.argv) == 3: sys.exit(1 if check(sys.argv[2])[2] else 0)
    elif cmd == ['compare'] and len(sys.argv) == 4: compare(sys.argv[2], sys.argv[3])
    elif cmd == ['render'] and len(sys.argv) == 4: render(sys.argv[2], sys.argv[3])
    elif cmd == ['stamp'] and len(sys.argv) == 3: stamp(sys.argv[2])
    else: raise SystemExit(__doc__)
