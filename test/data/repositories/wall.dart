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

// The wall between the screens and the database layer, read with the
// analyzer package: the directives as the compiler reads them, and the static
// types, also when they are inferred and never written (decisions D42 (d),
// D43 (p) and (ag), D45 (d), D48 (a) and (e), D49 (a)).
//
// `screens_reach_the_repositories_test.dart` runs it on lib/ and on the
// fixtures of `screens_reach_the_repositories_fixtures.dart`. This file holds
// no domain value: only names of the code of lib/.
import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';

/// The parts of lib/ that are not screens (decisions D51 (a), D53 (b)):
/// every other file of lib/, in a new folder too, is read as a screen, the
/// other folders of lib/data included (lib/data/format, lib/data/settings,
/// a new one).
const notScreenFolders = [
  layerFolder,
  repositoriesFolder,
  seedingFolder,
  'lib/startup/',
  'lib/reminders/',
];

/// The files of lib/ outside [notScreenFolders] that are not screens.
const notScreenFiles = {'lib/main.dart'};

/// Whether [path] (from the root of the project) is read as a screen.
bool isScreen(String path) =>
    path.startsWith('lib/') &&
    path.endsWith('.dart') &&
    !notScreenFolders.any(path.startsWith) &&
    !notScreenFiles.contains(path);

/// Whether [path] is a file that a screen may import and that is read for
/// what it hands out: every file of lib/data/repositories, a new one
/// included, and lib/startup/application_data.dart.
bool isExposed(String path) =>
    path.startsWith(repositoriesFolder) || path == applicationDataFile;

/// The folder of the database layer, from the root of the project.
const layerFolder = 'lib/data/db/';

/// The folder of the start of the application: `start_up.dart` hands out
/// the implementation of the data, `StartedApplication.data` (review of the
/// last round, r2). A screen imports no file of it but [applicationDataFile]
/// (decision D51 (a)), nor lib/main.dart.
const startUpFolder = 'lib/startup/';

/// The start of the application, which is not a screen either.
const mainFile = 'lib/main.dart';

/// The one file of [startUpFolder] that a screen may import: it is read for
/// what it hands out, with what it exports, through every export, as the
/// files of lib/data/repositories are ([isExposed]).
const applicationDataFile = 'lib/startup/application_data.dart';

/// The folder of the cell reminders: a screen imports no file of it
/// (decision D51 (a)), lib/app.dart included. Wave 4 wires the scheduler
/// with no exception (decision D53 (d)): the start-up builds the deletions
/// that go through it and hands them to lib/app.dart as [DiverDeletions]
/// (docs/step-7/database.md).
const remindersFolder = 'lib/reminders/';

/// The folder of the repositories.
const repositoriesFolder = 'lib/data/repositories/';

/// The folder of the seeding of the shipped content, which is not a screen:
/// it holds the shipped content, and no screen imports a file of it
/// (decision D53 (b)).
const seedingFolder = 'lib/data/seeding/';

/// The layer and the shipped content: no file that a screen may import gives
/// them out by a public name, and no screen holds a value of their type.
const layerTypes = {'LocalDatabase', 'ShippedContent'};

/// The implementations of the repositories and the opened data: a screen that
/// holds one could reach what the class keeps for the code that is not a
/// screen (decision D48 (a)). The classes that start and close a run are not
/// here: milestone M5 decides how its screens reach them (through the
/// runs repository, `DiverData.runs()`, whose implementation keeps them).
const implementationTypes = {
  'DatabaseRunsRepository',
  'DatabaseUnitsRepository',
  'DatabaseDiverSettingsRepository',
  'DatabaseCatalogueRepository',
  'DatabaseCurrentCellTypes',
  'DatabaseLevelEditor',
  'DatabaseApplicationData',
  'OpenedData',
};

/// The packages of the database: a screen imports none of them and holds no
/// value of their types, since the connection that the layer keeps is a
/// database of drift (`AppDriftDatabase`): a value handed out as an `Object`
/// and cast to a class of drift would reach it.
const databasePackages = ['package:drift/', 'package:sqlite3/'];

