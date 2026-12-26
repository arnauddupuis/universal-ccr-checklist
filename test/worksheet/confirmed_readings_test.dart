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

// The gate test of milestone M6 for the linearity worksheet
// (docs/step-7/gates.md, M6: "test/worksheet/confirmed_readings_test.dart
// against the confirmed readings of step 2"): the table that the screen
// shows (lib/rules/worksheet_table.dart), on the REAL generated files of
// assets/checklists/ (the Sidewinder worksheet W1 and the cell types
// definition it names), fed with the readings of Arnaud's own confirmed
// sheets.
//
// THE REFERENCE is the readings of docs/step-2/scans-reference-readings.json
// (status "CONFIRMED by Arnaud on 2026-12-01"): the millivolts in air and in
// oxygen of each worksheet row. The linearity column that the same file
// computes is ROUNDED, while the application cuts (docs/step-7/rules.md, R8,
// "For milestone M6"): this test never reads it. The expected linearity is
// computed by an ORACLE WRITTEN APART in this file: its own parser of the
// readings and its own fractions of BigInt, never ExactDecimal, computePart
// or the table; its two numbers, the divisor 0.21 and the 2 decimals, are
// read from the sentences of REQUIREMENTS.md quoted below, never typed.
// What Arnaud wrote by hand is compared with the exact value within a
// rounding or a cut of his last digit, as the domain check of M3 did
// (docs/step-7/reviews/m3/check-on-real-values.md, "Arnaud's confirmed
// sheets"): it is evidence that the oracle reads his sheets right, not an
// expected output.
//
// TEST FIXTURES, INVENTED: the identifiers of the cells, their positions
// beyond the order of the rows of a sheet, the date of the run, and every
// reading of the edge rows (each built from the numbers of the quoted
// sentences, so that it falls exactly where the row says).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/rules/computed.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';
import 'package:universal_ccr_checklist/rules/worksheet_table.dart';

// ------------------------------------------------ the sentences it proves

/// The second step of the worksheet: the divisor of the oracle, read from
/// it. Not proven here (milestone M3 proves it), so its number is not named.
const lin03 =
    'Divide that number by 0.21. This gives the theoretical value in O2. '
    '(Computed by the application.)';

/// LIN-07.
const lin07 =
    'The coefficient is shown as a percentage with 2 decimals (more is '
    'useless).';

/// LIN-10.
const lin10 =
    "I wouldn't dive with a number below 75%: it is a critical "
    'warning.';

/// LIN-11.
const lin11 =
    'There is no warning level above 75% and no rule for a result above '
    '100%';

/// LIN-18.
const lin18 = 'The 75% is judged on the value shown with 2 decimals.';

/// LIN-19.
const lin19 =
    'That value is cut, not rounded: 74.996 is shown as 74.99 and raises '
    'the critical warning.';

/// LIN-24: the sentence of his "all yes" of 2026-12-25 to W29, from his
/// answer F19 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
/// W29), written at the end of line 121 by round A.
const lin24 =
    'The other values that the application computes, for example the "/ '
    '.21" column of the worksheet, are shown the same way: 2 decimals, cut.';

/// PRE-35.
const pre35 = 'Where both readings exist, the linearity is computed.';

/// The order of the cells: quoted for the order of the positions of the
/// table; its requirement is about the order in which the diver enters the
/// cells, which this table does not prove, so its number is not named.
const lin09 = 'The cells are entered in the order of the dive computer.';

/// The paper sheets write the linearity two ways (REQUIREMENTS.md, "Import
/// of a manual checklist"; quoted for the reading of his hand, not proven).
const writtenTwoWays =
    'the linearity is written sometimes as a coefficient (0.91) and '
    'sometimes as a percentage (91),';

final String _requirements = File('REQUIREMENTS.md').readAsStringSync();

/// [sentence], after checking that REQUIREMENTS.md holds it word for word.
/// Throws a [StateError] when it does not: no number is read from a
/// sentence that REQUIREMENTS.md no longer holds.
String quoted(String sentence) {
  if (!_requirements.contains(sentence)) {
    throw StateError('REQUIREMENTS.md does not hold "$sentence"');
  }
  return sentence;
}

/// The one match of [pattern] in the quoted [sentence], group [group].
String numberIn(String sentence, String pattern, [int group = 1]) =>
    RegExp(pattern).firstMatch(quoted(sentence))!.group(group)!;

// ------------------------------------------------------------ the oracle

/// A fraction of the ORACLE: its own arithmetic, BigInt numerator over a
/// positive BigInt denominator. It shares no code with the application.
class Q {
  Q(this.n, this.d) {
    if (d <= BigInt.zero) throw ArgumentError('positive denominator');
  }

  /// Reads a decimal written with ASCII digits and at most one point.
  factory Q.read(String text) {
    final m = RegExp(r'^(\d*)(?:\.(\d*))?$').firstMatch(text.trim());
    if (m == null || (m.group(1)! + (m.group(2) ?? '')).isEmpty) {
      throw FormatException('not a reading', text);
    }
    final fraction = m.group(2) ?? '';
    return Q(
      BigInt.parse('${m.group(1)!}$fraction'.padLeft(1, '0')),
      BigInt.from(10).pow(fraction.length),
    );
  }

  final BigInt n;
  final BigInt d;

  Q operator *(Q o) => Q(n * o.n, d * o.d);
  Q operator /(Q o) =>
      o.n.isNegative ? Q(-n * o.d, d * -o.n) : Q(n * o.d, d * o.n);
  bool operator <(Q o) => n * o.d < o.n * d;
  bool get isZero => n == BigInt.zero;

  @override
  bool operator ==(Object o) => o is Q && n * o.d == o.n * d;

  @override
  int get hashCode => 0;

