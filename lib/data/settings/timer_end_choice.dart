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

/// What the phone does at the end of a timer, as the diver chose it in the
/// settings of the application, and what the settings screen asks of the
/// timer alerts about it.
///
/// REQUIREMENTS.md, line 92: "End of a timer: the application shows it,
/// vibrates and plays a sound. In the settings the diver can turn off
/// either the sound or the vibration; both cannot be off at the same time
/// (both can be on)." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
/// line 37): "either the sound or the vibrations, both cannot be OFF at the
/// same time (but they can be ON at the same time)." So ONE choice among
/// three, and no fourth: "both off" cannot be chosen, by construction
/// (decision D117 (b), T1). What the screen shows at the end of a timer is
/// not a choice: he named none (the check of the readings of 2026-12-23,
/// R17).
///
/// Pure Dart, no text a diver reads: the words of the choices belong to the
/// settings screen.
library;

/// The behaviour of the end of a timer.
enum TimerEndChoice {
  /// The sound and the vibration: the default, REQUIREMENTS.md line 92
  /// ("vibrates and plays a sound"). Kept as an absent value, so it has no
  /// storage name.
  soundAndVibration(null, sound: true, vibration: true),

  /// The sound, no vibration.
  soundOnly('soundOnly', sound: true, vibration: false),

  /// The vibration, no sound.
  vibrationOnly('vibrationOnly', sound: false, vibration: true);

  const TimerEndChoice(
    this.storageName, {
    required this.sound,
    required this.vibration,
  }) : assert(sound || vibration, 'both cannot be off (R17)');

  /// The word kept under `SettingKey.timerEnd`, written out by hand so that
  /// renaming a value in the code never loses a diver's choice; null for
  /// [soundAndVibration], which is kept as an absent value. Never change one.
  final String? storageName;

  /// Whether the application asks Android for a sound.
  final bool sound;

  /// Whether the application asks Android for a vibration.
  final bool vibration;

  /// The choice kept under [storageName], or null when no choice of this
  /// version has that name.
  static TimerEndChoice? fromStorageName(String storageName) {
    for (final choice in values) {
      if (choice.storageName != null && choice.storageName == storageName) {
        return choice;
      }
    }
    return null;
  }
}

/// What the application read of the state of the channel of a choice in the
/// settings of Android: what Android itself has changed there of what the
/// choice asks for. The application never says that an alert WILL sound or
/// vibrate: only what Android changed.
///
/// The parts are read from what the plugin reports of the channel
/// (`getNotificationChannels` of flutter_local_notifications 23.0.4,
/// FlutterLocalNotificationsPlugin.java lines 2431 to 2486): its importance
/// (`getImportance()`, line 2439), whether it has a sound (`playSound`, false
/// when Android holds no sound for it, lines 2440 to 2445), whether it
/// vibrates (`enableVibration`, `shouldVibrate()`, line 2474). Nothing else
/// of the channel is read.
final class TimerEndSilence {
  /// What Android changed of a choice.
  const TimerEndSilence({
    required this.soundOff,
    required this.vibrationOff,
    this.soundGiven = false,
    this.importanceLowered = false,
  });

  /// Android turned off the sound that the choice asks for.
  final bool soundOff;

  /// Android turned off the vibration that the choice asks for.
  final bool vibrationOff;

  /// Android gave a sound to the channel of a choice that asks for none
  /// (the vibration only): on a device, "Silent" then "Default" on
  /// Android's screen of that channel gave it the default notification
  /// sound (docs/step-7/trip-release-package-18.md, result 6).
  final bool soundGiven;

  /// Android lowered the importance of the channel below the one it is
  /// created with (high: "Makes a sound and appears on screen", Android's
  /// table, docs/step-5/research/uiux.md, finding F6.29): on a device,
  /// "Silent" then "Default" left it at the default importance
  /// (trip-release-package-18.md, result 6).
  final bool importanceLowered;

  /// Whether Android changed any part of what the choice asks for.
  bool get any => soundOff || vibrationOff || soundGiven || importanceLowered;

  @override
  bool operator ==(Object other) =>
      other is TimerEndSilence &&
      other.soundOff == soundOff &&
      other.vibrationOff == vibrationOff &&
      other.soundGiven == soundGiven &&
      other.importanceLowered == importanceLowered;

  @override
  int get hashCode =>
      Object.hash(soundOff, vibrationOff, soundGiven, importanceLowered);

  @override
  String toString() =>
      'TimerEndSilence(soundOff: $soundOff, vibrationOff: $vibrationOff, '
      'soundGiven: $soundGiven, importanceLowered: $importanceLowered)';
}

/// The timer alerts as the settings screen reaches them: the start-up gives
/// the same object as `TimerAlerts` (`StartedTimerAlerts` of
/// lib/startup/timer_alerts_wiring.dart), and the screen asks it through
/// this interface when the alerts it was given are one. Alerts that are not
/// one (`NoTimerAlerts`, the doubles of the tests) are asked nothing.
abstract interface class TimerEndChoiceFollower {
  /// The choice the alerts use now, once it is known: the one the screen
  /// gave in this process (also one that could not be kept), else the one
  /// read from the settings (the sound and the vibration when that read
  /// failed); null while the alerts have not read it yet. Does no I/O.
  TimerEndChoice? get timerEndInForce;

  /// Whether the one read of the kept choice FAILED (it failed, timed out,
  /// or found a word this version does not know) and the screen has given
  /// no choice in this process (round K20; the review of round K19, S4):
  /// the alerts that the start set again then stay on the channel they were
  /// kept on, while a NEW alert goes on the channel of the sound and the
  /// vibration. No one of the three choices may then apply to every alert
  /// (when no alert was set again on the channel of another choice, the
  /// sound and the vibration does), so the screen shows none as chosen
  /// until the diver chooses; it still says what Android silenced of the
  /// channel of the sound and the vibration, the channel of every new alert
  /// (round K21; the review of round K20, S3). Does no I/O.
  bool get timerEndReadFailed;

  /// The choice the settings screen gave in this process, or null when it
  /// gave none: the one the alerts hold whatever was kept. The screen says
  /// that a choice could not be kept only when this differs from the value
  /// kept (the review of round 1b of the answers of 2026-12-23, S1). Does
  /// no I/O.
  TimerEndChoice? get timerEndGivenHere;

  /// The diver chose [choice]: the alerts set from now on use the channel of
  /// [choice], and the alerts pending are set again on it (but one whose end
  /// is too near to be set again on time). Never throws.
  Future<void> followTimerEndChoice(TimerEndChoice choice);

  /// What Android itself has silenced of [choice], read from the channel of
  /// [choice] in the settings of Android; null when it cannot be read (the
  /// channel does not exist yet, the phone gives no state, a failure). Never
  /// throws.
  Future<TimerEndSilence?> silenceOf(TimerEndChoice choice);
}
