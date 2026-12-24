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

// The runner of the reminders of the age of the cells, below MaterialApp
// (lib/ui/common/cell_reminders_runner.dart; decisions D40 (l), D43 (ac),
// D45 (c), D59 (c)), with a fake of the interface of the frame: when it
// asks for a pass, and in which language. The reminders themselves are
// test/startup/cell_reminders_wiring_test.dart. The application is the one
// of the widget tests (test/support/app_fixtures.dart): invented data, a
// store in memory. Every value is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shell_choices.dart';
import 'package:universal_ccr_checklist/data/settings/shell_settings.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders_runner.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_gate.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';

import '../../support/app_fixtures.dart';

/// Test fixture: a store whose reads of a text wait until [answer].
class _HeldTextStore extends InMemorySettingsStore {
  _HeldTextStore([super.initial]);

  final Completer<void> _gate = Completer<void>();

  void answer() => _gate.complete();

  @override
  Future<String?> readString(SettingKey key) async {
    await _gate.future;
    return super.readString(key);
  }
}

/// Starts the application of the widget tests on [store] with [reminders].
Future<void> _start(
  WidgetTester tester,
  SettingsStore store,
  CellReminders reminders, {
  Duration settingsReadTimeLimit = defaultReadLimit,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UniversalCcrChecklistApp(
      settings: store,
      data: FixedApplicationData(),
      log: RecordingLog(),
      reminders: reminders,
      settingsReadTimeLimit: settingsReadTimeLimit,
    ),
  );
}

/// Test fixture: the time limit of a read of the settings in these tests.
const Duration defaultReadLimit = Duration(seconds: 2);

ShellSettings _shell(WidgetTester tester) =>
    tester.element(find.byType(DisclaimerGate)).read<ShellSettings>();

