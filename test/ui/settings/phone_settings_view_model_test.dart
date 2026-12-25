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

// The view model of the settings of the phone (decision D117 (b);
// lib/ui/settings/phone_settings_view_model.dart): what it reads, what a
// choice does, in which order, and what it says when a write fails.
//
// FIELD-43, REQUIREMENTS.md, line 92: "In the settings the diver can turn
// off either the sound or the vibration; both cannot be off at the same time
// (both can be on)"; Arnaud's answer to R17: "either the sound or the vibrations,
// both cannot be OFF at the same time (but they can be ON at the same
// time)." REQUIREMENTS.md, line 169, and his answer to R18: "a) Yes (up to
// 24h). b) Yes (it's his/her responsibility)".
//
// TEST FIXTURES, INVENTED: the timer alerts played by the test, the
// silences they report, the default delay and the largest delay (each read
// from the shipped cell types file when one is needed) and the errors.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/settings/redo_offer_setting.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';
import 'package:universal_ccr_checklist/ui/settings/phone_settings_view_model.dart';

import '../../rules/support/shipped.dart';
import '../../support/app_fixtures.dart';

/// FIELD-43, its sentence.
const String _field43 =
    'FIELD-43, REQUIREMENTS.md, line 92: "In the settings the diver can turn '
    'off either the sound or the vibration; both cannot be off at the same '
    'time (both can be on)"';

/// TEST FIXTURE: timer alerts that record what they are given and answer
/// the silence a test sets.
class _Alerts implements TimerEndChoiceFollower {
  final List<String> calls = [];
  final Map<TimerEndChoice, TimerEndSilence?> silences = {};
  Completer<void>? holdSilence;

  @override
  TimerEndChoice? timerEndInForce;

  @override
  TimerEndChoice? timerEndGivenHere;

  @override
  bool timerEndReadFailed = false;

  @override
  Future<void> followTimerEndChoice(TimerEndChoice choice) async {
    calls.add('follow ${choice.name}');
  }

  @override
  Future<TimerEndSilence?> silenceOf(TimerEndChoice choice) async {
    calls.add('silence ${choice.name}');
    final hold = holdSilence;
    if (hold != null) await hold.future;
    return silences[choice];
  }
}

const TimerEndSilence _soundOff = TimerEndSilence(
  soundOff: true,
  vibrationOff: false,
);

