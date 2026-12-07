// The fixtures of the wall test (screens_reach_the_repositories_test.dart):
// every probe and fault of the three reviews that broke the wall, the
// fixtures that the test held before it read the sources with the analyzer,
// and the ways around the wall that its author tried. Test fixtures only:
// none is a file of lib/, and the test gives them to the analyzer in memory,
// never on disk. They hold no domain value.
import 'wall.dart';

/// How a file of a fixture is read.
enum Read {
  /// As a screen: its directives, names, types and dynamic calls.
  screen,

  /// As a file that a screen may import: what it hands out.
  exposed,
}

/// One file of a fixture that the test reads, with what the wall must find
/// in it and whether the analysis of tools/check.sh refuses it.
final class Checked {
  /// [path] (from the root of the project) read as [read]; the wall finds
  /// exactly the kinds [finds]; [analysis] is whether the analyzer gives an
  /// error or a warning in it.
  const Checked(this.path, this.read, this.finds, {this.analysis = false});

  /// The file, from the root of the project.
  final String path;

  /// How it is read.
  final Read read;

  /// The kinds of what the wall finds in it, all of them.
  final Set<FindingKind> finds;

  /// Whether the analysis refuses it.
  final bool analysis;
}

/// A fixture: files added to the project in memory, and what is read.
final class Fixture {
  /// The fixture [id], from [origin], made of [files] (a path from the root
  /// to a text), whose files [checked] are read.
  const Fixture(this.id, this.origin, this.files, this.checked);

  /// Its name, as the reviews named it.
  final String id;

  /// Where it comes from.
  final String origin;

  /// The files that it adds.
  final Map<String, String> files;

  /// What is read, and what must be found.
  final List<Checked> checked;
}

const _s = Read.screen;
const _x = Read.exposed;
const _importsLayer = FindingKind.importsLayer;
const _importsStartUp = FindingKind.importsStartUp;
const _names = FindingKind.namesRefused;
const _typed = FindingKind.typedRefused;
const _dynamic = FindingKind.dynamicCall;
const _exports = FindingKind.exportsLayer;
const _gives = FindingKind.givesLayer;

// The fixtures that only import, or only keep a private field, are not
// refused by the analysis for that alone.
const _unusedImport = '// ignore_for_file: unused_import\n';
const _unusedField = '// ignore_for_file: unused_field\n';

const _firstReview = 'review of the writes of E (wall-first-review)';
const _unitsReview =
    'docs/step-7/reviews/m4/wave-2-correction-review-e-units-and-cells.md';
const _editorReview =
    'docs/step-7/reviews/m4/wave-2-correction-review-e-level-editor.md, S1';
const _lastReview = 'docs/step-7/reviews/m4/wave-2-last-round-review.md';
const _before = 'held by the test before it read the sources with the analyzer';
const _around = 'a way around the wall tried by the author of this test';

/// The fixtures that a file of lib/ itself gives, built when the test runs:
/// a copy of units_repository.dart under another name, with the change that
/// the review of the last round made in it.
const unitsRepositoryChanges = {
  // cf2: a public getter of the database.
  'cf2': [
    (
      '  final db.LocalDatabase _database;\n',
      '  final db.LocalDatabase _database;\n\n'
          '  db.LocalDatabase get database => _database;\n',
    ),
  ],
  // cf3: a public getter whose type is a typedef of the database.
  'cf3': [
    (
      '  final db.LocalDatabase _database;\n',
      '  final db.LocalDatabase _database;\n\n'
          '  Layer get database => _database;\n',
    ),
    (
      'abstract interface class UnitsRepository {',
      'typedef Layer = db.LocalDatabase;\n\n'
          'abstract interface class UnitsRepository {',
    ),
  ],
  // cf7: the database inside a record.
  'cf7': [
    (
      '  final db.LocalDatabase _database;\n',
      '  final db.LocalDatabase _database;\n\n'
          '  (db.LocalDatabase, int) get pair => (_database, 1);\n',
    ),
  ],
};

/// The path of the copy of units_repository.dart of the fault [id].
String unitsRepositoryCopy(String id) =>
    'lib/data/repositories/zzwall_${id}_units_repository.dart';