/// What a screen may neither name nor hold a value of, whatever the form.
const screenRefusedTypes = {...layerTypes, ...implementationTypes};

/// The declarations of lib/data/db that a file of the repositories may hand
/// to a screen: the value types that docs/step-7/database.md lists ("A screen
/// imports the repositories, never the layer").
const layerValueTypes = {
  'DataChange',
  'DataArea',
  'NewCell',
  'UnitCorrection',
  'MeasurementSystem',
  'ManufactureDate',
  // The forms of a level and what a screen of the levels reads with them.
  'BoundLevel',
  'LevelLimit',
  'PartLevel',
  'ToleranceLevel',
  'UndecidedLevel',
  'CellTypeLevel',
  'ShippedLevelRow',
  'LevelScope',
  'WarningLevel',
  'LimitSide',
};

/// The only public names, among the files that a screen may import, that
/// give out the layer or the shipped content: the fields of the opened data
/// (and the parameters of its constructor that set them), which give the
/// database to the code that is not a screen (decision D48 (a);
/// database.md). A screen can hold no value of `OpenedData`: see
/// [screenRefusedTypes].
const openedDataMembers = {
  'OpenedData.database',
  'OpenedData.content',
  'OpenedData.new(database)',
  'OpenedData.new(content)',
};

/// The edit of a level and its reset, which trust the shipped level their
/// caller gives (decision D42 (d)): only `level_editor.dart` reaches them
/// outside the layer.
const levelWrites = {'editLevel', 'resetLevel'};

/// The deletion of a unit and of a cell by the repository of the units: a
/// screen deletes only through the seam of the frame, [deletionsSeamFile]
/// (decisions D45 (o), D51 (d)).
const seamDeletions = {'deleteUnit', 'deleteCell'};

/// The seam of the deletions, the one screen that calls [seamDeletions] of
/// the repository.
const deletionsSeamFile = 'lib/ui/common/diver_deletions.dart';

/// The implementation of the seam that the frame gives the screens
/// (`RepositoryDeletions` of [deletionsSeamFile]): only [frameFile] builds
/// it, so that no screen deletes past the instance of the frame, which wave
/// 4 replaces by the deletions through the scheduler (decision D53 (c)).
const frameDeletions = 'RepositoryDeletions';

/// The frame of the application, the one screen that builds
/// [frameDeletions].
const frameFile = 'lib/app.dart';

/// One thing that the wall refuses: where, and what.
final class Finding {
  /// [kind] found in [path] (from the root of the project) at [line].
  const Finding(this.path, this.line, this.kind, this.detail);

  /// The file, from the root of the project.
  final String path;

  /// The line, from 1.
  final int line;

  /// What was found.
  final FindingKind kind;

  /// What was named, imported or typed.
  final String detail;

  @override
  String toString() => '$path:$line: ${kind.name}: $detail';
}

/// What the wall refuses.
enum FindingKind {
  /// A directive of a screen whose address is a file of lib/data/db.
  importsLayer,

  /// A directive of a screen whose address is a file of lib/startup other
  /// than application_data.dart, or lib/main.dart.
  importsStartUp,

  /// A directive of a screen whose address is a file of lib/reminders.
  importsReminders,

  /// A directive of a screen whose address is a file of lib/data/seeding
  /// (decision D53 (b)).
  importsSeeding,

  /// A directive whose address the analyzer could not read: it is refused,
  /// since it cannot be told where it leads.
  unreadableAddress,

  /// A name in a screen of a type of [screenRefusedTypes], or of one of its
  /// members reached statically (a constructor, a static member).
  namesRefused,

  /// A type in a screen that is, or contains, a type of
  /// [screenRefusedTypes]: of an expression, a variable, a parameter, a
  /// field, a return, a type written.
  typedRefused,

  /// In a screen, a member access whose element the analyzer does not
  /// resolve (a method, a getter, a setter, an index, an operator, a field
  /// of an object pattern, an assignment), anything on a receiver of type
  /// `dynamic` (or a type parameter bounded by it), a call whose type is not
  /// a function type (a value of type `dynamic` or `Function`), a loop or a
  /// spread over `dynamic`, an object pattern of type `dynamic` or
  /// `Function`, a type parameter bounded by `dynamic` or `Function`, and
  /// `Function.apply`.
  dynamicCall,

