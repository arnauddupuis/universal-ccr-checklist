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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/numbers/typed_decimal_parser.dart';
import '../../data/format/format_model.dart' show FormatUnit, Tick;
import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/app_navigation.dart';
import '../../theme/field_sizes.dart';
import '../../widgets/date_field/date_field.dart' show DateFieldMessage;
import '../../widgets/date_field/field_message_line.dart';
import '../common/notice_box.dart';
import '../common/write_outcome.dart';
import 'run_texts.dart';
import 'run_write_queue.dart';

/// The most digits a number field takes before its decimal mark: an
/// engineering bound of the field (decision D5), not a value of the
/// domain. A longer number is kept as typed, as "not a number yet", and a
/// number the database cannot store is refused by the repository
/// (`SaveRefusedNotStorable`), which the field says.
const int runFieldIntegerDigits = 9;

/// The decimals a number takes when its value gives none (decision D21).
const int runFieldDefaultDecimals = 2;

/// The number of decimals of a field of a run that cuts the extra decimals
/// of a correctly formatted number, silently, in place of refusing it.
///
/// It is NOT [runFieldDefaultDecimals], an engineering rule (decision D21):
/// it is Arnaud's words. His answer U3 of
/// docs/step-7/questions-for-arnaud.md: "Refuse and show a message. The
/// exception is the correclty formatted number with 2 decimal, we should
/// just silently drop the extra decimal and accept the value."; and his
/// "yes" to FU9 there ("the field takes 2 decimals and you type 10.2399. The
/// application keeps 10.23 (cut, not rounded) and shows no message."). A
/// field that takes another number of decimals (a checklist file may say
/// so) refuses as before: his words name 2 only.
const int runFieldDecimalsCutSilently = 2;

/// Saves what a field holds, and gives how the save ended.
typedef RunFieldSave<T> = Future<WriteOutcome<SaveOutcome>> Function(T value);

/// The judgements placed on one thing (a value, a step, a timer, the run),
/// one box each, in the order of the list it is given, drawn as the view
/// says them (decisions D37, D61 (f)): a warning in the colours of its level
/// with the word of its level first, its text in the normal colour of the
/// box; "at least" its level; "not judged" in a neutral box. Nothing is
/// drawn when there is nothing.
///
/// It sorts nothing itself: the fields of a value give it the judgements
/// of their slot in the order of the view, while a line of the worksheet
/// gives it the boxes of all its cells already sorted, the most serious
/// first (decision D84; `WorksheetPart` in parts/worksheet_part.dart).
class RunJudgements extends StatelessWidget {
  /// The boxes of [judgements].
  const RunJudgements({super.key, required this.judgements});

  /// What the view placed there.
  final List<RunJudgementView> judgements;

  @override
  Widget build(BuildContext context) {
    if (judgements.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final judgement in judgements)
          Builder(
            builder: (context) {
              final (text, level) = judgementBox(context, judgement);
              return NoticeBox(
                text: text,
                style: level == null ? null : levelStyle(context, level),
                margin: const EdgeInsets.only(top: 8),
              );
            },
          ),
      ],
    );
  }
}

/// One neutral line of the run screen under a field or a row: what is
/// missing, not saved, not a number yet, not decided (decision D56 (c):
/// never in red).
class RunMessage extends StatelessWidget {
  /// Says [text].
  const RunMessage(this.text, {super.key});

  /// What it says.
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: FieldMessageLine(text: text),
  );
}

/// The words of [trouble] under a field.
String troubleText(AppLocalizations texts, RunSaveTrouble trouble) =>
    switch (trouble) {
      RunSaveTrouble.failed => texts.runNotSaved,
      RunSaveTrouble.notStorable => texts.runNotSavedNotStorable,
      RunSaveTrouble.closed => texts.runNotSavedClosed,
      RunSaveTrouble.cellsAtDate => texts.runNotSaved,
    };