  /// Cut (towards zero; the readings are never negative here) at [places]
  /// decimals, written with exactly [places] decimals.
  String cutTo(int places) {
    final scaled = n * BigInt.from(10).pow(places) ~/ d;
    final digits = scaled.toString().padLeft(places + 1, '0');
    if (places == 0) return digits;
    final split = digits.length - places;
    return '${digits.substring(0, split)}.${digits.substring(split)}';
  }

  /// Cut at the step [unit] (1, 0.1, 10...): the largest multiple of it
  /// that is not above this value.
  Q cutAt(Q unit) {
    final k = (this / unit);
    return Q(k.n ~/ k.d, BigInt.one) * unit;
  }

  /// Rounded half up at the step [unit].
  Q roundAt(Q unit) {
    final k = (this / unit);
    return Q((k.n * BigInt.two + k.d) ~/ (k.d * BigInt.two), BigInt.one) * unit;
  }

  @override
  String toString() => '$n/$d';
}

/// The hundred of "per cent": the meaning of the sign %, not a value of a
/// sheet.
final Q perCent = Q(BigInt.from(100), BigInt.one);

/// The oracle's divisor, read from the sentence [lin03].
final Q oracleDivisor = Q.read(numberIn(lin03, r'by (\d+\.\d+)\.'));

/// The oracle's decimals, read from the sentence of LIN-07.
final int oracleDecimals = int.parse(numberIn(lin07, r'with (\d+) decimals'));

/// The exact linearity in per cent: the reading in oxygen divided by the
/// reading in air divided by the divisor (REQUIREMENTS.md, "Linearity
/// worksheet", steps 2 and 4), times one hundred.
Q oracleExact(String air, String oxygen) =>
    Q.read(oxygen) / (Q.read(air) / oracleDivisor) * perCent;

/// The linearity as the oracle shows it: cut at [oracleDecimals].
String oracleShown(String air, String oxygen) =>
    oracleExact(air, oxygen).cutTo(oracleDecimals);

// ------------------------------------------------- the shipped Sidewinder

/// The generated files, decoded as shipped.
class Shipped {
  Shipped() {
    const folder = 'assets/checklists';
    cellTypes = decodeCellTypesFileText(
      File('$folder/cell-types.json').readAsStringSync(),
    ).file!;
    final appTexts = decodeAppTextsFileText(
      File('$folder/app-texts.json').readAsStringSync(),
    ).file!;
    model = decodeModelFileText(
      File('$folder/sidewinder.json').readAsStringSync(),
      origin: ChecklistOrigin.shipped,
      cellTypes: cellTypes,
      appTexts: appTexts,
    ).file!.file;
    worksheet = model.worksheets.single;
    definition = cellTypes.definitions.singleWhere(
      (d) => d.id == worksheet.definition.valueOrNull,
    );
    final rows = [
      for (final l in model.lists) ...[
        ...l.headers,
        for (final s in l.sections) ...s.rows,
      ],
    ];
    list = model.lists.singleWhere(
      (l) => [
        ...l.headers,
        for (final s in l.sections) ...s.rows,
      ].any((r) => r.fills.isNotEmpty),
    );
    air = _column(PartType.cellMillivoltsInAir);
    oxygen = _column(PartType.cellMillivoltsInOxygen);
    linearity = _column(PartType.linearity);
    theoretical = worksheet.columns.singleWhere(
      (c) =>
          _part(c).body.formula?.valueOrNull?.dividend == air.part!.valueOrNull,
    );
    String filler(WorksheetColumn c) => rows
        .singleWhere(
          (r) => r.fills.any(
            (f) => f.worksheet == worksheet.id && f.columns.contains(c.id),
          ),
        )
        .id;
    airRow = filler(air);
    oxygenRow = filler(oxygen);
    galvanic = cellTypes.cellTypes
        .singleWhere((t) => t.kind.valueOrNull == CellKind.galvanic)
        .id;
  }

  late final CellTypesFile cellTypes;
  late final ModelFile model;
  late final ChecklistList list;
  late final Worksheet worksheet;
  late final WorksheetDefinition definition;
  late final WorksheetColumn air;
  late final WorksheetColumn theoretical;
  late final WorksheetColumn oxygen;
  late final WorksheetColumn linearity;
  late final String airRow;
  late final String oxygenRow;
  late final String galvanic;

  WorksheetPart _part(WorksheetColumn c) =>
      definition.parts.singleWhere((p) => p.id == c.part!.valueOrNull);

  WorksheetColumn _column(PartType type) => worksheet.columns.singleWhere(
    (c) => _part(c).body.holds?.valueOrNull?.type.valueOrNull == type,
  );

  /// The part that [c] shows.
  PartBody bodyOf(WorksheetColumn c) => _part(c).body;
}

final shipped = Shipped();

/// The date of every run: INVENTED.
final runDate = CalendarDate(2026, 6, 15);

/// An INVENTED run of the shipped Sidewinder. [readings] gives, per cell
/// identifier, the reading in air and in oxygen (null: not typed; '' : a
/// number half typed, kept as text only, so no number). [positions] gives
/// the position of each cell (by default the cells in the order of the
/// map, from position 1). [order] lists the cell identifiers in the order
/// the values were typed (by default the order of the map).
class SwRun {
  SwRun(
    this.readings, {
    Map<int, int>? positions,
    this.order,
    this.model,
    this.cellTypes,
  }) : positions =
           positions ??
           {for (final (i, id) in readings.keys.indexed) id: i + 1};

  final Map<int, (String?, String?)> readings;
  final Map<int, int> positions;
  final List<int>? order;

  /// An INVENTED variant of the shipped model file, or null for the file.
  final ModelFile? model;

  /// An INVENTED variant of the shipped cell types file, or null.
  final CellTypesFile? cellTypes;

