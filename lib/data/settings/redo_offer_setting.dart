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
/// number of WHOLE HOURS from [redoOfferSmallestHours] to
/// [redoOfferLargestHours]. Pure Dart, no text a diver reads.
library;

/// The largest delay a diver may set, in hours: Arnaud's answer to R18 (a),
/// docs/step-7/questions-for-arnaud.md, line 41: "Yes (up to 24h)". The
/// content round puts it on the cell types sheet as a general rule (decision
/// D117 (c)); until then it is this one constant.
const int redoOfferLargestHours = 24;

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
  /// not one this version writes (a later version, a number out of the
  /// bounds, anything else).
  static RedoOfferSetting? fromStorageWord(String word) {
    if (word == RedoOfferOff.word) return const RedoOfferOff();
    // Digits only, no sign, no zero in front: the form [storageWord] writes.
    if (!RegExp(r'^[1-9][0-9]?$').hasMatch(word)) return null;
    return RedoOfferAfterHours.ofHours(int.parse(word));
  }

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

/// A delay of [hours] whole hours, from [redoOfferSmallestHours] to
/// [redoOfferLargestHours].
final class RedoOfferAfterHours extends RedoOfferSetting {
  const RedoOfferAfterHours._(this.hours);

  /// The delay of [hours] whole hours, or null when [hours] is outside
  /// [redoOfferSmallestHours] to [redoOfferLargestHours]: a delay above the
  /// largest one is never accepted (R18 (a)).
  static RedoOfferAfterHours? ofHours(int hours) =>
      hours < redoOfferSmallestHours || hours > redoOfferLargestHours
      ? null
      : RedoOfferAfterHours._(hours);

  /// Every delay a diver may set, from the smallest to the largest.
  static List<RedoOfferAfterHours> get all => [
    for (var h = redoOfferSmallestHours; h <= redoOfferLargestHours; h++)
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
