"""Tests of tools/lint/no_numeric_literals.py. Run from the repository root:

  python3 -I -B -m unittest discover -s tools/lint/tests

The Dart snippets below are INVENTED test fixtures: their numbers are no limit of anything.
"""
import importlib.util, pathlib, subprocess, sys, tempfile, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SCRIPT = ROOT / 'tools/lint/no_numeric_literals.py'
_spec = importlib.util.spec_from_file_location('no_numeric_literals', SCRIPT)
lint = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lint)


def found(source):
    return [literal for _, literal, _ in lint.literals(source)]


class Literals(unittest.TestCase):
    def test_every_form_of_a_number_in_the_code(self):
        self.assertEqual(found('final a = 75;'), ['75'])
        self.assertEqual(found('final a = 7_5;'), ['7_5'])
        self.assertEqual(found('final a = 0x4B;'), ['0x4B'])
        self.assertEqual(found('final a = 0X4b;'), ['0X4b'])
        self.assertEqual(found('final a = 75.0;'), ['75.0'])
        self.assertEqual(found('final a = .75;'), ['.75'])
        self.assertEqual(found('final a = 7.5e1;'), ['7.5e1'])
        self.assertEqual(found('final a = 75E-2;'), ['75E-2'])
        self.assertEqual(found('final a = -75;'), ['75'])
        self.assertEqual(found('f(x<75)'), ['75'])
        self.assertEqual(found('x.compareTo(y) < 0'), ['0'])

    def test_a_text_that_is_a_number(self):
        self.assertEqual(found("ExactDecimal.parse('75')"), ["'75'"])
        self.assertEqual(found('int.parse("7.5")'), ['"7.5"'])
        self.assertEqual(found("x = r'75';"), ["'75'"])
        self.assertEqual(found("x = '''75''';"), ["'''75'''"])
        self.assertEqual(found("x = ' 75 ';"), ["' 75 '"])
        self.assertEqual(found("x = '7' '5';"), ["'7'", "'5'"])

    def test_a_number_inside_an_interpolation(self):
        self.assertEqual(found("x = 'a ${75} b';"), ['75'])
        self.assertEqual(found("x = 'a ${f('75')} b';"), ["'75'"])
        self.assertEqual(found("x = 'a ${{1: 2}[1]} b';"), ['1', '2', '1'])

    def test_what_is_not_a_number(self):
        self.assertEqual(found('final utf8 = x1 + _2 + $r.$1;'), [])
        self.assertEqual(found("const k = 'cell-types.GR4';"), [])
        self.assertEqual(found("const k = 'R2D2'; const j = '75 mV';"), [])
        self.assertEqual(found('// 75 in a comment\n/// and 75 in a doc comment'), [])
        self.assertEqual(found('/* 75 /* nested 76 */ still 77 */ x'), [])
        self.assertEqual(found("x = '\\$75';"), [])
        self.assertEqual(found("x = r'${75}';"), [])
        self.assertEqual(found("x = 'it\\'s 75';"), [])
        self.assertEqual(found("x = list[i].length;"), [])

    def test_the_line_of_each_literal(self):
        self.assertEqual(lint.literals('a;\n  b = 75;\n'), [(2, '75', '  b = 75;')])


class Check(unittest.TestCase):
    def folder(self, files):
        root = pathlib.Path(tempfile.mkdtemp())
        self.addCleanup(lambda: subprocess.run(['rm', '-rf', str(root)], check=True))
        for name, text in files.items():
            path = root / 'lib/rules' / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding='utf-8')
        return root

    def test_a_literal_fails_and_names_its_place(self):
        root = self.folder({'a.dart': 'int f() => 75;\n'})
        messages, ok = lint.check('lib/rules', allowed=[], root=root)
        self.assertFalse(ok)
        self.assertEqual(messages, ['lib/rules/a.dart:1: 75: int f() => 75;'])

    def test_an_allowed_line_passes_and_the_same_literal_elsewhere_fails(self):
        allowed = [('lib/rules/a.dart', 'return 0;', '0', 'invented reason')]
        root = self.folder({'a.dart': 'f() {\n  return 0;\n}\n'})
        self.assertEqual(lint.check('lib/rules', allowed=allowed, root=root), ([], True))
        root = self.folder({'a.dart': 'f() {\n  return 0;\n}\ng() => 0;\n'})
        self.assertEqual(lint.check('lib/rules', allowed=allowed, root=root),
                         (['lib/rules/a.dart:4: 0: g() => 0;'], False))
        root = self.folder({'b.dart': 'f() {\n  return 0;\n}\n'})
        messages, ok = lint.check('lib/rules', allowed=allowed, root=root)
        self.assertFalse(ok)

    def test_an_allowed_literal_counts_once_per_entry(self):
        allowed = [('lib/rules/a.dart', 'return 0;', '0', 'invented reason')]
        root = self.folder({'a.dart': 'f() {\n  return 0;\n}\ng() {\n  return 0;\n}\n'})
        self.assertEqual(lint.check('lib/rules', allowed=allowed, root=root),
                         (['lib/rules/a.dart:5: 0: return 0;'], False))

    def test_a_stale_exception_fails(self):
        allowed = [('lib/rules/a.dart', 'return 0;', '0', 'invented reason')]
        root = self.folder({'a.dart': 'f() => x;\n'})
        messages, ok = lint.check('lib/rules', allowed=allowed, root=root)
        self.assertFalse(ok)
        self.assertIn('no line holds any more', messages[0])

    def test_no_file_is_a_failure(self):
        root = self.folder({})
        messages, ok = lint.check('lib/rules', allowed=[], root=root)
        self.assertFalse(ok)
        self.assertIn('nothing was checked', messages[0])

    def test_every_exception_gives_its_reason(self):
        for entry in lint.ALLOWED:
            self.assertEqual(len(entry), 4)
            self.assertTrue(entry[3].strip(), entry)

    def test_the_folder_of_the_rules_passes_and_a_literal_added_to_it_fails(self):
        result = subprocess.run([sys.executable, '-I', str(SCRIPT), 'lib/rules'], cwd=ROOT,
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        files = {p.relative_to(ROOT / 'lib/rules').as_posix(): p.read_text(encoding='utf-8')
                 for p in (ROOT / 'lib/rules').rglob('*.dart')}
        self.assertTrue(files)
        files['computed.dart'] += '\nfinal _limit = 75;\n'
        root = self.folder(files)
        messages, ok = lint.check('lib/rules', root=root)
        self.assertFalse(ok)
        self.assertEqual(len(messages), 1)
        self.assertRegex(messages[0], r'^lib/rules/computed\.dart:\d+: 75: final _limit = 75;$')


if __name__ == '__main__':
    unittest.main()