  /// In a screen other than [deletionsSeamFile], a call, a tear-off or a
  /// symbol of [seamDeletions] of the repository of the units.
  deletesOutsideSeam,

  /// In a screen other than [frameFile], a call or a tear-off of a
  /// constructor of [frameDeletions] (decision D53 (c)).
  buildsDeletions,

  /// A file that a screen may import hands out a declaration of lib/data/db
  /// that is not a value type.
  exportsLayer,

  /// A file that a screen may import gives the layer or the shipped content
  /// out by a public name.
  givesLayer,

  /// A call or a tear-off of the edit of a level or of its reset outside the
  /// layer and the editor of the levels.
  writesLevel,
}

/// The project of [root], read by the analyzer, with [overlay] (a path from
/// the root to a text): files that the test adds, never written on disk.
final class Wall {
  Wall._(this.root, this._collection);

  /// Reads the project at [root] (an absolute path), with [overlay].
  factory Wall.open(String root, {Map<String, String> overlay = const {}}) {
    final provider = OverlayResourceProvider(PhysicalResourceProvider.INSTANCE);
    for (final MapEntry(key: path, value: text) in overlay.entries) {
      provider.setOverlay('$root/$path', content: text, modificationStamp: 0);
    }
    return Wall._(
      root,
      AnalysisContextCollection(
        includedPaths: ['$root/lib'],
        resourceProvider: provider,
        sdkPath: dartSdkPath(),
      ),
    );
  }

  /// The root of the project.
  final String root;

  final AnalysisContextCollection _collection;

  /// Frees the analyzer.
  Future<void> dispose() => _collection.dispose();

  String _relative(String fullPath) => fullPath.startsWith('$root/')
      ? fullPath.substring(root.length + 1)
      : fullPath;

  /// What the screen [path] (from the root) does that the wall refuses, with
  /// every file of its library.
  Future<List<Finding>> screen(String path) async {
    final session = _collection.contextFor('$root/$path').currentSession;
    final result = await session.getResolvedLibraryContaining('$root/$path');
    if (result is! ResolvedLibraryResult) {
      throw StateError('$path is not read by the analyzer: $result');
    }
    final findings = <String, Finding>{};
    for (final unit in result.units) {
      final visitor = _ScreenVisitor(this, _relative(unit.path), unit);
      unit.unit.accept(visitor);
      for (final f in visitor.findings) {
        findings.putIfAbsent('$f', () => f);
      }
    }
    return findings.values.toList();
  }

  /// The errors and the warnings of the analyzer in the library of [path]
  /// (from the root), with their line: what the analysis of tools/check.sh
  /// refuses before any test runs. The lints are not computed here.
  Future<List<String>> problems(String path) async {
    final session = _collection.contextFor('$root/$path').currentSession;
    final result = await session.getResolvedLibraryContaining('$root/$path');
    if (result is! ResolvedLibraryResult) {
      throw StateError('$path is not read by the analyzer: $result');
    }
    return [
      for (final unit in result.units)
        for (final d in unit.diagnostics)
          if (d.severity != Severity.info)
            '${_relative(unit.path)}:'
                '${unit.lineInfo.getLocation(d.offset).lineNumber}: '
                '${d.diagnosticCode.lowerCaseName}',
    ];
  }

  /// What the wall and the analysis refuse in each of the screens [paths]
  /// (from the root): every file that fails is reported, not the first
  /// only (review of the wall of task G, remark).
  Future<List<String>> refusals(Iterable<String> paths) async => [
    for (final path in paths) ...[
      for (final f in await screen(path)) '$f',
      for (final p in await problems(path)) 'analysis: $p',
    ],
  ];

