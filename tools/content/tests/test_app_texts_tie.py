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

"""The tie between the application texts sheet and the English texts of the application. Run from the repository root:

  python3 -I -B -m unittest discover -s tools/content/tests

Decision D115 (c) of docs/step-7/decisions.md (the map: docs/step-7/reviews/app-texts-1/map.md, sections 3 and 5): every
text of lib/l10n/app_en.arb goes on docs/content/app-texts.md, one Text block per key, named by the "Key" line of the
block, so that Arnaud validates it there; "ONE test that fails when an English ARB text and its block differ". This is
that test, on the REAL files, without Flutter:

- every block with a Key: its Text is the English text of that key, character for character, and its placeholders
  are those of the ARB text; the differences known today are the list KNOWN_DIFFERENCES below, each with its reason,
  and an entry of that list whose texts no longer differ fails;
- every key of app_en.arb is named by exactly one block, or listed in app_texts_keys_without_block.txt, beside this
  file, never both: the keys that have no block yet. The assembly of the wave empties that list.

Nothing in this test is a text of the application: every text it compares is read in the two files.
"""
import importlib.util, json, pathlib, sys, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SHEET = ROOT / 'docs/content/app-texts.md'
ARB = ROOT / 'lib/l10n/app_en.arb'
WITHOUT_BLOCK = HERE / 'app_texts_keys_without_block.txt'
_spec = importlib.util.spec_from_file_location('sheet_for_the_tie', ROOT / 'tools/content/sheet.py')
sheet = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sheet)

# The keys whose English text differs from the Text of their block today, each with its reason. An entry is removed
# by the round that makes the two texts the same.
KNOWN_DIFFERENCES = {
    # TX1 holds four statements, all kept by Arnaud (app-texts.md, Q1: "Keep all of them. I think it's enough.");
    # the application shows the first sentence only (lib/ui/disclaimer/disclaimer_screen.dart). A code round after
    # the sheet makes disclaimerText the text of TX1 (decision D115 (c) (4)).
    'disclaimerText': 'TX1',
}


def arb():
    """{key: (English text, [names of its placeholders])} of app_en.arb, in its order."""
    data = json.loads(ARB.read_text(encoding='utf-8'))
    return {k: (v, list((data.get('@' + k) or {}).get('placeholders') or {})) for k, v in data.items() if not k.startswith('@')}


def blocks():
    """[(block, key)] of the Text blocks of the real sheet that have a Key line, in the order of the sheet."""
    s = sheet.Sheet(SHEET, ROOT)
    s.raw_lines = SHEET.read_text(encoding='utf-8').split('\n')
    s.parse()
    return [(b, b.val('Key')) for b in s.by_type.get('text', []) if b.one('Key') is not None]


def listed():
    """The keys of app_texts_keys_without_block.txt, in its order (repeats kept, so that a repeat is seen)."""
    lines = WITHOUT_BLOCK.read_text(encoding='utf-8').split('\n')
    return [l.strip() for l in lines if l.strip() and not l.startswith('#')]


class TheTie(unittest.TestCase):
    def test_the_text_of_each_block_is_the_english_text_of_its_key(self):
        texts, seen = arb(), set()
        self.assertTrue(blocks())
        for b, key in blocks():
            with self.subTest(block=b.ident, key=key):
                self.assertIn(key, texts, f'{b.ident}: lib/l10n/app_en.arb has no key {key}')
                english, names = texts[key]
                mine = sheet.unquote(b.val('Text'))
                if key in KNOWN_DIFFERENCES:
                    self.assertEqual(KNOWN_DIFFERENCES[key], b.ident, f'{key} is a known difference of {KNOWN_DIFFERENCES[key]}')
                    self.assertNotEqual(mine, english, f'{b.ident} and {key} no longer differ: remove {key} from KNOWN_DIFFERENCES')
                    seen.add(key)
                else:
                    self.assertEqual(mine, english, f'{b.ident} ("Key: {key}") is not the English text of {key}')
                self.assertEqual(sorted(l.ident[1:-1] for l in b.get('Placeholder')), sorted(names),
                                 f'{b.ident}: its Placeholder lines are not the placeholders of {key}')
        self.assertEqual(set(KNOWN_DIFFERENCES) - seen, set(), 'a known difference that no block names')

    def test_every_key_has_one_block_or_is_listed_as_without_one(self):
        keys = list(arb())
        named = [key for _, key in blocks()]
        left = listed()
        self.assertEqual(sorted(k for k in set(named) if named.count(k) > 1), [], 'keys named by two blocks')
        self.assertEqual(sorted(k for k in set(left) if left.count(k) > 1), [], f'keys listed twice in {WITHOUT_BLOCK.name}')
        self.assertEqual(sorted(set(left) - set(keys)), [], f'keys of {WITHOUT_BLOCK.name} that app_en.arb does not have')
        self.assertEqual(sorted(set(left) & set(named)), [], f'keys of {WITHOUT_BLOCK.name} that a block names: remove them from the list')
        self.assertEqual(sorted(set(keys) - set(named) - set(left)), [],
                         f'keys of app_en.arb that no block names and that {WITHOUT_BLOCK.name} does not list')

    def test_each_english_text_is_a_message_whose_arguments_are_its_placeholders(self):
        """A drafter copies the English text into the part "## Interface texts", where check 3 of sheet.py reads its
        placeholders as the arguments of an ICU message (decision D115 (c) (3)): every text of app_en.arb must be read
        so, with exactly the placeholders that the ARB declares."""
        for key, (english, names) in arb().items():
            with self.subTest(key=key):
                self.assertEqual(sorted(sheet.icu_arguments(sheet.icu_message(english))), sorted(names))