void main() {
  late InMemorySettingsStore store;
  late _Alerts alerts;
  late List<String> order;
  // The largest delay of the shipped file (general rule GR14), as the
  // settings screen reads it.
  final largest =
      (readRedoOfferLargestHours(shippedCellTypes()) as RuleUsable<int>).value;

  setUp(() {
    store = InMemorySettingsStore();
    alerts = _Alerts();
    order = [];
  });

  PhoneSettingsViewModel model({
    bool withAlerts = true,
    Future<RedoDelay?> Function()? defaultDelay,
    Future<int?> Function()? largestHours,
    bool withLargest = true,
  }) {
    final m = PhoneSettingsViewModel(
      settings: SettingsRepository(store: store, log: RecordingLog()),
      alerts: withAlerts ? alerts : null,
      defaultDelay: defaultDelay,
      largestHours: withLargest ? (largestHours ?? () async => largest) : null,
    );
    addTearDown(m.dispose);
    m.addListener(() => order.add('notify'));
    return m;
  }

  test('before the load: the defaults; the load reads what is kept, the '
      'default delay and the silence of the channel of the choice', () async {
    store = InMemorySettingsStore({
      SettingKey.timerEnd: 'vibrationOnly',
      SettingKey.redoOfferDelay: '$largest',
    });
    alerts.silences[TimerEndChoice.vibrationOnly] = const TimerEndSilence(
      soundOff: false,
      vibrationOff: true,
    );
    final shipped =
        (readRedoOfferDelay(shippedCellTypes()) as RuleUsable<RedoDelay>).value;
    final m = model(defaultDelay: () async => shipped);
    expect(m.loaded, isFalse);
    expect(m.timerEnd, TimerEndChoice.soundAndVibration);
    expect(m.redoOffer, const RedoOfferNotSet());
    expect(m.redoOfferHours, isEmpty);
    await m.load();
    expect(m.loaded, isTrue);
    expect(m.timerEnd, TimerEndChoice.vibrationOnly);
    expect(
      m.redoOffer,
      RedoOfferAfterHours.ofHours(largest, largestHours: largest),
    );
    expect(m.redoOfferHours, RedoOfferAfterHours.upTo(largest));
    expect(m.defaultDelay, shipped);
    expect(m.silence!.vibrationOff, isTrue);
    expect(alerts.calls, ['silence vibrationOnly']);
  });

  test('a default delay that cannot be read is not known; no alerts: no '
      'silence', () async {
    final m = model(
      withAlerts: false,
      defaultDelay: () async => throw StateError('fixture'),
    );
    await m.load();
    expect(m.defaultDelay, isNull);
    expect(m.silence, isNull);
  });

  group('$_field43: a choice of the end of a timer', () {
    test('applied at once, kept, given to the alerts, then the silence of '
        'its channel read', () async {
      alerts.silences[TimerEndChoice.soundOnly] = _soundOff;
      final m = model();
      await m.load();
      final done = m.chooseTimerEnd(TimerEndChoice.soundOnly);
      expect(m.timerEnd, TimerEndChoice.soundOnly);
      await done;
      expect(store.values[SettingKey.timerEnd], 'soundOnly');
      expect(alerts.calls, [
        'silence soundAndVibration',
        'follow soundOnly',
        'silence soundOnly',
      ]);
      expect(m.silence, _soundOff);
      expect(m.timerEndNotKept, isFalse);
    });

    test(
      'what was read of the channel before goes at once with the choice',
      () async {
        alerts.silences[TimerEndChoice.soundAndVibration] = _soundOff;
        final m = model();
        await m.load();
        expect(m.silence, _soundOff);
        final done = m.chooseTimerEnd(TimerEndChoice.vibrationOnly);
        expect(m.silence, isNull);
        await done;
        expect(m.silence, isNull);
      },
    );

    test('a choice that could not be kept stays applied, says so, and is '
        'still given to the alerts', () async {
      final m = model();
      await m.load();
      store.failing = true;
      await m.chooseTimerEnd(TimerEndChoice.vibrationOnly);
      expect(m.timerEnd, TimerEndChoice.vibrationOnly);
      expect(m.timerEndNotKept, isTrue);
      expect(alerts.calls, contains('follow vibrationOnly'));
      store.failing = false;
      await m.chooseTimerEnd(TimerEndChoice.soundOnly);
      expect(m.timerEndNotKept, isFalse);
    });

    test(
      'a read of the silence that ends after a later choice is dropped',
      () async {
        alerts.silences[TimerEndChoice.soundAndVibration] = _soundOff;
        final m = model();
        alerts.holdSilence = Completer<void>();
        final loading = m.load();
        await pumpEventQueue();
        final choosing = m.chooseTimerEnd(TimerEndChoice.soundOnly);
        alerts.holdSilence!.complete();
        await loading;
        await choosing;
        expect(m.silence, isNull);
      },
    );

    test(
      'a choice made before the load ends is not overwritten by it',
      () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'});
        final m = model();
        final loading = m.load();
        await m.chooseTimerEnd(TimerEndChoice.vibrationOnly);
        await loading;
        expect(m.timerEnd, TimerEndChoice.vibrationOnly);
      },
    );

    test('the screen opened again shows THE CHOICE IN FORCE (the review of '
        'round 1 of the answers of 2026-12-23, S1): the choice the alerts '
        'use, with the line that it is not kept when it differs from the one '
        'kept', () async {
      store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'});
      alerts.timerEndInForce = TimerEndChoice.vibrationOnly;
      // The choice the screen gave in this process and could not keep (the
      // review of round 1b, S1: the line needs it).
      alerts.timerEndGivenHere = TimerEndChoice.vibrationOnly;
      final m = model();
      await m.load();
      expect(m.timerEnd, TimerEndChoice.vibrationOnly);
      expect(m.timerEndNotKept, isTrue);
      expect(alerts.calls, ['silence vibrationOnly']);
    });

    group('the line "could not be kept" only for a choice the screen gave in '
        'this process that differs from the value kept (the review of round '
        '1b of the answers of 2026-12-23, S1)', () {
      test('the read of the ALERTS failed (the default in force, no choice '
          'given), "vibrationOnly" kept: the choice in force shown, no '
          'line', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'vibrationOnly'});
        alerts.timerEndInForce = TimerEndChoice.soundAndVibration;
        alerts.timerEndReadFailed = true;
        final m = model();
        await m.load();
        expect(m.timerEnd, TimerEndChoice.soundAndVibration);
        expect(m.timerEndNotKept, isFalse);
        // Round K20 (the review of round K19, S4): no one choice applies to
        // every alert.
        expect(m.timerEndNotKnown, isTrue);
      });

      test('the read of the SCREEN failed, the alerts read '
          '"vibrationOnly": shown, no line', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'vibrationOnly'})
          ..failing = true;
        alerts.timerEndInForce = TimerEndChoice.vibrationOnly;
        final m = model();
        await m.load();
        expect(m.timerEnd, TimerEndChoice.vibrationOnly);
        expect(m.timerEndNotKept, isFalse);
      });

      test('the read of the SCREEN failed while the alerts hold a choice the '
          'screen gave: shown, no line (what is kept is not known)', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'})
          ..failing = true;
        alerts
          ..timerEndInForce = TimerEndChoice.soundOnly
          ..timerEndGivenHere = TimerEndChoice.soundOnly;
        final m = model();
        await m.load();
        expect(m.timerEnd, TimerEndChoice.soundOnly);
        expect(m.timerEndNotKept, isFalse);
      });

      test('the read of the screen failed and the alerts have not read yet: '
          'the default shown, no line', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'})
          ..failing = true;
        final m = model();
        await m.load();
        expect(m.timerEnd, TimerEndChoice.soundAndVibration);
        expect(m.timerEndNotKept, isFalse);
      });

      test('a choice given and kept: no line', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'vibrationOnly'});
        alerts
          ..timerEndInForce = TimerEndChoice.vibrationOnly
          ..timerEndGivenHere = TimerEndChoice.vibrationOnly;
        final m = model();
        await m.load();
        expect(m.timerEnd, TimerEndChoice.vibrationOnly);
        expect(m.timerEndNotKept, isFalse);
      });
    });

    group('round K20 (the review of round K19, S4): the one read of the '
        'ALERTS failed, no choice given in this process', () {
      test('no one choice is known to apply to every alert: none is said to '
          'be the one; the state of the channel of every NEW alert, the sound '
          'and the vibration, is still read and said (round K21; the review '
          'of round K20, S3); once the diver chooses, that choice is the one, '
          'and its channel is read', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'vibrationOnly'});
        alerts
          ..timerEndInForce = TimerEndChoice.soundAndVibration
          ..timerEndReadFailed = true
          ..silences[TimerEndChoice.soundAndVibration] = _soundOff;
        final m = model();
        await m.load();
        expect(m.timerEndNotKnown, isTrue);
        expect(m.silence, _soundOff);
        expect(alerts.calls, ['silence soundAndVibration']);
        await m.readSilence();
        expect(m.silence, _soundOff);
        expect(alerts.calls, [
          'silence soundAndVibration',
          'silence soundAndVibration',
        ]);
        alerts.calls.clear();
        await m.chooseTimerEnd(TimerEndChoice.soundAndVibration);
        expect(m.timerEndNotKnown, isFalse);
        expect(m.timerEnd, TimerEndChoice.soundAndVibration);
        expect(alerts.calls, [
          'follow soundAndVibration',
          'silence soundAndVibration',
        ]);
        expect(m.silence, _soundOff);
      });

      test('the read of the alerts failed, the timer alerts not yet holding '
          'the default as the choice in force (a double that says so): the '
          'channel read is still the one of the sound and the vibration, '
          'never the one kept (round K21)', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'vibrationOnly'});
        alerts
          ..timerEndReadFailed = true
          ..silences[TimerEndChoice.soundAndVibration] = _soundOff;
        final m = model();
        await m.load();
        expect(m.timerEndNotKnown, isTrue);
        expect(alerts.calls, ['silence soundAndVibration']);
        expect(m.silence, _soundOff);
        // The diver chooses the one kept: its own channel is read, what was
        // said of the other is gone.
        alerts.calls.clear();
        await m.chooseTimerEnd(TimerEndChoice.vibrationOnly);
        expect(alerts.calls, ['follow vibrationOnly', 'silence vibrationOnly']);
        expect(m.silence, isNull);
      });

      test('the read of the alerts answered (no failure): a choice is the '
          'one, as before', () async {
        store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'});
        alerts.timerEndInForce = TimerEndChoice.soundOnly;
        final m = model();
        await m.load();
        expect(m.timerEndNotKnown, isFalse);
        expect(m.timerEnd, TimerEndChoice.soundOnly);
        expect(alerts.calls, ['silence soundOnly']);
      });
    });

    test('the alerts use the choice kept: shown, nothing said; the alerts '
        'that have not read it yet: the one kept, nothing said', () async {
      store = InMemorySettingsStore({SettingKey.timerEnd: 'soundOnly'});
      alerts.timerEndInForce = TimerEndChoice.soundOnly;
      final m = model();
      await m.load();
      expect(m.timerEnd, TimerEndChoice.soundOnly);
      expect(m.timerEndNotKept, isFalse);
      alerts.timerEndInForce = null;
      final n = model();
      await n.load();
      expect(n.timerEnd, TimerEndChoice.soundOnly);
      expect(n.timerEndNotKept, isFalse);
    });
  });

  group('the delay of the offer (R18)', () {
    test('the numbered delays offered: each whole hour from the smallest to '
        'the largest delay read (the general rule GR14 as it applies now), '
        'and that read follows the number given', () async {
      final m = model();
      await m.load();
      final hours = m.redoOfferHours;
      expect(hours.first.hours, redoOfferSmallestHours);
      expect(hours.last.hours, largest);
      expect(hours, hasLength(largest - redoOfferSmallestHours + 1));
      // TEST FIXTURE, INVENTED: another largest delay.
      const fixtureLargest = 3;
      final n = model(largestHours: () async => fixtureLargest);
      await n.load();
      expect(n.redoOfferHours.map((h) => h.hours), [1, 2, 3]);
    });

    test('the largest delay not known (no reader, a reader that fails, a '
        'rule that cannot be read): no numbered delay offered, a kept number '
        'of hours shown as nothing set and left kept; "off" kept is shown; '
        'every choice still made', () async {
      for (final (withLargest, reader) in <(bool, Future<int?> Function()?)>[
        (false, null),
        (true, () async => throw StateError('fixture')),
        (true, () async => null),
      ]) {
        store = InMemorySettingsStore({SettingKey.redoOfferDelay: '6'});
        final m = model(withLargest: withLargest, largestHours: reader);
        await m.load();
        expect(m.redoOfferHours, isEmpty);
        expect(m.redoOffer, const RedoOfferNotSet());
        expect(store.values, {SettingKey.redoOfferDelay: '6'});
        store = InMemorySettingsStore({SettingKey.redoOfferDelay: 'off'});
        final n = model(withLargest: withLargest, largestHours: reader);
        await n.load();
        expect(n.redoOffer, const RedoOfferOff());
        await n.chooseRedoOffer(const RedoOfferNotSet());
        expect(store.values, isEmpty);
      }
    });

    test('each setting applied at once and kept: 1 h, the largest delay, '
        'off, nothing set', () async {
      final m = model();
      await m.load();
      for (final setting in <RedoOfferSetting>[
        RedoOfferAfterHours.ofHours(
          redoOfferSmallestHours,
          largestHours: largest,
        )!,
        RedoOfferAfterHours.ofHours(largest, largestHours: largest)!,
        const RedoOfferOff(),
        const RedoOfferNotSet(),
      ]) {
        final done = m.chooseRedoOffer(setting);
        expect(m.redoOffer, setting);
        await done;
        expect(
          store.values[SettingKey.redoOfferDelay],
          setting.storageWord,
          reason: '$setting',
        );
        expect(m.redoOfferNotKept, isFalse);
      }
    });

    test(
      'a setting that could not be kept stays applied and says so',
      () async {
        final m = model();
        await m.load();
        store.failing = true;
        await m.chooseRedoOffer(const RedoOfferOff());
        expect(m.redoOffer, const RedoOfferOff());
        expect(m.redoOfferNotKept, isTrue);
      },
    );

    test('the writes reach the store in the order of the choices', () async {
      final m = model();
      await m.load();
      unawaited(
        m.chooseRedoOffer(
          RedoOfferAfterHours.ofHours(3, largestHours: largest)!,
        ),
      );
      unawaited(m.chooseRedoOffer(const RedoOfferOff()));
      await m.chooseRedoOffer(
        RedoOfferAfterHours.ofHours(5, largestHours: largest)!,
      );
      expect(store.values[SettingKey.redoOfferDelay], '5');
    });
  });

  test('closed, it tells no one', () async {
    final m = PhoneSettingsViewModel(
      settings: SettingsRepository(store: store, log: RecordingLog()),
      alerts: alerts,
    );
    var told = false;
    m.addListener(() => told = true);
    final loading = m.load();
    m.dispose();
    await loading;
    expect(told, isFalse);
  });
}
