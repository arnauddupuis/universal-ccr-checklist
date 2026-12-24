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

import '../../core/dates/calendar_date.dart' show CalendarDateError;
import '../../core/dates/parse_result.dart';
import '../../data/repositories/units_repository.dart'
    show CalendarDate, ManufactureDate;
import '../date_field/date_field.dart'
    show DateFieldMessage, defaultDateFieldGap;

/// Why the text of a [ManufactureDateField] is not a date it accepts.
enum ManufactureDateError {
  /// The text is empty, in a field that may not be empty.
  empty,

  /// The text is neither YYYY-MM nor YYYY-MM-DD.
  wrongShape,

  /// The text has the form of a date, but its year is 0000.
  yearOutOfRange,

  /// The text has the form of a date, but its month is not from 01 to 12.
  monthOutOfRange,

  /// The text has the form of a day, but that day does not exist in its
  /// month (a 31 April, or a 29 February of a year that has none).
  dayOutOfRange,

  /// The date comes after the latest date the caller allows: a day after
  /// it, or a month after its month.
  afterLatest,
}

/// What the text of a [ManufactureDateField] stands for: a manufacture date,
/// no date (null, only when the field may be empty), or the reason the text
/// is refused.
typedef ManufactureDateResult =
    ParseResult<ManufactureDate?, ManufactureDateError>;

/// A field for the manufacture date of a cell: a month with or without a day,
/// written YYYY-MM or YYYY-MM-DD in every language.
///
/// REQUIREMENTS.md, line 135: "On my cells the manufacture date is just a
/// year and a month, with no day (for example `2026-08`)." The diver types
/// the month, or the day when it is known, or opens the Material calendar,
/// which picks a whole day; deleting "-DD" keeps the month alone.
///
/// It follows the contract of `CalendarDateField`
/// (lib/widgets/date_field/date_field.dart), which reads only full days:
/// - Each time what the text stands for changes, the field calls [onChanged]
///   with a [ManufactureDateResult]. A refused text stays on screen for the
///   diver to correct; it never becomes a date.
/// - When the caller rebuilds the field with a [value] that differs from the
///   date of the text, the text is replaced by [value].
/// - When the caller narrows [latest] so that the text is refused, the
///   refusal is reported after that frame.
/// - The error of a typed text is shown, or updated, only when the field
///   loses the focus or the action key is pressed, never at each keystroke
///   (rule R3.18 of docs/step-5/research/uiux.md).
/// - The error says which part of a date of the right form is wrong (the
///   year, the month or the day), and the form only when the form is
///   wrong. It is drawn as the shared date field draws its own
///   (`DateFieldMessage`): neutral, with an icon, on as many lines as it
///   needs, and read by the screen reader with the field.
///
/// [latest] is the latest date it accepts (decision D43 (s): no day after
/// today): a day after [latest] is refused, and so is a month after the
/// month of [latest]; a month alone that is the month of [latest] is
/// accepted.
class ManufactureDateField extends StatefulWidget {
  /// The field; [value] is the date the caller holds, or null.
  const ManufactureDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.allowEmpty,
    this.label,
    required this.hint,
    required this.errorMessage,
    required this.calendarButtonLabel,
    this.semanticsLabel,
    this.latest,
    this.minTouchTarget = kMinInteractiveDimension,
    this.gap = defaultDateFieldGap,
  }) : assert(minTouchTarget >= kMinInteractiveDimension),
       assert(gap >= 0);

  /// The date the caller holds.
  final ManufactureDate? value;

  /// Called each time what the text stands for changes.
  final ValueChanged<ManufactureDateResult> onChanged;

  /// Whether the diver may leave the field empty (an empty text is then no
  /// date, with no error).
  final bool allowEmpty;

  /// The label inside the field, or null when the screen writes it above
  /// the field (a label inside a field is one line, which a large text size
  /// cuts).
  final String? label;

  /// The hint shown in the empty field.
  final String hint;

  /// The message shown for each reason a text is refused.
  final String Function(ManufactureDateError error) errorMessage;

  /// The label of the button that opens the calendar: it names the field
  /// when a screen holds several date fields.
  final String calendarButtonLabel;

  /// What a screen reader reads for the field in place of its [label] and
  /// [hint], or null to read them: the name of the date, whether it may be
  /// empty, and its form.
  final String? semanticsLabel;

  /// The latest date accepted, or null for no limit.
  final CalendarDate? latest;

  /// The smallest width and height of each touch target.
  final double minTouchTarget;

  /// The gap between the text box and the calendar button.
  final double gap;

  /// Whether [date] comes after [latest]: a day after it, or a month after
  /// its month (a month alone is never after a day of its own month).
  static bool isAfter(ManufactureDate date, CalendarDate latest) {
    final day = date.date;
    if (day != null) return day.isAfter(latest);
    return date.year > latest.year ||
        (date.year == latest.year && date.month > latest.month);
  }

  /// What [text] stands for, with [allowEmpty] and [latest].
  static ManufactureDateResult evaluate(
    String text, {
    required bool allowEmpty,
    CalendarDate? latest,
  }) {
    if (text.isEmpty) {
      return allowEmpty
          ? const Parsed(null)
          : const Refused(ManufactureDateError.empty);
    }
    final date = ManufactureDate.tryParse(text);
    if (date == null) return Refused(_whyNot(text));
    if (latest != null && isAfter(date, latest)) {
      return const Refused(ManufactureDateError.afterLatest);
    }
    return Parsed(date);
  }

  /// Why [text], which `ManufactureDate.tryParse` refuses, is not a date:
  /// the part that is wrong when it has the form YYYY-MM or YYYY-MM-DD (a
  /// month is read as the first day of that month), else its form.
  static ManufactureDateError _whyNot(String text) {
    final asDay = _monthForm.hasMatch(text) ? '$text-01' : text;
    return switch (CalendarDate.parse(asDay)) {
      Refused(reason: CalendarDateError.yearOutOfRange) =>
        ManufactureDateError.yearOutOfRange,
      Refused(reason: CalendarDateError.monthOutOfRange) =>
        ManufactureDateError.monthOutOfRange,
      Refused(reason: CalendarDateError.dayOutOfRange) =>
        ManufactureDateError.dayOutOfRange,
      _ => ManufactureDateError.wrongShape,
    };
  }

  static final RegExp _monthForm = RegExp(r'^[0-9]{4}-[0-9]{2}$');

  @override
  State<ManufactureDateField> createState() => _ManufactureDateFieldState();
}