  /// What the file [path] (from the root), that a screen may import, hands
  /// out of the layer: through its own public names and through every
  /// export, followed to its end.
  /// [exemptOpenedData] false reads the fields of the opened data as any
  /// other: the test shows so that they are the only names exempted.
  Future<List<Finding>> exposed(
    String path, {
    bool exemptOpenedData = true,
  }) async {
    final session = _collection.contextFor('$root/$path').currentSession;
    final result = await session.getLibraryByUri(
      'package:universal_ccr_checklist/${path.substring('lib/'.length)}',
    );
    if (result is! LibraryElementResult) {
      throw StateError('$path is not read by the analyzer: $result');
    }
    final findings = <String, Finding>{};
    void add(Finding f) => findings.putIfAbsent('$f', () => f);
    final names = result.element.exportNamespace.definedNames2;
    for (final MapEntry(key: name, value: element) in names.entries) {
      final from = _libraryPath(element);
      if (from != null && from.startsWith(layerFolder)) {
        if (!layerValueTypes.contains(name)) {
          add(Finding(path, 0, FindingKind.exportsLayer, '$name of $from'));
        }
      }
      for (final given in _givenOut(element, exemptOpenedData)) {
        add(Finding(path, 0, FindingKind.givesLayer, given));
      }
    }
    return findings.values.toList();
  }

  /// The private fields of the class [className] of the file [path] (from
  /// the root) whose type is, or contains, the layer or the shipped content:
  /// what the class keeps, and what [exposed] would see if it were public.
  Future<List<String>> keptPrivate(String path, String className) async {
    final session = _collection.contextFor('$root/$path').currentSession;
    final result = await session.getLibraryByUri(
      'package:universal_ccr_checklist/${path.substring('lib/'.length)}',
    );
    if (result is! LibraryElementResult) {
      throw StateError('$path is not read by the analyzer: $result');
    }
    final cls = result.element.classes.firstWhere((c) => c.name == className);
    return [
      for (final field in cls.fields)
        if (field.isPrivate && _contains(field.type, layerTypes) != null)
          '${field.name}',
    ];
  }

  String? _libraryPath(Element element) {
    final library = element.library;
    if (library == null) return null;
    return _relative(library.firstFragment.source.fullName);
  }

  /// Whether [element] is declared by a package of the database (drift,
  /// sqlite3): see [databasePackages].
  bool _isOfDatabasePackage(Element element) {
    final uri = '${element.library?.uri}';
    return databasePackages.any(uri.startsWith);
  }

  bool _isOurs(Element element) =>
      _libraryPath(element)?.startsWith('lib/') ?? false;

  /// Whether [element] is a class of lib/ named by [names].
  bool _isRefused(Element? element, Set<String> names) =>
      element is InterfaceElement &&
      names.contains(element.name) &&
      _isOurs(element);

  /// The first type of [names] that [type] is, or contains (a type argument,
  /// a field of a record, a parameter or the return of a function type, the
  /// arguments of an alias), or a subtype of; null when it contains none.
  /// [seen] holds the type parameters whose bound is already being read: a
  /// parameter bounded by itself (`T extends Comparable<T>`) is read once
  /// (review of the correction of the wall of task G, M1).
  String? _contains(
    DartType? type,
    Set<String> names, [
    Set<TypeParameterElement>? seen,
  ]) {
    if (type == null) return null;
    final visited = seen ?? <TypeParameterElement>{};
    String? inner(DartType? t) => _contains(t, names, visited);
    if (type.alias case final alias?) {
      for (final a in alias.typeArguments) {
        if (inner(a) case final n?) return n;
      }
    }
    switch (type) {
      case InterfaceType():
        final element = type.element;
        if (_isRefused(element, names)) return element.name;
        for (final s in element.allSupertypes) {
          if (_isRefused(s.element, names)) return s.element.name;
        }
        if (names == screenRefusedTypes && _isOfDatabasePackage(element)) {
          return '${element.library.uri}: ${element.name}';
        }
        // An extension type holds its representation (review of the wall of
        // task G, P12).
        if (element is ExtensionTypeElement) {
          if (inner(type.extensionTypeErasure) case final n?) {
            return n;
          }
        }
        for (final a in type.typeArguments) {
          if (inner(a) case final n?) return n;
        }
      case RecordType():
        for (final f in type.positionalFields) {
          if (inner(f.type) case final n?) return n;
        }
        for (final f in type.namedFields) {
          if (inner(f.type) case final n?) return n;
        }
      case FunctionType():
        if (inner(type.returnType) case final n?) return n;
        for (final p in type.formalParameters) {
          if (inner(p.type) case final n?) return n;
        }
        for (final t in type.typeParameters) {
          if (inner(t.bound) case final n?) return n;
        }
      case TypeParameterType():
        if (!visited.add(type.element)) return null;
        return inner(type.bound);
      default:
        return null;
    }
    return null;
  }

