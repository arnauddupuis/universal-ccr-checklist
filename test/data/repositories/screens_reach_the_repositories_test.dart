// The screens reach the diver's data through the repositories, never
// through the database layer (decisions D42 (d), D43 (p) and (ag)): no file
// of lib/ui, lib/navigation or lib/widgets imports a file of lib/data/db,
// and the edit of a level, which trusts the shipped level its caller gives
// (`LocalDatabase.editLevel`, `resetLevel`), is called by `LevelEditor`
// alone.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The folders of the screens.
const _screenFolders = ['lib/ui/', 'lib/navigation/', 'lib/widgets/'];

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// [uri], written in the file [path] of lib/, as a path from the root of
/// the project; null for a package that is not this application, or a
/// library of Dart.
String? _resolved(String path, String uri) {
  const self = 'package:universal_ccr_checklist/';
  if (uri.startsWith(self)) return 'lib/${uri.substring(self.length)}';
  if (uri.contains(':')) return null;
  final parts = path.split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      parts.removeLast();
    } else if (part != '.') {
      parts.add(part);
    }
  }
  return parts.join('/');
}

/// The files of [files] (path to text) under the folders of the screens
/// that import or export a file of lib/data/db, each with that file.
List<String> screenImportsOfTheLayer(Map<String, String> files) => [
  for (final MapEntry(key: path, value: text) in files.entries)
    if (_screenFolders.any(path.startsWith))
      for (final m in _directive.allMatches(text))
        if (_resolved(path, m.group(1)!) case final target?
            when target.startsWith('lib/data/db/'))
          '$path -> $target',
];

/// [text] without its comments.
String _code(String text) => text
    .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
    .replaceAll(RegExp(r'//[^\n]*'), '');

final _levelWrite = RegExp(r'\.\s*(?:editLevel|resetLevel)\b');

/// The files of [files] outside lib/data/db that call, or tear off, the
/// edit of a level or its reset through a receiver.
List<String> levelWriters(Map<String, String> files) => [
  for (final MapEntry(key: path, value: text) in files.entries)
    if (!path.startsWith('lib/data/db/') && _levelWrite.hasMatch(_code(text)))
      path,
]..sort();

Map<String, String> _lib() => {
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.dart'))
      f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
};

void main() {
  test('no file of lib/ui, lib/navigation or lib/widgets imports or exports '
      'a file of lib/data/db: a screen imports lib/data/repositories', () {
    final files = _lib();
    expect(files.keys.where((p) => p.startsWith('lib/ui/')), isNotEmpty);
    expect(screenImportsOfTheLayer(files), isEmpty);
    // A relative import, a package import and an export are seen, in each
    // folder; the repositories, the start and the scheduler may import the
    // layer.
    for (final (path, directive) in [
      ('lib/ui/home/x.dart', "import '../../data/db/local_database.dart';"),
      (
        'lib/navigation/x.dart',
        "import 'package:universal_ccr_checklist/data/db/local_database.dart';",
      ),
      (
        'lib/widgets/date_field/x.dart',
        "export '../../data/db/manufacture_date.dart' show ManufactureDate;",
      ),
      ('lib/ui/x.dart', 'import "../data/db/open_local_database.dart";'),
    ]) {
      expect(
        screenImportsOfTheLayer({path: directive}),
        hasLength(1),
        reason: directive,
      );
    }
    expect(
      screenImportsOfTheLayer({
        'lib/ui/x.dart':
            "import '../data/repositories/units_repository.dart';\n"
            "import 'package:flutter/material.dart';",
        'lib/data/repositories/x.dart': "import '../db/local_database.dart';",
        'lib/reminders/x.dart': "import '../data/db/local_database.dart';",
        'lib/startup/x.dart': "import '../data/db/local_database.dart';",
      }),
      isEmpty,
    );
  });

  test('the edit of a level and its reset are called by LevelEditor alone '
      '(decision D42 (d))', () {
    expect(levelWriters(_lib()), ['lib/data/repositories/level_editor.dart']);
    // A call from a screen, a tear-off, a call through the field of the
    // editor are seen; a mention in a comment is not.
    for (final text in [
      'await database.editLevel(1, limit, shipped: s);',
      'final f = db.resetLevel;',
      'editor.database\n    .editLevel(1, limit, shipped: s);',
    ]) {
      expect(levelWriters({'lib/ui/x.dart': text}), ['lib/ui/x.dart']);
    }
    expect(
      levelWriters({
        'lib/ui/x.dart':
            '/// See `LocalDatabase.editLevel`.\n'
            '// and LocalDatabase.resetLevel\n'
            '/* db.editLevel(1) */\n'
            'void editLevelLater() {}',
        'lib/data/db/x.dart': 'db.editLevel(1);',
      }),
      isEmpty,
    );
  });
}
