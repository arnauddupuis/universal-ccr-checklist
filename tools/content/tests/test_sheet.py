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

"""Tests of tools/content/sheet.py. Run from the repository root:

  python3 -I -m unittest discover -s tools/content/tests

Every sheet and transcription of the fixtures folder is invented and says so: no text, number or rule
in them is about diving, and none is a shipped value. Where a fixture needs a sentence of REQUIREMENTS.md
or of docs/step-3/evidence/claims.json, it quotes a real one, because the script checks the quote
against the real file. The general questions of the tests are fixtures/sample-questions.md, never the
real docs/step-7/questions-for-arnaud.md.

The three samples (one per kind of sheet) and the sealable one pass every check.

TestParts holds one case per part of every numbered check (the keys of sheet.PARTS): a sample changed a
little, and the exact set of (check, part) that fails. test_every_part_has_a_case fails when a part of
the script has no case. Each case is tagged with the decision (A to P of the second round), the finding
(M1 to M4, S1 to S5, N1 to N8 of the review, T<n> of the trial report) or "S1" (a part that the first
review found untested) that asks for it.
"""
import datetime, hashlib, importlib.util, io, os, pathlib, re, shutil, subprocess, sys, tempfile, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
FIX = HERE / 'fixtures'
SCRIPT = pathlib.Path(os.environ.get('SHEET_UNDER_TEST', ROOT / 'tools/content/sheet.py'))
_spec = importlib.util.spec_from_file_location('sheet', SCRIPT)
sheet = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sheet)

UNIT, CT, AT, SEALABLE = 'sample-unit.md', 'cell-types.md', 'app-texts.md', 'sample-sealable.md'
ALL = (UNIT, CT, AT, SEALABLE)
QUESTIONS = FIX / 'sample-questions.md'
DATE, WORDS = '2026-12-05', 'sample words of a validation, invented for the tests'
TODAY = '2026-12-31'   # the "today" given to seal in the tests, so that they do not depend on the clock


def tree_hash(folder):
    h = hashlib.sha256()
    for p in sorted(pathlib.Path(folder).rglob('*')):
        if p.is_file(): h.update(str(p.relative_to(folder)).encode() + p.read_bytes())
    return h.hexdigest()


def edit(path, changes):
    text = path.read_text(encoding='utf-8')
    for change in changes:
        a, b = change[0], change[1]
        every = len(change) > 2
        n = text.count(a)
        assert n == 1 or (every and n > 0), f'{a!r} found {n} times in {path.name}'
        text = text.replace(a, b)
    path.write_text(text, encoding='utf-8')


class Copy:
    """A temporary folder that holds a copy of the fixture sheets, as docs/content/ holds the real ones."""
    def __init__(self, files=ALL):
        self.dir = tempfile.TemporaryDirectory()
        self.path = pathlib.Path(self.dir.name)
        for f in files: shutil.copy(FIX / f, self.path / f)

    def __enter__(self): return self
    def __exit__(self, *a): self.dir.cleanup()

    def check(self, name):
        return sheet.Sheet(self.path / name, ROOT, QUESTIONS).check()

    def seal(self, name, date=DATE, words=WORDS, today=TODAY):
        out = io.StringIO()
        code = sheet.seal(self.path / name, date, words, root=ROOT, out=out, questions=QUESTIONS, today=today)
        return code, out.getvalue()


def failed(name, *changes, files=ALL, raw=None, others=None):
    with Copy(files) as c:
        if raw: (c.path / name).write_bytes(raw(c.path.joinpath(name).read_bytes()))
        if changes: edit(c.path / name, changes)
        for f, ch in (others or {}).items(): edit(c.path / f, ch)
        s = c.check(name)
        return {f[0] for f in s.failures}, s


def parts_of(s):
    return {(f[0], f[4]) for f in s.failures}


class TestSamples(unittest.TestCase):
    def test_the_three_samples_and_the_sealable_one_pass_every_check(self):
        for name in ALL:
            with self.subTest(name):
                got, s = failed(name)
                self.assertEqual(got, set(), s.failures)
                self.assertFalse([n for n in s.notes if n[0] == 'not checked'], s.notes)

    def test_check_on_the_fixtures_in_place_exits_0_and_writes_nothing(self):
        before = tree_hash(FIX)
        for name in ALL:
            r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'check', f'tools/content/tests/fixtures/{name}'],
                               cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertEqual(tree_hash(FIX), before)

    def test_check_prints_file_line_number_part_block_and_exits_1(self):
        with Copy() as c:
            edit(c.path / UNIT, [('- Text: "Sample step one"\n', '- Text: "Sample step uno"\n')])
            r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'check', str(c.path / UNIT)],
                               cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(r.returncode, 1)
        self.assertRegex(r.stdout, r'sample-unit\.md:\d+: check 13\.text \[R6\]: ')

    def test_the_sample_uses_the_claims_evidence_and_prints_what_it_found(self):
        got, s = failed(UNIT)
        self.assertTrue(any(n[0] == 'info' and n[1] == 12 and 'kiss-manual-r5' in n[4] for n in s.notes), s.notes)

    def test_a_printed_limit_line_of_a_column_counts_for_check_21(self):
        # The item SAMPLE S1.2 prints one limit; the Column C3 holds a Printed limit line for it too.
        got, s = failed(UNIT, ('- Label V2: "Sample label"\n  - Origin: PROPOSED\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n',
                               '- Label V2: "Sample label"\n  - Origin: PROPOSED\n'))
        self.assertEqual(got, set(), s.failures)

    def test_other_forms_of_list_keys_pass_too(self):
        for changes in ([('- Shown after: L1\n  - Origin: PROPOSED\n', '- Shown after: ? (Q7)\n')],
                        [('- Shown after: L1\n', '- Shown after: L1, L3\n')],
                        [('- Title: ? (Q12)\n- Kind: checklist\n', '- Title: ? (Q12)\n- Kind: ? (Q12)\n')]):
            with self.subTest(changes):
                got, s = failed(UNIT, *changes)
                self.assertEqual(got, set(), s.failures)

    def test_forms_that_a_key_can_hold_only_once_per_sheet_pass_too(self):
        got, s = failed(UNIT, ('- Cells allowed: 7, 11\n  - Origin: PROPOSED\n- Cells by default: 7\n  - Origin: ANSWER Q1\n',
                               '- Cells allowed: ? (Q1)\n- Cells by default: ? (Q1)\n'))
        self.assertEqual(got, set(), s.failures)


# ---------------------------------------------------------------- one case per part
# (tag, file, changes of that file, {other file: changes}, expected set of (check, part)).
R7_RULES = ('- Rule: info when V2 below V3\n  - Origin: PROPOSED\n- Rule: ? (Q2) when V2 ? (Q2) V3\n  - Origin: PROPOSED\n'
            '- Rule: warning when V2 more than 7 V from V3\n  - Origin: PROPOSED\n- Rule: critical when V2 7 V or more from V3\n  - Origin: PROPOSED\n')
V4_GROUP = ('- Value V4: choice, none, ? (Q2)\n  - Origin: PROPOSED\n- Label V4: ? (Q2)\n- Option V4.a: "Sample option a"\n'
            '  - Origin: PROPOSED\n  - Origin: ANSWER SAMPLE "Sample answer words"\n- Option V4.b: ? (Q2)\n- Limit V4: ? (Q2)\n')
B1 = '### Battery B1\n- Name: "Sample battery"\n  - Origin: PROPOSED\n- Arnaud:\n\n'
R24_END = '- Source: new\n- Why: invented for the tests\n  - Origin: PROPOSED\n- Arnaud:\n\n## Source items that are not a row'
R15 = ('- Kind: note\n- Parent: R14\n- Text: "Sample quoted sentence of the other document."\n- Source: as printed, M2\n'
       '- Why: shown with the step above, invented for the tests\n  - Origin: PRINTED M2\n')
SMALL_SOURCE = ('### Source SMALL\n- Document: "Small Sample Form For The Sheet Tests"\n  - Origin: PRINTED SMALL other "Small Sample Form For The Sheet Tests"\n'
                '- Revision: none printed\n- File: tools/content/tests/fixtures/sample-document.txt\n'
                '- Transcription: tools/content/tests/fixtures/sample-transcription-small.md\n- Arnaud: ok (2026-12-05)\n\n')
# The printed limit of the column C1, which shows a part of the worksheet definition (decision D47 (9)).
C1_PRINTED = '- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: none\n  - Origin: PROPOSED\n- Arnaud:\n\n### Column C2'
NONE_A = '- Printed limit: OTHER S1.2 "Sample A"\n- Limit: none\n  - Origin: PROPOSED\n'

