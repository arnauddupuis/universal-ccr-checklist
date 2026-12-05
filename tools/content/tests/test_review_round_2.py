"""Tests added after the second review of sheet.py (must-fix M1 to M3 of that review)."""
import importlib.util, pathlib, re, subprocess, sys, tempfile, unittest

ROOT = pathlib.Path(__file__).resolve().parents[3]
SCRIPT = ROOT / 'tools/content/sheet.py'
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


if __name__ == '__main__':
    unittest.main()
