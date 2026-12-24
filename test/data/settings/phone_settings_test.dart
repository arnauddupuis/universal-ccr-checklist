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

// The two settings of the phone of decision D117 (b), as values and as the
// shell's settings keep them (lib/data/settings/timer_end_choice.dart,
// redo_offer_setting.dart, settings_repository.dart):
//
// - FIELD-43, REQUIREMENTS.md, line 92: "End of a timer: the application
//   shows it, vibrates and plays a sound; this behaviour can be modified in
//   the settings." Arnaud's answer to R17 (docs/step-7/
//   questions-for-arnaud.md, line 37): "either the sound or the vibrations,
//   both cannot be OFF at the same time (but they can be ON at the same
//   time)."
// - REQUIREMENTS.md, line 169: "The offer appears after 6 hours by default
//   (or else we might bug the cave divers, who often have a long walk to
//   their dive site), on every checklist that has a positive check."
//   Arnaud's answer to R18 (questions-for-arnaud.md, line 41): "a) Yes (up
//   to 24h). b) Yes (it's his/her responsibility)".
//
// TEST FIXTURES, INVENTED: the words of a later version, the errors of the
// store and the time limit of a read.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/redo_offer_setting.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';

import '../../support/app_fixtures.dart';

/// FIELD-43, its sentence and his answer.
const String _field43 =
    'FIELD-43, REQUIREMENTS.md, line 92: "this behaviour can be modified in '
    'the settings"; R17: "both cannot be OFF at the same time (but they can '
    'be ON at the same time)"';

/// R18 (a), his words.
const String _r18 = 'R18 (a): "Yes (up to 24h)"';

/// Test fixture: a store whose reads never answer.
class _SilentStore extends InMemorySettingsStore {
  @override
  Future<String?> readString(SettingKey key) => Completer<String?>().future;
}

/// Test fixture: a word that no setting has, which must never reach the log.
const String _unknownWord = 'fixture-word-of-a-later-version';

bool _logHolds(RecordingLog log, String word) => log.entries.any(
  (entry) =>
      entry.message.contains(word) ||
      entry.fields.any((field) => field.text.contains(word)),
);