/// What a field says of its requirement before any touch: "Required" in
/// words (rule R3.7 of docs/step-5/research/uiux.md), "Optional", or the
/// question when the sheet has not decided it. The ONE place that chooses
/// these words, for every field of a value of the run screen (the plain
/// field and the bare field of the worksheet alike).
///
/// A required value of a [step] whose tick is KNOWN to be optional and
/// which is not passed (not answered, failed or skipped) is required only
/// once the step is ticked (REQUIREMENTS.md, line 84: "A mandatory value of
/// an optional step is needed only when the step is ticked."; decision D73
/// (d)): "Required" alone stays for a value of a mandatory step, of a step
/// whose tick is not decided, of an optional step that is passed, and of a
/// row with no tick (a header; [step] null).
///
/// Said only while the value is missing (decision D76 (b)): a field that
/// [holdsValue] (a number, a text) says nothing of its requirement, neither
/// drawn nor read, and null is returned; the words come back when the field
/// is emptied. A text that is not yet a number is not a value: the number
/// field keeps its requirement, and its own line "not a number yet".
String? requirementText(
  AppLocalizations texts,
  Decided<bool> required, {
  RunStepView? step,
  bool holdsValue = false,
}) => switch (required) {
  _ when holdsValue => null,
  Known(value: true)
      when step != null &&
          step.tick == const Known<Tick>(Tick.optional) &&
          step.state != AnswerState.passed =>
    texts.runRequiredOnceTicked,
  Known(value: true) => texts.runRequired,
  Known(value: false) => texts.runOptional,
  Undecided(:final question) => texts.runRequiredNotDecided(question),
};

/// The style of the text of the run screen: `bodyLarge` (rule R8.20) in the
/// colour of the text, which holds 7:1 on the surface (rule R2.2).
TextStyle? runTextStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.bodyLarge?.copyWith(
    color: theme.colorScheme.onSurface,
  );
}

/// The decoration of a field of the run screen: its label drawn as a
/// widget, so that it wraps (decision D56 (g)), in the colour of the text,
/// or no label at all for a field that its part names beside it (decision
/// D72 (b)); its unit after it; at least the height of a target of the run
/// screen.
InputDecoration runFieldDecoration(
  BuildContext context, {
  required String? label,
  String? unit,
  Widget? error,
}) {
  final style = runTextStyle(context);
  final target = Theme.of(context)
      .extension<FieldSizes>()!
      .runScreenTouchTarget;
  return InputDecoration(
    label: label == null
        ? null
        : ExcludeSemantics(child: Text(label, style: style)),
    // An icon at the end, not `suffix`: a suffix is drawn only once the
    // field has the focus or a text, and the unit must be read before
    // anything is typed (map of M5, C.2, item 2).
    suffixIcon: unit == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(start: 8, end: 12),
            child: Center(
              widthFactor: 1,
              child: ExcludeSemantics(child: Text(unit, style: style)),
            ),
          ),
    border: const OutlineInputBorder(),
    constraints: BoxConstraints(minHeight: target),
    error: error,
  );
}

/// The one number field of the application on the run screen (decisions
/// D34, D61 (b), (c), (f); map of M5, C.2, item 2):
///
/// - it shows what the view stores: a number with the decimal mark of the
///   phone's region, a text kept as typed, or nothing;
/// - it SAVES AT EVERY CHANGE, through the queue of the screen: a number
///   with no text; a text that is not a number yet ("9," on the way to
///   "9,5"), exactly as typed, with no number (it is then judged as
///   missing, and the field says "not a number yet" once it loses the
///   focus); nothing when it is emptied;
/// - a millivolt field takes no minus sign (decision D61 (c)): a minus
///   typed is dropped as it is typed; a text pasted with a minus is kept as
///   pasted, as a text that is not a number (`_RunNumberInput`);
/// - a read that comes back never replaces what is typed while the field
///   has the focus, nor while a save of it runs;
/// - a save that fails keeps what is typed and says "not saved" under it,
///   in the neutral style;
/// - under it: whether it is required, in words, before any touch;
///   "missing" only where the view says that it stops a completion
///   ([RunValueSlot.blocksCompletion]); and every judgement placed on its
///   slot ([RunValueSlot.judgements]), shown once the field loses the
///   focus, so that no warning shows for a number half typed (rule R3.18);
/// - [bare] (a part that names the field and draws the judgements of its
///   slot itself, decision D72 (b)): no label inside the field and no
///   judgement under it; read only, the value with its unit alone, nothing
///   drawn when nothing is stored. What a screen reader hears is the same;
/// - [labelAbove] (the worksheet of the run screen when no part draws it):
///   its label drawn above the field, never inside it (decision D72 (b)).
class RunNumberField extends StatefulWidget {
  /// The field of [slot], typed as [spec].
  const RunNumberField({
    super.key,
    required this.slot,
    required this.spec,
    required this.label,
    required this.spokenName,
    required this.readOnly,
    required this.save,
    this.bare = false,
    this.labelAbove = false,
    this.step,
  });