CASES = [
    # 1, 2: the file and its lines
    ('S1', UNIT, 'raw-utf8', None, {(1, 'utf8')}),
    ('S1', UNIT, 'raw-bom', None, {(1, 'bom')}),
    ('S1', UNIT, 'raw-cr', None, {(1, 'cr')}),
    ('S1', UNIT, [('- Format: 3\n', '- Format:\t3\n')], None, {(1, 'tab')}),
    ('S1', UNIT, [('- Format: 3\n', '- Format: 3 \n')], None, {(1, 'trailing-space')}),
    ('S1', UNIT, 'raw-lf', None, {(1, 'final-lf')}),
    ('S1', UNIT, [('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c\nSome prose.\n')], None, {(2, 'line')}),
    ('S1', UNIT, [('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c\n\n  - Origin: PROPOSED\n')], None, {(2, 'sub-line')}),
    # 3: blocks and keys
    ('S1', UNIT, [('\n## Sources\n', '\n## Notes\n\n## Sources\n')], None, {(3, 'heading')}),
    ('S1', UNIT, [('\n## Sources\n', '\n## Notes\n- Note: sample\n\n## Sources\n')], None, {(3, 'heading'), (3, 'orphan')}),
    ('S1', AT, [('## Texts\n', '## Questions for Arnaud\n\n## Texts\n'), ('\n## Questions for Arnaud\n\n### Q1', '\n### Q1')], None, {(3, 'parts'), (3, 'outside-part')}),
    ('S1', UNIT, [(B1, ''), ('### Section S4\n', B1 + '### Section S4\n')], None, {(3, 'outside-part')}),
    ('S1', UNIT, [('### Quote M1\n- From: OTHER\n- Page: sample page, invented for the tests\n- Text: "MSL 72.161 Jetsam/Orca Spirit manual R.5"\n- Evidence: claims sidewinder\n\n', ''),
                  ('### Source OTHER\n', '### Quote M1\n- From: OTHER\n- Page: sample page, invented for the tests\n- Text: "MSL 72.161 Jetsam/Orca Spirit manual R.5"\n- Evidence: claims sidewinder\n\n### Source OTHER\n')],
     None, {(3, 'quote-order')}),
    ('S1', UNIT, [(B1, ''), ('### Option O2\n', B1 + '### Option O2\n')], None, {(3, 'option-order')}),
    ('S1', UNIT, [('## Sources\n', '## Sources\n- Note: sample\n')], None, {(3, 'unknown-key')}),
    ('S1', AT, [('- Shown: a sample place, invented for the tests\n- Arnaud: ok (2026-12-05)\n',
                 '- Shown: a sample place, invented for the tests\n- Colour: blue\n- Arnaud: ok (2026-12-05)\n')], None, {(3, 'unknown-key')}),
    ('S1', AT, [('- Placeholder {limit}: a sample value, invented for the tests\n',
                 '- Placeholder {limit}: a sample value, invented for the tests\n- Placeholder: sample\n')], None, {(3, 'key-ident')}),
    ('S1', UNIT, [('- Text: "Sample step one"\n- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n',
                   '- Text: "Sample step one"\n- Source: as printed, SAMPLE S1.1\n- Value: none\n- Step: mandatory\n')], None, {(3, 'order')}),
    ('S1', UNIT, [('### Section S1\n- Title: none\n', '### Section S1\n- Title: none\n- Title: none\n')], None, {(3, 'repeated')}),
    ('S1', UNIT, [('- Kept: ? (Q8)\n', '')], None, {(3, 'required')}),
    ('S1', UNIT, [('- Kind: step\n- Text: "Sample step seven"\n', '- Kind: step\n  - Origin: PROPOSED\n- Text: "Sample step seven"\n')], None, {(3, 'sub-line')}),
    ('S1', UNIT, [('  - Hardware: O1\n  - Origin: ANSWER A26 b\n', '  - Origin: ANSWER A26 b\n  - Hardware: O1\n')], None, {(3, 'sub-order')}),
    ('K', UNIT, [('- Label V6: "Sample date"\n  - Origin: PROPOSED\n- Limit V6: none\n', '- Limit V6: none\n- Label V6: "Sample date"\n  - Origin: PROPOSED\n')],
     None, {(3, 'label-after-value')}),
    ('K', UNIT, [('- Option V4.b: ? (Q2)\n- Limit V4: ? (Q2)\n', '- Limit V4: ? (Q2)\n- Option V4.b: ? (Q2)\n')], None, {(3, 'option-after-label')}),
    ('K', UNIT, [('- Label V3: none\n- Limit V3: none\n  - Origin: PROPOSED\n', '- Label V3: none\n'),
                 ('- Origin: PROPOSED\n- Value V3: battery B1', '- Origin: PROPOSED\n- Limit V3: none\n  - Origin: PROPOSED\n- Value V3: battery B1')],
     None, {(3, 'limit-in-group')}),
    ('K', UNIT, [(V4_GROUP + R7_RULES, R7_RULES + V4_GROUP)], None, {(3, 'value-after-trailing'), (3, 'limit-in-group')}),
    ('S1', UNIT, [('- Shown after: L1\n  - Origin: PROPOSED\n', '')], None, {(3, 'shown-after')}),
    ('S1', UNIT, [('- Printed: OTHER S1.3 "Sample reminder three"\n', '')], None, {(3, 'n-printed')}),
    ('S1', CT, [('- Holds: number, mV, required\n- Arnaud:\n\n### Part WP2', '- Arnaud:\n\n### Part WP2')], None, {(3, 'holds')}),
    ('T7', CT, [('- Value: 43\n  - Origin: PROPOSED\n', '- Value: 43\n  - Origin: PROPOSED\n- Kind: maximum\n  - Origin: PROPOSED\n')], None, {(3, 'grule-kind')}),
    ('T7', CT, [('- Kind: maximum\n  - Origin: PROPOSED\n- Default for: negative check', '- Default for: negative check')], None, {(3, 'grule-kind')}),
    ('T13', UNIT, [('- Definition: WD1\n', '- Definition: WD1\n- Rule: info when C1 below C2\n  - Origin: PROPOSED\n')], None, {(3, 'rule-printed-table')}),
    ('T13', UNIT, [('- Definition: WD1\n', '- Definition: WD1\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n')], None,
     {(3, 'rule-printed-table'), (21, 'decision-line')}),
    ('S1', AT, [('- Placeholder {limit}: a sample value, invented for the tests\n', '')], None, {(3, 'placeholder-missing')}),
    ('S1', AT, [('- Placeholder {limit}: a sample value, invented for the tests\n',
                 '- Placeholder {limit}: a sample value, invented for the tests\n- Placeholder {other}: sample\n')], None, {(3, 'placeholder-extra')}),
    # 4: grammar
    ('S1', UNIT, [('- Version: 2\n', '- Version: two\n')], None, {(4, 'grammar')}),
    ('J14', UNIT, [('- Limit V7: critical when below 41 mV\n', '- Limit V7: critical when below 41.0 mV\n')], None, {(4, 'grammar')}),
    ('S1', UNIT, [('- Label V2: "Sample label"\n', '- Label V2: "Sample label" and more\n')], None, {(4, 'after-quote')}),
    ('B', UNIT, [('- Label V2: "Sample label"\n', '- Label V2: ""\n')], None, {(4, 'empty-quote')}),
    ('B', UNIT, [('- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: info', '- Printed limit: SAMPLE S1.2 ""\n- Limit: info')],
     None, {(4, 'empty-quote')}),
    ('J1', UNIT, [('- Label V2: "Sample label"\n', '- Label V2: "…"\n')], None, {(4, 'ellipsis')}),
    ('A', UNIT, [('- Label V8: ? (Q4)\n', '- Label V8: ?\n')], None, {(4, 'question-mark')}),
    ('S1', UNIT, [('- Value V1: text, none, optional\n  - Origin: PRINTED SAMPLE header "Sample extra:"\n',
                   '- Value V1: text, none, optional\n  - Origin: ASKED\n')], None, {(4, 'origin-grammar')}),
    ('S1', UNIT, [('  - Quote: PRINTED SAMPLE S1.2 "(sample bound 7)"\n', '  - Quote: PROPOSED\n')], None, {(4, 'quote-proposed')}),
    ('S1', UNIT, [('  - Hardware: O1\n  - Origin: ANSWER A26 b\n', '  - Hardware: sometimes\n  - Origin: ANSWER A26 b\n')], None, {(4, 'hardware-sub')}),
    ('J7', UNIT, [('  - Origin: PRINTED SAMPLE S1.4 "Sample piece one."\n', '  - Origin: PRINTED SAMPLE S1.4 part "Sample piece one."\n')],
     None, {(4, 'part-only-citing')}),
    ('F', UNIT, [('- Limit V2: warning when above 7 bar\n', '- Limit V2: warning when more than 7 bar from 11 mV\n')], None, {(4, 'tolerance-units')}),
    ('S1', CT, [('- Limit: info when below 7 mV\n', '- Limit: info when below 7 %\n')], None, {(4, 'level-unit')}),
    ('J4', CT, [('- Limit: WP4\n', '- Limit: critical when below 41 %\n  - Origin: PROPOSED\n')], None, {(4, 'level-linearity')}),
    ('J4', CT, [('- Limit: info when below 7 mV\n  - Origin: PROPOSED\n', '- Limit: WP4\n')], None, {(4, 'level-linearity')}),
    ('S1', UNIT, [('O2 B1 W3', 'B1 O2 W3')], None, {(4, 'last-numbers')}),
    ('J7', UNIT, [('- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n- Hardware: always\n- Arnaud: ok (chat, 2026-12-05)\n',
                   '- Step: mandatory\n- Value: none\n- Printed limit: SAMPLE S1.1 part "Sample step one"\n- Limit: none\n  - Origin: PROPOSED\n'
                   '- Duration: none\n- Hardware: always\n- Arnaud: ok (chat, 2026-12-05)\n')], None, {(4, 'part-only-citing')}),
    ('G', UNIT, [('- Shown: 1 decimals, rounded\n  - Origin: PROPOSED\n', '- Shown: 1 decimals, rounded\n  - Origin: PROPOSED\n- Limit: none\n  - Origin: PROPOSED\n')],
     None, {(4, 'grammar')}),
    ('G', UNIT, [('- Limit: info when below 7 mV\n  - Origin: PROPOSED\n', '- Limit: none\n  - Origin: PROPOSED\n')], None, set()),
    # 5
    ('S1', UNIT, [('- Sheet: unit\n', '- Sheet: cell types\n')], None, {(5, 'sheet')}),
    ('S1', CT, [('- Format: 3\n', '- Format: 4\n')], None, {(5, 'format')}),
    # D47 (1): version 3 only; a sheet of version 2 is refused, whatever it writes.
    ('D47', UNIT, [('- Format: 3\n', '- Format: 2\n')], None, {(5, 'format')}),
    ('L', CT, [('- Version: 1\n', '')], None, {(5, 'version')}),
    ('L', UNIT, [('- Format: 3\n', '- Format: 3\n- Version: 1\n')], None, {(5, 'version')}),
    # 6, 7, 8, 9: identifiers
    ('S1', UNIT, [('#### R24\n', '#### R22\n'), ('- Removed: R23, V9, V4.c\n', '- Removed: R23, R24, V9, V4.c\n')], None, {(6, 'block')}),
    ('S1', UNIT, [('- Value V1: text', '- Value V7: text'), ('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c, V1\n'),
                  ('with the extra {V1}"', 'with the extra {V7}"')], None, {(6, 'value')}),
    ('S1', SEALABLE, [(SMALL_SOURCE, SMALL_SOURCE + SMALL_SOURCE)], None, {(6, 'source-key')}),
    ('S1', UNIT, [('OTHER', 'OT', 'every')], None, {(6, 'key-form')}),
    ('O', UNIT, [('OTHER', 'GENERAL', 'every')], None, {(6, 'key-form')}),
    ('S1', AT, [('- Removed: TX4\n', '- Removed: TX3, TX4\n')], None, {(7, 'used-and-removed')}),
    ('S1', UNIT, [('R25 V13', 'R26 V13')], None, {(7, 'not-every-number')}),
    ('S1', UNIT, [('V9, V4.c\n', 'V9, V4.b\n')], None, {(7, 'option-used-and-removed')}),
    ('S1', UNIT, [('V9, V4.c\n', 'V9, V4.d\n')], None, {(7, 'option-letters')}),
    ('S1', UNIT, [('battery B1, V', 'battery B9, V')], None, {(8, 'battery')}),
    ('S1', UNIT, [('- Limit V3: none\n  - Origin: PROPOSED\n', '- Limit V3: none\n  - Origin: PROPOSED\n- Limit V9: none\n')],
     None, {(8, 'value'), (3, 'limit-in-group')}),
    ('S1', UNIT, [('- From: OTHER\n- Page: sample page two', '- From: NOPE\n- Page: sample page two')], None, {(8, 'from')}),
    ('S1', CT, [('- Cell type: CT1\n', '- Cell type: CT7\n')], None, {(8, 'cell-type')}),
    ('S1', CT, [('- Formula: WP1 divided by 7\n', '- Formula: WP9 divided by 7\n')], None, {(8, 'formula')}),
    ('J4', CT, [('- Limit: WP4\n', '- Limit: WP1\n')], None, {(8, 'level-part')}),
    ('S1', UNIT, [('- Shows: TX2, TX1\n', '- Shows: TX2, TX9\n')], None, {(9, 'missing')}),
    # 10 to 18: sources and texts
    ('E', SEALABLE, [('- Transcription: tools/content/tests/fixtures/sample-transcription-small.md\n', '')], None,
     {(10, 'transcription-missing'), (11, 'no-transcription'), (17, 'printed')}),
    ('S1', SEALABLE, [('sample-transcription-small.md', 'no-such-transcription.md')], None, {(10, 'transcription-file'), (11, 'resolve'), (17, 'printed')}),
    ('S1', SEALABLE, [('fixtures/sample-document.txt', 'fixtures/no-such-document.txt')], None, {(10, 'file')}),
    ('S1', SEALABLE, [('- File: tools/content/tests/fixtures/sample-document.txt\n',
                       '- File: tools/content/tests/fixtures/sample-document.txt\n- Address: https://example.invalid/sample\n')], None, {(10, 'file-and-address')}),
    ('S1', SEALABLE, [('- File: tools/content/tests/fixtures/sample-document.txt\n', '')], None, {(10, 'no-file')}),
    ('S1', UNIT, [('0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
                   '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcde')], None, {(10, 'sha')}),
    ('S1', UNIT, [('- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: info when below 7 mV\n',
                   '- Printed limit: SAMPLE S1.2 "(sample bound 9)"\n- Limit: info when below 7 mV\n')], None, {(11, 'resolve')}),
    ('T9', UNIT, [('- Title: "Sample Second Part"\n  - Origin: PRINTED SAMPLE section "Sample Second Part"\n',
                   '- Title: "Sample Second"\n  - Origin: PRINTED SAMPLE section "Sample Second"\n')], None, {(17, 'printed')}),
    ('E', UNIT, [('- Transcription: tools/content/tests/fixtures/sample-transcription-other.md\n', '')], None,
     {(11, 'no-transcription'), (12, 'transcription')}),
    ('S1', UNIT, [('Jetsam/Orca Spirit manual R.5', 'Jetsam/Orca Spirit manual R.6', 'every')], None, {(12, 'claims')}),
    ('S1', UNIT, [('Sample quoted sentence of the other document.', 'Sample quoted sentence of no document.', 'every'),
                  ('  - Origin: PRINTED M2\n', '  - Origin: PROPOSED\n')], None, {(12, 'transcription')}),
    ('S1', UNIT, [('- Text: "Sample step one"\n', '- Text: "Sample step uno"\n')], None, {(13, 'text')}),
    ('S1', UNIT, [('reads {V2} units.', 'reads {V2}{V2} units.')], None, {(13, 'blanks')}),
    ('S1', UNIT, [('reads {V2} units.', 'reads {V2} {V2} units.')], None, {(13, 'text')}),
    ('S1', UNIT, [('- Printed: SAMPLE S1.3 "Sample stepp three"\n', '- Printed: SAMPLE S1.5 "Sample step five"\n')], None, {(14, 'address')}),
    ('S1', UNIT, [('- Printed: SAMPLE S1.5 "Sample step five"\n', '- Printed: SAMPLE S1.5 "Sample step 5"\n')], None, {(14, 'text')}),
    ('S1', UNIT, [('- Source: as printed, SAMPLE header "Sample name:"\n',
                   '- Source: as printed, SAMPLE header "Sample name:"\n- Source: new\n- Why: invented for the tests\n  - Origin: PROPOSED\n')],
     None, {(15, 'new-alone')}),
    ('S1', UNIT, [('- Source: as printed, SAMPLE header "Sample name:"\n',
                   '- Source: as printed, SAMPLE header "Sample name:"\n- Source: as printed, SAMPLE header "Sample name:"\n')],
     None, {(15, 'as-printed-once')}),
    ('S1', UNIT, [('- Printed: SAMPLE S1.3 "Sample stepp three"\n', '')], None, {(15, 'printed-follows')}),
    ('T20', UNIT, [('- Source: merged, SAMPLE S1.5\n- Printed: SAMPLE S1.5 "Sample step five"\n', '- Source: ? (Q5), SAMPLE S1.5\n')],
     None, {(15, 'printed-follows')}),
    ('S1', UNIT, [('- Text: "Sample when:"\n- Source: new\n- Why: invented for the tests\n  - Origin: PROPOSED\n',
                   '- Text: "Sample when:"\n- Source: new\n')], None, {(15, 'why')}),
    ('S1', UNIT, [('  - Origin: ANSWER Q1\n  - Origin: PRINTED SAMPLE S1.1\n', '  - Origin: PRINTED SAMPLE S1.1\n')], None, {(15, 'merged-origin')}),
    ('J11', UNIT, [('- Source: as printed, M2\n', '- Source: changed, M2\n')], None, {(15, 'manual-status')}),
    ('J15', UNIT, [(R15, '- Kind: reminder\n- Text: "Sample quoted sentence of the other document."\n- Source: as printed, M2\n')],
     None, {(15, 'why-kind')}),
    ('S1', UNIT, [('- Label V5: "Sample cells"\n  - Origin: PROPOSED\n', '- Label V5: "Sample cells"\n')], None, {(16, 'no-origin')}),
    ('S1', UNIT, [('- Name: "Sample Unit"\n  - Origin: PROPOSED\n',
                   '- Name: "Sample Unit"\n  - Origin: PRINTED SAMPLE other "Sample Form For The Sheet Tests"\n')], None, {(16, 'not-found')}),
    ('S1', UNIT, [('- Label: "Alpha"\n', '- Label: "Gamma"\n')], None, {(16, 'not-found')}),
    ('J8', UNIT, [('- Label: "Alpha"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n', '- Label: "Alpha"\n  - Origin: PRINTED SAMPLE other "Alpha"\n')],
     None, {(16, 'table-cell')}),
    ('T-S19', UNIT, [('- Label V2: "Sample label"\n  - Origin: PROPOSED\n', '- Label V2: "Sample label"\n  - Origin: PROPOSED\n  - Origin: PRINTED SAMPLE S1.2 "(sample bound 7)"\n')],
     None, {(16, 'changed-reason')}),
    ('S1', UNIT, [('  - Origin: REQ "The name under the icon is "CCR Checklist"."\n- Kind: checklist',
                   '  - Origin: REQ "The name under the icon is "CCR Checklist"!"\n- Kind: checklist')], None, {(17, 'req')}),
    ('B', UNIT, [('  - Origin: REQ "The name under the icon is "CCR Checklist"."\n- Kind: checklist', '  - Origin: REQ "CCR Checklist"\n- Kind: checklist')],
     None, {(17, 'req-short')}),
    ('S1', UNIT, [('  - Origin: ANSWER A26 b\n', '  - Origin: ANSWER A26 q\n')], None, {(17, 'answer-plan')}),
    ('S1', UNIT, [('  - Origin: ANSWER P30\n', '  - Origin: ANSWER P99\n')], None, {(17, 'default-plan')}),
    ('S1', UNIT, [('- Arnaud: Sample answer, invented for the tests.\n', '- Arnaud:\n')], None, {(17, 'answer-q')}),
    ('A', UNIT, [('- Arnaud: Sample answer, invented for the tests.\n', '- Arnaud: ?\n')], None, {(17, 'answer-q')}),
    ('S1', UNIT, [('ANSWER R7 2026-12-04', 'ANSWER R7 2026-12-03')], None, {(17, 'history')}),
    ('S1', UNIT, [('  - Quote: ANSWER SAMPLE "Sample answer words"\n', '  - Quote: ANSWER SAMPLE "Sample reply"\n')], None, {(17, 'answer-key')}),
    ('O', UNIT, [('- Value V3: battery B1, V, optional\n  - Origin: PROPOSED\n', '- Value V3: battery B1, V, optional\n  - Origin: ANSWER GENERAL X2\n')],
     None, {(17, 'general')}),
    ('O', UNIT, [('- Value V3: battery B1, V, optional\n  - Origin: PROPOSED\n', '- Value V3: battery B1, V, optional\n  - Origin: ANSWER GENERAL X7\n')],
     None, {(17, 'general')}),
    ('S1', UNIT, [('  - Quote: PRINTED SAMPLE S1.2 "(sample bound 7)"\n', '  - Quote: PRINTED SAMPLE S1.2 "(sample bound 9)"\n')], None, {(17, 'printed')}),
    ('S1', UNIT, [('  - Origin: MANUAL M1\n', '  - Origin: MANUAL M7\n')], None, {(17, 'manual')}),
    ('S1', CT, [('- Value: 43\n  - Origin: PROPOSED\n', '- Value: 43\n')], None, {(17, 'needed')}),
    ('S1', UNIT, [('- Kept: no\n  - Origin: ANSWER A25\n', '- Kept: no\n  - Origin: PROPOSED\n')], None, {(17, 'kept-no')}),
    ('J1', UNIT, [('- Name: ? (Q10)\n', '- Name: ? (Q10)\n  - Origin: PROPOSED\n')], None, {(17, 'origin-on-qm')}),
    ('S1', UNIT, [('{C2.2} and {V5.2}"', '{C2.2} and {V5.2} {Z}"')], None, {(18, 'form')}),
    ('S1', UNIT, [('{V5.2}', '{V6.2}')], None, {(18, 'value')}),
    ('S1', UNIT, [('reads {V2} units.', 'reads {V2.1} units.')], None, {(18, 'per-cell')}),
    ('J12', UNIT, [('{V5.2}', '{V5}')], None, {(18, 'per-cell-index')}),
    ('S1', UNIT, [('{C1}, {C2.2}', '{C3}, {C2.2}')], None, {(18, 'column')}),
    # 19 to 23: nothing dropped
    ('S1', UNIT, [('- Item: SAMPLE S1.4 part "Sample piece two."\n- Kept: ? (Q8)\n',
                   '- Item: SAMPLE S1.4 part "Sample piece two."\n- Kept: ? (Q8)\n- Arnaud:\n\n### N3\n'
                   '- Item: SAMPLE S1.4\n- Printed: SAMPLE S1.4 "Sample piece one. Sample piece two."\n- Kept: ? (Q8)\n'),
                  ('- About: N1\n', '- About: N1, N3\n'), ('M2 N2\n', 'M2 N3\n')], None, {(19, 'whole-and-piece')}),
    ('S1', UNIT, [('- Kept: no\n  - Origin: ANSWER A25\n- Arnaud:\n',
                   '- Kept: no\n  - Origin: ANSWER A25\n- Arnaud:\n\n### N3\n- Item: SAMPLE S1.7\n- Printed: SAMPLE S1.7 "Sample step seven"\n'
                   '- Kept: no\n  - Origin: ANSWER A25\n- Arnaud:\n'), ('M2 N2\n', 'M2 N3\n')], None, {(19, 'twice')}),
    ('S1', UNIT, [('\n### N2\n- Item: OTHER S1.3\n- Printed: OTHER S1.3 "Sample reminder three"\n- Kept: no\n  - Origin: ANSWER A25\n- Arnaud:\n', ''),
                  ('M2 N2\n', 'M2 N1\n')], None, {(19, 'nowhere')}),
    ('S1', UNIT, [('- Item: SAMPLE S1.4 part "Sample piece two."\n', '- Item: SAMPLE S1.4 part "Sample piece"\n')], None, {(19, 'left')}),
    ('S1', UNIT, [('- Text: "Sample name:"\n- Source: as printed, SAMPLE header "Sample name:"\n',
                   '- Text: "Sample name"\n- Source: as printed, SAMPLE header "Sample name"\n')], None, {(20, 'header')}),
    ('S1', UNIT, [('- Source: as printed, OTHER S1.1 sub "Sample reminder sub"\n', '- Source: new\n- Why: invented for the tests\n  - Origin: PROPOSED\n')],
     None, {(20, 'sub')}),
    ('S1', UNIT, [('- Label V2: "Sample label"\n  - Origin: PROPOSED\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n',
                   '- Label V2: "Sample label"\n  - Origin: PROPOSED\n'),
                  ('- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: info when below 7 mV\n', '- Limit: info when below 7 mV\n'),
                  (C1_PRINTED, '- Arnaud:\n\n### Column C2')],
     None, {(21, 'entry')}),
    ('G', UNIT, [(NONE_A, '- Printed limit: OTHER S1.2 "Sample A"\n')], None, {(21, 'decision-line')}),
    ('G', UNIT, [(NONE_A, '- Printed limit: OTHER S1.2 "Sample A"\n- Limit: none\n')], None, {(21, 'none-origin')}),
    ('S1', UNIT, [('- Printed duration: SAMPLE S1.2 "sample wait 17"\n', '')], None, {(22, 'entry')}),
    ('S1', UNIT, [('- Duration: 11 min, minimum, keep going yes\n  - Origin: PRINTED SAMPLE S1.2 "sample wait 11"\n', '- Duration: none\n')],
     None, {(22, 'none-origin')}),
    ('S1', UNIT, [('- Value: none\n  - Origin: PROPOSED\n', '- Value: none\n')], None, {(23, 'no-value')}),
    # 24 to 35: rows, lists
    ('S1', UNIT, [('- Kind: note\n- Parent: R20\n- Text: "Sample reminder note"\n- Source: new\n- Why: invented for the tests\n  - Origin: PROPOSED\n',
                   '- Kind: worksheet\n- Worksheet: W1\n')], None, {(24, 'reminder-list-kind')}),
    ('S1', UNIT, [('- Kind: note\n- Parent: R20\n- Text: "Sample reminder note"', '- Kind: step\n- Text: "Sample reminder note"')], None, {(24, 'reminder-list-kind')}),
    ('S1', UNIT, [('- Text: "Sample list three note"\n' + R24_END[:-len('- Arnaud:\n\n## Source items that are not a row')],
                   '- Text: "Sample list three note"\n' + R24_END[:-len('- Arnaud:\n\n## Source items that are not a row')] + '- Field: buddy\n'),
                  ('- Kind: note\n- Text: "Sample list three note"', '- Kind: header\n- Text: "Sample list three note"')],
     None, {(24, 'header-place')}),
    ('S1', UNIT, [('- Kind: header\n- Text: "Sample with:"', '- Kind: note\n- Text: "Sample with:"'), ('- Field: buddy\n', '')], None, {(24, 'not-in-section')}),
    ('S1', UNIT, [('- Field: buddy\n- Arnaud:\n\n### Section S1\n- Title: none\n- Arnaud:\n\n#### R6', '- Field: buddy\n- Arnaud:\n\n#### R6'),
                  ('\n#### R5\n', '\n### Section S1\n- Title: none\n- Arnaud:\n\n#### R5\n')], None, {(24, 'header-place')}),
    ('S1', UNIT, [('- Source: as printed, OTHER S1.1\n- Hardware: always\n', '- Source: as printed, OTHER S1.1\n- Step: mandatory\n- Hardware: always\n')],
     None, {(24, 'key-kind')}),
    ('S1', UNIT, [('- Worksheet: W1\n', '')], None, {(24, 'required')}),
    ('S1', UNIT, [('- Text: "Sample list three note"\n', '')], None, {(24, 'required')}),
    ('S1', UNIT, [('- Text: "Sample list three note"\n- Source: new\n', '- Text: "Sample list three note"\n')], None, {(24, 'required')}),
    ('S1', UNIT, [('- Field: diver\n', '')], None, {(24, 'required')}),
    ('J5', UNIT, [('- Kind: sub-step\n- Parent: R20\n', '- Kind: note\n- Parent: R20\n')], None, {(24, 'sub-address-kind')}),
    ('S1', UNIT, [('- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n',
                   '- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n')], None, {(25, 'missing')}),
    ('S1', UNIT, [('- Parent: R8\n- Text: "A. Sample sub one"', '- Parent: R14\n- Text: "A. Sample sub one"')], None, {(26, 'parent')}),
    ('S1', UNIT, [('- Parent: R10\n', '')], None, {(26, 'no-parent')}),
    ('S1', UNIT, [('- Source: as printed, SAMPLE S1.3 sub "A. Sample sub one"\n- Step: none\n', '- Source: as printed, SAMPLE S1.3 sub "A. Sample sub one"\n')],
     None, {(26, 'step-missing')}),
    ('S1', UNIT, [(R24_END, R24_END.replace('- Arnaud:\n\n## Source', '- Arnaud:\n\n#### R26\n- Kind: sub-step\n- Parent: R24\n- Text: "Sample sub of a note"\n'
                                              '- Source: new\n- Why: invented for the tests\n  - Origin: PROPOSED\n- Step: none\n- Arnaud:\n\n## Source')),
                  ('R25 V13', 'R26 V13')], None, {(26, 'step-extra')}),
    ('S1', UNIT, [('- Step: none\n', '- Step: none\n- Value: none\n')], None, {(27, 'tick-key')}),
    ('D', UNIT, [('- Step: none\n', '- Step: none\n- Fills: W2 C3\n')], None, set()),
    ('S1', UNIT, [('- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n- Hardware: always\n- Arnaud:\n\n#### R11',
                   '- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n- Arnaud:\n\n#### R11')], None, {(27, 'like-step')}),
    ('S1', UNIT, [('- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n', '- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n- Value: none\n')],
     None, {(28, 'mix')}),
    ('S1', UNIT, [('  - Origin: PRINTED SAMPLE header "Sample extra:"\n', '  - Origin: PRINTED SAMPLE header "Sample extra:"\n- Label V1: none\n')],
     None, {(28, 'header-label')}),
    ('S1', UNIT, [('- Label V7: none\n', '')], None, {(28, 'label-count')}),
    ('S1', UNIT, [('- Option V4.b: ? (Q2)\n', ''), ('V9, V4.c\n', 'V9, V4.b, V4.c\n')], None, {(28, 'choice-options')}),
    ('S1', UNIT, [('- Label V3: none\n', '- Label V3: none\n- Option V3.a: "Sample letter"\n  - Origin: PROPOSED\n')], None, {(28, 'options-not-choice')}),
    ('S1', UNIT, [('- Value V1: text, none, optional\n', '- Value V1: text, bar, optional\n')], None, {(28, 'unit')}),
    ('S1', UNIT, [('cell millivolts in air, mV, required, per cell', 'cell millivolts in air, mV, required'), ('{V5.2}', '{V5}')], None, {(28, 'mv-per-cell')}),
    ('S1', UNIT, [('- Value V1: text, none, optional\n', '- Value V1: text, none, optional, per cell\n'), ('extra {V1}"', 'extra {V1.1}"')],
     None, {(28, 'never-per-cell')}),
    ('S1', UNIT, [('- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n',
                   '- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n- Label V2: none\n')], None,
     {(28, 'label-other-row'), (3, 'label-after-value')}),
    ('S1', UNIT, [('- Field: diver\n', '- Field: diver\n- Value: none\n')], None, {(28, 'header-value')}),
    ('S1', UNIT, [('- Value V1: text, none, optional\n  - Origin: PRINTED SAMPLE header "Sample extra:"\n', ''),
                  ('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c, V1\n'), (', with the extra {V1}"', '"')], None, {(28, 'header-one-value')}),
    ('S1', UNIT, [('- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n',
                   '- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n- Limit: none\n')],
     None, {(29, 'plain-limit')}),
    ('S1', UNIT, [('- Limit V6: none\n', '')], None, {(29, 'value-limit')}),
    ('G', UNIT, [('- Limit V4: ? (Q2)\n', '- Limit V4: ? (Q2)\n- Limit: none\n')], None, {(29, 'limit-without-id')}),
    ('S1', UNIT, [('- Limit V7: critical when below 41 mV\n  - Origin: PROPOSED\n', '- Limit V7: critical when below 41 mV\n')], None, {(29, 'limit-origin')}),
    ('S1', UNIT, [('  - Origin: PRINTED SAMPLE header "Sample extra:"\n', '  - Origin: PRINTED SAMPLE header "Sample extra:"\n- Limit V1: none\n')],
     None, {(29, 'header')}),
    ('S1', UNIT, [('- Rule: info when V2 below V3\n  - Origin: PROPOSED\n', '- Rule: info when V2 below V3\n')], None, {(30, 'origin')}),
    ('S1', UNIT, [('- Rule: info when V2 below V3\n', '- Rule: info when V2 below V9\n')], None, {(30, 'values')}),
    ('S1', UNIT, [('- Rule: info when V2 below V3\n', '- Rule: info when V5 below V2\n')], None, {(30, 'first-row')}),
    ('S1', UNIT, [('- Rule: warning when C3 at or above C4\n', '- Rule: warning when C3 at or above C1\n')], None, {(30, 'columns')}),
    ('S1', UNIT, [('- Role: negative check\n  - Origin: PROPOSED\n', '- Role: negative check\n')], None, {(31, 'role-origin')}),
    ('S1', UNIT, [('- Step: optional\n  - Origin: ANSWER P30\n', '- Step: optional\n')], None, {(31, 'optional-origin')}),
    ('S1', UNIT, [('11 min, minimum, keep going yes', '11 min, maximum, keep going yes')], None, {(31, 'max-keep-going')}),
    ('S1', UNIT, [('- Duration: 11 min, minimum, keep going yes\n  - Origin: PRINTED SAMPLE S1.2 "sample wait 11"\n',
                   '- Duration: 11 min, minimum, keep going yes\n')], None, {(31, 'duration-origin')}),
    ('S1', UNIT, [('- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n',
                   '- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n'
                   '- Duration: default, keep going no\n  - Origin: PROPOSED\n')], None, {(31, 'default-role')}),
    ('S1', UNIT, [], {CT: [('- Default for: positive check\n', '- Default for: negative check\n')]}, {(31, 'default-rule')}),
    ('J3', UNIT, [('default, keep going no, for negative check', 'default, keep going yes, for negative check')], None, {(31, 'default-keep-going')}),
    ('S1', UNIT, [('no, for positive check\n', 'no\n')], None, {(31, 'for-role')}),
    ('S1', UNIT, [('no, for positive check\n', 'no, for negative check\n')], None, {(31, 'for-role')}),
    ('S1', UNIT, [('no, for positive check\n', 'no, for pre-breathe\n')], None, {(31, 'for-role')}),
    ('S1', UNIT, [('11 min, minimum, keep going yes\n', '11 min, minimum, keep going yes, for pre-breathe\n')], None, {(31, 'single-for')}),
    ('J2', UNIT, [('- Step: optional\n  - Origin: ANSWER P30\n', '- Step: mandatory\n')], None, {(31, 'pre-breathe')}),
    ('S1', UNIT, [('- Hardware: not O1\n- Fills', '- Hardware: not O7\n- Fills')], None, {(32, 'option')}),
    ('S1', UNIT, [('- Fills: W1 C1, C2\n', '- Fills: W9 C1, C2\n')], None, {(33, 'fills-worksheet'), (33, 'unfilled')}),
    ('S1', UNIT, [('- Fills: W1 C1, C2\n', '- Fills: W1 C1, C2, C3\n')], None, {(33, 'fills-column')}),
    ('D', UNIT, [('- Fills: W1 C1, C2\n', '- Fills: W1 C1, C2\n- Fills: W1 C1\n')], None, {(33, 'fills-twice')}),
    ('D', UNIT, [('- Fills: W1 C1, C2\n', '- Fills: W1 C1, C2\n- Fills: W2 C3\n')], None, set()),
    ('S1', UNIT, [('- Fills: W1 C1, C2\n', '- Fills: W1 C2\n'), ('{C1}, {C2.2}', '{C2}, {C2.2}')], None, {(33, 'unfilled')}),
    ('S1', UNIT, [('- Part: WP1\n  - Origin: PROPOSED\n', '- Part: WP1\n  - Origin: PROPOSED\n- Filled: by the diver\n  - Origin: PROPOSED\n')],
     None, {(33, 'part-and-own')}),
    ('S1', UNIT, [('- Part: WP1\n  - Origin: PROPOSED\n', '')], None, {(33, 'part-missing')}),
    ('S1', UNIT, [('- Holds: number, mV, required\n', '')], None, {(33, 'own-missing')}),
    ('S1', UNIT, [('- Formula: C3 divided by 7\n  - Origin: PROPOSED\n', '')], None, {(33, 'formula')}),
    ('S1', UNIT, [('- Worksheet: W1\n', '- Worksheet: W9\n')], None, {(33, 'worksheet-row')}),
    ('J13', UNIT, [('- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n- Hardware: always\n',
                    '- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n- Printed limit: SAMPLE S1.1 "Sample step one"\n- Limit: none\n'
                    '  - Origin: PROPOSED\n- Duration: none\n- Hardware: always\n- Fills: W2 C3\n')], None, {(33, 'fills-printed-limit')}),
    ('I', UNIT, [('- Holds: number, mV, required\n', '- Content: "Beta"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n- Holds: number, mV, required\n')],
     None, {(33, 'content')}),
    ('I', UNIT, [('- Content: "Alpha"\n  - Origin: PRINTED SAMPLE table "Sample Grid"\n', '')], None, {(33, 'content')}),
    ('T-G6', UNIT, [('- Shown: ? (Q9) decimals, cut\n  - Origin: PROPOSED\n', '')], None, {(33, 'shown')}),
    ('S1', UNIT, [('- Place: moved\n  - Origin: ANSWER R7 2026-12-04\n', ''), ('- Place: ? (Q6)\n', '')], None, {(34, 'order')}),
    ('S1', UNIT, [('- Place: moved\n  - Origin: ANSWER R7 2026-12-04\n', '- Place: moved\n')], None, {(34, 'moved-origin')}),
    ('S1', UNIT, [('### Section S4\n- Title: none\n- Arnaud:\n\n', ''), ('- Removed: R23, V9, V4.c\n', '- Removed: S4, R23, V9, V4.c\n')], None, {(35, 'no-section'), (24, 'not-in-section')}),
    ('S1', UNIT, [('### Section S2\n', '### Section S5\n- Title: none\n- Arnaud:\n\n### Section S2\n'), ('L3 S4', 'L3 S5')], None, {(35, 'empty-section')}),
    ('S1', UNIT, [('- Made from: SAMPLE\n', '- Made from: SAMPLE, NOPE\n')], None, {(35, 'made-from-source')}),
    ('S1', UNIT, [('- Made from: SAMPLE, OTHER\n', '- Made from: SAMPLE\n')], None, {(35, 'made-from-cited')}),
    ('S1', UNIT, [('- Made from: SAMPLE\n', '- Made from: SAMPLE\n- Shown after: L1\n  - Origin: PROPOSED\n')], None, {(35, 'shown-after-kind')}),
    ('S1', UNIT, [('- Shown after: L1\n', '- Shown after: L2\n')], None, {(35, 'shown-after-list')}),
    ('S1', UNIT, [('- Cells by default: 7\n', '- Cells by default: 43\n')], None, {(35, 'cells-default')}),
    ('J9', UNIT, [('### Section S3\n- Title: ? (Q7)\n', '### Section S3\n- Title: "Sample reminders"\n  - Origin: PROPOSED\n')], None, {(35, 'one-section-title')}),
    # 36, 37: questions and answers
    ('S1', UNIT, [('- Label V8: ? (Q4)\n', '- Label V8: ? (Q44)\n')], None, {(36, 'missing-q')}),
    ('S1', UNIT, [('- Hardware: always\n- Arnaud:\n\n#### R14', '- Hardware: always\n- Questions: Q44\n- Arnaud:\n\n#### R14')], None, {(36, 'missing-q')}),
    ('S1', UNIT, [('- Made from: SAMPLE, OTHER\n', '- Made from: SAMPLE, OTHER\n- Questions: Q2\n')], None, {(36, 'about')}),
    ('A', UNIT, [('- Why: invented merge for the tests\n', '- Why: "invented" merge ? (Q4) for the "tests"\n')], None, {(36, 'about')}),
    ('S1', UNIT, [('- About: S3, L2\n', '- About: R20, L2\n')], None, {(36, 'about')}),
    ('S1', UNIT, [('- About: S3, L2\n', '- About: S3, L2, R99\n')], None, {(36, 'about-exists')}),
    ('J16', UNIT, [('- Hardware: ? (Q4)\n- Fills: W2 C3, C4\n', '- Hardware: ? (Q4)\n- Fills: W2 C3, C4\n- Questions: Q4\n')], None, {(36, 'questions-and-marker')}),
    ('O', UNIT, [('- Question: Sample question three, invented for the tests?\n', '- Question: Sample question three, invented for the tests?\n- Waits for: X9\n')],
     None, {(36, 'waits-for')}),
    ('S1', UNIT, [('- Title: ? (Q7)\n- Arnaud:\n', '- Title: ? (Q7)\n- Arnaud: ok (2026-12-05)\n')], None, {(37, 'ok-with-marker')}),
    ('S1', UNIT, [('- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"\n- Arnaud: ok',
                   '- History: 2026-12-04 sample change\n- Arnaud: ok')], None, {(37, 'history-form')}),
    ('S1', UNIT, [('- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"\n- Arnaud: ok (2026-12-05)\n',
                   '- Arnaud: ok (2026-12-05)\n- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"\n')],
     None, {(37, 'history-after')}),
    ('T-S17', UNIT, [('- Field: diver\n- Arnaud: ok (2026-12-05)\n', '- Field: diver\n- Arnaud: ok (2026-13-45)\n')], None, {(37, 'ok-date')}),
    # ---- FORMAT.md version 3 (decision D47 of docs/step-7/decisions.md; docs/step-7/reviews/format-growth-1/map.md)
    # (2), (3): "m or ft" and "kg or lb" are the unit of a typed number only, never of a limit, a part or a rule.
    ('D47', UNIT, [('- Limit V2: warning when above 7 bar\n', '- Limit V2: warning when above 7 m or ft\n')], None, {(4, 'grammar')}),
    ('D47', UNIT, [('- Holds: number, mV, required\n', '- Holds: number, kg or lb, required\n')], None, {(4, 'grammar')}),
    ('D47', CT, [('- Value: 43\n', '- Value: 43 kg or lb\n')], None, {(4, 'grammar')}),
    ('D47', UNIT, [('- Value V1: text, none, optional\n', '- Value V1: text, m or ft, optional\n')], None, {(28, 'unit')}),
    ('D47', UNIT, [('- Value V8: ? (Q4)\n', '- Value V8: ? (Q4), m or ft, required\n  - Origin: PROPOSED\n')], None, {(28, 'setting-unit')}),
    # (18): what a part holds is a list of its own: no choice, battery, duration or cell age.
    ('D47', UNIT, [('- Holds: number, mV, required\n', '- Holds: choice, none, required\n')], None, {(4, 'grammar')}),
    ('D47', UNIT, [('- Holds: number, mV, required\n', '- Holds: battery B1, V, required\n')], None, {(4, 'grammar')}),
    ('D47', CT, [('- Holds: number, mV, required\n', '- Holds: hours and minutes, none, required\n')], None, {(4, 'grammar')}),
    ('D47', CT, [('- Holds: number, mV, required\n', '- Holds: cell age from installation, months, required\n')], None, {(4, 'grammar')}),
    # (5): hours and minutes, no unit, never per cell.
    ('D47', UNIT, [('- Value V12: hours and minutes, none, optional\n', '- Value V12: hours and minutes, min, optional\n')], None, {(28, 'unit')}),
    ('D47', UNIT, [('- Value V12: hours and minutes, none, optional\n', '- Value V12: hours and minutes, none, optional, per cell\n')],
     None, {(28, 'never-per-cell')}),
    # (6): the age of each cell, filled by the application, per cell, in months or years.
    ('D47', UNIT, [('months, filled by the application, per cell\n', 'mV, filled by the application, per cell\n')], None, {(28, 'unit')}),
    ('D47', UNIT, [('months, filled by the application, per cell\n', 'months, filled by the application\n')], None, {(28, 'age-per-cell')}),
    ('D47', UNIT, [('months, filled by the application, per cell\n', 'months, optional, per cell\n')], None, {(28, 'filled-by-application')}),
    ('D47', UNIT, [('months, filled by the application, per cell\n', 'months, ? (Q6), per cell\n')], None, {(28, 'filled-by-application')}),
    ('D47', UNIT, [('- Value V10: number, m or ft, required\n', '- Value V10: number, m or ft, filled by the application\n')],
     None, {(28, 'filled-by-application')}),
    ('D47', UNIT, [('- Value V8: ? (Q4)\n', '- Value V8: ? (Q4), months, filled by the application, per cell\n  - Origin: PROPOSED\n')],
     None, {(28, 'filled-by-application')}),
    # (10): a limit decides its side while the number itself stays a question; a rule has no such word.
    ('D47', UNIT, [('- Rule: info when V2 below V3\n', '- Rule: info when V2 at ? (Q2) or below V3\n')], None, {(4, 'grammar')}),
    # (12): a limit is in the unit of what it judges: a value, a part, a column, the part that a column shows.
    ('D47', UNIT, [('- Limit V2: warning when above 7 bar\n', '- Limit V2: warning when above 7 mV\n')], None, {(29, 'limit-unit')}),
    ('D47', UNIT, [('- Limit V6: none\n', '- Limit V6: info when below 7 mV\n  - Origin: PROPOSED\n')], None, {(29, 'limit-unit')}),
    ('D47', UNIT, [('- Limit V10: none\n', '- Limit V10: warning when above 7 bar\n  - Origin: PROPOSED\n')], None, {(29, 'limit-unit')}),
    ('D47', UNIT, [('- Limit V12: ? (Q6)\n', '- Limit V12: warning when above 7 min\n  - Origin: PROPOSED\n')], None, {(29, 'limit-unit')}),
    ('D47', UNIT, [('- Limit: info when below 7 mV\n', '- Limit: info when below 7 bar\n')], None, {(29, 'limit-unit')}),
    ('D47', UNIT, [('or above 23 mV\n', 'or above 23 bar\n')], None, {(29, 'limit-unit')}),
    ('D47', CT, [('- Limit: critical when below 41 %\n', '- Limit: critical when below 41 mV\n')], None, {(29, 'limit-unit')}),
    # (8): the limits of a column only on a part that the diver fills, the part and the definition decided.
    ('D47', UNIT, [('- Part: ? (Q9)\n- Arnaud:\n', '- Part: ? (Q9)\n- Limit: warning when above 7 mV\n  - Origin: PROPOSED\n- Arnaud:\n')],
     None, {(33, 'column-limit')}),
    ('D47', UNIT, [('- Part: WP1\n', '- Part: WP2\n')], None, {(33, 'column-limit')}),
    ('D47', UNIT, [('- Part: WP1\n', '- Part: WP3\n')], None, {(33, 'column-limit')}),
    ('D47', UNIT, [('- Definition: WD1\n', '- Definition: ? (Q9)\n'), ('- About: W3, C2, C4\n', '- About: W3, C2, C4, W1\n')],
     None, {(33, 'column-limit')}),
    # (13), (14): an answered question may name a removed block (Q14 does), an open one may not.
    ('D47', UNIT, [('- About: R7, V4\n', '- About: R7, V4, R23\n')], None, {(36, 'about-removed')}),
    ('D47', UNIT, [('- Arnaud: Sample answer fourteen, invented for the tests.\n', '- Arnaud:\n')], None, {(36, 'about-removed')}),
    ('D47', UNIT, [('- About: R23\n', '- About: R23, R25\n'), ('- Why: invented for the tests\n  - Origin: PROPOSED\n- Step: mandatory\n- Value V10',
                                                                 '- Why: invented for the tests ? (Q14)\n  - Origin: PROPOSED\n- Step: mandatory\n- Value V10')],
     None, {(36, 'about-removed')}),
    # (2): a placeholder names a value of a header of the same list (R25 names V1), never of another list nor of
    # another row before it.
    ('D47', UNIT, [('- Text: "Sample list three note"\n', '- Text: "Sample list three note {V1}"\n')], None, {(18, 'value')}),
    ('D47', UNIT, [('with the extra {V1}"', 'with the extra {V2}"')], None, {(18, 'value')}),
    # ---- the round after the review of version 3 (decision D50 (a); docs/step-7/reviews/format-growth-1/review-sheets.md)
    # S2: a limit with a number on a type that holds no number, its unit the value's or undecided (limit-unit refuses
    # any other unit, case 'D47' above, and this part then says nothing more).
    ('D50', UNIT, [('- Limit V13: none\n', '- Limit V13: warning when above 7 months\n  - Origin: PROPOSED\n')], None, {(29, 'number-limit')}),
    ('D50', UNIT, [('- Limit V12: ? (Q6)\n', '- Limit V12: warning when above 7 ? (Q6)\n  - Origin: PROPOSED\n')], None, {(29, 'number-limit')}),
    ('D50', UNIT, [('- Limit V6: none\n', '- Limit V6: info when below 7 ? (Q4)\n  - Origin: PROPOSED\n')], None, {(29, 'number-limit')}),
    ('D50', UNIT, [('- Limit V13: none\n', '- Limit V13: warning when more than 7 months from 11 months\n  - Origin: PROPOSED\n')],
     None, {(29, 'number-limit')}),
    # S4: on a value whose unit follows the setting, a limit is "none" or "? (Qn)": no unit could ever be written there.
    ('D50', UNIT, [('- Limit V10: none\n', '- Limit V10: warning when above 7 ? (Q6)\n  - Origin: PROPOSED\n')], None, {(29, 'setting-limit')}),
    ('D50', UNIT, [('- Limit V11: none\n', '- Limit V11: warning when at ? (Q6) or above 7 ? (Q6)\n  - Origin: PROPOSED\n')],
     None, {(29, 'setting-limit')}),
    ('D50', UNIT, [('- Limit V10: none\n', '- Limit V10: warning when more than 7 ? (Q6) from 11 ? (Q6)\n  - Origin: PROPOSED\n')],
     None, {(29, 'setting-limit')}),
    ('D50', UNIT, [('- Limit V10: none\n', '- Limit V10: ? (Q6)\n')], None, set()),
    # The review of the small round (review-small-round.md, "Should be corrected" 2, faults P3 and P5): a choice holds
    # no number either; and a number without unit whose limit leaves its unit open is a limit that a number judges.
    ('D50', UNIT, [('- Limit V4: ? (Q2)\n', '- Limit V4: warning when above 7 ? (Q2)\n  - Origin: PROPOSED\n')], None, {(29, 'number-limit')}),
    ('D50', UNIT, [('- Value V2: number, bar, optional\n', '- Value V2: number, none, optional\n'),
                   ('- Limit V2: warning when above 7 bar\n', '- Limit V2: warning when above 7 ? (Q2)\n')], None, set()),
    # S1: the field of a value that the application fills stands under the sentence, never inside it (D47 (7)).
    ('D50', UNIT, [('with the extra {V1}"', 'with the extra {V13.1}"')], None, {(18, 'filled-by-application')}),
    # ---- the part "## Interface texts" of the application texts sheet (decision D115 (c); docs/step-7/reviews/app-texts-1/map.md,
    # sections 3 and 5). The fixture holds TX5, a plain text, and TX6, a plural, in that part; their Key lines name real keys of
    # lib/l10n/app_en.arb, which the checker reads (their texts are invented: the checker does not compare them).
    # (1): a block of the part without its Key; a key named twice; a key that app_en.arb does not have; a Key of no grammar.
    ('D115', AT, [('- Key: commonTryAgain\n', '')], None, {(3, 'required')}),
    ('D115', AT, [('- Key: ageMonths\n', '- Key: commonTryAgain\n')], None, {(6, 'key-twice')}),
    ('D115', AT, [('- Key: applicationName\n', '- Key: ageMonths\n')], None, {(6, 'key-twice')}),
    ('D115', AT, [('- Key: commonTryAgain\n', '- Key: sampleKeyInventedForTheTests\n')], None, {(9, 'key')}),
    ('D115', AT, [('- Key: applicationName\n', '- Key: sampleKeyInventedForTheTests\n')], None, {(9, 'key')}),
    ('D115', AT, [('- Key: commonTryAgain\n', '- Key: common try again\n')], None, {(4, 'grammar')}),
    ('D115', AT, [('- Key: commonTryAgain\n- Text: "Sample interface text, invented for the tests"\n  - Origin: PROPOSED\n',
                   '- Text: "Sample interface text, invented for the tests"\n  - Origin: PROPOSED\n- Key: commonTryAgain\n')], None, {(3, 'order')}),
    ('D115', AT, [('- Key: commonTryAgain\n', '- Key: commonTryAgain\n- Key: commonTryAgain\n')], None, {(3, 'repeated')}),
    # (3): a text of the part is an ICU message; its arguments are its placeholders, at any depth.
    ('D115', AT, [('- Placeholder {count}: a sample number, invented for the tests\n', '')], None, {(3, 'placeholder-missing')}),
    ('D115', AT, [('- Placeholder {count}: a sample number, invented for the tests\n',
                   '- Placeholder {count}: a sample number, invented for the tests\n- Placeholder {samples}: invented for the tests\n')],
     None, {(3, 'placeholder-extra')}),
    ('D115', AT, [('other{{count} samples}}', 'other{{count} samples of {name}}}')], None, {(3, 'placeholder-missing')}),
    ('D115', AT, [('other{{count} samples}}', 'other{{count} samples}')], None, {(4, 'message')}),
    ('D115', AT, [('{count, plural, =1{1 sample} other{{count} samples}}', '{count, plural, =1{1 sample}}')], None, {(4, 'message')}),
    ('D115', AT, [('{count, plural, =1{1 sample} other{{count} samples}}', '{count, number}')], None, {(4, 'message')}),
    ('D115', AT, [('"Sample interface text, invented for the tests"', '"Sample interface text} invented for the tests"')], None, {(4, 'message')}),
    # In "## Texts" nothing changes: a plural there is read brace by brace, as before (its file's decoder refuses it).
    ('D115', AT, [('"Sample text with {limit} inside"', '"Sample text with {limit, plural, =1{one} other{many}} inside"')], None,
     {(3, 'placeholder-missing'), (3, 'placeholder-extra')}),
    # (1): a row or a worksheet definition never shows a text of "## Interface texts".
    ('D115', UNIT, [('- Shows: TX2, TX1\n', '- Shows: TX2, TX6\n')], None, {(9, 'interface-text')}),
    ('D115', CT, [('- Shows: TX1\n', '- Shows: TX5\n')], None, {(9, 'interface-text')}),
]
RAW = {'raw-utf8': lambda b: b.replace(b'Sample Unit', b'Sample \xffUnit'), 'raw-bom': lambda b: b'\xef\xbb\xbf' + b,
       'raw-cr': lambda b: b.replace(b'- Format: 3\n', b'- Format: 3\r\n'), 'raw-lf': lambda b: b + b'\n'}
