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

import 'package:material_ui/material_ui.dart';

import '../../data/format/format_values.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/field_sizes.dart';
import '../../widgets/date_field/field_message_line.dart';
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

/// A line of the head of a screen of the units or of the cells, under its
/// title: a node of its own for the screen reader, so that the lines are
/// read in the order drawn, after the title (decision D56 (a)), never merged
/// into the node above them.
class HeadLine extends StatelessWidget {
  /// Says [text]; [textKey] is the key of its text.
  const HeadLine({super.key, required this.text, this.textKey});

  /// What it says.
  final String text;

  /// The key of the text, or null.
  final Key? textKey;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: Text(
      text,
      key: textKey,
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
}

/// The manufacture date of a cell as it was entered: a month alone
/// (YYYY-MM) or a day (YYYY-MM-DD), each in the words of its own text
/// (REQUIREMENTS.md, line 135; decision D56 (h)), or that it is not
/// entered.
String cellMadeText(AppLocalizations texts, ManufactureDate? made) =>
    switch (made) {
      null => texts.cellMadeUnknown,
      ManufactureDate(day: null) => texts.cellMadeOn(made.format()),
      _ => texts.cellMadeOnDay(made.format()),
    };

/// What is missing in a field, under it: a neutral line with an icon, never
/// in the red of the critical level (rule R5.28 of
/// docs/step-5/research/uiux.md; decision D44 (ad)), announced as it
/// appears (rule R3.19: shown in place). It has the look of the error under
/// a date field: both are drawn by [FieldMessageLine] (decision D56 (c)).
class FieldMessage extends StatelessWidget {
  /// Says [text].
  const FieldMessage({super.key, required this.text});

  /// What is missing.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: FieldMessageLine.padding,
    child: Semantics(liveRegion: true, child: FieldMessageLine(text: text)),
  );
}

/// The choices of a `RadioGroup`, put as its child: the group is read with
/// its [label] (the heading drawn above it, or the name of a hardware
/// option), and the [message] of what is missing in it, a [FieldMessage]
/// under the choices, is read with the group, in its node (decision D56
/// (g)).
class ChoiceGroup extends StatelessWidget {
  /// The [children] of a group named [label], with [message] under them.
  const ChoiceGroup({
    super.key,
    required this.label,
    required this.children,
    this.message,
  });

  /// The name of the group.
  final String label;

  /// The choices.
  final List<Widget> children;

  /// What is missing in the group, or null.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final said = message;
    // Not a container: the label joins the node of the group above it.
    return Semantics(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...children,
          if (said != null) FieldMessage(text: said),
        ],
      ),
    );
  }
}

/// The answer for one hardware option of a unit: its [name] above two
/// choices, "Fitted" and "Not fitted", each read with the name of its
/// option, the group read with that name (decision D56 (g)), and the
/// [message] of a missing answer under them.
class OptionChoice extends StatelessWidget {
  /// The answer [fitted] (null: none) for the option [optionKey] named
  /// [name].
  const OptionChoice({
    super.key,
    required this.optionKey,
    required this.name,
    required this.fitted,
    required this.onChanged,
    this.message,
  });

  /// The identifier of the option in its model file.
  final String optionKey;

  /// Its name, in the language of the application.
  final String name;

  /// The answer: true fitted, false not fitted, null none.
  final bool? fitted;

  /// A new answer.
  final ValueChanged<bool?> onChanged;

  /// What is missing, or null.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Read as the label of the group below.
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(name, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        RadioGroup<bool>(
          groupValue: fitted,
          onChanged: onChanged,
          child: ChoiceGroup(
            label: name,
            message: message,
            children: [
              RadioListTile<bool>(
                key: ValueKey('option:$optionKey:fitted'),
                value: true,
                title: Text(
                  texts.unitOptionFitted,
                  semanticsLabel: texts.unitOptionFittedOf(name),
                ),
              ),
              RadioListTile<bool>(
                key: ValueKey('option:$optionKey:notFitted'),
                value: false,
                title: Text(
                  texts.unitOptionNotFitted,
                  semanticsLabel: texts.unitOptionNotFittedOf(name),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A text field of a form with the [message] of what is missing in it, a
/// [FieldMessage] under it, read with the field in one node (decision D56
/// (g)).
class FieldWithMessage extends StatelessWidget {
  /// [field], with [message] under it.
  const FieldWithMessage({super.key, required this.field, this.message});

  /// The field.
  final Widget field;

  /// What is missing in it, or null.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final said = message;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          if (said != null) FieldMessage(text: said),
        ],
      ),
    );
  }
}

/// A button of the whole width of its screen, at least the height of a
/// touch target (rule R1.1), alone on its row (rule R1.5: two actions with
/// opposite outcomes are never side by side). [filled] for the main action
/// of a form; outlined otherwise. Never red (rule R5.28).
///
/// While its write runs ([running] true, decision D56 (e)), it is disabled,
/// so that a second touch writes nothing, and it shows that it runs: an
/// hourglass and [runningLabel] in place of its label (rule R1.7 of
/// docs/step-5/research/uiux.md: a touch is answered at once), read so by
/// the screen reader. [semanticsLabel] is what the screen reader reads in
/// place of [label], when the screen repeats the label for several things
/// ("Change cell 2").
class WideButton extends StatelessWidget {
  /// The button [label]; [onPressed] null draws it disabled.
  const WideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = false,
    this.semanticsLabel,
    this.running = false,
    this.runningLabel,
  }) : assert(!running || runningLabel != null);

  /// What it does (rule R4.4: named after its outcome).
  final String label;

  /// What a touch does.
  final VoidCallback? onPressed;

  /// Whether it is the main action of its screen.
  final bool filled;

  /// What the screen reader reads in place of [label], or null.
  final String? semanticsLabel;

  /// Whether its write runs.
  final bool running;

  /// What it says while its write runs ("Saving…").
  final String? runningLabel;

  @override
  Widget build(BuildContext context) {
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(double.infinity, sizes.minimumTouchTarget),
      ),
    );
    final Widget text = running
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ExcludeSemantics(child: Icon(Icons.hourglass_top)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  runningLabel!,
                  key: const Key('wideButtonRunning'),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          )
        : Text(
            label,
            textAlign: TextAlign.center,
            semanticsLabel: semanticsLabel,
          );
    final pressed = running ? null : onPressed;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: filled
          ? FilledButton(style: style, onPressed: pressed, child: text)
          : OutlinedButton(style: style, onPressed: pressed, child: text),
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
    // One node, the box's own, announced as it appears.
    return MergeSemantics(
      child: Semantics(liveRegion: true, child: NoticeBox(text: said)),
    );
  }
}

/// The guard of a form with input that is not saved (decision D44 (z);
/// rule R8.15 of docs/step-5/research/uiux.md: `PopScope`): while [dirty],
/// back asks whether to leave without saving, with two buttons named after
/// their outcomes on two rows, neither the default; a touch outside the
/// question keeps the form. When nothing was typed, back leaves at once.
///
/// While a save runs ([busy]), back waits: it neither leaves nor asks, so
/// that the diver never leaves believing that nothing was saved while it is
/// being written (decision D56 (e)); the form closes itself once the save
/// is kept.
class UnsavedFormGuard extends StatelessWidget {
  /// Guards [child] while [dirty] or [busy].
  const UnsavedFormGuard({
    super.key,
    required this.dirty,
    required this.child,
    this.busy = false,
  });

  /// Whether the form holds input that is not saved.
  final bool dirty;

  /// Whether a save runs.
  final bool busy;

  /// The form.
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !dirty && !busy,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop || busy) return;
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