  /// What is stored, what is judged.
  final RunValueSlot slot;

  /// The tick and the state of the step of the row of the field, or null
  /// for a row with no tick: what it says of its requirement depends on
  /// them ([requirementText]; decision D73 (d)).
  final RunStepView? step;

  /// Its unit, its decimals, its requirement.
  final RunNumberSpec spec;

  /// The label drawn in the field.
  final String label;

  /// What a screen reader reads as the name of the field: the step, the
  /// cell and the label.
  final String spokenName;

  /// Shows what is stored, with no input.
  final bool readOnly;

  /// Saves a number (with no text), a text that is not a number yet (with
  /// no number), or nothing.
  final RunFieldSave<(ExactDecimal?, String?)> save;

  /// Drawn with no label inside it and no judgement under it, for a part
  /// that draws them (`RunNumberFieldForm.bare`).
  final bool bare;

  /// Its label drawn above the field, not inside it.
  final bool labelAbove;

  /// Whether the field refuses a minus sign: a millivolt field (decision
  /// D61 (c)).
  bool get refusesMinus => switch (spec.unit) {
    RunUnitOfFile(unit: FormatUnit.millivolts) => true,
    _ => false,
  };

  @override
  State<RunNumberField> createState() => _RunNumberFieldState();
}

class _RunNumberFieldState extends State<RunNumberField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  bool _shown = false;

  /// What the field last showed of the view, or what the diver last typed
  /// (the entry the save of it stores): only a read that brings something
  /// else is shown.
  RunEntry? _seen;

  /// What the field held before each change the diver typed since a read
  /// last showed what he typed: a read that brings one of them is a read
  /// made before the last save of the field ended (a stale read), and is not
  /// shown (docs/step-7/reviews/m5/wave-2-review-s-state.md, "Should" 3).
  /// Only this field writes its value, so no other read brings them back.
  final List<RunEntry> _superseded = [];
  int _running = 0;
  int _asked = 0;
  RunSaveTrouble? _trouble;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The first text needs the decimal mark of the phone, which the
    // context gives.
    if (!_shown) {
      _shown = true;
      _seen = widget.slot.entry;
      _controller.text = _stored();
    }
  }

  @override
  void didUpdateWidget(RunNumberField old) {
    super.didUpdateWidget(old);
    // Another unit (the Metric or Imperial setting changed): what was typed
    // before reads in another unit, and no earlier entry stands for it.
    if (old.spec != widget.spec) _superseded.clear();
    _showStored();
  }

  void _focusChanged() {
    _showStored();
    setState(() {});
  }

  /// What the view stores, as the field shows it.
  String _stored() => switch (widget.slot.entry) {
    RunEntryNumber(:final number) => shownNumber(context, number),
    RunEntryTyping(:final text) => text,
    _ => '',
  };

  /// Shows what the view stores in place of what is typed, unless the field
  /// has the focus or a save of it runs, or the view brings nothing new
  /// since the diver typed: what the diver types is never replaced by a
  /// read (map of M5, C.2), nor by a read that came before the save of it.
  /// A number shown with the other decimal mark, or with other zeros at its
  /// end, is the same number and is left as typed.
  void _showStored() {
    if (_focus.hasFocus || _running > 0) return;
    final entry = widget.slot.entry;
    if (_sameEntry(entry, _seen)) {
      // The view holds what the field shows: the reads that follow come
      // after the saves of the field.
      _superseded.clear();
      return;
    }
    if (_superseded.any((old) => _sameEntry(old, entry))) return;
    _seen = entry;
    _superseded.clear();
    final typed = _parse(_controller.text).value;
    if (entry is RunEntryNumber && typed != null) {
      if (typed.compareTo(entry.number) == 0) return;
    }
    final stored = _stored();
    if (_controller.text != stored) _controller.text = stored;
  }

  /// The decimals the field takes: those of the file, else the
  /// application's own rule (decision D21).
  int get _maxDecimals => widget.spec.maxDecimals ?? runFieldDefaultDecimals;

  TypedDecimalResult _parse(String text) => parseTypedDecimal(
    text,
    maxIntegerDigits: runFieldIntegerDigits,
    maxDecimals: _maxDecimals,
    allowNegative: !widget.refusesMinus,
  );

  /// Whether the field cuts the extra decimals of a correctly formatted
  /// number as it is typed ([runFieldDecimalsCutSilently]).
  bool get _cutsExtraDecimals => _maxDecimals == runFieldDecimalsCutSilently;

  /// [text] with its extra decimals cut, or null to leave it as it is.
  String? _cut(String text) => cutExtraDecimals(
    text,
    maxIntegerDigits: runFieldIntegerDigits,
    maxDecimals: _maxDecimals,
    allowNegative: !widget.refusesMinus,
  );

  /// Why [text], kept as typed, is not a number: more decimals than the
  /// field takes is said as such (docs/step-7/reviews/m5/
  /// wave-2-review-s-state.md, "Should" 7); anything else is "not a number
  /// yet". Both are counted as missing. In a field that cuts the extra
  /// decimals ([_cutsExtraDecimals]), a typed number never holds more than
  /// it takes; "too many decimals" is then said only of a text kept as typed
  /// before the cut existed, which is stored with no number.
  ///
  /// A text with a minus in a field that takes no minus sign (a text pasted
  /// with one, kept as pasted: the review of round D, S2) is "not a number
  /// yet" also when it has extra decimals ("-13.004"): fewer decimals would
  /// not make it a number this field takes.
  String _notANumberText(AppLocalizations texts, String text) =>
      switch (_parse(text).refusal) {
        _ when widget.refusesMinus && text.contains('-') => texts.runNotANumber,
        TypedDecimalRefusal.tooManyDecimals => texts.runTooManyDecimals(
          _maxDecimals.toString(),
        ),
        _ => texts.runNotANumber,
      };

  void _changed(String text) {
    final parsed = _parse(text);
    final (ExactDecimal?, String?) value = text.isEmpty
        ? (null, null)
        : (parsed.value, parsed.isAccepted ? null : text);
    // What the field held before is now an older entry; what the save
    // stores is what the field shows (the reviewer's fix, "Should" 3: the
    // entry built from what was typed, not the view's entry of the moment).
    final before = _seen;
    if (before != null && !_superseded.any((e) => _sameEntry(e, before))) {
      _superseded.add(before);
    }
    _seen = switch (value) {
      (final ExactDecimal number, _) => RunEntryNumber(number),
      (null, final String typed) => RunEntryTyping(typed),
      (null, null) => const RunEntryEmpty(),
    };
    unawaited(_save(value));
  }

  /// Whether [a] and [b] hold the same thing: a number is the same number
  /// with other zeros at its end.
  static bool _sameEntry(RunEntry? a, RunEntry? b) => switch ((a, b)) {
    (RunEntryNumber(number: final x), RunEntryNumber(number: final y)) =>
      x.compareTo(y) == 0,
    _ => a == b,
  };

  Future<void> _save((ExactDecimal?, String?) value) async {
    final asked = ++_asked;
    setState(() => _running++);
    final outcome = await widget.save(value);
    if (!mounted) return;
    setState(() {
      _running--;
      // The writes of the screen end in the order they were asked: the
      // last one says how what is typed now was kept.
      if (asked == _asked) _trouble = troubleOf(outcome);
    });
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final slot = widget.slot;
    // The Metric or Imperial setting not chosen yet (decision D65 (f)).
    final settingNotChosen = switch (widget.spec.unit) {
      RunUnitNotDecided(why: WaitsFor(question: unitsSettingNotChosenKey)) =>
        true,
      _ => false,
    };
    final style = runTextStyle(context);
    if (widget.readOnly) {
      // Kept as typed, with no unit: no unit was chosen when it was typed.
      final unit = settingNotChosen ? null : unitText(texts, widget.spec.unit);
      final stored = _stored();
      final shown = stored.isEmpty
          ? ''
          : (unit == null ? stored : texts.runNumberWithUnit(stored, unit));
      final value = stored.isEmpty ? texts.runNoValue : shown;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.bare && shown.isEmpty)
            // Nothing drawn when nothing is stored (decision D72 (b)): no
            // text that could read as a value; a screen reader hears the
            // label and "nothing entered", as in the labelled form.
            Semantics(
              key: const Key('runNumberFieldEmpty'),
              label: labelledValue(texts, widget.label, value),
              child: const SizedBox(width: double.infinity),
            )
          else if (widget.bare)
            // The value alone, with its unit; a screen reader hears the
            // label and the value, as in the labelled form.
            Text(
              shown,
              key: const Key('runNumberFieldValue'),
              style: style,
              semanticsLabel: labelledValue(texts, widget.label, value),
            )
          else
            MergeSemantics(
              child: Text(
                labelledValue(texts, widget.label, value),
                style: style,
              ),
            ),
          if (slot.entry case RunEntryTyping(:final text))
            RunMessage(_notANumberText(texts, text)),
          if (!widget.bare) RunJudgements(judgements: slot.judgements),
        ],
      );
    }
    final unit = unitText(texts, widget.spec.unit);
    final unitNotDecided = widget.spec.unit is RunUnitNotDecided;
    final focused = _focus.hasFocus;
    // What the field shows is saved at each change (`_changed`): a number
    // in it is the value, and the requirement is no longer said (decision
    // D76 (b)); a text that is not a number yet is not a value.
    final requirement = requirementText(
      texts,
      widget.spec.required,
      step: widget.step,
      holdsValue:
          _controller.text.isNotEmpty && _parse(_controller.text).value != null,
    );
    final typedNotANumber =
        _controller.text.isNotEmpty && !_parse(_controller.text).isAccepted;
    final trouble = _trouble;
    final messages = [
      if (trouble != null) troubleText(texts, trouble),
      if (!focused && typedNotANumber) _notANumberText(texts, _controller.text),
      if (!focused && slot.blocksCompletion) texts.runMissing,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.labelAbove && !widget.bare)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(widget.label, style: style),
            ),
          ),
        DateFieldMessage.neutralTheme(
          context,
          child: DateFieldMessage.readWithField(
            name: [widget.spokenName, ?unit, ?requirement].join(', '),
            message: messages.isEmpty ? null : messages.join(' '),
            field: TextField(
              controller: _controller,
              focusNode: _focus,
              keyboardType: TextInputType.numberWithOptions(
                decimal: true,
                signed: !widget.refusesMinus,
              ),
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              // ONE formatter for the minus and the cut, so that no order of
              // two formatters can change what a text becomes (the review
              // of round D, S1). The cut happens as the diver types, before
              // the save: what the field shows is always what is saved and
              // judged.
              inputFormatters: [
                if (widget.refusesMinus || _cutsExtraDecimals)
                  _RunNumberInput(
                    refusesMinus: widget.refusesMinus,
                    cut: _cutsExtraDecimals ? _cut : null,
                  ),
              ],
              onChanged: _changed,
              onSubmitted: (_) => focusNextField(_focus),
              style: style,
              decoration: runFieldDecoration(
                context,
                label: widget.bare || widget.labelAbove ? null : widget.label,
                // A unit not decided is a sentence: under the field, where
                // it wraps, not beside it, where it would leave no room to
                // type.
                unit: unitNotDecided ? null : unit,
              ),
            ),
          ),
        ),
        if (unitNotDecided && unit != null)
          ExcludeSemantics(child: RunMessage(unit)),
        if (settingNotChosen) const RunOpenSettings(),
        if (requirement != null)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(requirement, style: style),
            ),
          ),
        for (final message in messages)
          ExcludeSemantics(child: RunMessage(message)),
        if (!focused && !widget.bare)
          RunJudgements(judgements: slot.judgements),
      ],
    );
  }
}

