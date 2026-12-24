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

"""Tests of tools/license_headers.py. Run from the repository root:

  python3 -I -B -m unittest discover -s tools/tests

PLAT-29, REQUIREMENTS.md line 34: "The copyright owner is Arnaud Dupuis."; the part of it that Arnaud's answer
to question U11 settles (docs/step-7/questions-for-arnaud.md, 2026-12-23: "both, starting 2026, yes for the
Apache header"): every source file gets the Apache header.

The repositories below are throwaway ones in a temporary folder, with a copy of the real LICENSE; their
NOTICE and their source files are INVENTED test fixtures.
"""
import importlib.util, pathlib, shutil, subprocess, sys, tempfile, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SCRIPT = ROOT / 'tools/license_headers.py'
_spec = importlib.util.spec_from_file_location('license_headers', SCRIPT)
lh = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lh)

# TEST FIXTURE: a copyright line of an invented NOTICE.
FIXTURE_COPYRIGHT = 'Copyright 1999 Fixture Owner'
# TEST FIXTURE: an invented NOTICE.
FIXTURE_NOTICE = f'Fixture Application\n{FIXTURE_COPYRIGHT}\n'


def fixture_notice_lines():
    """The notice of the real LICENSE with the copyright line of the invented NOTICE."""
    with tempfile.TemporaryDirectory() as folder:
        root = pathlib.Path(folder)
        shutil.copy(ROOT / 'LICENSE', root / 'LICENSE')
        (root / 'NOTICE').write_text(FIXTURE_NOTICE, encoding='utf-8')
        return lh.notice(root)


class Notice(unittest.TestCase):
    def test_the_appendix_of_license_whole_with_the_copyright_line_of_notice(self):
        lines = fixture_notice_lines()
        licence = (ROOT / 'LICENSE').read_text(encoding='utf-8').split('\n')
        start = licence.index('   Copyright [yyyy] [name of copyright owner]')
        end = licence.index('   limitations under the License.')
        self.assertEqual(lines[0], FIXTURE_COPYRIGHT)
        self.assertEqual(lines[1:], [line[3:] for line in licence[start + 1:end + 1]])
        self.assertIn('    http://www.apache.org/licenses/LICENSE-2.0', lines)
        self.assertEqual(lines[-1], 'limitations under the License.')

    def test_the_real_notice_gives_the_copyright_line_of_his_answer(self):
        # U11, "starting 2026"; REQUIREMENTS.md line 34: "The copyright owner is Arnaud Dupuis." (PLAT-29)
        self.assertEqual(lh.notice(ROOT)[0], 'Copyright 2026 Arnaud Dupuis')

    def test_a_notice_without_one_copyright_line_is_refused(self):
        with tempfile.TemporaryDirectory() as folder:
            root = pathlib.Path(folder)
            shutil.copy(ROOT / 'LICENSE', root / 'LICENSE')
            for text in ('Fixture Application\n', f'{FIXTURE_COPYRIGHT}\n{FIXTURE_COPYRIGHT}\n'):
                (root / 'NOTICE').write_text(text, encoding='utf-8')
                with self.assertRaises(SystemExit):
                    lh.notice(root)

    def test_a_license_without_the_appendix_is_refused(self):
        with tempfile.TemporaryDirectory() as folder:
            root = pathlib.Path(folder)
            (root / 'LICENSE').write_text('Fixture licence\n', encoding='utf-8')
            (root / 'NOTICE').write_text(FIXTURE_NOTICE, encoding='utf-8')
            with self.assertRaises(SystemExit):
                lh.notice(root)


