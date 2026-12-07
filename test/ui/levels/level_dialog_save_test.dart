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

/// Opens the dialog of the level 1 (an invented level of months), types
/// "5" in it and holds the next write.
Future<_SlowEditor> _openAndType(WidgetTester tester) async {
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
    of: find.byKey(const ValueKey('level:1')),
    matching: find.byKey(const Key('levelChange')),
  );
  await tester.ensureVisible(change);
  await tester.pumpAndSettle();
  await tester.tap(change);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('levelNumber')), '5');
  await tester.pump();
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
}
