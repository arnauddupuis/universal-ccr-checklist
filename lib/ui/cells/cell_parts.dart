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

import '../../data/format/format_model.dart' show CellKind;
import '../../data/format/format_values.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/date_field/date_field.dart';
import '../../widgets/manufacture_date_field/manufacture_date_field.dart';
import '../units/units_parts.dart';

/// The parts that the screens of the cells share (task I): the kind of a
/// cell type, the date fields with their texts, the question asked before
/// an action that loses data, and the check of a manufacture date against
/// the day a cell is installed.

/// The kind of a cell type as its file gives it: galvanic or solid state
/// (REQUIREMENTS.md, line 138: "Some cells are galvanic, others are solid
/// state sensors."), "not decided yet" when its sheet leaves it open, or
/// null when the installed application no longer ships the type (its name
/// already says so).
String? cellKindText(AppLocalizations texts, Decided<CellKind>? kind) =>
    switch (kind) {
      null => null,
      Known(value: CellKind.galvanic) => texts.cellKindGalvanic,
      Known(value: CellKind.solidState) => texts.cellKindSolidState,
      Undecided() => texts.cellKindNotDecided,
    };

/// The kind of a cell type to show under its [name]: [kind], unless the
/// name already says it in the same words (the shipped cell types are named
/// after their kind), so that a line never repeats the one above it.
String? kindUnderName(String? kind, String name) => kind == name ? null : kind;

/// The message of a date field of the cells for [error]; [earliest] is the
/// earliest date the field accepts, when it has one.
String cellDateError(
  AppLocalizations texts,
  DateFieldError error, {
  CalendarDate? earliest,
}) => switch (error) {
  DateFieldError.empty => texts.cellDateErrorEmpty,
  DateFieldError.wrongShape => texts.cellDateErrorShape,
  DateFieldError.yearOutOfRange => texts.cellDateErrorYear,
  DateFieldError.monthOutOfRange => texts.cellDateErrorMonth,
  DateFieldError.dayOutOfRange => texts.cellDateErrorDay,
  DateFieldError.beforeEarliest =>
    earliest == null
        ? texts.cellDateErrorShape
        : texts.cellDateErrorBefore(earliest.format()),
  // The only latest date of the cells is today (decision D43 (s)).
  DateFieldError.afterLatest => texts.cellDateErrorAfterToday,
};

/// The message of the manufacture date field for [error].
String cellManufactureError(
  AppLocalizations texts,
  ManufactureDateError error,
) => switch (error) {
  ManufactureDateError.empty => texts.cellDateErrorEmpty,
  ManufactureDateError.wrongShape => texts.cellManufactureErrorShape,
  // The same words as the installation date: the part that is wrong.
  ManufactureDateError.yearOutOfRange => texts.cellDateErrorYear,
  ManufactureDateError.monthOutOfRange => texts.cellDateErrorMonth,
  ManufactureDateError.dayOutOfRange => texts.cellDateErrorDay,
  // The only latest date of the cells is today (decision D43 (s)).
  ManufactureDateError.afterLatest => texts.cellDateErrorAfterToday,
};

/// Whether the manufacture date [made] comes after [installed], the day the
/// cell was installed: a day after it, or a month after its month (a month
/// alone is never after a day of its own month). Such a date is refused by
/// the forms (decision D44 (aa)).
bool madeAfter(ManufactureDate? made, CalendarDate? installed) =>
    made != null &&
    installed != null &&
    ManufactureDateField.isAfter(made, installed);

/// A date field of the cells under its [heading]: YYYY-MM-DD, no day after
/// [latest] (today: decision D43 (s)), none before [earliest]. The heading
/// stands above the field and wraps; the field itself is labelled with the
/// shape of the date, which holds on one line at the largest text.
///
/// A screen reader reads the field by its name, then its form
/// ("Installation date, optional, YYYY-MM-DD"), never by its form alone; its
/// calendar button names the field; a [message] of the screen about the
/// date (a `FieldMessage`) is read with it, in one node.
class CellDateField extends StatelessWidget {
  /// The field of [value] under [heading].
  const CellDateField({
    super.key,
    required this.heading,
    required this.value,
    required this.onChanged,
    required this.allowEmpty,
    required this.latest,
    this.earliest,
    this.message,
  });

