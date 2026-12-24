/// What the phone does at the end of a timer, as the diver chose it in the
/// settings of the application, and what the settings screen asks of the
/// timer alerts about it.
///
/// REQUIREMENTS.md, line 92: "End of a timer: the application shows it,
/// vibrates and plays a sound; this behaviour can be modified in the
/// settings." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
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
/// settings of Android: what Android itself has silenced of what the choice
/// asks for. The application never says that an alert WILL sound or vibrate:
/// only that Android turned off a part of it.
///
/// The parts are read from what the plugin reports of the channel
/// (`getNotificationChannels` of flutter_local_notifications 23.0.4,
/// FlutterLocalNotificationsPlugin.java lines 2431 to 2480): its importance,
/// whether it has a sound (`playSound`, false when Android holds no sound
/// for it), whether it vibrates (`enableVibration`, `shouldVibrate()`).
final class TimerEndSilence {
  /// What Android silenced of a choice.
  const TimerEndSilence({required this.soundOff, required this.vibrationOff});

  /// Android turned off the sound that the choice asks for.
  final bool soundOff;

  /// Android turned off the vibration that the choice asks for.
  final bool vibrationOff;

  /// Whether Android silenced any part of what the choice asks for.
  bool get any => soundOff || vibrationOff;

  @override
  bool operator ==(Object other) =>
      other is TimerEndSilence &&
      other.soundOff == soundOff &&
      other.vibrationOff == vibrationOff;

  @override
  int get hashCode => Object.hash(soundOff, vibrationOff);

  @override
  String toString() =>
      'TimerEndSilence(soundOff: $soundOff, vibrationOff: $vibrationOff)';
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
