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

"""Tests of tools/build-trip-package.sh (decision D92 (c), round K17). Run from the repository root:

  python3 -I -B -m unittest discover -s tools/trip-package/tests

Each test builds a throwaway git repository in a temporary folder: a copy of the script, a STAND-IN
generator (tools/content/generate.py: it copies each docs/content/*.md into a .json of the same name), a
sheet, its generated file, a pubspec.yaml, and a FAKE flutter command that writes down its arguments and
writes a package of a few bytes. Every name, text and byte of these repositories is an INVENTED test
fixture; nothing here is a value of the application. The real build is run by the device-tester.
"""
import hashlib, os, pathlib, shutil, subprocess, sys, tempfile, unittest

sys.dont_write_bytecode = True
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SCRIPT = ROOT / 'tools/build-trip-package.sh'

GENERATOR = '''import pathlib, sys
_, mode, src, out = sys.argv
assert mode == 'folder'
out = pathlib.Path(out)
out.mkdir(parents=True, exist_ok=True)
for p in sorted(pathlib.Path(src).glob('*.md')):
    (out / (p.stem + '.json')).write_text('{"fixture": %r}' % p.read_text())
    print(f'{out / (p.stem + ".json")}: written from {p}')
'''

FLUTTER = '''#!/bin/bash
echo "$@" >> "$FAKE_FLUTTER_LOG"
mkdir -p build/app/outputs/flutter-apk
printf 'fixture package %s' "$*" > build/app/outputs/flutter-apk/app-release.apk
if [ -n "${FAKE_FLUTTER_TOUCHES:-}" ]; then echo changed >> "$FAKE_FLUTTER_TOUCHES"; fi
if [ -n "${FAKE_FLUTTER_FAILS:-}" ]; then exit 1; fi
exit 0
'''

GIT_ENV = {
    'GIT_CONFIG_GLOBAL': os.devnull,
    'GIT_CONFIG_NOSYSTEM': '1',
    'GIT_AUTHOR_NAME': 'Fixture',
    'GIT_AUTHOR_EMAIL': 'fixture@example.invalid',
    'GIT_COMMITTER_NAME': 'Fixture',
    'GIT_COMMITTER_EMAIL': 'fixture@example.invalid',
}