void main() {
  late RecordingLog log;
  setUp(() => log = RecordingLog());

  SettingsRepository over(SettingsStore store, {Duration? limit}) =>
      SettingsRepository(
        store: store,
        log: log,
        readTimeLimit: limit ?? defaultSettingsReadTimeLimit,
      );

  group('$_field43: the choice of the end of a timer', () {
    test('three choices and no fourth: each asks for the sound or the '
        'vibration or both, none for neither', () {
      expect(TimerEndChoice.values, hasLength(3));
      expect(
        {for (final c in TimerEndChoice.values) (c.sound, c.vibration)},
        {(true, true), (true, false), (false, true)},
      );
      for (final c in TimerEndChoice.values) {
        expect(c.sound || c.vibration, isTrue, reason: c.name);
      }
    });

    test('the default is the sound and the vibration (line 92: "vibrates '
        'and plays a sound"), kept as an absent value', () async {
      final store = InMemorySettingsStore();
      expect(
        await over(store).timerEndChoice(),
        TimerEndChoice.soundAndVibration,
      );
      expect(TimerEndChoice.soundAndVibration.storageName, isNull);
      expect(log.entries, isEmpty);
    });

    test(
      'each choice kept is read back; the storage names never change',
      () async {
        final store = InMemorySettingsStore();
        final settings = over(store);
        expect(TimerEndChoice.soundOnly.storageName, 'soundOnly');
        expect(TimerEndChoice.vibrationOnly.storageName, 'vibrationOnly');
        for (final choice in TimerEndChoice.values.reversed) {
          expect(await settings.setTimerEndChoice(choice), isTrue);
          expect(await settings.timerEndChoice(), choice);
          expect(store.values, {
            if (choice.storageName case final String word)
              SettingKey.timerEnd: word,
          });
        }
        expect(log.entries, isEmpty);
      },
    );

    test(
      'a word this version does not know, a value of another type, a '
      'store that fails and a store that does not answer read as the sound '
      'and the vibration, with a warning that does not hold the word',
      () async {
        for (final store in <SettingsStore>[
          InMemorySettingsStore({SettingKey.timerEnd: _unknownWord}),
          InMemorySettingsStore({SettingKey.timerEnd: true}),
          InMemorySettingsStore()..failing = true,
          _SilentStore(),
        ]) {
          log.entries.clear();
          expect(
            await over(
              store,
              limit: const Duration(milliseconds: 10),
            ).timerEndChoice(),
            TimerEndChoice.soundAndVibration,
          );
          expect(log.entries.single.level, LogLevel.warning);
          expect(_logHolds(log, _unknownWord), isFalse);
        }
        expect(TimerEndChoice.fromStorageName(_unknownWord), isNull);
      },
    );

    test('the value KEPT (the review of round 1b of the answers of '
        '2026-12-23, S1): each choice, the default when nothing is kept, and '
        'NOT KNOWN (null) when the read fails, does not answer, finds a value '
        'of another type or a word this version does not know, each with '
        'the one warning of timerEndChoice', () async {
      for (final choice in TimerEndChoice.values) {
        expect(
          await over(
            InMemorySettingsStore({
              if (choice.storageName case final String word)
                SettingKey.timerEnd: word,
            }),
          ).keptTimerEndChoice(),
          choice,
        );
      }
      expect(log.entries, isEmpty);
      for (final store in <SettingsStore>[
        InMemorySettingsStore({SettingKey.timerEnd: _unknownWord}),
        InMemorySettingsStore({SettingKey.timerEnd: true}),
        InMemorySettingsStore()..failing = true,
        _SilentStore(),
      ]) {
        log.entries.clear();
        expect(
          await over(
            store,
            limit: const Duration(milliseconds: 10),
          ).keptTimerEndChoice(),
          isNull,
        );
        expect(log.entries.single.level, LogLevel.warning);
        expect(_logHolds(log, _unknownWord), isFalse);
      }
    });

    test('a write that fails returns false, is logged, and what was kept '
        'stays', () async {
      final store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'});
      store.failing = true;
      expect(
        await over(store).setTimerEndChoice(TimerEndChoice.vibrationOnly),
        isFalse,
      );
      store.failing = false;
      expect(await over(store).timerEndChoice(), TimerEndChoice.soundOnly);
      expect(log.entries.first.message, contains('Could not keep'));
    });
  });

  group('the delay of the offer to redo the positive check', () {
    test('$_r18: the largest delay is 24 hours, the smallest 1 hour (a '
        'choice of the main session, decision D117 (b)), in whole hours', () {
      expect(redoOfferLargestHours, 24);
      expect(redoOfferSmallestHours, 1);
      final all = RedoOfferAfterHours.all;
      expect(all.first.hours, redoOfferSmallestHours);
      expect(all.last.hours, redoOfferLargestHours);
      expect(all, hasLength(redoOfferLargestHours));
      for (final (i, setting) in all.indexed) {
        expect(setting.hours, redoOfferSmallestHours + i);
        expect(setting.length, Duration(hours: setting.hours));
      }
    });

    test('$_r18: a delay above 24 hours, and one under 1 hour, are never '
        'made, nor read back', () {
      expect(RedoOfferAfterHours.ofHours(redoOfferLargestHours + 1), isNull);
      expect(RedoOfferAfterHours.ofHours(redoOfferSmallestHours - 1), isNull);
      expect(RedoOfferAfterHours.ofHours(-1), isNull);
      for (final word in [
        '25',
        '0',
        '00',
        '06',
        '-6',
        '6.5',
        '6h',
        '',
        'OFF',
      ]) {
        expect(RedoOfferSetting.fromStorageWord(word), isNull, reason: word);
      }
    });

    test('the words kept: nothing for nothing set, "off", the number of '
        'hours; each read back', () {
      expect(const RedoOfferNotSet().storageWord, isNull);
      expect(const RedoOfferOff().storageWord, 'off');
      expect(RedoOfferAfterHours.ofHours(6)!.storageWord, '6');
      expect(RedoOfferAfterHours.ofHours(24)!.storageWord, '24');
      expect(RedoOfferSetting.fromStorageWord('off'), const RedoOfferOff());
      for (final setting in RedoOfferAfterHours.all) {
        expect(RedoOfferSetting.fromStorageWord(setting.storageWord!), setting);
      }
    });

    test('nothing kept reads as nothing set, with nothing logged', () async {
      expect(
        await over(InMemorySettingsStore()).redoOfferSetting(),
        const RedoOfferNotSet(),
      );
      expect(log.entries, isEmpty);
    });

    test(
      'each setting kept is read back; nothing set is an absent value',
      () async {
        final store = InMemorySettingsStore();
        final settings = over(store);
        for (final setting in <RedoOfferSetting>[
          RedoOfferAfterHours.ofHours(1)!,
          RedoOfferAfterHours.ofHours(24)!,
          const RedoOfferOff(),
          const RedoOfferNotSet(),
        ]) {
          expect(await settings.setRedoOfferSetting(setting), isTrue);
          expect(await settings.redoOfferSetting(), setting);
          expect(store.values, {
            if (setting.storageWord case final String word)
              SettingKey.redoOfferDelay: word,
          });
        }
        expect(log.entries, isEmpty);
      },
    );

    test('$_r18: a delay above 24 hours kept by anything else, a word this '
        'version does not know, a value of another type, a store that fails '
        'and a store that does not answer read as nothing set, with a '
        'warning that does not hold the word', () async {
      for (final store in <SettingsStore>[
        InMemorySettingsStore({SettingKey.redoOfferDelay: '25'}),
        InMemorySettingsStore({SettingKey.redoOfferDelay: _unknownWord}),
        InMemorySettingsStore({SettingKey.redoOfferDelay: 6}),
        InMemorySettingsStore()..failing = true,
        _SilentStore(),
      ]) {
        log.entries.clear();
        expect(
          await over(
            store,
            limit: const Duration(milliseconds: 10),
          ).redoOfferSetting(),
          const RedoOfferNotSet(),
        );
        expect(log.entries.single.level, LogLevel.warning);
        expect(_logHolds(log, _unknownWord), isFalse);
      }
    });

    test('the two settings are kept under their own keys, apart from the '
        'others', () async {
      final store = storeWithDisclaimerSkipped();
      final settings = over(store);
      await settings.setTimerEndChoice(TimerEndChoice.vibrationOnly);
      await settings.setRedoOfferSetting(const RedoOfferOff());
      expect(store.values, {
        ...storeWithDisclaimerSkipped().values,
        SettingKey.timerEnd: 'vibrationOnly',
        SettingKey.redoOfferDelay: 'off',
      });
    });
  });

  test('what Android silenced: any part', () {
    const none = TimerEndSilence(soundOff: false, vibrationOff: false);
    expect(none.any, isFalse);
    expect(
      const TimerEndSilence(soundOff: true, vibrationOff: false).any,
      isTrue,
    );
    expect(
      const TimerEndSilence(soundOff: false, vibrationOff: true).any,
      isTrue,
    );
    expect(
      const TimerEndSilence(soundOff: true, vibrationOff: true),
      const TimerEndSilence(soundOff: true, vibrationOff: true),
    );
  });
}
