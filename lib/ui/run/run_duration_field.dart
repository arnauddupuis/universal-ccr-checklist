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

import '../../data/repositories/runs_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/date_field/date_field.dart' show DateFieldMessage;
import 'run_fields.dart';
import 'run_texts.dart';
import 'run_write_queue.dart';

/// What the two fields of a duration hold, as a save stores it (decision
/// D91 (a) to (c)): (the whole number of minutes, null) for a duration;
/// (null, the hours as typed, a colon and the minutes as typed) while it is
/// not a duration yet; (null, null) for nothing.
typedef RunDuration = (int?, String?);

/// What the fields [hours] and [minutes] hold, as typed (digits only), saved
/// as decision D91 says:
///
/// - (a) A DURATION when at least one of the two holds digits and the
///   minutes, read as a whole number, are 59 or less: its whole number of
///   minutes, hours x 60 + minutes. An empty field beside one that holds
///   digits counts as 0 ("2" and nothing: 120; nothing and "45": 45; "0"
///   and "0": 0, which is a value); zeros in front change nothing ("01" and
///   "05": 65).
/// - (b) NOT A DURATION YET when the minutes are 60 or more: the hours as
///   typed, a colon, the minutes as typed ("1:75"; hours empty: ":75").
/// - (c) NOTHING when both are empty.
RunDuration durationOfFields(String hours, String minutes) {
  if (hours.isEmpty && minutes.isEmpty) return (null, null);
  final m = minutes.isEmpty ? 0 : int.parse(minutes);
  if (m >= RunEntryHoursAndMinutes.minutesPerHour) {
    return (null, '$hours:$minutes');
  }
  final h = hours.isEmpty ? 0 : int.parse(hours);
  return (h * RunEntryHoursAndMinutes.minutesPerHour + m, null);
}

/// The entry that a save of [value] stores, as a read gives it back.
RunEntry durationEntryOf(RunDuration value) => switch (value) {
  (final int minutes, _) => RunEntryHoursAndMinutes(minutes),
  (null, final String typed) => RunEntryTyping(typed),
  (null, null) => const RunEntryEmpty(),
};

/// The two fields that show [entry] (hours, minutes); null when [entry]
/// cannot be read as a value in hours and minutes (decision D91 (d)): the
/// fields are then empty, and a line says that it cannot be read.
(String, String)? durationFieldsOf(RunEntry entry) => switch (entry) {
  RunEntryHoursAndMinutes(:final hours, :final minutesOfHour) => (
    '$hours',
    '$minutesOfHour',
  ),
  RunEntryTyping(:final text) => notADurationYetOf(text),
  RunEntryEmpty() => ('', ''),
  _ => null,
};

/// The two fields of a text that the field writes while its value is NOT A
/// DURATION YET (decision D91 (b)), read STRICTLY (decision D93 (1)): the
/// form of [RunEntryHoursAndMinutes.typedOf] whose minutes, as typed, are a
/// whole number of 60 or more ("1:75", ":75"). Null for any other text,
/// also one of that form whose minutes are 59 or less or empty ("1:30",
/// "1:", ":"): [durationOfFields] never writes it (it saves those minutes
/// as a duration), so it is "anything else" of decision D91 (d) and cannot
/// be read, never two fields that look like a duration while the run
/// counts the value as missing.
(String, String)? notADurationYetOf(String text) {
  final typed = RunEntryHoursAndMinutes.typedOf(text);
  if (typed == null) return null;
  final minutes = int.tryParse(typed.$2);
  if (minutes == null || minutes < RunEntryHoursAndMinutes.minutesPerHour) {
    return null;
  }
  return typed;
}

/// [entry] written as a duration ("1 h 30 min"); null when it is not a
/// complete duration. The hours are written when they are 0 ("0 h 45
/// min") and the minutes when they are 0 ("2 h 0 min"): one form for every
/// duration (decision D91 (2)).
String? durationShown(AppLocalizations texts, RunEntry entry) =>
    switch (entry) {
      RunEntryHoursAndMinutes(:final hours, :final minutesOfHour) =>
        texts.runDurationShown('$hours', '$minutesOfHour'),
      _ => null,
    };

