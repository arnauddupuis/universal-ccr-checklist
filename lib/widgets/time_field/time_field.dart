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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/clock_time.dart';
import '../../core/dates/parse_result.dart';
import '../date_field/date_field.dart' show DateFieldMessage;

/// What the time field gives at each change: the time typed, null when the
/// field is empty and may be, or why the text is not a time.
typedef TimeFieldResult = ParseResult<ClockTime?, ClockTimeError>;

/// A field for a time of day, typed as HH:MM on 24 hours
/// (`ClockTime.parse`): the time of a checklist, which the diver may change
/// by hand like its date (REQUIREMENTS.md, "Execute a checklist": "pre-fill
/// user data (name, date, time)").
///
/// It works as the date field of the application
/// (lib/widgets/date_field/date_field.dart): it shows [value]; it gives
/// [onChanged] at each change of the text, with the time, or the reason the
/// text is not one; a text that is not a time is kept as typed, and its
/// message ([errorMessage]) is shown under the field once the field loses
/// the focus or the diver presses "done" (rule R3.18 of
/// docs/step-5/research/uiux.md), in the neutral line of the field messages
/// (`DateFieldMessage`), never in red, and read in the label of the field
/// after its name, as a live region. A new [value] given while the field
/// has the focus does not replace what is typed.
class TimeField extends StatefulWidget {
  /// A field showing [value].
  const TimeField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.allowEmpty,
    required this.label,
    required this.errorMessage,
    this.semanticsLabel,
    this.minHeight = kMinInteractiveDimension,
    this.enabled = true,
  });

  /// The time shown, or null for an empty field.
  final ClockTime? value;

  /// Called at each change of the text.
  final ValueChanged<TimeFieldResult> onChanged;

  /// Whether an empty field is a value (null) rather than an error.
  final bool allowEmpty;

  /// The label of the field, drawn in it.
  final String label;

  /// The message of each reason a text is not a time.
  final String Function(ClockTimeError error) errorMessage;

  /// What a screen reader reads as the name of the field, when it differs
  /// from [label].
  final String? semanticsLabel;

  /// The least height of the field, a touch target.
  final double minHeight;

  /// Whether it takes input.
  final bool enabled;

  /// What the field gives for [text].
  static TimeFieldResult resultOf(String text, {required bool allowEmpty}) {
    if (text.isEmpty && allowEmpty) return const Parsed(null);
    return switch (ClockTime.parse(text)) {
      Parsed(:final value) => Parsed(value),
      Refused(:final reason) => Refused(reason),
    };
  }

  @override
  State<TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<TimeField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value?.format() ?? '',
  );
  final FocusNode _focus = FocusNode();
  ClockTimeError? _shownError;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
  }

  ClockTimeError? get _currentError => switch (TimeField.resultOf(
    _controller.text,
    allowEmpty: widget.allowEmpty,
  )) {
    Parsed() => null,
    Refused(:final reason) => reason,
  };

  void _focusChanged() {
    if (_focus.hasFocus) return;
    _showValue();
    setState(() => _shownError = _currentError);
  }

  @override
  void didUpdateWidget(TimeField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _showValue();
  }

  /// Shows [TimeField.value] in place of a text that is a time and another
  /// one; a text that is not a time stays as typed, with its message.
  void _showValue() {
    if (_currentError != null) return;
    final shown = widget.value?.format() ?? '';
    if (_controller.text != shown) _controller.text = shown;
  }

  void _changed(String text) {
    final result = TimeField.resultOf(text, allowEmpty: widget.allowEmpty);
    // A keystroke clears a message that no longer holds, but shows none
    // (rule R3.18): the message comes when the field is left.
    if (_shownError != null && result is Parsed) {
      setState(() => _shownError = null);
    }
    widget.onChanged(result);
  }

  void _submitted(String _) => setState(() => _shownError = _currentError);

  @override
  void dispose() {
    _focus.removeListener(_focusChanged);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = _shownError;
    final message = error == null ? null : widget.errorMessage(error);
    final theme = Theme.of(context);
    final text = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      child: DateFieldMessage.neutralTheme(
        context,
        child: DateFieldMessage.readWithField(
          name: widget.semanticsLabel ?? widget.label,
          message: message,
          field: TextField(
            controller: _controller,
            focusNode: _focus,
            enabled: widget.enabled,
            keyboardType: TextInputType.datetime,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            enableSuggestions: false,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9:]')),
            ],
            onChanged: _changed,
            onSubmitted: _submitted,
            style: text,
            decoration: InputDecoration(
              label: ExcludeSemantics(child: Text(widget.label, style: text)),
              border: const OutlineInputBorder(),
              constraints: BoxConstraints(minHeight: widget.minHeight),
              error: message == null ? null : DateFieldMessage(text: message),
            ),
          ),
        ),
      ),
    );
  }
}
