import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/format/format_values.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/field_sizes.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';
import '../common/refusal_texts.dart';
import '../common/write_outcome.dart';

/// The parts that the screens of the units and of the cells share (task I):
/// a heading, a message under a field, a button of full width, the outcome
/// of a write said in place, the guard of a form with input that is not
/// saved, and the words of a model, a cell type or an option.

/// A heading of a screen of the units: a node of its own for the screen
/// reader, which never takes the lines under it.
class UnitsHeader extends StatelessWidget {
  /// The heading [text].
  const UnitsHeader({super.key, required this.text});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Semantics(
      container: true,
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// What is missing in a field, under it: a neutral line with an icon, never
/// in the red of the critical level (rule R5.28 of
/// docs/step-5/research/uiux.md; decision D44 (ad)), announced as it
/// appears (rule R3.19: shown in place).
class FieldMessage extends StatelessWidget {
  /// Says [text].
  const FieldMessage({super.key, required this.text});

  /// What is missing.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(neutralIcon, color: theme.colorScheme.onSurface),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A button of the whole width of its screen, at least the height of a
/// touch target (rule R1.1), alone on its row (rule R1.5: two actions with
/// opposite outcomes are never side by side). [filled] for the main action
/// of a form; outlined otherwise. Never red (rule R5.28).
class WideButton extends StatelessWidget {
  /// The button [label]; [onPressed] null draws it disabled.
  const WideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  /// What it does (rule R4.4: named after its outcome).
  final String label;

  /// What a touch does.
  final VoidCallback? onPressed;

  /// Whether it is the main action of its screen.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(double.infinity, sizes.minimumTouchTarget),
      ),
    );
    final text = Text(label, textAlign: TextAlign.center);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: filled
          ? FilledButton(style: style, onPressed: onPressed, child: text)
          : OutlinedButton(style: style, onPressed: onPressed, child: text),
    );
  }
}

/// What a screen says, in place, for a write that ended without being kept:
/// the sentence of a refusal (`refusalText`), of a row that is gone
/// (`goneText`) or of a failure; nothing for a write that was kept. In a
/// neutral box with an icon, not in red (decision D44 (ad)), announced as
/// it appears.
///
/// [refusal] picks another sentence for a refusal where the write that was
/// refused says more than the shared sentence (map I, A6); null gives the
/// shared one.
String? outcomeText<T>(
  AppLocalizations texts,
  WriteOutcome<T>? outcome, {
  String? Function(DiverRefusal refusal)? refusal,
}) => switch (outcome) {
  null || WriteDone() => null,
  WriteRefused(refusal: final r) => refusal?.call(r) ?? refusalText(texts, r),
  WriteGone(:final kind) => goneText(texts, kind),
  WriteFailed() => texts.commonWriteFailed,
};

/// The box of [text] said in place under the action that caused it, or
/// nothing when [text] is null.
class OutcomeNotice extends StatelessWidget {
  /// Says [text], when it is not null.
  const OutcomeNotice({super.key, required this.text});

  /// What the write said, or null.
  final String? text;

  @override
  Widget build(BuildContext context) {
    final said = text;
    if (said == null) return const SizedBox.shrink();
    return Semantics(liveRegion: true, child: NoticeBox(text: said));
  }
}

/// The guard of a form with input that is not saved (decision D44 (z);
/// rule R8.15 of docs/step-5/research/uiux.md: `PopScope`): while [dirty],
/// back asks whether to leave without saving, with two buttons named after
/// their outcomes on two rows, neither the default; a touch outside the
/// question keeps the form. When nothing was typed, back leaves at once.
class UnsavedFormGuard extends StatelessWidget {
  /// Guards [child] while [dirty].
  const UnsavedFormGuard({super.key, required this.dirty, required this.child});

  /// Whether the form holds input that is not saved.
  final bool dirty;

  /// The form.
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !dirty,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) return;
      unawaited(_ask(context));
    },
    child: child,
  );

  Future<void> _ask(BuildContext context) async {
    final navigator = Navigator.of(context);
    final leave = await askToLeave(context);
    if (leave && navigator.mounted) navigator.pop();
  }

  /// Asks whether to leave the form without saving; true to leave.
  static Future<bool> askToLeave(BuildContext context) async {
    final texts = AppLocalizations.of(context);
    final answer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(texts.unitFormLeaveQuestion),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton(
                key: const Key('formStay'),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(texts.unitFormStay, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                key: const Key('formLeave'),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(texts.unitFormLeave, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
    return answer ?? false;
  }
}

/// The name of the model of [unit]: its name in the language of the
/// application, "not decided yet", or that it cannot be read (decision D43
/// (t)).
String unitModelName(
  BuildContext context,
  AppLocalizations texts,
  UnitSummary unit,
) => switch (unit.modelName) {
  null => texts.homeModelNotReadable,
  Known(:final value) => inLanguage(context, value, null),
  Undecided() => texts.homeNameNotDecided,
};

/// The name of a cell type, or "not decided yet", or that the installed
/// application no longer ships it.
String cellTypeName(
  BuildContext context,
  AppLocalizations texts,
  Decided<LocalizedText>? name,
) => switch (name) {
  null => texts.homeCellTypeNotShipped,
  Known(:final value) => inLanguage(context, value, null),
  Undecided() => texts.homeNameNotDecided,
};

/// The name of the hardware option [key], named [name] by the model file:
/// "not decided yet" when its sheet leaves it open, its identifier when no
/// file names it now (decision D43 (t)).
String optionName(
  BuildContext context,
  AppLocalizations texts,
  String key,
  Decided<LocalizedText>? name,
) => switch (name) {
  null => texts.unitOptionNameUnknown(key),
  Known(:final value) => inLanguage(context, value, null),
  Undecided() => texts.homeNameNotDecided,
};
