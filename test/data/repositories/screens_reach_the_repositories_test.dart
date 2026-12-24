// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// The screens reach the diver's data through the repositories, never
// through the database layer (decisions D42 (d), D43 (p) and (ag), D45 (d)
// and (o), D48 (a) and (e), D49 (a), D51 (a) to (d), D53 (a) to (e)). The sources are read
// with the analyzer package (wall.dart): the directives as the compiler
// reads them, and the static types, also when they are inferred and never
// written.
//
// - Every file of lib/ is a screen but lib/data/db, lib/data/repositories,
//   lib/data/seeding, lib/startup, lib/reminders and lib/main.dart: a new
//   folder, of lib/ or of lib/data, is a screen too. No screen imports,
//   exports or holds as a part a file of lib/data/db or a package of the
//   database (drift, sqlite3), whatever the form of the directive, nor a
//   file of lib/startup other than application_data.dart, nor lib/main.dart,
//   nor a file of lib/reminders or of lib/data/seeding; none names, nor
//   holds a value whose static
//   type is or contains, the layer, the shipped content, the opened data,
//   its application data or an implementation of a repository; none makes a
//   member access that the analyzer does not resolve, nor any other dynamic
//   call; none but the seam of the frame deletes a unit or a cell through
//   the repository; none but lib/app.dart builds the frame's deletions.
// - No file that a screen may import and that is not a screen (every file
//   of lib/data/repositories and lib/startup/application_data.dart, with
//   what they export, through every export) hands out a declaration of
//   lib/data/db other than the value types of database.md, nor a public
//   name whose type is or contains the layer or the shipped content; the
//   fields of the opened data alone do, for the code that is not a screen.
// - Outside lib/data/db, only level_editor.dart calls or tears off the edit
//   of a level and its reset.
//
// No requirement of REQUIREMENTS.md is proven here: decisions only.
@Timeout(Duration(minutes: 5))
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screens_reach_the_repositories_fixtures.dart';
import 'wall.dart';

/// The files of lib/ on disk, from the root of the project, with their text.
Map<String, String> _lib() => {
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.dart'))
      f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
};

/// What the wall found in [path], as [Checked.finds] writes it, sorted.
List<String> _found(String path, List<Finding> findings) => [
  for (final f in findings)
    [
      '${f.line}',
      f.kind.name,
      if (f.path != path) '${f.path}:',
      f.detail,
    ].join(' '),
]..sort();

/// [text] with each of [changes] made once, where the review made it.
String _changed(String id, String text, List<(String, String)> changes) =>
    changes.fold(text, (text, change) {
      expect(change.$1.allMatches(text), hasLength(1), reason: id);
      return text.replaceFirst(change.$1, change.$2);
    });