# Parts that a test of TestSeal or TestDecisions asserts by name (the seal, and checks 38 and 39).
SEAL_PARTS = {(38, 'keys'), (38, 'part-bytes'), (38, 'fingerprint'), (38, 'refusal'), (39, 'no-line'), (39, 'line-form'),
              (39, 'differs'), (40, 'sealed'), (41, 'checks'), (42, 'marker'), (42, 'not-ok'), (42, 'unanswered'),
              (43, 'line-form'), (43, 'down'), (43, 'unchanged-version'), (44, 'date'), (44, 'words'), (44, 'recheck')}


class TestParts(unittest.TestCase):
    def test_every_part_has_a_case(self):
        have = {p for c in CASES for p in c[4]} | SEAL_PARTS
        self.assertEqual(set(sheet.PARTS) - have, set())
        self.assertEqual(have - set(sheet.PARTS), set())



def _case_test(tag, name, changes, others, want):
    def test(self):
        if isinstance(changes, str):
            got, s = failed(name, raw=RAW[changes])
        else:
            got, s = failed(name, *changes, others=others)
        self.assertEqual(parts_of(s), want, '\n'.join(map(str, s.failures)))
    return test


for _i, _c in enumerate(CASES):
    _label = '_'.join(f'{n}_{p}' for n, p in sorted(_c[4])) or 'passes'
    setattr(TestParts, f'test_case_{_i:03d}_{_c[0]}_{_label}'.replace('-', '_'), _case_test(*_c[:5]))


