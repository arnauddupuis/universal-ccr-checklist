"""Tests of tools/content/sheet.py. Run from the repository root:

  python3 -I -m unittest discover -s tools/content/tests

Every sheet and transcription of the fixtures folder is invented and says so: no text, number or rule
in them is about diving, and none is a shipped value. Where a fixture needs a sentence of REQUIREMENTS.md
or of docs/step-3/evidence/claims.json, it quotes a real one, because the script checks the quote
against the real file.

The three samples (one per kind of sheet) pass every check. Each test of TestEachCheck changes one
sample a little and asserts that exactly one numbered check fails: the one under test.
"""
import hashlib, importlib.util, io, pathlib, shutil, subprocess, sys, tempfile, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
FIX = HERE / 'fixtures'
_spec = importlib.util.spec_from_file_location('sheet', ROOT / 'tools/content/sheet.py')
sheet = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sheet)

UNIT, CT, AT, SEALABLE = 'sample-unit.md', 'cell-types.md', 'app-texts.md', 'sample-sealable.md'
ALL = (UNIT, CT, AT, SEALABLE)
DATE, WORDS = '2026-12-05', 'sample words of a validation, invented for the tests'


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
        return sheet.Sheet(self.path / name, ROOT).check()

    def seal(self, name, date=DATE, words=WORDS):
        out = io.StringIO()
        code = sheet.seal(self.path / name, date, words, root=ROOT, out=out)
        return code, out.getvalue()