  List<RunValue> get values {
    final out = <RunValue>[];
    var id = 0;
    void add(String step, String column, int cell, String? text) {
      if (text == null) return;
      id++;
      out.add(
        RunValue(
          valueId: id,
          answerId: id,
          stepKey: step,
          valueKey: column,
          subject: AboutCell(cell),
          number: text.isEmpty ? null : ExactDecimal.parse(text),
          cellTypeKey: shipped.galvanic,
        ),
      );
    }

    final cells = order ?? readings.keys.toList();
    // All readings in air first, then all in oxygen, as a run is filled.
    for (final cell in cells) {
      add(shipped.airRow, shipped.air.id, cell, readings[cell]!.$1);
    }
    for (final cell in cells) {
      add(shipped.oxygenRow, shipped.oxygen.id, cell, readings[cell]!.$2);
    }
    return out;
  }

  List<RunCell> get cells => [
    for (final MapEntry(key: id, value: position) in positions.entries)
      RunCell(
        cellId: id,
        position: position,
        installationDate: runDate,
        manufacture: MonthDate(runDate.year, runDate.month),
      ),
  ];

  RunJudgementInput get input => RunJudgementInput(
    list: shipped.list,
    model: model ?? shipped.model,
    cellTypes: cellTypes ?? shipped.cellTypes,
    date: runDate,
    values: values,
    cells: {for (final c in cells) c.cellId: c},
  );

  WorksheetTable table() => worksheetTable(
    input,
    shipped.worksheet.id,
    positions: positions.values,
    cells: cells,
  );

  /// The warnings of the linearity that judgeRun gives, by cell.
  Map<int, List<JudgedWarning>> linearityWarnings() {
    final out = <int, List<JudgedWarning>>{};
    for (final w in judgeRun(input).warnings) {
      if (w.cause != WarningCause.computedLimit) continue;
      (out[w.place.cellId!] ??= []).add(w);
    }
    return out;
  }
}

/// The entry of [column] at [position] of [t].
WorksheetEntry entryAt(
  WorksheetTable t,
  int position,
  WorksheetColumn column,
) => t.rows.singleWhere((r) => r.position == position).entries[column.id]!;

/// The linearity shown at [position] of [t], as text.
String shownAt(WorksheetTable t, int position) {
  final e = entryAt(t, position, shipped.linearity);
  expect(e, isA<EntryComputed>(), reason: 'position $position: $e');
  return (e as EntryComputed).shown.toString();
}

// ------------------------------------------ INVENTED variants of the files

/// The shipped model file with [worksheet] in place of its worksheet.
ModelFile withWorksheet(Worksheet worksheet) => ModelFile(
  defaultLanguage: shipped.model.defaultLanguage,
  sheet: shipped.model.sheet,
  model: shipped.model.model,
  sources: shipped.model.sources,
  worksheets: [worksheet],
  lists: shipped.model.lists,
);

/// The shipped worksheet with [definition] and [columns] given in place of
/// its own.
Worksheet worksheetWith({
  Decided<String?>? definition,
  List<WorksheetColumn>? columns,
}) => Worksheet(
  id: shipped.worksheet.id,
  title: shipped.worksheet.title,
  definition: definition ?? shipped.worksheet.definition,
  shows: shipped.worksheet.shows,
  columns: columns ?? shipped.worksheet.columns,
);

/// [c] showing [part] in place of its own.
WorksheetColumn columnShowing(WorksheetColumn c, Decided<String> part) =>
    WorksheetColumn(id: c.id, label: c.label, part: part, limits: c.limits);

/// [b] with the parts given in place of its own; [shown] gives the new
/// `shown`, null included.
PartBody bodyWith(
  PartBody b, {
  Decided<FilledBy>? filled,
  Decided<Holds>? holds,
  Decided<Shown>? Function()? shown,
}) => PartBody(
  filled: filled ?? b.filled,
  content: b.content,
  holds: holds ?? b.holds,
  formula: b.formula,
  shown: shown == null ? b.shown : shown(),
  limits: b.limits,
);

/// The shipped cell types file with the part that [column] shows given
/// the body [body].
CellTypesFile withBody(WorksheetColumn column, PartBody body) {
  final f = shipped.cellTypes;
  return CellTypesFile(
    defaultLanguage: f.defaultLanguage,
    sheet: f.sheet,
    version: f.version,
    cellTypes: f.cellTypes,
    levels: f.levels,
    generalRules: f.generalRules,
    definitions: [
      for (final d in f.definitions)
        WorksheetDefinition(
          id: d.id,
          what: d.what,
          shows: d.shows,
          questions: d.questions,
          parts: [
            for (final p in d.parts)
              p.id == column.part!.valueOrNull
                  ? WorksheetPart(id: p.id, body: body, questions: p.questions)
                  : p,
          ],
        ),
    ],
  );
}

/// The INVENTED question of every variant: no sheet asks it.
const inventedQuestion = 'invented.Q1';

// ------------------------------------------- the confirmed readings file

/// One worksheet row of a confirmed sheet.
class ConfirmedRow {
  ConfirmedRow(this.sheet, this.row, this.air, this.oxygen, this.written);

  final String sheet;
  final int row;
  final String air;
  final String oxygen;

  /// What he wrote in the column of the linearity, as each reader read it;
  /// empty when he wrote nothing.
  final List<String> written;

  @override
  String toString() => '$sheet row $row ($air, $oxygen)';
}

