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

// The dialog of a number of the editor of the levels while its save runs
// (decision D56 (e); review of task H, S1): with a write of the editor held
// as a slow save is, "Save" and the done key of the keyboard write nothing
// more, "Cancel" and the way back wait for the end of the save with no
// question, and a save that fails is said in the dialog. Engineering of the
// presentation; no requirement of REQUIREMENTS.md is proven here. Every
// value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/level_dialog.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';

import '../../support/app_fixtures.dart';
import 'level_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: an editor whose writes of a number wait for [holdWrites]
/// while it is set, as a slow save does; [started] counts the writes asked.
class _SlowEditor extends FakeLevelEditor {
  Completer<void>? holdWrites;
  int started = 0;

  @override
  Future<void> editNumber(int levelId, ExactDecimal number) async {
    started++;
    final hold = holdWrites;
    if (hold != null) await hold.future;
    return super.editNumber(levelId, number);
  }
}

/// Opens the dialog of the level [level] (by default 1, an invented level
/// of months), types [typed] in it unless it is null, and holds the next
/// write.
Future<_SlowEditor> _openAndType(
  WidgetTester tester, {
  int level = 1,
  String? typed = '5',
}) async {
  final editor = _SlowEditor()
    ..all = fixtureLevels()
    ..partLimits = {8: fixturePartLimits()};
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: FixedApplicationData(
      units: FakeUnitsRepository()..cellTypes = fixtureCellTypes(),
      levelEditor: editor,
    ),
  );
  unawaited(SettingsRoutes.openLevels(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
  final change = find.descendant(
    of: find.byKey(ValueKey('level:$level')),
    matching: find.byKey(const Key('levelChange')),
  );
  await tester.ensureVisible(change);
  await tester.pumpAndSettle();
  await tester.tap(change);
  await tester.pumpAndSettle();
  if (typed != null) {
    await tester.enterText(find.byKey(const Key('levelNumber')), typed);
    await tester.pump();
  }
  editor.holdWrites = Completer<void>();
  return editor;
}

/// Ends the held write.
Future<void> _endSave(WidgetTester tester, _SlowEditor editor) async {
  editor.holdWrites!.complete();
  editor.holdWrites = null;
  await tester.pumpAndSettle();
}

bool _enabled(WidgetTester tester, Key key) =>
    tester.widget<ButtonStyleButton>(find.byKey(key)).onPressed != null;

void main() {
  testWidgets('(A) "Cancel" while the save runs: it is disabled, the dialog '
      'waits, and closes once the number is saved; one write only', (
    tester,
  ) async {
    final editor = await _openAndType(tester);
    expect(_enabled(tester, const Key('levelCancel')), isTrue);
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pump();
    expect(editor.started, 1);
    expect(_enabled(tester, const Key('levelSave')), isFalse);
    expect(_enabled(tester, const Key('levelCancel')), isFalse);
    await tester.tap(find.byKey(const Key('levelCancel')), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(LevelDialog), findsOneWidget);
    await _endSave(tester, editor);
    expect(find.byType(LevelDialog), findsNothing);
    expect(find.byType(LevelsScreen), findsOneWidget);
    expect(editor.calls, ['editNumber(1, 5)']);
  });

  testWidgets('(B) back, or a touch outside, while the save runs: no '
      'question, the dialog waits and closes once the number is saved', (
    tester,
  ) async {
    final editor = await _openAndType(tester);
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);
    expect(find.byType(LevelDialog), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    await tester.pump();
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);
    expect(find.byType(LevelDialog), findsOneWidget);
    await _endSave(tester, editor);
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);
    expect(find.byType(LevelDialog), findsNothing);
    expect(editor.calls, ['editNumber(1, 5)']);
  });

  testWidgets('(C) a save that fails after back was pressed is said in the '
      'dialog, which stays open; "Cancel" then works again', (tester) async {
    final editor = await _openAndType(tester);
    editor.writeFailure = StateError('fixture');
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);
    await _endSave(tester, editor);
    expect(find.byType(LevelDialog), findsOneWidget);
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);
    expect(
      tester
          .widget<NoticeBox>(find.byKey(const Key('levelDialogMessage')))
          .text,
      _en.commonWriteFailed,
    );
    expect(_enabled(tester, const Key('levelCancel')), isTrue);
    expect(_enabled(tester, const Key('levelSave')), isTrue);
    // The number that the diver typed is still in the field (review of the
    // correction of task H, fault X5).
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('levelNumber')))
          .controller!
          .text,
      '5',
    );
  });

  testWidgets('(D) the done key of the keyboard while the save runs writes '
      'nothing more, nor does "Save"', (tester) async {
    final editor = await _openAndType(tester);
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pump();
    expect(editor.started, 1);
    // The field still has the keyboard: its done key.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('levelNumber')))
          .focusNode!
          .hasFocus,
      isTrue,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(editor.started, 1);
    await tester.tap(find.byKey(const Key('levelSave')), warnIfMissed: false);
    await tester.pump();
    expect(editor.started, 1);
    await _endSave(tester, editor);
    expect(editor.calls, ['editNumber(1, 5)']);
    expect(find.byType(LevelDialog), findsNothing);
  });

  testWidgets('(E) back while the save of a number left as it was runs: the '
      'dialog waits, with no question, and closes once the number is saved', (
    tester,
  ) async {
    // The level 2 starts with the diver's number that applies; "Save"
    // without typing writes it again.
    final editor = await _openAndType(tester, level: 2, typed: null);
    await tester.tap(find.byKey(const Key('levelSave')));
    await tester.pump();
    expect(editor.started, 1);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(LevelDialog), findsOneWidget);
    expect(find.text(_en.levelsLeaveQuestion), findsNothing);
    await _endSave(tester, editor);
    expect(find.byType(LevelDialog), findsNothing);
    expect(find.byType(LevelsScreen), findsOneWidget);
    expect(editor.calls, ['editNumber(2, 8.5)']);
  });

  testWidgets('(F) while the save runs, "Save" says so in words in place of '
      'its label, and a screen reader reads it as a disabled button with '
      'that name; once the save has ended, it says "Save" again (decision '
      'D58 (c))', (tester) async {
    final semantics = tester.ensureSemantics();
    final editor = await _openAndType(tester);
    editor.writeFailure = StateError('fixture');
    final save = find.byKey(const Key('levelSave'));
    expect(
      find.descendant(of: save, matching: find.text(_en.levelsSave)),
      findsOneWidget,
    );
    await tester.tap(save);
    await tester.pump();
    expect(
      find.descendant(of: save, matching: find.text(_en.levelsSaving)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: save, matching: find.text(_en.levelsSave)),
      findsNothing,
    );
    expect(
      tester.getSemantics(save),
      isSemantics(
        label: _en.levelsSaving,
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    await _endSave(tester, editor);
    expect(
      find.descendant(of: save, matching: find.text(_en.levelsSave)),
      findsOneWidget,
    );
    expect(find.text(_en.levelsSaving), findsNothing);
    expect(
      tester.getSemantics(save),
      isSemantics(
        label: _en.levelsSave,
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('(G) the done key of the keyboard saves the number typed, as '
      '"Save" does (review of the correction of task H, fault X13)', (
    tester,
  ) async {
    final editor = await _openAndType(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(editor.started, 1);
    await _endSave(tester, editor);
    expect(editor.calls, ['editNumber(1, 5)']);
    expect(find.byType(LevelDialog), findsNothing);
  });
}
