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

// The two sections of the settings that decision D117 (b) adds
// (lib/ui/settings/settings_screen.dart, _TimerEndSection and
// _RedoOfferSection), in the application started on invented data, with
// the timer alerts of the start-up over the fake phone (FakeNotifications),
// at 100% and 200% text size.
//
// FIELD-43, REQUIREMENTS.md, line 92: "End of a timer: the application shows
// it, vibrates and plays a sound. In the settings the diver can turn off
// either the sound or the vibration; both cannot be off at the same time
// (both can be on)." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
// line 37): "either the sound or the vibrations, both cannot be OFF at the
// same time (but they can be ON at the same time)." REQUIREMENTS.md, line
// 169: "The offer appears after 6 hours by default (or else we might bug the
// cave divers, who often have a long walk to their dive site), on every
// checklist that has a positive check." His answer to R18 (line 41): "a) Yes
// (up to 24h). b) Yes (it's his/her responsibility)".
//
// TEST FIXTURES, INVENTED: the data, the instants, the titles of the alerts
// posted to create a channel, the states of a channel "set" in the settings
// of Android, the shipped cell types file with GR14 taken out. The default
// delay and the largest delay are read from the shipped cell types file.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellTypesFile;
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../rules/support/shipped.dart';
import '../../support/app_fixtures.dart';
import '../run/join_fixtures.dart' show comeBack, goAway;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// FIELD-43, its sentence and his answer.
const String _field43 =
    'FIELD-43, REQUIREMENTS.md, line 92: "In the settings the diver can turn '
    'off either the sound or the vibration; both cannot be off at the same '
    'time (both can be on)"; '
    'R17: "both cannot be OFF at the same time"';

/// R18, his words.
const String _r18 = 'R18: "a) Yes (up to 24h). b) Yes"';

/// CHK-50, REQUIREMENTS.md line 169: the sentence of his "all yes" of
/// 2026-12-25 to W34, from his answer R18
/// (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md, W34),
/// written at the end of line 169 by round A.
const String _chk50 =
    'The delay is a setting: the diver can set it up to 24 hours, and can '
    'turn the offer off altogether (it is his or her responsibility).';

/// [_chk50], after checking that REQUIREMENTS.md holds it word for word
/// (on line 169 when this was written; no fixed line number is read, so a
/// line added above it does not break this test: review 1 of round H,
/// Should 2).
String _chk50Quoted() {
  expect(File('REQUIREMENTS.md').readAsStringSync(), contains(_chk50));
  return _chk50;
}

/// TEST FIXTURE: the cell types as they apply now, the shipped file, or
/// that file without its general rule GR14 when [withoutLargest].
class _ShippedNow implements CurrentCellTypes {
  _ShippedNow({this.withoutLargest = false});

  final bool withoutLargest;

  @override
  Future<CellTypesFile> asTheyApplyNow() async {
    final file = shippedCellTypes();
    if (!withoutLargest) return file;
    return CellTypesFile(
      defaultLanguage: file.defaultLanguage,
      sheet: file.sheet,
      version: file.version,
      cellTypes: file.cellTypes,
      levels: file.levels,
      definitions: file.definitions,
      generalRules: [
        for (final g in file.generalRules)
          if (g.id != redoOfferLargestDelayRule) g,
      ],
    );
  }
}

/// TEST FIXTURE: the invented data, with the cell types of the rules.
class _DataWithRules extends FixedApplicationData implements CellRulesData {
  _DataWithRules({this.withoutLargest = false});

  final bool withoutLargest;

  @override
  Future<CurrentCellTypes> currentCellTypes() async =>
      _ShippedNow(withoutLargest: withoutLargest);
}

/// The largest delay of the shipped file (general rule GR14), as the
/// settings screen reads it.
final int _largest =
    (readRedoOfferLargestHours(shippedCellTypes()) as RuleUsable<int>).value;

