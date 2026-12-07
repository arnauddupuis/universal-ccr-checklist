// The screens reach the diver's data through the repositories, never
// through the database layer (decisions D42 (d), D43 (p) and (ag)): no file
// of lib/ui, lib/navigation or lib/widgets imports a file of lib/data/db,
// and the edit of a level, which trusts the shipped level its caller gives
// (`LocalDatabase.editLevel`, `resetLevel`), is called by `LevelEditor`
// alone. The editor itself hands no layer out (decision D45 (d)): a file of
// the screens that reads a database through it does not compile, which the
// analysis of tools/check.sh refuses. Every repository holds the same
// (decision D48 (a)): no file of lib/data/repositories gives the layer or
// the shipped content by a public name, and no screen names the
// implementations of the repositories or the opened data, which a cast
// would open.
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

/// The implementations of the repositories and the opened data: a screen
/// that names one can cast what it is given and reach what the class keeps
/// for the code that is not a screen (decision D48 (a); review of the units
/// and the cells, M1, probes e, f and g; review of the editor, S1). The
/// classes that start and close a run are not here: milestone M5 decides
/// how its screens reach them.
const implementationNames = [
  'DatabaseUnitsRepository',
  'DatabaseDiverSettingsRepository',
  'DatabaseCatalogueRepository',
  'DatabaseCurrentCellTypes',
  'DatabaseLevelEditor',
  'DatabaseApplicationData',
  'OpenedData',
];

final _implementationName = RegExp(
  '\\b(?:${implementationNames.join('|')})\\b',
);

/// The files of [files] under the folders of the screens that name, outside
/// a comment, an implementation of a repository or the opened data, each
/// with the first name found.
List<String> screenImplementationNames(Map<String, String> files) => [
  for (final MapEntry(key: path, value: text) in files.entries)
    if (_screenFolders.any(path.startsWith))
      if (_implementationName.firstMatch(_code(text)) case final m?)
        '$path -> ${m.group(0)}',
];

/// What the export of the layer in [text] shows, by name.
Set<String> _layerExports(String text) => {
  for (final m in RegExp(
    r"export\s+'\.\./db/local_database\.dart'\s+show([^;]*);",
  ).allMatches(text))
    for (final name in m.group(1)!.split(','))
      if (name.trim().isNotEmpty) name.trim(),
};

/// The names of the layer that no file of lib/data/repositories exports:
/// the database itself and its refusals, which a screen reads as a
/// `DiverRefusal` (decisions D45 (d) and (e), D48 (a)).
const _neverExported = [
  'LocalDatabase',
  'Refusal',
  'RefusalException',
  'ConstraintViolationException',
];

