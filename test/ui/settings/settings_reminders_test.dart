// The section "Cell age reminders" of the settings (lib/ui/settings,
// _RemindersSection; decision D78 (c), (d)) on the reminders played by the
// test (FakeCellReminders) and invented settings held in memory: the line of
// state in each status, the button "Allow notifications", the line after an
// ask that changed nothing, the row of the notification settings of Android
// and the line when they could not be opened, and what a screen reader
// hears. Every unit and name is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';
import 'package:universal_ccr_checklist/ui/units/units_parts.dart'
    show WideButton;

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart' show readLabels;
import '../../timers/support/timer_fixtures.dart' show quoteOf;
import '../run/parts/support/parts_fixtures.dart' show inApp;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURES: statuses of the reminders.
const ReminderStatus _waiting = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 2,
);
const ReminderStatus _noneWaiting = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 0,
);
const ReminderStatus _permitted = ReminderStatus(
  permission: ReminderPermission.permitted,
  waiting: 0,
);

/// Starts the application with [reminders] and opens the settings, on a
/// view tall enough for every section.
Future<void> _open(WidgetTester tester, FakeCellReminders reminders) async {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await startApp(tester, storeWithDisclaimerSkipped(), reminders: reminders);
  await tester.tap(find.byKey(const Key('openSettings')));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsScreen), findsOneWidget);
}

final Finder _state = find.byKey(const Key('remindersState'));
final Finder _allow = find.byKey(const Key('remindersAllow'));
final Finder _refused = find.byKey(const Key('remindersRefused'));
final Finder _row = find.byKey(const Key('remindersOpenSettings'));
final Finder _failed = find.byKey(const Key('remindersSettingsFailed'));

String? _stateText(WidgetTester tester) => _state.evaluate().isEmpty
    ? null
    : tester
          .widget<Text>(
            find.descendant(of: _state, matching: find.byType(Text)),
          )
          .data;

/// TEST FIXTURE: the status that a pass gives after a refusal, when it
/// differs from the one before (one reminder less waits).
const ReminderStatus _afterARefusal = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 1,
);

/// Inside an ask: a pass of the reminders ends and says "not permitted"
/// with a status that differs from the one before, so it is told (decision
/// D80 (e): only such a pass says that Android did not allow them).
Future<void> _aPassSaysNotPermitted(FakeCellReminders reminders) async {
  reminders.statusNotifier.value = _afterARefusal;
}

int _asks(FakeCellReminders reminders) =>
    reminders.calls.where((c) => c == 'askPermission').length;