# TEST FIXTURE, invented for the tests of TheTieFails, never a text of the application: a small sheet of application
# texts with one block in each part ("## Texts" and "## Interface texts"), a small app_en.arb and a small list of keys
# without a block. TX1 is the one known difference (FIXTURE_KNOWN), TX2 is tied to its key with one placeholder, and
# sampleListedKey has no block. TheTie passes on them, so that each test of TheTieFails changes one thing and sees it
# fail, whatever the real files hold today (the review of Task 0, docs/step-7/reviews/app-texts-1/task-0-review.md,
# "FIRST", points 1 and 2, and S1): the assembly that empties the list and the round that leaves no known difference
# need not touch them.
FIXTURE_SHEET = '''# Content sheet: Sample application texts, invented for the tests of the tie

- Sheet: application texts
- Format: 3
- Version: 1
- Last numbers: TX2 Q0
- Removed: none

## Texts

### Text TX1
- Key: sampleKnownKey
- Text: "Sample text of the sheet, invented for the tests"
  - Origin: PROPOSED
- Shown: a sample place, invented for the tests
- Arnaud:

## Interface texts

### Text TX2
- Key: sampleKeyedKey
- Text: "Sample text with {sample} inside, invented for the tests"
  - Origin: PROPOSED
- Shown: a sample screen, invented for the tests
- Placeholder {sample}: a sample value, invented for the tests
- Arnaud:

## Questions for Arnaud
'''
FIXTURE_ARB = {
    '@@locale': 'en',
    'sampleKnownKey': 'Sample text of the application, invented for the tests',
    'sampleKeyedKey': 'Sample text with {sample} inside, invented for the tests',
    '@sampleKeyedKey': {'placeholders': {'sample': {'type': 'String'}}},
    'sampleListedKey': 'Sample text without a block, invented for the tests',
}
FIXTURE_LIST = '# Sample list, invented for the tests\nsampleListedKey\n'
FIXTURE_EMPTY_LIST = '# Sample list, invented for the tests\n'
FIXTURE_KNOWN = {'sampleKnownKey': 'TX1'}


def fixture_sheet_with(block):
    """FIXTURE_SHEET with one more Text block, TX3, at the end of "## Interface texts" ([block]: its lines after
    its heading)."""
    return FIXTURE_SHEET.replace('- Last numbers: TX2 Q0', '- Last numbers: TX3 Q0').replace(
        '## Questions for Arnaud', f'### Text TX3\n{block}\n## Questions for Arnaud')


def fixture_arb_with(**changes):
    """FIXTURE_ARB with [changes], as the text of an ARB file."""
    return json.dumps(dict(FIXTURE_ARB, **changes), ensure_ascii=False)