/// What a number field of a run does to each edit, as the diver types or
/// pastes, in this order:
///
/// 1. In a field that takes no minus sign (a millivolt field, decision D61
///    (c)), a minus TYPED is dropped: an edit that puts in minus signs only
///    is undone, and nothing else is done to it, so the key saves nothing.
///    Any other edit that brings a minus (a text pasted with one, as
///    "-13.00", or a minus inside a pasted text) goes on as it is: the
///    parser refuses it, the field keeps it with the line of a text that is
///    not a number, and the value counts as missing (the review of round D,
///    S2: a pasted minus used to be dropped and the rest taken as a positive
///    number, with nothing said).
/// 2. With [cut] ([runFieldDecimalsCutSilently]), the extra decimals of a
///    correctly formatted number are cut, with no message: the field then
///    holds the number that is saved, never the longer one. A number cut to
///    a negative zero ("-0.009" gives "-0.00") loses its minus too, so that
///    the field shows the number that is stored, 0.00 (the review of round
///    D, S3). The cut never takes a text with a minus in a field that takes
///    no minus sign, so the two steps never act on the same text.
///
/// Any other text goes through as typed, and the field says what it says.
class _RunNumberInput extends TextInputFormatter {
  _RunNumberInput({required this.refusesMinus, required this.cut});