class BuildTripPackage(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        base = pathlib.Path(self._tmp.name)
        self.repo = base / 'repo'
        self.out = base / 'out'
        self.out.mkdir()
        self.log = base / 'flutter.log'
        self.flutter = base / 'flutter'
        self.flutter.write_text(FLUTTER)
        self.flutter.chmod(0o755)
        (self.repo / 'tools/content').mkdir(parents=True)
        shutil.copy(SCRIPT, self.repo / 'tools/build-trip-package.sh')
        (self.repo / 'tools/content/generate.py').write_text(GENERATOR)
        (self.repo / 'docs/content').mkdir(parents=True)
        (self.repo / 'docs/content/fixture-list.md').write_text('Fixture sheet\n')
        (self.repo / 'pubspec.yaml').write_text('name: fixture\nversion: 1.0.0+1\n')
        (self.repo / '.gitignore').write_text('/build/\n/assets/checklists/\n')
        self.git('init', '-q', '-b', 'main')
        self.commit('first')
        self.generate()

    def tearDown(self):
        self._tmp.cleanup()

    def git(self, *args):
        return subprocess.run(['git', *args], cwd=self.repo, check=True, capture_output=True, text=True,
                              env={**os.environ, **GIT_ENV}).stdout.strip()

    def commit(self, message):
        self.git('add', '-A')
        self.git('commit', '-q', '--allow-empty', '-m', message)

    def generate(self):
        out = self.repo / 'assets/checklists'
        subprocess.run([sys.executable, '-I', '-B', 'tools/content/generate.py', 'folder', 'docs/content', str(out)],
                       cwd=self.repo, check=True, capture_output=True)

    def run_script(self, *args, **env):
        return subprocess.run(['bash', str(self.repo / 'tools/build-trip-package.sh'), *args],
                              cwd=self.repo, capture_output=True, text=True,
                              env={**os.environ, **GIT_ENV, 'FLUTTER': str(self.flutter),
                                   'FAKE_FLUTTER_LOG': str(self.log), **env})

    def flutter_calls(self):
        return self.log.read_text().splitlines() if self.log.exists() else []

    def packages(self):
        return sorted(p.name for p in self.out.iterdir())

    def assertRefused(self, result, words):
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn('REFUSED', result.stderr)
        self.assertIn(words, result.stderr)
        self.assertEqual(self.flutter_calls(), [], 'nothing is built')
        self.assertEqual(self.packages(), [], 'nothing is copied')

    def test_a_clean_commit_is_built_with_its_count_as_version_code_and_copied_with_its_sha256(self):
        self.commit('second')
        count = self.git('rev-list', '--count', 'HEAD')
        self.assertEqual(count, '2')
        result = self.run_script(str(self.out))
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(self.flutter_calls(), ['build apk --release --build-number=2'])
        short = self.git('rev-parse', '--short=7', 'HEAD')
        name = f'universal-ccr-checklist-trip-{short}.apk'
        self.assertEqual(self.packages(), [name])
        data = (self.out / name).read_bytes()
        lines = result.stdout.splitlines()
        self.assertIn(f'commit: {self.git("rev-parse", "HEAD")}', lines)
        self.assertIn('version code: 2', lines)
        self.assertIn('version name: the one of pubspec.yaml (version: 1.0.0+1)', lines)
        self.assertIn(f'package: {self.out / name}', lines)
        self.assertIn(f'size: {len(data)} bytes', lines)
        self.assertIn(f'sha256: {hashlib.sha256(data).hexdigest()}', lines)
        self.assertEqual(self.git('status', '--short'), '', 'no tracked file changed')
        self.assertEqual((self.repo / 'pubspec.yaml').read_text(), 'name: fixture\nversion: 1.0.0+1\n')

    def test_the_version_code_of_a_later_commit_is_larger(self):
        self.commit('second')
        first = self.run_script(str(self.out))
        self.assertEqual(first.returncode, 0, first.stderr)
        self.commit('third')
        (self.repo / 'docs/content/fixture-list.md').write_text('Fixture sheet, changed\n')
        self.commit('fourth')
        self.generate()
        second = self.run_script(str(self.out))
        self.assertEqual(second.returncode, 0, second.stderr)
        self.assertEqual(self.flutter_calls(), ['build apk --release --build-number=2',
                                                'build apk --release --build-number=4'])
        self.assertIn('version code: 4', second.stdout.splitlines())
        self.assertEqual(len(self.packages()), 2)

    def test_a_merge_counts_more_than_the_tip_of_the_branch_it_merges(self):
        self.commit('second')
        self.git('checkout', '-q', '-b', 'round')
        self.commit('round one')
        self.commit('round two')
        tip = self.git('rev-list', '--count', 'HEAD')
        self.git('checkout', '-q', 'main')
        self.commit('main moves on')
        self.git('merge', '-q', '--no-ff', '-m', 'merge the round', 'round')
        merged = self.git('rev-list', '--count', 'HEAD')
        self.assertEqual((tip, merged), ('4', '6'))
        result = self.run_script(str(self.out))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.flutter_calls(), ['build apk --release --build-number=6'])

    def test_a_commit_with_no_ancestor_is_refused_its_count_would_be_1(self):
        self.assertRefused(self.run_script(str(self.out)), 'the version code must be 2 or more')

    def test_a_tree_that_is_not_clean_is_refused(self):
        self.commit('second')
        (self.repo / 'pubspec.yaml').write_text('name: fixture\nversion: 1.0.0+2\n')
        self.assertRefused(self.run_script(str(self.out)), 'the tree is not clean')
        self.git('checkout', '-q', '--', 'pubspec.yaml')
        (self.repo / 'new-file.txt').write_text('not committed\n')
        self.assertRefused(self.run_script(str(self.out)), 'new-file.txt')

    def test_generated_checklist_files_that_differ_from_the_generator_are_refused(self):
        self.commit('second')
        generated = self.repo / 'assets/checklists/fixture-list.json'
        generated.write_text('{"fixture": "edited by hand"}')
        self.assertRefused(self.run_script(str(self.out)), 'differs from what the generator gives now')
        generated.unlink()
        self.assertRefused(self.run_script(str(self.out)), 'differs from what the generator gives now')
        self.generate()
        (self.repo / 'assets/checklists/stale.json').write_text('{}')
        self.assertRefused(self.run_script(str(self.out)), 'differs from what the generator gives now')
        shutil.rmtree(self.repo / 'assets/checklists')
        self.assertRefused(self.run_script(str(self.out)), 'run tools/check.sh first')

    def test_a_build_that_changes_a_tracked_file_is_refused_and_nothing_is_copied(self):
        self.commit('second')
        result = self.run_script(str(self.out), FAKE_FLUTTER_TOUCHES=str(self.repo / 'pubspec.yaml'))
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn('the build changed the tree', result.stderr)
        self.assertEqual(self.packages(), [])

    def test_a_build_that_fails_copies_nothing(self):
        self.commit('second')
        result = self.run_script(str(self.out), FAKE_FLUTTER_FAILS='1')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.packages(), [])

    def test_an_existing_package_is_never_overwritten_and_a_missing_folder_is_refused(self):
        self.commit('second')
        short = self.git('rev-parse', '--short=7', 'HEAD')
        (self.out / f'universal-ccr-checklist-trip-{short}.apk').write_bytes(b'kept')
        result = self.run_script(str(self.out))
        self.assertEqual(result.returncode, 1)
        self.assertIn('exists already', result.stderr)
        self.assertEqual((self.out / f'universal-ccr-checklist-trip-{short}.apk').read_bytes(), b'kept')
        self.assertEqual(self.flutter_calls(), [])
        missing = self.run_script(str(self.out / 'missing'))
        self.assertEqual(missing.returncode, 1)
        self.assertIn('does not exist', missing.stderr)
        usage = self.run_script()
        self.assertEqual(usage.returncode, 2)


if __name__ == '__main__':
    unittest.main()