class Kinds(unittest.TestCase):
    def test_the_covered_kinds(self):
        for path, mark in [
            ('lib/main.dart', '//'), ('lib/ui/about/x.dart', '//'), ('test/ui/x_test.dart', '//'),
            ('integration_test/x_test.dart', '//'), ('tools/x/y.dart', '//'),
            ('tools/gate.py', '#'), ('tools/content/tests/test_sheet.py', '#'),
            ('tools/check.sh', '#'),
            ('android/app/build.gradle.kts', '//'), ('android/settings.gradle.kts', '//'),
            ('android/app/src/main/kotlin/a/MainActivity.kt', '//'),
            ('lib/data/db/schema.drift', '--'),
            ('tools/workflows/a-round.js', '//'),
            # A Dart file written by hand in a kept folder is a source file (decision D121 (d); the review of U11, S2).
            ('test/data/db/kept/kept_file_test.dart', '//'), ('test/data/format/kept/x.dart', '//'),
        ]:
            self.assertEqual(lh.mark_of(path), mark, path)

    def test_the_kinds_left_out(self):
        for path in [
            'lib/data/db/app_database.g.dart', 'lib/data/db/schema_versions.g.dart',
            'lib/l10n/app_localizations.dart', 'lib/l10n/app_localizations_fr.dart',
            'test/data/db/generated/schema_v1.dart',
            # The kept data files: of no covered kind (decisions D30, D31).
            'test/data/db/kept/closed_runs_v1.sqlite', 'test/data/format/kept/app-texts.json',
            'assets/checklists/sidewinder.json', 'drift_schemas/app_database/drift_schema_v1.json',
            'lib/l10n/app_en.arb', 'pubspec.yaml', 'android/app/src/main/AndroidManifest.xml',
            'linux/runner/main.cc', 'linux/CMakeLists.txt',
            'docs/step-7/k14-device-probe/signs.sh', 'docs/x.py',
            'input_data/x.py', '.claude/skills/genymotion/x.sh',
            'build/x.dart', 'LICENSE', 'NOTICE', 'README.md', 'CLAUDE.md', 'REQUIREMENTS.md',
            'tools/workflows/sub/x.js', 'lib/x.js', 'lib/data/db/other.drift', 'test/x.py',
            'tools/content/tests/app_texts_keys_without_block.txt',
        ]:
            self.assertIsNone(lh.mark_of(path), path)


class Placement(unittest.TestCase):
    def setUp(self):
        self.notice = fixture_notice_lines()

    def h(self, mark):
        return '\n'.join(lh.header(self.notice, mark))

    def test_the_header_in_each_comment_form(self):
        for mark in ('//', '#', '--'):
            lines = lh.header(self.notice, mark)
            self.assertEqual(lines[0], f'{mark} {FIXTURE_COPYRIGHT}')
            self.assertEqual(lines[1], mark)
            self.assertIn(f'{mark}     http://www.apache.org/licenses/LICENSE-2.0', lines)
            self.assertEqual(len(lines), len(self.notice))

    def test_at_the_top_then_one_blank_line(self):
        self.assertEqual(lh.with_header("import 'a.dart';\n", '//', self.notice),
                         self.h('//') + "\n\nimport 'a.dart';\n")
        self.assertEqual(lh.with_header('package a\n', '//', self.notice), self.h('//') + '\n\npackage a\n')
        self.assertEqual(lh.with_header('-- schema\n', '--', self.notice), self.h('--') + '\n\n-- schema\n')

    def test_after_a_shebang_and_an_encoding_line(self):
        self.assertEqual(lh.with_header('#!/bin/bash\nset -e\n', '#', self.notice),
                         '#!/bin/bash\n' + self.h('#') + '\n\nset -e\n')
        self.assertEqual(lh.with_header('#!/usr/bin/env python3\n# -*- coding: utf-8 -*-\n"""Doc."""\n', '#',
                                        self.notice),
                         '#!/usr/bin/env python3\n# -*- coding: utf-8 -*-\n' + self.h('#') + '\n\n"""Doc."""\n')
        self.assertEqual(lh.with_header('# coding=utf-8\nx = 1\n', '#', self.notice),
                         '# coding=utf-8\n' + self.h('#') + '\n\nx = 1\n')
        # An encoding line is a thing of Python only, and a comment further down is no encoding line.
        self.assertEqual(lh.with_header('// coding: x\n', '//', self.notice), self.h('//') + '\n\n// coding: x\n')
        self.assertEqual(lh.with_header('x = 1\n# coding: utf-8\n', '#', self.notice),
                         self.h('#') + '\n\nx = 1\n# coding: utf-8\n')

    def test_no_second_blank_line_and_an_empty_file(self):
        self.assertEqual(lh.with_header('\nx = 1\n', '#', self.notice), self.h('#') + '\n\nx = 1\n')
        self.assertEqual(lh.with_header('', '#', self.notice), self.h('#') + '\n')
        self.assertEqual(lh.with_header('#!/bin/sh\n', '#', self.notice), '#!/bin/sh\n' + self.h('#') + '\n')
        self.assertEqual(lh.with_header('#!/bin/sh', '#', self.notice), '#!/bin/sh\n' + self.h('#') + '\n')

    def test_the_line_breaks_of_the_file_are_kept(self):
        self.assertEqual(lh.with_header('a\r\nb\r\n', '#', self.notice),
                         '\r\n'.join(lh.header(self.notice, '#')) + '\r\n\r\na\r\nb\r\n')

    def test_what_a_file_has(self):
        for text, mark in [("import 'a.dart';\n", '//'), ('#!/bin/bash\nset -e\n', '#'), ('', '--'),
                           ('a\r\nb\r\n', '#')]:
            self.assertEqual(lh.state(text, mark, self.notice), 'lacks')
            self.assertEqual(lh.state(lh.with_header(text, mark, self.notice), mark, self.notice), 'has')
        # A header in another comment form, or below the first lines, is not the header.
        self.assertEqual(lh.state(lh.with_header('x\n', '#', self.notice), '//', self.notice), 'differs')
        self.assertEqual(lh.state('x\n' + self.h('#') + '\n', '#', self.notice), 'differs')
        # Another year or another owner differs.
        other = self.h('//').replace(FIXTURE_COPYRIGHT, 'Copyright 2000 Fixture Owner')
        self.assertEqual(lh.state(other + '\n\nx\n', '//', self.notice), 'differs')
        # A comment line of a header far down the file, or its words in the code near the top (a test that
        # quotes them), are not a header.
        self.assertEqual(lh.state('x\n' * lh.TOP_LINES + '// Licensed under the Apache License\n', '//',
                                  self.notice), 'lacks')
        self.assertEqual(lh.state("words = 'Licensed under the Apache License'\n", '#', self.notice), 'lacks')
        self.assertEqual(lh.state('-- Licensed under the Apache License\n', '//', self.notice), 'differs')