/// What a file of lib/data/repositories, [text], gives of the layer that it
/// may not: each public name typed by the layer or the shipped content, and
/// each of [_neverExported] that it exports.
List<String> repositoryLayerLeaks(String text) => [
  ...publicLayerNames(text),
  for (final name in _layerExports(text))
    if (_neverExported.contains(name)) 'export $name',
];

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

  test('no file of lib/data/repositories gives the layer or the shipped '
      'content by a public name, or exports the database or its refusals '
      '(decision D48 (a)): every repository keeps them private, as the '
      'editor of the levels does', () {
    final repositories = {
      for (final MapEntry(:key, :value) in _lib().entries)
        if (key.startsWith('lib/data/repositories/')) key: value,
    };
    // Every file of the folder, a new one included, is read.
    expect(
      repositories.keys,
      containsAll([
        'lib/data/repositories/units_repository.dart',
        'lib/data/repositories/diver_settings_repository.dart',
        'lib/data/repositories/catalogue_repository.dart',
        'lib/data/repositories/current_cell_types.dart',
        'lib/data/repositories/level_editor.dart',
        'lib/data/repositories/run_starter.dart',
        'lib/data/repositories/run_closer.dart',
      ]),
    );
    for (final MapEntry(key: path, value: text) in repositories.entries) {
      expect(repositoryLayerLeaks(text), isEmpty, reason: path);
    }
    // The classes that keep the layer are seen keeping it, under a private
    // name.
    for (final file in [
      'units_repository',
      'diver_settings_repository',
      'catalogue_repository',
      'current_cell_types',
      'run_starter',
      'run_closer',
    ]) {
      final text = repositories['lib/data/repositories/$file.dart']!;
      expect(_layerTyped.hasMatch(_code(text)), isTrue, reason: file);
    }
    // The public fields that the review of the units and the cells read
    // (M1) are seen; an export of the database or of a refusal of the
    // layer is seen; what the repositories export of the layer today is
    // not.
    for (final text in [
      'final db.LocalDatabase database;',
      'final ShippedContent content;',
      'Future<ShippedContent> get content async => _content;',
      "export '../db/local_database.dart' show DataChange, LocalDatabase;",
      "export '../db/local_database.dart' show Refusal;",
      "export '../db/local_database.dart'\n    show RefusalException;",
      "export '../db/local_database.dart' show ConstraintViolationException;",
    ]) {
      expect(repositoryLayerLeaks(text), isNotEmpty, reason: text);
    }
    expect(
      repositoryLayerLeaks(
        "export '../db/local_database.dart'\n"
        '    show DataArea, DataChange, NewCell, UnitCorrection;\n'
        'const R({required this._database, required this._content});\n'
        'final db.LocalDatabase _database;\n'
        'final ShippedContent _content;',
      ),
      isEmpty,
    );
  });

  test('no file of lib/ui, lib/navigation or lib/widgets names an '
      'implementation of a repository or the opened data (decision D48 '
      '(a)): the probes e, f and g of the review of the units and the cells '
      'and the probe of the editor are refused', () {
    expect(screenImplementationNames(_lib()), isEmpty);
    // The probes, as the reviewers wrote them under lib/ui. Each is refused
    // here; e and g also no longer compile, since the fields they read are
    // private, which the analysis of tools/check.sh refuses.
    final probes = {
      // Review of the units and the cells, probe e.
      'lib/ui/zzprobe/probe_e_units_cast.dart':
          "import '../../data/repositories/diver_settings_repository.dart';\n"
          "import '../../data/repositories/units_repository.dart';\n"
          "import '../../startup/application_data.dart';\n"
          'Future<void> probeE(DiverData data) async {\n'
          '  final units = await data.units();\n'
          '  final layer = (units as DatabaseUnitsRepository).database;\n'
          '  await layer.cancelRun(1);\n'
          '  final settings = await data.diverSettings();\n'
          '  await (settings as DatabaseDiverSettingsRepository)'
          '.database.deleteUnit(1);\n'
          '}\n'
          'Object probeE2(UnitsRepository u) =>'
          ' (u as DatabaseUnitsRepository).content;\n',
      // Review of the units and the cells, probe f: the opened data.
      'lib/ui/zzprobe/probe_f_open.dart':
          "import '../../startup/application_data.dart';\n"
          'Future<void> probeF(DiverData data) async {\n'
          '  final opened = await (data as DatabaseApplicationData).open();\n'
          '  await opened.database.cancelRun(1);\n'
          '}\n',
      // Review of the units and the cells, probe g.
      'lib/navigation/zzprobe/probe_g_others.dart':
          "import '../../data/repositories/catalogue_repository.dart';\n"
          "import '../../data/repositories/current_cell_types.dart';\n"
          "import '../../startup/application_data.dart';\n"
          'Future<void> probeG(ApplicationData app, CellRulesData rules) '
          'async {\n'
          '  final c = await app.catalogue();\n'
          '  await (c as DatabaseCatalogueRepository).database.cancelRun(1);\n'
          '  final t = await rules.currentCellTypes();\n'
          '  await (t as DatabaseCurrentCellTypes).database.deleteUnit(1);\n'
          '}\n',
      // Review of the editor, S1: an editor built over a shipped content
      // that the screen chooses.
      'lib/widgets/zzprobe/probe_e_cast.dart':
          "import '../../data/repositories/level_editor.dart';\n"
          "import '../../startup/application_data.dart';\n"
          'Future<LevelEditor> probe(DiverData data, Object content) async {\n'
          '  final opened = await (data as DatabaseApplicationData).open();\n'
          '  return DatabaseLevelEditor(opened.database, opened.content);\n'
          '}\n',
      // The type of the opened data alone.
      'lib/ui/x.dart': 'void f(OpenedData o) {}',
    };
    for (final MapEntry(key: path, value: text) in probes.entries) {
      expect(
        screenImplementationNames({path: text}),
        hasLength(1),
        reason: path,
      );
    }
    // The interfaces, a name in a comment, and the code that is not a
    // screen are not refused; nor are the classes that start and close a
    // run, which milestone M5 decides.
    expect(
      screenImplementationNames({
        'lib/ui/x.dart':
            'Future<void> f(DiverData d, UnitsRepository u, LevelEditor e,\n'
            '    DiverSettingsRepository s, CatalogueRepository c,\n'
            '    CurrentCellTypes t, RunStarter r, RunCloser k) async {}\n'
            '/// Not a DatabaseUnitsRepository.\n'
            '// nor OpenedData\n'
            '/* DatabaseApplicationData */',
        'lib/startup/x.dart': 'OpenedData? o; DatabaseApplicationData? d;',
        'lib/data/repositories/x.dart': 'DatabaseUnitsRepository? u;',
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