  /// What the public [element] gives out of the layer or the shipped
  /// content: each public name whose type is, or contains, one of them.
  List<String> _givenOut(Element element, bool exemptOpenedData) {
    final out = <String>[];
    void check(String name, DartType? type) {
      if (exemptOpenedData &&
          openedDataMembers.contains(name) &&
          _libraryPath(element) == applicationDataFile) {
        return;
      }
      if (_contains(type, layerTypes) case final n?) out.add('$name: $n');
    }

    void members(String owner, InstanceElement e) {
      // A field and the getter that it induces give the same finding.
      for (final f in e.fields) {
        if (f.isPublic) check('$owner.${f.name}', f.type);
      }
      for (final g in e.getters) {
        if (g.isPublic) check('$owner.${g.name}', g.returnType);
      }
      for (final s in e.setters) {
        if (s.isPublic) check('$owner.${s.name}=', s.type);
      }
      for (final m in e.methods) {
        if (m.isPublic) check('$owner.${m.name}', m.type);
      }
    }

    switch (element) {
      case InterfaceElement():
        final name = element.name ?? '?';
        for (final s in element.allSupertypes) {
          if (_isRefused(s.element, layerTypes)) {
            out.add('$name is a ${s.element.name}');
          }
        }
        if (element is ExtensionTypeElement) {
          if (_contains(element.typeErasure, layerTypes) case final n?) {
            out.add('$name holds a $n');
          }
        }
        // The members of the class and of the classes of lib/ it inherits.
        for (final e in [
          element,
          for (final s in element.allSupertypes)
            if (_isOurs(s.element)) s.element,
        ]) {
          members(name, e);
        }
        for (final c in element.constructors) {
          if (!c.isPublic) continue;
          for (final p in c.formalParameters) {
            // A parameter that sets a private field takes the layer in, and
            // hands nothing out.
            if (p is FieldFormalParameterElement &&
                (p.field?.isPrivate ?? false)) {
              continue;
            }
            check('$name.${c.name ?? 'new'}(${p.name})', p.type);
          }
        }
      case ExtensionElement():
        final name = element.name ?? 'extension';
        check('$name on', element.extendedType);
        members(name, element);
      case TypeAliasElement():
        check('${element.name}', element.aliasedType);
      // A top-level variable is read through its getter and its setter:
      // the export namespace lists those, never the variable (decision
      // D55 (d), the dead branch m20 of the review of the last round).
      case PropertyAccessorElement():
        check('${element.name}', element.type);
      case ExecutableElement():
        check('${element.name}', element.type);
      default:
        break;
    }
    return out;
  }
}

/// Reads a screen: its directives, its names, its static types and its
/// dynamic calls.
class _ScreenVisitor extends GeneralizingAstVisitor<void> {
  _ScreenVisitor(this.wall, this.path, this.unit);

  final Wall wall;
  final String path;
  final ResolvedUnitResult unit;
  final findings = <Finding>[];

  int _line(AstNode node) => unit.lineInfo.getLocation(node.offset).lineNumber;

  void _add(AstNode node, FindingKind kind, String detail) =>
      findings.add(Finding(path, _line(node), kind, detail));

  void _address(AstNode node, DirectiveUri? uri) {
    if (uri is! DirectiveUriWithSource) {
      _add(node, FindingKind.unreadableAddress, node.toSource());
      return;
    }
    if (databasePackages.any('${uri.source.uri}'.startsWith)) {
      _add(node, FindingKind.importsLayer, '${uri.source.uri}');
    } else {
      _target(node, wall._relative(uri.source.fullName));
    }
  }