/// The fixtures written here.
const fixtures = [
  // ------------------------------------------- the first review of E: a to d
  Fixture(
    'a',
    _firstReview,
    {
      'lib/ui/zzwall_a/probe_a_editor_database.dart': r'''
// REVIEW PROBE: a screen reaches every write of the layer through
// LevelEditor.database, with no import of lib/data/db.
import '../../data/repositories/level_editor.dart';

Future<void> probeA(LevelEditor editor) async {
  await editor.database.deleteUnit(1);
  await editor.database.setCellRemovalDate(1, (await editor.database.cell(1))!.installationDate!);
  await editor.database.cancelRun(1);
}
''',
    },
    [
      Checked(
        'lib/ui/zzwall_a/probe_a_editor_database.dart',
        _s,
        {},
        analysis: true,
      ),
    ],
  ),
  Fixture(
    'b',
    _firstReview,
    {
      'lib/ui/zzwall_b/probe_b_package_dotdot.dart': r'''
// REVIEW PROBE: a package import with ".." into the layer.
import 'package:universal_ccr_checklist/data/repositories/../db/local_database.dart';

Future<void> probeB(LocalDatabase d) => d.deleteUnit(1);
''',
    },
    [
      Checked('lib/ui/zzwall_b/probe_b_package_dotdot.dart', _s, {
        _importsLayer,
        _names,
        _typed,
      }),
    ],
  ),
  Fixture(
    'c',
    _firstReview,
    {
      'lib/ui/zzwall_c/probe_c_conditional.dart': r'''
// REVIEW PROBE: a conditional import into the layer.
import '../../data/repositories/units_repository.dart'
    if (dart.library.io) '../../data/db/local_database.dart';

Object probeC() => DataChange;
''',
    },
    [
      Checked('lib/ui/zzwall_c/probe_c_conditional.dart', _s, {_importsLayer}),
    ],
  ),
  Fixture(
    'd',
    _firstReview,
    {
      'lib/ui/zzwall_d/probe_d_diverdata.dart': r'''
// REVIEW PROBE: from DiverData to the layer, with no import of lib/data/db.
import '../../startup/application_data.dart';

Future<void> probeD(DiverData data) async {
  final editor = await data.levelEditor();
  await editor.database.addUnit(throw UnimplementedError());
}
''',
    },
    [Checked('lib/ui/zzwall_d/probe_d_diverdata.dart', _s, {}, analysis: true)],
  ),
  // ------------------------------------------- the review of the units: e to m
  Fixture(
    'e',
    _unitsReview,
    {
      'lib/ui/zzwall_e/probe_e_units_cast.dart': r'''
// REVIEW PROBE (item 7): a screen reaches writes of the layer through a cast
// of what DiverData gives, with no import of lib/data/db.
import '../../data/repositories/diver_settings_repository.dart';
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';

Future<void> probeE(DiverData data) async {
  final units = await data.units();
  final layer = (units as DatabaseUnitsRepository).database;
  await layer.cancelRun(1);
  await layer.completeRun(1);
  await layer.deleteCell(1);
  final settings = await data.diverSettings();
  await (settings as DatabaseDiverSettingsRepository).database.deleteUnit(1);
}

Object probeE2(UnitsRepository u) => (u as DatabaseUnitsRepository).content;
''',
    },
    [
      Checked('lib/ui/zzwall_e/probe_e_units_cast.dart', _s, {
        _names,
        _typed,
      }, analysis: true),
    ],
  ),
  Fixture(
    'f',
    _unitsReview,
    {
      'lib/ui/zzwall_f/probe_f_open.dart': r'''
// REVIEW PROBE (item 7): through the public open() of the implementation of DiverData.
import '../../startup/application_data.dart';

Future<void> probeF(DiverData data) async {
  final opened = await (data as DatabaseApplicationData).open();
  await opened.database.cancelRun(1);
  await opened.database.deleteUnit(1);
}
''',
    },
    [
      Checked('lib/ui/zzwall_f/probe_f_open.dart', _s, {_names, _typed}),
    ],
  ),
  Fixture(
    'g',
    _unitsReview,
    {
      'lib/navigation/zzwall_g/probe_g_others.dart': r'''
// REVIEW PROBE (item 7): CurrentCellTypes and CatalogueRepository, cast.
import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/current_cell_types.dart';
import '../../startup/application_data.dart';

Future<void> probeG(ApplicationData app, CellRulesData rules) async {
  final c = await app.catalogue();
  await (c as DatabaseCatalogueRepository).database.cancelRun(1);
  final t = await rules.currentCellTypes();
  await (t as DatabaseCurrentCellTypes).database.deleteUnit(1);
}
''',
    },
    [
      Checked('lib/navigation/zzwall_g/probe_g_others.dart', _s, {
        _names,
        _typed,
      }, analysis: true),
    ],
  ),
  Fixture(
    'h',
    _unitsReview,
    {
      'lib/ui/zzwall_h/probe_h_comment.dart': r'''
// REVIEW PROBE (item 5): a comment between the keyword and the address.
import /* x */ '../../data/db/local_database.dart';

Future<void> probeH(LocalDatabase d) => d.deleteUnit(1);
''',
    },
    [
      Checked('lib/ui/zzwall_h/probe_h_comment.dart', _s, {
        _importsLayer,
        _names,
        _typed,
      }),
    ],
  ),
  Fixture(
    'i',
    _unitsReview,
    {
      'lib/ui/zzwall_i/probe_i_adjacent.dart': r'''
// REVIEW PROBE (item 5): an address of two adjacent string literals.
import '../../data/' 'db/local_database.dart';

Future<void> probeI(LocalDatabase d) => d.deleteUnit(1);
''',
    },
    [
      Checked('lib/ui/zzwall_i/probe_i_adjacent.dart', _s, {
        _importsLayer,
        _names,
        _typed,
      }),
    ],
  ),
  Fixture(
    'j',
    _unitsReview,
    {
      'lib/ui/zzwall_j/probe_j_percent.dart': r'''
// REVIEW PROBE (item 5): a percent-encoded segment.
import '../../data/%64b/local_database.dart';

Future<void> probeJ(LocalDatabase d) => d.deleteUnit(1);
''',
    },
    [
      Checked('lib/ui/zzwall_j/probe_j_percent.dart', _s, {
        _importsLayer,
        _names,
        _typed,
      }),
    ],
  ),
  Fixture(
    'k',
    _unitsReview,
    {
      'lib/ui/zzwall_k/probe_k_deferred.dart': r'''
// REVIEW PROBE (item 5): a deferred import with a prefix.
import '../../data/db/local_database.dart' deferred as layer;

Future<void> probeK(Object d) async {
  await layer.loadLibrary();
  await (d as layer.LocalDatabase).deleteUnit(1);
}
''',
    },
    [
      // A deferred type in a cast: the analysis refuses it too.
      Checked('lib/ui/zzwall_k/probe_k_deferred.dart', _s, {
        _importsLayer,
        _names,
        _typed,
      }, analysis: true),
    ],
  ),
  Fixture(
    'l',
    '$_unitsReview (the address of the chain renamed to zzwall_l_chain.dart)',
    {
      'lib/ui/zzwall_l/probe_l_chain.dart': r'''
// REVIEW PROBE (item 5): an export chain through a file of lib/data/repositories
// (zz_chain.dart below, which the wall allows to import the layer).
import '../../data/repositories/zzwall_l_chain.dart';

Future<void> probeL(LocalDatabase d) => d.deleteUnit(1);
''',
      'lib/data/repositories/zzwall_l_chain.dart': r'''
// REVIEW PROBE (item 5): put in lib/data/repositories, re-exports the layer.
export '../db/local_database.dart' show LocalDatabase;
''',
    },
    [
      Checked('lib/ui/zzwall_l/probe_l_chain.dart', _s, {_names, _typed}),
      Checked('lib/data/repositories/zzwall_l_chain.dart', _x, {_exports}),
    ],
  ),
  Fixture(
    'm',
    _unitsReview,
    {
      'lib/ui/zzwall_m/probe_m_upper.dart': r'''
// REVIEW PROBE (item 5): an import whose keyword is not at the start of a line.
library; import '../../data/db/local_database.dart';

Future<void> probeM(LocalDatabase d) => d.deleteUnit(1);
''',
    },
    [
      Checked('lib/ui/zzwall_m/probe_m_upper.dart', _s, {
        _importsLayer,
        _names,
        _typed,
      }),
    ],
  ),
  // ------------------------------------------- the review of the editor, S1
  Fixture(
    'editor-cast',
    '$_editorReview (rebuilt from its text by the review of the last round)',
    {
      'lib/widgets/zzwall_editor/probe_e_cast.dart': r'''
// RECONSTRUCTED from the review of the editor, S1 (the reviewer's file is no
// longer on disk): imports only level_editor.dart, units_repository.dart and
// application_data.dart; reaches the layer by casts, and builds an editor over
// a shipped content that the screen chooses.
import '../../data/repositories/level_editor.dart';
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';

Future<void> probeEditorCast(DiverData data) async {
  final opened = await (data as DatabaseApplicationData).open();
  await opened.database.deleteUnit(1);
  final units = (await data.units()) as DatabaseUnitsRepository;
  final layer = units.database;
  final content = units.content;
  DatabaseLevelEditor(layer, content);
}
''',
    },
    [
      Checked('lib/widgets/zzwall_editor/probe_e_cast.dart', _s, {
        _names,
        _typed,
      }, analysis: true),
    ],
  ),
  // ------------------------------------------- the review of the last round
  Fixture(
    'cf1',
    _lastReview,
    {
      'lib/data/repositories/zzwall_cf1.dart':
          "export '../db/local_database.dart';\n",
    },
    [
      Checked('lib/data/repositories/zzwall_cf1.dart', _x, {_exports}),
    ],
  ),
  Fixture(
    'cf4',
    _lastReview,
    {
      'lib/data/repositories/zzwall_cf4.dart':
          "export 'package:universal_ccr_checklist/data/db/local_database.dart' "
          'show LocalDatabase;\n',
    },
    [
      Checked('lib/data/repositories/zzwall_cf4.dart', _x, {_exports}),
    ],
  ),
  Fixture(
    'cf5',
    _lastReview,
    {
      'lib/ui/zzwall_cf5.dart':
          "import '../startup/application_data.dart';\nOpenedData? o;\n",
    },
    [
      Checked('lib/ui/zzwall_cf5.dart', _s, {_names, _typed}),
    ],
  ),
  Fixture(
    'cf6',
    _lastReview,
    {
      'lib/data/repositories/zzwall_cf6.dart':
          "import '../db/local_database.dart';\n"
          'class Z { Z(this.database); final LocalDatabase database; }\n',
    },
    [
      Checked('lib/data/repositories/zzwall_cf6.dart', _x, {_gives}),
    ],
  ),
  Fixture(
    'r1',
    _lastReview,
    {
      'lib/ui/zzwall_r1/probe_r1_dynamic.dart': r'''
// REVIEW PROBE r1: the opened data reached with no name of an implementation.
import '../../startup/application_data.dart';

Future<void> probeR1(DiverData data) async {
  final dynamic opened = await (data as dynamic).open();
  await opened.database.cancelRun(1);
}
''',
    },
    [
      Checked('lib/ui/zzwall_r1/probe_r1_dynamic.dart', _s, {_dynamic}),
    ],
  ),
  Fixture(
    'r2',
    _lastReview,
    {
      'lib/ui/zzwall_r2/probe_r2_startup.dart': r'''
// REVIEW PROBE r2: a helper of lib/startup that returns the implementation;
// the type is inferred, never named.
import '../../startup/start_up.dart';

Future<void> probeR2(StartedApplication app) async {
  final opened = await app.data.open();
  await opened.database.deleteUnit(1);
  final layer = opened.content;
  layer.toString();
}
''',
    },
    [
      Checked('lib/ui/zzwall_r2/probe_r2_startup.dart', _s, {
        _importsStartUp,
        _typed,
      }),
    ],
  ),
  Fixture(
    'r3',
    _lastReview,
    {
      'lib/ui/zzwall_r3/probe_r3_pattern.dart': r'''
// REVIEW PROBE r3: no name, the Provider-like object read by a dynamic call
// on what units() gives (the private field is not reachable dynamically).
import '../../startup/application_data.dart';

Future<void> probeR3(DiverData data) async {
  final dynamic units = await data.units();
  await units._database.cancelRun(1);
}
''',
    },
    [
      Checked('lib/ui/zzwall_r3/probe_r3_pattern.dart', _s, {_dynamic}),
    ],
  ),
  // ------------------------------------------- held by the test before
  Fixture(
    'old-directives',
    _before,
    {
      'lib/ui/zzwall_old/a.dart':
          '$_unusedImport'
          "import '../../data/db/local_database.dart';",
      'lib/navigation/zzwall_old.dart':
          '$_unusedImport'
          "import 'package:universal_ccr_checklist/data/db/local_database.dart';",
      'lib/widgets/date_field/zzwall_old.dart':
          "export '../../data/db/manufacture_date.dart' show ManufactureDate;",
      'lib/ui/zzwall_old.dart':
          '$_unusedImport'
          'import "../data/db/open_local_database.dart";',
      'lib/ui/zzwall_old/b.dart':
          '$_unusedImport'
          "import '../../data/repositories/units_repository.dart'\n"
          "    if (dart.library.io) '../../data/db/local_database.dart';",
      'lib/widgets/zzwall_old.dart':
          "export '../data/repositories/units_repository.dart'\n"
          "    if (dart.library.js_interop) '../data/repositories/x.dart'\n"
          '    if (dart.library.io) "../data/./db/manufacture_date.dart"\n'
          '    show ManufactureDate;',
    },
    [
      Checked('lib/ui/zzwall_old/a.dart', _s, {_importsLayer}),
      Checked('lib/navigation/zzwall_old.dart', _s, {_importsLayer}),
      Checked('lib/widgets/date_field/zzwall_old.dart', _s, {_importsLayer}),
      Checked('lib/ui/zzwall_old.dart', _s, {_importsLayer}),
      Checked('lib/ui/zzwall_old/b.dart', _s, {_importsLayer}),
      // Its second address names a file that does not exist: the analysis
      // does not see it, since that condition is not the one it reads.
      Checked('lib/widgets/zzwall_old.dart', _s, {_importsLayer}),
    ],
  ),
  Fixture(
    'old-allowed',
    _before,
    {
      'lib/ui/zzwall_ok/a.dart':
          "import 'package:material_ui/material_ui.dart';\n"
          "import '../../data/repositories/units_repository.dart';\n"
          "import 'package:universal_ccr_checklist/data/db/../repositories/"
          "units_repository.dart' as u;\n"
          "import '../../data/repositories/units_repository.dart'\n"
          "    if (dart.library.io) '../../data/repositories/diver_settings_repository.dart' as c;\n"
          "import '../../data/repositories/diver_settings_repository.dart';\n"
          "import '../../data/repositories/catalogue_repository.dart';\n"
          "import '../../data/repositories/current_cell_types.dart';\n"
          "import '../../data/repositories/level_editor.dart';\n"
          "import '../../data/repositories/run_starter.dart';\n"
          "import '../../data/repositories/run_closer.dart';\n"
          "import '../../startup/application_data.dart';\n"
          '/// Not a [DatabaseUnitsRepository], nor [OpenedData], nor a\n'
          '/// [LocalDatabase].\n'
          '// nor OpenedData\n'
          '/* DatabaseApplicationData */\n'
          'Future<void> f(DiverData d, UnitsRepository r, LevelEditor e,\n'
          '    DiverSettingsRepository s, CatalogueRepository k,\n'
          '    CurrentCellTypes t, RunStarter? a, RunCloser? b,\n'
          '    u.UnitsRepository v, c.DataChange w, Widget? z) async {\n'
          "  'DatabaseUnitsRepository OpenedData'.toString();\n"
          '  (await d.units()).changes();\n'
          '  await e.levels();\n'
          '  final x = await d.levelEditor();\n'
          '  x.toString();\n'
          '  final Object o = r;\n'
          '  o.toString();\n'
          '}\n',
    },
    [Checked('lib/ui/zzwall_ok/a.dart', _s, {})],
  ),
  Fixture(
    'old-gives',
    _before,
    {
      'lib/data/repositories/zzwall_old_1.dart':
          "import '../db/local_database.dart' as db;\n"
          'class A { const A(this.database); final db.LocalDatabase database; }',
      'lib/data/repositories/zzwall_old_2.dart':
          "import '../seeding/shipped_content.dart';\n"
          'class B { const B(this.content); final ShippedContent content; }',
      'lib/data/repositories/zzwall_old_3.dart':
          "import '../seeding/shipped_content.dart';\n"
          'class C {\n'
          '  const C(this._content);\n'
          '  final ShippedContent _content;\n'
          '  Future<ShippedContent> get content async => _content;\n'
          '}',
      'lib/data/repositories/zzwall_old_4.dart':
          "export '../db/local_database.dart' show DataChange, LocalDatabase;",
      'lib/data/repositories/zzwall_old_5.dart':
          "export '../db/local_database.dart' show Refusal;",
      'lib/data/repositories/zzwall_old_6.dart':
          "export '../db/local_database.dart'\n    show RefusalException;",
      'lib/data/repositories/zzwall_old_7.dart': "export '../db/local_database.dart' show ConstraintViolationException;",
      'lib/data/repositories/zzwall_old_8.dart':
          "import '../db/local_database.dart';\n"
          'class Editor { Editor({required LocalDatabase database}); }',
      'lib/data/repositories/zzwall_old_9.dart':
          "import '../db/local_database.dart';\n"
          'Future<LocalDatabase> database(LocalDatabase d) async => d;',
    },
    [
      Checked('lib/data/repositories/zzwall_old_1.dart', _x, {_gives}),
      Checked('lib/data/repositories/zzwall_old_2.dart', _x, {_gives}),
      Checked('lib/data/repositories/zzwall_old_3.dart', _x, {_gives}),
      Checked('lib/data/repositories/zzwall_old_4.dart', _x, {_exports}),
      Checked('lib/data/repositories/zzwall_old_5.dart', _x, {_exports}),
      Checked('lib/data/repositories/zzwall_old_6.dart', _x, {_exports}),
      Checked('lib/data/repositories/zzwall_old_7.dart', _x, {_exports}),
      Checked('lib/data/repositories/zzwall_old_8.dart', _x, {_gives}),
      Checked('lib/data/repositories/zzwall_old_9.dart', _x, {_gives}),
    ],
  ),
  Fixture(
    'old-kept',
    _before,
    {
      'lib/data/repositories/zzwall_ok.dart':
          '$_unusedField'
          "import '../db/local_database.dart' as db;\n"
          "import '../seeding/shipped_content.dart';\n"
          "export '../db/local_database.dart'\n"
          '    show DataArea, DataChange, NewCell, UnitCorrection;\n'
          "export 'package:universal_ccr_checklist/data/db/local_database.dart'\n"
          '    hide LocalDatabase, Refusal, RefusalException, DatabaseFileProblem,\n'
          '    DatabaseFileRefusedException;\n'
          'class R {\n'
          '  const R({required this._database, required this._content});\n'
          '  final db.LocalDatabase _database;\n'
          '  final ShippedContent _content;\n'
          '}\n',
    },
    // An export with "hide" hands out what it does not hide: every
    // declaration of the layer that is not a value type is found, and the
    // private fields are not.
    [
      Checked('lib/data/repositories/zzwall_ok.dart', _x, {_exports}),
    ],
  ),
  Fixture(
    'kept-value-types',
    _before,
    {
      'lib/data/repositories/zzwall_values.dart':
          '$_unusedField'
          "import '../db/local_database.dart' as db;\n"
          "import '../seeding/shipped_content.dart';\n"
          "export '../db/local_database.dart'\n"
          '    show DataArea, DataChange, NewCell, UnitCorrection;\n'
          'class R {\n'
          '  const R({required this._database, required this._content});\n'
          '  final db.LocalDatabase _database;\n'
          '  final ShippedContent _content;\n'
          '}\n',
    },
    [Checked('lib/data/repositories/zzwall_values.dart', _x, {})],
  ),
  // ------------------------------------------- ways around, tried here
  Fixture(
    'n1-alias-of-an-implementation',
    _around,
    {
      'lib/data/repositories/zzwall_n1.dart':
          "import 'units_repository.dart';\n"
          'typedef Units = DatabaseUnitsRepository;\n',
      'lib/ui/zzwall_n1/screen.dart':
          "import '../../data/repositories/units_repository.dart';\n"
          "import '../../data/repositories/zzwall_n1.dart';\n"
          'Object f(UnitsRepository u) => u as Units;\n',
    },
    [
      Checked('lib/ui/zzwall_n1/screen.dart', _s, {_typed}),
      Checked('lib/data/repositories/zzwall_n1.dart', _x, {}),
    ],
  ),
  Fixture(
    'n2-handle-and-drift',
    _around,
    {
      'lib/data/repositories/zzwall_n2.dart':
          "import '../db/local_database.dart';\n"
          'class Handle {\n'
          '  const Handle(this._database);\n'
          '  final LocalDatabase _database;\n'
          '  Object get handle => _database;\n'
          '}\n',
      'lib/ui/zzwall_n2/screen.dart':
          "import 'package:drift/drift.dart';\n"
          "import '../../data/repositories/zzwall_n2.dart';\n"
          'Future<void> f(Handle h) =>\n'
          "    (h.handle as GeneratedDatabase).customStatement('');\n",
    },
    [
      Checked('lib/ui/zzwall_n2/screen.dart', _s, {_importsLayer, _typed}),
      // A public name of type Object is not seen on its side: the screen
      // that casts it is.
      Checked('lib/data/repositories/zzwall_n2.dart', _x, {}),
    ],
  ),
  Fixture(
    'n3-extension',
    _around,
    {
      'lib/data/repositories/zzwall_n3.dart':
          "import '../db/local_database.dart';\n"
          "import 'units_repository.dart';\n"
          'final _layers = Expando<LocalDatabase>();\n'
          'extension Layer on UnitsRepository {\n'
          '  LocalDatabase? get layer => _layers[this];\n'
          '}\n',
      'lib/ui/zzwall_n3/screen.dart':
          "import '../../data/repositories/units_repository.dart';\n"
          "import '../../data/repositories/zzwall_n3.dart';\n"
          'Future<void>? f(UnitsRepository u) => u.layer?.deleteUnit(1);\n',
    },
    [
      Checked('lib/ui/zzwall_n3/screen.dart', _s, {_typed}),
      Checked('lib/data/repositories/zzwall_n3.dart', _x, {_gives}),
    ],
  ),
  Fixture(
    'n4-callback',
    _around,
    {
      'lib/data/repositories/zzwall_n4.dart':
          "import '../db/local_database.dart';\n"
          'class Runner {\n'
          '  const Runner(this._database);\n'
          '  final LocalDatabase _database;\n'
          '  Future<void> run(Future<void> Function(LocalDatabase) f) =>\n'
          '      f(_database);\n'
          '}\n',
      'lib/ui/zzwall_n4/screen.dart':
          "import '../../data/repositories/zzwall_n4.dart';\n"
          'Future<void> f(Runner r) => r.run((d) => d.deleteUnit(1));\n',
    },
    [
      Checked('lib/ui/zzwall_n4/screen.dart', _s, {_typed}),
      Checked('lib/data/repositories/zzwall_n4.dart', _x, {_gives}),
    ],
  ),
  Fixture(
    'n5-part-in-the-layer',
    _around,
    {
      'lib/ui/zzwall_n5/screen.dart':
          "part '../../data/db/zzwall_n5_part.dart';\n",
      'lib/data/db/zzwall_n5_part.dart':
          "part of '../../ui/zzwall_n5/screen.dart';\n"
          'Object f() => 1;\n',
    },
    [
      Checked('lib/ui/zzwall_n5/screen.dart', _s, {_importsLayer}),
    ],
  ),
  Fixture(
    'n7-subtype-of-the-layer',
    _around,
    {
      'lib/data/repositories/zzwall_n7.dart':
          "import '../db/local_database.dart';\n"
          'abstract class Sub implements LocalDatabase {}\n',
      'lib/ui/zzwall_n7/screen.dart':
          '$_unusedImport'
          "import '../../data/db/drift_local_database.dart';\n"
          "import '../../data/repositories/zzwall_n7.dart';\n"
          'Object f(Sub s) => s;\n',
    },
    [
      Checked('lib/ui/zzwall_n7/screen.dart', _s, {_importsLayer, _typed}),
      Checked('lib/data/repositories/zzwall_n7.dart', _x, {_gives}),
    ],
  ),
  Fixture(
    'n6-symbol-and-function',
    _around,
    {
      'lib/ui/zzwall_n6/screen.dart':
          "import '../../startup/application_data.dart';\n"
          'Future<void> f(DiverData d, Function g) async {\n'
          '  g(await d.units());\n'
          '  Function.apply(g, [#editLevel]);\n'
          '}\n',
    },
    [
      Checked('lib/ui/zzwall_n6/screen.dart', _s, {_dynamic}),
    ],
  ),
];
