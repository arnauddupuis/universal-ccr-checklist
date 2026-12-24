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

import '../../core/numbers/decimal_formatter.dart';
import '../../l10n/app_localizations.dart';
import '../../rules/redo_offer.dart' show RedoDelay, RedoDelayUnit, RedoOffer;
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../common/decimal_mark.dart';
import '../common/notice_box.dart';

/// The box of the offer to redo the positive check, at the top of the run
/// screen (decision D86 (b); REQUIREMENTS.md, line 169: "We can offer to
/// redo the positive check").
///
/// ONE box in the style of an info ([NoticeBox] with the colours of the
/// info level, its buttons under it on the same colours), with one
/// sentence and two buttons, both drawn as the two actions of the other
/// information box of the application, the notice of the notifications on
/// the screen of a unit (`ReminderPermissionNotice`): text buttons of the
/// theme at the end of the box, side by side, one under the other when
/// they do not fit (decision D88 (b), round K10 (b): a tonal button, grey
/// on the blue box, read as a button that cannot be touched); each at least
/// the touch target of the run screen. The buttons: "Go to the positive
/// check" ([onGo]) and "Not now" ([onNotNow]). The sentence says only what
/// line 169 says: that the checklist was last changed the delay of the rule
/// ago or more (the number and the unit of the run's own cell types file,
/// [RedoOffer.delay], never a number of the code), that the earlier ticks
/// stay as they are, and that the positive check can be done again.
///
/// It changes nothing: neither the box nor its buttons save anything.
///
/// A screen reader hears the sentence once when the box appears (the box
/// is a live region), then its two buttons.
class RedoOfferBox extends StatelessWidget {
  /// The box of [offer].
  const RedoOfferBox({
    super.key,
    required this.offer,
    required this.onGo,
    required this.onNotNow,
  });

  /// The offer, as the rule made it.
  final RedoOffer offer;

  /// "Go to the positive check".
  final VoidCallback onGo;

  /// "Not now".
  final VoidCallback onNotNow;

  /// [delay] in words: its number with the decimal mark of the phone, and
  /// its unit.
  static String delayWords(
    AppLocalizations texts,
    RedoDelay delay,
    String mark,
  ) {
    // All its decimals, never rounded (plan, default P4), as the parts of
    // the timers show a duration of the file (a file of
    // lib/ui/run/parts/ is imported by the route only).
    final shown = formatDecimal(
      delay.number,
      decimalMark: mark,
      decimals: delay.number.scale,
      display: DecimalDisplay.exact,
    );
    return switch (delay.unit) {
      RedoDelayUnit.seconds => texts.timerSeconds(shown),
      RedoDelayUnit.minutes => texts.timerMinutes(shown),
      RedoDelayUnit.hours => texts.redoHours(shown),
    };
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes = theme.extension<FieldSizes>()!;
    final info = theme.extension<WarningLevelColours>()!.info;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(sizes.runScreenTouchTarget, sizes.runScreenTouchTarget),
      ),
    );
    // The sentence is the text of a [NoticeBox] in the colours of the info
    // level; the buttons are under it on the same colours and the same band,
    // so that the two read as one box. When the screen gives the box less
    // height than it needs (the largest text sizes), the sentence scrolls
    // inside it and the buttons stay whole in view.
    return Semantics(
      key: const Key('redoOffer'),
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: Scrollbar(
                thumbVisibility: true,
                child: SingleChildScrollView(
                  key: const Key('redoOfferScroll'),
                  child: NoticeBox(
                    style: info,
                    margin: EdgeInsets.zero,
                    text: texts.redoOffer(
                      delayWords(texts, offer.delay, phoneDecimalMark(context)),
                    ),
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: info.container,
                border: Border(left: BorderSide(color: info.accent, width: 4)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: sizes.touchTargetSpacing,
                  runSpacing: sizes.touchTargetSpacing,
                  children: [
                    TextButton(
                      key: const Key('redoGo'),
                      style: style,
                      onPressed: onGo,
                      child: Text(texts.redoGoToCheck),
                    ),
                    TextButton(
                      key: const Key('redoNotNow'),
                      style: style,
                      onPressed: onNotNow,
                      child: Text(texts.redoNotNow),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