  /// Whether a typed minus is dropped.
  final bool refusesMinus;

  /// The text cut, or null to leave it; null for a field that cuts nothing.
  final String? Function(String text)? cut;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (refusesMinus) {
      final (at, putIn) = _putIn(oldValue, newValue);
      if (putIn.isNotEmpty && putIn.replaceAll('-', '').isEmpty) {
        final text = newValue.text;
        return TextEditingValue(
          text: text.substring(0, at) + text.substring(at + putIn.length),
          selection: TextSelection.collapsed(offset: at),
        );
      }
    }
    final cutText = cut?.call(newValue.text);
    if (cutText == null) return newValue;
    // A negative zero, every digit of the number cut a 0: shown with no
    // minus, as the number stored.
    final negativeZero =
        cutText.startsWith('-') &&
        cutText.substring(1).replaceAll(RegExp('[0.,]'), '').isEmpty;
    final shown = negativeZero ? cutText.substring(1) : cutText;
    final dropped = negativeZero ? 1 : 0;
    int within(int offset) => (offset - dropped).clamp(0, shown.length);
    final selection = newValue.selection;
    return TextEditingValue(
      text: shown,
      selection: selection.isValid
          ? selection.copyWith(
              baseOffset: within(selection.baseOffset),
              extentOffset: within(selection.extentOffset),
            )
          : TextSelection.collapsed(offset: shown.length),
    );
  }

  /// Where the edit from [before] to [after] put text in, and the text it
  /// put in: what replaced the selection of [before] when [after] reads so
  /// (a key typed at the cursor, a paste over a selection); else what lies
  /// between the start and the end that the two texts share.
  static (int, String) _putIn(TextEditingValue before, TextEditingValue after) {
    final old = before.text, now = after.text;
    final selection = before.selection;
    if (selection.isValid && selection.end <= old.length) {
      final start = selection.start, end = selection.end;
      final kept = old.length - end;
      if (now.length >= start + kept &&
          now.startsWith(old.substring(0, start)) &&
          now.endsWith(old.substring(end))) {
        return (start, now.substring(start, now.length - kept));
      }
    }
    final shortest = old.length < now.length ? old.length : now.length;
    var head = 0;
    while (head < shortest && old.codeUnitAt(head) == now.codeUnitAt(head)) {
      head++;
    }
    var tail = 0;
    while (tail < shortest - head &&
        old.codeUnitAt(old.length - 1 - tail) ==
            now.codeUnitAt(now.length - 1 - tail)) {
      tail++;
    }
    return (head, now.substring(head, now.length - tail));
  }
}

