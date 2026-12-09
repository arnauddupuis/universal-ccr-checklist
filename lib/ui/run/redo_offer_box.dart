import 'package:material_ui/material_ui.dart';

import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../common/decimal_mark.dart';
import '../common/notice_box.dart';
import 'parts/part_texts.dart' show partNumber;

/// The box of the offer to redo the positive check, at the top of the run
/// screen (decision D86 (b); REQUIREMENTS.md, line 169: "We can offer to
/// redo the positive check").
///
/// ONE box in the style of an info ([NoticeBox] with the colours of the
/// info level), with one sentence and two buttons: "Go to the positive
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
    final shown = partNumber(delay.number, mark);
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
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(sizes.runScreenTouchTarget, sizes.runScreenTouchTarget),
      ),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: NoticeBox(
        key: const Key('redoOffer'),
        style: theme.extension<WarningLevelColours>()!.info,
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        text: texts.redoOffer(
          delayWords(texts, offer.delay, phoneDecimalMark(context)),
        ),
        action: Padding(
          padding: EdgeInsets.only(top: sizes.touchTargetSpacing),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: sizes.touchTargetSpacing,
            runSpacing: sizes.touchTargetSpacing,
            children: [
              FilledButton.tonal(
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
    );
  }
}