void main() {
  group('the line of state and the button, in each status (decision '
      'D78 (c))', () {
    for (final (status, line, button, what) in [
      (ReminderStatus.unknown, null, false, 'not known yet: nothing'),
      (_permitted, _en.settingsRemindersAllowed, false, 'permitted'),
      (
        _waiting,
        _en.settingsRemindersNotAllowed,
        true,
        'not permitted, reminders waiting',
      ),
      (
        _noneWaiting,
        _en.settingsRemindersNotAllowed,
        true,
        'not permitted, no reminder waiting',
      ),
    ]) {
      testWidgets('$what: the line ${line ?? 'is not shown'}, the button '
          '${button ? 'shown' : 'not shown'}, the row of the settings of '
          'Android always; nothing asked when the screen opens', (
        tester,
      ) async {
        final reminders = FakeCellReminders(initial: status);
        await _open(tester, reminders);
        expect(_stateText(tester), line);
        expect(_allow, button ? findsOneWidget : findsNothing);
        expect(_refused, findsNothing);
        expect(_row, findsOneWidget);
        expect(find.text(_en.settingsRemindersOpenSettings), findsOneWidget);
        expect(_failed, findsNothing);
        expect(reminders.calls.where((c) => !c.startsWith('run ')), isEmpty);
      });
    }

    testWidgets('the line follows the status while the screen is shown', (
      tester,
    ) async {
      final reminders = FakeCellReminders(initial: _waiting);
      await _open(tester, reminders);
      expect(_stateText(tester), _en.settingsRemindersNotAllowed);
      reminders.statusNotifier.value = _permitted;
      await tester.pumpAndSettle();
      expect(_stateText(tester), _en.settingsRemindersAllowed);
      expect(_allow, findsNothing);
    });
  });

  group('"Allow notifications" (decisions D62 (d), D78 (c))', () {
    testWidgets('two touches ask once; the button is disabled and says that '
        'it runs until the call completes; once permitted, the line says '
        'so and the button goes', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      final answer = Completer<void>();
      reminders.onAskPermission = () async {
        await answer.future;
        reminders.statusNotifier.value = _permitted;
      };
      await _open(tester, reminders);
      await tester.tap(_allow);
      await tester.pump();
      expect(tester.widget<OutlinedButton>(_allow).onPressed, isNull);
      expect(
        find.descendant(
          of: _allow,
          matching: find.text(_en.settingsRemindersAsking),
        ),
        findsOneWidget,
      );
      await tester.tap(_allow, warnIfMissed: false);
      await tester.pump();
      expect(_asks(reminders), 1);
      answer.complete();
      await tester.pumpAndSettle();
      expect(_asks(reminders), 1);
      expect(_stateText(tester), _en.settingsRemindersAllowed);
      expect(_allow, findsNothing);
      expect(_refused, findsNothing);
    });

    testWidgets('after an ask that left the notifications not allowed: the '
        'line that says that Android did not allow them and that they are '
        'turned on in its settings, under the button, which stays', (
      tester,
    ) async {
      final reminders = FakeCellReminders(initial: _waiting);
      reminders.onAskPermission = () => _aPassSaysNotPermitted(reminders);
      await _open(tester, reminders);
      expect(_refused, findsNothing);
      await tester.tap(_allow);
      await tester.pumpAndSettle();
      expect(_asks(reminders), 1);
      expect(_stateText(tester), _en.settingsRemindersNotAllowed);
      expect(find.text(_en.settingsRemindersRefused), findsOneWidget);
      expect(_allow, findsOneWidget);
      expect(
        tester.getTopLeft(_refused).dy,
        greaterThan(tester.getTopLeft(_allow).dy),
      );
      // Allowed later in the settings of Android: the line goes.
      reminders.statusNotifier.value = _permitted;
      await tester.pumpAndSettle();
      expect(_refused, findsNothing);
    });
  });

  group('the row of the notification settings of Android (uiux R6.14; '
      'decisions D62 (d), D78 (c), (d))', () {
    testWidgets('a touch opens them; when the phone was asked, no line', (
      tester,
    ) async {
      final reminders = FakeCellReminders(initial: _permitted);
      await _open(tester, reminders);
      await tester.tap(_row);
      await tester.pumpAndSettle();
      expect(reminders.calls.last, 'openSystemSettings');
      expect(_failed, findsNothing);
      expect(_asks(reminders), 0);
    });

    testWidgets('when nothing opened, one line under the row says so and '
        'where they are found by hand; a later touch that opens them takes '
        'it away', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting)
        ..settingsOpen = false;
      await _open(tester, reminders);
      await tester.tap(_row);
      await tester.pumpAndSettle();
      expect(_failed, findsOneWidget);
      expect(
        tester.widget<NoticeBox>(_failed).text,
        _en.settingsRemindersSettingsFailed,
      );
      expect(
        tester.getTopLeft(_failed).dy,
        greaterThan(tester.getTopLeft(_row).dy),
      );
      reminders.settingsOpen = true;
      await tester.tap(_row);
      await tester.pumpAndSettle();
      expect(_failed, findsNothing);
      expect(
        reminders.calls.where((c) => c == 'openSystemSettings'),
        hasLength(2),
      );
    });
  });

  testWidgets('what a screen reader hears: after the heading, the paragraph, '
      'the line of state, the button, the line after a refusal, the row, and '
      'the line when nothing opened, each a node of its own, in that order '
      '(decisions D58 (a), D78 (c))', (tester) async {
    final handle = tester.ensureSemantics();
    final reminders = FakeCellReminders(initial: _waiting)
      ..settingsOpen = false;
    reminders.onAskPermission = () => _aPassSaysNotPermitted(reminders);
    await _open(tester, reminders);
    await tester.tap(_allow);
    await tester.pumpAndSettle();
    await tester.tap(_row);
    await tester.pumpAndSettle();
    for (final label in [
      _en.settingsRemindersHeader,
      _en.settingsRemindersText,
      _en.settingsRemindersNotAllowed,
      _en.settingsRemindersAllow,
      _en.settingsRemindersRefused,
      _en.settingsRemindersOpenSettings,
      _en.settingsRemindersSettingsFailed,
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    final labels = readLabels(tester, find.byType(SettingsScreen));
    final heading = labels.indexOf(_en.settingsRemindersHeader);
    expect(heading, greaterThanOrEqualTo(0));
    expect(labels.sublist(heading), [
      _en.settingsRemindersHeader,
      _en.settingsRemindersText,
      _en.settingsRemindersNotAllowed,
      _en.settingsRemindersAllow,
      _en.settingsRemindersRefused,
      _en.settingsRemindersOpenSettings,
      _en.settingsRemindersSettingsFailed,
    ]);
    handle.dispose();
  });

  group('decision D80 (e): "Android did not allow" only after a refusal', () {
    testWidgets('a request that failed (no pass ran, nothing told): no line '
        'that Android did not allow them; the line of state and the button '
        'stay', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      // The request fails before Android: the wiring logs it and runs no
      // pass, so the status tells no one.
      await _open(tester, reminders);
      await tester.tap(_allow);
      await tester.pumpAndSettle();
      expect(_asks(reminders), 1);
      expect(_refused, findsNothing);
      expect(find.text(_en.settingsRemindersRefused), findsNothing);
      expect(_stateText(tester), _en.settingsRemindersNotAllowed);
      expect(_allow, findsOneWidget);
    });

    testWidgets('while Android\'s dialog is up for a second ask, the line '
        'that was shown stays, and nothing under it moves', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      reminders.onAskPermission = () => _aPassSaysNotPermitted(reminders);
      await _open(tester, reminders);
      await tester.tap(_allow);
      await tester.pumpAndSettle();
      expect(_refused, findsOneWidget);
      final line = tester.getRect(_refused);
      final row = tester.getRect(_row);
      final answer = Completer<void>();
      reminders.onAskPermission = () => answer.future;
      await tester.tap(_allow);
      await tester.pump();
      expect(
        find.descendant(
          of: _allow,
          matching: find.text(_en.settingsRemindersAsking),
        ),
        findsOneWidget,
      );
      expect(_refused, findsOneWidget);
      expect(tester.getRect(_refused), line);
      expect(tester.getRect(_row), row);
      answer.complete();
      await tester.pumpAndSettle();
      expect(_refused, findsOneWidget, reason: 'nothing new was told');
      expect(tester.getRect(_row), row);
    });
  });

  // CHK-19, REQUIREMENTS.md line 179.
  final chk19 = quoteOf(
    'L179: "The warning is shown on the home screen, during the checklist and '
    'as a notification."',
  );
  test('decision D80 (d), CHK-19, "$chk19": in the five languages, the '
      'paragraph of the settings takes the words of the notice of a unit, '
      '"can notify ... if the phone allows its notifications", and that '
      'without them the warnings stay on the home screen and in the '
      'checklist; it keeps that they are turned on or off in the settings of '
      'Android', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final texts = lookupAppLocalizations(locale);
      final notice = texts.reminderPermissionText;
      final paragraph = texts.settingsRemindersText;
      final first = notice.substring(0, notice.indexOf(';')).trim();
      final last = notice.substring(notice.lastIndexOf(';') + 1).trim();
      expect(paragraph, startsWith(first), reason: '$locale');
      expect(paragraph, endsWith(last), reason: '$locale');
      expect(paragraph, contains('Android'), reason: '$locale');
    }
    expect(_en.settingsRemindersText, contains('can notify you'));
    expect(
      _en.settingsRemindersText,
      contains('on the home screen and in the checklist'),
    );
    expect(_en.settingsRemindersText, isNot(contains('sends')));
  });

  testWidgets('decision D80 (d): the settings show that paragraph', (
    tester,
  ) async {
    await _open(tester, FakeCellReminders(initial: _waiting));
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('remindersText')),
              matching: find.byType(Text),
            ),
          )
          .data,
      _en.settingsRemindersText,
    );
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('decision D80 (f), text at ${(scale * 100).round()}%: the '
        'outline of "Allow notifications" grows with its text, as the wide '
        'buttons of the other screens (WideButton): the same height, the '
        'whole width of the content, and room above and under its '
        'text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, FakeCellReminders(initial: _waiting));
      // The drawn outline: the Material of the button, inside the margin
      // that Material adds around a small button to make a touch target.
      Rect outline(Finder button) => tester.getRect(
        find.descendant(of: button, matching: find.byType(Material)).first,
      );
      final button = outline(_allow);
      final text = tester.getRect(
        find.descendant(of: _allow, matching: find.byType(Text)),
      );
      expect(button.height, greaterThanOrEqualTo(48));
      expect(button.height - text.height, greaterThanOrEqualTo(8));
      expect(button.left, 16);
      expect(button.right, tester.view.physicalSize.width - 16);
      // A wide button of the other screens, with the same words, in the
      // same theme and at the same size of text.
      await tester.pumpWidget(
        inApp(
          WideButton(
            key: const Key('wide'),
            label: _en.settingsRemindersAllow,
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final wide = outline(
        find.descendant(
          of: find.byKey(const Key('wide')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(button.height, wide.height);
    });
  }

  testWidgets('decision D80 (g), round-k7-review.md "Should" 1: the diver '
      'leaves the settings while the notification settings of Android open: '
      'nothing is raised when they answer', (tester) async {
    final reminders = _HeldSettings(initial: _waiting);
    await _open(tester, reminders);
    await tester.tap(_row);
    await tester.pump();
    expect(reminders.calls.last, 'openSystemSettings');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsNothing);
    reminders.answer.complete(false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

/// Reminders whose opening of the settings of Android answers only when the
/// test says so ([answer]).
class _HeldSettings extends FakeCellReminders {
  _HeldSettings({super.initial});

  /// What [openSystemSettings] answers, completed by the test.
  final Completer<bool> answer = Completer<bool>();

  @override
  Future<bool> openSystemSettings() {
    calls.add('openSystemSettings');
    return answer.future;
  }
}
