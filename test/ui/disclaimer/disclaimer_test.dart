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

import 'dart:async';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_view_model.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/disclaimer_text.dart';
import '../screen_cases/all_cases.dart' show smallPhoneAt;

/// Finds the home screen on stage, where the diver could see it.
final Finder _home = find.byType(HomeScreen);

/// Finds the disclaimer.
final Finder _disclaimer = find.byType(DisclaimerScreen);

/// Test fixture: a store whose reads wait until [answer] is called.
class _SlowStore extends InMemorySettingsStore {
  _SlowStore([super.initial]);

  final Completer<void> _gate = Completer<void>();

  void answer() => _gate.complete();

  @override
  Future<int?> readInt(SettingKey key) async {
    await _gate.future;
    return super.readInt(key);
  }
}

/// Test fixture: a store that reads but cannot write.
class _ReadOnlyStore extends InMemorySettingsStore {
  @override
  Future<void> writeInt(SettingKey key, int value) async {
    throw StateError('fixture: cannot write');
  }

  @override
  Future<void> remove(SettingKey key) async {
    throw StateError('fixture: cannot write');
  }
}

/// Requirements INT-06, INT-07, INT-09, INT-10 and INT-11.
/// The disclaimer as REQUIREMENTS.md, line 11, describes it: its sentence,
/// its box and its button, under the name of the application, with nothing
/// of the application on stage.
void _expectDisclaimerShown() {
  expect(_disclaimer, findsOneWidget);
  expect(_home, findsNothing);
  // REQUIREMENTS.md, line 11: "The application does not replace the
  // manufacturer's procedures or proper rebreather training. It must say so
  // in a disclaimer." The text shown is the whole text of TX1 of the sheet,
  // which begins with that sentence.
  expect(find.text(disclaimerTextOfTx1()), findsOneWidget);
  expect(disclaimerTextOfTx1(), startsWith(requiredDisclaimerSentence));
  // "with a "Do not show anymore" checkbox"
  expect(
    find.widgetWithText(CheckboxListTile, requiredDoNotShowLabel),
    findsOneWidget,
  );
  // "and an "Accept" button"
  expect(
    find.widgetWithText(FilledButton, requiredAcceptLabel),
    findsOneWidget,
  );
  // PLAT-24. REQUIREMENTS.md, "Name": "the application is called "Universal CCR
  // Checklist"".
  expect(find.text('Universal CCR Checklist'), findsOneWidget);
}

/// The navigator of the application, also while it is hidden.
NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator, skipOffstage: false));

/// Records the calls the application makes to the platform channel (back,
/// leaving the application), and stands for the platform.
List<MethodCall> _recordPlatformCalls(WidgetTester tester) {
  final calls = <MethodCall>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      calls.add(call);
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
  return calls;
}

