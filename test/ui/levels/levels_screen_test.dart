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

// The editor of the levels of the cell types (lib/ui/levels), on INVENTED
// levels in every state that the editor gives (level_fixtures.dart): what
// each row says, which actions it offers, the dialog of a number with its
// refusals, going back to the shipped value, and the reads again. The
// requirements are proven on the shipped files (levels_shipped_test.dart);
// here, decisions D40 (i), D41 (d), D44 (l), (m), (n), (o), (s), (z) and
// D45 (h). Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/level_dialog.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';

import '../../support/app_fixtures.dart';
import 'level_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// Starts the application on [data] and opens the editor, at [levelId].
Future<void> _openEditor(
  WidgetTester tester,
  FixedApplicationData data, {
  int? levelId,
  RecordingLog? log,
  Locale? locale,
}) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: data,
    log: log,
    locale: locale,
  );
  unawaited(
    SettingsRoutes.openLevels(
      tester.element(find.byType(HomeScreen)),
      levelId: levelId,
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(LevelsScreen), findsOneWidget);
}

Finder _row(int id) => find.byKey(ValueKey('level:$id'));

Finder _inRow(int id, Finder finder) =>
    find.descendant(of: _row(id), matching: finder);

/// The texts of the boxes of the row [id], in order.
List<String> _boxes(WidgetTester tester, int id) => [
  for (final box in tester.widgetList<NoticeBox>(
    _inRow(id, find.byType(NoticeBox)),
  ))
    box.text,
];

Future<void> _tapIn(WidgetTester tester, int id, Key key) async {
  final button = _inRow(id, find.byKey(key));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('levelNumber')), text);
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('levelSave')));
  await tester.pumpAndSettle();
}

String _line(String word, String condition) => _en.warningLine(word, condition);