  /// What the date is.
  final String heading;

  /// The date the screen holds.
  final CalendarDate? value;

  /// What the text stands for, at each change.
  final ValueChanged<DateFieldResult> onChanged;

  /// Whether the field may be empty.
  final bool allowEmpty;

  /// The latest date accepted: today.
  final CalendarDate latest;

  /// The earliest date accepted, or null.
  final CalendarDate? earliest;

  /// What the screen says about the date under the field, or null.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final first = earliest;
    final said = message;
    return _DateFieldNode(
      heading: heading,
      form: texts.cellDateHint,
      message: said,
      field: CalendarDateField(
        value: value,
        onChanged: onChanged,
        allowEmpty: allowEmpty,
        label: texts.cellDateFieldLabel,
        hint: texts.cellDateFieldLabel,
        semanticsLabel: texts.cellDateFieldSpoken(heading, texts.cellDateHint),
        errorMessage: (error) =>
            cellDateError(texts, error, earliest: earliest),
        calendarButtonLabel: texts.cellDateCalendar(heading),
        latest: latest,
        // A limit after the latest one would make the field assert:
        // the refusal of the repository stays the backstop then.
        earliest: first == null || first.isAfter(latest) ? null : first,
      ),
    );
  }
}

/// The manufacture date field of the cells under its [heading]: YYYY-MM or
/// YYYY-MM-DD (REQUIREMENTS.md, line 135), may be empty, no day or month
/// after [latest] (today: decision D43 (s)). Read as [CellDateField] is.
class CellManufactureField extends StatelessWidget {
  /// The field of [value] under [heading].
  const CellManufactureField({
    super.key,
    required this.heading,
    required this.value,
    required this.onChanged,
    required this.latest,
    this.message,
  });

  /// What the date is.
  final String heading;

  /// The date the screen holds.
  final ManufactureDate? value;

  /// What the text stands for, at each change.
  final ValueChanged<ManufactureDateResult> onChanged;

  /// The latest date accepted: today.
  final CalendarDate latest;

  /// What the screen says about the date under the field, or null.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return _DateFieldNode(
      heading: heading,
      form: null,
      message: message,
      field: ManufactureDateField(
        value: value,
        onChanged: onChanged,
        allowEmpty: true,
        hint: texts.cellManufactureHint,
        semanticsLabel: texts.cellDateFieldSpoken(
          heading,
          texts.cellManufactureHint,
        ),
        errorMessage: (error) => cellManufactureError(texts, error),
        calendarButtonLabel: texts.cellDateCalendar(heading),
        latest: latest,
      ),
    );
  }
}

/// A date field of the cells as ONE node for the screen reader: the field,
/// read by its name and its form (the [heading] and the [form] drawn above
/// it are not read again), its calendar button and its error under it, and
/// the [message] of the screen about the date.
class _DateFieldNode extends StatelessWidget {
  const _DateFieldNode({
    required this.heading,
    required this.form,
    required this.message,
    required this.field,
  });

  final String heading;
  final String? form;
  final String? message;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final shape = form;
    final said = message;
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(child: UnitsHeader(text: heading)),
          // The shape of the date stands under the heading, where it wraps:
          // the label inside the field is one short word, so that it holds
          // at the largest text (rule R2.9 of docs/step-5/research/uiux.md).
          if (shape != null) ExcludeSemantics(child: CellLine(text: shape)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: field,
          ),
          if (said != null) FieldMessage(text: said),
        ],
      ),
    );
  }
}