  /// A directive, or the library of a part, that leads to [target] (from
  /// the root): refused when it is not a file that a screen may reach.
  void _target(AstNode node, String target) {
    if (target.startsWith(layerFolder)) {
      _add(node, FindingKind.importsLayer, target);
    } else if (target.startsWith(startUpFolder) &&
            target != applicationDataFile ||
        target == mainFile) {
      _add(node, FindingKind.importsStartUp, target);
    } else if (target.startsWith(remindersFolder)) {
      _add(node, FindingKind.importsReminders, target);
    } else if (target.startsWith(seedingFolder)) {
      _add(node, FindingKind.importsSeeding, target);
    }
  }

  void _type(AstNode node, DartType? type) {
    if (wall._contains(type, screenRefusedTypes) case final n?) {
      _add(node, FindingKind.typedRefused, n);
    }
  }

  /// Whether [type] is `dynamic`, or a type parameter bounded by it.
  static bool _isDynamicType(DartType? type) => switch (type) {
    DynamicType() => true,
    // The bound as declared: an unbounded parameter has none.
    TypeParameterType(:final element) => _isDynamicType(element.bound),
    _ => false,
  };

  /// Whether [type] lets any member be called: `dynamic` or `Function`, or
  /// a type parameter bounded by either.
  static bool _isLoose(DartType? type) => switch (type) {
    DynamicType() => true,
    // The bound as declared: an unbounded parameter has none.
    TypeParameterType(:final element) => _isLoose(element.bound),
    _ => type?.isDartCoreFunction ?? false,
  };

  /// Whether [type] is a record, whose fields have no element.
  static bool _isRecord(DartType? type) => switch (type) {
    RecordType() => true,
    // The bound as declared: an unbounded parameter has none.
    TypeParameterType(:final element) => _isRecord(element.bound),
    _ => false,
  };

  /// Whether [type] is a function type (not `Function`), whose `call` has
  /// no element: `f.call` torn off a typed function is not refused
  /// (review of the correction of the wall of task G, S5).
  static bool _isFunctionValue(DartType? type) => switch (type) {
    FunctionType() => true,
    // The bound as declared: an unbounded parameter has none.
    TypeParameterType(:final element) => _isFunctionValue(element.bound),
    _ => false,
  };

  /// Whether [name] torn off [target] is `call` of a typed function.
  static bool _isCallOfFunction(SimpleIdentifier name, Expression target) =>
      name.name == 'call' && _isFunctionValue(target.staticType);

  bool _isDynamic(Expression? e) => _isDynamicType(e?.staticType);

  /// Whether [node] is written by its parent (an assignment, `++`, `--`):
  /// the parent is read for it, with its read and its write elements.
  static bool _isWritten(AstNode node) => switch (node.parent) {
    AssignmentExpression(:final leftHandSide) => identical(leftHandSide, node),
    PrefixExpression(:final operand, :final operator) =>
      identical(operand, node) && operator.type.isIncrementOperator,
    PostfixExpression(:final operand, :final operator) =>
      identical(operand, node) && operator.type.isIncrementOperator,
    _ => false,
  };

  /// Whether [element] is `Function.apply` of dart:core.
  static bool _isFunctionApply(Element? element) =>
      element is MethodElement &&
      element.name == 'apply' &&
      element.enclosingElement?.name == 'Function' &&
      element.library.isDartCore;

  /// Whether [element] is a constructor of [frameDeletions], in a screen
  /// that is not [frameFile].
  bool _buildsDeletions(Element? element) =>
      path != frameFile &&
      element is ConstructorElement &&
      element.enclosingElement.name == frameDeletions &&
      wall._libraryPath(element) == deletionsSeamFile;

