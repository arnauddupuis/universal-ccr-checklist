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

"""Tests added after the second review of sheet.py (must-fix M1 to M3 of that review)."""
import importlib.util, os, pathlib, re, subprocess, sys, tempfile, unittest

ROOT = pathlib.Path(__file__).resolve().parents[3]
SCRIPT = pathlib.Path(os.environ.get('SHEET_UNDER_TEST', ROOT / 'tools/content/sheet.py'))   # as test_sheet.py does
FIXTURES = ROOT / 'tools/content/tests/fixtures'
spec = importlib.util.spec_from_file_location('sheet_under_test', SCRIPT)
sheet = importlib.util.module_from_spec(spec)
sys.modules['sheet_under_test'] = sheet
spec.loader.exec_module(sheet)


class Answered(unittest.TestCase):
    """M1: a question is answered only when its "Arnaud:" line holds words."""

    def test_what_is_not_an_answer(self):
        for line in (None, '', '   ', '?', '"?"', '"?" (chat, 2026-12-05)', '"" (chat, 2026-12-05)',
                     '" " (2026-12-05)', '? (chat, 2026-12-05)'):
            self.assertFalse(sheet.answered(line), repr(line))

    def test_what_is_an_answer(self):
        for line in ('ok (2026-12-05)', '"yes" (chat, 2026-12-05)', '"is it? yes" (chat, 2026-12-05)',
                     'I do not know'):
            self.assertTrue(sheet.answered(line), repr(line))


