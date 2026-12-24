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

// The fixtures of the wall test (screens_reach_the_repositories_test.dart):
// every probe and fault of the three reviews that broke the wall, the
// fixtures that the test held before it read the sources with the analyzer,
// and the ways around the wall that its author tried. Test fixtures only:
// none is a file of lib/, and the test gives them to the analyzer in memory,
// never on disk. They hold no domain value.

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
  /// exactly [finds]; [analysis] is whether the analyzer gives an error or a
  /// warning in it.
  /// [from] is for a copy of a file of lib/: the lines of [finds] are then
  /// counted from the first line that holds it, which is line 1.
  const Checked(
    this.path,
    this.read,
    this.finds, {
    this.analysis = false,
    this.from,
  });

  /// The file, from the root of the project.
  final String path;

  /// How it is read.
  final Read read;

  /// What the wall finds in it, all of it, each as its line (0 for what a
  /// file hands out), its kind and its detail: "12 dynamicCall d.open()".
  /// In a copy ([from]), the line can be given as "[text]", the line of the
  /// one occurrence of that text in the copy, counted from [from].
  /// A finding of a file of the same library is written with its path.
  final List<String> finds;

  /// Whether the analysis refuses it.
  final bool analysis;

  /// The text from whose line [finds] counts, or null.
  final String? from;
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
const _wallReview = 'docs/step-7/reviews/m4/wave-3-review-g-wall.md';
const _forms =
    'a form that docs/step-7/database.md lists (decision D51 (c); '
    '$_wallReview, point 3)';
const _correctionReview =
    'docs/step-7/reviews/m4/wave-3-correction-review-g-wall.md';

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

/// The fixture P4 of the review of the wall of task G: a copy of
/// lib/app.dart under another name, read as a screen, with the change that
/// the review made in it (a provider of a callback that deletes a unit
/// through the opened data).
const appChanges = [
  (
    '        Provider<DiverData>.value(value: data as DiverData),\n',
    '        Provider<DiverData>.value(value: data as DiverData),\n'
        '        Provider<Future<void> Function(int)>.value(\n'
        '          value: (id) async =>\n'
        '              (await (data as DatabaseApplicationData).open()).database\n'
        '                  .deleteUnit(id),\n'
        '        ),\n',
  ),
];

/// The first line of the change of the fixture P4.
const appChangeStart = '        Provider<Future<void> Function(int)>.value(\n';