class TheTieFails(unittest.TestCase):
    """The tie on the invented fixture above, changed in one place: each difference fails it. Nothing is written in
    the repository."""

    def run_tie(self, sheet_text=None, arb_text=None, without_block=None, known=None):
        import tempfile, unittest.mock as mock
        with tempfile.TemporaryDirectory() as d:
            d = pathlib.Path(d)
            (d / 'app-texts.md').write_text(sheet_text if sheet_text is not None else FIXTURE_SHEET, encoding='utf-8')
            (d / 'app_en.arb').write_text(arb_text if arb_text is not None else fixture_arb_with(), encoding='utf-8')
            (d / 'list.txt').write_text(without_block if without_block is not None else FIXTURE_LIST, encoding='utf-8')
            g = globals()
            with mock.patch.dict(g, {'SHEET': d / 'app-texts.md', 'ARB': d / 'app_en.arb', 'WITHOUT_BLOCK': d / 'list.txt',
                                     'KNOWN_DIFFERENCES': known if known is not None else FIXTURE_KNOWN}):
                result = unittest.TestResult()
                unittest.defaultTestLoader.loadTestsFromTestCase(TheTie).run(result)
                # The names of the tests of TheTie that failed, each once (a failed sub-test names its test).
                return list(dict.fromkeys(getattr(t, 'test_case', t)._testMethodName for t, _ in result.failures + result.errors))

    def test_the_real_files_pass(self):
        self.assertEqual(self.run_tie(SHEET.read_text(encoding='utf-8'), ARB.read_text(encoding='utf-8'),
                                      WITHOUT_BLOCK.read_text(encoding='utf-8'), KNOWN_DIFFERENCES), [])

    def test_the_fixture_passes(self):
        self.assertEqual(self.run_tie(), [])

    def test_the_end_state_of_the_wave_passes(self):
        """Every key named by a block, the list empty, no known difference: the state that the assembly and the code
        round of the disclaimer reach. The tie passes there."""
        sheet_text = fixture_sheet_with('- Key: sampleListedKey\n- Text: "Sample text without a block, invented for the tests"\n'
                                        '  - Origin: PROPOSED\n- Shown: a sample screen, invented for the tests\n- Arnaud:\n')
        arb_text = fixture_arb_with(sampleKnownKey='Sample text of the sheet, invented for the tests')
        self.assertEqual(self.run_tie(sheet_text, arb_text, FIXTURE_EMPTY_LIST, {}), [])

    def test_a_text_that_differs_by_one_character(self):
        self.assertEqual(FIXTURE_SHEET.count('inside, invented for the tests"\n'), 1)
        self.assertEqual(self.run_tie(FIXTURE_SHEET.replace('inside, invented for the tests"\n', 'inside, invented for the tests "\n')),
                         ['test_the_text_of_each_block_is_the_english_text_of_its_key'])

    def test_a_known_difference_that_no_longer_differs(self):
        self.assertEqual(self.run_tie(arb_text=fixture_arb_with(sampleKnownKey='Sample text of the sheet, invented for the tests')),
                         ['test_the_text_of_each_block_is_the_english_text_of_its_key'])

    def test_a_known_difference_named_for_another_block(self):
        self.assertEqual(self.run_tie(known={'sampleKnownKey': 'TX2'}),
                         ['test_the_text_of_each_block_is_the_english_text_of_its_key'])

    def test_a_known_difference_that_no_block_names(self):
        self.assertEqual(self.run_tie(known=dict(FIXTURE_KNOWN, sampleListedKey='TX3')),
                         ['test_the_text_of_each_block_is_the_english_text_of_its_key'])

    def test_a_difference_that_is_not_known(self):
        self.assertEqual(self.run_tie(known={}), ['test_the_text_of_each_block_is_the_english_text_of_its_key'])

    def test_placeholders_that_differ(self):
        failed = self.run_tie(arb_text=fixture_arb_with(**{'@sampleKeyedKey': {'placeholders': {'other': {}}}}))
        self.assertIn('test_the_text_of_each_block_is_the_english_text_of_its_key', failed)

    def test_a_placeholder_line_that_differs(self):
        self.assertEqual(self.run_tie(FIXTURE_SHEET.replace('- Placeholder {sample}:', '- Placeholder {other}:')),
                         ['test_the_text_of_each_block_is_the_english_text_of_its_key'])

    def test_a_block_that_names_a_key_that_app_en_arb_does_not_have(self):
        self.assertIn('test_the_text_of_each_block_is_the_english_text_of_its_key',
                      self.run_tie(FIXTURE_SHEET.replace('- Key: sampleKeyedKey', '- Key: sampleKeyInventedForTheTests')))

    def test_a_key_named_by_two_blocks(self):
        sheet_text = fixture_sheet_with('- Key: sampleKeyedKey\n- Text: "Sample text with {sample} inside, invented for the tests"\n'
                                        '  - Origin: PROPOSED\n- Shown: a sample screen, invented for the tests\n'
                                        '- Placeholder {sample}: a sample value, invented for the tests\n- Arnaud:\n')
        self.assertEqual(self.run_tie(sheet_text), ['test_every_key_has_one_block_or_is_listed_as_without_one'])

    def test_a_listed_key_that_has_a_block(self):
        self.assertEqual(self.run_tie(without_block=FIXTURE_LIST + 'sampleKeyedKey\n'),
                         ['test_every_key_has_one_block_or_is_listed_as_without_one'])

    def test_a_key_listed_twice(self):
        self.assertEqual(self.run_tie(without_block=FIXTURE_LIST + 'sampleListedKey\n'),
                         ['test_every_key_has_one_block_or_is_listed_as_without_one'])

    def test_a_key_without_block_that_is_not_listed(self):
        self.assertEqual(self.run_tie(without_block=FIXTURE_EMPTY_LIST),
                         ['test_every_key_has_one_block_or_is_listed_as_without_one'])

    def test_a_listed_key_that_app_en_arb_does_not_have(self):
        self.assertEqual(self.run_tie(without_block=FIXTURE_LIST + 'sampleKeyInventedForTheTests\n'),
                         ['test_every_key_has_one_block_or_is_listed_as_without_one'])


if __name__ == '__main__':
    unittest.main()