/// A text field of the run screen: a text value of a row, a text of the
/// header (the diver, the location, the buddy) or the free notes. It saves
/// at every change through the queue of the screen; a read that comes back
/// never replaces what is typed while it has the focus or a save of it
/// runs; a save that fails keeps what is typed and says "not saved".
class RunTextField extends StatefulWidget {
  /// The field showing [stored].
  const RunTextField({
    super.key,
    required this.stored,
    required this.label,
    required this.spokenName,
    required this.readOnly,
    required this.save,
    this.requirement,
    this.step,
    this.missing = false,
    this.judgements = const [],
    this.multiline = false,
  });

  /// What the view stores; null for nothing.
  final String? stored;

  /// The label drawn in the field.
  final String label;

  /// What a screen reader reads as its name.
  final String spokenName;

  /// Shows what is stored, with no input.
  final bool readOnly;

  /// Saves the text as typed.
  final RunFieldSave<String> save;

  /// Whether it is required, as the sheet says; null to say nothing. Its
  /// words are those of [requirementText], said only while the field holds
  /// no text (decision D76 (b)).
  final Decided<bool>? requirement;

  /// The tick and the state of the step of the row of the field, or null
  /// for a row with no tick ([requirementText]).
  final RunStepView? step;

  /// Whether the view says that it stops a completion.
  final bool missing;

