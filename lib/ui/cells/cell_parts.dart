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

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final first = earliest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnitsHeader(text: heading),
        // The shape of the date stands under the heading, where it wraps:
        // the label and the hint inside the field are one line each, which
        // the largest text cuts when they are longer than a short word (rule
        // R2.9 of docs/step-5/research/uiux.md).
        CellLine(text: texts.cellDateHint),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: CalendarDateField(
            value: value,
            onChanged: onChanged,
            allowEmpty: allowEmpty,
            label: texts.cellDateFieldLabel,
            hint: texts.cellDateFieldLabel,
            errorMessage: (error) =>
                cellDateError(texts, error, earliest: earliest),
            calendarButtonLabel: texts.cellDateCalendar,
            latest: latest,
            // A limit after the latest one would make the field assert:
            // the refusal of the repository stays the backstop then.
            earliest: first == null || first.isAfter(latest) ? null : first,
          ),
        ),
      ],
    );
  }
}

/// The manufacture date field of the cells under its [heading]: YYYY-MM or
/// YYYY-MM-DD (REQUIREMENTS.md, line 135), may be empty, no day or month
/// after [latest] (today: decision D43 (s)).
class CellManufactureField extends StatelessWidget {
  /// The field of [value] under [heading].
  const CellManufactureField({
    super.key,
    required this.heading,
    required this.value,
    required this.onChanged,
    required this.latest,
  });

  /// What the date is.
  final String heading;

  /// The date the screen holds.
  final ManufactureDate? value;

  /// What the text stands for, at each change.
  final ValueChanged<ManufactureDateResult> onChanged;

  /// The latest date accepted: today.
  final CalendarDate latest;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnitsHeader(text: heading),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: ManufactureDateField(
            value: value,
            onChanged: onChanged,
            allowEmpty: true,
            hint: texts.cellManufactureHint,
            errorMessage: (error) => cellManufactureError(texts, error),
            calendarButtonLabel: texts.cellDateCalendar,
            latest: latest,
          ),
        ),
      ],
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
