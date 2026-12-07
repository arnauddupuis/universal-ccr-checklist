// The screens reach the diver's data through the repositories, never
// through the database layer (decisions D42 (d), D43 (p) and (ag), D45 (d),
// D48 (a) and (e), D49 (a)). The sources are read with the analyzer package
// (wall.dart): the directives as the compiler reads them, and the static
// types, also when they are inferred and never written.
//
// - No file of lib/ui, lib/navigation or lib/widgets imports, exports or
//   holds as a part a file of lib/data/db or a package of the database
//   (drift, sqlite3), whatever the form of the directive, nor imports
//   lib/startup/start_up.dart; none names, nor holds a value whose static
//   type is or contains, the layer, the shipped content, the opened data,
//   its application data or an implementation of a repository; none calls
//   anything on a receiver of type `dynamic`, or a value of type `Function`.
// - No file that a screen may import (every file of lib/data/repositories
//   and lib/startup/application_data.dart, with what they export, through
//   every export) hands out a declaration of lib/data/db other than the value
//   types of database.md, nor a public name whose type is or contains the
//   layer or the shipped content; the fields of the opened data alone do,
//   for the code that is not a screen.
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

/// Whether [path] is a file of the screens.
bool isScreen(String path) => screenFolders.any(path.startsWith);

/// Whether [path] is a file that a screen may import and that is read for
/// what it hands out.
bool isExposed(String path) =>
    path.startsWith(repositoriesFolder) || path == applicationDataFile;

Set<FindingKind> _kinds(List<Finding> findings) => {
  for (final f in findings) f.kind,
};

void main() {
  late Wall wall;
  late Map<String, String> lib;

  setUpAll(() {
    lib = _lib();
    final units = lib['lib/data/repositories/units_repository.dart']!;
    final overlay = <String, String>{
      for (final fixture in fixtures) ...fixture.files,
      for (final MapEntry(key: id, value: changes)
          in unitsRepositoryChanges.entries)
        unitsRepositoryCopy(id): changes.fold(units, (text, change) {
          // Each change is made once, where the review made it.
          expect(change.$1.allMatches(text), hasLength(1), reason: id);
          return text.replaceFirst(change.$1, change.$2);
        }),
    };
    // The fixtures are added to the project: none replaces a file of lib/.
    for (final path in overlay.keys) {
      expect(File(path).existsSync(), isFalse, reason: path);
    }
    wall = Wall.open(Directory.current.absolute.path, overlay: overlay);
  });

  tearDownAll(() => wall.dispose());

  test(
    'no file of lib/ui, lib/navigation or lib/widgets imports the layer '
    'or the start, names or holds a value of the layer, the shipped '
    'content, the opened data or an implementation, or calls on dynamic',
    () async {
      final screens = lib.keys.where(isScreen).toList()..sort();
      // The three folders are read, each with its files.
      for (final folder in screenFolders) {
        expect(screens.where((p) => p.startsWith(folder)), isNotEmpty);
      }
      for (final path in screens) {
        expect(await wall.screen(path), isEmpty, reason: path);
        expect(await wall.problems(path), isEmpty, reason: path);
      }
      // The code that is not a screen may import the layer.
      for (final path in [
        'lib/data/repositories/units_repository.dart',
        'lib/reminders/cell_reminders.dart',
        'lib/startup/application_data.dart',
        'lib/app.dart',
      ]) {
        expect(isScreen(path), isFalse, reason: path);
      }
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
        for (final c in fixture.checked) {
          // A fixture is where the test of lib/ would read it so: a screen
          // in one of the three folders, an exposed file where a screen may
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
          expect(_kinds(findings), c.finds, reason: '${c.path}: $findings');
          final problems = await wall.problems(c.path);
          expect(
            problems.isNotEmpty,
            c.analysis,
            reason: '${c.path}: $problems',
          );
          // Each fixture is refused by one of the two.
          if (c.finds.isEmpty && !c.analysis) {
            expect(
              fixture.id,
              anyOf('old-allowed', 'kept-value-types', startsWith('n')),
            );
          }
        }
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