class Shebangs(unittest.TestCase):
    def test_only_a_line_that_starts_with_it_below_the_first_one(self):
        self.assertEqual(lh.misplaced_shebang('#!/bin/bash\nset -e\n'), [])
        self.assertEqual(lh.misplaced_shebang(''), [])
        self.assertEqual(lh.misplaced_shebang('# a\n#!/bin/bash\nx\n#!/bin/sh\n'), [2, 4])
        # Its characters inside a line, or after a space, are not a "#!" line.
        self.assertEqual(lh.misplaced_shebang("x\ny = '#!/bin/bash'\n #!/bin/sh\n"), [])


class Repositories(unittest.TestCase):
    """The two modes on a throwaway git repository."""

    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.folder.name)
        git = lambda *a: subprocess.run(['git', *a], cwd=self.root, check=True, capture_output=True)
        git('init', '-q')
        shutil.copy(ROOT / 'LICENSE', self.root / 'LICENSE')
        (self.root / 'NOTICE').write_text(FIXTURE_NOTICE, encoding='utf-8')
        self.files = {
            'lib/a.dart': "import 'b.dart';\n",
            'tools/x.py': '#!/usr/bin/env python3\n"""Doc."""\n',
            'tools/y.sh': '#!/bin/bash\nset -e\n',
            'lib/data/db/schema.drift': '-- fixture\n',
            'tools/workflows/w.js': 'export const meta = {};\n',
            'android/app/build.gradle.kts': 'plugins {\n}\n',
            # Written by hand in a kept folder: covered.
            'test/data/db/kept/k.dart': 'void main() {}\n',
            # Not covered: never touched; among them the kept data files (decisions D30, D31).
            'lib/a.g.dart': '// generated fixture\n',
            'docs/z.sh': '#!/bin/bash\n',
            'test/data/db/kept/k.sqlite': 'fixture: stands for a kept database\n',
            'test/data/format/kept/k.json': '{"fixture": "stands for a kept file"}\n',
            'README.md': '# Fixture\n',
        }
        for path, text in self.files.items():
            (self.root / path).parent.mkdir(parents=True, exist_ok=True)
            (self.root / path).write_text(text, encoding='utf-8')
        git('add', '.')
        # Untracked: one that git would add (covered) and one that it ignores (never touched).
        (self.root / '.gitignore').write_text('/lib/ignored.dart\n', encoding='utf-8')
        for path, text in {'lib/new.dart': 'void f() {}\n', 'lib/ignored.dart': 'void g() {}\n'}.items():
            (self.root / path).write_text(text, encoding='utf-8')
            self.files[path] = text
        self.notice = lh.notice(self.root)

    def tearDown(self):
        self.folder.cleanup()

    def run_mode(self, mode):
        out = subprocess.run([sys.executable, '-I', '-B', str(SCRIPT), mode, str(self.root)],
                             capture_output=True, text=True)
        return out.returncode, out.stdout

    def read(self, path):
        return (self.root / path).read_text(encoding='utf-8')

    def test_check_lists_every_covered_file_without_its_header_and_fails(self):
        code, out = self.run_mode('check')
        self.assertEqual(code, 1)
        self.assertEqual(sorted(out.split('\n')[:-1]), sorted(
            f'no Apache License header: {p}' for p in [
                'android/app/build.gradle.kts', 'lib/a.dart', 'lib/data/db/schema.drift', 'lib/new.dart',
                'test/data/db/kept/k.dart', 'tools/workflows/w.js', 'tools/x.py', 'tools/y.sh']))
        for path, text in self.files.items():
            self.assertEqual(self.read(path), text, path)

    def test_write_adds_the_header_to_those_only_then_check_passes_and_write_changes_nothing(self):
        code, out = self.run_mode('write')
        self.assertEqual((code, out), (0, 'header added to 8 files\n'))
        covered = {'android/app/build.gradle.kts', 'lib/a.dart', 'lib/data/db/schema.drift', 'lib/new.dart',
                   'test/data/db/kept/k.dart', 'tools/workflows/w.js', 'tools/x.py', 'tools/y.sh'}
        for path, text in self.files.items():
            if path in covered:
                mark = lh.mark_of(path)
                self.assertEqual(self.read(path), lh.with_header(text, mark, self.notice), path)
                self.assertEqual(lh.state(self.read(path), mark, self.notice), 'has', path)
            else:
                self.assertEqual(self.read(path), text, path)
        self.assertEqual(self.read('tools/x.py'),
                         '#!/usr/bin/env python3\n' + '\n'.join(lh.header(self.notice, '#')) + '\n\n"""Doc."""\n')
        self.assertEqual(self.run_mode('check'), (0, ''))
        before = {p: self.read(p) for p in self.files}
        self.assertEqual(self.run_mode('write'), (0, 'header added to 0 files\n'))
        self.assertEqual({p: self.read(p) for p in self.files}, before)

    def test_a_header_that_differs_is_reported_and_never_written_over(self):
        self.run_mode('write')
        changed = self.read('lib/a.dart').replace(FIXTURE_COPYRIGHT, 'Copyright 2000 Fixture Owner')
        (self.root / 'lib/a.dart').write_text(changed, encoding='utf-8')
        for mode in ('check', 'write'):
            code, out = self.run_mode(mode)
            self.assertEqual(code, 1, mode)
            self.assertIn('a header that is not the one of LICENSE and NOTICE (not written over): lib/a.dart', out)
            self.assertEqual(self.read('lib/a.dart'), changed)

    def test_a_shebang_moved_below_the_header_is_reported_by_both_modes_and_never_moved(self):
        """The review of U11 (docs/step-7/reviews/answers-2026-12-23/u11-review.md), S5 and its fault 3: the "#!"
        line of a script moved below its header left "check" at exit 0."""
        self.run_mode('write')
        lines = self.read('tools/y.sh').split('\n')
        self.assertEqual(lines[0], '#!/bin/bash')
        moved = '\n'.join(lines[1:1 + len(self.notice)] + [lines[0]] + lines[1 + len(self.notice):])
        (self.root / 'tools/y.sh').write_text(moved, encoding='utf-8')
        self.assertEqual(lh.state(moved, '#', self.notice), 'has')
        line = len(self.notice) + 1
        for mode in ('check', 'write'):
            code, out = self.run_mode(mode)
            self.assertEqual(code, 1, mode)
            self.assertIn(f'a "#!" line that is not the first line (line {line}): tools/y.sh', out)
            self.assertEqual(self.read('tools/y.sh'), moved)
        # Put back on the first line, it is no longer reported.
        (self.root / 'tools/y.sh').write_text('\n'.join(lines), encoding='utf-8')
        self.assertEqual(self.run_mode('check'), (0, ''))

    def test_a_shebang_below_the_first_line_of_a_file_without_the_header_is_reported_too(self):
        self.run_mode('write')
        (self.root / 'tools/z.py').write_text('"""Doc."""\n#!/usr/bin/env python3\n', encoding='utf-8')
        code, out = self.run_mode('check')
        self.assertEqual(code, 1)
        self.assertIn('no Apache License header: tools/z.py', out)
        self.assertIn('a "#!" line that is not the first line (line 2): tools/z.py', out)

    def test_a_shebang_in_a_file_that_is_not_covered_is_not_read(self):
        self.run_mode('write')
        (self.root / 'docs/z.sh').write_text('# fixture\n#!/bin/bash\n', encoding='utf-8')
        self.assertEqual(self.run_mode('check'), (0, ''))

    def test_a_tracked_file_deleted_from_the_tree_is_skipped(self):
        self.run_mode('write')
        (self.root / 'lib/a.dart').unlink()
        self.assertEqual(self.run_mode('check'), (0, ''))

    def test_a_wrong_command_line_says_how_to_use_it(self):
        out = subprocess.run([sys.executable, '-I', '-B', str(SCRIPT), 'fix'], capture_output=True, text=True)
        self.assertEqual(out.returncode, 2)
        self.assertIn('license_headers.py check', out.stdout)


if __name__ == '__main__':
    unittest.main()