List<ConfirmedRow> confirmedRows() {
  final file = jsonDecode(
    File('docs/step-2/scans-reference-readings.json').readAsStringSync(),
  ) as Map<String, Object?>;
  if (!(file['status']! as String).startsWith('CONFIRMED by Arnaud')) {
    throw StateError('the readings are not confirmed');
  }
  List<String> readings(Object? asWritten) => switch (asWritten) {
    final String s => [if (s.isNotEmpty) s],
    final Map<String, Object?> m => [
      for (final v in m.values)
        if (v is String && v.isNotEmpty) v,
    ],
    _ => throw FormatException('as_written', '$asWritten'),
  };
  Map<String, Object?> map(Object? o) => o! as Map<String, Object?>;
  final out = <ConfirmedRow>[];
  for (final scan in file['scans']! as List<Object?>) {
    for (final o in map(scan)['worksheet']! as List<Object?>) {
      final row = map(o);
      out.add(
        ConfirmedRow(
          map(scan)['date']! as String,
          row['row']! as int,
          map(row['mv_air'])['value']! as String,
          map(row['mv_o2'])['value']! as String,
          readings(map(row['written_linearity'])['as_written']),
        ),
      );
    }
  }
  return out;
}

/// Whether [written], a linearity in his hand (a coefficient such as 0.91
/// or a percentage such as 91, see [writtenTwoWays]), is the [exact]
/// percentage cut or rounded at his last digit. A coefficient is a number
/// whose whole part is zero: "around 90%" (REQUIREMENTS.md, L125) is never
/// below one per cent.
bool withinHisLastDigit(String written, Q exact) {
  final m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(written);
  if (m == null) return false;
  final places = (m.group(2) ?? '').length;
  final asCoefficient = BigInt.parse(m.group(1)!) == BigInt.zero;
  var value = Q.read(written);
  var unit = Q(BigInt.one, BigInt.from(10).pow(places));
  if (asCoefficient) {
    value = value * perCent;
    unit = unit * perCent;
  }
  return exact.cutAt(unit) == value || exact.roundAt(unit) == value;
}

