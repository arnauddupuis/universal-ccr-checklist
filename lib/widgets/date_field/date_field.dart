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

import '../../core/dates/calendar_date.dart';
import '../../core/dates/parse_result.dart';
import 'field_message_line.dart';

/// Why the text of a [CalendarDateField] is not a date it accepts.
enum DateFieldError {
  /// The text is empty, in a field that may not be empty.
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

/// What the text of a [CalendarDateField] stands for.
///
/// [Parsed] holds the date of the text, or null for an empty text in a field
/// that may be empty ("no date"). [Refused] holds why the text is not a date
/// the field accepts: the caller then has no date from the field.
typedef DateFieldResult = ParseResult<CalendarDate?, DateFieldError>;

/// The gap between the text box and the calendar button, in logical pixels,
/// when the caller gives none.
///
/// Research `docs/step-5/research/uiux.md`, R1.4: "Two adjacent touch targets
/// are separated by at least 8 dp."
const double defaultDateFieldGap = 8;

/// A date field that reads and writes YYYY-MM-DD in every language.
///
/// The diver types the date, or opens the Material calendar, limited to its
/// calendar so that no regional format is ever typed.
///
/// The field is controlled by its caller, which holds the date in [value]:
/// - Each time what the text stands for changes, the field calls [onChanged]
///   with a [DateFieldResult]: a date, "no date" (null, only if [allowEmpty]),
///   or the reason the text is refused. So the caller always knows whether
///   the text on screen is the date it holds. A refused text stays on screen
///   for the diver to correct; it never becomes a date.
/// - When the caller rebuilds the field with a [value] that differs from the
///   date of an accepted text, the text is replaced by [value]: a caller that
///   refuses a reported date rebuilds with the date it keeps, and the field
///   shows that date again. A caller must therefore rebuild with the date it
///   holds, in the same frame, and not later.
/// - When the caller's own [value] is refused (outside the limits, or no date
///   in a field that may not be empty), or when the caller narrows the limits
///   so that the text is refused, the refusal is reported after that frame.
///   The error is shown at once, except for an empty field, whose error waits
///   for the diver to leave it or press the action key.
///
/// The error of a typed text is shown, or updated, only when the field loses
/// the focus or the keyboard's action key is pressed, not at each keystroke
/// (research `docs/step-5/research/uiux.md`, R3.18). It is drawn by
/// [DateFieldMessage]: neutral, with an icon, on as many lines as it needs,
/// never in the red of the critical level (decision D44 (ad); rule R5.28:
/// each colour has one meaning), and the field keeps its neutral colours
/// while it shows it. The screen reader reads it with the field.
///
/// The label and the hint take the lines they need: neither is cut at a
/// large text size (rule R2.9: no clipped text). A screen reader reads the
/// field by [semanticsLabel] when the caller gives it (what the date is,
/// whether it may be empty, and its form), else by [label].
///
/// Texts: the label, the hint, the error messages and the calendar button's
/// label come from the caller. The calendar dialog is Material's
/// `showDatePicker`, which writes these texts itself, from the
/// `MaterialLocalizations` of the language (material_ui 1.12.0,
/// `date_picker.dart` and `calendar_date_picker.dart`): the selected date in
/// its header, in the regional medium format of the language, not YYYY-MM-DD
/// (`formatMediumDate`; whether this is acceptable is question U4 of
/// `docs/step-7/questions-for-arnaud.md`); the month and year above the days
/// (`formatMonthYear`); the weekday initials (`narrowWeekdays`); the numbers
/// of the days and years; the previous and next month buttons'
/// tooltips; the texts read by screen readers for the selected date, today
/// and the year selection; and the title, the cancel and the confirm buttons
/// when [calendarHelpText], [calendarCancelText] or [calendarConfirmText] is
/// null.
class CalendarDateField extends StatefulWidget {
  /// Creates the field; [value] is the date the caller holds, or null if none.
  const CalendarDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.allowEmpty,
    required this.label,
    required this.hint,
    required this.errorMessage,
    required this.calendarButtonLabel,
    this.semanticsLabel,
    this.earliest,
    this.latest,
    this.minTouchTarget = kMinInteractiveDimension,
    this.gap = defaultDateFieldGap,
    this.calendarHelpText,
    this.calendarCancelText,
    this.calendarConfirmText,
    this.onCalendarOpening,
  }) : assert(minTouchTarget >= kMinInteractiveDimension),
       assert(gap >= 0);

  /// The date the caller holds, shown when the field is built and each time
  /// it differs from the date of the text.
  final CalendarDate? value;

  /// Called each time what the text stands for changes: a new date, no date,
  /// or a refusal and its reason.
  ///
  /// It is called with every valid date the text passes through while the
  /// diver edits it, typed or picked, for example 2026-02-28 on the way from
  /// 2026-03-28 to 2026-02-2. A caller must never tie anything irreversible
  /// to one call: the next keystroke can replace the date or refuse the text.
  final ValueChanged<DateFieldResult> onChanged;

  /// Whether the diver may leave the field empty.
  ///
  /// If true, an empty text is reported as no date (`Parsed(null)`), with no
  /// error. If false, it is refused with [DateFieldError.empty].
  final bool allowEmpty;

  /// The label of the field.
  final String label;

  /// The hint shown in the empty field.
  final String hint;

  /// The message shown for each reason a text is refused.
  final String Function(DateFieldError error) errorMessage;

  /// The label of the button that opens the calendar, read by screen readers:
  /// it names the field when a screen holds several date fields.
  final String calendarButtonLabel;

  /// What a screen reader reads for the field in place of [label] and
  /// [hint], or null to read them: the name of the date, whether it may be
  /// empty, and its form ("Installation date, optional, YYYY-MM-DD").
  final String? semanticsLabel;

  /// The earliest date accepted, or null for no limit.
  final CalendarDate? earliest;

  /// The latest date accepted, or null for no limit.
  ///
  /// When both limits are given, [earliest] may not come after [latest].
  final CalendarDate? latest;

  /// The smallest width and height of each touch target, in logical pixels.
  final double minTouchTarget;

  /// The gap between the text box and the calendar button, in logical pixels.
  ///
  /// The default is [defaultDateFieldGap], the 8 dp of research uiux.md R1.4.
  final double gap;

  /// The title of the calendar, or null for the Material one of the language.
  final String? calendarHelpText;

  /// The cancel button of the calendar, or null for the Material one.
  final String? calendarCancelText;

  /// The confirm button of the calendar, or null for the Material one.
  final String? calendarConfirmText;

  /// Called at the touch of the button of the calendar, before the calendar
  /// opens, or null. Nothing else calls it: a touch or a drag elsewhere on
  /// the field does not (the run screen lets the focus of another field go
  /// there: decision D80 (c)).
  final VoidCallback? onCalendarOpening;

  @override
  State<CalendarDateField> createState() => _CalendarDateFieldState();
}

