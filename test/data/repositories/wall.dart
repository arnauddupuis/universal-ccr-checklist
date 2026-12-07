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

/// The folders of the screens, from the root of the project.
const screenFolders = ['lib/ui/', 'lib/navigation/', 'lib/widgets/'];

/// The folder of the database layer, from the root of the project.
const layerFolder = 'lib/data/db/';

/// The start of the application: it hands out the implementation of the
/// data, `StartedApplication.data` (review of the last round, r2).
const startUpFile = 'lib/startup/start_up.dart';

/// The files that a screen may import and that are read for what they hand
/// out, with what they export, through every export: every file of
/// lib/data/repositories, a new one included, and this one.
const applicationDataFile = 'lib/startup/application_data.dart';

/// The folder of the repositories.
const repositoriesFolder = 'lib/data/repositories/';

/// The layer and the shipped content: no file that a screen may import gives
/// them out by a public name, and no screen holds a value of their type.
const layerTypes = {'LocalDatabase', 'ShippedContent'};

/// The implementations of the repositories and the opened data: a screen that
/// holds one could reach what the class keeps for the code that is not a
/// screen (decision D48 (a)). The classes that start and close a run are not
/// here: milestone M5 decides how its screens reach them.
const implementationTypes = {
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

  /// A directive of a screen whose address is lib/startup/start_up.dart.
  importsStartUp,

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

  /// A call in a screen on a receiver of type `dynamic`, or of a value of
  /// type `Function`.
  dynamicCall,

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
  String? _contains(DartType? type, Set<String> names) {
    if (type == null) return null;
    if (type.alias case final alias?) {
      for (final a in alias.typeArguments) {
        if (_contains(a, names) case final n?) return n;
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
        for (final a in type.typeArguments) {
          if (_contains(a, names) case final n?) return n;
        }
      case RecordType():
        for (final f in type.positionalFields) {
          if (_contains(f.type, names) case final n?) return n;
        }
        for (final f in type.namedFields) {
          if (_contains(f.type, names) case final n?) return n;
        }
      case FunctionType():
        if (_contains(type.returnType, names) case final n?) return n;
        for (final p in type.formalParameters) {
          if (_contains(p.type, names) case final n?) return n;
        }
        for (final t in type.typeParameters) {
          if (_contains(t.bound, names) case final n?) return n;
        }
      case TypeParameterType():
        return _contains(type.bound, names);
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
      case TopLevelVariableElement():
        check('${element.name}', element.type);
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
    final target = wall._relative(uri.source.fullName);
    if (databasePackages.any('${uri.source.uri}'.startsWith)) {
      _add(node, FindingKind.importsLayer, '${uri.source.uri}');
    } else if (target.startsWith(layerFolder)) {
      _add(node, FindingKind.importsLayer, target);
    } else if (target == startUpFile) {
      _add(node, FindingKind.importsStartUp, target);
    }
  }

  void _type(AstNode node, DartType? type) {
    if (wall._contains(type, screenRefusedTypes) case final n?) {
      _add(node, FindingKind.typedRefused, n);
    }
  }

  bool _isDynamic(Expression? e) => e?.staticType is DynamicType;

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
        final target = wall._relative(library);
        if (target.startsWith(layerFolder)) {
          _add(node, FindingKind.importsLayer, target);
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
      default:
        break;
    }
    if (node is Expression) _type(node, node.staticType);
    _dynamic(node);
    super.visitNode(node);
  }

  /// A call on `dynamic`, or of a value of type `dynamic` or `Function`.
  void _dynamic(AstNode node) {
    final call = switch (node) {
      MethodInvocation() =>
        _isDynamic(node.realTarget) ||
            node.realTarget == null &&
                node.staticInvokeType is DynamicType &&
                node.methodName.element is! ExecutableElement,
      PropertyAccess() => _isDynamic(node.realTarget),
      PrefixedIdentifier() => _isDynamic(node.prefix),
      IndexExpression() => _isDynamic(node.realTarget),
      FunctionExpressionInvocation() =>
        _isDynamic(node.function) ||
            (node.function.staticType?.isDartCoreFunction ?? false),
      BinaryExpression() =>
        _isDynamic(node.leftOperand) &&
            !const {
              TokenType.AMPERSAND_AMPERSAND,
              TokenType.BAR_BAR,
              TokenType.QUESTION_QUESTION,
            }.contains(node.operator.type),
      PrefixExpression() =>
        _isDynamic(node.operand) && node.operator.type != TokenType.BANG,
      PostfixExpression() =>
        _isDynamic(node.operand) && node.operator.type != TokenType.BANG,
      AssignmentExpression() =>
        node.readType is DynamicType &&
            node.operator.type != TokenType.EQ &&
            node.operator.type != TokenType.QUESTION_QUESTION_EQ,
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