void main() {
  final rows = confirmedRows();
  final bySheet = <String, List<ConfirmedRow>>{};
  for (final r in rows) {
    (bySheet[r.sheet] ??= []).add(r);
  }

  group('the oracle, before it judges anything', () {
    test('its divisor and its decimals are those of the sentences, and the '
        'shipped files write the same', () {
      // The divisor of the part that the column "/ .21" shows, and the
      // decimals of the part of the linearity, as the shipped file has them.
      final formula = shipped.bodyOf(shipped.theoretical).formula!.valueOrNull!;
      expect(Q.read(formula.divisorNumber!.toString()), oracleDivisor);
      final shown = shipped.bodyOf(shipped.linearity).shown!.valueOrNull!;
      expect(shown.decimals.valueOrNull, oracleDecimals);
      expect(shown.rounding.valueOrNull, Rounding.cut);
    });

    test('it cuts as the sentence of LIN-19 does', () {
      final shown = numberIn(lin19, r'(\d+\.\d+) is shown as (\d+\.\d+)', 2);
      final exact = numberIn(lin19, r'(\d+\.\d+) is shown as (\d+\.\d+)');
      expect(Q.read(exact).cutTo(oracleDecimals), shown);
    });

    test('it reads what Arnaud wrote by hand for the theoretical value, '
        'within a rounding or a cut of his last digit', () {
      // His "/ .21" column: evidence that the divisor is read right, the
      // same check as the domain check of M3.
      final file = jsonDecode(
        File('docs/step-2/scans-reference-readings.json').readAsStringSync(),
      ) as Map<String, Object?>;
      var compared = 0;
      for (final scan in file['scans']! as List<Object?>) {
        for (final row
            in (scan! as Map<String, Object?>)['worksheet']! as List<Object?>) {
          final r = row! as Map<String, Object?>;
          final written =
              (r['written_expected']! as Map<String, Object?>)['as_written'];
          final air =
              (r['mv_air']! as Map<String, Object?>)['value']! as String;
          if (written is! String || written.isEmpty) continue;
          final exact = Q.read(air) / oracleDivisor;
          final m = RegExp(r'^\d+(?:\.(\d+))?$').firstMatch(written)!;
          final unit = Q(
            BigInt.one,
            BigInt.from(10).pow((m.group(1) ?? '').length),
          );
          final value = Q.read(written);
          expect(
            exact.cutAt(unit) == value || exact.roundAt(unit) == value,
            isTrue,
            reason: '$air: he wrote $written',
          );
          compared++;
        }
      }
      expect(compared, greaterThan(0));
    });
  });

  group('every worksheet row of the confirmed sheets (the gate of M6)', () {
    test('the file gives readings, a whole worksheet per sheet', () {
      expect(rows, isNotEmpty);
      for (final sheet in bySheet.values) {
        expect(
          {for (final r in sheet) r.row}.length,
          sheet.length,
          reason: 'one row per cell',
        );
      }
    });

    for (final MapEntry(key: sheet, value: sheetRows) in bySheet.entries) {
      test('$sheet: per cell, the linearity that the table shows is the '
          "oracle's, cut at 2 decimals (LIN-07: \"$lin07\"; LIN-19: "
          '"$lin19"), computed where both readings exist (PRE-35: "$pre35"), '
          'and the judgement of the run agrees with it (LIN-18: "$lin18")', () {
        quoted(lin07);
        quoted(lin19);
        quoted(pre35);
        quoted(lin18);
        // The rows of a sheet are the cells in the order of the dive
        // computer (the file's status line; [lin09]), so the row number is
        // the position.
        quoted(lin09);
        final run = SwRun(
          {for (final r in sheetRows) 10 * r.row: (r.air, r.oxygen)},
          positions: {for (final r in sheetRows) 10 * r.row: r.row},
        );
        final t = run.table();
        final warnings = run.linearityWarnings();
        final limit = Q.read(numberIn(lin10, r'below (\d+)%'));
        for (final r in sheetRows) {
          final shown = shownAt(t, r.row);
          expect(shown, oracleShown(r.air, r.oxygen), reason: '$r');
          // Exactly the decimals of the sentence, also when they are zeros.
          expect(shown.split('.').last.length, oracleDecimals, reason: '$r');
          final c1 = entryAt(t, r.row, shipped.air);
          expect((c1 as EntryTyped).number, ExactDecimal.parse(r.air));
          final c3 = entryAt(t, r.row, shipped.oxygen);
          expect((c3 as EntryTyped).number, ExactDecimal.parse(r.oxygen));
          // The value the rule judges is the value shown.
          final below = Q.read(shown) < limit;
          expect(
            warnings[10 * r.row]?.map((w) => w.level).toList(),
            below ? [WarningLevel.critical] : isNull,
            reason: '$r',
          );
        }
      });
    }

    test(
      'what Arnaud wrote by hand is the linearity of the table within a '
      'rounding or a cut of his last digit (his hand, read as "$writtenTwoWays")',
      () {
        quoted(writtenTwoWays);
        var compared = 0;
        var cutDiffersFromRounded = 0;
        for (final MapEntry(value: sheetRows) in bySheet.entries) {
          final run = SwRun(
            {for (final r in sheetRows) 10 * r.row: (r.air, r.oxygen)},
            positions: {for (final r in sheetRows) 10 * r.row: r.row},
          );
          final t = run.table();
          for (final r in sheetRows) {
            final exact = oracleExact(r.air, r.oxygen);
            final shown = shownAt(t, r.row);
            if (Q.read(shown) !=
                exact.roundAt(
                  Q(BigInt.one, BigInt.from(10).pow(oracleDecimals)),
                )) {
              cutDiffersFromRounded++;
            }
            if (r.written.isEmpty) continue;
            expect(
              r.written.any((w) => withinHisLastDigit(w, exact)),
              isTrue,
              reason: '$r: he wrote ${r.written}, the table shows $shown',
            );
            compared++;
          }
        }
        expect(compared, greaterThan(0));
        // Real sheets where the cut and the rounding differ: the rows that
        // tell a table that cuts from one that rounds.
        expect(cutDiffersFromRounded, greaterThan(0));
      },
    );
  });

  group('invented edge rows on the shipped Sidewinder', () {
    // The reading in air that makes the theoretical value one hundred: the
    // divisor of the sentence times one hundred, so that the linearity in
    // per cent is the reading in oxygen itself.
    final hundredAir = (oracleDivisor * perCent).cutTo(oracleDecimals);
    final limit = numberIn(lin10, r'below (\d+)%');

    test('exactly on the limit: shown with 2 decimals and no warning; one '
        'digit under it: critical (LIN-10: "$lin10"; LIN-18: "$lin18")', () {
      // One digit of the shown value under the limit.
      final onLimit = Q.read(limit);
      final step = BigInt.from(10).pow(oracleDecimals);
      final underText = Q(
        onLimit.n * step - onLimit.d,
        onLimit.d * step,
      ).cutTo(oracleDecimals);
      final run = SwRun({5: (hundredAir, limit), 7: (hundredAir, underText)});
      final t = run.table();
      expect(shownAt(t, 1), oracleShown(hundredAir, limit));
      expect(shownAt(t, 2), underText);
      expect(Q.read(shownAt(t, 2)) < Q.read(limit), isTrue);
      final warnings = run.linearityWarnings();
      expect(warnings[5], isNull);
      expect(warnings[7]!.single.level, WarningLevel.critical);
    });

    test('the example of the sentence: 74.996 is shown as 74.99, never '
        'rounded, and raises the critical warning (LIN-19: "$lin19")', () {
      final exact = numberIn(lin19, r'(\d+\.\d+) is shown as (\d+\.\d+)');
      final shown = numberIn(lin19, r'(\d+\.\d+) is shown as (\d+\.\d+)', 2);
      final run = SwRun({3: (hundredAir, exact)});
      final t = run.table();
      expect(shownAt(t, 1), shown);
      expect(run.linearityWarnings()[3]!.single.level, WarningLevel.critical);
    });

    test('a result above 100 % is shown as it is, never capped, and raises '
        'no linearity warning (the warnings whose cause is the computed '
        'limit, on invented readings outside the ranges of REQUIREMENTS.md '
        'line 207) (LIN-11: "$lin11")', () {
      quoted(lin11);
      // Twice the theoretical value: 200 %.
      final oxygen =
          (Q.read(hundredAir) / oracleDivisor * Q(BigInt.two, BigInt.one))
              .cutTo(oracleDecimals);
      final run = SwRun({1: (hundredAir, oxygen)});
      final shown = shownAt(run.table(), 1);
      expect(shown, oracleShown(hundredAir, oxygen));
      expect(Q.read(shown) < perCent, isFalse);
      expect(run.linearityWarnings(), isEmpty);
    });

    test('a reading missing: nothing is shown, never 0, and the other '
        'readings stay (PRE-35: "$pre35")', () {
      quoted(pre35);
      // INVENTED readings.
      final run = SwRun({
        1: ('11.4', null), // the reading in oxygen not typed yet
        2: (null, '48.6'), // the reading in air not typed
        3: ('12.8', ''), // the reading in oxygen half typed: no number
        4: (null, null),
      });
      final t = run.table();
      for (final position in [1, 2, 3, 4]) {
        expect(
          entryAt(t, position, shipped.linearity),
          const EntryEmpty(),
          reason: 'position $position',
        );
      }
      expect(
        (entryAt(t, 1, shipped.air) as EntryTyped).number,
        ExactDecimal.parse('11.4'),
      );
      expect(entryAt(t, 1, shipped.oxygen), const EntryEmpty());
      expect(entryAt(t, 2, shipped.air), const EntryEmpty());
      expect(entryAt(t, 2, shipped.theoretical), const EntryEmpty());
      expect(entryAt(t, 3, shipped.oxygen), const EntryEmpty());
      expect(entryAt(t, 4, shipped.air), const EntryEmpty());
      expect(run.linearityWarnings(), isEmpty);
    });

    test('a reading of zero in air: the linearity cannot be computed and '
        'the table says why; a reading of zero in oxygen is shown as a '
        'number, not as an empty entry', () {
      final run = SwRun({1: ('0', '48.6'), 2: ('12.8', '0')}); // INVENTED
      final t = run.table();
      expect(
        entryAt(t, 1, shipped.linearity),
        const EntryNotShown(Because(NotJudgedReason.zeroDivisor)),
      );
      expect((entryAt(t, 1, shipped.air) as EntryTyped).number.isZero, isTrue);
      expect(shownAt(t, 2), oracleShown('12.8', '0'));
      expect(Q.read(shownAt(t, 2)).isZero, isTrue);
    });

    test('the cells are paired by their position in the run, never by the '
        'order of typing nor by their identifiers ("$lin09")', () {
      quoted(lin09);
      // Three different readings, typed in the order 2, 3, 1, on cells
      // whose identifiers do not follow their positions.
      final readings = {
        30: ('10.4', '44.4'),
        10: ('11.7', '49.1'),
        20: ('12.9', '55.5'),
      }; // INVENTED
      final run = SwRun(
        readings,
        positions: {30: 1, 10: 2, 20: 3},
        order: [10, 20, 30],
      );
      final t = run.table();
      expect([for (final r in t.rows) r.position], [1, 2, 3]);
      expect([for (final r in t.rows) r.cellId], [30, 10, 20]);
      for (final (position, cell) in [(1, 30), (2, 10), (3, 20)]) {
        final (air, oxygen) = readings[cell]!;
        expect(shownAt(t, position), oracleShown(air, oxygen));
        final c1 = entryAt(t, position, shipped.air) as EntryTyped;
        expect(c1.value.subject, AboutCell(cell));
      }
      // The three are different, so a swap is seen.
      expect(
        {
          for (final p in [1, 2, 3]) shownAt(t, p),
        }.length,
        3,
      );
    });

    test('a value is read only at a row that fills its column, as the rule '
        'reads it', () {
      final run = SwRun({1: ('10.4', '44.4')});
      // INVENTED: a reading in air saved at the row of the oxygen flush,
      // which does not fill the column of the air.
      final stray = RunValue(
        valueId: 99,
        answerId: 99,
        stepKey: shipped.oxygenRow,
        valueKey: shipped.air.id,
        subject: const AboutCell(1),
        number: ExactDecimal.parse('20.1'),
        cellTypeKey: shipped.galvanic,
      );
      final input = run.input;
      final t = worksheetTable(
        RunJudgementInput(
          list: input.list,
          model: input.model,
          cellTypes: input.cellTypes,
          date: input.date,
          values: [...input.values, stray],
          cells: input.cells,
        ),
        shipped.worksheet.id,
        positions: run.positions.values,
        cells: run.cells,
      );
      expect(
        (entryAt(t, 1, shipped.air) as EntryTyped).number,
        ExactDecimal.parse('10.4'),
      );
      expect(shownAt(t, 1), oracleShown('10.4', '44.4'));
    });

    test('a position without exactly one cell shows no entry, and a cell '
        'at no position is named, never shown under another', () {
      final run = SwRun(
        {1: ('10.4', '44.4'), 2: ('11.7', '49.1'), 3: ('12.9', '55.5')},
        positions: {1: 1, 2: 1, 3: 9},
      );
      final t = worksheetTable(
        run.input,
        shipped.worksheet.id,
        positions: [3, 1, 2, 1],
        cells: run.cells,
      );
      expect([for (final r in t.rows) r.position], [1, 2, 3]);
      expect(t.rows[0].cellIds, [1, 2]);
      expect(t.rows[0].cellId, isNull);
      expect(t.rows[0].entries, isEmpty);
      expect(t.rows[1].cellIds, isEmpty);
      expect(t.rows[1].entries, isEmpty);
      expect(t.unplacedCells, [3]);
    });

    test('the columns: who fills each, at which row, its unit, and the '
        'texts shown with the worksheet, each once', () {
      final t = SwRun({1: ('10.4', '44.4')}).table();
      expect(
        [for (final c in t.columns) c.id],
        [for (final c in shipped.worksheet.columns) c.id],
      );
      final byId = {for (final c in t.columns) c.id: c};
      expect(byId[shipped.air.id]!.filledAt, [shipped.airRow]);
      expect(byId[shipped.theoretical.id]!.filledAt, [shipped.airRow]);
      expect(byId[shipped.oxygen.id]!.filledAt, [shipped.oxygenRow]);
      expect(byId[shipped.linearity.id]!.filledAt, [shipped.oxygenRow]);
      expect(byId[shipped.linearity.id]!.showsLinearity, isTrue);
      expect(byId[shipped.theoretical.id]!.showsLinearity, isFalse);
      // LIN-07: "shown as a percentage".
      quoted(lin07);
      expect(byId[shipped.linearity.id]!.unit, const Known(FormatUnit.percent));
      expect(byId[shipped.air.id]!.filled, const Known(FilledBy.diver));
      expect(
        byId[shipped.linearity.id]!.filled,
        const Known(FilledBy.application),
      );
      expect(t.notDone, isNull);
      final shows = {...shipped.worksheet.shows, ...shipped.definition.shows};
      expect(t.shows, shows.toList());
    });

    // How the theoretical value is shown: Arnaud's answer F19 of
    // docs/step-7/questions-for-arnaud.md (line 372), "same => 2 decimals
    // cut", to "The linearity is shown with 2 decimals, cut. With how many
    // decimals, cut or rounded, are the other values that the application
    // computes shown, for example the "/ .21" column of the worksheet?" (line
    // 370). "same" is the display of the linearity: the oracle's decimals,
    // read from the sentence of LIN-07, and its cut, of LIN-19.
    test('LIN-24 (the "/ .21" column of its sentence): the theoretical '
        'value of the shipped files is shown as the '
        'linearity is, at the decimals of "$lin07", cut as "$lin19" (answer '
        'F19: "same => 2 decimals cut"); empty when its reading is '
        'missing', () {
      quoted(lin24);
      quoted(lin19);
      // INVENTED readings; the one at position 3 has an exact theoretical
      // value whose next decimal would round it up.
      final t = SwRun({
        1: ('10.4', '44.4'),
        2: (null, '49.1'),
        3: ('12.1', '30.4'),
      }).table();
      for (final (position, air) in [(1, '10.4'), (3, '12.1')]) {
        final exact = Q.read(air) / oracleDivisor;
        final e = entryAt(t, position, shipped.theoretical) as EntryComputed;
        expect(e.shown.scale, oracleDecimals, reason: air);
        expect(e.shown.toString(), exact.cutTo(oracleDecimals), reason: air);
      }
      final unit = Q(BigInt.one, BigInt.from(10).pow(oracleDecimals));
      final exact3 = Q.read('12.1') / oracleDivisor;
      expect(
        exact3.cutAt(unit) == exact3.roundAt(unit),
        isFalse,
        reason: 'the fixture of position 3 tells a cut from a rounding',
      );
      expect(entryAt(t, 2, shipped.theoretical), const EntryEmpty());
    });

    // The values that the application computes, in the shipped files, are
    // the parts of the worksheet definitions that it fills (FORMAT.md: "A
    // worksheet is a table in which the application computes or compares").
    // This test takes every one of them, not only the theoretical value, so
    // that a computed value added later is held to the sentence too; the
    // test above checks the entries of the theoretical value on the table.
    test('LIN-24 "$lin24": every part of the shipped worksheet definitions '
        'that the application computes, the linearity aside, is shown with '
        'the decimals of the sentence, cut; on the table of the shipped '
        'Sidewinder, the only such column is the theoretical value', () {
      quoted(lin24);
      final decimals = int.parse(numberIn(lin24, r'(\d+) decimals, cut'));
      final rounding = Rounding.values.singleWhere(
        (r) => r.wire == numberIn(lin24, r'decimals, (\w+)\.$'),
      );
      expect(rounding, Rounding.cut);
      final others = [
        for (final d in shipped.cellTypes.definitions)
          for (final p in d.parts)
            if (p.body.filled == const Known(FilledBy.application) &&
                !holdsLinearity(p.body))
              p,
      ];
      expect(
        others.map((p) => p.id),
        contains(shipped.theoretical.part!.valueOrNull),
      );
      for (final p in others) {
        expect(
          p.body.shown,
          Known(Shown(decimals: Known(decimals), rounding: Known(rounding))),
          reason: p.id,
        );
      }
      final t = SwRun({1: ('10.4', '44.4')}).table();
      expect(
        [
          for (final c in t.columns)
            if (c.filled == const Known(FilledBy.application) &&
                !c.showsLinearity)
              c.id,
        ],
        [shipped.theoretical.id],
      );
    });
  });

  group('INVENTED variants of the files: what the table cannot show is '
      'said, never guessed', () {
    final readings = {1: ('10.4', '44.4')}; // INVENTED

    test('a definition left open: every entry waits for its question', () {
      final t = SwRun(
        readings,
        model: withWorksheet(
          worksheetWith(definition: const Undecided(inventedQuestion)),
        ),
      ).table();
      expect(t.notDone, const WaitsFor(inventedQuestion));
      for (final c in t.columns) {
        expect(c.body, isNull);
        expect(
          t.rows.single.entries[c.id],
          const EntryNotShown(WaitsFor(inventedQuestion)),
        );
      }
    });

    test('a definition that the cell types file does not have', () {
      final t = SwRun(
        readings,
        model: withWorksheet(
          worksheetWith(definition: const Known('invented.WD9')),
        ),
      ).table();
      expect(t.notDone, const Because(NotJudgedReason.notInDefinition));
      expect(t.shows, shipped.worksheet.shows);
    });

    test('a column whose part is left open, or names a part that the '
        'definition does not have', () {
      final t = SwRun(
        readings,
        model: withWorksheet(
          worksheetWith(
            columns: [
              for (final c in shipped.worksheet.columns)
                c.id == shipped.linearity.id
                    ? columnShowing(c, const Undecided(inventedQuestion))
                    : c.id == shipped.theoretical.id
                    ? columnShowing(c, const Known('invented.WP9'))
                    : c,
            ],
          ),
        ),
      ).table();
      expect(t.notDone, isNull);
      expect(
        entryAt(t, 1, shipped.linearity),
        const EntryNotShown(WaitsFor(inventedQuestion)),
      );
      expect(
        entryAt(t, 1, shipped.theoretical),
        const EntryNotShown(Because(NotJudgedReason.notInDefinition)),
      );
      expect(
        (entryAt(t, 1, shipped.air) as EntryTyped).number,
        ExactDecimal.parse('10.4'),
      );
      expect(t.columns.last.unit, isNull);
    });

    test('the linearity whose filling, holding or rounding is left open, or '
        'rounded: not shown, with the question or the reason', () {
      final body = shipped.bodyOf(shipped.linearity);
      final holds = body.holds!.valueOrNull!;
      final shown = body.shown!.valueOrNull!;
      for (final (variant, expected) in [
        (
          bodyWith(body, filled: const Undecided(inventedQuestion)),
          const EntryNotShown(WaitsFor(inventedQuestion)),
        ),
        (
          bodyWith(body, holds: const Undecided(inventedQuestion)),
          const EntryNotShown(WaitsFor(inventedQuestion)),
        ),
        (
          bodyWith(
            body,
            holds: Known(
              Holds(type: const Undecided(inventedQuestion), unit: holds.unit),
            ),
          ),
          const EntryNotShown(WaitsFor(inventedQuestion)),
        ),
        (
          bodyWith(
            body,
            shown: () => Known(
              Shown(
                decimals: shown.decimals,
                rounding: const Known(Rounding.rounded),
              ),
            ),
          ),
          const EntryNotShown(Because(NotJudgedReason.roundingNotDefined)),
        ),
      ]) {
        final t = SwRun(
          readings,
          cellTypes: withBody(shipped.linearity, variant),
        ).table();
        expect(entryAt(t, 1, shipped.linearity), expected, reason: '$variant');
      }
    });

    test('a computed value that is not the linearity: shown at the decimals '
        'its sheet gives, cut; not shown while they are open, nor rounded', () {
      final body = shipped.bodyOf(shipped.theoretical);
      final decimals = shipped.bodyOf(shipped.linearity).shown!.valueOrNull!;
      final cut = Known(
        Shown(decimals: decimals.decimals, rounding: const Known(Rounding.cut)),
      );
      final t = SwRun(
        readings,
        cellTypes: withBody(
          shipped.theoretical,
          bodyWith(body, shown: () => cut),
        ),
      ).table();
      final e = entryAt(t, 1, shipped.theoretical) as EntryComputed;
      expect(
        e.shown.toString(),
        (Q.read('10.4') / oracleDivisor).cutTo(oracleDecimals),
      );
      for (final (shown, expected) in <(Decided<Shown>? Function(), Object)>[
        (
          () => null,
          const EntryNotShown(Because(NotJudgedReason.roundingNotDefined)),
        ),
        (
          () => const Known(
            Shown(
              decimals: Undecided(inventedQuestion),
              rounding: Known(Rounding.cut),
            ),
          ),
          const EntryNotShown(WaitsFor(inventedQuestion)),
        ),
        (
          () => Known(
            Shown(
              decimals: decimals.decimals,
              rounding: const Undecided(inventedQuestion),
            ),
          ),
          const EntryNotShown(WaitsFor(inventedQuestion)),
        ),
        (
          () => Known(
            Shown(
              decimals: decimals.decimals,
              rounding: const Known(Rounding.rounded),
            ),
          ),
          const EntryNotShown(Because(NotJudgedReason.roundingNotDefined)),
        ),
      ]) {
        final t = SwRun(
          readings,
          cellTypes: withBody(
            shipped.theoretical,
            bodyWith(body, shown: shown),
          ),
        ).table();
        expect(entryAt(t, 1, shipped.theoretical), expected);
      }
    });

    test('a printed table of the model itself: each column its own body, a '
        'printed text shown as printed', () {
      final printed = LocalizedText({'en': 'Invented'});
      final linearity = shipped.bodyOf(shipped.linearity);
      final columns = [
        WorksheetColumn(
          id: shipped.air.id,
          label: shipped.air.label,
          own: shipped.bodyOf(shipped.air),
        ),
        WorksheetColumn(
          id: shipped.theoretical.id,
          label: shipped.theoretical.label,
          own: PartBody(
            filled: const Known(FilledBy.printed),
            content: Known(printed),
          ),
        ),
        WorksheetColumn(
          id: shipped.oxygen.id,
          label: shipped.oxygen.label,
          own: shipped.bodyOf(shipped.oxygen),
        ),
        WorksheetColumn(
          id: shipped.linearity.id,
          label: shipped.linearity.label,
          own: PartBody(
            filled: linearity.filled,
            holds: linearity.holds,
            shown: linearity.shown,
            // INVENTED: the reading in oxygen divided by the reading in air.
            formula: Known(
              Formula(dividend: shipped.oxygen.id, divisorPart: shipped.air.id),
            ),
          ),
        ),
      ];
      final t = SwRun(
        readings,
        model: withWorksheet(
          worksheetWith(definition: const Known(null), columns: columns),
        ),
      ).table();
      expect(t.notDone, isNull);
      expect(entryAt(t, 1, shipped.theoretical), EntryPrinted(Known(printed)));
      expect(
        shownAt(t, 1),
        (Q.read('44.4') / Q.read('10.4') * perCent).cutTo(oracleDecimals),
      );
      expect(t.shows, shipped.worksheet.shows);
    });
  });

  group('the table computes with the rule, never a second time', () {
    test('its computed entry is the exact fraction of computePart and the '
        'value of shownForLimits', () {
      final run = SwRun({1: ('10.4', '44.4')});
      final t = run.table();
      final e = entryAt(t, 1, shipped.linearity) as EntryComputed;
      final bodies = {for (final p in shipped.definition.parts) p.id: p.body};
      final typed = {
        for (final v in run.values)
          shipped.definition.parts
                  .singleWhere(
                    (p) =>
                        p.id ==
                        (v.valueKey == shipped.air.id
                            ? shipped.air.part!.valueOrNull
                            : shipped.oxygen.part!.valueOrNull),
                  )
                  .id:
              v,
      };
      final linearityPart = shipped.linearity.part!.valueOrNull!;
      final computed = computePart(linearityPart, bodies, typed) as Computed;
      expect(e.computed, computed);
      expect(
        shownForLimits(computed, bodies[linearityPart]!),
        ShownNumber(e.shown),
      );
    });

    test('an unknown worksheet is refused', () {
      final run = SwRun({1: ('10.4', '44.4')});
      expect(
        () => worksheetTable(
          run.input,
          'invented.W9',
          positions: [1],
          cells: run.cells,
        ),
        throwsArgumentError,
      );
    });
  });
}