  /// Whether [element] is a member of the repository of the units, or of
  /// a class of lib/data that declares it, that [seamDeletions] names.
  bool _isRepositoryDeletion(Element? element) {
    if (element is! ExecutableElement) return false;
    final name = element.name;
    if (!seamDeletions.contains(name)) return false;
    final owner = element.enclosingElement;
    if (owner is! InterfaceElement) return false;
    return [owner, for (final s in owner.allSupertypes) s.element].any(
      (c) =>
          (wall._libraryPath(c)?.startsWith('lib/data/') ?? false) &&
          c.methods.any((m) => m.name == name),
    );
  }

  @override
  void visitComment(Comment node) {
    // A name in a comment is not code.
  }

  @override
  void visitNode(AstNode node) {
    switch (node) {
      case ImportDirective():
        _address(node, node.libraryImport?.uri);
        for (final c in node.configurations) {
          _address(c, c.resolvedUri);
        }
      case ExportDirective():
        _address(node, node.libraryExport?.uri);
        for (final c in node.configurations) {
          _address(c, c.resolvedUri);
        }
      case PartDirective():
        _address(node, node.partInclude?.uri);
      case PartOfDirective():
        // A file of a screen folder that is a part of a library elsewhere
        // is read with that library: its library is refused when it is the
        // layer.
        final library = unit.libraryElement.firstFragment.source.fullName;
        _target(node, wall._relative(library));
      case TypeParameter():
        // `T extends dynamic` or `T extends Function`: a value of type T
        // takes any call.
        if (_isLoose(node.declaredFragment?.element.bound)) {
          _add(node, FindingKind.dynamicCall, node.toSource());
        }
      case Declaration():
        final element = node.declaredFragment?.element;
        switch (element) {
          case VariableElement():
            _type(node, element.type);
          case ExecutableElement():
            _type(node, element.type);
          case TypeAliasElement():
            _type(node, element.aliasedType);
          case InterfaceElement():
            for (final s in element.allSupertypes) {
              _type(node, s);
            }
          default:
            break;
        }
      case FormalParameter():
        _type(node, node.declaredFragment?.element.type);
      case ConstructorName():
        if (_buildsDeletions(node.element)) {
          _add(node, FindingKind.buildsDeletions, frameDeletions);
        }
      case NamedType():
        _type(node, node.type);
        if (wall._isRefused(node.element, screenRefusedTypes)) {
          _add(node, FindingKind.namesRefused, node.name.lexeme);
        }
      case SimpleIdentifier():
        final element = node.element;
        final owner =
            element is ConstructorElement ||
                element is ExecutableElement && element.isStatic ||
                element is FieldElement && element.isStatic
            ? element?.enclosingElement
            : element;
        if (wall._isRefused(owner, screenRefusedTypes)) {
          _add(node, FindingKind.namesRefused, node.name);
        }
        if (_isFunctionApply(element)) {
          _add(node, FindingKind.dynamicCall, 'Function.apply');
        }
        if (_buildsDeletions(element)) {
          _add(node, FindingKind.buildsDeletions, frameDeletions);
        }
        if (path != deletionsSeamFile &&
            !node.inDeclarationContext() &&
            _isRepositoryDeletion(element)) {
          _add(node, FindingKind.deletesOutsideSeam, node.name);
        }
      case SymbolLiteral():
        for (final c in node.components) {
          if (path != deletionsSeamFile && seamDeletions.contains(c.lexeme)) {
            _add(node, FindingKind.deletesOutsideSeam, '#${c.lexeme}');
          }
        }
      default:
        break;
    }
    if (node is Expression) _type(node, node.staticType);
    _dynamic(node);
    super.visitNode(node);
  }