/// [entry] as a screen reader says it: the hours and the minutes in words;
/// null when it is not a complete duration.
String? durationSpoken(AppLocalizations texts, RunEntry entry) =>
    switch (entry) {
      RunEntryHoursAndMinutes(:final hours, :final minutesOfHour) =>
        texts.runDurationSpoken(hours, minutesOfHour),
      _ => null,
    };

/// The field of a value in hours and minutes on the run screen (decision
/// D91; row R22 of the Sidewinder list, "Note surface interval before this
/// dive: {V15}"): TWO fields on one line, the hours then the minutes, each
/// with its unit beside it, each taking digits only with the numeric
/// keyboard, each at least the height of the targets of the run screen.
///
/// - It SAVES AT EVERY CHANGE of either field, through the queue of the
///   screen, as the number field does (REQUIREMENTS.md, line 167: "every
///   time a field is changed, we need to save the current state"): what
///   [durationOfFields] gives for the two fields as they are.
/// - A READ NEVER WRITES INTO EITHER FIELD WHILE EITHER OF THE TWO HAS THE
///   FOCUS, nor while a save of it runs: a read that arrived between the
///   two fields (the hours typed, the minutes not yet) would otherwise
///   write "0" in the minutes, and the minutes typed after it would be cut
///   to two digits ("30" made into "03"). A read that brings what the two
///   fields already mean is not written either: "01" and "05" stay as
///   typed.
/// - Once NEITHER field has the focus: the line "the minutes go from 0 to
///   59" when it is not a duration yet; "missing" where the view says that
///   it stops a completion; the judgements of its slot.
/// - Its requirement in words, only while it holds no duration (decision
///   D76 (b)), as the number field ([requirementText]).
/// - Read only (a closed run, a record): the label and the duration as a
///   line, "nothing entered" when there is none.
/// - What cannot be read (decision D91 (d)): the fields empty in a run in
///   progress, and one neutral line that says so; in a closed run and in a
///   record, that line in place of the value.
class RunDurationField extends StatefulWidget {
  /// The field of [slot].
  const RunDurationField({
    super.key,
    required this.slot,
    required this.spec,
    required this.label,
    required this.spokenName,
    required this.readOnly,
    required this.save,
    this.step,
  });

  /// What is stored, what is judged.
  final RunValueSlot slot;

  /// Its requirement ([RunNumberSpec.required]; it has no unit of its own).
  final RunNumberSpec spec;

  /// The label of the value, drawn above the two fields.
  final String label;

  /// What a screen reader reads as the name of the value: the step and the
  /// label.
  final String spokenName;

  /// Shows what is stored, with no input.
  final bool readOnly;

  /// Saves what [durationOfFields] gives.
  final RunFieldSave<RunDuration> save;

  /// The tick and the state of the step of the row ([requirementText]).
  final RunStepView? step;

  @override
  State<RunDurationField> createState() => _RunDurationFieldState();
}

class _RunDurationFieldState extends State<RunDurationField> {
  final TextEditingController _hours = TextEditingController();
  final TextEditingController _minutes = TextEditingController();
  final FocusNode _hoursFocus = FocusNode();
  final FocusNode _minutesFocus = FocusNode();

  /// What the fields last showed of the view, or what the diver last typed
  /// (the entry the save of it stores): only a read that brings something
  /// else is shown.
  late RunEntry _seen;

  /// What the fields held before each change the diver typed since a read
  /// last showed what he typed: a read that brings one of them was made
  /// before the last save ended (a stale read), and is not shown (as in
  /// [RunNumberField]).
  final List<RunEntry> _superseded = [];
  int _running = 0;
  int _asked = 0;
  RunSaveTrouble? _trouble;