/// The default named with the delay of GR3 of the shipped file.
String _shippedDefault() {
  final shipped =
      (readRedoOfferDelay(shippedCellTypes()) as RuleUsable<RedoDelay>).value;
  return _en.settingsRedoDefault(_en.redoHours(shipped.number.toString()));
}

/// The timer alerts of the start-up over a fake phone.
class _Phone {
  _Phone() {
    phone = FakeNotifications(
      now: () => DateTime.utc(2030, 5, 10, 8),
      permitted: true,
      exactPermitted: true,
    );
    alerts = StartedTimerAlerts(
      notifications: phone,
      touches: const Stream.empty(),
      runInProgress: () async => null,
      log: RecordingLog(),
      language: () => const Locale('en'),
      now: () => DateTime.utc(2030, 5, 10, 8),
    );
    // Not awaited: in the fake time of a widget test its end waits for a
    // frame (as test/ui/run/run_join_alert_left_test.dart does).
    addTearDown(() => unawaited(alerts.stop()));
  }

  late final FakeNotifications phone;
  late final StartedTimerAlerts alerts;

  /// Posts an alert on the channel of [choice], so that the channel exists.
  Future<void> create(TimerEndChoice choice) async {
    await alerts.followTimerEndChoice(choice);
    await alerts.showNow(
      TimerAlert(
        slot: 1,
        endsAt: DateTime.utc(2030, 5, 10, 9),
        title: _en.timerEndTitle,
        body: 'Fixture',
      ),
    );
  }
}