class TestNotes(unittest.TestCase):
    def test_29_33_the_limits_of_a_column_that_shows_a_part_are_not_checked_without_cell_types(self):
        # D47 (8), (12): whether the diver fills the part, and its unit, are read in cell-types.md.
        got, s = failed(UNIT, files=(UNIT, AT))
        self.assertEqual(got, set(), s.failures)
        for n in (29, 33):
            self.assertTrue(any(x[0] == 'not checked' and x[1] == n and 'C1' in x[3] for x in s.notes), (n, s.notes))

    def test_9_other_sheet_missing_is_not_checked_and_does_not_fail(self):
        got, s = failed(UNIT, files=(UNIT, CT))
        self.assertEqual(got, set(), s.failures)
        self.assertTrue(any(n[0] == 'not checked' and n[1] == 9 for n in s.notes), s.notes)

    def test_31_default_not_checked_without_cell_types(self):
        got, s = failed(UNIT, files=(UNIT, AT))
        self.assertEqual(got, set(), s.failures)
        self.assertTrue(any(n[0] == 'not checked' and n[1] == 31 for n in s.notes), s.notes)


# ---------------------------------------------------------------- the decisions of the second round
CLAIM_WITH_LINE_FEED = '(Longer is not necessary and will damage the diaphragm.)'   # claims.json, slug sidewinder, holds a line feed
FINAL_QUESTION = ('Are you certain that you correctly checked everything (need I remind you that your life depends on it)?')  # REQUIREMENTS.md, line 171


