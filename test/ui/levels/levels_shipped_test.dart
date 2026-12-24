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

// The editor of the levels on the SHIPPED files of assets/checklists/
// (generated from the content sheets by tools/check.sh), seeded into a real
// database in a temporary folder of this machine: every shipped level is
// listed, a level changed through the screen is what the rules use, and it
// goes back to the shipped value.
//
// No limit, level or number of the domain is typed here: each level is
// found in the shipped cell types file by what it judges, each expected
// sentence is built from the translation files and the numbers of the file.
// TEST FIXTURES, INVENTED: the numbers the diver types, the name of the
// unit, the installation date of the cell, and the clock.
import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format;
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate, CellDatesRead, NewCell, UnitsRepository;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart' show AgeDated;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/level_dialog.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_view_model.dart';

import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;

const _configurable =
    'REQUIREMENTS.md, line 139: "The rules live in the **cell type**. They '
    'are a configuration option that the user can edit, with 3 limiting '
    'factors:"';
const _twelveMonths =
    'REQUIREMENTS.md, line 146: "The limit is 12 months from the date of '
    'installation by default, and it is a configurable setting."';
const _linearity =
    'REQUIREMENTS.md, line 150: "Linearity: below 75% is a critical '
    'warning."';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The files of assets/checklists/, as the application ships them.
List<ShippedFile> _shipped() {
  final files = [
    for (final f in Directory('assets/checklists').listSync())
      if (f is File && f.path.endsWith('.json'))
        ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ];
  expect(files, isNotEmpty, reason: 'run tools/check.sh first');
  return files;
}

/// The editor on the shipped files, with a clock of the test.
class _Scene {
  _Scene(this.tester, this.data, this.content);

  final WidgetTester tester;
  final DatabaseApplicationData data;
  final ShippedContent content;
  late LevelEditor editor;
  late List<EditableLevel> levels;

  /// TEST FIXTURE: the moment the clock gives, invented.
  static DateTime now() => DateTime(2026, 12, 7, 10);

  static Future<_Scene> open(WidgetTester tester) async {
    final files = _shipped();
    final location = TemporaryDatabaseLocation(temporaryFolder());
    final data = await startOnData(tester, location, files, clock: now);
    final scene = _Scene(tester, data, decodeShippedFiles(files));
    await tester.runAsync(() async {
      scene.editor = await data.levelEditor();
      scene.levels = await scene.editor.levels();
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(data.close);
    });
    unawaited(
      SettingsRoutes.openLevels(tester.element(find.byType(HomeScreen))),
    );
    await scene.settle();
    expect(find.byType(LevelsScreen), findsOneWidget);
    return scene;
  }

  /// Waits until the editor has read, and reads nothing more.
  Future<void> settle() => settleOnData(
    tester,
    until: () {
      final screen = find.byType(LevelsScreen).evaluate();
      return screen.isNotEmpty &&
          !screen.single.read<LevelsViewModel>().reading &&
          find.byKey(const Key('levelsIntro')).evaluate().isNotEmpty;
    },
  );

  /// The level of the cell type of [kind] (or of every type when null) that
  /// judges [quantity], as the editor gives it.
  EditableLevel level(format.CellKind? kind, format.Quantity quantity) {
    final file = content.cellTypes;
    final typeKey = kind == null
        ? null
        : file.cellTypes.singleWhere((t) => t.kind.valueOrNull == kind).id;
    return levels.singleWhere(
      (l) =>
          l.shipped?.quantity == quantity.wire &&
          l.shipped?.cellTypeKey == typeKey,
    );
  }

  /// The level [id], as the editor gives it now.
  Future<EditableLevel> now_(int id) async =>
      (await tester.runAsync(() => editor.level(id)))!;

  Finder row(int id) => find.byKey(ValueKey('level:$id'));

  List<String> boxes(int id) => [
    for (final b in tester.widgetList<NoticeBox>(
      find.descendant(of: row(id), matching: find.byType(NoticeBox)),
    ))
      b.text,
  ];