  /// What the view placed on it.
  final List<RunJudgementView> judgements;

  /// Whether it takes several lines: the free notes.
  final bool multiline;

  @override
  State<RunTextField> createState() => _RunTextFieldState();
}

class _RunTextFieldState extends State<RunTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.stored ?? '',
  );
  final FocusNode _focus = FocusNode();

  /// What the field last showed of the view, or what the diver last typed:
  /// only a read that brings something else is shown. Nothing and an empty
  /// text are the same.
  late String _seen = widget.stored ?? '';

  /// What the field held before each change the diver typed since a read
  /// last showed what he typed: a read that brings one of them was made
  /// before the last save of the field ended (a stale read), and is not
  /// shown (as in [RunNumberField]).
  final List<String> _superseded = [];
  int _running = 0;
  int _asked = 0;
  RunSaveTrouble? _trouble;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  void _focusChanged() {
    _showStored();
    setState(() {});
  }

  @override
  void didUpdateWidget(RunTextField old) {
    super.didUpdateWidget(old);
    _showStored();
  }

  void _showStored() {
    if (_focus.hasFocus || _running > 0) return;
    final stored = widget.stored ?? '';
    if (stored == _seen) {
      _superseded.clear();
      return;
    }
    if (_superseded.contains(stored)) return;
    _seen = stored;
    _superseded.clear();
    if (_controller.text != stored) _controller.text = stored;
  }

  Future<void> _changed(String text) async {
    if (!_superseded.contains(_seen)) _superseded.add(_seen);
    _seen = text;
    final asked = ++_asked;
    setState(() => _running++);
    final outcome = await widget.save(text);
    if (!mounted) return;
    setState(() {
      _running--;
      if (asked == _asked) _trouble = troubleOf(outcome);
    });
  }

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = runTextStyle(context);
    if (widget.readOnly) {
      final stored = widget.stored;
      return MergeSemantics(
        child: Text(
          labelledValue(
            texts,
            widget.label,
            stored == null || stored.isEmpty ? texts.runNoValue : stored,
          ),
          style: style,
        ),
      );
    }
    final focused = _focus.hasFocus;
    final trouble = _trouble;
    // What the field shows is saved at each change (`_changed`). A text of
    // spaces only is missing, as the rules count it (lib/rules/
    // completion.dart, `_hasText`).
    final required = widget.requirement;
    final requirement = required == null
        ? null
        : requirementText(
            texts,
            required,
            step: widget.step,
            holdsValue: _controller.text.trim().isNotEmpty,
          );
    final messages = [
      if (trouble != null) troubleText(texts, trouble),
      if (!focused && widget.missing) texts.runMissing,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DateFieldMessage.neutralTheme(
          context,
          child: DateFieldMessage.readWithField(
            name: [widget.spokenName, ?requirement].join(', '),
            message: messages.isEmpty ? null : messages.join(' '),
            field: TextField(
              controller: _controller,
              focusNode: _focus,
              keyboardType: widget.multiline
                  ? TextInputType.multiline
                  : TextInputType.text,
              textCapitalization: TextCapitalization.sentences,
              // The free notes take several lines: their key writes a new
              // line. Every other field moves on to the next field.
              textInputAction: widget.multiline
                  ? TextInputAction.newline
                  : TextInputAction.next,
              onSubmitted: widget.multiline
                  ? null
                  : (_) => focusNextField(_focus),
              minLines: 1,
              maxLines: widget.multiline ? null : 1,
              onChanged: (text) => unawaited(_changed(text)),
              style: style,
              decoration: runFieldDecoration(context, label: widget.label),
            ),
          ),
        ),
        if (requirement != null)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(requirement, style: style),
            ),
          ),
        for (final message in messages)
          ExcludeSemantics(child: RunMessage(message)),
        if (!focused) RunJudgements(judgements: widget.judgements),
      ],
    );
  }
}

