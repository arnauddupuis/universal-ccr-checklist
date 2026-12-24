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

// The creation of a unit on INVENTED models held in memory
// (test/support/units_fixtures.dart): what it offers from the catalogue,
// what it sends to the repository, what it says when something is missing
// or refused, and where it goes once the unit is created. The same screen
// on a real database is in units_on_data_test.dart; the themes and the
// largest text are in test/ui/screens_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show SheetStatus;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CELL-04. REQUIREMENTS.md, line 137: "The number of cells is mostly
/// defined by the model: the vast majority of CCR models have 3 O2 cells,
/// but some models like the rEvo *can* have 5."
const String _definedByModel =
    'The number of cells is mostly defined by the model: the vast majority '
    'of CCR models have 3 O2 cells, but some models like the rEvo *can* have '
    '5.';

/// CELL-05a. REQUIREMENTS.md, line 137: "The O2ptima CM exists with 3 or 4
/// cells: we support both, as both exist in the real world."
const String _bothSupported =
    'The O2ptima CM exists with 3 or 4 cells: we support both, as both '
    'exist in the real world.';

/// CELL-05b. REQUIREMENTS.md, line 137: "The user chooses 3 or 4 cells when
/// creating the unit," (this clause only: the fourth millivolt blank of the
/// checklist is milestone M5).
const String _userChooses =
    'The user chooses 3 or 4 cells when creating the unit,';

/// CHK-01b, the part of the units the diver owns. REQUIREMENTS.md, line
/// 165: "Settings with the user's name, its owned CCR units and default
/// one" (the part "its owned CCR units": the diver creates a unit of
/// their own; the list in the settings is task H).
const String _ownedUnits =
    "Settings with the user's name, its owned CCR units and default one";

Finder _model(String key) => find.byKey(ValueKey('newUnitModel:$key'));
final Finder _create = find.byKey(const Key('createUnit'));
final Finder _name = find.byKey(const Key('unitName'));
final Finder _said = find.descendant(
  of: find.byKey(const Key('createOutcome')),
  matching: find.byType(NoticeBox),
);

/// Opens the creation of a unit on [units] and [models].
Future<RecordingUnits> _open(
  WidgetTester tester, {
  RecordingUnits? units,
  List<CatalogueModel>? models,
}) async {
  final u = units ?? RecordingUnits();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: u, models: models),
  );
  unawaited(AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
  expect(find.byType(NewUnitScreen), findsOneWidget);
  return u;
}

/// The number of cells chosen on the screen.
int? _countChosen(WidgetTester tester) =>
    tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue;