class View(unittest.TestCase):
    """M2 and M3: the view drops nothing that Arnaud must see."""

    def view(self, text):
        """The view of the sample unit sheet whose text is replaced by `text`."""
        with tempfile.TemporaryDirectory() as d:
            d = pathlib.Path(d)
            for f in FIXTURES.iterdir():
                if f.is_file(): (d / f.name).write_bytes(f.read_bytes())
            (d / 'sample-unit.md').write_text(text, encoding='utf-8')
            out = d / 'out.view.md'
            r = subprocess.run([sys.executable, '-I', '-B', str(SCRIPT), 'view', str(d / 'sample-unit.md'), str(out)],
                               cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            return out.read_text(encoding='utf-8')

    def test_a_decided_no_limit_is_shown(self):
        text = (FIXTURES / 'sample-unit.md').read_text(encoding='utf-8')
        decided = text.count('- Limit: none\n')
        self.assertGreater(decided, 0, 'the sample has no "Limit: none"')
        self.assertGreaterEqual(self.view(text).count('no limit'), decided)

    def test_the_hardware_of_a_limit_without_value_is_shown(self):
        text = (FIXTURES / 'sample-unit.md').read_text(encoding='utf-8')
        m = re.search(r'- Limit: \? \(Q\d+\)\n', text)
        self.assertIsNotNone(m, 'the sample has no undecided limit without a value')
        changed = text.replace(m.group(0), m.group(0) + '  - Hardware: O1\n', 1)
        self.assertIn('(hardware O1)', self.view(changed))


class ViewOfTexts(unittest.TestCase):
    """The reading copy of the application texts shows where the words of each text come from."""

    def test_the_origins_of_a_text_are_shown(self):
        with tempfile.TemporaryDirectory() as d:
            out = pathlib.Path(d) / 'v.md'
            r = subprocess.run([sys.executable, '-I', '-B', str(SCRIPT), 'view', str(FIXTURES / 'app-texts.md'), str(out)],
                               cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            view = out.read_text(encoding='utf-8')
        sheet_text = (FIXTURES / 'app-texts.md').read_text(encoding='utf-8')
        self.assertIn('Where the words come from', view)
        self.assertEqual('proposed wording' in view, '- Origin: PROPOSED' in sheet_text)
        for line in sheet_text.split('\n'):
            if line.startswith('  - Origin: REQ '):
                self.assertIn(line[len('  - Origin: '):].replace('|', '\\|'), view)


class ViewOfQuestions(unittest.TestCase):
    """The reading copy lists the questions that are still open first, and the answered ones in a table
    after them (asked by Arnaud on 2026-12-05, after his first answers on a real sheet)."""

    OPEN, DONE = '## Questions for Arnaud: still open', '## Questions for Arnaud: answered'

    def parts(self, text, general=None):
        """(the part of the open questions, the part of the answered ones) of the view of the sample
        application texts whose text is replaced by `text`. `general` is the list of general questions."""
        with tempfile.TemporaryDirectory() as d:
            d = pathlib.Path(d)
            (d / 'app-texts.md').write_text(text, encoding='utf-8')
            if general is not None:
                (d / 'docs/step-7').mkdir(parents=True)
                (d / 'docs/step-7/questions-for-arnaud.md').write_text(general, encoding='utf-8')
            out = d / 'out.view.md'
            self.assertEqual(sheet.view(d / 'app-texts.md', out, root=d), 0)
            view = out.read_text(encoding='utf-8')
        self.assertEqual(view.count(self.OPEN), 1, view)
        self.assertEqual(view.count(self.DONE), 1, view)
        self.assertLess(view.index(self.OPEN), view.index(self.DONE))
        return view[view.index(self.OPEN):view.index(self.DONE)], view[view.index(self.DONE):]

    def sample(self):
        text = (FIXTURES / 'app-texts.md').read_text(encoding='utf-8')
        self.assertIn('- Text: ? (Q1)\n', text)
        self.assertTrue(text.endswith('### Q1\n- About: TX3\n- Question: Sample question one, invented for the tests?\n- Arnaud:\n'))
        return text

    def decided(self, text):
        """The same sheet once the text that waited for Q1 is written: no "? (Q1)" is left."""
        return text.replace('- Text: ? (Q1)\n', '- Text: "Sample text three"\n  - Origin: PROPOSED\n  - Origin: ANSWER Q1\n')

    def test_a_question_without_answer_is_open(self):
        still_open, done = self.parts(self.sample())
        self.assertIn('still open (1)', still_open)
        self.assertIn('### Q1 (about TX3)', still_open)
        self.assertIn('Sample question one, invented for the tests?', still_open)
        self.assertIn('answered (0)', done)
        self.assertIn('None.', done)
        self.assertNotIn('Q1', done)

    def test_an_open_question_keeps_its_quotes(self):
        quote = 'REQ "The name under the icon is "CCR Checklist"."'
        text = self.sample().replace('invented for the tests?\n- Arnaud:\n', f'invented for the tests?\n  - Quote: {quote}\n- Arnaud:\n')
        self.assertIn(quote, text)
        still_open, _ = self.parts(text)
        self.assertIn(f'- {quote}', still_open)

    def test_a_marker_on_one_of_his_lines_keeps_the_question_open_as_seal_does(self):
        text = self.decided(self.sample())[:-1] + ' "a sample answer" (chat, 2026-12-05)\n'
        text = text.replace('- Arnaud: ok (2026-12-05)\n', '- Arnaud: wait for ? (Q1)\n')
        self.assertIn('- Arnaud: wait for ? (Q1)\n', text)
        still_open, done = self.parts(text)
        self.assertIn('- Answered, and "? (Q1)" is still written in: TX1', still_open)
        self.assertNotIn('Q1', done)

    def test_an_answered_question_is_in_the_table_with_his_words(self):
        text = self.decided(self.sample())[:-1] + ' "a sample | answer" (chat, 2026-12-05)\n'
        still_open, done = self.parts(text)
        self.assertIn('still open (0)', still_open)
        self.assertIn('None.', still_open)
        self.assertNotIn('Q1', still_open)
        self.assertIn('answered (1)', done)
        self.assertIn('| Q1 | TX3 | "a sample \\| answer" (chat, 2026-12-05) |', done)

    def test_an_answer_that_is_not_written_in_its_block_yet_keeps_the_question_open(self):
        text = self.sample()[:-1] + ' "a sample answer" (chat, 2026-12-05)\n'
        still_open, done = self.parts(text)
        self.assertIn('### Q1 (about TX3)', still_open)
        self.assertIn('- Answered, and "? (Q1)" is still written in: TX3', still_open)
        self.assertIn('- Arnaud: "a sample answer" (chat, 2026-12-05)', still_open)
        self.assertNotIn('Q1', done)

    def test_a_question_that_waits_for_an_answered_general_question_is_answered(self):
        text = self.decided(self.sample())
        text = text[:text.rindex('- Arnaud:\n')] + '- Waits for: F2\n- Arnaud:\n'
        general = '**F2. A sample general question?**\n\n- Arnaud: "a general answer" (chat, 2026-12-05)\n'
        still_open, done = self.parts(text, general)
        self.assertNotIn('Q1', still_open)
        self.assertIn('| Q1 | TX3 | "a general answer" (chat, 2026-12-05) (his answer to F2 in the general list) |', done)
        still_open, done = self.parts(text, '**F2. A sample general question?**\n\n- Arnaud:\n')
        self.assertIn('### Q1 (about TX3)', still_open)
        self.assertIn('- Waits for F2', still_open)
        self.assertNotIn('Q1', done)


if __name__ == '__main__':
    unittest.main()