  @override
  void initState() {
    super.initState();
    _seen = widget.slot.entry;
    final (hours, minutes) = durationFieldsOf(_seen) ?? ('', '');
    _hours.text = hours;
    _minutes.text = minutes;
    _hoursFocus.addListener(_focusChanged);
    _minutesFocus.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(RunDurationField old) {
    super.didUpdateWidget(old);
    _showStored();
  }

  bool get _focused => _hoursFocus.hasFocus || _minutesFocus.hasFocus;

  void _focusChanged() {
    _showStored();
    setState(() {});
  }

  RunDuration get _typed => durationOfFields(_hours.text, _minutes.text);

  /// Shows what the view stores in place of what is typed, unless either
  /// field has the focus or a save runs, or the view brings nothing new
  /// since the diver typed, or what the fields hold already means it.
  void _showStored() {
    if (_focused || _running > 0) return;
    final entry = widget.slot.entry;
    if (entry == _seen) {
      _superseded.clear();
      return;
    }
    if (_superseded.contains(entry)) return;
    _seen = entry;
    _superseded.clear();
    if (durationEntryOf(_typed) == entry) return;
    final (hours, minutes) = durationFieldsOf(entry) ?? ('', '');
    if (_hours.text != hours) _hours.text = hours;
    if (_minutes.text != minutes) _minutes.text = minutes;
  }

  void _changed(String _) {
    final value = _typed;
    final before = _seen;
    if (!_superseded.contains(before)) _superseded.add(before);
    _seen = durationEntryOf(value);
    unawaited(_save(value));
  }

  Future<void> _save(RunDuration value) async {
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
    _hoursFocus.removeListener(_focusChanged);
    _minutesFocus.removeListener(_focusChanged);
    _hoursFocus.dispose();
    _minutesFocus.dispose();
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = runTextStyle(context);
    final slot = widget.slot;
    final entry = slot.entry;
    if (widget.readOnly) return _readOnly(context, texts, entry);
    final focused = _focused;
    final typed = _typed;
    final notADurationYet = typed.$2 != null;
    final unreadable =
        durationFieldsOf(entry) == null &&
        _hours.text.isEmpty &&
        _minutes.text.isEmpty;
    final requirement = requirementText(
      texts,
      widget.spec.required,
      step: widget.step,
      holdsValue: typed.$1 != null,
    );
    final trouble = _trouble;
    final range = !focused && notADurationYet
        ? texts.runDurationMinutesRange
        : null;
    final messages = [
      if (trouble != null) troubleText(texts, trouble),
      if (unreadable) texts.runDurationNotReadable,
      if (!focused && slot.blocksCompletion) texts.runMissing,
    ];
    Widget field({
      required TextEditingController controller,
      required FocusNode focus,
      required FocusNode? next,
      required int digits,
      required String unit,
      required String spoken,
      required String? message,
      required Key key,
      required bool unitBeside,
    }) {
      final input = DateFieldMessage.readWithField(
        name: [widget.spokenName, spoken, ?requirement].join(', '),
        message: message,
        field: TextField(
          key: key,
          controller: controller,
          focusNode: focus,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(digits),
          ],
          onChanged: _changed,
          onSubmitted: (_) =>
              next == null ? focusNextField(focus) : next.requestFocus(),
          style: style,
          // The unit beside the place of the digits, as narrow as its word:
          // it is not a target (the field around it is one).
          decoration: runFieldDecoration(
            context,
            label: null,
            unit: unitBeside ? unit : null,
          ).copyWith(suffixIconConstraints: const BoxConstraints()),
        ),
      );
      if (unitBeside) return input;
      // No room beside the field (a small phone, a large text): the unit
      // above it, as a field of the worksheet is named above it (decision
      // D72 (b)); a screen reader hears it in the name of the field.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(unit, style: style),
            ),
          ),
          input,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(widget.label, style: style),
          ),
        ),
        DateFieldMessage.neutralTheme(
          context,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final hoursUnit = texts.runDurationHoursUnit;
              final minutesUnit = texts.runDurationMinutesUnit;
              final hoursNeed = _widthNeeded(context, style, hoursUnit);
              final minutesNeed = _widthNeeded(context, style, minutesUnit);
              final width = constraints.maxWidth;
              // On one line when both fields have their room there, each
              // with its unit beside it; else the minutes under the hours,
              // each unit beside its field when it has the room, above it
              // when it has not.
              final oneLine =
                  2 * (hoursNeed > minutesNeed ? hoursNeed : minutesNeed) +
                      _gap <=
                  width;
              final hours = field(
                key: const Key('runDurationHours'),
                controller: _hours,
                focus: _hoursFocus,
                next: _minutesFocus,
                // An engineering bound of the field (decision D5), not a
                // value of the domain: no limit is set on the value
                // ("Limit V15: none", docs/content/sidewinder.md, R22).
                digits: RunEntryHoursAndMinutes.hoursDigits,
                unit: hoursUnit,
                unitBeside: oneLine || hoursNeed <= width,
                spoken: texts.runDurationHoursWord,
                message: messages.isEmpty ? null : messages.join(' '),
              );
              final minutes = field(
                key: const Key('runDurationMinutes'),
                controller: _minutes,
                focus: _minutesFocus,
                next: null,
                digits: RunEntryHoursAndMinutes.minutesDigits,
                unit: minutesUnit,
                unitBeside: oneLine || minutesNeed <= width,
                spoken: texts.runDurationMinutesWord,
                message: range,
              );
              if (oneLine) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: hours),
                    const SizedBox(width: _gap),
                    Expanded(child: minutes),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  hours,
                  const SizedBox(height: _gap),
                  minutes,
                ],
              );
            },
          ),
        ),
        if (requirement != null)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(requirement, style: style),
            ),
          ),
        for (final message in [...messages, ?range])
          ExcludeSemantics(child: RunMessage(message)),
        if (!focused) RunJudgements(judgements: slot.judgements),
      ],
    );
  }

  /// The space between the two fields.
  static const double _gap = 12;

  /// The digits a field keeps room for, the room of a number field of the
  /// run screen (decision D72 (b): a value such as a reading of a cell with
  /// two decimals): five digits, more than the field of the hours takes.
  static const String _roomDigits = '00000';

  /// The width a field needs to show [_roomDigits] in [style] beside [unit]:
  /// the place of the digits, the padding at its start, and the unit with
  /// the padding around it (`runFieldDecoration`).
  static double _widthNeeded(
    BuildContext context,
    TextStyle? style,
    String unit,
  ) {
    final scaler = MediaQuery.textScalerOf(context);
    double width(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    const startPadding = 16.0, unitPadding = 8.0 + 12.0, slack = 8.0;
    return width(_roomDigits) +
        startPadding +
        width(unit) +
        unitPadding +
        slack;
  }

  /// The value read only: the label and the duration as a line; "nothing
  /// entered"; a duration not complete yet as it was typed, with the line
  /// of its minutes; or the line that says it cannot be read.
  Widget _readOnly(
    BuildContext context,
    AppLocalizations texts,
    RunEntry entry,
  ) {
    final style = runTextStyle(context);
    final fields = durationFieldsOf(entry);
    final typing = entry is RunEntryTyping && fields != null;
    final String value;
    final String spoken;
    if (fields == null) {
      value = spoken = texts.runDurationNotReadable;
    } else if (entry case RunEntryTyping(:final text)) {
      value = spoken = text;
    } else {
      value = durationShown(texts, entry) ?? texts.runNoValue;
      spoken = durationSpoken(texts, entry) ?? texts.runNoValue;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Text(
            labelledValue(texts, widget.label, value),
            key: const Key('runDurationValue'),
            style: style,
            semanticsLabel: labelledValue(texts, widget.label, spoken),
          ),
        ),
        if (typing) RunMessage(texts.runDurationMinutesRange),
        RunJudgements(judgements: widget.slot.judgements),
      ],
    );
  }
}