Future<void> _open(
  WidgetTester tester, {
  InMemorySettingsStore? store,
  TimerAlerts? alerts,
  ApplicationData? data,
  Size size = const Size(800, 4000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await startApp(
    tester,
    store ?? storeWithDisclaimerSkipped(),
    data: data,
    timerAlerts: alerts,
  );
  await tester.tap(find.byKey(const Key('openSettings')));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsScreen), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the list of the settings until [finder] is built and in view:
/// on a small phone the list builds only what it shows.
Future<void> _reach(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    maxScrolls: 200,
    scrollable: find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

/// Opens the list of the delays and picks the entry kept as [word]: the
/// menu builds only what it shows, so it is scrolled from its top to it.
Future<void> _pick(WidgetTester tester, String word) async {
  await _tap(tester, _dropdown);
  final menu = find.byType(Scrollable).last;
  tester.state<ScrollableState>(menu).position.jumpTo(0);
  await tester.pumpAndSettle();
  // The entry of the menu, not its copy that the button keeps hidden.
  final item = find.descendant(
    of: menu,
    matching: find.byKey(ValueKey('redoSetting:$word')),
  );
  await tester.scrollUntilVisible(item, 100, scrollable: menu);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

TimerEndChoice? _chosen(WidgetTester tester) => tester
    .widget<RadioGroup<TimerEndChoice>>(find.byType(RadioGroup<TimerEndChoice>))
    .groupValue;

final Finder _silenced = find.byKey(const Key('timerEndSilenced'));
final Finder _dropdown = find.byKey(const Key('redoSetting'));

String _silencedText(WidgetTester tester) =>
    tester.widget<NoticeBox>(_silenced).text;

/// The words of the entry shown in the list of the delays.
String _shownDelay(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: _dropdown, matching: find.byType(Text)).last,
    )
    .data!;

void main() {
  group('$_field43: the end of a timer', () {
    testWidgets('three choices and only three, the sound and the vibration '
        'chosen by default; the paragraph says both cannot be off; nothing '
        'said of Android while the channel cannot be read', (tester) async {
      await _open(tester, alerts: _Phone().alerts);
      expect(find.byType(RadioListTile<TimerEndChoice>), findsNWidgets(3));
      for (final text in [
        _en.settingsTimerEndHeader,
        _en.settingsTimerEndText,
        _en.settingsTimerEndBoth,
        _en.settingsTimerEndSoundOnly,
        _en.settingsTimerEndVibrationOnly,
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(_chosen(tester), TimerEndChoice.soundAndVibration);
      expect(_silenced, findsNothing);
      expect(find.byKey(const Key('timerEndNotKept')), findsNothing);
    });

    testWidgets('each choice is applied, kept, and the alerts set from now '
        'on use its channel; a touch on the chosen one changes nothing', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped();
      final p = _Phone();
      await _open(tester, store: store, alerts: p.alerts);
      for (final (choice, word) in [
        (TimerEndChoice.soundOnly, 'soundOnly'),
        (TimerEndChoice.vibrationOnly, 'vibrationOnly'),
        (TimerEndChoice.vibrationOnly, 'vibrationOnly'),
        (TimerEndChoice.soundAndVibration, null),
      ]) {
        await _tap(tester, find.byKey(ValueKey('timerEnd:${choice.name}')));
        expect(_chosen(tester), choice);
        expect(store.values[SettingKey.timerEnd], word);
        await p.alerts.scheduleEnd(
          TimerAlert(
            slot: 2,
            endsAt: DateTime.utc(2030, 5, 10, 9),
            title: _en.timerEndTitle,
            body: 'Fixture',
          ),
        );
        expect(
          p.phone.scheduledExact.single.content.channel.id,
          StartedTimerAlerts.channelIdOf(choice),
        );
      }
    });

    testWidgets('the choice kept is shown when the settings open again', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped()
        ..values; // the store of the application
      await store.writeString(SettingKey.timerEnd, 'vibrationOnly');
      await _open(tester, store: store, alerts: _Phone().alerts);
      expect(_chosen(tester), TimerEndChoice.vibrationOnly);
    });

    testWidgets('round K20 (the review of round K19, S4): the one read of the '
        'kept choice by the timer alerts FAILED in this process: no choice '
        'is shown as chosen (the alerts set again at the start ring on the '
        'channel they were kept on, a new one on "timer-end"); what Android '
        'silenced of "timer-end", the channel of every new alert, is still '
        'said (round K21; the review of round K20, S3); once the diver '
        'chooses, the choice is shown, what is said is of its channel, and '
        'the alerts post on its channel', (tester) async {
      final phone = FakeNotifications(
        now: () => DateTime.utc(2030, 5, 10, 8),
        permitted: true,
        exactPermitted: true,
      );
      final alerts = StartedTimerAlerts(
        notifications: phone,
        touches: const Stream.empty(),
        runInProgress: () async => null,
        log: RecordingLog(),
        language: () => const Locale('en'),
        now: () => DateTime.utc(2030, 5, 10, 8),
        // The read that failed: what SettingsRepository.keptTimerEndChoice
        // answers then.
        timerEndChoice: () async => null,
      );
      addTearDown(() => unawaited(alerts.stop()));
      // The channel of the sound and the vibration exists, its sound turned
      // off in the settings of Android.
      phone.givenChannel(
        StartedTimerAlerts.channelId,
        const NotificationChannelState(
          importance: NotificationImportance.high,
          sound: false,
          vibration: true,
        ),
      );
      final store = storeWithDisclaimerSkipped();
      await store.writeString(SettingKey.timerEnd, 'vibrationOnly');
      await alerts.refresh();
      await tester.pump();
      expect(alerts.timerEndReadFailed, isTrue);
      await _open(tester, store: store, alerts: alerts);
      expect(find.byType(RadioListTile<TimerEndChoice>), findsNWidgets(3));
      expect(_chosen(tester), isNull);
      expect(_silencedText(tester), _en.settingsTimerEndSilencedSound);
      expect(find.byKey(const Key('timerEndNotKept')), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('timerEnd:vibrationOnly')));
      expect(_chosen(tester), TimerEndChoice.vibrationOnly);
      // The channel of "vibration only" does not exist yet: nothing is said.
      expect(_silenced, findsNothing);
      expect(alerts.timerEndReadFailed, isFalse);
      await alerts.scheduleEnd(
        TimerAlert(
          slot: 2,
          endsAt: DateTime.utc(2030, 5, 10, 9),
          title: _en.timerEndTitle,
          body: 'Fixture',
        ),
      );
      expect(
        phone.scheduledExact.single.content.channel.id,
        StartedTimerAlerts.channelIdOf(TimerEndChoice.vibrationOnly),
      );
    });

    testWidgets('a choice that could not be kept stays applied and says so', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped();
      await _open(tester, store: store, alerts: _Phone().alerts);
      store.failing = true;
      await _tap(tester, find.byKey(const ValueKey('timerEnd:soundOnly')));
      expect(_chosen(tester), TimerEndChoice.soundOnly);
      expect(
        tester.widget<NoticeBox>(find.byKey(const Key('timerEndNotKept'))).text,
        _en.settingsNotKept,
      );
    });

    testWidgets('the review\'s probe P3 (S1): a choice that could not be kept, '
        'the settings closed and opened again: the screen shows THE CHOICE IN '
        'FORCE, the one the alerts post on, with the line that it is not '
        'kept', (tester) async {
      final store = storeWithDisclaimerSkipped();
      final p = _Phone();
      await _open(tester, store: store, alerts: p.alerts);
      store.failing = true;
      await _tap(tester, find.byKey(const ValueKey('timerEnd:vibrationOnly')));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsNothing);
      store.failing = false;
      await tester.tap(find.byKey(const Key('openSettings')));
      await tester.pumpAndSettle();
      expect(store.values[SettingKey.timerEnd], isNull);
      expect(_chosen(tester), TimerEndChoice.vibrationOnly);
      expect(
        tester.widget<NoticeBox>(find.byKey(const Key('timerEndNotKept'))).text,
        _en.settingsNotKept,
      );
      await p.alerts.scheduleEnd(
        TimerAlert(
          slot: 2,
          endsAt: DateTime.utc(2030, 5, 10, 9),
          title: _en.timerEndTitle,
          body: 'Fixture',
        ),
      );
      expect(
        p.phone.scheduledExact.single.content.channel.id,
        StartedTimerAlerts.channelIdOf(TimerEndChoice.vibrationOnly),
      );
    });

    for (final (state, text, what) in [
      (
        const NotificationChannelState(
          importance: NotificationImportance.high,
          sound: false,
          vibration: true,
        ),
        _en.settingsTimerEndSilencedSound,
        'the sound',
      ),
      (
        const NotificationChannelState(
          importance: NotificationImportance.high,
          sound: true,
          vibration: false,
        ),
        _en.settingsTimerEndSilencedVibration,
        'the vibration',
      ),
      (
        const NotificationChannelState(
          importance: NotificationImportance.low,
          sound: true,
          vibration: false,
        ),
        '${_en.settingsTimerEndSilencedBoth}\n'
            '${_en.settingsTimerEndImportanceLowered}',
        'the sound (an importance below the default) and the vibration, and '
            'lowered its importance',
      ),
    ]) {
      testWidgets('the settings of Android turned off $what of the channel '
          'in force: the line says it, and goes when the diver turns it on '
          'again and comes back', (tester) async {
        final p = _Phone();
        await p.create(TimerEndChoice.soundAndVibration);
        p.phone.changeChannelInSettings('timer-end', state);
        await _open(tester, alerts: p.alerts);
        expect(_silencedText(tester), text);
        await goAway(tester);
        p.phone.changeChannelInSettings(
          'timer-end',
          const NotificationChannelState(
            importance: NotificationImportance.high,
            sound: true,
            vibration: true,
          ),
        );
        await comeBack(tester);
        await tester.pumpAndSettle();
        expect(_silenced, findsNothing);
      });
    }

    testWidgets('the line is about the channel of the choice in force: '
        'another choice, whose channel is whole or not created, says '
        'nothing', (tester) async {
      final p = _Phone();
      await p.create(TimerEndChoice.soundAndVibration);
      p.phone.changeChannelInSettings(
        'timer-end',
        const NotificationChannelState(
          importance: NotificationImportance.high,
          sound: false,
          vibration: false,
        ),
      );
      await _open(tester, alerts: p.alerts);
      expect(_silenced, findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('timerEnd:soundOnly')));
      expect(_silenced, findsNothing);
    });

    testWidgets('alerts that do not follow the choice (the widget tests\' '
        'NoTimerAlerts): the choice is still kept, nothing said of Android', (
      tester,
    ) async {
      final store = storeWithDisclaimerSkipped();
      await _open(tester, store: store);
      await _tap(tester, find.byKey(const ValueKey('timerEnd:vibrationOnly')));
      expect(store.values[SettingKey.timerEnd], 'vibrationOnly');
      expect(_silenced, findsNothing);
    });
  });

  group('the delay of the offer to redo the positive check', () {
    testWidgets('the default named with the delay of the cell types file as '
        'it applies now, when it can be read', (tester) async {
      await _open(tester, data: _DataWithRules());
      expect(_shownDelay(tester), _shippedDefault());
    });

    testWidgets('$_r18: the list holds the default, each whole hour from 1 '
        'to the largest delay of the content (GR14) and off, nothing above '
        'it; each one chosen is applied and kept', (tester) async {
      final store = storeWithDisclaimerSkipped();
      await _open(tester, store: store, data: _DataWithRules());
      expect(_shownDelay(tester), _shippedDefault());
      await _tap(tester, _dropdown);
      for (final word in ['null', '1', '6', '$_largest', 'off']) {
        expect(
          find.byKey(ValueKey('redoSetting:$word')),
          findsWidgets,
          reason: word,
        );
      }
      expect(find.byKey(ValueKey('redoSetting:${_largest + 1}')), findsNothing);
      expect(find.byKey(const ValueKey('redoSetting:0')), findsNothing);
      expect(
        tester
            .widget<DropdownButton<Object?>>(_dropdown)
            .items!
            .map((i) => i.key),
        [
          const ValueKey('redoSetting:null'),
          for (var h = 1; h <= _largest; h++) ValueKey('redoSetting:$h'),
          const ValueKey('redoSetting:off'),
        ],
      );
      // The menu closed, then each entry picked.
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      await _pick(tester, '$_largest');
      expect(store.values[SettingKey.redoOfferDelay], '$_largest');
      expect(_shownDelay(tester), _en.redoHours('$_largest'));
      for (final (word, kept, shown) in [
        ('off', 'off', _en.settingsRedoOff),
        ('1', '1', _en.redoHours('1')),
        ('null', null, _shippedDefault()),
      ]) {
        await _pick(tester, word);
        expect(store.values[SettingKey.redoOfferDelay], kept);
        expect(_shownDelay(tester), shown);
      }
    });

    testWidgets('CHK-50, REQUIREMENTS.md line 169: "$_chk50": the delay is '
        'in the settings; its whole hours end at the number of hours of the '
        'sentence, which is the largest delay of the shipped content (GR14), '
        'nothing above it; off is offered; that number of hours, and off, '
        'chosen, are each kept and shown', (tester) async {
      final sentence = _chk50Quoted();
      final hours = int.parse(
        RegExp(r'up to (\d+) hours').firstMatch(sentence)!.group(1)!,
      );
      expect(_largest, hours);
      final store = storeWithDisclaimerSkipped();
      await _open(tester, store: store, data: _DataWithRules());
      final keys = tester
          .widget<DropdownButton<Object?>>(_dropdown)
          .items!
          .map((i) => i.key)
          .toList();
      expect(keys, contains(ValueKey('redoSetting:$hours')));
      expect(keys, isNot(contains(ValueKey('redoSetting:${hours + 1}'))));
      expect(keys, contains(const ValueKey('redoSetting:off')));
      final numbered = [
        for (final k in keys)
          if (k case ValueKey<String>(:final value)
              when RegExp(r'^redoSetting:\d+$').hasMatch(value))
            int.parse(value.split(':').last),
      ];
      expect(numbered.reduce((a, b) => a > b ? a : b), hours);
      await _pick(tester, '$hours');
      expect(store.values[SettingKey.redoOfferDelay], '$hours');
      expect(_shownDelay(tester), _en.redoHours('$hours'));
      await _pick(tester, 'off');
      expect(store.values[SettingKey.redoOfferDelay], 'off');
      expect(_shownDelay(tester), _en.settingsRedoOff);
    });

    testWidgets('the setting kept is shown when the settings open again; one '
        'that could not be kept stays applied and says so', (tester) async {
      final store = storeWithDisclaimerSkipped();
      await store.writeString(SettingKey.redoOfferDelay, 'off');
      await _open(tester, store: store, data: _DataWithRules());
      expect(_shownDelay(tester), _en.settingsRedoOff);
      store.failing = true;
      await _pick(tester, '3');
      expect(_shownDelay(tester), _en.redoHours('3'));
      expect(
        tester
            .widget<NoticeBox>(find.byKey(const Key('redoSettingNotKept')))
            .text,
        _en.settingsRedoNotKept,
      );
    });

    for (final (name, data, shown)
        in <(String, ApplicationData Function(), String Function())>[
          (
            'the cell types file as it applies now without GR14',
            () => _DataWithRules(withoutLargest: true),
            _shippedDefault,
          ),
          (
            'data that give no cell types file',
            FixedApplicationData.new,
            () => _en.settingsRedoDefaultNotKnown,
          ),
        ]) {
      testWidgets('$_r18: $name: the list holds the default and off, no '
          'whole hour; a kept number of hours is shown as the default and '
          'stays kept; off can be chosen', (tester) async {
        final store = storeWithDisclaimerSkipped();
        await store.writeString(SettingKey.redoOfferDelay, '6');
        await _open(tester, store: store, data: data());
        expect(
          tester
              .widget<DropdownButton<Object?>>(_dropdown)
              .items!
              .map((i) => i.key),
          [
            const ValueKey('redoSetting:null'),
            const ValueKey('redoSetting:off'),
          ],
        );
        expect(_shownDelay(tester), shown());
        expect(store.values[SettingKey.redoOfferDelay], '6');
        await _pick(tester, 'off');
        expect(store.values[SettingKey.redoOfferDelay], 'off');
        expect(_shownDelay(tester), _en.settingsRedoOff);
      });
    }
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('text at ${(scale * 100).round()}% on a small phone: both '
        'sections, with the line of Android and the lines of "not kept", '
        'are drawn whole, and the list of the delays opens and closes', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = storeWithDisclaimerSkipped();
      final p = _Phone();
      await p.create(TimerEndChoice.soundAndVibration);
      p.phone.changeChannelInSettings(
        'timer-end',
        const NotificationChannelState(
          importance: NotificationImportance.high,
          sound: false,
          vibration: false,
        ),
      );
      await _open(
        tester,
        store: store,
        alerts: p.alerts,
        data: _DataWithRules(),
        size: const Size(360, 640),
      );
      store.failing = true;
      for (final key in [
        const ValueKey('timerEnd:soundOnly'),
        const ValueKey('timerEnd:soundAndVibration'),
      ]) {
        await _reach(tester, find.byKey(key));
        await _tap(tester, find.byKey(key));
      }
      for (final key in [
        const Key('timerEndText'),
        const Key('timerEndSilenced'),
        const Key('timerEndNotKept'),
        const Key('redoSettingText'),
        const Key('redoSetting'),
      ]) {
        await _reach(tester, find.byKey(key));
        expect(tester.takeException(), isNull, reason: '$key');
        final rect = tester.getRect(find.byKey(key));
        expect(rect.left, greaterThanOrEqualTo(0), reason: '$key');
        expect(rect.right, lessThanOrEqualTo(360), reason: '$key');
      }
      await _pick(tester, 'off');
      expect(tester.takeException(), isNull);
      expect(_shownDelay(tester), _en.settingsRedoOff);
      expect(find.byKey(const Key('redoSettingNotKept')), findsOneWidget);
    });
  }
}