class TestDecisions(unittest.TestCase):
    def ok(self, name, *changes, **kw):
        got, s = failed(name, *changes, **kw)
        self.assertEqual(parts_of(s), set(), '\n'.join(map(str, s.failures)))
        return s

    # A
    def test_A_a_question_mark_inside_a_quoted_text_is_text(self):
        self.ok(UNIT, ('- Label V2: "Sample label"\n', '- Label V2: "Sample label?"\n'))

    def test_A_M1_the_final_question_of_REQUIREMENTS_with_its_question_mark(self):
        self.ok(AT, ('- Text: "CCR Checklist"\n  - Origin: REQ "The name under the icon is "CCR Checklist"."\n',
                     f'- Text: "{FINAL_QUESTION}"\n  - Origin: REQ "{FINAL_QUESTION}"\n'))

    def test_A_a_marker_in_a_free_text_key_is_read(self):
        got, s = failed(UNIT, ('- Why: invented merge for the tests\n', '- Why: invented merge for the tests ? (Q5)\n'))
        self.assertEqual(parts_of(s), set(), s.failures)
        got, s = failed(UNIT, ('- Why: invented merge for the tests\n', '- Why: invented merge for the tests ? (Q4)\n'))
        self.assertEqual(parts_of(s), {(36, 'about')})

    # B
    def test_B_empty_quoted_strings_in_an_origin_and_an_address(self):
        got, s = failed(UNIT, ('  - Origin: REQ "The name under the icon is "CCR Checklist"."\n- Kind: checklist', '  - Origin: REQ ""\n- Kind: checklist'))
        self.assertIn((4, 'origin-grammar'), parts_of(s))
        got, s = failed(UNIT, ('  - Quote: ANSWER SAMPLE "Sample answer words"\n', '  - Quote: ANSWER SAMPLE ""\n'))
        self.assertIn((4, 'origin-grammar'), parts_of(s))

    # E
    def test_E_a_source_without_transcription_and_a_claim_with_a_line_feed(self):
        s = self.ok(UNIT, ('- Text: "MSL 72.161 Jetsam/Orca Spirit manual R.5"\n- Evidence: claims sidewinder\n',
                           f'- Text: "{CLAIM_WITH_LINE_FEED}"\n- Evidence: claims sidewinder\n'),
                    ('- Document: "MSL 72.161 Jetsam/Orca Spirit manual R.5"\n  - Origin: MANUAL M1\n',
                     '- Document: "MSL 72.161 Jetsam/Orca Spirit manual R.5"\n  - Origin: PROPOSED\n'))
        self.assertTrue(any(n[0] == 'info' and n[1] == 12 for n in s.notes))

    def test_E_white_space_is_not_normalised_in_a_transcription_evidence(self):
        got, s = failed(UNIT, ('Sample quoted sentence of the other document.', 'Sample quoted  sentence of the other document.', 'every'),
                        ('  - Origin: PRINTED M2\n', '  - Origin: PROPOSED\n'))
        self.assertEqual(parts_of(s), {(12, 'transcription')})

    # F
    def test_F_a_centre_and_a_tolerance(self):
        for form in ('warning when more than 7 bar from 11 bar', 'warning when 7 bar or more from 11 bar',
                     'warning when ? (Q2) 7 bar from 11 bar'):
            with self.subTest(form):
                self.ok(UNIT, ('- Limit V2: warning when above 7 bar\n', f'- Limit V2: {form}\n'))

    # G
    def test_G_a_printed_limit_about_no_value_on_a_row_with_values(self):
        self.ok(UNIT, ('- Limit V4: ? (Q2)\n', '- Limit V4: ? (Q2)\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: none\n  - Origin: PROPOSED\n'))
        self.ok(UNIT, ('- Limit V4: ? (Q2)\n', '- Limit V4: ? (Q2)\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: ? (Q2)\n'))

    def test_G_the_limit_of_another_value_does_not_hide_a_printed_limit(self):
        got, s = failed(UNIT, ('- Limit V4: ? (Q2)\n', '- Limit V4: ? (Q2)\n- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n'))
        self.assertEqual(parts_of(s), {(21, 'decision-line')})

    # J
    def test_J10_a_header_field_of_a_second_document_is_merged_or_an_N_block(self):
        self.ok(UNIT)   # the N blocks of the sample hold items; the format text gives the rule (FORMAT.md, "Two ways", 10)

    # D47
    def test_D47_a_limit_that_decides_its_side_alone_in_a_value_a_level_and_a_part(self):
        self.ok(UNIT, ('- Limit V2: warning when above 7 bar\n', '- Limit V2: warning when at ? (Q2) or above 7 bar\n'))
        self.ok(CT, ('- Limit: info when below 7 mV\n', '- Limit: info when at ? (Q1) or below 7 mV\n'),
                ('- About: CT2, CT3, LV3, LV4, LV5\n', '- About: CT2, CT3, LV3, LV4, LV5, LV1\n'))
        self.ok(CT, ('- Limit: critical when below 41 %\n', '- Limit: critical when at ? (Q2) or below 41 %\n'))

    def test_D47_the_new_forms_of_the_sample_and_their_neighbours_pass(self):
        # The sample holds every form of version 3; each of its siblings passes too.
        self.ok(UNIT, ('- Value V11: number, kg or lb, optional\n', '- Value V11: number, kg or lb, required, per cell\n'))
        self.ok(UNIT, ('months, filled by the application, per cell\n', 'years, filled by the application, per cell\n'))
        self.ok(UNIT, ('months, filled by the application, per cell\n', '? (Q6), filled by the application, per cell\n'))
        self.ok(UNIT, ('- Value V12: hours and minutes, none, optional\n', '- Value V12: hours and minutes, none, ? (Q6)\n'))
        # A column of a printed table still limits its own Holds; a column with a part keeps its decided limit.
        self.ok(UNIT, (C1_PRINTED, '- Arnaud:\n\n### Column C2'))

    def test_D47_the_reading_copy_says_each_new_form_in_plain_words(self):
        with tempfile.TemporaryDirectory() as d:
            out = pathlib.Path(d) / 'unit.view.md'
            self.assertEqual(sheet.view(FIX / UNIT, out, root=ROOT), 0)
            view = out.read_text(encoding='utf-8')
        for words in ('V10: number, m or ft, required (in m or ft, as the Metric or Imperial setting says)',
                      'V11: number, kg or lb, optional (in kg or lb, as the Metric or Imperial setting says)',
                      'V12: hours and minutes, none, optional (a duration typed in hours and minutes)',
                      'V13: cell age from installation, months, filled by the application, per cell (not typed: the '
                      'application shows the age of each cell from its installation date)',
                      'shows {V1}, the value of the header R2',
                      'warning when above 23 mV (exactly 23 mV: ? (Q13)) printed SAMPLE S1.2 "(sample bound 7)" → no limit',
                      '| Q14 | R23 (removed) | Sample answer fourteen, invented for the tests. |'):
            self.assertIn(words, view)

    # D115 (c): the part "## Interface texts" of the application texts sheet
    def test_D115_the_reading_copy_shows_both_parts_the_keys_and_each_form_of_a_plural(self):
        with tempfile.TemporaryDirectory() as d:
            out = pathlib.Path(d) / 'app-texts.view.md'
            self.assertEqual(sheet.view(FIX / AT, out, root=ROOT), 0)
            view = out.read_text(encoding='utf-8')
        self.assertLess(view.index('\n## Texts\n'), view.index('\n## Interface texts\n'))
        self.assertLess(view.index('\n## Interface texts\n'), view.index('\n## Questions for Arnaud: still open'))
        texts = view[view.index('\n## Texts\n'):view.index('\n## Interface texts\n')]
        interface = view[view.index('\n## Interface texts\n'):view.index('\n## Questions for Arnaud: still open')]
        self.assertIn('| TX1 | applicationName | "CCR Checklist" |', texts)
        self.assertIn('| TX2 |  | "Sample text with {limit} inside"<br>{limit}: a sample value', texts)
        self.assertNotIn('TX5', texts)
        self.assertIn('| TX5 | commonTryAgain | "Sample interface text, invented for the tests" |', interface)
        self.assertIn('| TX6 | ageMonths | "{count, plural, =1{1 sample} other{{count} samples}}"<br>{count} =1: 1 sample'
                      '<br>{count} other: {count} samples<br>{count}: a sample number, invented for the tests |', interface)
        self.assertNotIn('TX2', interface)

    def test_D115_the_reading_copy_says_that_the_part_is_empty(self):
        with Copy() as c:
            text = (c.path / AT).read_text(encoding='utf-8')
            start, end = text.index('\n## Interface texts\n'), text.index('\n## Questions for Arnaud\n')
            for name, sheet_text in (('empty', text[:start] + '\n## Interface texts\n' + text[end:]),
                                     ('absent', text[:start] + text[end:])):
                with self.subTest(name):
                    sheet_text = sheet_text.replace('- Last numbers: TX6 Q1\n- Removed: TX4\n',
                                                    '- Last numbers: TX6 Q1\n- Removed: TX4, TX5, TX6\n')
                    (c.path / AT).write_text(sheet_text, encoding='utf-8')
                    self.assertEqual(parts_of(c.check(AT)), set())
                    out = c.path / 'out.view.md'
                    self.assertEqual(sheet.view(c.path / AT, out, root=ROOT), 0)
                    view = out.read_text(encoding='utf-8')
                    self.assertIn('\n## Interface texts\n\nNone.\n', view)

    def test_D115_the_arguments_of_a_message(self):
        for text, names in (('Plain words', []), ("An apostrophe's words", []), ('{a} and {b} and {a}', ['a', 'b']),
                            ('{count, plural, =1{1 sample} other{{count} samples}}', ['count']),
                            ('{hours, plural, =1{1 h} other{{hours} h}} {minutes, plural, =1{1 m} other{{minutes} m}}',
                             ['hours', 'minutes']),
                            ('{n, plural, =0{none} =1{one of {name}} other{{n} of {name}}}', ['n', 'name']),
                            ('{kind, select, a{{x}} other{y}}', ['kind', 'x']),
                            ('{ count , plural , one {#} other {#}}', ['count'])):
            with self.subTest(text):
                self.assertEqual(sheet.icu_arguments(sheet.icu_message(text)), names)
        for text in ('{', '}', 'a } b', '{count', '{count, plural, =1{one}}', '{count, plural, other{x} other{y}}',
                     '{count, number}', '{count, plural, other{x}', '{1count}', '{count, plural, =1 one other{x}}'):
            with self.subTest(text):
                with self.assertRaises(sheet.NotAMessage):
                    sheet.icu_message(text)

    def test_D115_a_key_of_app_en_arb_is_not_checked_without_the_file(self):
        with tempfile.TemporaryDirectory() as root, Copy() as c:
            # Another root: REQUIREMENTS.md and lib/l10n/app_en.arb are not there.
            s = sheet.Sheet(c.path / AT, root, QUESTIONS).check()
            self.assertNotIn((9, 'key'), parts_of(s))
            self.assertEqual(len([n for n in s.notes if n[0] == 'not checked' and n[1] == 9]), 3, s.notes)

    # K2: view
    def test_K_view_writes_a_reading_copy_and_reads_nothing_back(self):
        with tempfile.TemporaryDirectory() as d:
            for name in (UNIT, CT, AT):
                out = pathlib.Path(d) / f'{name}.view.md'
                r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'view', f'tools/content/tests/fixtures/{name}', str(out)],
                                   cwd=ROOT, capture_output=True, text=True)
                self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
                text = out.read_text()
                self.assertTrue(text.startswith(f'Generated from {name} by tools/content/sheet.py view.'))
                self.assertIn('## Questions for Arnaud', text)
            unit = (pathlib.Path(d) / f'{UNIT}.view.md').read_text()
            self.assertIn('| ↳ R9 |', unit)
            self.assertIn('| ↳↳ R11 |', unit)
            self.assertIn('| Limits |', unit)

    def test_K_view_refuses_docs_content(self):
        # Whatever happens, this test leaves nothing in the real docs/content.
        self.addCleanup(lambda: (ROOT / 'docs/content/view-test.md').unlink(missing_ok=True))
        r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'view', f'tools/content/tests/fixtures/{UNIT}', 'docs/content/view-test.md'],
                           cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(r.returncode, 1)
        self.assertFalse((ROOT / 'docs/content/view-test.md').exists())

    # O
    def test_O_an_answered_general_question(self):
        s = self.ok(UNIT, ('- Value V3: battery B1, V, optional\n  - Origin: PROPOSED\n', '- Value V3: battery B1, V, optional\n  - Origin: ANSWER GENERAL X1\n'),
                    ('- Question: Sample question three, invented for the tests?\n', '- Question: Sample question three, invented for the tests?\n- Waits for: X1\n'))
        self.assertTrue(any(n[0] == 'info' and 'X1 is answered' in n[4] for n in s.notes), s.notes)

    def test_O_no_info_once_the_answer_of_the_general_question_is_written(self):
        # The info asks to write the answer in place of "? (Qn)": with no "? (Q1)" left, nothing is to do.
        s = self.ok(AT, ('- Text: ? (Q1)\n', '- Text: "Sample text three"\n  - Origin: PROPOSED\n  - Origin: ANSWER GENERAL X1\n'),
                    ('- Question: Sample question one, invented for the tests?\n', '- Question: Sample question one, invented for the tests?\n- Waits for: X1\n'))
        self.assertFalse(any(n[0] == 'info' and 'X1 is answered' in n[4] for n in s.notes), s.notes)
        s = self.ok(AT, ('- Question: Sample question one, invented for the tests?\n', '- Question: Sample question one, invented for the tests?\n- Waits for: X1\n'))
        self.assertTrue(any(n[0] == 'info' and 'X1 is answered' in n[4] for n in s.notes), s.notes)

    def test_O_a_quote_of_an_answered_question_may_have_left_REQUIREMENTS(self):
        # The quote is a record of what he was asked; an open question must still quote the file as it is.
        gone = '- Question: Sample question one, invented for the tests?\n  - Quote: REQ "a sentence that REQUIREMENTS.md does not hold any more"\n'
        ask = ('- Question: Sample question one, invented for the tests?\n', gone)
        got, _ = failed(AT, ask)
        self.assertIn(17, got)
        s = self.ok(AT, ask, ('- Text: ? (Q1)\n', '- Text: "Sample text three"\n  - Origin: PROPOSED\n  - Origin: ANSWER Q1\n'),
                    (gone + '- Arnaud:\n', gone + '- Arnaud: "a sample answer" (chat, 2026-12-05)\n'))
        self.assertTrue(any(n[0] == 'info' and n[1] == 17 and 'is not in REQUIREMENTS.md' in n[4] for n in s.notes), s.notes)
        # Answered, and its "? (Q1)" is still written in the sheet: not answered yet for this rule.
        got, _ = failed(AT, ask, (gone + '- Arnaud:\n', gone + '- Arnaud: "a sample answer" (chat, 2026-12-05)\n'))
        self.assertIn(17, got)
        # Answered through the general question it waits for, with no "? (Q1)" left.
        waits = gone + '- Waits for: X1\n'
        s = self.ok(AT, ask, ('- Text: ? (Q1)\n', '- Text: "Sample text three"\n  - Origin: PROPOSED\n  - Origin: ANSWER GENERAL X1\n'),
                    (gone + '- Arnaud:\n', waits + '- Arnaud:\n'))
        self.assertTrue(any(n[0] == 'info' and n[1] == 17 for n in s.notes), s.notes)
        got, _ = failed(AT, ask, (gone + '- Arnaud:\n', gone + '- Waits for: X2\n- Arnaud:\n'),
                        ('- Text: ? (Q1)\n', '- Text: "Sample text three"\n  - Origin: PROPOSED\n'))
        self.assertIn(17, got)

    def test_O_a_bullet_without_Arnaud_line_exists_and_is_not_answered(self):
        self.ok(UNIT, ('- Question: Sample question three, invented for the tests?\n', '- Question: Sample question three, invented for the tests?\n- Waits for: X3\n'))
        got, s = failed(UNIT, ('- Value V3: battery B1, V, optional\n  - Origin: PROPOSED\n', '- Value V3: battery B1, V, optional\n  - Origin: ANSWER GENERAL X3\n'))
        self.assertEqual(parts_of(s), {(17, 'general')})

    # T20, T21, T22: undecided status, kind and document
    def test_T20_T21_T22_undecided_forms(self):
        self.ok(UNIT, ('- Source: merged, SAMPLE S1.5\n', '- Source: ? (Q5), SAMPLE S1.5\n'))
        self.ok(UNIT, ('- Kind: note\n- Text: "Sample list three note"', '- Kind: ? (Q12)\n- Text: "Sample list three note"'), ('- About: L3\n', '- About: L3, R24\n'))
        self.ok(UNIT, ('- Document: "MSL 72.161 Jetsam/Orca Spirit manual R.5"\n  - Origin: MANUAL M1\n', '- Document: ? (Q11)\n'),
                ('- About: SAMPLE\n', '- About: SAMPLE, OTHER\n'))