void main() {
  testWidgets('one pass once the settings are loaded, in the language shown, '
      'and none before: the language kept is known only then', (tester) async {
    final reminders = FakeCellReminders();
    final store = _HeldTextStore({SettingKey.language: 'fr'});
    await _start(tester, store, reminders);
    await tester.pump(defaultReadLimit ~/ 2);
    expect(reminders.runs, isEmpty);
    store.answer();
    await tester.pumpAndSettle();
    // The language kept, never the phone's first.
    expect(reminders.runs, ['fr']);
  });

  testWidgets('a read of the settings that reaches its time limit: one pass, '
      'in the language of the phone, at the limit and not before', (
    tester,
  ) async {
    final reminders = FakeCellReminders();
    await _start(tester, _HeldTextStore(), reminders);
    await tester.pump(defaultReadLimit - const Duration(milliseconds: 1));
    expect(reminders.runs, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en']);
  });

  testWidgets('a pass again when the language chosen changes, in the new '
      'language; none when the same language is chosen again', (tester) async {
    final reminders = FakeCellReminders();
    await _start(tester, storeWithDisclaimerSkipped(), reminders);
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en']);
    unawaited(_shell(tester).chooseLanguage(LanguageChoice.german));
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en', 'de']);
    unawaited(_shell(tester).chooseLanguage(LanguageChoice.german));
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en', 'de']);
  });

  testWidgets('a pass again when the phone changes its language while the '
      'setting follows the phone', (tester) async {
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final reminders = FakeCellReminders();
    await _start(tester, storeWithDisclaimerSkipped(), reminders);
    await tester.pumpAndSettle();
    tester.platformDispatcher.localesTestValue = const [Locale('pl')];
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en', 'pl']);
  });

  testWidgets('no pass on a change of theme: it is not a change of the '
      'language', (tester) async {
    final reminders = FakeCellReminders();
    await _start(tester, storeWithDisclaimerSkipped(), reminders);
    await tester.pumpAndSettle();
    unawaited(_shell(tester).chooseTheme(ThemeChoice.dark));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.byType(DisclaimerGate))).brightness,
      Brightness.dark,
    );
    unawaited(_shell(tester).dismissTranslationNotice());
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en']);
  });

  testWidgets('a pass again on each return to the foreground, in the language '
      'shown', (tester) async {
    final reminders = FakeCellReminders();
    await _start(
      tester,
      InMemorySettingsStore({
        ...storeWithDisclaimerSkipped().values,
        SettingKey.language: 'es',
      }),
      reminders,
    );
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    expect(reminders.runs, ['es']);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(reminders.runs, ['es', 'es']);
  });

  testWidgets('no pass on a return to the foreground before the settings are '
      'loaded', (tester) async {
    final reminders = FakeCellReminders();
    final store = _HeldTextStore();
    await _start(tester, store, reminders);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(reminders.runs, isEmpty);
    store.answer();
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en']);
  });

  testWidgets('the runner is above the gate of the disclaimer: the first pass '
      'runs while the disclaimer is shown, before "Accept" (decision D59 '
      '(c)), and asks nothing of the diver', (tester) async {
    final reminders = FakeCellReminders();
    await _start(tester, InMemorySettingsStore(), reminders);
    await tester.pumpAndSettle();
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    expect(reminders.runs, ['en']);
    expect(
      find.ancestor(
        of: find.byType(DisclaimerGate),
        matching: find.byType(CellRemindersRunner),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(DisclaimerGate),
        matching: find.byType(CellRemindersRunner),
      ),
      findsNothing,
    );
  });

  testWidgets('a runner built again (a new start of the application) runs '
      'its own first pass, once', (tester) async {
    final reminders = FakeCellReminders();
    await _start(tester, storeWithDisclaimerSkipped(), reminders);
    await tester.pumpAndSettle();
    await _start(tester, storeWithDisclaimerSkipped(), reminders);
    await tester.pumpAndSettle();
    expect(reminders.runs, ['en', 'en']);
  });

  testWidgets('without reminders given, the application provides '
      'NoCellReminders, which does nothing (decision D59 (b))', (tester) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    final reminders = tester
        .element(find.byType(DisclaimerGate))
        .read<CellReminders>();
    expect(reminders, isA<NoCellReminders>());
    expect(reminders.status.value, ReminderStatus.unknown);
    var told = 0;
    void listener() => told++;
    reminders.status.addListener(listener);
    await reminders.run(const Locale('en'));
    await reminders.askPermission();
    // Nothing opens the settings of the phone: it says so (D78 (d)).
    expect(await reminders.openSystemSettings(), isFalse);
    reminders.status.removeListener(listener);
    expect(told, 0);
    expect(reminders.status.value, ReminderStatus.unknown);
    expect(await reminders.unitsTouched.toList(), isEmpty);
  });

  testWidgets('startApp gives the screens the reminders it is given: the '
      'fixture that the tests of the screens use (FakeCellReminders)', (
    tester,
  ) async {
    final reminders = FakeCellReminders(
      initial: const ReminderStatus(
        permission: ReminderPermission.notPermitted,
        waiting: 1,
      ),
    );
    reminders.onAskPermission = () async =>
        reminders.statusNotifier.value = const ReminderStatus(
          permission: ReminderPermission.permitted,
          waiting: 0,
        );
    await startApp(tester, storeWithDisclaimerSkipped(), reminders: reminders);
    final given = tester
        .element(find.byType(DisclaimerGate))
        .read<CellReminders>();
    expect(given, same(reminders));
    expect(given.status.value.wantsPermission, isTrue);
    final touched = <int>[];
    final subscription = given.unitsTouched.listen(touched.add);
    reminders.touch(3);
    await tester.pump();
    await given.askPermission();
    await given.openSystemSettings();
    expect(given.status.value.permission, ReminderPermission.permitted);
    expect(reminders.calls, ['run en', 'askPermission', 'openSystemSettings']);
    expect(touched, [3]);
    // Not awaited: the cancel of a broadcast subscription does not end
    // inside the fake time of a widget test.
    unawaited(subscription.cancel());
  });

  test('the status: it wants the permission only when notifications are not '
      'permitted and reminders wait for them', () {
    const waiting = ReminderStatus(
      permission: ReminderPermission.notPermitted,
      waiting: 2,
    );
    expect(waiting.wantsPermission, isTrue);
    expect(
      const ReminderStatus(
        permission: ReminderPermission.notPermitted,
        waiting: 0,
      ).wantsPermission,
      isFalse,
    );
    expect(
      const ReminderStatus(
        permission: ReminderPermission.permitted,
        waiting: 0,
      ).wantsPermission,
      isFalse,
    );
    expect(ReminderStatus.unknown.wantsPermission, isFalse);
    expect(
      waiting,
      const ReminderStatus(
        permission: ReminderPermission.notPermitted,
        waiting: 2,
      ),
    );
    expect(
      waiting.hashCode,
      const ReminderStatus(
        permission: ReminderPermission.notPermitted,
        waiting: 2,
      ).hashCode,
    );
    expect(waiting, isNot(ReminderStatus.unknown));
    expect(waiting.toString(), 'ReminderStatus(notPermitted, waiting 2)');
  });
}