void main() {
  testWidgets('every row says what the files and the diver give it: what it '
      'judges, the limit that applies with the word of its level, and what '
      'the diver\'s edit does; grouped by the SHIPPED place, in the order of '
      'the file', (tester) async {
    await _openEditor(tester, fixtureLevelsData());

    // The groups, in order: the named type, the type whose name is not
    // decided, every cell type, a type left undecided.
    final headers = [
      for (final e
          in find
              .descendant(
                of: find.byType(SingleChildScrollView),
                matching: find.byWidgetPredicate(
                  (w) => w is Semantics && (w.properties.header ?? false),
                ),
              )
              .evaluate())
        (find
                    .descendant(
                      of: find.byWidget(e.widget),
                      matching: find.byType(Text),
                    )
                    .evaluate()
                    .first
                    .widget
                as Text)
            .data,
    ];
    expect(headers, [
      fixtureTypeAName,
      _en.homeNameNotDecided,
      _en.levelsGroupAll,
      _en.levelsGroupTypeNotDecided,
    ]);
    expect(find.text(_en.levelsIntro), findsOneWidget);

    // 1. Not edited: the shipped limit.
    expect(_boxes(tester, 1), [
      _line(_en.warningLevelWarning, _en.levelsAtOrAbove(_en.ageMonths(7))),
    ]);
    expect(
      _inRow(1, find.text(_en.levelsQuantityAgeFromInstallation)),
      findsOneWidget,
    );
    // 2. The diver's number applies, and says so, with the shipped value.
    expect(_boxes(tester, 2), [
      _line(
        _en.warningLevelCritical,
        _en.levelsBelow(_en.levelsValueMillivolts('8.5')),
      ),
    ]);
    expect(_inRow(2, find.text(_en.levelsChanged)), findsOneWidget);
    expect(
      _inRow(
        2,
        find.text(_en.levelsShippedValue(_en.levelsValueMillivolts('8.25'))),
      ),
      findsOneWidget,
    );
    // 3. Set aside: the SHIPPED limit applies; the diver's number is said
    // set aside, never as the one that applies.
    expect(_boxes(tester, 3), [
      _line(
        _en.warningLevelInfo,
        _en.levelsBelow(_en.levelsValueMillivolts('33')),
      ),
      _en.levelsSetAside(_en.levelsValueMillivolts('31')),
    ]);
    expect(_inRow(3, find.text(_en.levelsChanged)), findsNothing);
    // 4. A tolerance, shown, never changed.
    expect(_boxes(tester, 4), [
      _line(
        _en.warningLevelWarning,
        _en.levelsFartherThan(
          _en.levelsValueMillivolts('1.5'),
          _en.levelsValueMillivolts('11'),
        ),
      ),
    ]);
    // 5. Under the type of its SHIPPED place, though edited at another one.
    expect(
      tester.getRect(_row(5)).top,
      lessThan(tester.getRect(find.text(_en.homeNameNotDecided)).top),
    );
    expect(_boxes(tester, 5), [
      _line(_en.warningLevelInfo, _en.levelsAtOrAbove(_en.ageMonths(13))),
      _en.levelsSetAside(_en.ageMonths(14)),
    ]);
    // 6. Undecided: neutral, with no level.
    expect(_boxes(tester, 6), [_en.levelsNotDecided]);
    expect(
      tester.widget<NoticeBox>(_inRow(6, find.byType(NoticeBox))).style,
      isNull,
    );
    // 7. Undecided now, the diver's number set aside.
    expect(_boxes(tester, 7), [
      _en.levelsNotDecided,
      _en.levelsSetAside(_en.ageYears(4)),
    ]);
    // 8. The linearity: the limits of its part, from the files, and why it
    // cannot be changed.
    expect(_boxes(tester, 8), [
      _line(
        _en.warningLevelCritical,
        _en.levelsBelow(_en.levelsValuePercent('61')),
      ),
      _en.levelsPartLimitNotDecided('fixture.Q9'),
    ]);
    expect(_inRow(8, find.text(_en.levelsPartNotEditable)), findsOneWidget);
    // 9. A cell type left undecided.
    expect(_boxes(tester, 9), [
      _line(
        _en.warningLevelInfo,
        _en.levelsBelow(_en.levelsValueMillivolts('9.75')),
      ),
    ]);
  });

  testWidgets('a level is drawn in the colours of its level, with its word '
      '(never by a colour alone)', (tester) async {
    await _openEditor(tester, fixtureLevelsData());
    final colours = Theme.of(tester.element(find.byType(LevelsScreen)))
        .extension<WarningLevelColours>()!;
    final styles = {
      for (final id in [1, 2, 3])
        id: tester
            .widget<NoticeBox>(_inRow(id, find.byType(NoticeBox)).first)
            .style,
    };
    expect(styles, {1: colours.warning, 2: colours.critical, 3: colours.info});
  });

  testWidgets('"Change the number" only on a decided bound of a decided '
      'place; "Back to the shipped value" only on an edited level, on its '
      'own row, 24 dp or more below "Change the number" (decisions D40 (i), '
      'D44 (l), D45 (h))', (tester) async {
    await _openEditor(tester, fixtureLevelsData());
    final change = <int>{};
    final back = <int>{};
    for (var id = 1; id <= 9; id++) {
      if (_inRow(
        id,
        find.byKey(const Key('levelChange')),
      ).evaluate().isNotEmpty) {
        change.add(id);
      }
      if (_inRow(
        id,
        find.byKey(const Key('levelBackToShipped')),
      ).evaluate().isNotEmpty) {
        back.add(id);
      }
    }
    expect(change, {1, 2, 3, 5});
    expect(back, {2, 3, 5, 7});
    final changeRect = tester.getRect(
      _inRow(2, find.byKey(const Key('levelChange'))),
    );
    final backRect = tester.getRect(
      _inRow(2, find.byKey(const Key('levelBackToShipped'))),
    );
    expect(backRect.top - changeRect.bottom, greaterThanOrEqualTo(24));
  });

  testWidgets('a screen reader reads "Change the number" and "Back to the '
      'shipped value" with what their level judges and the line of its limit '
      '(decision D56 (g))', (tester) async {
    final semantics = tester.ensureSemantics();
    await _openEditor(tester, fixtureLevelsData());
    final rows = {
      1: (
        _en.levelsQuantityAgeFromInstallation,
        _line(_en.warningLevelWarning, _en.levelsAtOrAbove(_en.ageMonths(7))),
      ),
      2: (
        _en.levelsQuantityMillivoltsInAir,
        _line(
          _en.warningLevelCritical,
          _en.levelsBelow(_en.levelsValueMillivolts('8.5')),
        ),
      ),
      3: (
        _en.levelsQuantityMillivoltsInOxygen,
        _line(
          _en.warningLevelInfo,
          _en.levelsBelow(_en.levelsValueMillivolts('33')),
        ),
      ),
      7: (_en.levelsQuantityAgeFromInstallation, _en.levelsNotDecided),
    };
    for (final MapEntry(key: id, value: (quantity, limit)) in rows.entries) {
      for (final (key, label) in [
        (const Key('levelChange'), _en.levelsChangeLabel(quantity, limit)),
        (
          const Key('levelBackToShipped'),
          _en.levelsBackToShippedLabel(quantity, limit),
        ),
      ]) {
        final button = _inRow(id, find.byKey(key));
        if (button.evaluate().isEmpty) continue;
        expect(
          tester.getSemantics(button),
          isSemantics(label: label, isButton: true),
          reason: 'level $id, $key',
        );
      }
    }
    semantics.dispose();
  });

  testWidgets('the field of the dialog is read with its unit (rule R3.16), '
      'and a refusal with the field, in a live region (decision D56 (g))', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openEditor(tester, fixtureLevelsData());
    for (final (id, label) in [
      (1, _en.levelsNumberLabelMonths),
      (2, _en.levelsNumberLabelMillivolts),
    ]) {
      await _tapIn(tester, id, const Key('levelChange'));
      expect(
        tester.getSemantics(find.byKey(const Key('levelNumber'))),
        isSemantics(label: label, isTextField: true),
      );
      await tester.tap(find.byKey(const Key('levelCancel')));
      await tester.pumpAndSettle();
    }
    await _tapIn(tester, 2, const Key('levelChange'));
    await _type(tester, '9.123');
    await _save(tester);
    final said = _en.levelsNumberTooManyDecimals(levelTypedDecimals);
    expect(
      tester.getSemantics(find.byKey(const Key('levelNumber'))),
      isSemantics(
        label: _en.levelsNumberLabelMillivolts,
        hint: said,
        isTextField: true,
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('levelDialogMessage'))),
      isSemantics(label: said, isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('"Back to the shipped value" asks no confirmation and calls the '
      'editor; a refusal is said in place, neutral', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    await _tapIn(tester, 2, const Key('levelBackToShipped'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(data.levelEditor_.calls, ['backToShipped(2)']);

    data.levelEditor_.writeFailure = const DiverRefusedException(
      DiverRefusal.levelNotShipped,
    );
    await _tapIn(tester, 7, const Key('levelBackToShipped'));
    final message = tester.widget<NoticeBox>(
      _inRow(7, find.byKey(const Key('levelMessage'))),
    );
    expect(message.text, _en.refusalLevelNotShipped);
    expect(message.style, isNull);
  });

  testWidgets('the dialog starts with the number that applies, with the '
      'keyboard of whole numbers for months; a new number goes to the editor '
      'and the dialog closes', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    await _tapIn(tester, 1, const Key('levelChange'));
    final field = tester.widget<TextField>(
      find.byKey(const Key('levelNumber')),
    );
    expect(field.controller!.text, '7');
    expect(field.keyboardType, TextInputType.number);
    expect(field.decoration!.suffixText, _en.levelsSuffixMonths(7));
    expect(find.text(_en.levelsShippedValue(_en.ageMonths(7))), findsOneWidget);
    await _type(tester, '5');
    await _save(tester);
    expect(data.levelEditor_.calls, ['editNumber(1, 5)']);
    expect(find.byType(LevelDialog), findsNothing);
  });

  testWidgets('the unit beside the field takes the plural form of the whole '
      'number typed, or of the number that applies while the field holds '
      'none (decision D56 (h))', (tester) async {
    final pl = lookupAppLocalizations(const Locale('pl'));
    await _openEditor(tester, fixtureLevelsData(), locale: const Locale('pl'));
    await _tapIn(tester, 1, const Key('levelChange'));
    String suffix() => tester
        .widget<TextField>(find.byKey(const Key('levelNumber')))
        .decoration!
        .suffixText!;
    expect(suffix(), pl.levelsSuffixMonths(7));
    for (final (typed, form) in [
      ('1', 1),
      ('2', 2),
      ('22', 22),
      ('5', 5),
      ('', 7),
      ('abc', 7),
    ]) {
      await _type(tester, typed);
      expect(suffix(), pl.levelsSuffixMonths(form), reason: typed);
    }
    expect({
      for (final n in [1, 2, 5]) pl.levelsSuffixMonths(n),
    }, hasLength(3));
  });

  testWidgets('the introduction says that a change applies at once to the '
      'warnings of the cells and to the next checklist, as decision D56 (h) '
      'words it from D40 (h); it no longer speaks of "its side"', (
    tester,
  ) async {
    await _openEditor(tester, fixtureLevelsData());
    expect(
      tester.widget<Text>(find.byKey(const Key('levelsIntro'))).data,
      allOf(
        contains(
          'applies at once to the warnings of the cells and to the next '
          'checklist; a checklist in progress keeps the levels it started '
          'with',
        ),
        isNot(contains('its side')),
      ),
    );
  });

  testWidgets('a number of millivolts takes a comma or a point, with the '
      'keyboard of decimals; the field starts with the diver\'s number that '
      'applies', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    for (final typed in ['8,3', '8.3']) {
      await _tapIn(tester, 2, const Key('levelChange'));
      final field = tester.widget<TextField>(
        find.byKey(const Key('levelNumber')),
      );
      expect(field.controller!.text, '8.5');
      expect(
        field.keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      await _type(tester, typed);
      await _save(tester);
    }
    expect(data.levelEditor_.calls, [
      'editNumber(2, 8.3)',
      'editNumber(2, 8.3)',
    ]);
  });

  testWidgets('a number equal to the shipped one, as a value, is "back to '
      'the shipped value": no "changed" mark is left (decision D44 (n))', (
    tester,
  ) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    for (final typed in ['8,25', '8.25']) {
      await _tapIn(tester, 2, const Key('levelChange'));
      await _type(tester, typed);
      await _save(tester);
    }
    await _tapIn(tester, 1, const Key('levelChange'));
    await _type(tester, '7.0');
    await _save(tester);
    expect(data.levelEditor_.calls, [
      'backToShipped(2)',
      'backToShipped(2)',
      'backToShipped(1)',
    ]);
  });

  testWidgets('what cannot be read as a number is said in place, neutral, '
      'and nothing is written: nothing typed, a space, a letter, two marks, '
      'more decimals than a typed number takes (decision D21), a sign', (
    tester,
  ) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    await _tapIn(tester, 2, const Key('levelChange'));
    for (final (typed, said) in [
      ('', _en.levelsNumberEmpty),
      ('8,', _en.levelsNumberEmpty),
      (' 9', _en.levelsNumberInvalid),
      ('9 mV', _en.levelsNumberInvalid),
      ('1.2.3', _en.levelsNumberInvalid),
      ('9.123', _en.levelsNumberTooManyDecimals(levelTypedDecimals)),
      ('-1', _en.refusalNumberNotStorable),
      ('1' * 41, _en.refusalNumberNotStorable),
    ]) {
      await _type(tester, typed);
      await _save(tester);
      final message = tester.widget<NoticeBox>(
        find.byKey(const Key('levelDialogMessage')),
      );
      expect(message.text, said, reason: typed);
      expect(message.style, isNull, reason: typed);
    }
    expect(data.levelEditor_.calls, isEmpty);
    expect(find.byType(LevelDialog), findsOneWidget);
  });

  testWidgets('a number is checked when the field loses the focus', (
    tester,
  ) async {
    await _openEditor(tester, fixtureLevelsData());
    await _tapIn(tester, 2, const Key('levelChange'));
    await _type(tester, '9.123');
    expect(find.byKey(const Key('levelDialogMessage')), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const Key('levelNumber')),
    );
    expect(field.focusNode!.hasFocus, isTrue);
    field.focusNode!.unfocus();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<NoticeBox>(find.byKey(const Key('levelDialogMessage')))
          .text,
      _en.levelsNumberTooManyDecimals(levelTypedDecimals),
    );
  });

  testWidgets('present behaviour, not decided (R11): the screen refuses no '
      'number that the application can store; the editor refuses what it '
      'cannot store or count (decision D44 (m))', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    for (final typed in ['0', '1' * 40]) {
      await _tapIn(tester, 2, const Key('levelChange'));
      await _type(tester, typed);
      await _save(tester);
    }
    expect(data.levelEditor_.calls, [
      'editNumber(2, 0)',
      'editNumber(2, ${'1' * 40})',
    ]);
  });

  testWidgets('a refusal of the editor, a level gone and a failure are said '
      'in the dialog, which stays open', (tester) async {
    final data = fixtureLevelsData();
    final log = RecordingLog();
    await _openEditor(tester, data, log: log);
    await _tapIn(tester, 1, const Key('levelChange'));
    for (final (failure, said) in <(Object, String)>[
      (
        const DiverRefusedException(DiverRefusal.notWholeCount),
        _en.refusalNotWholeCount,
      ),
      (
        const DiverRefusedException(DiverRefusal.levelNotDecided),
        _en.refusalLevelNotDecided,
      ),
      (
        const DiverRefusedException(DiverRefusal.levelNotShipped),
        _en.refusalLevelNotShipped,
      ),
      (
        const DiverRefusedException(DiverRefusal.numberNotStorable),
        _en.refusalNumberNotStorable,
      ),
      (const DiverRowGoneException(DiverRowKind.level, 1), _en.commonGoneLevel),
      (StateError('fixture'), _en.commonWriteFailed),
    ]) {
      data.levelEditor_.writeFailure = failure;
      await _type(tester, '5,5');
      await _save(tester);
      expect(
        tester
            .widget<NoticeBox>(find.byKey(const Key('levelDialogMessage')))
            .text,
        said,
        reason: '$failure',
      );
      expect(find.byType(LevelDialog), findsOneWidget);
    }
    expect(
      [for (final e in log.errors) e.message],
      ['The number of a level could not be saved'],
    );
  });

  testWidgets('"Cancel" leaves the number as it was; back with a number '
      'typed asks first, and "Stay" keeps it (decision D44 (z)); back with '
      'nothing typed asks nothing', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    await _tapIn(tester, 1, const Key('levelChange'));
    await tester.tap(find.byKey(const Key('levelCancel')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelDialog), findsNothing);

    await _tapIn(tester, 1, const Key('levelChange'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LevelDialog), findsNothing);
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);

    await _tapIn(tester, 1, const Key('levelChange'));
    await _type(tester, '5');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_en.levelsLeaveQuestion), findsOneWidget);
    await tester.tap(find.byKey(const Key('levelStay')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelDialog), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('levelNumber')))
          .controller!
          .text,
      '5',
    );
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.text(_en.levelsLeaveQuestion), findsOneWidget);
    await tester.tap(find.byKey(const Key('levelLeave')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelDialog), findsNothing);
    expect(find.byType(LevelsScreen), findsOneWidget);
    expect(data.levelEditor_.calls, isEmpty);
  });

  testWidgets('a level that is gone while its dialog is open says so and '
      'offers no field', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    await _tapIn(tester, 1, const Key('levelChange'));
    data.levelEditor_.all = [
      for (final l in fixtureLevels())
        if (l.stored.id != 1) l,
    ];
    data.levelEditor_.emit(DataChange({DataArea.levels}));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(LevelDialog),
        matching: find.text(_en.commonGoneLevel),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('levelNumber')), findsNothing);
  });

  testWidgets('a level that can no longer be changed while its dialog is '
      'open (its cell type left undecided by a new sheet) shows its limit '
      'and why, with no field and no "Save" (decision D44 (l); review of '
      'task H, fault N15)', (tester) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    await _tapIn(tester, 1, const Key('levelChange'));
    expect(find.byKey(const Key('levelNumber')), findsOneWidget);
    final before = fixtureLevels().first;
    // TEST FIXTURE: the same bound, now in a cell type left undecided.
    final undecided = fixtureLevel(
      id: 1,
      quantity: before.stored.quantity,
      shipped: before.shipped!.limit,
      scope: LevelScope.undecided,
      typeKey: null,
      storedTypeId: null,
    );
    expect(undecided.editable, isFalse);
    data.levelEditor_.all = [
      for (final l in fixtureLevels()) l.stored.id == 1 ? undecided : l,
    ];
    data.levelEditor_.emit(DataChange({DataArea.levels}));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('levelNumber')), findsNothing);
    expect(find.byKey(const Key('levelSave')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(LevelDialog),
        matching: find.text(_en.refusalLevelNotDecided),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('levelCancel')));
    await tester.pumpAndSettle();
    expect(find.byType(LevelDialog), findsNothing);
    expect(data.levelEditor_.calls, isEmpty);
  });

  testWidgets('a change of the levels is read again: the screen shows it', (
    tester,
  ) async {
    final data = fixtureLevelsData();
    await _openEditor(tester, data);
    final reads = data.levelEditor_.reads;
    data.levelEditor_.all = [
      for (final l in fixtureLevels())
        if (l.stored.id == 2)
          fixtureLevel(
            id: 2,
            quantity: 'millivoltsInAir',
            shipped: fixtureBound(
              WarningLevel.critical,
              LimitSide.low,
              '8.25',
              'mV',
            ),
          )
        else
          l,
    ];
    data.levelEditor_.emit(DataChange({DataArea.levels}));
    await tester.pumpAndSettle();
    expect(data.levelEditor_.reads, greaterThan(reads));
    expect(_inRow(2, find.text(_en.levelsChanged)), findsNothing);
    expect(_boxes(tester, 2), [
      _line(
        _en.warningLevelCritical,
        _en.levelsBelow(_en.levelsValueMillivolts('8.25')),
      ),
    ]);
  });

  testWidgets('numbers are shown with the decimal mark of the region of the '
      'phone, not of the language of the application (plan, P4; decision D44 '
      '(o))', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final data = fixtureLevelsData();
    await _openEditor(tester, data, locale: const Locale('en'));
    expect(_boxes(tester, 2).first, contains(_en.levelsValueMillivolts('8,5')));
    await _tapIn(tester, 2, const Key('levelChange'));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('levelNumber')))
          .controller!
          .text,
      '8,5',
    );
  });

  testWidgets('a level asked first is scrolled into view', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openEditor(tester, fixtureLevelsData(), levelId: 9);
    final rect = tester.getRect(
      find
          .descendant(
            of: find.byType(LevelsScreen),
            matching: find.text(_en.levelsQuantityMillivoltsInAir),
          )
          .last,
    );
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.bottom, lessThanOrEqualTo(640));
  });

  testWidgets('a failed read says so with "Try again", which reads again; '
      'data that cannot be opened shows the failure', (tester) async {
    final data = fixtureLevelsData();
    data.levelEditor_.readFailure = StateError('fixture');
    await _openEditor(tester, data);
    expect(find.text(_en.levelsReadFailed), findsOneWidget);
    data.levelEditor_.readFailure = null;
    await tester.tap(find.text(_en.commonTryAgain));
    await tester.pumpAndSettle();
    expect(find.text(_en.levelsIntro), findsOneWidget);

    final failed = fixtureLevelsData()
      ..failure = const ApplicationDataException(DataStage.database, 'fixture');
    await _openEditor(tester, failed);
    expect(find.text(_en.dataFailureText), findsOneWidget);
  });

  testWidgets('no level shipped: the guard says so', (tester) async {
    await _openEditor(tester, FixedApplicationData());
    expect(find.text(_en.levelsNone), findsOneWidget);
  });
}