/// Sends the running application to the background and back, with the
/// states that Flutter reports between `resumed` and `paused`.
///
/// Six hours pass on the clock of the test while it is away: timers and
/// package:clock see them, `DateTime.now()` does not. The disclaimer keeps no
/// clock today; code that counted the time away with `DateTime.now()` would
/// need its own test.
Future<void> _toTheBackgroundAndBack(WidgetTester tester) async {
  for (final state in <AppLifecycleState>[
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
  await tester.pump(const Duration(hours: 6));
  for (final state in <AppLifecycleState>[
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Test fixture: texts of the pushed routes. Never shown to a diver.
const String _pageText = 'fixture: a page pushed directly';
const String _dialogText = 'fixture: a dialog';
const String _buttonText = 'fixture: a button';

/// Checks that [text] is in the tree, under the hidden navigator, and that
/// nothing of it reaches the diver: not on stage, no node for a screen
/// reader, not hit by a touch where it lies.
void _expectHidden(WidgetTester tester, String text) {
  expect(find.text(text, skipOffstage: false), findsOneWidget);
  expect(find.text(text), findsNothing);
  // Searched in the semantics tree itself, which a screen reader reads.
  expect(find.semantics.byLabel(text), findsNothing);
  final where = tester.getCenter(find.text(text, skipOffstage: false));
  final hits = tester.hitTestOnBinding(where).path.map((entry) => entry.target);
  final hidden = tester.renderObject(find.text(text, skipOffstage: false));
  expect(hits, isNot(contains(hidden)));
}

/// Presses Tab until the keyboard focus is inside a widget of type [T], at
/// most [presses] times; returns whether it got there.
Future<bool> _tabTo<T extends Widget>(
  WidgetTester tester, {
  int presses = 10,
}) async {
  bool focused() =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<T>() !=
      null;
  for (var press = 0; press < presses && !focused(); press++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  return focused();
}

/// Pushes a page with one button on the navigator of the application.
Future<void> _pushPageWithButton(WidgetTester tester) async {
  unawaited(
    _navigator(tester).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () {}, child: const Text(_buttonText)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('REQUIREMENTS.md, line 11: "It is shown when the application starts, '
      'with a "Do not show anymore" checkbox, and an "Accept" button blocks '
      'the application until it is accepted."', () {
    testWidgets('it is shown when the application starts', (tester) async {
      await startApp(tester, InMemorySettingsStore());
      _expectDisclaimerShown();
      final box = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(box.value, isFalse);
    });

    // INT-12. REQUIREMENTS.md, line 11: "It remains on until the diver clicks
    // on "Accept"."
    testWidgets('nothing but "Accept" opens the application', (tester) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);

      // The box, the text and the title do not open it.
      await tapDoNotShow(tester);
      await tester.tap(find.text(disclaimerTextOfTx1()));
      await tester.tap(find.text(applicationName));
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
      // Nothing is kept before "Accept".
      expect(store.values, isEmpty);

      await tapAccept(tester);
      expect(_disclaimer, findsNothing);
      expect(_home, findsOneWidget);
    });

    // INT-13. REQUIREMENTS.md, line 11: "It is not shown again when the
    // application loses focus and comes back from the background, even hours
    // later."
    //
    // This proves the sentence for an application that is still running when
    // it comes back. When Android has stopped it in the background, coming
    // back is a new start, and the disclaimer is shown again if the box was
    // not ticked: Arnaud's answer to U13 of
    // docs/step-7/questions-for-arnaud.md, "a" ("That is fine: a restart is
    // a start."), 2026-12-05.
    testWidgets('after "Accept" it is not shown again when the application '
        'comes back from the background, hours later, still running', (
      tester,
    ) async {
      // The box is left unticked: only this run of the application knows
      // that the disclaimer was accepted.
      await startApp(tester, InMemorySettingsStore());
      await tapAccept(tester);
      expect(_home, findsOneWidget);

      await _toTheBackgroundAndBack(tester);

      expect(_disclaimer, findsNothing);
      expect(_home, findsOneWidget);
    });

    // INT-12, the same sentence, for a diver who leaves the application
    // before "Accept" and comes back: the disclaimer is still there.
    testWidgets('before "Accept" it is still shown when the application '
        'comes back from the background, still running', (tester) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);
      await tapDoNotShow(tester);

      await _toTheBackgroundAndBack(tester);

      _expectDisclaimerShown();
      expect(store.values, isEmpty);
    });

    // INT-16. REQUIREMENTS.md, line 11: "When Android has stopped the
    // application, or has closed only its screen, the application starts
    // again from its first screen when the diver comes back: the disclaimer
    // is then shown again if "Do not show anymore" was not ticked." This
    // test proves the part of the application: a new start with the box
    // unticked shows the disclaimer again. That Android starts the
    // application again from its first screen in both cases was seen on a
    // device (docs/step-7/m0-device-run.md, steps 7 and 9).
    testWidgets('"Accept" with the box unticked: the application opens, '
        'nothing is kept, and the disclaimer is shown again at the next '
        'start', (tester) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(store.values, isEmpty);

      await startApp(tester, store);
      _expectDisclaimerShown();
    });

    testWidgets('"Accept" with the box ticked: the version of the text is '
        'kept, and the disclaimer is not shown at the next starts', (
      tester,
    ) async {
      final store = InMemorySettingsStore();
      await startApp(tester, store);
      await tapDoNotShow(tester);
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(store.values, {
        SettingKey.disclaimerDoNotShowForVersion: disclaimerTextVersion,
      });

      for (var start = 0; start < 2; start++) {
        await startApp(tester, store);
        expect(_disclaimer, findsNothing);
        expect(_home, findsOneWidget);
      }
    });

    testWidgets('"Accept" with the box unticked forgets an earlier choice '
        'made for another text', (tester) async {
      // Test fixture: a version that is not the present one.
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowForVersion: disclaimerTextVersion + 1,
      });
      await startApp(tester, store);
      _expectDisclaimerShown();
      await tapAccept(tester);
      expect(store.values, isEmpty);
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

    // Present behaviour, not decided: what back does on the disclaimer is
    // question U7 of docs/step-7/questions-for-arnaud.md. The gate does not
    // handle it, so it goes to the platform as at the root of the
    // application.
    testWidgets('present behaviour, not decided (U7): back on the disclaimer '
        'leaves the application, and the disclaimer is shown again at the '
        'next start', (tester) async {
      final platformCalls = _recordPlatformCalls(tester);
      final store = InMemorySettingsStore();
      await startApp(tester, store);

      // On Android the application tells the system that it does not handle
      // back itself (predictive back, rule R8.15 of
      // docs/step-5/research/uiux.md).
      final handlesBack = platformCalls.where(
        (call) => call.method == 'SystemNavigator.setFrameworkHandlesBack',
      );
      expect(handlesBack, isNotEmpty);
      expect(handlesBack.last.arguments, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        platformCalls.map((call) => call.method),
        contains('SystemNavigator.pop'),
      );
      // The platform of the test does not close anything: nothing of the
      // application was reached on the way.
      _expectDisclaimerShown();
      expect(store.values, isEmpty);

      await startApp(tester, store);
      _expectDisclaimerShown();
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('present behaviour, not decided (U7): with a route pushed '
        'under the disclaimer, back pops that hidden route and shows '
        'nothing', (tester) async {
      final platformCalls = _recordPlatformCalls(tester);
      await startApp(tester, InMemorySettingsStore());
      unawaited(
        _navigator(tester).push(
          MaterialPageRoute<void>(
            builder: (context) => const Scaffold(body: Text(_pageText)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        platformCalls.map((call) => call.method),
        isNot(contains('SystemNavigator.pop')),
      );
      expect(find.text(_pageText, skipOffstage: false), findsNothing);
      _expectDisclaimerShown();

      await tapAccept(tester);
      expect(_home, findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('a route pushed directly, a named route and a dialog pushed '
        'before "Accept" stay hidden, and are shown after "Accept"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await startApp(tester, InMemorySettingsStore());
      var taps = 0;
      final field = FocusNode();
      addTearDown(field.dispose);
      final navigator = _navigator(tester);

      // Directly, as a plain MaterialPageRoute, with a field that asks for
      // the keyboard focus and a button.
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  const Text(_pageText),
                  TextField(focusNode: field, autofocus: true),
                  TextButton(
                    onPressed: () => taps++,
                    child: const Text(_buttonText),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      _expectHidden(tester, _pageText);
      _expectHidden(tester, _buttonText);
      await tester.tapAt(
        tester.getCenter(find.text(_buttonText, skipOffstage: false)),
      );
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(field.hasFocus, isFalse);
      _expectDisclaimerShown();

      // By name, by the application's navigator and by the platform.
      unawaited(navigator.pushNamed(AppRoutes.home));
      await tester.binding.handlePushRoute(AppRoutes.home);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen, skipOffstage: false), findsWidgets);
      _expectDisclaimerShown();

      // A dialog, as showDialog, showModalBottomSheet and showDatePicker
      // push one.
      unawaited(
        showDialog<void>(
          context: navigator.context,
          builder: (context) => const AlertDialog(content: Text(_dialogText)),
        ),
      );
      await tester.pumpAndSettle();
      _expectHidden(tester, _dialogText);
      _expectDisclaimerShown();

      // A snack bar asked for by a hidden screen does not show on the
      // disclaimer either.
      ScaffoldMessenger.of(
        tester.element(find.byType(HomeScreen, skipOffstage: false).first),
      ).showSnackBar(const SnackBar(content: Text('fixture: a snack bar')));
      await tester.pumpAndSettle();
      // Built on every hidden screen, and on none of the disclaimer.
      expect(
        find.text('fixture: a snack bar', skipOffstage: false),
        findsWidgets,
      );
      expect(find.text('fixture: a snack bar'), findsNothing);
      _expectDisclaimerShown();

      // After "Accept", each is shown, the last pushed on top.
      await tapAccept(tester);
      expect(_disclaimer, findsNothing);
      expect(find.text(_dialogText), findsOneWidget);
      expect(find.semantics.byLabel(_dialogText), findsOne);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(_home, findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(_home, findsOneWidget);
      navigator.pop();
      await tester.pumpAndSettle();
      expect(find.text(_pageText), findsOneWidget);
      await tester.tap(find.text(_buttonText));
      expect(taps, 1);
      semantics.dispose();
    });

    testWidgets('the keyboard reaches "Accept" on the disclaimer, and the '
        'screens of the application once it is accepted', (tester) async {
      await startApp(tester, InMemorySettingsStore());
      expect(await _tabTo<FilledButton>(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_disclaimer, findsNothing);
      expect(_home, findsOneWidget);

      await _pushPageWithButton(tester);
      expect(await _tabTo<TextButton>(tester), isTrue);
    });

    testWidgets('the keyboard reaches the screens of the application when '
        'the disclaimer is skipped at start', (tester) async {
      await startApp(tester, storeWithDisclaimerSkipped());
      await _pushPageWithButton(tester);
      expect(await _tabTo<TextButton>(tester), isTrue);
    });

    testWidgets('while the setting is read, nothing of the application is '
        'shown', (tester) async {
      final store = _SlowStore();
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: store,
          data: FixedApplicationData(),
          log: RecordingLog(),
        ),
      );
      await tester.pump();
      expect(_home, findsNothing);
      expect(_disclaimer, findsNothing);
      expect(find.byType(Text), findsNothing);

      store.answer();
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
    });

    testWidgets('a read that does not answer within the time limit shows the '
        'disclaimer, with a warning in the log, and its late answer changes '
        'nothing', (tester) async {
      // Test fixture: a time limit, and a store that holds the choice for
      // the present text but answers late.
      const limit = Duration(seconds: 1);
      final store = _SlowStore({
        SettingKey.disclaimerDoNotShowForVersion: disclaimerTextVersion,
      });
      final log = RecordingLog();
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: store,
          data: FixedApplicationData(),
          log: log,
          settingsReadTimeLimit: limit,
        ),
      );
      await tester.pump(limit - const Duration(milliseconds: 1));
      expect(find.byType(Text), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.message, contains('time limit'));

      store.answer();
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
    });

    testWidgets('without a time limit given, the default one applies', (
      tester,
    ) async {
      final store = _SlowStore();
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: store,
          data: FixedApplicationData(),
          log: RecordingLog(),
        ),
      );
      await tester.pump(defaultSettingsReadTimeLimit);
      await tester.pumpAndSettle();
      _expectDisclaimerShown();
      store.answer();
    });

    testWidgets('the application closed while the setting is read reports '
        'no error', (tester) async {
      final store = _SlowStore();
      await tester.pumpWidget(
        UniversalCcrChecklistApp(
          settings: store,
          data: FixedApplicationData(),
          log: RecordingLog(),
        ),
      );
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      store.answer();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('a setting that cannot be read shows the disclaimer', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped()..failing = true;
      final log = RecordingLog();
      await startApp(tester, store, log: log);
      _expectDisclaimerShown();
      // The theme, the language and the dismissed notice on translations
      // are read at start too, from the same failing store, and each
      // failure is a warning of its own: four warnings, no more.
      expect(log.entries, hasLength(4));
      expect(
        log.entries.map((entry) => entry.level),
        everyElement(LogLevel.warning),
      );
      expect(
        log.entries
            .where((entry) => entry.message.contains('disclaimer'))
            .single
            .message,
        contains('Could not read'),
      );
      final others = log.entries.where(
        (entry) => !entry.message.contains('disclaimer'),
      );
      expect(
        others.map((entry) => entry.message),
        everyElement(contains('Could not read a setting')),
      );
      // The three reads run at the same time: their order is not held.
      expect(
        others.map(
          (entry) => entry.fields.map((field) => field.toString()).join(' '),
        ),
        unorderedEquals([
          'setting=themeMode',
          'setting=language',
          'setting=translationNoticeDismissed',
        ]),
      );
    });

    testWidgets('a setting of another type shows the disclaimer', (
      tester,
    ) async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowForVersion: 'fixture',
      });
      await startApp(tester, store);
      _expectDisclaimerShown();
    });

    // INT-15. REQUIREMENTS.md, line 11: "When the text of the disclaimer
    // changes, it is shown again, also to a diver who ticked "Do not show
    // anymore"." Decision D10; Arnaud's answer to U9 of
    // docs/step-7/questions-for-arnaud.md: "Yes, if the disclaimer changes it
    // should be shown again."
    testWidgets('a choice kept for another text shows the disclaimer '
        '(U9)', (tester) async {
      for (final version in [
        disclaimerTextVersion - 1,
        disclaimerTextVersion + 1,
      ]) {
        await startApp(
          tester,
          InMemorySettingsStore({
            SettingKey.disclaimerDoNotShowForVersion: version,
          }),
        );
        _expectDisclaimerShown();
      }
    });

    testWidgets('a plain "Do not show anymore" kept by the older code shows '
        'the disclaimer', (tester) async {
      await startApp(
        tester,
        InMemorySettingsStore({
          SettingKey.legacyDisclaimerDoNotShowAgain: true,
        }),
      );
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

  group('the text of the disclaimer is the text of TX1 of '
      'docs/content/app-texts.md (decision D115 (c) (4))', () {
    // INT-06 and INT-07. REQUIREMENTS.md, line 11: "The application does not
    // replace the manufacturer's procedures or proper rebreather training. It
    // must say so in a disclaimer. I validate a proposal for its text." The
    // proposal is TX1, its four statements kept by Arnaud (Q1 of the sheet:
    // "Keep all of them. I think it's enough."); it is still a draft.
    test('the English text is the text of TX1, character for character, and '
        'begins with the sentence of line 11', () {
      final english = lookupAppLocalizations(const Locale('en'));
      expect(english.disclaimerText, disclaimerTextOfTx1());
      expect(english.disclaimerText, startsWith(requiredDisclaimerSentence));
      // The one sentence of version 1 was not the whole text of TX1.
      expect(disclaimerTextOfTx1(), isNot(requiredDisclaimerSentence));
    });

    // Decision D10; Arnaud's answer to U9 of
    // docs/step-7/questions-for-arnaud.md: "Yes, if the disclaimer changes it
    // should be shown again."
    testWidgets('a diver who ticked "Do not show anymore" on the old text, '
        'the one sentence, sees the new text once at the next start, and not '
        'again once he accepts it with the box ticked', (tester) async {
      expect(disclaimerTextVersion, isNot(_versionOfTheOneSentenceText));
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowForVersion: _versionOfTheOneSentenceText,
      });

      await startApp(tester, store);
      _expectDisclaimerShown();
      expect(find.text(requiredDisclaimerSentence), findsNothing);
      // The box starts unticked: the old choice does not tick it.
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
      await tapDoNotShow(tester);
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(store.values, {
        SettingKey.disclaimerDoNotShowForVersion: disclaimerTextVersion,
      });

      for (var start = 0; start < 2; start++) {
        await startApp(tester, store);
        expect(_disclaimer, findsNothing);
        expect(_home, findsOneWidget);
      }
    });

    testWidgets('a diver who ticked the box on the old text and accepts the '
        'new one without ticking it sees it again at the next start', (
      tester,
    ) async {
      final store = InMemorySettingsStore({
        SettingKey.disclaimerDoNotShowForVersion: _versionOfTheOneSentenceText,
      });
      await startApp(tester, store);
      _expectDisclaimerShown();
      await tapAccept(tester);
      expect(_home, findsOneWidget);
      expect(store.values, isEmpty);

      await startApp(tester, store);
      _expectDisclaimerShown();
    });

    // Rule R8.13 of docs/step-5/research/uiux.md ("widget tests on a small phone size (for
    // example 360x640 dp) with textScaleFactorTestValue = 2.0 report no
    // overflow") and default P14 ("text follows the phone's size up to
    // 200%").
    for (final scale in const [1.0, 2.0]) {
      testWidgets('on a small phone at ${(scale * 100).round()}% text size: '
          'the whole text, at the size the phone asks, then the box and '
          '"Accept", each reached whole by scrolling; "Accept" opens the '
          'application', (tester) async {
        smallPhoneAt(tester, scale);
        await startApp(tester, InMemorySettingsStore());
        expect(tester.takeException(), isNull);
        _expectDisclaimerShown();
        final text = find.text(disclaimerTextOfTx1());
        // The text is drawn at the size the phone asks, never made smaller.
        expect(MediaQuery.textScalerOf(tester.element(text)).scale(1), scale);
        // The WHOLE text is laid out: no limit of lines, no ellipsis, nothing
        // cut (the review of the preparation of the texts wave, S2: a text
        // cut to 3 lines with an ellipsis passed this test).
        _expectNotCut(tester, text);
        // Its first line is on the screen at the start.
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(tester.getRect(text).top, greaterThanOrEqualTo(0));
        expect(tester.getRect(text).top, lessThan(screen.height));

        // Scrolled down step by step, every part of the text comes on the
        // screen: its bottom ends above the bottom of the screen.
        final scrollable = find.descendant(
          of: _disclaimer,
          matching: find.byType(Scrollable),
        );
        for (
          var step = 0;
          step < 40 && tester.getRect(text).bottom > screen.height;
          step++
        ) {
          await tester.drag(scrollable.first, const Offset(0, -200));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        expect(tester.getRect(text).bottom, lessThanOrEqualTo(screen.height));

        for (final control in [
          find.widgetWithText(CheckboxListTile, requiredDoNotShowLabel),
          find.widgetWithText(FilledButton, requiredAcceptLabel),
        ]) {
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          final rect = tester.getRect(control);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(screen.height));
        }
        await tapAccept(tester);
        expect(_home, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  // PLAT-35. REQUIREMENTS.md, "Languages": "I validate the English and the
  // French; the other languages are reviewed by independent agents, and the
  // application says in those languages that the translation was not
  // checked by a human diver." Decision D122 (e): the disclaimer itself says
  // it, above its text, before the home screen does.
  group('PLAT-35, REQUIREMENTS.md line 38: "$_languagesSentence" on the '
      'disclaimer', () {
    for (final language in const ['en', 'fr', 'es', 'de', 'pl']) {
      final says = const {'es', 'de', 'pl'}.contains(language);
      for (final scale in const [1.0, 2.0]) {
        testWidgets('$language at ${(scale * 100).round()}% on a small phone: '
            '${says ? 'the notice above the text' : 'no notice'}; the whole '
            'text, not cut; "Accept" reached whole and it opens the '
            'application', (tester) async {
          smallPhoneAt(tester, scale);
          tester.platformDispatcher.localesTestValue = [Locale(language)];
          addTearDown(tester.platformDispatcher.clearLocalesTestValue);
          final texts = lookupAppLocalizations(Locale(language));
          await startApp(tester, InMemorySettingsStore());
          expect(tester.takeException(), isNull);
          expect(_disclaimer, findsOneWidget);
          final notice = find.byKey(const Key('disclaimerTranslationNotice'));
          final text = find.text(texts.disclaimerText);
          expect(text, findsOneWidget);
          _expectNotCut(tester, text);
          final screen =
              tester.view.physicalSize / tester.view.devicePixelRatio;
          if (says) {
            expect(notice, findsOneWidget);
            expect(
              find.descendant(
                of: notice,
                matching: find.text(texts.translationNotice),
              ),
              findsOneWidget,
            );
            // Above the four sentences, and on the screen when it opens.
            expect(
              tester.getRect(notice).bottom,
              lessThanOrEqualTo(tester.getRect(text).top),
            );
            expect(tester.getRect(notice).top, greaterThanOrEqualTo(0));
            expect(tester.getRect(notice).top, lessThan(screen.height));
            _expectNotCut(tester, find.text(texts.translationNotice));
          } else {
            expect(notice, findsNothing);
            expect(find.text(texts.translationNotice), findsNothing);
          }
          final accept = find.descendant(
            of: _disclaimer,
            matching: find.byType(FilledButton),
          );
          await tester.ensureVisible(accept);
          await tester.pumpAndSettle();
          final rect = tester.getRect(accept);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(screen.height));
          await tester.tap(accept);
          await tester.pumpAndSettle();
          expect(_home, findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}

/// REQUIREMENTS.md, line 38 ("Languages"), the sentence of PLAT-35.
const String _languagesSentence =
    'the application says in those languages that the translation was not '
    'checked by a human diver.';

/// Checks that the paragraph of [text] is laid out whole: no limit of lines,
/// no ellipsis or fade, and nothing beyond its last line.
void _expectNotCut(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  expect(paragraph.maxLines, isNull);
  expect(paragraph.overflow, TextOverflow.clip);
  expect(paragraph.didExceedMaxLines, isFalse);
  final widget = tester.widget<Text>(text);
  expect(widget.maxLines, isNull);
  expect(widget.overflow, isNull);
}

/// The version of the disclaimer text when it was the sentence of
/// REQUIREMENTS.md, line 11, alone: the version that the phones of the
/// testers keep when they ticked "Do not show anymore" before the text of
/// TX1 (lib/ui/disclaimer/disclaimer_view_model.dart, `disclaimerTextVersion`
/// before decision D115 (c) (4)). Test fixture.
const int _versionOfTheOneSentenceText = 1;
