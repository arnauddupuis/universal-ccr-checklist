import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';

/// Finds the home screen, also when it is built off stage.
final Finder _home = find.byType(HomeScreen, skipOffstage: false);

/// Finds the disclaimer.
final Finder _disclaimer = find.byType(DisclaimerScreen);

/// Test fixture: a store whose first read waits until [release] is called.
class _SlowStore extends InMemorySettingsStore {
  final Completer<void> _gate = Completer<void>();

  void release() => _gate.complete();

  @override
  Future<bool?> readBool(SettingKey key) async {
    await _gate.future;
    return super.readBool(key);
  }
}

/// Test fixture: a store that reads but cannot write.
class _ReadOnlyStore extends InMemorySettingsStore {
  @override
  Future<void> writeBool(SettingKey key, bool value) async {
    throw StateError('fixture: cannot write');
  }
}

/// The disclaimer as REQUIREMENTS.md, line 11, describes it: its sentence,
/// its box and its button, under the name of the application.
void _expectDisclaimerShown() {
  expect(_disclaimer, findsOneWidget);
  expect(_home, findsNothing);
  // REQUIREMENTS.md, line 11: "The application does not replace the
  // manufacturer's procedures or proper rebreather training. It must say so
  // in a disclaimer."
  expect(find.text(requiredDisclaimerSentence), findsOneWidget);
  // "with a "do not show anymore" checkbox"
  expect(
    find.widgetWithText(CheckboxListTile, requiredDoNotShowLabel),
    findsOneWidget,
  );
  // "and an "Accept" button"
  expect(
    find.widgetWithText(FilledButton, requiredAcceptLabel),
    findsOneWidget,
  );
  // REQUIREMENTS.md, "Name": "the application is called "Universal CCR
  // Checklist"".
  expect(find.text('Universal CCR Checklist'), findsOneWidget);
}

void main() {
  group('REQUIREMENTS.md, line 11: "It is shown when the application starts, '
      'with a "do not show anymore" checkbox, and an "Accept" button blocks '
      'the application until it is accepted."', () {
    testWidgets('it is shown when the application starts', (tester) async {
      await startApp(tester, InMemorySettingsStore());
      _expectDisclaimerShown();
      final box = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(box.value, isFalse);
    });

    testWidgets('nothing but "Accept" opens the application', (tester) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);

      // The box, the text and the title do not open it.
      await tapDoNotShow(tester);
      await tester.tap(find.text(requiredDisclaimerSentence));
      await tester.tap(find.text(applicationName));
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
      // Nothing is kept before "Accept".
      expect(store.values, isEmpty);

      await tapAccept(tester);
      expect(_disclaimer, findsNothing);
      expect(_home, findsOneWidget);
    });

    testWidgets('"Accept" with the box unticked: the application opens, and '
        'the disclaimer is shown again at the next start', (tester) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(store.values[SettingKey.disclaimerDoNotShowAgain], isFalse);

      await startApp(tester, store);
      _expectDisclaimerShown();
    });

    testWidgets('"Accept" with the box ticked: the disclaimer is not shown at '
        'the next starts', (tester) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);
      await tapDoNotShow(tester);
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(store.values[SettingKey.disclaimerDoNotShowAgain], isTrue);

      for (var start = 0; start < 2; start++) {
        await startApp(tester, store);
        expect(_disclaimer, findsNothing);
        expect(_home, findsOneWidget);
      }
    });

    testWidgets('the box ticked then unticked counts as unticked', (
      tester,
    ) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);
      await tapDoNotShow(tester);
      await tapDoNotShow(tester);
      await tapAccept(tester);
      await startApp(tester, store);
      _expectDisclaimerShown();
    });

    testWidgets('the system back gesture does not dismiss it, and does not '
        'close the application', (tester) async {
      final platformCalls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          platformCalls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      // The application tells the platform nothing before it is running.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await startApp(tester, InMemorySettingsStore());

      // On Android the application tells the system that it handles back
      // itself, so the system does not close it (predictive back, rule
      // R8.15 of docs/step-5/research/uiux.md).
      final handlesBack = platformCalls.where(
        (call) => call.method == 'SystemNavigator.setFrameworkHandlesBack',
      );
      expect(handlesBack, isNotEmpty);
      expect(handlesBack.last.arguments, isTrue);

      final handled = await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(handled, isTrue);
      expect(
        platformCalls.map((call) => call.method),
        isNot(contains('SystemNavigator.pop')),
      );
      _expectDisclaimerShown();

      // Once accepted, the home screen gives back to the system.
      await tapAccept(tester);
      expect(handlesBack.last.arguments, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('a screen pushed before "Accept" shows the disclaimer too', (
      tester,
    ) async {
      await startApp(tester, InMemorySettingsStore());
      // By the application's own navigator, and by a route the platform
      // asks for.
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed(AppRoutes.home);
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
      await tester.binding.handlePushRoute(AppRoutes.home);
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
    });

    testWidgets('while the setting is read, nothing of the application is '
        'shown', (tester) async {
      final store = _SlowStore();
      await tester.pumpWidget(
        UniversalCcrChecklistApp(settings: store, log: RecordingLog()),
      );
      await tester.pump();
      expect(_home, findsNothing);
      expect(_disclaimer, findsNothing);
      expect(find.byType(Text), findsNothing);

      store.release();
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
    });

    testWidgets('a setting that cannot be read shows the disclaimer', (
      tester,
    ) async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowAgain: true,
      })..failing = true;
      final log = RecordingLog();
      await startApp(tester, store, log: log);
      _expectDisclaimerShown();
      expect(log.entries.single.message, contains('Could not read'));
    });

    testWidgets('a setting of another type shows the disclaimer', (
      tester,
    ) async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowAgain: 'fixture',
      });
      await startApp(tester, store);
      _expectDisclaimerShown();
    });

    testWidgets('a choice that cannot be kept still opens the application, '
        'and the disclaimer is shown at the next start', (tester) async {
      final store = _ReadOnlyStore();
      final log = RecordingLog();
      await startApp(tester, store, log: log);
      await tapDoNotShow(tester);
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(log.entries.single.message, contains('Could not keep'));

      await startApp(tester, store);
      _expectDisclaimerShown();
    });
  });
}