  /// A member access that the analyzer does not resolve, anything on
  /// `dynamic`, a call of a value of type `dynamic` or `Function`, a loop or
  /// a spread over `dynamic`, an object pattern of a loose type (decision
  /// D51 (b)). A record field has no element and is not refused.
  void _dynamic(AstNode node) {
    final call = switch (node) {
      MethodInvocation() =>
        _isDynamic(node.realTarget) || node.staticInvokeType is! FunctionType,
      PropertyAccess() =>
        _isDynamic(node.realTarget) ||
            !_isWritten(node) &&
                node.propertyName.element == null &&
                !_isRecord(node.realTarget.staticType) &&
                !_isCallOfFunction(node.propertyName, node.realTarget),
      PrefixedIdentifier() =>
        _isDynamic(node.prefix) ||
            !_isWritten(node) &&
                node.identifier.element == null &&
                !_isRecord(node.prefix.staticType) &&
                !_isCallOfFunction(node.identifier, node.prefix),
      IndexExpression() =>
        _isDynamic(node.realTarget) ||
            !_isWritten(node) && node.element == null,
      FunctionExpressionInvocation() =>
        _isLoose(node.function.staticType) ||
            node.staticInvokeType is! FunctionType,
      BinaryExpression() =>
        !const {
              TokenType.AMPERSAND_AMPERSAND,
              TokenType.BAR_BAR,
              TokenType.QUESTION_QUESTION,
            }.contains(node.operator.type) &&
            (_isDynamic(node.leftOperand) || node.element == null),
      PrefixExpression() =>
        node.operator.type != TokenType.BANG &&
            (_isDynamic(node.operand) ||
                node.element == null ||
                node.operator.type.isIncrementOperator &&
                    (node.readElement == null || node.writeElement == null)),
      PostfixExpression() =>
        node.operator.type != TokenType.BANG &&
            (_isDynamic(node.operand) ||
                node.element == null ||
                node.readElement == null ||
                node.writeElement == null),
      AssignmentExpression() =>
        node.writeElement == null ||
            node.operator.type != TokenType.EQ &&
                (node.readElement == null ||
                    node.readType is DynamicType ||
                    node.operator.type != TokenType.QUESTION_QUESTION_EQ &&
                        node.element == null),
      PatternField() => node.parent is ObjectPattern && node.element == null,
      ObjectPattern() => _isLoose(node.type.type),
      ForEachParts() => _isDynamic(node.iterable),
      SpreadElement() => _isDynamic(node.expression),
      _ => false,
    };
    if (call) _add(node, FindingKind.dynamicCall, node.toSource());
  }
}

/// The files of [files] (a path from the root to a text) outside lib/data/db
/// that call or tear off the edit of a level or its reset, through a
/// receiver, by a name or a symbol, each with the line; a mention in a
/// comment or a declaration of that name is not a call.
List<Finding> levelWriters(Map<String, String> files) => [
  for (final MapEntry(key: path, value: text) in files.entries)
    if (!path.startsWith(layerFolder))
      ...(_LevelWriteVisitor(
        path,
        parseString(content: text, path: path, throwIfDiagnostics: false),
      )..run()).findings,
];

class _LevelWriteVisitor extends RecursiveAstVisitor<void> {
  _LevelWriteVisitor(this.path, this.result);

  final String path;
  final ParseStringResult result;
  final findings = <Finding>[];

  void run() => result.unit.accept(this);

  void _add(AstNode node, String name) => findings.add(
    Finding(
      path,
      result.lineInfo.getLocation(node.offset).lineNumber,
      FindingKind.writesLevel,
      name,
    ),
  );

  @override
  void visitComment(Comment node) {}

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (levelWrites.contains(node.name) && !node.inDeclarationContext()) {
      _add(node, node.name);
    }
  }

  @override
  void visitSymbolLiteral(SymbolLiteral node) {
    for (final c in node.components) {
      if (levelWrites.contains(c.lexeme)) _add(node, '#${c.lexeme}');
    }
  }
}

/// The Dart SDK of the Flutter that runs the test: the analyzer needs it,
/// and the test runs inside the engine's tester, not the `dart` command.
String dartSdkPath() {
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    final sdk = '$flutterRoot/bin/cache/dart-sdk';
    if (Directory(sdk).existsSync()) return sdk;
  }
  // The tester lives in <flutter>/bin/cache/artifacts/engine/<platform>/.
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    final sdk = Directory('${dir.path}/dart-sdk');
    if (File('${sdk.path}/version').existsSync()) return sdk.path;
    dir = dir.parent;
  }
  throw StateError('no Dart SDK found for ${Platform.resolvedExecutable}');
}
