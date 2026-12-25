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

import 'package:flutter/foundation.dart';

import '../../data/settings/redo_offer_setting.dart';
import '../../data/settings/settings_repository.dart';
import '../../data/settings/timer_end_choice.dart';
import '../../rules/redo_offer.dart' show RedoDelay;

/// The view model of the two settings of the phone that decision D117 (b)
/// adds to the settings screen, kept with the shell's settings
/// ([SettingsRepository], never the database):
///
/// - what the phone does at the end of a timer ([timerEnd]; REQUIREMENTS.md,
///   line 92; Arnaud's answer to R17): one choice among three, so that the
///   sound and the vibration can never both be off; a change is applied at
///   once, kept, then given to the timer alerts ([TimerEndChoiceFollower]),
///   which set the alerts pending again on the channel of the new choice;
///   and [silence] says what Android itself has silenced of the channel of
///   the choice in force, read when the model loads, after each choice and
///   at each [readSilence] (a return of the application to the front);
/// - the delay of the offer to redo the positive check ([redoOffer];
///   REQUIREMENTS.md, line 169; Arnaud's answer to R18): nothing set, off,
///   or whole hours from `redoOfferSmallestHours` to the largest delay, the
///   general rule GR14 as it applies now ([redoOfferHours]: none when that
///   rule cannot be read, and a kept number of hours then reads as nothing
///   set); [defaultDelay] is the delay of the general rule GR3 as it applies
///   now, to name the default, or null when it cannot be read.
///
/// As the theme and the language (`ShellSettings`, decision D43 (i)): a
/// choice applies at once; its write follows the writes asked before it; a
/// choice that could not be kept stays applied until the screen closes, and
/// [timerEndNotKept] or [redoOfferNotKept] says so. No method throws.
class PhoneSettingsViewModel extends ChangeNotifier {
  /// The settings of [settings]; the timer alerts [alerts], when they follow
  /// the choice; [defaultDelay] reads the delay of the general rule GR3 as
  /// it applies now (null: not known); [largestHours] reads the largest
  /// delay a diver may set, the general rule GR14 as it applies now, in
  /// whole hours (null, or no reader: not known, and no numbered delay is
  /// offered).
  PhoneSettingsViewModel({
    required this._settings,
    this._alerts,
    Future<RedoDelay?> Function()? defaultDelay,
    Future<int?> Function()? largestHours,
  }) : _readDefault = defaultDelay,
       _readLargest = largestHours;

  final SettingsRepository _settings;
  final TimerEndChoiceFollower? _alerts;
  final Future<RedoDelay?> Function()? _readDefault;
  final Future<int?> Function()? _readLargest;

  bool _loaded = false;
  bool _closed = false;
  TimerEndChoice _timerEnd = TimerEndChoice.soundAndVibration;
  RedoOfferSetting _redoOffer = const RedoOfferNotSet();
  RedoDelay? _defaultDelay;
  int? _largestHours;
  TimerEndSilence? _silence;
  bool _timerEndChosen = false;
  bool _redoOfferChosen = false;
  bool _timerEndNotKept = false;
  bool _timerEndNotKnown = false;
  bool _redoOfferNotKept = false;
  int _silenceReads = 0;
  Future<void> _writes = Future<void>.value();

  /// Whether the kept values were read (or their reading failed, and the
  /// defaults apply).
  bool get loaded => _loaded;

  /// The choice of the end of a timer in force.
  TimerEndChoice get timerEnd => _timerEnd;

  /// The delay of the offer as set.
  RedoOfferSetting get redoOffer => _redoOffer;

  /// The delay of the general rule GR3 as it applies now, or null.
  RedoDelay? get defaultDelay => _defaultDelay;

  /// The numbered delays a diver may set, from the smallest to the largest
  /// delay read when the model loaded (the general rule GR14 as it applies
  /// now); none before the load, and none when that rule cannot be read.
  List<RedoOfferAfterHours> get redoOfferHours =>
      RedoOfferAfterHours.upTo(_largestHours);

  /// What Android silenced of the channel of [timerEnd] (of the sound and
  /// the vibration while [timerEndNotKnown]), or null when it is not known
  /// (nothing to say).
  TimerEndSilence? get silence => _silence;

  /// Whether the last choice of the end of a timer could not be kept.
  bool get timerEndNotKept => _timerEndNotKept;

  /// Whether the one choice that applies to every alert of the end of a
  /// timer is not known: the one read of the kept choice by the timer alerts
  /// failed in this process and the diver has not chosen since
  /// ([TimerEndChoiceFollower.timerEndReadFailed]; round K20; the review of
  /// round K19, S4). The alerts that the start set again then ring on the
  /// channel they were kept on, and a new alert on the channel of the sound
  /// and the vibration: the screen shows no choice as chosen until the diver
  /// chooses, and [silence] says what Android silenced of the channel of
  /// the sound and the vibration, the channel of every new alert (round
  /// K21; the review of round K20, S3).
  bool get timerEndNotKnown => _timerEndNotKnown;