  /// Types [typed] in the dialog of the level [id] and saves it.
  Future<void> change(int id, String typed) async {
    final button = find.descendant(
      of: row(id),
      matching: find.byKey(const Key('levelChange')),
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await settleOnData(
      tester,
      until: () => find.byType(TextField).evaluate().isNotEmpty,
    );
    await tester.enterText(find.byKey(const Key('levelNumber')), typed);
    await tester.tap(find.byKey(const Key('levelSave')));
    await settleOnData(
      tester,
      until: () => find.byType(LevelDialog).evaluate().isEmpty,
    );
    await settle();
  }

  /// Taps "Back to the shipped value" on the level [id].
  Future<void> back(int id) async {
    final button = find.descendant(
      of: row(id),
      matching: find.byKey(const Key('levelBackToShipped')),
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await settleOnData(tester);
    await settle();
  }
}

/// The shipped number of a bound [level], and its sentence on the screen.
BoundLevel _bound(EditableLevel level) => level.shipped!.limit as BoundLevel;

String _numberOf(ExactDecimal n) => n.toString();

void main() {
  testWidgets(
    'CELL-07b, the part of its sentence that this test proves: the number '
    'of a decided level, which the diver edits; the linearity, the third '
    'limiting factor, is not editable while question F14 (a) is open '
    '(present behaviour, not decided). Every shipped level is listed, and '
    'the diver changes the number of one through the screen: it applies, '
    'the row says so with the shipped value, and it goes back to the '
    'shipped value. $_configurable',
    (tester) async {
      final scene = await _Scene.open(tester);
      expect(scene.levels, hasLength(scene.content.cellTypes.levels.length));
      for (final level in scene.levels) {
        expect(scene.row(level.stored.id!), findsOneWidget);
      }
      // Present behaviour, not decided (F14 (a)): the level of the
      // linearity offers no change.
      final linearity = scene.level(null, format.Quantity.linearity);
      expect(linearity.editable, isFalse);
      expect(
        find.descendant(
          of: scene.row(linearity.stored.id!),
          matching: find.byKey(const Key('levelChange')),
        ),
        findsNothing,
      );

      // A level of the millivolts of a galvanic cell in air, which warns.
      final inAir = scene.levels.firstWhere(
        (l) =>
            l.shipped?.quantity == format.Quantity.millivoltsInAir.wire &&
            l.editable &&
            _bound(l).level == WarningLevel.warning,
      );
      final id = inAir.stored.id!;
      final shipped = _bound(inAir);
      // TEST FIXTURE: the diver's number, not the shipped one: half way
      // between the shipped warning and the shipped critical level of the
      // same reading, both read from the file, cut to the decimals the
      // dialog takes, so that the levels of the reading stay in order (an
      // edit out of order is refused: Arnaud's answer R11 (b),
      // docs/step-7/questions-for-arnaud.md, line 334).
      final critical = scene.levels.firstWhere(
        (l) =>
            l.shipped?.quantity == inAir.shipped!.quantity &&
            l.shipped?.cellTypeKey == inAir.shipped!.cellTypeKey &&
            l.editable &&
            _bound(l).level == WarningLevel.critical,
      );
      final typed =
          ((shipped.value + _bound(critical).value) * ExactDecimal.parse('0.5'))
              .cut(levelTypedDecimals);
      expect(typed, isNot(shipped.value));
      await scene.change(id, _numberOf(typed));

      final changed = await scene.now_(id);
      expect(changed.edit, LevelEdit.applies);
      expect(changed.diversNumber, typed);
      expect(
        find.descendant(
          of: scene.row(id),
          matching: find.text(_en.levelsChanged),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: scene.row(id),
          matching: find.text(
            _en.levelsShippedValue(
              _en.levelsValueMillivolts(_numberOf(shipped.value)),
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(scene.boxes(id).first, contains(_numberOf(typed)));

      await scene.back(id);
      expect((await scene.now_(id)).edit, LevelEdit.notEdited);
      expect(
        find.descendant(
          of: scene.row(id),
          matching: find.text(_en.levelsChanged),
        ),
        findsNothing,
      );
      expect(scene.boxes(id).first, contains(_numberOf(shipped.value)));
    },
  );

  testWidgets('CELL-11c: the age limit of a galvanic cell from its '
      'installation is shown as shipped, 12 months; changed by the diver, it '
      'is what the rules then count for a cell. $_twelveMonths', (
    tester,
  ) async {
    final scene = await _Scene.open(tester);
    final level = scene.level(
      format.CellKind.galvanic,
      format.Quantity.ageFromInstallation,
    );
    final id = level.stored.id!;
    final shipped = _bound(level);
    expect(shipped.unit, format.FormatUnit.months.wire, reason: _twelveMonths);
    expect(shipped.value, ExactDecimal.fromInt(12), reason: _twelveMonths);
    final months = shipped.value.toScaledInt(0);
    expect(scene.boxes(id), [
      _en.warningLine(
        _en.warningLevelWarning,
        _en.levelsAtOrAbove(_en.ageMonths(months)),
      ),
    ]);

    // A galvanic cell, written through the repository of the units.
    late UnitsRepository units;
    // TEST FIXTURE: an invented installation date.
    final installed = CalendarDate(2026, 1, 15);
    final cellId = await tester.runAsync(() async {
      units = await scene.data.units();
      final models = await (await scene.data.catalogue()).shippedModels();
      final model = models.firstWhere((m) => m.cellsByDefault != null);
      final unitId = await units.addUnit(
        modelId: model.modelId!,
        name: 'Fixture unit',
        cellCount: model.cellsByDefault!,
      );
      final type = (await units.cellTypesOffered()).singleWhere(
        (t) => t.kind.valueOrNull == format.CellKind.galvanic,
      );
      return units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: type.id,
          position: 1,
          installationDate: installed,
        ),
      );
    });
    Future<AgeDated> dates() async {
      final cell = await tester.runAsync(
        () => units.cell(cellId!, CalendarDate.fromDateTime(_Scene.now())),
      );
      return ((cell!.dates! as CellDatesRead).dates.limits
              .singleWhere(
                (l) => l.quantity == format.Quantity.ageFromInstallation,
              )
              .schedule
          as AgeDated);
    }

    final before = await dates();
    expect(before.editedByUser, isFalse);

    // TEST FIXTURE: the diver's number of months, invented.
    const typed = 10;
    await scene.change(id, '$typed');
    expect((await scene.now_(id)).diversNumber, ExactDecimal.fromInt(typed));
    expect(scene.boxes(id), [
      _en.warningLine(
        _en.warningLevelWarning,
        _en.levelsAtOrAbove(_en.ageMonths(typed)),
      ),
    ]);
    final after = await dates();
    expect(after.editedByUser, isTrue);
    // The start of the age plus the number of the level, on the calendar
    // (AgeDated.limitDate).
    expect(after.limitDate, CalendarDate(2026, 1 + typed, 15));
    expect(after.limitDate, isNot(before.limitDate));
  });

  testWidgets('present behaviour, not decided (R11): a number of months that '
      'is not whole is refused by the editor and said in the dialog; nothing '
      'is written (decision D44 (m))', (tester) async {
    final scene = await _Scene.open(tester);
    final level = scene.level(
      format.CellKind.galvanic,
      format.Quantity.ageFromInstallation,
    );
    final id = level.stored.id!;
    final button = find.descendant(
      of: scene.row(id),
      matching: find.byKey(const Key('levelChange')),
    );
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await settleOnData(
      tester,
      until: () => find.byType(TextField).evaluate().isNotEmpty,
    );
    // TEST FIXTURE: an invented number that is not whole.
    await tester.enterText(find.byKey(const Key('levelNumber')), '10,5');
    await tester.tap(find.byKey(const Key('levelSave')));
    await settleOnData(
      tester,
      until: () =>
          find.byKey(const Key('levelDialogMessage')).evaluate().isNotEmpty,
    );
    expect(
      tester
          .widget<NoticeBox>(find.byKey(const Key('levelDialogMessage')))
          .text,
      _en.refusalNotWholeCount,
    );
    expect((await scene.now_(id)).edit, LevelEdit.notEdited);
  });

  testWidgets('present behaviour, not decided (Q2, F14 (a)): a level that the '
      'sheet left open says "not decided yet" and offers no change; the '
      'linearity shows its limit from the files and offers no change', (
    tester,
  ) async {
    final scene = await _Scene.open(tester);
    for (final level in scene.levels) {
      final id = level.stored.id!;
      final change = find.descendant(
        of: scene.row(id),
        matching: find.byKey(const Key('levelChange')),
      );
      expect(change.evaluate().isNotEmpty, level.editable, reason: '$id');
      switch (level.shipped?.limit) {
        case UndecidedLevel():
          expect(scene.boxes(id), [_en.levelsNotDecided]);
        case PartLevel():
          final limits = (await tester.runAsync(
            () => scene.editor.partLimitsOf(id),
          ))!;
          final bound = (limits.single as PartBoundDecided).bound;
          expect(bound.level, WarningLevel.critical, reason: _linearity);
          expect(bound.side, LimitSide.low, reason: _linearity);
          expect(bound.value, ExactDecimal.fromInt(75), reason: _linearity);
          expect(scene.boxes(id), [
            _en.warningLine(
              _en.warningLevelCritical,
              _en.levelsBelow(_en.levelsValuePercent(_numberOf(bound.value))),
            ),
          ]);
          expect(
            find.descendant(
              of: scene.row(id),
              matching: find.text(_en.levelsPartNotEditable),
            ),
            findsOneWidget,
          );
          expect(change, findsNothing);
        default:
      }
    }
    expect(
      scene.levels.where((l) => l.shipped?.limit is PartLevel),
      hasLength(1),
    );
  });
}
