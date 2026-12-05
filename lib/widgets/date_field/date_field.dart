import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dates/calendar_date.dart';
import '../../core/dates/parse_result.dart';

/// Why the text of a [CalendarDateField] is not a date it accepts.
enum DateFieldError {
  /// The text is empty.
  empty,

  /// The text is not YYYY-MM-DD.
  wrongShape,

  /// The year is 0000.
  yearOutOfRange,

  /// The month is not between 01 and 12.
  monthOutOfRange,

  /// The day does not exist in that month.
  dayOutOfRange,

  /// The date comes before the earliest date the caller allows.
  beforeEarliest,

  /// The date comes after the latest date the caller allows.
  afterLatest;

  /// The field error for a refusal of the parser.
  static DateFieldError fromParse(CalendarDateError error) => switch (error) {
    CalendarDateError.empty => empty,
    CalendarDateError.wrongShape => wrongShape,
    CalendarDateError.yearOutOfRange => yearOutOfRange,
    CalendarDateError.monthOutOfRange => monthOutOfRange,
    CalendarDateError.dayOutOfRange => dayOutOfRange,
  };
}

/// A date field that reads and writes YYYY-MM-DD in every language.
///
/// The diver types the date, or opens the Material calendar, limited to its
/// calendar so that no regional format is ever typed. The field reports a
/// date through [onChanged] only when its text is a valid date in the allowed
/// range; an invalid text never replaces the last valid date, and its error
/// is shown when the field loses focus or the keyboard's action key is
/// pressed. Every text the diver reads comes from the caller.
class CalendarDateField extends StatefulWidget {
  /// Creates the field; [value] is the last valid date, or null if none yet.
  const CalendarDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    required this.hint,
    required this.errorMessage,
    required this.calendarButtonLabel,
    this.earliest,
    this.latest,
    this.minTouchTarget = kMinInteractiveDimension,
    this.calendarHelpText,
    this.calendarCancelText,
    this.calendarConfirmText,
  }) : assert(minTouchTarget >= kMinInteractiveDimension);

  /// The last valid date, shown when the field is built or when it changes.
  final CalendarDate? value;

  /// Called with each new valid date, typed or picked.
  final ValueChanged<CalendarDate> onChanged;

  /// The label of the field.
  final String label;

  /// The hint shown in the empty field.
  final String hint;

  /// The message shown for each reason a text is refused.
  final String Function(DateFieldError error) errorMessage;

  /// The label of the button that opens the calendar, read by screen readers.
  final String calendarButtonLabel;

  /// The earliest date accepted, or null for no limit.
  final CalendarDate? earliest;

  /// The latest date accepted, or null for no limit.
  final CalendarDate? latest;

  /// The smallest width and height of each touch target, in logical pixels.
  final double minTouchTarget;

  /// The title of the calendar, or null for the Material one of the language.
  final String? calendarHelpText;

  /// The cancel button of the calendar, or null for the Material one.
  final String? calendarCancelText;

  /// The confirm button of the calendar, or null for the Material one.
  final String? calendarConfirmText;

  @override
  State<CalendarDateField> createState() => _CalendarDateFieldState();
}

class _CalendarDateFieldState extends State<CalendarDateField> {
  static final _allowed = FilteringTextInputFormatter.allow(RegExp('[0-9-]'));

  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  CalendarDate? _lastValid;
  bool _showError = false;

  CalendarDate get _first => widget.earliest ?? CalendarDate.minimum;
  CalendarDate get _last => widget.latest ?? CalendarDate.maximum;

  @override
  void initState() {
    super.initState();
    _lastValid = widget.value;
    _controller = TextEditingController(text: widget.value?.format() ?? '');
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(CalendarDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    if (value != oldWidget.value && value != _lastValid) {
      _lastValid = value;
      _controller.text = value?.format() ?? '';
      _showError = false;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// The date of [text], or the reason it is refused.
  ParseResult<CalendarDate, DateFieldError> _evaluate(String text) {
    switch (CalendarDate.parse(text)) {
      case Refused(:final reason):
        return Refused(DateFieldError.fromParse(reason));
      case Parsed(:final value):
        if (value.isBefore(_first)) {
          return const Refused(DateFieldError.beforeEarliest);
        }
        if (value.isAfter(_last)) {
          return const Refused(DateFieldError.afterLatest);
        }
        return Parsed(value);
    }
  }

  void _accept(CalendarDate value) {
    _showError = false;
    if (value != _lastValid) {
      _lastValid = value;
      widget.onChanged(value);
    }
  }

  void _onTextChanged(String text) {
    setState(() {
      if (_evaluate(text) case Parsed(:final value)) _accept(value);
    });
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) setState(() => _showError = true);
  }

  void _onSubmitted(String _) => setState(() => _showError = true);

  CalendarDate _clamp(CalendarDate date) =>
      date.isBefore(_first) ? _first : (date.isAfter(_last) ? _last : date);

  Future<void> _openCalendar() async {
    final initial = _clamp(
      _lastValid ?? CalendarDate.fromDateTime(DateTime.now()),
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toDateTime(),
      firstDate: _first.toDateTime(),
      lastDate: _last.toDateTime(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: widget.calendarHelpText,
      cancelText: widget.calendarCancelText,
      confirmText: widget.calendarConfirmText,
    );
    if (picked == null || !mounted) return;
    final value = CalendarDate.fromDateTime(picked);
    setState(() {
      _controller.text = value.format();
      _accept(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.minTouchTarget;
    String? errorText;
    if (_showError) {
      if (_evaluate(_controller.text) case Refused(:final reason)) {
        errorText = widget.errorMessage(reason);
      }
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: target),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.datetime,
              textInputAction: TextInputAction.done,
              inputFormatters: [_allowed],
              autocorrect: false,
              enableSuggestions: false,
              onChanged: _onTextChanged,
              onSubmitted: _onSubmitted,
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                errorText: errorText,
              ),
            ),
          ),
        ),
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