void main() {
  group('the models and their numbers of cells', () {
    testWidgets('CELL-04: a model that allows one number of cells shows it, '
        'with nothing to choose; another model gives its own number. '
        '$_definedByModel (TEST FIXTURES: invented models of 3 and of 5 '
        'cells)', (tester) async {
      final units = await _open(tester);
      await tapScrolled(tester, _model('fixture-three'));
      expect(find.byKey(const Key('onlyCount')), findsOneWidget);
      expect(find.text(_en.unitCellCount(3)), findsOneWidget);
      expect(find.byType(RadioListTile<int>), findsNothing);

      await tapScrolled(tester, _model('fixture-five'));
      expect(find.text(_en.unitCellCount(5)), findsOneWidget);
      expect(find.text(_en.unitCellCount(3)), findsNothing);
      expect(find.byType(RadioListTile<int>), findsNothing);
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(units.added.single.modelId, fixtureFiveModelId);
      expect(units.added.single.cellCount, 5);
    });

    testWidgets('CELL-05a and CELL-05b: a model that allows 3 or 4 cells '
        'offers both, from the smallest, with the number its sheet gives by '
        'default chosen; the diver chooses 4 and the unit is created with 4. '
        '$_bothSupported $_userChooses (TEST FIXTURE: an invented model of 3 '
        'or 4 cells; no O2ptima sheet exists yet)', (tester) async {
      final units = await _open(tester);
      await tapScrolled(tester, _model('fixture-three-or-four'));
      final three = find.byKey(const ValueKey('count:3'));
      final four = find.byKey(const ValueKey('count:4'));
      await scrollTo(tester, four);
      expect(three, findsOneWidget);
      expect(four, findsOneWidget);
      // From the smallest, although the file gives 4 first.
      expect(tester.getTopLeft(three).dy, lessThan(tester.getTopLeft(four).dy));
      // The default of the sheet is chosen (decision D44 (v)).
      expect(_countChosen(tester), 3);

      await tapScrolled(tester, four);
      expect(_countChosen(tester), 4);
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('option:fixture.O1:fitted')),
      );
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('option:fixture.O2:notFitted')),
      );
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(units.added, hasLength(1));
      expect(units.added.single.modelId, fixtureThreeOrFourModelId);
      expect(units.added.single.cellCount, 4);
      expect(units.added.single.hardwareOptions, {'fixture.O1'});
    });

    testWidgets('a model whose numbers of cells are not decided cannot be '
        'chosen: it says so, and a touch on it chooses nothing', (
      tester,
    ) async {
      final units = await _open(tester);
      final undecided = _model(fixtureUndecidedModelKey);
      await scrollTo(tester, undecided);
      expect(
        find.descendant(of: undecided, matching: find.byType(Radio<String>)),
        findsNothing,
      );
      expect(find.text(_en.unitCellsNotDecided), findsOneWidget);
      await tapScrolled(tester, undecided);
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(units.added, isEmpty);
      await scrollTo(tester, find.text(_en.unitChooseModel));
      expect(find.text(_en.unitChooseModel), findsOneWidget);
    });

    testWidgets('the draft notice stands under each model that is not '
        'validated, as the catalogue says, and under no other (decision D44 '
        '(u))', (tester) async {
      await _open(tester);
      for (final (key, shown) in [
        ('fixture-three', false),
        ('fixture-three-or-four', true),
        ('fixture-five', false),
        (fixtureUndecidedModelKey, true),
      ]) {
        final notice = find.byKey(ValueKey('draftNotice:$key'));
        expect(notice, shown ? findsOneWidget : findsNothing, reason: key);
        if (shown) {
          expect(
            tester
                .widget<NoticeBox>(
                  find.descendant(of: notice, matching: find.byType(NoticeBox)),
                )
                .text,
            _en.homeDraftNotice,
          );
        }
      }
    });

    testWidgets('with one model that can be chosen, it is chosen', (
      tester,
    ) async {
      final units = await _open(
        tester,
        models: [fixtureUnitModels().first, fixtureUnitModels().last],
      );
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(units.added.single.modelId, fixtureThreeModelId);
    });

    testWidgets('with no model, the screen says so', (tester) async {
      await _open(tester, models: const []);
      expect(find.text(_en.unitNoModel), findsOneWidget);
    });

    testWidgets('choosing another model forgets the number of cells and the '
        'answers of the first', (tester) async {
      final units = await _open(tester);
      await tapScrolled(tester, _model('fixture-three-or-four'));
      await tapScrolled(tester, find.byKey(const ValueKey('count:4')));
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('option:fixture.O1:fitted')),
      );
      await tapScrolled(tester, _model('fixture-three'));
      await tapScrolled(tester, _model('fixture-three-or-four'));
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(units.added, isEmpty);
      // The default of the model again, and the options unanswered.
      expect(_countChosen(tester), 3);
      expect(find.text(_en.unitChooseOption), findsNWidgets(2));
    });
  });

  group('what is sent, and what is said', () {
    testWidgets('a model that allows several numbers of cells and gives no '
        'default that it allows: none is chosen; "Create the unit" says '
        'that one must be chosen, under the numbers, and writes nothing; '
        'chosen, the unit is created with it (TEST FIXTURE: an invented '
        'model of 3 or 4 cells whose default, 5, it does not allow; fault W7 '
        'of the review wave-3-review-i-units.md)', (tester) async {
      final models = [
        CatalogueModel(
          modelKey: 'fixture-no-default',
          modelId: 15,
          name: Known(LocalizedText({'en': 'Fixture no default'})),
          defaultLanguage: 'en',
          sheet: SheetStatus.draft,
          showsDraftNotice: true,
          lists: const [],
          cellsAllowed: const [3, 4],
          cellsByDefault: 5,
        ),
      ];
      final units = await _open(tester, models: models);
      // The only model that can be chosen is chosen.
      expect(_countChosen(tester), isNull);
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(find.text(_en.unitChooseCount), findsOneWidget);
      expect(units.added, isEmpty);
      await tapScrolled(tester, find.byKey(const ValueKey('count:4')));
      expect(find.text(_en.unitChooseCount), findsNothing);
      await tapScrolled(tester, _create);
      expect(units.added.single.cellCount, 4);
      expect(units.added.single.modelId, 15);
    });

    testWidgets('CHK-01b: the unit is created with the model, the name, the '
        'number of cells and the options chosen; its screen takes the place '
        'of the creation, and back goes home. $_ownedUnits', (tester) async {
      final units = await _open(tester);
      await tapScrolled(tester, _model('fixture-three'));
      await typeScrolled(tester, _name, 'Fixture unit');
      await tapScrolled(tester, _create);
      expect(units.calls, ['addUnit(11, Fixture unit, 3, {})']);
      expect(find.byType(NewUnitScreen), findsNothing);
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 1000);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('the name is sent as typed: the screen cuts nothing '
        '(decision D43 (q))', (tester) async {
      final units = await _open(tester);
      await tapScrolled(tester, _model('fixture-three'));
      await typeScrolled(tester, _name, '  Fixture unit  ');
      await tapScrolled(tester, _create);
      expect(units.added.single.name, '  Fixture unit  ');
    });

    testWidgets('what is missing is said under its field, in a neutral '
        'style, and nothing is written: the model, the name (also when it '
        'is only spaces), the number of cells, each option', (tester) async {
      final units = await _open(tester);
      await tapScrolled(tester, _create);
      expect(units.calls, isEmpty);
      await scrollTo(tester, find.text(_en.unitChooseModel));
      expect(find.text(_en.unitChooseModel), findsOneWidget);
      await scrollTo(tester, find.text(_en.refusalEmptyName));
      expect(find.text(_en.refusalEmptyName), findsOneWidget);

      await tapScrolled(tester, _model('fixture-three-or-four'));
      await typeScrolled(tester, _name, '   ');
      await tapScrolled(tester, _create);
      expect(units.calls, isEmpty);
      expect(find.text(_en.unitChooseModel), findsNothing);
      await scrollTo(tester, find.text(_en.refusalEmptyName));
      expect(find.text(_en.refusalEmptyName), findsOneWidget);
      await scrollTo(tester, find.text(_en.unitChooseOption).last);
      expect(find.text(_en.unitChooseOption), findsNWidgets(2));
      // No colour of a level: the text in the colour of any text.
      final scheme = Theme.of(tester.element(_create)).colorScheme;
      final missing = tester.widget<Text>(
        find.text(_en.unitChooseOption).first,
      );
      expect(missing.style?.color, scheme.onSurface);
    });

    testWidgets('the name is said missing when its field is left empty '
        '(rule R3.18: checked when the field loses focus)', (tester) async {
      await _open(tester);
      await tester.tap(_name);
      await tester.pumpAndSettle();
      expect(find.text(_en.refusalEmptyName), findsNothing);
      // The diver leaves the field (the action of the keyboard).
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(_en.refusalEmptyName), findsOneWidget);
    });

    for (final refusal in [
      DiverRefusal.modelRetired,
      DiverRefusal.cellCountNotAllowed,
      DiverRefusal.optionNotOfModel,
      DiverRefusal.emptyName,
      DiverRefusal.textNotStorable,
    ]) {
      testWidgets('a creation refused for ${refusal.name} says why under the '
          'button, in a neutral box, and stays on the form until the next '
          'edit', (tester) async {
        final units = RecordingUnits()
          ..writeFailure = DiverRefusedException(refusal);
        await _open(tester, units: units);
        await tapScrolled(tester, _model('fixture-three'));
        await typeScrolled(tester, _name, 'Fixture unit');
        await tapScrolled(tester, _create);
        await scrollTo(tester, _said);
        final said = tester.widget<NoticeBox>(_said);
        expect(said.text, isNotEmpty);
        expect(said.style, isNull);
        expect(find.byType(NewUnitScreen), findsOneWidget);
        expect(units.added, hasLength(1));
        // The next edit takes it away.
        await typeScrolled(tester, _name, 'Fixture unit 2');
        expect(_said, findsNothing);
      });
    }

    testWidgets('each refusal, a model gone and a failure have their own '
        'sentence', (tester) async {
      final said = <String>[];
      for (final failure in <Object>[
        const DiverRefusedException(DiverRefusal.modelRetired),
        const DiverRefusedException(DiverRefusal.cellCountNotAllowed),
        const DiverRefusedException(DiverRefusal.optionNotOfModel),
        const DiverRefusedException(DiverRefusal.emptyName),
        const DiverRefusedException(DiverRefusal.textNotStorable),
        const DiverRowGoneException(DiverRowKind.model, 11),
        StateError('fixture: the database failed'),
      ]) {
        final units = RecordingUnits()..writeFailure = failure;
        await _open(tester, units: units);
        await tapScrolled(tester, _model('fixture-three'));
        await typeScrolled(tester, _name, 'Fixture unit');
        await tapScrolled(tester, _create);
        await scrollTo(tester, _said);
        said.add(tester.widget<NoticeBox>(_said).text);
      }
      expect(said, [
        _en.refusalModelRetired,
        _en.refusalCellCountNotAllowed,
        _en.refusalOptionNotOfModel,
        _en.refusalEmptyName,
        _en.refusalTextNotStorable,
        _en.commonGoneModel,
        _en.commonWriteFailed,
      ]);
    });

    testWidgets('two touches on "Create the unit" create one unit', (
      tester,
    ) async {
      final units = await _open(tester);
      await tapScrolled(tester, _model('fixture-three'));
      await typeScrolled(tester, _name, 'Fixture unit');
      await scrollTo(tester, _create);
      await tester.tap(_create);
      await tester.tap(_create, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(units.added, hasLength(1));
    });
  });

  group('leaving the form (decision D44 (z))', () {
    testWidgets('with nothing typed or chosen, back leaves at once', (
      tester,
    ) async {
      await _open(tester);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('with input, back asks: "Back to the form" stays, "Leave '
        'without saving" leaves, and nothing is written', (tester) async {
      final units = await _open(tester);
      await typeScrolled(tester, _name, 'Fixture unit');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(_en.unitFormLeaveQuestion), findsOneWidget);
      await tester.tap(find.byKey(const Key('formStay')));
      await tester.pumpAndSettle();
      expect(find.byType(NewUnitScreen), findsOneWidget);
      expect(find.text('Fixture unit'), findsOneWidget);

      // A touch outside the question keeps the form too.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.byType(NewUnitScreen), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('formLeave')));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(NewUnitScreen), findsNothing);
      expect(units.calls, isEmpty);
    });
  });

  testWidgets('when the models cannot be read, the screen says so, and '
      '"Try again" reads them again', (tester) async {
    final data = FixedApplicationData(
      catalogue: FailingCatalogue(),
      units: RecordingUnits(),
    );
    final log = RecordingLog();
    await startApp(tester, storeWithDisclaimerSkipped(), data: data, log: log);
    unawaited(
      AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))),
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.unitModelsReadFailed), findsOneWidget);
    expect(
      log.errors.map((e) => e.message),
      contains('The models could not be read'),
    );
  });
}