class TestSeal(unittest.TestCase):
    def test_44_seal_writes_the_part_and_the_line_and_the_sealed_sheet_passes(self):
        with Copy() as c:
            before = (c.path / SEALABLE).read_bytes()
            code, out = c.seal(SEALABLE)
            self.assertEqual(code, 0, out)
            after = (c.path / SEALABLE).read_bytes()
            fp = hashlib.sha256(before + b'\n').hexdigest()
            self.assertEqual(after, before + ('\n## Validation\n\n- Validated by Arnaud on: 2026-12-05\n'
                                              f'- His words: "{WORDS}"\n- Fingerprint: sha256:{fp}\n').encode())
            self.assertEqual((c.path / 'VALIDATIONS.md').read_text(),
                             f'- {SEALABLE}, 2026-12-05, sha256:{fp}, L1=1, "{WORDS}"\n')
            self.assertEqual(c.check(SEALABLE).failures, [])

    def test_44_seal_and_unseal_from_the_command_line(self):
        with Copy() as c:
            before = (c.path / SEALABLE).read_bytes()
            r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'seal', str(c.path / SEALABLE),
                                '--date', DATE, '--words', WORDS], cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'check', str(c.path / SEALABLE)], cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout)
            r = subprocess.run([sys.executable, '-I', str(SCRIPT), 'unseal', str(c.path / SEALABLE)], cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout)
            self.assertEqual((c.path / SEALABLE).read_bytes(), before)

    def sealed(self, c, **kw):
        code, out = c.seal(SEALABLE, **kw)
        self.assertEqual(code, 0, out)

    def parts38(self, c):
        return parts_of(c.check(SEALABLE))

    def test_38_keys(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / SEALABLE, [('- His words: ', '- Words: ')])
            self.assertEqual(self.parts38(c), {(38, 'keys')})

    def test_38_something_after_the_three_keys(self):
        with Copy() as c:
            self.sealed(c)
            with open(c.path / SEALABLE, 'a') as f: f.write('- Note: sample\n')
            self.assertEqual(self.parts38(c), {(38, 'keys')})

    def test_38_N3_the_empty_line_of_the_part_removed(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / SEALABLE, [('## Validation\n\n', '## Validation\n')])
            self.assertEqual(self.parts38(c), {(38, 'part-bytes')})

    def test_38_fingerprint_of_a_sheet_changed_after_its_seal(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / SEALABLE, [('"Small Sample Unit"', '"Small Sample Unit two"')])
            self.assertEqual(self.parts38(c), {(38, 'fingerprint')})

    def forge(self, c, change):
        text = (c.path / SEALABLE).read_text()
        body, part = text.split('\n## Validation\n')
        body = change(body) + '\n'
        fp = hashlib.sha256(body.encode()).hexdigest()
        part = part.replace(part.split('sha256:')[1].strip(), fp)
        (c.path / SEALABLE).write_text(body + '## Validation\n' + part)
        v = (c.path / 'VALIDATIONS.md').read_text()
        (c.path / 'VALIDATIONS.md').write_text(v.replace(v.split('sha256:')[1].split(',')[0], fp))

    def test_38_sealed_sheet_with_an_open_block(self):
        with Copy() as c:
            self.sealed(c)
            self.forge(c, lambda b: b.replace('- Arnaud: ok (2026-12-05)\n\n## Model', '- Arnaud:\n\n## Model'))
            self.assertEqual(self.parts38(c), {(38, 'refusal')})

    def test_39_validations_line_differs(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / 'VALIDATIONS.md', [(', 2026-12-05, ', ', 2026-12-04, ')])
            self.assertEqual(self.parts38(c), {(39, 'differs')})

    def test_39_no_validations_line(self):
        with Copy() as c:
            self.sealed(c)
            (c.path / 'VALIDATIONS.md').unlink()
            self.assertEqual(self.parts38(c), {(39, 'no-line')})

    def test_39_a_line_without_its_form(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / 'VALIDATIONS.md', [(', L1=1, ', ', L1 one, ')])
            self.assertEqual(self.parts38(c), {(39, 'line-form')})

    def unchanged(self, c, name, part, **kw):
        before = tree_hash(c.path)
        code, out = c.seal(name, **kw)
        self.assertEqual(code, 1)
        self.assertIn(f'check {part[0]}.{part[1]}', out)
        self.assertEqual(tree_hash(c.path), before, 'a refused seal wrote something')
        return out

    def test_40_refuses_a_sheet_already_sealed(self):
        with Copy() as c:
            self.sealed(c)
            self.unchanged(c, SEALABLE, (40, 'sealed'))

    def test_41_refuses_a_sheet_that_fails_a_check(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Text: "Small sample step"\n', '- Text: "Small sample stop"\n')])
            self.unchanged(c, SEALABLE, (41, 'checks'))

    def test_41_refuses_a_sheet_with_a_check_not_checked(self):
        with Copy((SEALABLE,)) as c:
            edit(c.path / SEALABLE, [('- Hardware: always\n- Arnaud: ok', '- Hardware: always\n- Shows: TX1\n- Arnaud: ok')])
            self.assertEqual(c.check(SEALABLE).failures, [])
            self.unchanged(c, SEALABLE, (41, 'checks'))

    def test_42_refuses_the_sample_that_holds_questions_and_open_blocks(self):
        with Copy() as c:
            out = self.unchanged(c, UNIT, (42, 'marker'))
            self.assertIn('check 42.not-ok', out)
            self.assertIn('check 42.unanswered', out)

    def test_42_M2_A_refuses_a_marker_in_a_free_text_key(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- About: Model\n', '- About: Model, R1\n'),
                                     ('- Hardware: always\n- Arnaud: ok (2026-12-05)\n', '- Hardware: always\n- Arnaud:\n'),
                                     ('- Text: "Small sample step"\n- Source: as printed, SMALL S1.1\n',
                                      '- Text: "Small sample step"\n- Source: as printed, SMALL S1.1\n- Why: sample ? (Q1)\n  - Origin: PROPOSED\n')])
            self.unchanged(c, SEALABLE, (42, 'marker'))

    def test_42_M2_A_a_marker_between_two_quoted_words_of_a_free_text_key(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- About: Model\n', '- About: Model, R1\n'),
                                     ('- Hardware: always\n- Arnaud: ok (2026-12-05)\n', '- Hardware: always\n- Arnaud:\n'),
                                     ('- Text: "Small sample step"\n- Source: as printed, SMALL S1.1\n',
                                      '- Text: "Small sample step"\n- Source: as printed, SMALL S1.1\n- Why: "a" ? (Q1) "b"\n  - Origin: PROPOSED\n')])
            out = self.unchanged(c, SEALABLE, (42, 'marker'))
            self.assertIn('? (Q1)', out)

    def test_42_M2_a_plain_question_mark_in_a_free_text_key_is_text(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Text: "Small sample step"\n- Source: as printed, SMALL S1.1\n',
                                      '- Text: "Small sample step"\n- Source: as printed, SMALL S1.1\n- Why: is this a sample?\n  - Origin: PROPOSED\n')])
            self.sealed(c)

    def test_42_refuses_an_open_block(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Arnaud: ok (2026-12-05)\n\n## Model', '- Arnaud: sample remark\n\n## Model')])
            self.unchanged(c, SEALABLE, (42, 'not-ok'))

    def test_42_refuses_an_unanswered_question_and_an_answer_that_is_only_a_question_mark(self):
        for answer in ('- Arnaud:\n', '- Arnaud: ?\n'):
            with self.subTest(answer), Copy() as c:
                edit(c.path / SEALABLE, [('- Cells by default: 7\n  - Origin: ANSWER Q1\n', '- Cells by default: 7\n  - Origin: PROPOSED\n'),
                                         ('- Arnaud: Sample answer, invented for the tests.\n', answer)])
                self.unchanged(c, SEALABLE, (42, 'unanswered'))

    def test_42_O_a_question_that_waits_for_a_general_question(self):
        base = [('- Cells by default: 7\n  - Origin: ANSWER Q1\n', '- Cells by default: 7\n  - Origin: PROPOSED\n'),
                ('- Arnaud: Sample answer, invented for the tests.\n', '- Arnaud:\n')]
        with Copy() as c:
            edit(c.path / SEALABLE, base + [('- Question: Sample question, invented for the tests?\n',
                                             '- Question: Sample question, invented for the tests?\n- Waits for: X2\n')])
            out = self.unchanged(c, SEALABLE, (42, 'unanswered'))
            self.assertIn('waits for X2', out)
        with Copy() as c:
            edit(c.path / SEALABLE, base + [('- Question: Sample question, invented for the tests?\n',
                                             '- Question: Sample question, invented for the tests?\n- Waits for: X1\n')])
            self.sealed(c)

    def test_44_C_M4_words_with_double_quotes_and_commas(self):
        words = 'ok for "R1", "R2", and the "rest", sample words'
        with Copy() as c:
            self.sealed(c, words=words)
            self.assertEqual(c.check(SEALABLE).failures, [])
            self.assertTrue((c.path / 'VALIDATIONS.md').read_text().endswith(f', L1=1, "{words}"\n'))
            p = c.path / SEALABLE
            sheet.unseal(p, out=io.StringIO())
            self.sealed(c, words=words)   # the line of VALIDATIONS.md is read again by seal (check 43)

    def test_44_C_recheck_restores_both_files(self):
        with Copy() as c:
            before = tree_hash(c.path)
            code, out = c.seal(SEALABLE, words='sample\twords')
            self.assertEqual(code, 1, out)
            self.assertIn('check 44.recheck', out)
            self.assertEqual(tree_hash(c.path), before)
            self.assertFalse((c.path / 'VALIDATIONS.md').exists())

    def test_44_C_recheck_restores_an_existing_validations_file(self):
        with Copy() as c:
            (c.path / 'VALIDATIONS.md').write_text('- other.md, 2026-12-01, sha256:' + '0' * 64 + ', L1=1, "sample"\n')
            before = tree_hash(c.path)
            code, out = c.seal(SEALABLE, words='sample\twords')
            self.assertEqual(code, 1, out)
            self.assertEqual(tree_hash(c.path), before)

    def test_44_N4_date_not_a_date_before_an_ok_after_today(self):
        for date in ('2026-02-30', '2026-12-04', '2027-01-01'):
            with self.subTest(date), Copy() as c:
                self.unchanged(c, SEALABLE, (44, 'date'), date=date)

    def test_44_words_empty_or_on_several_lines(self):
        for words in ('', '  ', 'two\nlines'):
            with self.subTest(words), Copy() as c:
                self.unchanged(c, SEALABLE, (44, 'words'), words=words)

    def test_M_unseal_removes_the_part_exactly_and_seals_again_to_the_same_fingerprint(self):
        with Copy() as c:
            p = c.path / SEALABLE
            before = p.read_bytes()
            self.sealed(c)
            first = p.read_bytes()
            self.assertEqual(sheet.unseal(p, out=io.StringIO()), 0)
            self.assertEqual(p.read_bytes(), before)
            self.sealed(c)
            self.assertEqual(p.read_bytes(), first)
            self.assertEqual(len((c.path / 'VALIDATIONS.md').read_text().splitlines()), 2)
            self.assertEqual(sheet.unseal(p, out=io.StringIO()), 0)
            self.assertEqual(sheet.unseal(p, out=io.StringIO()), 1)

    def test_S4_an_unsealed_sheet_with_a_seal_in_VALIDATIONS_is_a_draft_again(self):
        with Copy() as c:
            self.sealed(c)
            sheet.unseal(c.path / SEALABLE, out=io.StringIO())
            s = c.check(SEALABLE)
            self.assertEqual(s.failures, [])
            self.assertTrue(any(n[0] == 'info' and 'draft again' in n[4] for n in s.notes), s.notes)

    def reopen(self, c):
        self.assertEqual(sheet.unseal(c.path / SEALABLE, out=io.StringIO()), 0)

    def test_43_refuses_a_changed_sheet_whose_lists_kept_their_version(self):
        with Copy() as c:
            self.sealed(c)
            self.reopen(c)
            edit(c.path / SEALABLE, [('"Small Sample Unit"', '"Small Sample Unit two"')])
            self.unchanged(c, SEALABLE, (43, 'unchanged-version'))
            edit(c.path / SEALABLE, [('- Version: 1\n', '- Version: 2\n')])
            self.sealed(c)
            self.assertTrue((c.path / 'VALIDATIONS.md').read_text().endswith(', L1=2, "' + WORDS + '"\n'))
            self.assertEqual(c.check(SEALABLE).failures, [])

    def test_43_refuses_a_version_that_went_down(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Version: 1\n', '- Version: 3\n')])
            self.sealed(c)
            self.reopen(c)
            edit(c.path / SEALABLE, [('- Version: 3\n', '- Version: 2\n')])
            self.unchanged(c, SEALABLE, (43, 'down'))

    def test_43_refuses_over_a_line_without_its_form(self):
        with Copy() as c:
            self.sealed(c)
            self.reopen(c)
            edit(c.path / 'VALIDATIONS.md', [(', L1=1, ', ', L1 one, ')])
            self.unchanged(c, SEALABLE, (43, 'line-form'))

    def test_43_the_same_sheet_sealed_again_is_accepted(self):
        with Copy() as c:
            self.sealed(c)
            self.reopen(c)
            self.sealed(c)
            self.assertEqual(len((c.path / 'VALIDATIONS.md').read_text().splitlines()), 2)


APP_TEXTS_SEALABLE = """# Content sheet: Sample application texts that can be sealed, invented for the tests

- Sheet: application texts
- Format: 3
- Version: 1
- Last numbers: TX1 Q0
- Removed: none

## Texts

### Text TX1
- Text: "Sample text"
  - Origin: PROPOSED
- Shown: a sample place, invented for the tests
- Arnaud: ok (2026-12-05)

## Questions for Arnaud
"""


class TestSealWithoutLists(unittest.TestCase):
    """L: cell-types.md and app-texts.md carry "Version" in their head: their versions are written sheet=<n>."""

    def test_seal_check_and_seal_again(self):
        with Copy(()) as c:
            (c.path / AT).write_text(APP_TEXTS_SEALABLE)
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)
            self.assertRegex((c.path / 'VALIDATIONS.md').read_text(), r'^- app-texts\.md, 2026-12-05, sha256:[0-9a-f]{64}, sheet=1, "')
            self.assertEqual(c.check(AT).failures, [])
            sheet.unseal(c.path / AT, out=io.StringIO())
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)

    def test_L_43_a_changed_sheet_without_lists_is_sealed_again_once_its_version_is_raised(self):
        # Changed in this round: the first round asserted the refusal, as FORMAT.md then said (decision L).
        with Copy(()) as c:
            (c.path / AT).write_text(APP_TEXTS_SEALABLE)
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)
            p = c.path / AT
            sheet.unseal(p, out=io.StringIO())
            edit(p, [('"Sample text"', '"Sample text two"')])
            code, out = c.seal(AT)
            self.assertEqual(code, 1)
            self.assertIn('check 43.unchanged-version', out)
            edit(p, [('- Version: 1\n', '- Version: 2\n')])
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)
            self.assertIn(', sheet=2, ', (c.path / 'VALIDATIONS.md').read_text())


if __name__ == '__main__':
    unittest.main()