/// What the action key of the keyboard does on a field of the run screen
/// (docs/step-7/reviews/m5/wave-2-review-s-a11y.md, "Should" 4): the focus
/// moves on to the next field that takes text, in the order a diver reads
/// the screen (from the top, then from the start of the line), skipping the
/// boxes and the buttons between them; on the last field it leaves the
/// field and the keyboard closes, as "done" does. The list of the run is
/// not lazy, so every field of the screen is there to take the focus.
void focusNextField(FocusNode from) {
  final here = from.rect;
  FocusNode? next;
  for (final node in from.nearestScope?.traversalDescendants ?? <FocusNode>[]) {
    if (node == from || !_takesText(node)) continue;
    final rect = node.rect;
    if (!_before(here, rect)) continue;
    if (next == null || _before(rect, next.rect)) next = node;
  }
  if (next == null) {
    from.unfocus();
  } else {
    next.requestFocus();
  }
}

/// Lets the field that has the focus go, before the run screen opens a
/// sheet, a menu or a dialog above itself (decision D76 (a)): the sheet of
/// the other answers of a row, the menu of the bar and its dialogs, the
/// date picker, the big button and what it opens.
///
/// A route put above the screen keeps the field that had the focus, and
/// gives it the focus back when it is taken off; a text field that takes
/// the focus brings ITSELF into view after the frame
/// (`EditableText._handleFocusChanged`, the cause found in the round K5:
/// docs/step-7/reviews/m5/round-k5-part-2-report.md, (b)). On a device, the
/// list then scrolled back to that field, 400 px or more away, when the
/// sheet of a row closed (docs/step-7/trip-release-package-2.md, "WHAT
/// STILL LOOKS WRONG", 1). Nothing typed is lost: every field of the run
/// screen saves what it holds at each change (the `onChanged` of
/// [RunNumberField] and [RunTextField], of the date and of the time of
/// `RunDateTime`). Nothing happens when no field has the focus.
void releaseFieldFocus() {
  final focused = FocusManager.instance.primaryFocus;
  if (focused != null && _takesText(focused)) focused.unfocus();
}

/// Whether [node] is the focus of a field that takes text.
bool _takesText(FocusNode node) {
  final context = node.context;
  return context != null &&
      context.mounted &&
      context.findAncestorStateOfType<EditableTextState>() != null;
}

/// Whether [a] comes before [b] in the order of reading: higher on the
/// screen, or on the same line and nearer its start (the five languages of
/// the application are written from left to right).
bool _before(Rect a, Rect b) {
  const sameLine = 1.0;
  if ((a.top - b.top).abs() > sameLine) return a.top < b.top;
  return a.left < b.left;
}

/// The way to the settings from a field whose unit waits for the Metric or
/// Imperial setting (decision D65 (f)): the field says, above it, to choose
/// the setting there; once it is chosen, the screen of the run reads the run
/// again and the field takes the unit.
class RunOpenSettings extends StatelessWidget {
  /// The button.
  const RunOpenSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final target = Theme.of(context)
        .extension<FieldSizes>()!
        .runScreenTouchTarget;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(minimumSize: Size(target, target)),
        onPressed: () => unawaited(AppNavigation.openSettings(context)),
        child: Text(texts.runOpenSettings, style: runTextStyle(context)),
      ),
    );
  }
}
