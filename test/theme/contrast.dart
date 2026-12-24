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

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Contrast thresholds of default P14 of `docs/step-5/plan.md`: "contrast of
/// at least 4.5:1 everywhere and 7:1 on the run screen". Rules R2.1 and R2.2
/// of `docs/step-5/research/uiux.md` give the same two values and say that the
/// ratio is computed without rounding.
const double minimumTextContrast = 4.5;

/// The 7:1 of default P14 for the run screen (rule R2.2).
const double runScreenTextContrast = 7;

/// Rule R2.3 of uiux.md: control outlines, icons and bands "have at least 3:1
/// against the colours next to them".
const double minimumNonTextContrast = 3;

/// Relative luminance of an sRGB colour, as WCAG 2.2 defines it
/// (https://www.w3.org/TR/WCAG22/#dfn-relative-luminance): "L = 0.2126 * R +
/// 0.7152 * G + 0.0722 * B", where each channel is "if RsRGB <= 0.04045 then
/// R = RsRGB/12.92 else R = ((RsRGB+0.055)/1.055) ^ 2.4".
///
/// The opacity is ignored: every colour of the palette is opaque, and the
/// tests check that.
double relativeLuminance(Color colour) {
  double channel(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(colour.r) +
      0.7152 * channel(colour.g) +
      0.0722 * channel(colour.b);
}

/// Contrast ratio of two colours, as WCAG 2.2 defines it
/// (https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio): "(L1 + 0.05) / (L2 +
/// 0.05)", where L1 is the lighter of the two. Not rounded (rule R2.1).
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

/// One foreground colour drawn on one background colour, and the ratio it
/// must reach.
class ColourPair {
  /// Creates a pair named [name].
  const ColourPair(this.name, this.foreground, this.background, this.minimum);

  /// The roles of the two colours, for the failure message.
  final String name;

  /// The colour of the text, icon or line.
  final Color foreground;

  /// The colour it is drawn on.
  final Color background;

  /// The contrast ratio it must reach.
  final double minimum;

  /// The contrast ratio of the pair.
  double get ratio => contrastRatio(foreground, background);
}