def failed(name, *changes, files=ALL, raw=None):
    with Copy(files) as c:
        if raw: (c.path / name).write_bytes(raw(c.path.joinpath(name).read_bytes()))
        if changes: edit(c.path / name, changes)
        s = c.check(name)
        return {f[0] for f in s.failures}, s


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
            r = subprocess.run([sys.executable, '-I', 'tools/content/sheet.py', 'check', f'tools/content/tests/fixtures/{name}'],
                               cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertEqual(tree_hash(FIX), before)

    def test_check_prints_file_line_number_block_and_exits_1(self):
        with Copy() as c:
            edit(c.path / UNIT, [('- Text: "Sample step one"\n', '- Text: "Sample step uno"\n')])
            r = subprocess.run([sys.executable, '-I', 'tools/content/sheet.py', 'check', str(c.path / UNIT)],
                               cwd=ROOT, capture_output=True, text=True)
        self.assertEqual(r.returncode, 1)
        self.assertRegex(r.stdout, r'sample-unit\.md:\d+: check 13 \[R6\]: ')

    def test_the_sample_uses_the_claims_evidence_and_prints_what_it_found(self):
        got, s = failed(UNIT)
        self.assertTrue(any(n[0] == 'info' and n[1] == 12 and 'kiss-manual-r5' in n[4] for n in s.notes), s.notes)

    def test_a_printed_limit_line_of_a_column_counts_for_check_21(self):
        # The item SAMPLE S1.2 prints one limit; the Column C3 holds a Printed limit line for it too.
        got, s = failed(UNIT, ('  - Origin: ANSWER SAMPLE "Sample answer words"\n- Option V4.b: ? (Q2)\n  - Origin: PROPOSED\n'
                               '- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n',
                               '  - Origin: ANSWER SAMPLE "Sample answer words"\n- Option V4.b: ? (Q2)\n  - Origin: PROPOSED\n'))
        self.assertEqual(got, set(), s.failures)

    def test_other_forms_of_list_keys_pass_too(self):
        for changes in ([('- Shown after: L1\n  - Origin: PROPOSED\n', '- Shown after: ? (Q7)\n')],
                        [('- Shown after: L1\n', '- Shown after: L1, L3\n')],
                        [('- Title: ? (Q12)\n- Kind: checklist\n', '- Title: ? (Q12)\n- Kind: ? (Q12)\n')]):
            with self.subTest(changes):
                got, s = failed(UNIT, *changes)
                self.assertEqual(got, set(), s.failures)

    def test_forms_that_a_key_can_hold_only_once_per_sheet_pass_too(self):
        # Model: the "? (Qn)" forms of the two cell keys (the sample uses the numbers).
        got, s = failed(UNIT, ('- Cells allowed: 7, 11\n  - Origin: PROPOSED\n- Cells by default: 7\n  - Origin: ANSWER Q1\n',
                               '- Cells allowed: ? (Q1)\n- Cells by default: ? (Q1)\n'))
        self.assertEqual(got, set(), s.failures)


class TestEachCheck(unittest.TestCase):
    """One sheet per numbered check, built from a sample by a small change, that fails that check and no other."""

    def assertOnly(self, n, name, *changes, **kw):
        got, s = failed(name, *changes, **kw)
        self.assertEqual(got, {n}, '\n'.join(map(str, s.failures)))

    # ---- The file
    def test_1_space_at_the_end_of_a_line(self):
        self.assertOnly(1, UNIT, ('- Format: 2\n', '- Format: 2 \n'))

    def test_1_carriage_return(self):
        self.assertOnly(1, UNIT, raw=lambda b: b.replace(b'- Format: 2\n', b'- Format: 2\r\n'))

    def test_1_byte_order_mark_and_two_line_feeds_at_the_end(self):
        self.assertOnly(1, UNIT, raw=lambda b: b'\xef\xbb\xbf' + b)
        self.assertOnly(1, UNIT, raw=lambda b: b + b'\n')

    def test_1_not_utf8(self):
        self.assertOnly(1, UNIT, raw=lambda b: b.replace(b'Sample Unit', b'Sample \xffUnit'))

    def test_2_a_line_of_prose(self):
        self.assertOnly(2, UNIT, ('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c\nSome prose.\n'))

    def test_2_a_sub_line_after_an_empty_line(self):
        self.assertOnly(2, UNIT, ('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c\n\n  - Origin: PROPOSED\n'))

    def test_3_keys_out_of_order(self):
        self.assertOnly(3, UNIT, ('- Text: "Sample step one"\n- Source: as printed, SAMPLE S1.1\n- Step: mandatory\n- Value: none\n',
                                  '- Text: "Sample step one"\n- Source: as printed, SAMPLE S1.1\n- Value: none\n- Step: mandatory\n'))

    def test_3_a_key_of_no_table(self):
        self.assertOnly(3, AT, ('- Shown: a sample place, invented for the tests\n- Arnaud: ok (2026-12-05)\n',
                                '- Shown: a sample place, invented for the tests\n- Colour: blue\n- Arnaud: ok (2026-12-05)\n'))

    def test_3_parts_out_of_order(self):
        self.assertOnly(3, AT, ('## Texts\n', '## Questions for Arnaud\n\n## Texts\n'),
                        ('\n## Questions for Arnaud\n\n### Q1', '\n### Q1'))

    def test_4_grammar_of_a_value(self):
        self.assertOnly(4, UNIT, ('- Version: 2\n', '- Version: two\n'))

    def test_4_a_question_mark_without_its_question(self):
        self.assertOnly(4, UNIT, ('- Label V8: ? (Q4)\n', '- Label V8: ?\n'))

    def test_4_something_after_the_quoted_string(self):
        self.assertOnly(4, UNIT, ('- Label V2: "Sample label"\n', '- Label V2: "Sample label" and more\n'))

    def test_5_sheet_kind_and_format(self):
        self.assertOnly(5, UNIT, ('- Sheet: unit\n', '- Sheet: cell types\n'))
        self.assertOnly(5, CT, ('- Format: 2\n', '- Format: 3\n'))

    # ---- Identifiers
    def test_6_source_key_of_two_letters(self):
        self.assertOnly(6, UNIT, ('OTHER', 'OT', 'every'))

    def test_6_one_identifier_heads_two_value_lines(self):
        self.assertOnly(6, UNIT, ('- Value V1: text', '- Value V7: text'),
                        ('- Removed: R23, V9, V4.c\n', '- Removed: R23, V9, V4.c, V1\n'))

    def test_7_numbers_and_last_numbers(self):
        self.assertOnly(7, UNIT, ('R24 V9', 'R25 V9'))

    def test_7_used_and_removed(self):
        self.assertOnly(7, AT, ('- Removed: TX4\n', '- Removed: TX3, TX4\n'))

    def test_8_battery_that_does_not_exist(self):
        self.assertOnly(8, UNIT, ('battery B1, V', 'battery B9, V'))

    def test_8_cell_type_that_does_not_exist(self):
        self.assertOnly(8, CT, ('- Cell type: CT1\n', '- Cell type: CT7\n'))

    def test_9_text_that_does_not_exist_in_app_texts(self):
        self.assertOnly(9, UNIT, ('- Shows: TX2, TX1\n', '- Shows: TX2, TX9\n'))

    def test_9_other_sheet_missing_is_not_checked_and_does_not_fail(self):
        got, s = failed(UNIT, files=(UNIT, CT))
        self.assertEqual(got, set(), s.failures)
        self.assertTrue(any(n[0] == 'not checked' and n[1] == 9 for n in s.notes), s.notes)

    # ---- Sources and texts
    def test_10_sha256_not_64_hexadecimal_digits(self):
        self.assertOnly(10, UNIT, ('0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
                                   '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcde'))

    def test_10_file_missing(self):
        self.assertOnly(10, SEALABLE, ('fixtures/sample-document.txt', 'fixtures/no-such-document.txt'))

    def test_11_address_that_does_not_resolve(self):
        self.assertOnly(11, UNIT, ('- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: info when below 7 mV\n',
                                   '- Printed limit: SAMPLE S1.2 "(sample bound 9)"\n- Limit: info when below 7 mV\n'))

    def test_12_quote_not_in_the_claims(self):
        self.assertOnly(12, UNIT, ('Jetsam/Orca Spirit manual R.5', 'Jetsam/Orca Spirit manual R.6', 'every'))

    def test_12_quote_not_in_the_transcription(self):
        self.assertOnly(12, UNIT, ('Sample quoted sentence of the other document.', 'Sample quoted sentence of no document.', 'every'),
                        ('  - Origin: PRINTED M2\n', '  - Origin: PROPOSED\n'))

    def test_13_as_printed_text_differs(self):
        self.assertOnly(13, UNIT, ('- Text: "Sample step one"\n', '- Text: "Sample step uno"\n'))

    def test_13_placeholder_against_underscores(self):
        self.assertOnly(13, UNIT, ('reads {V2} units.', 'reads {V2} {V2} units.'))

    def test_14_printed_line_differs(self):
        self.assertOnly(14, UNIT, ('- Printed: SAMPLE S1.5 "Sample step five"\n', '- Printed: SAMPLE S1.5 "Sample step 5"\n'))

    def test_15_merged_without_a_req_or_answer_origin(self):
        self.assertOnly(15, UNIT, ('  - Origin: ANSWER Q1\n  - Origin: PRINTED SAMPLE S1.1\n', '  - Origin: PRINTED SAMPLE S1.1\n'))

    def test_15_changed_without_its_printed_line(self):
        self.assertOnly(15, UNIT, ('- Printed: SAMPLE S1.3 "Sample stepp three"\n', ''))

    def test_16_short_text_not_the_text_of_its_origin(self):
        self.assertOnly(16, UNIT, ('- Name: "Sample Unit"\n  - Origin: PROPOSED\n',
                                   '- Name: "Sample Unit"\n  - Origin: PRINTED SAMPLE other "Sample Form For The Sheet Tests"\n'))

    def test_16_short_text_without_origin(self):
        self.assertOnly(16, UNIT, ('- Label V5: "Sample cells"\n  - Origin: PROPOSED\n', '- Label V5: "Sample cells"\n'))

    def test_17_req_quote_not_in_requirements(self):
        self.assertOnly(17, UNIT, ('  - Origin: REQ "The name under the icon is "CCR Checklist"."\n',
                                   '  - Origin: REQ "The name under the icon is "CCR Checklist"!"\n'))

    def test_17_answer_of_the_plan_that_does_not_exist(self):
        self.assertOnly(17, UNIT, ('  - Origin: ANSWER A26 b\n', '  - Origin: ANSWER A26 q\n'))

    def test_17_proposed_default_that_does_not_exist(self):
        self.assertOnly(17, UNIT, ('  - Origin: ANSWER P30\n', '  - Origin: ANSWER P99\n'))

    def test_17_answer_to_a_question_not_answered(self):
        self.assertOnly(17, UNIT, ('- Arnaud: Sample answer, invented for the tests.\n', '- Arnaud:\n'))

    def test_17_history_date_that_does_not_exist(self):
        self.assertOnly(17, UNIT, ('ANSWER R7 2026-12-04', 'ANSWER R7 2026-12-03'))

    def test_17_answer_not_in_the_transcription(self):
        self.assertOnly(17, UNIT, ('  - Quote: ANSWER SAMPLE "Sample answer words"\n', '  - Quote: ANSWER SAMPLE "Sample reply"\n'))

    def test_17_missing_origin(self):
        self.assertOnly(17, CT, ('- Value: 43\n  - Origin: PROPOSED\n', '- Value: 43\n'))

    def test_18_placeholder_that_names_no_value_of_the_row(self):
        self.assertOnly(18, UNIT, ('{V5.2}', '{V6.2}'))

    # ---- Nothing dropped
    def test_19_piece_of_an_item_left_on_no_row(self):
        self.assertOnly(19, UNIT, ('- Item: SAMPLE S1.4 part "Sample piece two."\n', '- Item: SAMPLE S1.4 part "Sample piece"\n'))

    def test_19_item_cited_as_a_whole_and_by_a_piece(self):
        self.assertOnly(19, UNIT, ('- Item: SAMPLE S1.4 part "Sample piece two."\n- Kept: ? (Q8)\n',
                                   '- Item: SAMPLE S1.4 part "Sample piece two."\n- Kept: ? (Q8)\n- Arnaud:\n\n### N3\n'
                                   '- Item: SAMPLE S1.4\n- Printed: SAMPLE S1.4 "Sample piece one. Sample piece two."\n- Kept: ? (Q8)\n'),
                        ('- About: N1\n', '- About: N1, N3\n'), ('M2 N2\n', 'M2 N3\n'))

    def test_20_header_field_cited_nowhere(self):
        self.assertOnly(20, UNIT, ('- Text: "Sample name:"\n- Source: as printed, SAMPLE header "Sample name:"\n',
                                   '- Text: "Sample name"\n- Source: as printed, SAMPLE header "Sample name"\n'))

    def test_21_printed_limit_missing(self):
        self.assertOnly(21, UNIT, ('- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n- Limit: info when below 7 mV\n',
                                   '- Limit: info when below 7 mV\n'), ('  - Origin: ANSWER SAMPLE "Sample answer words"\n- Option V4.b: ? (Q2)\n  - Origin: PROPOSED\n'
                                   '- Printed limit: SAMPLE S1.2 "(sample bound 7)"\n',
                                   '  - Origin: ANSWER SAMPLE "Sample answer words"\n- Option V4.b: ? (Q2)\n  - Origin: PROPOSED\n'))

    def test_21_printed_limit_with_only_none_without_origin(self):
        self.assertOnly(21, UNIT, ('- Limit: none\n  - Origin: PROPOSED\n- Duration: none\n- Hardware: always\n- Arnaud:\n\n### Section S2',
                                   '- Limit: none\n- Duration: none\n- Hardware: always\n- Arnaud:\n\n### Section S2'))

    def test_22_printed_duration_missing(self):
        self.assertOnly(22, UNIT, ('- Printed duration: SAMPLE S1.2 "sample wait 17"\n', ''))

    def test_23_values_to_write_and_no_value(self):
        self.assertOnly(23, UNIT, ('- Value: none\n  - Origin: PROPOSED\n', '- Value: none\n'))

    # ---- Rows
    def test_24_a_reminder_row_with_a_tick(self):
        self.assertOnly(24, UNIT, ('- Source: as printed, OTHER S1.1\n- Hardware: always\n',
                                   '- Source: as printed, OTHER S1.1\n- Step: mandatory\n- Hardware: always\n'))

    def test_24_a_step_in_a_reminder_list(self):
        self.assertOnly(24, UNIT, ('- Kind: note\n- Parent: R20\n- Text: "Sample reminder note"', '- Kind: step\n- Text: "Sample reminder note"'))

    def test_24_a_worksheet_row_in_a_reminder_list(self):
        self.assertOnly(24, UNIT, ('- Kind: note\n- Parent: R20\n- Text: "Sample reminder note"\n- Source: new\n- Why: invented for the tests\n'
                                   '  - Origin: PROPOSED\n', '- Kind: worksheet\n- Worksheet: W1\n'))

    def test_24_a_header_row_after_the_first_section(self):
        self.assertOnly(24, UNIT, ('- Field: buddy\n- Arnaud:\n\n### Section S1\n- Title: none\n- Arnaud:\n\n#### R6',
                                   '- Field: buddy\n- Arnaud:\n\n#### R6'),
                        ('\n#### R5\n', '\n### Section S1\n- Title: none\n- Arnaud:\n\n#### R5\n'))

    def test_25_step_without_duration(self):
        self.assertOnly(25, UNIT, ('- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n',
                                   '- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n'))

    def test_26_parent_after_the_row(self):
        self.assertOnly(26, UNIT, ('- Parent: R8\n- Text: "A. Sample sub one"', '- Parent: R14\n- Text: "A. Sample sub one"'))

    def test_26_sub_step_under_a_step_without_step(self):
        self.assertOnly(26, UNIT, ('- Source: as printed, SAMPLE S1.3 sub "A. Sample sub one"\n- Step: none\n',
                                   '- Source: as printed, SAMPLE S1.3 sub "A. Sample sub one"\n'))

    def test_27_sub_step_without_its_own_tick_has_a_value(self):
        self.assertOnly(27, UNIT, ('- Step: none\n', '- Step: none\n- Value: none\n'))

    def test_27_sub_step_with_its_own_tick_is_written_like_a_step(self):
        self.assertOnly(27, UNIT, ('- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n- Hardware: always\n- Arnaud:\n\n#### R11',
                                   '- Step: mandatory\n- Value: none\n- Limit: none\n- Duration: none\n- Arnaud:\n\n#### R11'))

    def test_28_value_without_label(self):
        self.assertOnly(28, UNIT, ('- Label V7: none\n', ''))

    def test_28_millivolts_not_per_cell(self):
        self.assertOnly(28, UNIT, ('cell millivolts in air, mV, required, per cell', 'cell millivolts in air, mV, required'),
                        ('{V5.2}', '{V5}'))

    def test_28_unit_not_allowed_for_the_type(self):
        self.assertOnly(28, UNIT, ('- Value V1: text, none, optional\n', '- Value V1: text, bar, optional\n'))

    def test_29_two_limit_lines_on_a_row_without_value(self):
        self.assertOnly(29, UNIT, ('- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n',
                                   '- Text: "Sample step seven"\n- Source: as printed, SAMPLE S1.7\n- Step: mandatory\n- Value: none\n- Limit: none\n- Limit: none\n'))

    def test_29_limit_without_origin(self):
        self.assertOnly(29, UNIT, ('- Limit V5: info when at or below 23 mV\n  - Origin: PROPOSED\n', '- Limit V5: info when at or below 23 mV\n'))

    def test_30_rule_that_compares_a_value_with_a_column(self):
        self.assertOnly(30, UNIT, ('- Rule: info when V2 below V3\n', '- Rule: info when V5 below V2\n'))

    def test_31_maximum_with_keep_going(self):
        self.assertOnly(31, UNIT, ('11 min, minimum, keep going yes', '11 min, maximum, keep going yes'))

    def test_31_default_of_the_wrong_kind(self):
        self.assertOnly(31, UNIT, ('default, minimum, keep going no', 'default, maximum, keep going no'))

    def test_31_default_not_checked_without_cell_types(self):
        got, s = failed(UNIT, files=(UNIT, AT))
        self.assertEqual(got, set(), s.failures)
        self.assertTrue(any(n[0] == 'not checked' and n[1] == 31 for n in s.notes), s.notes)

    def test_32_hardware_option_that_does_not_exist(self):
        self.assertOnly(32, UNIT, ('- Hardware: not O1\n- Fills', '- Hardware: not O7\n- Fills'))

    def test_33_column_filled_at_no_step(self):
        self.assertOnly(33, UNIT, ('- Fills: W1 C1, C2\n', '- Fills: W1 C2\n'), ('{C1}, {C2.2}', '{C2}, {C2.2}'))

    def test_34_rows_out_of_the_order_of_their_source(self):
        self.assertOnly(34, UNIT, ('- Place: moved\n  - Origin: ANSWER R7 2026-12-04\n', ''), ('- Place: ? (Q6)\n', ''))

    def test_34_moved_without_origin(self):
        self.assertOnly(34, UNIT, ('- Place: moved\n  - Origin: ANSWER R7 2026-12-04\n', '- Place: moved\n'))

    def test_35_cells_by_default_not_allowed(self):
        self.assertOnly(35, UNIT, ('- Cells by default: 7\n', '- Cells by default: 43\n'))

    def test_35_source_cited_and_not_in_made_from(self):
        self.assertOnly(35, UNIT, ('- Made from: SAMPLE, OTHER\n', '- Made from: SAMPLE\n'))

    # ---- Questions and answers
    def test_36_question_whose_about_does_not_name_the_block(self):
        self.assertOnly(36, UNIT, ('- About: S3, L2\n', '- About: R20, L2\n'))

    def test_37_history_line_without_its_form(self):
        self.assertOnly(37, UNIT, ('- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"\n- Arnaud: ok',
                                   '- History: 2026-12-04 sample change\n- Arnaud: ok'))

    def test_37_ok_on_a_block_that_holds_a_question_mark(self):
        self.assertOnly(37, UNIT, ('- Title: ? (Q7)\n- Arnaud:\n', '- Title: ? (Q7)\n- Arnaud: ok (2026-12-05)\n'))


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
            s = c.check(SEALABLE)
            self.assertEqual(s.failures, [])

    def test_44_seal_from_the_command_line(self):
        with Copy() as c:
            r = subprocess.run([sys.executable, '-I', 'tools/content/sheet.py', 'seal', str(c.path / SEALABLE),
                                '--date', DATE, '--words', WORDS], cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
            r = subprocess.run([sys.executable, '-I', 'tools/content/sheet.py', 'check', str(c.path / SEALABLE)],
                               cwd=ROOT, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stdout)

    def sealed(self, c):
        code, out = c.seal(SEALABLE)
        self.assertEqual(code, 0, out)

    def test_38_something_after_the_three_keys(self):
        with Copy() as c:
            self.sealed(c)
            with open(c.path / SEALABLE, 'a') as f: f.write('- Note: sample\n')
            self.assertEqual({f[0] for f in c.check(SEALABLE).failures}, {38})

    def test_38_fingerprint_of_a_sheet_changed_after_its_seal(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / SEALABLE, [('"Small Sample Unit"', '"Small Sample Unit two"')])
            self.assertEqual({f[0] for f in c.check(SEALABLE).failures}, {38})

    def test_38_sealed_sheet_with_an_open_block(self):
        with Copy() as c:
            self.sealed(c)
            text = (c.path / SEALABLE).read_text()
            body, part = text.split('\n## Validation\n')
            body = body.replace('- Arnaud: ok (2026-12-05)\n\n## Model', '- Arnaud:\n\n## Model') + '\n'
            fp = hashlib.sha256(body.encode()).hexdigest()
            part = part.replace(part.split('sha256:')[1].strip(), fp)
            (c.path / SEALABLE).write_text(body + '## Validation\n' + part)
            v = (c.path / 'VALIDATIONS.md').read_text()
            (c.path / 'VALIDATIONS.md').write_text(v.replace(v.split('sha256:')[1].split(',')[0], fp))
            self.assertEqual({f[0] for f in c.check(SEALABLE).failures}, {38})

    def test_39_validations_line_differs(self):
        with Copy() as c:
            self.sealed(c)
            edit(c.path / 'VALIDATIONS.md', [(', 2026-12-05, ', ', 2026-12-06, ')])
            self.assertEqual({f[0] for f in c.check(SEALABLE).failures}, {39})

    def test_39_no_validations_line(self):
        with Copy() as c:
            self.sealed(c)
            (c.path / 'VALIDATIONS.md').unlink()
            self.assertEqual({f[0] for f in c.check(SEALABLE).failures}, {39})

    def unchanged(self, c, name, n, **kw):
        before = tree_hash(c.path)
        code, out = c.seal(name, **kw)
        self.assertEqual(code, 1)
        self.assertIn(f'check {n}', out)
        self.assertEqual(tree_hash(c.path), before, 'a refused seal wrote something')

    def test_40_refuses_a_sheet_already_sealed(self):
        with Copy() as c:
            self.sealed(c)
            self.unchanged(c, SEALABLE, 40)

    def test_41_refuses_a_sheet_that_fails_a_check(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Text: "Small sample step"\n', '- Text: "Small sample stop"\n')])
            self.unchanged(c, SEALABLE, 41)

    def test_41_refuses_a_sheet_with_a_check_not_checked(self):
        with Copy((SEALABLE,)) as c:
            edit(c.path / SEALABLE, [('- Hardware: always\n- Arnaud: ok', '- Hardware: always\n- Shows: TX1\n- Arnaud: ok')])
            self.assertEqual(c.check(SEALABLE).failures, [])
            self.unchanged(c, SEALABLE, 41)

    def test_42_refuses_the_sample_that_holds_questions_and_open_blocks(self):
        with Copy() as c:
            self.unchanged(c, UNIT, 42)

    def test_42_refuses_an_open_block(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Arnaud: ok (2026-12-05)\n\n## Model', '- Arnaud: sample remark\n\n## Model')])
            self.unchanged(c, SEALABLE, 42)

    def test_42_refuses_an_unanswered_question(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Cells by default: 7\n  - Origin: ANSWER Q1\n', '- Cells by default: 7\n  - Origin: PROPOSED\n'),
                                     ('- Arnaud: Sample answer, invented for the tests.\n', '- Arnaud:\n')])
            self.unchanged(c, SEALABLE, 42)

    def reopen(self, c):
        """Remove the part ## Validation, as "Changing a sealed sheet" says. The line of VALIDATIONS.md stays."""
        p = c.path / SEALABLE
        p.write_bytes(p.read_bytes().split(b'\n## Validation\n')[0])

    def test_43_refuses_a_changed_sheet_whose_lists_kept_their_version(self):
        with Copy() as c:
            self.sealed(c)
            self.reopen(c)
            edit(c.path / SEALABLE, [('"Small Sample Unit"', '"Small Sample Unit two"')])
            self.unchanged(c, SEALABLE, 43)
            edit(c.path / SEALABLE, [('- Version: 1\n', '- Version: 2\n')])
            code, out = c.seal(SEALABLE)
            self.assertEqual(code, 0, out)
            self.assertTrue((c.path / 'VALIDATIONS.md').read_text().endswith(', L1=2, "' + WORDS + '"\n'))
            self.assertEqual(c.check(SEALABLE).failures, [])

    def test_43_refuses_a_version_that_went_down(self):
        with Copy() as c:
            edit(c.path / SEALABLE, [('- Version: 1\n', '- Version: 3\n')])
            self.sealed(c)
            self.reopen(c)
            edit(c.path / SEALABLE, [('- Version: 3\n', '- Version: 2\n')])
            self.unchanged(c, SEALABLE, 43)

    def test_43_the_same_sheet_sealed_again_is_accepted(self):
        with Copy() as c:
            self.sealed(c)
            self.reopen(c)
            code, out = c.seal(SEALABLE)
            self.assertEqual(code, 0, out)
            self.assertEqual(len((c.path / 'VALIDATIONS.md').read_text().splitlines()), 2)


APP_TEXTS_SEALABLE = """# Content sheet: Sample application texts that can be sealed, invented for the tests

- Sheet: application texts
- Format: 2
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
    """cell-types.md and app-texts.md have no list: their versions are written "-"."""

    def test_seal_check_and_seal_again(self):
        with Copy(()) as c:
            (c.path / AT).write_text(APP_TEXTS_SEALABLE)
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)
            self.assertRegex((c.path / 'VALIDATIONS.md').read_text(), r'^- app-texts\.md, 2026-12-05, sha256:[0-9a-f]{64}, -, "')
            self.assertEqual(c.check(AT).failures, [])
            p = c.path / AT
            p.write_bytes(p.read_bytes().split(b'\n## Validation\n')[0])
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)

    def test_43_a_changed_sheet_without_lists_is_refused(self):
        # FORMAT.md, check 43, read literally: no list can have a higher version, so the change is refused.
        with Copy(()) as c:
            (c.path / AT).write_text(APP_TEXTS_SEALABLE)
            code, out = c.seal(AT)
            self.assertEqual(code, 0, out)
            p = c.path / AT
            p.write_bytes(p.read_bytes().split(b'\n## Validation\n')[0].replace(b'"Sample text"', b'"Sample text two"'))
            code, out = c.seal(AT)
            self.assertEqual(code, 1)
            self.assertIn('check 43', out)


if __name__ == '__main__':
    unittest.main()