class _ManufactureDateFieldState extends State<ManufactureDateField> {
  static final _allowed = FilteringTextInputFormatter.allow(RegExp('[0-9-]'));

  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  /// What the caller knows the text stands for.
  late ManufactureDateResult _known;

  /// The error on screen, or null.
  ManufactureDateError? _shownError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value?.format() ?? '');
    _focusNode.addListener(_onFocusChange);
    _takeCallerValue();
  }

  @override
  void didUpdateWidget(ManufactureDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    final result = _evaluate(_controller.text);
    final limitsChanged =
        widget.latest != oldWidget.latest ||
        widget.allowEmpty != oldWidget.allowEmpty;
    if (result is Parsed<ManufactureDate?, ManufactureDateError> &&
        result.value == value) {
      _known = result;
      if (limitsChanged) _shownError = null;
      return;
    }
    if (value != oldWidget.value ||
        result is Parsed<ManufactureDate?, ManufactureDateError>) {
      // The caller gives a new date, or keeps its own instead of the one of
      // the text: the text shows the caller's date.
      final text = value?.format() ?? '';
      if (_controller.text != text) _controller.text = text;
      _takeCallerValue();
    } else if (limitsChanged) {
      _shownError = _shownAtOnce(_refusal(result));
      _reportAfterFrame();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _takeCallerValue() {
    _known = Parsed(widget.value);
    _shownError = _shownAtOnce(_refusal(_evaluate(_controller.text)));
    _reportAfterFrame();
  }

  static ManufactureDateError? _shownAtOnce(ManufactureDateError? refusal) =>
      refusal == ManufactureDateError.empty ? null : refusal;

  void _reportAfterFrame() {
    if (_evaluate(_controller.text) == _known) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  void _report() {
    final result = _evaluate(_controller.text);
    if (result == _known) return;
    _known = result;
    widget.onChanged(result);
  }

  ManufactureDateResult _evaluate(String text) => ManufactureDateField.evaluate(
    text,
    allowEmpty: widget.allowEmpty,
    latest: widget.latest,
  );

  static ManufactureDateError? _refusal(ManufactureDateResult result) =>
      switch (result) {
        Refused(:final reason) => reason,
        Parsed() => null,
      };

  void _showCurrentError() =>
      setState(() => _shownError = _refusal(_evaluate(_controller.text)));

  void _onFocusChange() {
    if (!_focusNode.hasFocus) _showCurrentError();
  }

  Future<void> _openCalendar() async {
    final last = widget.latest ?? CalendarDate.maximum;
    final typed = ManufactureDate.tryParse(_controller.text);
    // A typed day, or the first day of a typed month, else the latest day.
    final start = typed == null
        ? null
        : (typed.date ?? CalendarDate(typed.year, typed.month, 1));
    var initial =
        start ?? widget.latest ?? CalendarDate.fromDateTime(DateTime.now());
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toDateTime(),
      firstDate: CalendarDate.minimum.toDateTime(),
      lastDate: last.toDateTime(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null || !mounted) return;
    _controller.text = CalendarDate.fromDateTime(picked).format();
    _showCurrentError();
    _report();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.minTouchTarget;
    final error = _shownError;
    final message = error == null ? null : widget.errorMessage(error);
    final spoken = widget.semanticsLabel;
    final label = widget.label;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: target),
            child: DateFieldMessage.neutralTheme(
              context,
              child: DateFieldMessage.readWithField(
                // The name is read first, before the error: the label, or
                // the hint when there is none, is not read a second time.
                name: spoken ?? label ?? widget.hint,
                message: message,
                field: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.datetime,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [_allowed],
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => _report(),
                  onSubmitted: (_) => _showCurrentError(),
                  decoration: InputDecoration(
                    // A widget, not labelText: labelText is cut to one line.
                    label: label == null
                        ? null
                        : ExcludeSemantics(child: Text(label)),
                    // A widget, not hintText: hintText is cut to the
                    // lines of the field, one.
                    hint: ExcludeSemantics(
                      excluding: spoken != null || label == null,
                      child: Text(
                        widget.hint,
                        style: DateFieldMessage.hintStyle(context),
                      ),
                    ),
                    error: message == null
                        ? null
                        : DateFieldMessage(text: message),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: widget.gap),
        IconButton(
          onPressed: _openCalendar,
          tooltip: widget.calendarButtonLabel,
          icon: const Icon(Icons.calendar_today),
          style: IconButton.styleFrom(minimumSize: Size.square(target)),
        ),
      ],
    );
  }
}
