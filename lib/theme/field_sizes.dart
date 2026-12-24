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

import 'package:material_ui/material_ui.dart';

/// Sizes for use at a dive site: in sunlight and with wet hands
/// (REQUIREMENTS.md, "Field conditions").
///
/// These are presentation values, taken from the rules of
/// `docs/step-5/research/uiux.md`. They are not domain values: no limit,
/// level or duration of a checklist lives here.
///
/// Read them with `Theme.of(context).extension<FieldSizes>()!`.
@immutable
class FieldSizes extends ThemeExtension<FieldSizes> {
  /// Creates a set of sizes. The application uses [FieldSizes.standard].
  const FieldSizes({
    required this.minimumTouchTarget,
    required this.runScreenTouchTarget,
    required this.finalButtonMinimumHeight,
    required this.touchTargetSpacing,
    required this.opposedActionSpacing,
    required this.minimumTextSize,
    required this.runScreenTextSize,
  });

  /// The sizes given by the research and kept by defaults P14 and P15 of
  /// `docs/step-5/plan.md`.
  static const FieldSizes standard = FieldSizes(
    minimumTouchTarget: 48,
    runScreenTouchTarget: 64,
    finalButtonMinimumHeight: 120,
    touchTargetSpacing: 8,
    opposedActionSpacing: 24,
    minimumTextSize: 12,
    runScreenTextSize: 16,
  );

  /// Smallest side of any touch target, in logical pixels.
  ///
  /// Rule R1.1 of uiux.md: "Every interactive element has a touch target of
  /// at least 48 × 48 dp".
  final double minimumTouchTarget;

  /// Smallest side of a control touched while a checklist runs (tick, number
  /// field, timer buttons, final confirmation, "Aborted / Do not dive").
  ///
  /// Rule R1.2 of uiux.md, a proposed value to be confirmed by the field test
  /// of default P15.
  final double runScreenTouchTarget;

  /// Minimum height of the full-width final confirmation button.
  ///
  /// Rule R1.3 of uiux.md, a proposed value to be confirmed by the field test
  /// of default P15.
  final double finalButtonMinimumHeight;

  /// Minimum gap between two adjacent touch targets.
  ///
  /// Rule R1.4 of uiux.md.
  final double touchTargetSpacing;

  /// Minimum gap between two actions with opposite outcomes, when they are not
  /// on separate full-width rows.
  ///
  /// Rule R1.5 of uiux.md.
  final double opposedActionSpacing;

  /// No text is smaller than this at the default text size.
  ///
  /// Rule R2.7 of uiux.md: "No text is under 12 sp at the default setting".
  /// Rule R8.20: "No text style under 12 logical pixels at the default text
  /// size".
  final double minimumTextSize;

  /// Size of the text of a step, of entered values, printed limits and warning
  /// texts on the run screen.
  ///
  /// Rule R8.20 of uiux.md, proposed ("bodyLarge (16) or larger"), to be
  /// confirmed by the field test of default P15.
  final double runScreenTextSize;

  @override
  FieldSizes copyWith({
    double? minimumTouchTarget,
    double? runScreenTouchTarget,
    double? finalButtonMinimumHeight,
    double? touchTargetSpacing,
    double? opposedActionSpacing,
    double? minimumTextSize,
    double? runScreenTextSize,
  }) {
    return FieldSizes(
      minimumTouchTarget: minimumTouchTarget ?? this.minimumTouchTarget,
      runScreenTouchTarget: runScreenTouchTarget ?? this.runScreenTouchTarget,
      finalButtonMinimumHeight:
          finalButtonMinimumHeight ?? this.finalButtonMinimumHeight,
      touchTargetSpacing: touchTargetSpacing ?? this.touchTargetSpacing,
      opposedActionSpacing: opposedActionSpacing ?? this.opposedActionSpacing,
      minimumTextSize: minimumTextSize ?? this.minimumTextSize,
      runScreenTextSize: runScreenTextSize ?? this.runScreenTextSize,
    );
  }

  /// Sizes are not mixed: during an animation between two themes they switch
  /// from the old sizes to the new ones at the middle.
  @override
  FieldSizes lerp(covariant ThemeExtension<FieldSizes>? other, double t) {
    if (other is! FieldSizes) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}