void main() {
  late Wall wall;
  late Map<String, String> lib;
  late Map<String, String> overlay;

  setUpAll(() {
    lib = _lib();
    final units = lib['lib/data/repositories/units_repository.dart']!;
    overlay = <String, String>{
      for (final fixture in fixtures) ...fixture.files,
      for (final MapEntry(key: id, value: changes)
          in unitsRepositoryChanges.entries)
        unitsRepositoryCopy(id): _changed(id, units, changes),
      appCopy: _changed('p4', lib['lib/app.dart']!, appChanges),
    };
    // The fixtures are added to the project: none replaces a file of lib/.
    for (final path in overlay.keys) {
      expect(File(path).existsSync(), isFalse, reason: path);
    }
    wall = Wall.open(Directory.current.absolute.path, overlay: overlay);
  });

  tearDownAll(() => wall.dispose());

  test('every file of lib/ is a screen, but lib/data/db, '
      'lib/data/repositories, lib/data/seeding, lib/startup, lib/reminders '
      'and lib/main.dart (decisions D51 (a), D53 (b))', () {
    final notScreens = lib.keys.where((p) => !isScreen(p)).toList();
    expect(
      notScreens.where(
        (p) =>
            !p.startsWith('lib/data/db/') &&
            !p.startsWith('lib/data/repositories/') &&
            !p.startsWith('lib/data/seeding/') &&
            !p.startsWith('lib/startup/') &&
            !p.startsWith('lib/reminders/'),
      ),
      ['lib/main.dart'],
    );
    for (final path in [
      'lib/app.dart',
      'lib/ui/home/home_screen.dart',
      'lib/navigation/app_navigation.dart',
      'lib/widgets/date_field/date_field.dart',
      'lib/core/log/app_log.dart',
      'lib/rules/general_rules.dart',
      'lib/theme/app_theme.dart',
      'lib/platform/notifications/notifications.dart',
      'lib/l10n/app_localizations.dart',
      'lib/data/format/format_model.dart',
      'lib/data/settings/settings_repository.dart',
      deletionsSeamFile,
    ]) {
      expect(lib, contains(path));
      expect(isScreen(path), isTrue, reason: path);
    }
    // A new folder is a screen, of lib/ or of lib/data.
    expect(isScreen('lib/features/x.dart'), isTrue);
    expect(isScreen('lib/data/features/x.dart'), isTrue);
    for (final path in [
      'lib/data/db/local_database.dart',
      'lib/data/repositories/units_repository.dart',
      'lib/data/seeding/seeding.dart',
      'lib/reminders/cell_reminders.dart',
      applicationDataFile,
      'lib/startup/start_up.dart',
      'lib/main.dart',
    ]) {
      expect(lib, contains(path));
      expect(isScreen(path), isFalse, reason: path);
    }
  });

  test(
    'no screen imports the layer, the start or the reminders, names or '
    'holds a value of the layer, the shipped content, the opened data or an '
    'implementation, makes a dynamic call, or deletes but through the seam',
    () async {
      final screens = lib.keys.where(isScreen).toList()..sort();
      // The screens read are those of every part of lib/, not of lib/ui
      // only (review of the correction of the wall of task G, r12).
      expect(
        screens,
        containsAll([
          'lib/app.dart',
          'lib/core/log/app_log.dart',
          'lib/rules/general_rules.dart',
          'lib/data/format/format_model.dart',
          'lib/data/settings/settings_repository.dart',
          'lib/navigation/app_navigation.dart',
          'lib/ui/home/home_screen.dart',
        ]),
      );
      // Every file that fails is listed, each with what it does.
      expect(await wall.refusals(screens), isEmpty);
      // So it is of fixtures: every file that fails, with what the analysis
      // refuses, and none that passes.
      expect(
        await wall.refusals([
          'lib/ui/zzwall_form/allowed.dart',
          'lib/ui/zzwall_form/sqlite3.dart',
          'lib/ui/zzwall_form/broken.dart',
          'lib/ui/zzwall_p13/p13.dart',
        ]),
        [
          'lib/ui/zzwall_form/sqlite3.dart:2: importsLayer: '
              'package:sqlite3/sqlite3.dart',
          'analysis: lib/ui/zzwall_form/broken.dart:2: missing_identifier',
          'analysis: lib/ui/zzwall_form/broken.dart:2: missing_function_body',
          'analysis: lib/ui/zzwall_form/broken.dart:2: expected_token',
          'analysis: lib/ui/zzwall_form/broken.dart:2: expected_token',
          'lib/ui/zzwall_p13/p13.dart:1: importsStartUp: '
              'lib/startup/zzwall_p13_other.dart',
        ],
      );
    },
  );

  test('no file that a screen may import hands out a declaration of the '
      'layer other than its value types, or gives the layer or the shipped '
      'content by a public name; the fields of the opened data alone do, for '
      'the code that is not a screen (decision D48 (a))', () async {
    final exposed = lib.keys.where(isExposed).toList()..sort();
    // Every file of the folder, a new one included, is read.
    expect(
      exposed,
      containsAll([
        'lib/data/repositories/units_repository.dart',
        'lib/data/repositories/diver_settings_repository.dart',
        'lib/data/repositories/catalogue_repository.dart',
        'lib/data/repositories/current_cell_types.dart',
        'lib/data/repositories/level_editor.dart',
        'lib/data/repositories/run_starter.dart',
        'lib/data/repositories/run_closer.dart',
        'lib/data/repositories/diver_refusal.dart',
        'lib/data/repositories/cell_age_today.dart',
        applicationDataFile,
      ]),
    );
    for (final path in exposed) {
      expect(await wall.exposed(path), isEmpty, reason: path);
    }
    // The names exempted are exactly the fields of the opened data, which a
    // screen can hold no value of.
    expect(
      {
        for (final f in await wall.exposed(
          applicationDataFile,
          exemptOpenedData: false,
        ))
          '${f.kind.name} ${f.detail}',
      },
      {
        'givesLayer OpenedData.database: LocalDatabase',
        'givesLayer OpenedData.content: ShippedContent',
        'givesLayer OpenedData.new(database): LocalDatabase',
        'givesLayer OpenedData.new(content): ShippedContent',
      },
    );
    expect(screenRefusedTypes, contains('OpenedData'));
    // What the repositories export of the layer is a value type, each read
    // where it is exported.
    for (final (path, name) in [
      ('lib/data/repositories/units_repository.dart', 'NewCell'),
      ('lib/data/repositories/level_editor.dart', 'BoundLevel'),
      ('lib/data/repositories/diver_settings_repository.dart', 'DataChange'),
    ]) {
      expect(lib[path], contains(name), reason: path);
      expect(layerValueTypes, contains(name));
    }
  });

  test('the implementations keep the layer and the shipped content under a '
      'private name, which the wall would see if it were public', () async {
    for (final (file, cls) in [
      ('units_repository', 'DatabaseUnitsRepository'),
      ('diver_settings_repository', 'DatabaseDiverSettingsRepository'),
      ('catalogue_repository', 'DatabaseCatalogueRepository'),
      ('current_cell_types', 'DatabaseCurrentCellTypes'),
      ('level_editor', 'DatabaseLevelEditor'),
      ('run_starter', 'RunStarter'),
      ('run_closer', 'RunCloser'),
      ('database_runs_repository', 'DatabaseRunsRepository'),
    ]) {
      expect(
        await wall.keptPrivate('lib/data/repositories/$file.dart', cls),
        isNotEmpty,
        reason: cls,
      );
    }
    // The editor of the levels is an interface (decision D45 (d)).
    final editor =
        parseString(content: lib['lib/data/repositories/level_editor.dart']!)
            .unit
            .declarations
            .whereType<ClassDeclaration>()
            .singleWhere((c) => c.namePart.typeName.lexeme == 'LevelEditor');
    expect(editor.abstractKeyword, isNotNull);
    expect(editor.interfaceKeyword, isNotNull);
  });

  group('every probe and fault of the reviews, and every way around tried, '
      'is refused by the wall or by the analysis', () {
    for (final fixture in fixtures) {
      test('${fixture.id} (${fixture.origin})', () async {
        var refused = false;
        for (final c in fixture.checked) {
          // A fixture is where the test of lib/ would read it so: a screen
          // where lib/ has screens, an exposed file where a screen may
          // import it.
          expect(
            c.read == Read.screen ? isScreen(c.path) : isExposed(c.path),
            isTrue,
            reason: c.path,
          );
          final findings = switch (c.read) {
            Read.screen => await wall.screen(c.path),
            Read.exposed => await wall.exposed(c.path),
          };
          // Each finding by its line, its kind and its detail, all of them.
          var found = _found(c.path, findings);
          var finds = c.finds;
          if (c.from case final from?) {
            final text = overlay[c.path]!;
            expect(from.allMatches(text), hasLength(1));
            int lineOf(String part) =>
                '\n'.allMatches(text.substring(0, text.indexOf(part))).length;
            final base = lineOf(from);
            found = [
              for (final f in found)
                f.replaceFirstMapped(
                  RegExp(r'^\d+'),
                  (m) => '${int.parse(m[0]!) - base}',
                ),
            ];
            // A line given by the text it holds, read from the copy.
            finds = [
              for (final f in finds)
                f.replaceFirstMapped(RegExp(r'^\[(.+?)\]'), (m) {
                  expect(m[1]!.allMatches(text), hasLength(1), reason: m[1]);
                  return '${lineOf(m[1]!) - base + 1}';
                }),
            ];
          }
          expect(found, finds, reason: c.path);
          final problems = await wall.problems(c.path);
          expect(
            problems.isNotEmpty,
            c.analysis,
            reason: '${c.path}: $problems',
          );
          refused = refused || findings.isNotEmpty || problems.isNotEmpty;
        }
        // Each fixture is refused by the wall or by the analysis, but those
        // that show what is allowed.
        expect(
          refused,
          !const {
            'old-allowed',
            'kept-value-types',
            'form-allowed',
          }.contains(fixture.id),
        );
      });
    }

    for (final id in unitsRepositoryChanges.keys) {
      test('$id ($_lastReviewName: in a copy of units_repository.dart)', () async {
        final path = unitsRepositoryCopy(id);
        final findings = await wall.exposed(path);
        expect(
          {for (final f in findings) '${f.kind.name} ${f.detail}'},
          {
            'givesLayer DatabaseUnitsRepository.${id == 'cf7' ? 'pair' : 'database'}: '
                'LocalDatabase',
            if (id == 'cf3') 'givesLayer Layer: LocalDatabase',
          },
        );
        expect(await wall.problems(path), isEmpty);
      });
    }
  });

  test('the edit of a level and its reset are called by LevelEditor alone '
      '(decision D42 (d))', () {
    expect(
      {for (final f in levelWriters(lib)) f.path},
      {'lib/data/repositories/level_editor.dart'},
    );
    // A call from a screen, a tear-off, a call through a field, a symbol
    // are seen; a mention in a comment, a declaration and the layer are not.
    for (final text in [
      'Future<void> f() async { await database.editLevel(1, limit, shipped: s); }',
      'void f() { final f = db.resetLevel; }',
      'void f() { editor.database\n    .editLevel(1, limit, shipped: s); }',
      'void f() { (d as dynamic).resetLevel(1); }',
      'void f() { Function.apply(g, [#editLevel]); }',
    ]) {
      expect(levelWriters({'lib/ui/x.dart': text}), hasLength(1), reason: text);
    }
    expect(
      levelWriters({
        'lib/ui/x.dart':
            '/// See `LocalDatabase.editLevel` and [LocalDatabase.resetLevel].\n'
            '// and LocalDatabase.resetLevel\n'
            '/* db.editLevel(1) */\n'
            'void editLevelLater() {}\n'
            "const s = 'editLevel';\n",
        'lib/data/db/x.dart': 'void f() { db.editLevel(1); }',
      }),
      isEmpty,
    );
  });
}

const _lastReviewName = 'docs/step-7/reviews/m4/wave-2-last-round-review.md';
