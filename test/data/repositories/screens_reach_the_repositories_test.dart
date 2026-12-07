// The screens reach the diver's data through the repositories, never
// through the database layer (decisions D42 (d), D43 (p) and (ag)): no file
// of lib/ui, lib/navigation or lib/widgets imports a file of lib/data/db,
// and the edit of a level, which trusts the shipped level its caller gives
// (`LocalDatabase.editLevel`, `resetLevel`), is called by `LevelEditor`
// alone. The editor itself hands no layer out (decision D45 (d)): a file of
// the screens that reads a database through it does not compile, which the
// analysis of tools/check.sh refuses.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The folders of the screens.
const _screenFolders = ['lib/ui/', 'lib/navigation/', 'lib/widgets/'];

/// An import or an export, whole, to its semicolon.
final _directive = RegExp(r'^\s*(?:import|export)\b[^;]*;', multiLine: true);

/// The address of a directive: the first quoted text after its keyword.
final _address = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

/// The address of each condition of a directive, `if (...) '<address>'`
/// (review of the writes, S1: the second address of a conditional import
/// was not read).
final _conditional = RegExp(r'''\bif\s*\([^)]*\)\s*['"]([^'"]+)['"]''');

/// Every address that the directive [directive] names.
Iterable<String> _addresses(String directive) => [
  if (_address.firstMatch(directive) case final m?) m.group(1)!,
  for (final m in _conditional.allMatches(directive)) m.group(1)!,
];

/// [uri], written in the file [path] of lib/, as a path from the root of
/// the project with its "." and ".." segments resolved (also in a package
/// path: review of the writes, S1); null for a package that is not this
/// application, or a library of Dart.
String? _resolved(String path, String uri) {
  const self = 'package:universal_ccr_checklist/';
  final List<String> parts;
  final String rest;
  if (uri.startsWith(self)) {
    parts = ['lib'];
    rest = uri.substring(self.length);
  } else if (uri.contains(':')) {
    return null;
  } else {
    parts = path.split('/')..removeLast();
    rest = uri;
  }
  for (final part in rest.split('/')) {
    if (part == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (part != '.' && part.isNotEmpty) {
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
        for (final uri in _addresses(m.group(0)!))
          if (_resolved(path, uri) case final target?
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

/// A name declared with the type of the layer or of the shipped content: a
/// field, a getter, a parameter, a method that returns one.
final _layerTyped = RegExp(
  r'\b(?:LocalDatabase|ShippedContent)\b\??>?\??\s+(?:get\s+)?([A-Za-z_]\w*)',
);

/// The public names of [text] (a file of the editor of the levels) declared
/// with the type of the layer or of the shipped content: none may be
/// (decision D45 (d)).
List<String> publicLayerNames(String text) => [
  for (final m in _layerTyped.allMatches(_code(text)))
    if (!m.group(1)!.startsWith('_')) m.group(1)!,
];

/// What the export of the layer in [text] shows, by name.
Set<String> _layerExports(String text) => {
  for (final m in RegExp(
    r"export\s+'\.\./db/local_database\.dart'\s+show([^;]*);",
  ).allMatches(text))
    for (final name in m.group(1)!.split(','))
      if (name.trim().isNotEmpty) name.trim(),
};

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
      // A package path with "..", and the second address of a conditional
      // import (review of the writes, S1, its probes b and c).
      (
        'lib/ui/zz/x.dart',
        "import 'package:universal_ccr_checklist/data/repositories/../db/"
            "local_database.dart';",
      ),
      (
        'lib/ui/zz/x.dart',
        "import '../../data/repositories/units_repository.dart'\n"
            "    if (dart.library.io) '../../data/db/local_database.dart';",
      ),
      (
        'lib/widgets/x.dart',
        "export '../data/repositories/units_repository.dart'\n"
            "    if (dart.library.js_interop) '../data/repositories/x.dart'\n"
            '    if (dart.library.io) "../data/./db/manufacture_date.dart"\n'
            '    show ManufactureDate;',
      ),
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
            "import 'package:flutter/material.dart';\n"
            "import 'package:universal_ccr_checklist/data/db/../repositories/"
            "units_repository.dart';\n"
            "import '../data/repositories/units_repository.dart'\n"
            "    if (dart.library.io) '../data/repositories/x.dart';",
        'lib/data/repositories/x.dart': "import '../db/local_database.dart';",
        'lib/reminders/x.dart': "import '../data/db/local_database.dart';",
        'lib/startup/x.dart': "import '../data/db/local_database.dart';",
      }),
      isEmpty,
    );
  });

  test('the editor of the levels gives no layer to a screen: it is an '
      'interface, its implementation keeps the database and the shipped '
      'content private, and it exports no refusal of the layer (decision D45 '
      '(d) and (e)); the probes a and d of the review of the writes, which '
      'read LevelEditor.database, no longer compile', () {
    final editor = File('lib/data/repositories/level_editor.dart')
        .readAsStringSync();
    expect(editor, contains('abstract interface class LevelEditor'));
    expect(publicLayerNames(editor), isEmpty);
    expect(_layerTyped.hasMatch(_code(editor)), isTrue);
    final exported = _layerExports(editor);
    expect(exported, contains('BoundLevel'));
    for (final name in [
      'LocalDatabase',
      'Refusal',
      'RefusalException',
      'ConstraintViolationException',
    ]) {
      expect(exported, isNot(contains(name)), reason: name);
    }
    // A public field, a getter, a parameter that would hand the layer out
    // are seen; private ones and comments are not.
    for (final text in [
      'final LocalDatabase database;',
      'LocalDatabase get database => _database;',
      'ShippedContent? get content => _content;',
      'Future<LocalDatabase> database() async => _database;',
      'Editor({required LocalDatabase database});',
    ]) {
      expect(publicLayerNames(text), isNotEmpty, reason: text);
    }
    expect(
      publicLayerNames(
        'final LocalDatabase _database;\n'
        'final ShippedContent _content;\n'
        '/// The LocalDatabase database is private.\n'
        'Editor(this._database, this._content);',
      ),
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