/// Asks [question], with [text] under it, before an action that loses
/// data: two buttons named after their outcomes ([keep] first, then
/// [confirm]), on two rows 24 dp apart (rule R1.5 of
/// docs/step-5/research/uiux.md), neither the default one and neither red
/// (rule R5.28; findings F4.5 and F5.50); a touch outside the question, or
/// back, keeps what is. True to go on.
Future<bool> askBefore(
  BuildContext context, {
  required String question,
  required String text,
  required String keep,
  required Key keepKey,
  required String confirm,
  required Key confirmKey,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(question),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text),
            const SizedBox(height: 16),
            OutlinedButton(
              key: keepKey,
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(keep, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              key: confirmKey,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirm, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    ),
  );
  return answer ?? false;
}

/// A line of text of a screen of the cells, with the padding of the lists.
class CellLine extends StatelessWidget {
  /// Says [text].
  const CellLine({super.key, required this.text, this.style});

  /// What it says.
  final String text;

  /// Its style; the body text by default.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Text(text, style: style ?? Theme.of(context).textTheme.bodyLarge),
  );
}

/// What a write of a screen of the cells said under the button that caused
/// it ([OutcomeNotice]: a neutral box, a live region that a screen reader
/// announces as it appears), BROUGHT INTO VIEW at the end of every write
/// that says something: drawn under a button near the end of a list, it would otherwise
/// fall below the visible part of the screen, and after the diver confirms
/// nothing visible would change (on a device, the refusal to delete a cell
/// that recorded checklists point to started below the navigation bar:
/// docs/step-7/trip-release-package-17.md, result 4).
///
/// It is scrolled to after the frame that draws it, at once, with no slow
/// animation, by `Scrollable.ensureVisible`, as the other screens bring a
/// part into view (the unit screen, the levels, the run screen); only as far
/// as needed for its bottom to show, so that the button above it stays in
/// view where the screen has room for both.
///
/// A write is told from the one before by its [outcome], compared by
/// identity, not by its words: each write of the view models of the cells
/// gives a new outcome object (`runWrite`), so that the same refusal given
/// a second time is brought into view again, also when the write ends
/// before the next frame and no build ever saw the box empty (the review of
/// the round K19, M1). An outcome is brought into view once: a box that
/// leaves the built part of the list and is built again by a scroll is not
/// brought into view again (round K21).
class SeenOutcomeNotice extends StatefulWidget {
  /// Says [text], when it is not null, and brings it into view when a new
  /// [outcome] says it.
  const SeenOutcomeNotice({
    super.key,
    required this.outcome,
    required this.text,
  });

  /// How the write whose words are [text] ended (a `WriteOutcome`), or
  /// null; a new object for each write.
  final Object? outcome;

  /// What the write said, or null.
  final String? text;

  @override
  State<SeenOutcomeNotice> createState() => _SeenOutcomeNoticeState();
}

class _SeenOutcomeNoticeState extends State<SeenOutcomeNotice> {
  /// The outcomes already brought into view, by identity, kept beyond the
  /// state of one box: a box that leaves the built part of its list and is
  /// built again by a scroll gets a new state for the SAME outcome, and is
  /// not brought into view again (round K21; the report of round K20: the
  /// list jumped to the box under the diver's finger). An entry goes with
  /// its outcome.
  static final Expando<bool> _broughtIntoView = Expando('broughtIntoView');

  @override
  void initState() {
    super.initState();
    if (widget.text != null) _bringIntoViewOnce();
  }

  @override
  void didUpdateWidget(SeenOutcomeNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != null && !identical(widget.outcome, oldWidget.outcome)) {
      _bringIntoViewOnce();
    }
  }

  /// Brings the box into view for an outcome not yet brought into view: at
  /// the end of a write, never when the list only builds the box again. An
  /// outcome that an [Expando] cannot hold (null, a number, a string, a
  /// boolean, a record) is brought into view as before round K21.
  void _bringIntoViewOnce() {
    final outcome = widget.outcome;
    if (outcome != null &&
        outcome is! num &&
        outcome is! String &&
        outcome is! bool &&
        outcome is! Record) {
      if (_broughtIntoView[outcome] ?? false) return;
      _broughtIntoView[outcome] = true;
    }
    _bringIntoView();
  }

  void _bringIntoView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => OutcomeNotice(text: widget.text);
}