  /// Whether the last delay of the offer could not be kept.
  bool get redoOfferNotKept => _redoOfferNotKept;

  /// Reads the largest delay a diver may set first (the general rule GR14
  /// as it applies now: [redoOfferHours] follows it, and the kept delay is
  /// read within it, so that a kept number of hours reads as nothing set
  /// when it cannot be read), then the kept values, the default delay and
  /// the state of the channel, once. A choice made before the read ends is
  /// not overwritten by it.
  ///
  /// The choice of the end of a timer shown is THE CHOICE IN FORCE (the
  /// review of round 1 of the answers of 2026-12-23, S1): the one the timer
  /// alerts use now ([TimerEndChoiceFollower.timerEndInForce]) when they
  /// know it, else the one kept (the sound and the vibration when the read
  /// failed). [timerEndNotKept] says that a choice could not be kept ONLY
  /// when the alerts hold a choice that the screen gave in this process
  /// ([TimerEndChoiceFollower.timerEndGivenHere]: it stays applied until
  /// the application closes) and it differs from the value kept, read with
  /// no failure; never when a read failed on either side (the review of
  /// round 1b of the answers of 2026-12-23, S1).
  Future<void> load() async {
    int? largestHours;
    try {
      largestHours = await _readLargest?.call();
    } catch (_) {
      // Not known: no numbered delay is offered nor applied.
      largestHours = null;
    }
    final (kept, redoOffer) = await (
      _settings.keptTimerEndChoice(),
      _settings.redoOfferSetting(largestHours: largestHours),
    ).wait;
    RedoDelay? defaultDelay;
    try {
      defaultDelay = await _readDefault?.call();
    } catch (_) {
      // Not known: the default is named without a number.
      defaultDelay = null;
    }
    if (_closed) return;
    if (!_timerEndChosen) {
      final inForce = _alerts?.timerEndInForce;
      final given = _alerts?.timerEndGivenHere;
      _timerEnd = inForce ?? kept ?? TimerEndChoice.soundAndVibration;
      _timerEndNotKept = given != null && kept != null && given != kept;
      _timerEndNotKnown = _alerts?.timerEndReadFailed ?? false;
    }
    if (!_redoOfferChosen) _redoOffer = redoOffer;
    _defaultDelay = defaultDelay;
    _largestHours = largestHours;
    _loaded = true;
    _notify();
    await readSilence();
  }

  /// The choice whose channel [silence] reads: the one of [timerEnd], and,
  /// while [timerEndNotKnown], the sound and the vibration, the channel of
  /// every NEW alert ([TimerEndChoiceFollower.timerEndReadFailed]; round
  /// K21; the review of round K20, S3): the screen then shows no choice as
  /// chosen, and still says what Android silenced of that channel.
  TimerEndChoice get _silenceChoice =>
      _timerEndNotKnown ? TimerEndChoice.soundAndVibration : _timerEnd;

  /// Reads again what Android silenced of the channel of [timerEnd] (of the
  /// sound and the vibration while [timerEndNotKnown]). A read that ends
  /// after a later one, or after a change of the choice, is dropped.
  Future<void> readSilence() async {
    final alerts = _alerts;
    if (alerts == null) return;
    final number = ++_silenceReads;
    final choice = _silenceChoice;
    final silence = await alerts.silenceOf(choice);
    if (_closed || number != _silenceReads || choice != _silenceChoice) return;
    if (silence != _silence) {
      _silence = silence;
      _notify();
    }
  }

  /// Applies [choice] at once, keeps it, gives it to the timer alerts, then
  /// reads the state of its channel.
  Future<void> chooseTimerEnd(TimerEndChoice choice) async {
    final readBefore = _silenceChoice;
    _timerEndChosen = true;
    var changed = false;
    if (_timerEndNotKnown) {
      _timerEndNotKnown = false;
      changed = true;
    }
    if (choice != _timerEnd) {
      _timerEnd = choice;
      changed = true;
    }
    if (_silenceChoice != readBefore) {
      // What was read belongs to the channel of the choice before.
      _silence = null;
      _silenceReads++;
    }
    if (changed) _notify();
    final kept = await _write(() => _settings.setTimerEndChoice(choice));
    if (choice == _timerEnd) {
      _timerEndNotKept = !kept;
      _notify();
    }
    await _alerts?.followTimerEndChoice(choice);
    if (choice == _timerEnd) await readSilence();
  }

  /// Applies [setting] at once, then keeps it.
  Future<void> chooseRedoOffer(RedoOfferSetting setting) async {
    _redoOfferChosen = true;
    if (setting != _redoOffer) {
      _redoOffer = setting;
      _notify();
    }
    final kept = await _write(() => _settings.setRedoOfferSetting(setting));
    if (setting == _redoOffer) {
      _redoOfferNotKept = !kept;
      _notify();
    }
  }

  /// Runs [write] once the writes asked before it have ended. The methods
  /// of the repository never throw.
  Future<bool> _write(Future<bool> Function() write) {
    final kept = _writes.then((_) => write());
    _writes = kept;
    return kept;
  }

  void _notify() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