class _CalendarDateFieldState extends State<CalendarDateField> {
  static final _allowed = FilteringTextInputFormatter.allow(RegExp('[0-9-]'));

  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  /// What the caller knows the text stands for: the last result reported to
  /// it, or the date it gave in [CalendarDateField.value].
  late DateFieldResult _known;

  /// The last date the field reported, until the caller's next date arrives.
  /// When that next date is this one, the caller adopted it: it is not a new
  /// date given by the caller.
  DateFieldResult? _lastAccepted;

  /// The error on screen, or null for none.
  DateFieldError? _shownError;

  CalendarDate get _first => widget.earliest ?? CalendarDate.minimum;
  CalendarDate get _last => widget.latest ?? CalendarDate.maximum;

  void _checkLimits() {
    final earliest = widget.earliest;
    final latest = widget.latest;
    assert(
      earliest == null || latest == null || !earliest.isAfter(latest),
      'earliest ($earliest) comes after latest ($latest)',
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value?.format() ?? '');
    _focusNode.addListener(_onFocusChange);
    _takeCallerValue();
  }

  @override
  void didUpdateWidget(CalendarDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.value;
    final textResult = _evaluate(_controller.text);
    final textIsAccepted = textResult is Parsed<CalendarDate?, DateFieldError>;
    final limitsChanged =
        widget.earliest != oldWidget.earliest ||
        widget.latest != oldWidget.latest ||
        widget.allowEmpty != oldWidget.allowEmpty;
    // A date the field reported, now held by the caller, while the diver has
    // typed on since then in the same frame: not a new date of the caller.
    final newFromCaller =
        value != oldWidget.value &&
        _lastAccepted != Parsed<CalendarDate?, DateFieldError>(value);
    if (value != oldWidget.value) _lastAccepted = null;
    if (textIsAccepted && textResult.value == value) {
      if (limitsChanged) {
        // The caller's own date, refused before, is accepted again.
        _shownError = null;
        _reportAfterFrame();
      } else {
        // The caller holds the date of the text, typically the one just
        // reported: the error on screen waits for the end of the typing.
        _known = textResult;
      }
    } else if (newFromCaller || textIsAccepted) {
      // The caller gives a new date, or keeps its own date instead of the one
      // of the text: the text shows the caller's date.
      final text = value?.format() ?? '';
      if (_controller.text != text) _controller.text = text;
      _takeCallerValue();
    } else if (limitsChanged) {
      _shownError = _shownAtOnce(_refusal(textResult));
      _reportAfterFrame();
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Records that the text now shows the caller's date, shows its error if
  /// the field refuses it, and reports that refusal after the frame.
  ///
  /// An empty field shows its error only when the diver leaves it or presses
  /// the action key (research uiux.md, R3.18), not when it is built.
  void _takeCallerValue() {
    _known = Parsed(widget.value);
    _lastAccepted = null;
    _shownError = _shownAtOnce(_refusal(_evaluate(_controller.text)));
    _reportAfterFrame();
  }

  /// The error to show for a refusal the diver did not type: all but empty.
  static DateFieldError? _shownAtOnce(DateFieldError? refusal) =>
      refusal == DateFieldError.empty ? null : refusal;

  /// Reports what the text stands for, after the current frame, if the caller
  /// does not know it yet. The caller may not be called while it builds.
  void _reportAfterFrame() {
    if (_evaluate(_controller.text) == _known) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  /// Reports what the text stands for, if the caller does not know it yet.
  void _report() {
    final result = _evaluate(_controller.text);
    if (result == _known) return;
    _known = result;
    if (result is Parsed<CalendarDate?, DateFieldError>) _lastAccepted = result;
    widget.onChanged(result);
  }

  /// The date of [text], no date, or the reason it is refused.
  DateFieldResult _evaluate(String text) {
    if (text.isEmpty && widget.allowEmpty) return const Parsed(null);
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

  static DateFieldError? _refusal(DateFieldResult result) => switch (result) {
    Refused(:final reason) => reason,
    Parsed() => null,
  };

  // A keystroke reports what the text stands for, but does not change the
  // error on screen (research uiux.md, R3.18).
  void _onTextChanged(String _) => _report();

  void _showCurrentError() =>
      setState(() => _shownError = _refusal(_evaluate(_controller.text)));

  void _onFocusChange() {
    if (!_focusNode.hasFocus) _showCurrentError();
  }

  void _onSubmitted(String _) => _showCurrentError();

  CalendarDate _clamp(CalendarDate date) =>
      date.isBefore(_first) ? _first : (date.isAfter(_last) ? _last : date);

  Future<void> _openCalendar() async {
    widget.onCalendarOpening?.call();
    final typed = _evaluate(_controller.text);
    final start = typed is Parsed<CalendarDate?, DateFieldError>
        ? typed.value
        : widget.value;
    final initial = _clamp(start ?? CalendarDate.fromDateTime(DateTime.now()));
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
    _controller.text = CalendarDate.fromDateTime(picked).format();
    _showCurrentError();
    _report();
  }

  @override
  Widget build(BuildContext context) {
    _checkLimits();
    final target = widget.minTouchTarget;
    final error = _shownError;
    final message = error == null ? null : widget.errorMessage(error);
    final spoken = widget.semanticsLabel;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: target),
            child: DateFieldMessage.neutralTheme(
              context,
              child: DateFieldMessage.readWithField(
                // The name is read first, before the error: the label drawn
                // in the field is not read a second time.
                name: spoken ?? widget.label,
                message: message,
                field: TextField(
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
                    // A widget, not labelText: labelText is cut to one line.
                    label: ExcludeSemantics(child: Text(widget.label)),
                    // A widget, not hintText: hintText is cut to the
                    // lines of the field, one.
                    hint: ExcludeSemantics(
                      excluding: spoken != null,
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

/// The message under a date field that refuses its text, drawn by
/// [FieldMessageLine], the look of the messages of the forms (decision D56
/// (c)): a neutral line with the icon of the neutral notices, in the colour
/// of the text, never in the red of the critical level (decision D44 (ad);
/// rule R5.28 of docs/step-5/research/uiux.md), on as many lines as it needs
/// (rule R2.9: no clipped text).
///
/// What is drawn is not read: the field reads the message in its own node
/// ([readWithField]), so that a screen reader reads it once.
class DateFieldMessage extends StatelessWidget {
  /// Says [text].
  const DateFieldMessage({super.key, required this.text});

  /// Why the text is refused.
  final String text;

  /// [child], a text field, drawn with no colour of error: its border, its
  /// label and its cursor keep the neutral colours of the theme while it
  /// shows a message (`InputDecorator` draws them in `colorScheme.error`).
  static Widget neutralTheme(BuildContext context, {required Widget child}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Theme(
      data: theme.copyWith(
        colorScheme: scheme.copyWith(
          error: scheme.onSurface,
          onError: scheme.surface,
        ),
      ),
      child: child,
    );
  }

  /// The text [field] as a screen reader reads it: by its [name] (null: by
  /// the label drawn in the field), then the [message] under it, in the
  /// same node, read once; the drawn message is not a node of its own.
  ///
  /// While it shows a message, the node is a live region, so that the
  /// message is announced when it appears or changes, as the messages of
  /// the forms are (`FieldMessage`). The message is in the label of the
  /// node, not in its hint: Flutter announces a live region when its label
  /// changes, not its hint (the Android bridge of the engine,
  /// AccessibilityBridge.java, `IS_LIVE_REGION && didChangeLabel()`), and
  /// Android reads the label and the hint of a text field together
  /// (BaseRoleConfigurator.java, `setHintText(getTextFieldHint())`).
  static Widget readWithField({
    required String? name,
    required String? message,
    required Widget field,
  }) => Semantics(
    label: name,
    liveRegion: message != null,
    child: Semantics(label: message, child: field),
  );

  /// The style of the hint of a text field, as `InputDecorator` draws a
  /// hintText (material_ui 1.12.0, `input_decorator.dart`, the hint style of
  /// Material 3): `bodyLarge` in `onSurfaceVariant`.
  static TextStyle? hintStyle(BuildContext context) {
    final theme = Theme.of(context);
    return theme.inputDecorationTheme.hintStyle ??
        theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
  }

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: FieldMessageLine(text: text));
}
