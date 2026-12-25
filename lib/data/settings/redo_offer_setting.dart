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

/// The delay of the offer to redo the positive check, as the diver set it in
/// the settings of the application.
///
/// REQUIREMENTS.md, line 169: "The offer appears after 6 hours by default
/// (or else we might bug the cave divers, who often have a long walk to
/// their dive site), on every checklist that has a positive check." The
/// plan, P27: "The delay before the offer to redo the positive check (6
/// hours) is a setting." Arnaud's answer to R18 (docs/step-7/
/// questions-for-arnaud.md, line 41), to "(a) Is there a largest delay that
/// a diver may set? (b) May he turn the offer off altogether?": "a) Yes (up
/// to 24h). b) Yes (it's his/her responsibility)".
///
/// Three kinds of setting ([RedoOfferSetting]): nothing set (the delay of the
/// general rule GR3 of the run's own cell types file, as before this
/// setting: docs/content/cell-types.md), off (the offer never appears), or a
/// number of WHOLE HOURS from [redoOfferSmallestHours] to the largest delay
/// that the content gives. Pure Dart, no text a diver reads.
///
/// THE LARGEST DELAY IS NOT IN THE CODE: it is the general rule GR14 of the
/// cell types file as it applies now (docs/content/cell-types.md, "General
/// rule GR14", whose origin is Arnaud's answer to R18 (a); decision D117
/// (c)), read by `readRedoOfferLargestHours` of lib/rules/redo_offer.dart
/// and handed here as `largestHours`. When it cannot be read (null), no
/// numbered delay is made nor read back: nothing is guessed.
library;

/// The smallest delay a diver may set, in hours, and the step of the
/// setting, a whole hour: a CHOICE OF THE MAIN SESSION (decision D117 (b),
/// T1), not Arnaud's words. His answer bounds the top only (the check of
/// the readings of 2026-12-23, R18: "He gave no smallest delay and no step
/// size"); hours are the unit of line 169 and of his "24h".
const int redoOfferSmallestHours = 1;

/// The delay of the offer as the diver set it.
sealed class RedoOfferSetting {
  const RedoOfferSetting();

  /// The setting kept as [word] (see [storageWord]), or null when [word] is
  /// not one this version reads: a later version, a number of hours outside
  /// [redoOfferSmallestHours] to [largestHours], ANY number of hours when
  /// [largestHours] is null (the largest delay of the content cannot be
  /// read), anything else.
  static RedoOfferSetting? fromStorageWord(
    String word, {
    required int? largestHours,
  }) {
    if (word == RedoOfferOff.word) return const RedoOfferOff();
    if (!isHoursWord(word) || largestHours == null) return null;
    final hours = int.tryParse(word);
    if (hours == null) return null;
    return RedoOfferAfterHours.ofHours(hours, largestHours: largestHours);
  }

  /// Whether [word] has the form in which [storageWord] writes a number of
  /// hours: digits only, no sign, no zero in front. Its bounds are not
  /// looked at.
  static bool isHoursWord(String word) =>
      RegExp(r'^[1-9][0-9]*$').hasMatch(word);

  /// This setting, or [RedoOfferNotSet] for a number of hours that is not
  /// from [redoOfferSmallestHours] to [largestHours], or when [largestHours]
  /// is null (the largest delay of the content cannot be read): a delay
  /// above the largest one is never applied (R18 (a)).
  RedoOfferSetting within(int? largestHours) => switch (this) {
    RedoOfferAfterHours(:final hours)
        when largestHours == null ||
            RedoOfferAfterHours.ofHours(hours, largestHours: largestHours) ==
                null =>
      const RedoOfferNotSet(),
    _ => this,
  };

  /// The word this setting is kept as, or null for [RedoOfferNotSet], which
  /// is kept as an absent value. Never change the form: a diver's setting
  /// would be lost.
  String? get storageWord;
}

/// Nothing set: the run's own cell types file gives the delay (general rule
/// GR3), as before the setting existed.
final class RedoOfferNotSet extends RedoOfferSetting {
  /// Nothing set.
  const RedoOfferNotSet();

  @override
  String? get storageWord => null;

  @override
  bool operator ==(Object other) => other is RedoOfferNotSet;

  @override
  int get hashCode => (RedoOfferNotSet).hashCode;

  @override
  String toString() => 'RedoOfferNotSet()';
}

/// Off: the offer never appears (R18 (b): "Yes (it's his/her
/// responsibility)").
final class RedoOfferOff extends RedoOfferSetting {
  /// Off.
  const RedoOfferOff();

  /// The word kept for "off".
  static const String word = 'off';

  @override
  String? get storageWord => word;

  @override
  bool operator ==(Object other) => other is RedoOfferOff;

  @override
  int get hashCode => (RedoOfferOff).hashCode;

  @override
  String toString() => 'RedoOfferOff()';
}

/// A delay of [hours] whole hours, from [redoOfferSmallestHours] to the
/// largest delay that the content gives.
final class RedoOfferAfterHours extends RedoOfferSetting {
  const RedoOfferAfterHours._(this.hours);

  /// The delay of [hours] whole hours, or null when [hours] is outside
  /// [redoOfferSmallestHours] to [largestHours]: a delay above the largest
  /// one is never accepted (R18 (a)).
  static RedoOfferAfterHours? ofHours(int hours, {required int largestHours}) =>
      hours < redoOfferSmallestHours || hours > largestHours
      ? null
      : RedoOfferAfterHours._(hours);

  /// Every delay a diver may set, from the smallest to [largestHours]; none
  /// when [largestHours] is null (the largest delay of the content cannot
  /// be read).
  static List<RedoOfferAfterHours> upTo(int? largestHours) => [
    if (largestHours != null)
      for (var h = redoOfferSmallestHours; h <= largestHours; h++)
        RedoOfferAfterHours._(h),
  ];

  /// The number of whole hours.
  final int hours;

  /// The same delay.
  Duration get length => Duration(hours: hours);

  @override
  String? get storageWord => '$hours';

  @override
  bool operator ==(Object other) =>
      other is RedoOfferAfterHours && other.hours == hours;

  @override
  int get hashCode => hours.hashCode;

  @override
  String toString() => 'RedoOfferAfterHours($hours)';
}