/// The path of the copy of lib/app.dart of the fixture P4.
const appCopy = 'lib/zzwall_p4_app.dart';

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
      Checked('lib/ui/zzwall_a/probe_a_editor_database.dart', _s, [
        '6 dynamicCall editor.database',
        '6 dynamicCall editor.database.deleteUnit(1)',
        '7 dynamicCall (await editor.database.cell(1))!.installationDate',
        '7 dynamicCall editor.database',
        '7 dynamicCall editor.database.cell(1)',
        '7 dynamicCall editor.database.setCellRemovalDate(1, (await editor.database.cell(1))!.installationDate!)',
        '8 dynamicCall editor.database',
        '8 dynamicCall editor.database.cancelRun(1)',
      ], analysis: true),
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
      Checked('lib/ui/zzwall_b/probe_b_package_dotdot.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
        '4 deletesOutsideSeam deleteUnit',
        '4 namesRefused LocalDatabase',
        '4 typedRefused LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_c/probe_c_conditional.dart', _s, [
        '3 importsLayer lib/data/db/local_database.dart',
      ]),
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
    [
      Checked('lib/ui/zzwall_d/probe_d_diverdata.dart', _s, [
        '6 dynamicCall editor.database',
        '6 dynamicCall editor.database.addUnit(throw UnimplementedError())',
      ], analysis: true),
    ],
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
      Checked('lib/ui/zzwall_e/probe_e_units_cast.dart', _s, [
        '10 dynamicCall layer.cancelRun(1)',
        '11 dynamicCall layer.completeRun(1)',
        '12 dynamicCall layer.deleteCell(1)',
        '14 dynamicCall (settings as DatabaseDiverSettingsRepository).database',
        '14 dynamicCall (settings as DatabaseDiverSettingsRepository).database.deleteUnit(1)',
        '14 namesRefused DatabaseDiverSettingsRepository',
        '14 typedRefused DatabaseDiverSettingsRepository',
        '17 dynamicCall (u as DatabaseUnitsRepository).content',
        '17 namesRefused DatabaseUnitsRepository',
        '17 typedRefused DatabaseUnitsRepository',
        '9 dynamicCall (units as DatabaseUnitsRepository).database',
        '9 namesRefused DatabaseUnitsRepository',
        '9 typedRefused DatabaseUnitsRepository',
      ], analysis: true),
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
      Checked('lib/ui/zzwall_f/probe_f_open.dart', _s, [
        '5 namesRefused DatabaseApplicationData',
        '5 typedRefused DatabaseApplicationData',
        '5 typedRefused OpenedData',
        '6 typedRefused LocalDatabase',
        '6 typedRefused OpenedData',
        '7 deletesOutsideSeam deleteUnit',
        '7 typedRefused LocalDatabase',
        '7 typedRefused OpenedData',
      ]),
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
      Checked('lib/navigation/zzwall_g/probe_g_others.dart', _s, [
        '10 dynamicCall (t as DatabaseCurrentCellTypes).database',
        '10 dynamicCall (t as DatabaseCurrentCellTypes).database.deleteUnit(1)',
        '10 namesRefused DatabaseCurrentCellTypes',
        '10 typedRefused DatabaseCurrentCellTypes',
        '8 dynamicCall (c as DatabaseCatalogueRepository).database',
        '8 dynamicCall (c as DatabaseCatalogueRepository).database.cancelRun(1)',
        '8 namesRefused DatabaseCatalogueRepository',
        '8 typedRefused DatabaseCatalogueRepository',
      ], analysis: true),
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
      Checked('lib/ui/zzwall_h/probe_h_comment.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
        '4 deletesOutsideSeam deleteUnit',
        '4 namesRefused LocalDatabase',
        '4 typedRefused LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_i/probe_i_adjacent.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
        '4 deletesOutsideSeam deleteUnit',
        '4 namesRefused LocalDatabase',
        '4 typedRefused LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_j/probe_j_percent.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
        '4 deletesOutsideSeam deleteUnit',
        '4 namesRefused LocalDatabase',
        '4 typedRefused LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_k/probe_k_deferred.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
        '6 deletesOutsideSeam deleteUnit',
        '6 namesRefused LocalDatabase',
        '6 typedRefused LocalDatabase',
      ], analysis: true),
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
      Checked('lib/ui/zzwall_l/probe_l_chain.dart', _s, [
        '5 deletesOutsideSeam deleteUnit',
        '5 namesRefused LocalDatabase',
        '5 typedRefused LocalDatabase',
      ]),
      Checked('lib/data/repositories/zzwall_l_chain.dart', _x, [
        '0 exportsLayer LocalDatabase of lib/data/db/local_database.dart',
      ]),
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
      Checked('lib/ui/zzwall_m/probe_m_upper.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
        '4 deletesOutsideSeam deleteUnit',
        '4 namesRefused LocalDatabase',
        '4 typedRefused LocalDatabase',
      ]),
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
      Checked('lib/widgets/zzwall_editor/probe_e_cast.dart', _s, [
        '10 namesRefused DatabaseApplicationData',
        '10 typedRefused DatabaseApplicationData',
        '10 typedRefused OpenedData',
        '11 deletesOutsideSeam deleteUnit',
        '11 typedRefused LocalDatabase',
        '11 typedRefused OpenedData',
        '12 namesRefused DatabaseUnitsRepository',
        '12 typedRefused DatabaseApplicationData',
        '12 typedRefused DatabaseUnitsRepository',
        '13 dynamicCall units.database',
        '13 typedRefused DatabaseUnitsRepository',
        '14 dynamicCall units.content',
        '14 typedRefused DatabaseUnitsRepository',
        '15 namesRefused DatabaseLevelEditor',
        '15 typedRefused DatabaseLevelEditor',
      ], analysis: true),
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
      Checked('lib/data/repositories/zzwall_cf1.dart', _x, [
        '0 exportsLayer AnswerRow of lib/data/db/local_database.dart',
        '0 exportsLayer AnswerValueRow of lib/data/db/local_database.dart',
        '0 exportsLayer AppliedLimit of lib/data/db/local_database.dart',
        '0 exportsLayer BatterySubject of lib/data/db/local_database.dart',
        '0 exportsLayer BatteryValue of lib/data/db/local_database.dart',
        '0 exportsLayer CellAtWriting of lib/data/db/local_database.dart',
        '0 exportsLayer CellNotification of lib/data/db/local_database.dart',
        '0 exportsLayer CellRow of lib/data/db/local_database.dart',
        '0 exportsLayer CellSubject of lib/data/db/local_database.dart',
        '0 exportsLayer CellTechnology of lib/data/db/local_database.dart',
        '0 exportsLayer CellTypeRow of lib/data/db/local_database.dart',
        '0 exportsLayer ClosedRunException of lib/data/db/local_database.dart',
        '0 exportsLayer ClosingWarnings of lib/data/db/local_database.dart',
        '0 exportsLayer ConnectionSettings of lib/data/db/local_database.dart',
        '0 exportsLayer ConstraintKind of lib/data/db/local_database.dart',
        '0 exportsLayer ConstraintViolationException of lib/data/db/local_database.dart',
        '0 exportsLayer DatabaseEngine of lib/data/db/local_database.dart',
        '0 exportsLayer DatabaseFailureException of lib/data/db/local_database.dart',
        '0 exportsLayer DatabaseFileProblem of lib/data/db/local_database.dart',
        '0 exportsLayer DatabaseFileRefusedException of lib/data/db/local_database.dart',
        '0 exportsLayer DefinitionKind of lib/data/db/local_database.dart',
        '0 exportsLayer DefinitionRow of lib/data/db/local_database.dart',
        '0 exportsLayer DiverSettings of lib/data/db/local_database.dart',
        '0 exportsLayer LocalDatabase of lib/data/db/local_database.dart',
        '0 exportsLayer LocalDatabaseException of lib/data/db/local_database.dart',
        '0 exportsLayer ModelRow of lib/data/db/local_database.dart',
        '0 exportsLayer NewDefinition of lib/data/db/local_database.dart',
        '0 exportsLayer NewModel of lib/data/db/local_database.dart',
        '0 exportsLayer NewRun of lib/data/db/local_database.dart',
        '0 exportsLayer NewUnit of lib/data/db/local_database.dart',
        '0 exportsLayer NewWarning of lib/data/db/local_database.dart',
        '0 exportsLayer NoSubject of lib/data/db/local_database.dart',
        '0 exportsLayer NotificationState of lib/data/db/local_database.dart',
        '0 exportsLayer Origin of lib/data/db/local_database.dart',
        '0 exportsLayer Refusal of lib/data/db/local_database.dart',
        '0 exportsLayer RefusalException of lib/data/db/local_database.dart',
        '0 exportsLayer RunAlreadyInProgressException of lib/data/db/local_database.dart',
        '0 exportsLayer RunAtClosing of lib/data/db/local_database.dart',
        '0 exportsLayer RunCheck of lib/data/db/local_database.dart',
        '0 exportsLayer RunHashMismatch of lib/data/db/local_database.dart',
        '0 exportsLayer RunHashReport of lib/data/db/local_database.dart',
        '0 exportsLayer RunOrigin of lib/data/db/local_database.dart',
        '0 exportsLayer RunRow of lib/data/db/local_database.dart',
        '0 exportsLayer RunStatus of lib/data/db/local_database.dart',
        '0 exportsLayer RunTextField of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedCellTypeRow of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedContentRows of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedDefinitionRow of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedModelRow of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedWriteReport of lib/data/db/local_database.dart',
        '0 exportsLayer StepState of lib/data/db/local_database.dart',
        '0 exportsLayer UnitRow of lib/data/db/local_database.dart',
        '0 exportsLayer ValueSubject of lib/data/db/local_database.dart',
        '0 exportsLayer WarningRow of lib/data/db/local_database.dart',
        '0 exportsLayer fromStorageName of lib/data/db/local_database.dart',
        '0 exportsLayer sameButTheNumbers of lib/data/db/local_database.dart',
      ]),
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
      Checked('lib/data/repositories/zzwall_cf4.dart', _x, [
        '0 exportsLayer LocalDatabase of lib/data/db/local_database.dart',
      ]),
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
      Checked('lib/ui/zzwall_cf5.dart', _s, [
        '2 namesRefused OpenedData',
        '2 typedRefused OpenedData',
      ]),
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
      Checked('lib/data/repositories/zzwall_cf6.dart', _x, [
        '0 givesLayer Z.database: LocalDatabase',
        '0 givesLayer Z.new(database): LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_r1/probe_r1_dynamic.dart', _s, [
        '5 dynamicCall (data as dynamic).open()',
        '6 dynamicCall opened.database',
        '6 dynamicCall opened.database.cancelRun(1)',
      ]),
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
      Checked('lib/ui/zzwall_r2/probe_r2_startup.dart', _s, [
        '3 importsStartUp lib/startup/start_up.dart',
        '6 typedRefused DatabaseApplicationData',
        '6 typedRefused OpenedData',
        '7 deletesOutsideSeam deleteUnit',
        '7 typedRefused LocalDatabase',
        '7 typedRefused OpenedData',
        '8 typedRefused OpenedData',
        '8 typedRefused ShippedContent',
        '9 typedRefused ShippedContent',
      ]),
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
      Checked('lib/ui/zzwall_r3/probe_r3_pattern.dart', _s, [
        '7 dynamicCall units._database',
        '7 dynamicCall units._database.cancelRun(1)',
      ]),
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
      Checked('lib/ui/zzwall_old/a.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
      ]),
      Checked('lib/navigation/zzwall_old.dart', _s, [
        '2 importsLayer lib/data/db/local_database.dart',
      ]),
      Checked('lib/widgets/date_field/zzwall_old.dart', _s, [
        '1 importsLayer lib/data/db/manufacture_date.dart',
      ]),
      Checked('lib/ui/zzwall_old.dart', _s, [
        '2 importsLayer lib/data/db/open_local_database.dart',
      ]),
      Checked('lib/ui/zzwall_old/b.dart', _s, [
        '3 importsLayer lib/data/db/local_database.dart',
      ]),
      // Its second address names a file that does not exist: the analysis
      // does not see it, since that condition is not the one it reads.
      Checked('lib/widgets/zzwall_old.dart', _s, [
        '3 importsLayer lib/data/db/manufacture_date.dart',
      ]),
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
    [Checked('lib/ui/zzwall_ok/a.dart', _s, [])],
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
      Checked('lib/data/repositories/zzwall_old_1.dart', _x, [
        '0 givesLayer A.database: LocalDatabase',
        '0 givesLayer A.new(database): LocalDatabase',
      ]),
      Checked('lib/data/repositories/zzwall_old_2.dart', _x, [
        '0 givesLayer B.content: ShippedContent',
        '0 givesLayer B.new(content): ShippedContent',
      ]),
      Checked('lib/data/repositories/zzwall_old_3.dart', _x, [
        '0 givesLayer C.content: ShippedContent',
      ]),
      Checked('lib/data/repositories/zzwall_old_4.dart', _x, [
        '0 exportsLayer LocalDatabase of lib/data/db/local_database.dart',
      ]),
      Checked('lib/data/repositories/zzwall_old_5.dart', _x, [
        '0 exportsLayer Refusal of lib/data/db/local_database.dart',
      ]),
      Checked('lib/data/repositories/zzwall_old_6.dart', _x, [
        '0 exportsLayer RefusalException of lib/data/db/local_database.dart',
      ]),
      Checked('lib/data/repositories/zzwall_old_7.dart', _x, [
        '0 exportsLayer ConstraintViolationException of lib/data/db/local_database.dart',
      ]),
      Checked('lib/data/repositories/zzwall_old_8.dart', _x, [
        '0 givesLayer Editor.new(database): LocalDatabase',
      ]),
      Checked('lib/data/repositories/zzwall_old_9.dart', _x, [
        '0 givesLayer database: LocalDatabase',
      ]),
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
      Checked('lib/data/repositories/zzwall_ok.dart', _x, [
        '0 exportsLayer AnswerRow of lib/data/db/local_database.dart',
        '0 exportsLayer AnswerValueRow of lib/data/db/local_database.dart',
        '0 exportsLayer AppliedLimit of lib/data/db/local_database.dart',
        '0 exportsLayer BatterySubject of lib/data/db/local_database.dart',
        '0 exportsLayer BatteryValue of lib/data/db/local_database.dart',
        '0 exportsLayer CellAtWriting of lib/data/db/local_database.dart',
        '0 exportsLayer CellNotification of lib/data/db/local_database.dart',
        '0 exportsLayer CellRow of lib/data/db/local_database.dart',
        '0 exportsLayer CellSubject of lib/data/db/local_database.dart',
        '0 exportsLayer CellTechnology of lib/data/db/local_database.dart',
        '0 exportsLayer CellTypeRow of lib/data/db/local_database.dart',
        '0 exportsLayer ClosedRunException of lib/data/db/local_database.dart',
        '0 exportsLayer ClosingWarnings of lib/data/db/local_database.dart',
        '0 exportsLayer ConnectionSettings of lib/data/db/local_database.dart',
        '0 exportsLayer ConstraintKind of lib/data/db/local_database.dart',
        '0 exportsLayer ConstraintViolationException of lib/data/db/local_database.dart',
        '0 exportsLayer DatabaseEngine of lib/data/db/local_database.dart',
        '0 exportsLayer DatabaseFailureException of lib/data/db/local_database.dart',
        '0 exportsLayer DefinitionKind of lib/data/db/local_database.dart',
        '0 exportsLayer DefinitionRow of lib/data/db/local_database.dart',
        '0 exportsLayer DiverSettings of lib/data/db/local_database.dart',
        '0 exportsLayer LocalDatabaseException of lib/data/db/local_database.dart',
        '0 exportsLayer ModelRow of lib/data/db/local_database.dart',
        '0 exportsLayer NewDefinition of lib/data/db/local_database.dart',
        '0 exportsLayer NewModel of lib/data/db/local_database.dart',
        '0 exportsLayer NewRun of lib/data/db/local_database.dart',
        '0 exportsLayer NewUnit of lib/data/db/local_database.dart',
        '0 exportsLayer NewWarning of lib/data/db/local_database.dart',
        '0 exportsLayer NoSubject of lib/data/db/local_database.dart',
        '0 exportsLayer NotificationState of lib/data/db/local_database.dart',
        '0 exportsLayer Origin of lib/data/db/local_database.dart',
        '0 exportsLayer RunAlreadyInProgressException of lib/data/db/local_database.dart',
        '0 exportsLayer RunAtClosing of lib/data/db/local_database.dart',
        '0 exportsLayer RunCheck of lib/data/db/local_database.dart',
        '0 exportsLayer RunHashMismatch of lib/data/db/local_database.dart',
        '0 exportsLayer RunHashReport of lib/data/db/local_database.dart',
        '0 exportsLayer RunOrigin of lib/data/db/local_database.dart',
        '0 exportsLayer RunRow of lib/data/db/local_database.dart',
        '0 exportsLayer RunStatus of lib/data/db/local_database.dart',
        '0 exportsLayer RunTextField of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedCellTypeRow of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedContentRows of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedDefinitionRow of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedModelRow of lib/data/db/local_database.dart',
        '0 exportsLayer ShippedWriteReport of lib/data/db/local_database.dart',
        '0 exportsLayer StepState of lib/data/db/local_database.dart',
        '0 exportsLayer UnitRow of lib/data/db/local_database.dart',
        '0 exportsLayer ValueSubject of lib/data/db/local_database.dart',
        '0 exportsLayer WarningRow of lib/data/db/local_database.dart',
        '0 exportsLayer fromStorageName of lib/data/db/local_database.dart',
        '0 exportsLayer sameButTheNumbers of lib/data/db/local_database.dart',
      ]),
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
    [Checked('lib/data/repositories/zzwall_values.dart', _x, [])],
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
      Checked('lib/ui/zzwall_n1/screen.dart', _s, [
        '3 typedRefused DatabaseUnitsRepository',
      ]),
      Checked('lib/data/repositories/zzwall_n1.dart', _x, []),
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
      Checked('lib/ui/zzwall_n2/screen.dart', _s, [
        '1 importsLayer package:drift/drift.dart',
        '4 typedRefused package:drift/src/runtime/api/runtime_api.dart: GeneratedDatabase',
      ]),
      // A public name of type Object is not seen on its side: the screen
      // that casts it is.
      Checked('lib/data/repositories/zzwall_n2.dart', _x, []),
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
      Checked('lib/ui/zzwall_n3/screen.dart', _s, [
        '3 deletesOutsideSeam deleteUnit',
        '3 typedRefused LocalDatabase',
      ]),
      Checked('lib/data/repositories/zzwall_n3.dart', _x, [
        '0 givesLayer Layer.layer: LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_n4/screen.dart', _s, [
        '2 deletesOutsideSeam deleteUnit',
        '2 typedRefused LocalDatabase',
      ]),
      Checked('lib/data/repositories/zzwall_n4.dart', _x, [
        '0 givesLayer Runner.run: LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_n5/screen.dart', _s, [
        '1 importsLayer lib/data/db/zzwall_n5_part.dart',
      ]),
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
      Checked('lib/ui/zzwall_n7/screen.dart', _s, [
        '2 importsLayer lib/data/db/drift_local_database.dart',
        '4 typedRefused LocalDatabase',
      ]),
      Checked('lib/data/repositories/zzwall_n7.dart', _x, [
        '0 givesLayer Sub is a LocalDatabase',
      ]),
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
      Checked('lib/ui/zzwall_n6/screen.dart', _s, [
        '3 dynamicCall g(await d.units())',
        '4 dynamicCall Function.apply',
      ]),
    ],
  ),
  // ------------------------------------------- the review of the wall of G
  Fixture(
    'p1-p2-p3-p9',
    '$_wallReview, P1, P2, P3, P9 (helpers of lib/core, now read as screens)',
    {
      'lib/core/zzwall_p/helpers.dart': r'''
import '../../startup/application_data.dart';

/// P1: a helper outside the screen folders that casts.
Future<void> p1Wipe(DiverData data, int id) async =>
    (await (data as DatabaseApplicationData).open()).database.deleteUnit(id);

/// P2: an extension outside the screen folders.
extension P2Wipe on ApplicationData {
  /// Deletes.
  Future<void> wipeUnit(int id) async =>
      (await (this as DatabaseApplicationData).open()).database.deleteUnit(id);
}

/// P3: a mixin outside the screen folders.
mixin P3Wiper {
  /// Cancels a run.
  Future<void> cancel(Object data, int id) async =>
      (await (data as DatabaseApplicationData).open()).database.cancelRun(id);
}

/// P9: dynamic calls outside the screen folders.
Future<void> p9(Object data) async {
  final dynamic d = data;
  await (await d.open()).database.cancelRun(1);
}
''',
      'lib/ui/zzwall_p/p_screens.dart': r'''
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/zzwall_p/helpers.dart';
import '../../startup/application_data.dart';

/// P1.
Future<void> p1(BuildContext context) => p1Wipe(context.read<DiverData>(), 1);

/// P2.
Future<void> p2(BuildContext context) =>
    context.read<ApplicationData>().wipeUnit(1);

/// P3.
class P3 with P3Wiper {
  /// Uses the mixin.
  Future<void> go(BuildContext context) =>
      cancel(context.read<ApplicationData>(), 1);
}

/// P9.
Future<void> p9Screen(BuildContext context) =>
    p9(context.read<ApplicationData>());
''',
    },
    [
      Checked('lib/core/zzwall_p/helpers.dart', _s, [
        '11 deletesOutsideSeam deleteUnit',
        '11 namesRefused DatabaseApplicationData',
        '11 typedRefused DatabaseApplicationData',
        '11 typedRefused LocalDatabase',
        '11 typedRefused OpenedData',
        '18 namesRefused DatabaseApplicationData',
        '18 typedRefused DatabaseApplicationData',
        '18 typedRefused LocalDatabase',
        '18 typedRefused OpenedData',
        '24 dynamicCall (await d.open()).database',
        '24 dynamicCall (await d.open()).database.cancelRun(1)',
        '24 dynamicCall d.open()',
        '5 deletesOutsideSeam deleteUnit',
        '5 namesRefused DatabaseApplicationData',
        '5 typedRefused DatabaseApplicationData',
        '5 typedRefused LocalDatabase',
        '5 typedRefused OpenedData',
      ]),
      // The screen calls the helpers: what refuses the probe is the helper.
      Checked('lib/ui/zzwall_p/p_screens.dart', _s, []),
    ],
  ),
  Fixture(
    'p4',
    '$_wallReview, P4 (in a copy of lib/app.dart, read as a screen)',
    {
      'lib/ui/zzwall_p4/p4.dart': r'''
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// P4: a callback that the frame provides.
Future<void> p4(BuildContext context) =>
    context.read<Future<void> Function(int)>()(1);
''',
    },
    [
      Checked(appCopy, _s, [
        '3 namesRefused DatabaseApplicationData',
        '3 typedRefused DatabaseApplicationData',
        '3 typedRefused LocalDatabase',
        '3 typedRefused OpenedData',
        '4 deletesOutsideSeam deleteUnit',
        // The copy is not lib/app.dart: it may not build the deletions of
        // the frame (decision D53 (c)). Its line is read from the copy, so
        // that the fixture does not move with lib/app.dart (decision D55
        // (d)).
        '[RepositoryDeletions(] buildsDeletions RepositoryDeletions',
      ], from: appChangeStart),
      // The screen calls a function that the frame gives: what refuses the
      // probe is the frame.
      Checked('lib/ui/zzwall_p4/p4.dart', _s, []),
    ],
  ),
  Fixture(
    'p5',
    '$_wallReview, P5 (a screen in a new folder of lib/)',
    {
      'lib/features/zzwall_p5/p5_screen.dart': r'''
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/db/local_database.dart';
import '../../startup/application_data.dart';

/// P5: a screen in a new folder.
Future<void> p5(BuildContext context) async {
  final LocalDatabase db =
      (await (context.read<ApplicationData>() as DatabaseApplicationData)
              .open())
          .database;
  await db.deleteUnit(1);
}
''',
    },
    [
      Checked('lib/features/zzwall_p5/p5_screen.dart', _s, [
        '10 namesRefused DatabaseApplicationData',
        '10 typedRefused DatabaseApplicationData',
        '10 typedRefused LocalDatabase',
        '10 typedRefused OpenedData',
        '11 typedRefused OpenedData',
        '12 typedRefused LocalDatabase',
        '13 deletesOutsideSeam deleteUnit',
        '13 typedRefused LocalDatabase',
        '4 importsLayer lib/data/db/local_database.dart',
        '9 namesRefused LocalDatabase',
        '9 typedRefused LocalDatabase',
      ]),
    ],
  ),
  Fixture(
    'p6-p8',
    '$_wallReview, P6 and P8 (type parameters bounded by dynamic, Function)',
    {
      'lib/ui/zzwall_p6/p6.dart': r'''
/// P6: a type parameter bounded by dynamic.
Future<void> p6<T extends dynamic>(T data) async {
  final T opened = await data.open();
  final T db = opened.database;
  await db.deleteUnit(1);
}

/// P8: a value of a type parameter bounded by Function.
void p8<T extends Function>(T f) => f();
''',
    },
    [
      Checked('lib/ui/zzwall_p6/p6.dart', _s, [
        '2 dynamicCall T extends dynamic',
        '3 dynamicCall data.open()',
        '4 dynamicCall opened.database',
        '5 dynamicCall db.deleteUnit(1)',
        '9 dynamicCall T extends Function',
        '9 dynamicCall f()',
      ]),
    ],
  ),
  Fixture(
    'p7',
    '$_wallReview, P7 (object patterns of type dynamic, Function.apply)',
    {
      'lib/ui/zzwall_p7/p7.dart': r'''
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../startup/application_data.dart';

/// P7: object patterns of type dynamic and Function.apply.
Future<void> p7(BuildContext context) async {
  final Object data = context.read<ApplicationData>();
  if (data case dynamic(open: final Function open)) {
    final Object? opened =
        await (Function.apply(open, const []) as Future<Object?>);
    if (opened case dynamic(database: final Object db)) {
      if (db case dynamic(deleteUnit: final Function delete)) {
        await (Function.apply(delete, const [1]) as Future<void>);
      }
    }
  }
}
''',
    },
    [
      Checked('lib/ui/zzwall_p7/p7.dart', _s, [
        '11 dynamicCall Function.apply',
        '12 dynamicCall database: final Object db',
        '12 dynamicCall dynamic(database: final Object db)',
        '13 dynamicCall deleteUnit: final Function delete',
        '13 dynamicCall dynamic(deleteUnit: final Function delete)',
        '14 dynamicCall Function.apply',
        '9 dynamicCall dynamic(open: final Function open)',
        '9 dynamicCall open: final Function open',
      ]),
    ],
  ),
  Fixture(
    'p12',
    '$_wallReview, P12 (an extension type of lib/core over the layer)',
    {
      'lib/core/zzwall_p12/p12_type.dart': r'''
import '../../data/db/local_database.dart';
import '../../startup/application_data.dart';

/// P12: an extension type whose representation is the layer.
extension type Layer(LocalDatabase _db) {
  /// Deletes.
  Future<void> wipe(int id) => _db.deleteUnit(id);
}

/// The layer, as a Layer.
Future<Layer> layerOf(ApplicationData d) async =>
    Layer((await (d as DatabaseApplicationData).open()).database);
''',
      'lib/ui/zzwall_p12/p12.dart': r'''
import '../../core/zzwall_p12/p12_type.dart';
import '../../startup/application_data.dart';

/// P12: the screen holds the layer as a Layer.
Future<void> p12(ApplicationData d) async {
  final layer = await layerOf(d);
  final Object? asObject = layer;
  await layer.wipe(1);
  asObject.toString();
}
''',
    },
    [
      Checked('lib/core/zzwall_p12/p12_type.dart', _s, [
        '1 importsLayer lib/data/db/local_database.dart',
        '10 typedRefused LocalDatabase',
        '11 typedRefused LocalDatabase',
        '12 namesRefused DatabaseApplicationData',
        '12 typedRefused DatabaseApplicationData',
        '12 typedRefused LocalDatabase',
        '12 typedRefused OpenedData',
        '5 namesRefused LocalDatabase',
        '5 typedRefused LocalDatabase',
        '7 deletesOutsideSeam deleteUnit',
        '7 typedRefused LocalDatabase',
      ]),
      Checked('lib/ui/zzwall_p12/p12.dart', _s, [
        '6 typedRefused LocalDatabase',
        '7 typedRefused LocalDatabase',
        '8 typedRefused LocalDatabase',
      ]),
    ],
  ),
  Fixture(
    'p13',
    '$_wallReview, P13 (another file of lib/startup)',
    {
      'lib/startup/zzwall_p13_other.dart': r'''
import '../data/db/local_database.dart';

/// P13: another file of lib/startup that a screen may import.
LocalDatabase? zzLayer;

/// Its handle as an Object.
Object? get zzHandle => zzLayer;
''',
      'lib/ui/zzwall_p13/p13.dart': r'''
import '../../startup/zzwall_p13_other.dart';

/// P13: an Object handle of a file outside lib/data/repositories.
Object? p13() => zzHandle;
''',
    },
    [
      Checked('lib/ui/zzwall_p13/p13.dart', _s, [
        '1 importsStartUp lib/startup/zzwall_p13_other.dart',
      ]),
    ],
  ),
  // ------------------------------------------- one fixture for each form
  // Each check of wall.dart, alone on its line where another would see the
  // same thing, so that a check removed or narrowed changes what is found.
  Fixture(
    'form-sqlite3',
    _forms,
    {
      'lib/ui/zzwall_form/sqlite3.dart':
          '$_unusedImport'
          "import 'package:sqlite3/sqlite3.dart';\n",
    },
    [
      Checked('lib/ui/zzwall_form/sqlite3.dart', _s, [
        '2 importsLayer package:sqlite3/sqlite3.dart',
      ]),
    ],
  ),
  Fixture(
    'form-part-of-the-layer',
    _forms,
    {
      'lib/data/db/zzwall_form_library.dart':
          "part '../../ui/zzwall_form/part_of.dart';\n",
      'lib/ui/zzwall_form/part_of.dart':
          "part of '../../data/db/zzwall_form_library.dart';\n"
          'Object f() => 1;\n',
    },
    [
      Checked('lib/ui/zzwall_form/part_of.dart', _s, [
        '1 importsLayer lib/data/db/zzwall_form_library.dart',
      ]),
    ],
  ),
  Fixture(
    'form-unreadable-address',
    _forms,
    {
      'lib/ui/zzwall_form/unreadable.dart':
          '$_unusedImport'
          "import 'http://[';\n",
    },
    [
      Checked('lib/ui/zzwall_form/unreadable.dart', _s, [
        '2 unreadableAddress import \'http://[\';',
      ], analysis: true),
    ],
  ),
  Fixture(
    'form-main-and-reminders',
    _forms,
    {
      'lib/ui/zzwall_form/start.dart':
          '$_unusedImport'
          "import '../../main.dart';\n"
          "import '../../startup/log_directory.dart';\n"
          "export '../../reminders/cell_reminders.dart';\n"
          // The wiring of the cell reminders (decision D53 (d)): the frame
          // reaches it through its interfaces only.
          "import '../../startup/cell_reminders_wiring.dart';\n",
    },
    [
      Checked('lib/ui/zzwall_form/start.dart', _s, [
        '2 importsStartUp lib/main.dart',
        '3 importsStartUp lib/startup/log_directory.dart',
        '4 importsReminders lib/reminders/cell_reminders.dart',
        '5 importsStartUp lib/startup/cell_reminders_wiring.dart',
      ]),
    ],
  ),
  Fixture(
    'form-types',
    _forms,
    {
      'lib/ui/zzwall_form/types.dart': r'''
import '../../startup/application_data.dart';

typedef Hidden<T> = int;

Hidden<
  OpenedData
>? hidden;

void bound<
  T extends
    OpenedData
>(
  T t,
) {}

abstract class Sub
    implements
        OpenedData {}

(int, {
  OpenedData? named
})? record;

void Function<
  T extends
    OpenedData
>()? generic;

Object tearOff() =>
    OpenedData
        .new;

void callback(void Function(OpenedData) f) {}
void parameter() => callback((
  o,
) {});
''',
    },
    [
      Checked('lib/ui/zzwall_form/types.dart', _s, [
        '11 namesRefused OpenedData',
        '11 typedRefused OpenedData',
        '13 typedRefused OpenedData',
        '16 typedRefused OpenedData',
        '18 namesRefused OpenedData',
        '18 typedRefused OpenedData',
        '21 namesRefused OpenedData',
        '21 typedRefused OpenedData',
        '22 typedRefused OpenedData',
        '26 namesRefused OpenedData',
        '26 typedRefused OpenedData',
        '27 typedRefused OpenedData',
        '30 namesRefused OpenedData',
        '30 typedRefused OpenedData',
        '31 namesRefused new',
        '33 namesRefused OpenedData',
        '33 typedRefused OpenedData',
        '34 typedRefused OpenedData',
        '35 typedRefused OpenedData',
        '5 typedRefused OpenedData',
        '6 namesRefused OpenedData',
        '6 typedRefused OpenedData',
        '7 typedRefused OpenedData',
        '9 typedRefused OpenedData',
      ]),
    ],
  ),
  Fixture(
    'form-gives',
    _forms,
    {
      'lib/data/repositories/zzwall_form_gives.dart': r'''
import '../db/local_database.dart';

extension On on LocalDatabase {}

class Setter {
  set database(LocalDatabase d) {}
}

LocalDatabase? variable;

extension type Wrap(LocalDatabase _database) {}

class _Base {
  LocalDatabase? get inherited => null;
}

class Child extends _Base {}
''',
    },
    [
      Checked('lib/data/repositories/zzwall_form_gives.dart', _x, [
        // r9 of $_correctionReview: a public member that a class inherits
        // from a class of lib/ that the file does not hand out.
        '0 givesLayer Child.inherited: LocalDatabase',
        '0 givesLayer On on: LocalDatabase',
        '0 givesLayer Setter.database: LocalDatabase',
        '0 givesLayer Setter.database=: LocalDatabase',
        '0 givesLayer Wrap holds a LocalDatabase',
        '0 givesLayer variable: LocalDatabase',
      ]),
    ],
  ),
  Fixture(
    'form-dynamic',
    _forms,
    {
      'lib/ui/zzwall_form/dynamic.dart': r'''
void f(dynamic d, List<int> l, Function fn) {
  d.call();
  d.a.b;
  final e = d;
  e.c;
  d[0];
  d + 1;
  -d;
  d.x = 1;
  d.y += 1;
  e.z++;
  for (final _ in d) {}
  [...d];
  d();
  d..m();
  l[0] = 1;
  l[0] += 1;
  d == 1;
  d != 1;
  fn.call;
}
''',
    },
    [
      Checked('lib/ui/zzwall_form/dynamic.dart', _s, [
        '10 dynamicCall d.y',
        '10 dynamicCall d.y += 1',
        '11 dynamicCall e.z',
        '11 dynamicCall e.z++',
        '12 dynamicCall final _ in d',
        '13 dynamicCall ...d',
        '14 dynamicCall d()',
        '15 dynamicCall ..m()',
        // r1 of $_correctionReview: `==` and `!=` on dynamic.
        '18 dynamicCall d == 1',
        '19 dynamicCall d != 1',
        '2 dynamicCall d.call()',
        // `call` torn off `Function` (not a function type) stays refused.
        '20 dynamicCall fn.call',
        '3 dynamicCall d.a',
        '3 dynamicCall d.a.b',
        '5 dynamicCall e.c',
        '6 dynamicCall d[0]',
        '7 dynamicCall d + 1',
        '8 dynamicCall -d',
        '9 dynamicCall d.x',
        '9 dynamicCall d.x = 1',
      ]),
    ],
  ),
  Fixture(
    'form-deletions',
    '$_forms (decision D51 (d))',
    {
      'lib/ui/zzwall_form/deletions.dart': r'''
import '../../data/repositories/units_repository.dart';

Future<void> f(UnitsRepository units) async {
  await units.deleteUnit(1);
  final delete = units
      .deleteCell;
  await delete(1);
  #deleteUnit;
}
''',
    },
    [
      Checked('lib/ui/zzwall_form/deletions.dart', _s, [
        '4 deletesOutsideSeam deleteUnit',
        '6 deletesOutsideSeam deleteCell',
        '8 deletesOutsideSeam #deleteUnit',
      ]),
    ],
  ),
  Fixture(
    'form-builds-deletions',
    '$_forms (decision D53 (c); $_correctionReview, S2)',
    {
      'lib/ui/zzwall_form/builds_deletions.dart': r'''
import '../../startup/application_data.dart';
import '../common/diver_deletions.dart';

DiverDeletions f(DiverData data) => RepositoryDeletions(data);
Object g() => RepositoryDeletions
    .new;
RepositoryDeletions h(DiverData data) => .new(data);
''',
    },
    [
      Checked('lib/ui/zzwall_form/builds_deletions.dart', _s, [
        '4 buildsDeletions RepositoryDeletions',
        '5 buildsDeletions RepositoryDeletions',
        '6 buildsDeletions RepositoryDeletions',
        '7 buildsDeletions RepositoryDeletions',
      ]),
    ],
  ),
  Fixture(
    'form-seeding',
    '$_forms (decision D53 (b); $_correctionReview, S1)',
    {
      'lib/ui/zzwall_form/seeding.dart':
          '$_unusedImport'
          "import '../../data/seeding/seeding.dart';\n",
    },
    [
      Checked('lib/ui/zzwall_form/seeding.dart', _s, [
        '2 importsSeeding lib/data/seeding/seeding.dart',
      ]),
    ],
  ),
  Fixture(
    'form-data-folder',
    '$_forms: a folder of lib/data other than the layer, the repositories '
        'and the seeding is a screen (decision D53 (b); $_correctionReview, '
        'S1)',
    {
      'lib/data/zzwall_form/helper.dart': r'''
import '../../startup/application_data.dart';

Future<void> wipe(DiverData d) async {
  final opened = await (d as DatabaseApplicationData).open();
  await opened.database.deleteUnit(1);
}
''',
    },
    [
      Checked('lib/data/zzwall_form/helper.dart', _s, [
        '4 namesRefused DatabaseApplicationData',
        '4 typedRefused DatabaseApplicationData',
        '4 typedRefused OpenedData',
        '5 deletesOutsideSeam deleteUnit',
        '5 typedRefused LocalDatabase',
        '5 typedRefused OpenedData',
      ]),
    ],
  ),
  Fixture(
    'row-gone-required',
    'decision D53 (h): a view model of one row that does not say when its '
        'row is gone is refused by the analysis (review of the corrections '
        'of the frame of task G, should 2)',
    {
      'lib/ui/zzwall_row/forgot.dart': r'''
import '../../data/repositories/units_repository.dart';
import '../common/reading_view_model.dart';

class Forgot extends RowReadingViewModel<int?> {
  Forgot({required super.day, required super.log});

  @override
  String get readFailure => 'fixture';

  @override
  Future<Stream<DataChange>> changes() async => const Stream.empty();

  @override
  bool concerns(DataChange change) => true;

  @override
  Future<int?> read(CalendarDate today) async => null;
}
''',
    },
    [Checked('lib/ui/zzwall_row/forgot.dart', _s, [], analysis: true)],
  ),
  Fixture(
    'form-analysis',
    '$_forms: a screen that only the analysis refuses',
    {'lib/ui/zzwall_form/broken.dart': 'void f( {\n'},
    [Checked('lib/ui/zzwall_form/broken.dart', _s, [], analysis: true)],
  ),
  Fixture(
    'form-allowed',
    '$_forms: what is not refused',
    {
      'lib/ui/zzwall_form/allowed.dart': r'''
import '../common/diver_deletions.dart';

Future<void> f<T>(DiverDeletions deletions, T t, (int, {int b}) r) async {
  await deletions.deleteUnit(1);
  await deletions.deleteCell(1);
  r.$1;
  r.b;
  t == t;
  t.toString();
  final void Function() g = () {};
  g();
  var i = 0;
  i++;
  i += 1;
  -i;
  final l = [1, ...[2]];
  l[0] = l[i] + 1;
  // `call` torn off a typed function ($_correctionReview, S5).
  final h = g.call;
  h();
  final k = [g].first.call;
  k();
}

// `call` torn off a type parameter bounded by a function type (decision
// D55 (d); wave-3-last-round-review-g-wall.md, n7).
void callOf<F extends void Function()>(F f) {
  final c = f.call;
  c();
}

// A type parameter bounded by itself ($_correctionReview, M1).
T pick<T extends Comparable<T>>(T a, T b) => a.compareTo(b) > 0 ? a : b;

abstract class N<T extends N<T>> {
  T get self;
  T other(T t) => t.self;
}
''',
    },
    [Checked('lib/ui/zzwall_form/allowed.dart', _s, [])],
  ),
];
