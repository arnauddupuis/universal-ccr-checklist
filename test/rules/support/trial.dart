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

// The invented files of the decision tables of docs/step-7/rules.md, section
// 3: the cell types file "F" and the model file "trial", and a builder of
// runs. TEST FIXTURES, INVENTED: every number, date and identifier here is
// made up for the tests. None is a limit, level, duration or rule of any
// rebreather, cell or checklist, and none may be copied into lib/, into a
// content sheet or into a shipped file.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/parse_result.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

/// An invented decimal.
ExactDecimal n(String text) => ExactDecimal.parse(text);

/// An invented date.
CalendarDate d(String text) =>
    (CalendarDate.parse(text) as Parsed<CalendarDate, CalendarDateError>).value;

/// An invented text.
Known<LocalizedText> txt(String en) => Known(LocalizedText({'en': en}));

/// An invented source of [kind].
List<SourceRef> src(SourceKind kind) => [SourceRef(kind, 'invented')];

/// An invented bound.
BoundLimit bound(
  WarningLevel level,
  LimitSide side,
  bool numberRaises,
  String number,
  FormatUnit unit, {
  List<SourceRef>? sources,
  Decided<Hardware>? hardware,
  String? printed,
}) => BoundLimit(
  level: Known(level),
  side: Known(side),
  numberRaises: Known(numberRaises),
  number: Known(n(number)),
  unit: Known(unit),
  hardware: hardware,
  printed: printed,
  sources: sources ?? src(SourceKind.requirements),
);

/// An invented tolerance.
ToleranceLimit tolerance(
  WarningLevel level,
  String centre,
  String distance,
  bool distanceRaises,
  FormatUnit unit, {
  List<SourceRef>? sources,
}) => ToleranceLimit(
  level: Known(level),
  centre: Known(n(centre)),
  distance: Known(n(distance)),
  distanceRaises: Known(distanceRaises),
  unit: Known(unit),
  sources: sources ?? src(SourceKind.requirements),
);

const _info = WarningLevel.info;
const _warning = WarningLevel.warning;
const _critical = WarningLevel.critical;
const _low = LimitSide.low;
const _high = LimitSide.high;
const _mV = FormatUnit.millivolts;

/// The invented cell types file "F" and model file "trial" of rules.md,
/// section 3, as fields that a row may change before [cellTypes] and
/// [model] build the files.
class Trial {
  // ------------------------------------------------------- the file F
  Map<String, CellKind> kinds = {
    'cell-types.CT21': CellKind.galvanic,
    'cell-types.CT22': CellKind.solidState,
  };

  /// The cell types whose kind a row leaves undecided, with the question.
  Map<String, String> openKinds = {};

  Map<String, CellLevel> levels = {
    for (final l in [
      level(
        'LV21',
        'CT21',
        Quantity.ageFromInstallation,
        bound(_critical, _high, true, '7', FormatUnit.months),
      ),
      level(
        'LV22',
        'CT21',
        Quantity.ageFromManufacture,
        bound(_critical, _high, true, '23', FormatUnit.months),
      ),
      level(
        'LV23',
        'CT21',
        Quantity.millivoltsInAir,
        bound(_info, _low, false, '41.3', _mV),
      ),
      level(
        'LV24',
        'CT21',
        Quantity.millivoltsInAir,
        bound(_warning, _low, false, '37.7', _mV),
      ),
      level(
        'LV25',
        'CT21',
        Quantity.millivoltsInAir,
        bound(_critical, _low, false, '33.1', _mV),
      ),
      level(
        'LV26',
        'CT21',
        Quantity.millivoltsInOxygen,
        bound(_warning, _low, true, '52.25', _mV),
      ),
      level(
        'LV27',
        'CT22',
        Quantity.ageFromInstallation,
        bound(_critical, _high, true, '3', FormatUnit.years),
      ),
      level(
        'LV28',
        'CT22',
        Quantity.ageFromManufacture,
        bound(_warning, _high, true, '29', FormatUnit.months),
      ),
      level(
        'LV29',
        null,
        Quantity.linearity,
        const PartLimit('cell-types.WP24'),
      ),
    ])
      l.id: l,
  };

  /// A level of F; [type] null means all cell types.
  static CellLevel level(String id, String? type, Quantity q, Limit limit) =>
      CellLevel(
        id: 'cell-types.$id',
        cellType: Known(type == null ? null : 'cell-types.$type'),
        quantity: q,
        limit: limit,
      );

  /// Replaces the level [id] (without its prefix) by [change] of it.
  void changeLevel(String id, CellLevel Function(CellLevel) change) {
    final key = 'cell-types.$id';
    levels[key] = change(levels[key]!);
  }

  /// Replaces the limit of the level [id].
  void levelLimit(String id, Limit limit) => changeLevel(
    id,
    (l) => CellLevel(
      id: l.id,
      cellType: l.cellType,
      quantity: l.quantity,
      limit: limit,
    ),
  );

  /// Replaces the cell type of the level [id].
  void levelType(String id, Decided<String?> type) => changeLevel(
    id,
    (l) => CellLevel(
      id: l.id,
      cellType: type,
      quantity: l.quantity,
      limit: l.limit,
    ),
  );

  Map<String, PartBody> parts = {
    'cell-types.WP21': PartBody(
      filled: const Known(FilledBy.diver),
      holds: const Known(
        Holds(
          type: Known(PartType.cellMillivoltsInAir),
          unit: Known(_mV),
          required: Known(true),
        ),
      ),
    ),
    'cell-types.WP22': PartBody(
      filled: const Known(FilledBy.application),
      holds: const Known(Holds(type: Known(PartType.number), unit: Known(_mV))),
      formula: Known(
        Formula(dividend: 'cell-types.WP21', divisorNumber: n('0.37')),
      ),
      shown: const Undecided('cell-types.Q22'),
    ),
    'cell-types.WP23': PartBody(
      filled: const Known(FilledBy.diver),
      holds: const Known(
        Holds(
          type: Known(PartType.cellMillivoltsInOxygen),
          unit: Known(_mV),
          required: Known(true),
        ),
      ),
    ),
    'cell-types.WP24': PartBody(
      filled: const Known(FilledBy.application),
      holds: const Known(
        Holds(type: Known(PartType.linearity), unit: Known(FormatUnit.percent)),
      ),
      formula: Known(
        Formula(dividend: 'cell-types.WP23', divisorPart: 'cell-types.WP22'),
      ),
      shown: const Known(
        Shown(decimals: Known(3), rounding: Known(Rounding.cut)),
      ),
      limits: [bound(_critical, _low, false, '61.5', FormatUnit.percent)],
    ),
  };

  /// Replaces the part [id] (without its prefix) by [change] of its body.
  void changePart(String id, PartBody Function(PartBody) change) {
    final key = 'cell-types.$id';
    parts[key] = change(parts[key]!);
  }

  Map<String, GeneralRule> generalRules = {
    for (final g in [
      rule(
        'GR21',
        NumberRuleValue(n('47'), FormatUnit.seconds),
        kind: DurationKind.maximum,
        defaultFor: StepRole.negativeCheck,
      ),
      rule(
        'GR22',
        NumberRuleValue(n('4'), FormatUnit.minutes),
        kind: DurationKind.minimum,
        defaultFor: StepRole.positiveCheck,
      ),
      rule('GR4', NumberRuleValue(n('2'), FormatUnit.months)),
      rule('GR5', const LevelRuleValue(_warning)),
      rule('GR6', NumberRuleValue(n('17'))),
      rule('GR7', const LevelRuleValue(_warning)),
      rule('GR8', const LevelRuleValue(_info)),
      rule('GR9', const LevelRuleValue(_warning)),
      rule('GR10', const LevelRuleValue(_info)),
      rule('GR11', const LevelRuleValue(_warning)),
      rule('GR12', const LevelRuleValue(_critical)),
      rule('GR13', const LevelRuleValue(_warning)),
    ])
      g.id: g,
  };

  /// A general rule of F.
  static GeneralRule rule(
    String id,
    RuleValue value, {
    DurationKind? kind,
    StepRole? defaultFor,
  }) => GeneralRule(
    id: 'cell-types.$id',
    what: 'an invented rule',
    value: Known(value),
    kind: kind == null ? null : Known(kind),
    defaultFor: defaultFor,
    sources: src(SourceKind.requirements),
  );

  /// Replaces the value of the general rule [id].
  void ruleValue(String id, Decided<RuleValue> value) {
    final g = generalRules['cell-types.$id']!;
    generalRules[g.id] = GeneralRule(
      id: g.id,
      what: g.what,
      value: value,
      kind: g.kind,
      defaultFor: g.defaultFor,
      sources: g.sources,
    );
  }

  /// Replaces the kind of the general rule [id].
  void ruleKind(String id, Decided<DurationKind> kind) {
    final g = generalRules['cell-types.$id']!;
    generalRules[g.id] = GeneralRule(
      id: g.id,
      what: g.what,
      value: g.value,
      kind: kind,
      defaultFor: g.defaultFor,
      sources: g.sources,
    );
  }

  /// The invented cell types file "F".
  CellTypesFile cellTypes() => CellTypesFile(
    defaultLanguage: 'en',
    version: 1,
    cellTypes: [
      for (final MapEntry(:key, :value) in kinds.entries)
        CellType(
          id: key,
          name: txt('Invented type'),
          kind: openKinds[key] == null
              ? Known(value)
              : Undecided(openKinds[key]!),
        ),
    ],
    levels: levels.values.toList(),
    definitions: [
      WorksheetDefinition(
        id: 'cell-types.WD21',
        what: 'an invented worksheet definition',
        parts: [
          for (final MapEntry(:key, :value) in parts.entries)
            WorksheetPart(id: key, body: value),
        ],
      ),
    ],
    generalRules: generalRules.values.toList(),
  );

  // ----------------------------------------------------- the model trial
  List<Limit> v1Limits = [
    bound(_warning, _low, false, '30.55', _mV, printed: '(30.55 to 52.6 mV)'),
    bound(_warning, _high, false, '52.6', _mV, printed: '(30.55 to 52.6 mV)'),
  ];
  List<Limit> v3Limits = [
    bound(
      _warning,
      _low,
      false,
      '6.35',
      FormatUnit.volts,
      sources: src(SourceKind.printed),
      printed: '(>6.35V)',
    ),
  ];
  List<Limit> v4Limits = [
    tolerance(
      _critical,
      '8.15',
      '0.45',
      false,
      FormatUnit.bar,
      sources: [...src(SourceKind.manual), ...src(SourceKind.requirements)],
    ),
  ];
  Decided<FormatUnit?> v6Unit = const Known(FormatUnit.bar);
  List<AnswerRule> r6Rules = [
    CompareRule(
      level: const Known(_warning),
      first: const Known('trial.V6'),
      side: const Known(_low),
      equalRaises: const Known(false),
      second: const Known('trial.V5'),
      sources: src(SourceKind.requirements),
    ),
  ];
  Decided<List<RowValue>>? r3Values;
  Decided<Hardware>? r3Hardware = const Known(AlwaysHardware());
  Decided<Hardware>? r5Hardware = const Known(AlwaysHardware());
  Decided<ValueType> v3Type = const Known(ValueType.battery);
  Decided<String?> w1Definition = const Known('cell-types.WD21');

  /// The columns of W1 and the part each shows.
  Map<String, Decided<String>> w1Columns = {
    'trial.C1': const Known('cell-types.WP21'),
    'trial.C2': const Known('cell-types.WP22'),
    'trial.C3': const Known('cell-types.WP23'),
    'trial.C4': const Known('cell-types.WP24'),
  };
  Decided<Tick> r7Tick = const Known(Tick.optional);
  List<Limit> r7LimitsWithoutValue = const [];
  List<StepDuration> r10Durations = [
    DefaultDuration(keepGoing: const Known(false)),
  ];
  List<StepDuration> r11Durations = [
    DefaultDuration(keepGoing: const Known(true)),
  ];
  List<AnswerRule> w2Rules = [
    ToleranceRule(
      level: const Known(_warning),
      first: const Known('trial.C6'),
      second: const Known('trial.C5'),
      distance: Known(n('1.5')),
      distanceRaises: const Known(false),
      unit: const Known(_mV),
      sources: src(SourceKind.printed),
    ),
  ];

  /// The rules of W1, a worksheet of the definition WD21 (none by
  /// default).
  List<AnswerRule> w1Rules = [];

  /// The limits of a column of W1 of its own, on the part it shows, by
  /// column (none by default; decision D47, rules.md, R14).
  Map<String, List<Limit>> w1ColumnLimits = {};

  /// What the column C5 of the printed table W2 holds.
  Decided<Holds> c5Holds = const Known(
    Holds(type: Known(PartType.number), unit: Known(_mV)),
  );

  /// Rows added after R11, for a row that needs one.
  List<ChecklistRow> extraRows = [];

  static RowValue value(
    String id,
    ValueType type,
    Decided<FormatUnit?> unit, {
    UnitBySetting? unitBySetting,
    bool required = true,
    bool perCell = false,
    String? battery,
    List<Limit> limits = const [],
  }) => RowValue(
    id: 'trial.$id',
    type: Known(type),
    battery: battery,
    unit: unit,
    unitBySetting: unitBySetting,
    required: Known(required),
    perCell: perCell,
    label: const Known(null),
    limits: limits,
  );

  static ChecklistRow row(
    String id, {
    Decided<Tick> tick = const Known(Tick.mandatory),
    List<RowValue>? values,
    Decided<List<RowValue>>? decidedValues,
    List<AnswerRule> rules = const [],
    List<Fill> fills = const [],
    List<StepRole> roles = const [],
    List<StepDuration> durations = const [],
    Decided<Hardware>? hardware = const Known(AlwaysHardware()),
    List<Limit> limitsWithoutValue = const [],
  }) => ChecklistRow(
    id: 'trial.$id',
    kind: const Known(RowKind.step),
    text: [txt('Invented step')],
    tick: tick,
    roles: [for (final r in roles) Known(r)],
    values: decidedValues ?? (values == null ? null : Known(values)),
    rules: rules,
    fills: fills,
    durations: durations,
    hardware: hardware,
    limitsWithoutValue: limitsWithoutValue,
  );

  List<ChecklistRow> rows() => [
    row(
      'R1',
      values: [
        value(
          'V1',
          ValueType.cellMillivoltsInAir,
          const Known(_mV),
          perCell: true,
          limits: v1Limits,
        ),
      ],
    ),
    row(
      'R2',
      values: [
        value(
          'V2',
          ValueType.cellMillivoltsInOxygen,
          const Known(_mV),
          perCell: true,
        ),
      ],
    ),
    row(
      'R3',
      hardware: r3Hardware,
      decidedValues:
          r3Values ??
          Known([
            RowValue(
              id: 'trial.V3',
              type: v3Type,
              battery: 'trial.B1',
              unit: const Known(FormatUnit.volts),
              required: const Known(false),
              label: const Known(null),
              limits: v3Limits,
            ),
          ]),
    ),
    row(
      'R4',
      values: [
        value(
          'V4',
          ValueType.number,
          const Known(FormatUnit.bar),
          limits: v4Limits,
        ),
      ],
    ),
    row(
      'R5',
      hardware: r5Hardware,
      values: [value('V5', ValueType.number, const Known(FormatUnit.bar))],
    ),
    row('R6', values: [value('V6', ValueType.number, v6Unit)], rules: r6Rules),
    row('R7', tick: r7Tick, limitsWithoutValue: r7LimitsWithoutValue),
    row(
      'R8',
      fills: [
        Fill(worksheet: 'trial.W1', columns: ['trial.C1']),
      ],
    ),
    row(
      'R9',
      fills: [
        Fill(worksheet: 'trial.W1', columns: ['trial.C3']),
        Fill(worksheet: 'trial.W2', columns: ['trial.C5', 'trial.C6']),
      ],
    ),
    row('R10', roles: const [StepRole.negativeCheck], durations: r10Durations),
    row('R11', roles: const [StepRole.positiveCheck], durations: r11Durations),
    ...extraRows,
  ];

  /// The row [id] (without its prefix) of the list.
  ChecklistRow rowById(String id) =>
      rows().firstWhere((r) => r.id == 'trial.$id');

  static WorksheetColumn _diverColumn(
    String id, {
    Decided<Holds> holds = const Known(
      Holds(type: Known(PartType.number), unit: Known(_mV)),
    ),
  }) => WorksheetColumn(
    id: 'trial.$id',
    label: const Known(null),
    own: PartBody(filled: const Known(FilledBy.diver), holds: holds),
  );

  /// The invented model file "trial".
  ModelFile model() => ModelFile(
    defaultLanguage: 'en',
    model: ModelHead(
      id: 'trial',
      name: txt('Invented rebreather'),
      cellsAllowed: const Known([2, 4]),
      cellsByDefault: const Known(2),
      options: [NamedThing(id: 'trial.O1', name: txt('Invented option'))],
      batteries: [NamedThing(id: 'trial.B1', name: txt('Invented battery'))],
    ),
    sources: const [],
    worksheets: [
      Worksheet(
        id: 'trial.W1',
        title: const Known(null),
        definition: w1Definition,
        columns: [
          for (final MapEntry(:key, :value) in w1Columns.entries)
            WorksheetColumn(
              id: key,
              label: const Known(null),
              part: value,
              limits: w1ColumnLimits[key] ?? const [],
            ),
        ],
        rules: w1Rules,
      ),
      Worksheet(
        id: 'trial.W2',
        title: const Known(null),
        definition: const Known(null),
        columns: [
          _diverColumn('C5', holds: c5Holds),
          _diverColumn('C6'),
        ],
        rules: w2Rules,
      ),
    ],
    lists: [list(), otherList()],
  );

  ChecklistList list() => ChecklistList(
    id: 'trial.L1',
    title: txt('Invented checklist'),
    kind: const Known(ListKind.checklist),
    version: 1,
    madeFrom: const [],
    headers: const [],
    sections: [Section(id: 'trial.S1', title: const Known(null), rows: rows())],
  );

  /// A second list, whose value V9 is in no run of the first.
  ChecklistList otherList() => ChecklistList(
    id: 'trial.L2',
    title: txt('Invented other checklist'),
    kind: const Known(ListKind.checklist),
    version: 1,
    madeFrom: const [],
    headers: const [],
    sections: [
      Section(
        id: 'trial.S2',
        title: const Known(null),
        rows: [
          row(
            'R20',
            values: [
              value('V9', ValueType.number, const Known(FormatUnit.bar)),
            ],
          ),
        ],
      ),
    ],
  );
}

/// A run of the list of "trial", built by a row of a table.
class Run {
  CalendarDate date = d('2024-06-15');
  Set<String> options = {};

  /// The cells of the unit: by default cell 1 of type CT21 at position 1,
  /// cell 2 of type CT22 at position 2, installed 2024-06-01, manufactured
  /// 2024-05-10.
  Map<int, RunCell> cells = {1: cell(1, 1), 2: cell(2, 2)};

  /// The type that a value about a cell froze, by cell.
  Map<int, String> typeOfCell = {1: 'cell-types.CT21', 2: 'cell-types.CT22'};

  final Map<String, RunAnswer> _answers = {};
  final List<RunValue> values = [];

  static RunCell cell(
    int id,
    int position, {
    String? installed = '2024-06-01',
    MonthDate? manufacture = const MonthDate(2024, 5, 10),
  }) => RunCell(
    cellId: id,
    position: position,
    installationDate: installed == null ? null : d(installed),
    manufacture: manufacture,
  );

  /// Changes the dates of cell [id].
  void dates(
    int id, {
    String? installed,
    MonthDate? manufacture,
    bool noInstallation = false,
    bool noManufacture = false,
  }) {
    final c = cells[id]!;
    cells[id] = RunCell(
      cellId: id,
      position: c.position,
      installationDate: noInstallation
          ? null
          : (installed == null ? c.installationDate : d(installed)),
      manufacture: noManufacture ? null : (manufacture ?? c.manufacture),
    );
  }

  int _answerId(String row) =>
      _answers[row]?.answerId ?? int.parse(row.substring(1)) * 10;

  /// The answer of [row] (without its prefix).
  void answer(String row, AnswerState state, {Duration? held}) {
    _answers[row] = RunAnswer(
      answerId: _answerId(row),
      stepKey: 'trial.$row',
      state: state,
      held: held,
    );
  }

  /// A value [key] written at [row] (both without their prefix), with
  /// [number] (null: missing), about [cell], the battery, or nothing.
  void value(
    String row,
    String key,
    String? number, {
    int? cell,
    bool battery = false,
    String? typeKey,
  }) {
    _answers.putIfAbsent(
      row,
      () => RunAnswer(
        answerId: _answerId(row),
        stepKey: 'trial.$row',
        state: AnswerState.notAnswered,
      ),
    );
    values.add(
      RunValue(
        valueId: values.length + 1,
        answerId: _answerId(row),
        stepKey: 'trial.$row',
        valueKey: 'trial.$key',
        subject: cell != null
            ? AboutCell(cell)
            : (battery ? const AboutBattery('trial.B1') : const AboutNothing()),
        number: number == null ? null : n(number),
        cellTypeKey: cell == null ? null : (typeKey ?? typeOfCell[cell]),
      ),
    );
  }

  RunJudgementInput input(Trial t) => RunJudgementInput(
    list: t.list(),
    model: t.model(),
    cellTypes: t.cellTypes(),
    date: date,
    hardwareOptions: options,
    answers: _answers.values.toList(),
    values: values,
    cells: cells,
  );
}

/// One row of a decision table of rules.md: its number, its requirement
/// (an identifier, or "M4", "MC", "none"), the sentence it quotes, the
/// changes it makes to the invented files and run, and its whole expected
/// result: the warnings, then the entries not judged, each as [summary]
/// writes it.
class RuleRow {
  const RuleRow(
    this.id,
    this.requirement,
    this.sentence,
    this.setup,
    this.expected, {
    this.check,
    this.line,
  });

  final String id;
  final String requirement;
  final String sentence;
  final void Function(Trial t, Run r) setup;
  final List<String> expected;
  final void Function(RunJudgement j, Trial t, Run r)? check;

  /// The row of the decision table of docs/step-7/rules.md, copied word for
  /// word: test/rules/table_sync_test.dart fails when the document says
  /// anything else of this row.
  final String? line;
}

/// A row of a decision table as it ran: its number, its requirement, its
/// copy of the row of the document, and the result it expects, each entry
/// as [summarise] writes it (or as the test of a duration writes it).
class RanRow {
  const RanRow(this.id, this.requirement, this.line, this.expected);

  final String id;
  final String requirement;
  final String? line;
  final List<String> expected;
}

/// The rows of the decision tables that ran in this isolate, in the order
/// they ran: test/rules/table_sync_test.dart runs every table and compares
/// them with the document.
final List<RanRow> ranRows = [];

String _short(String key) => key.startsWith('trial.') ? key.substring(6) : key;

String _place(RunPlace p) => [
  '@${_short(p.stepKey ?? '-')}',
  if (p.valueKey != null) '.${_short(p.valueKey!)}',
  if (p.cellId != null) ' c${p.cellId}',
  if (p.batteryName != null) ' ${_short(p.batteryName!)}',
].join();

/// "level/cause/key @row.value cN" for a warning.
String summary(JudgedWarning w) =>
    '${w.level.wire}/${w.cause.wire}/${w.limit.key} ${_place(w.place)}';

/// "nj key/question-or-reason[ raise] @row.value cN" for an entry not
/// judged.
String summaryNotJudged(NotJudged j) =>
    'nj ${j.what ?? '-'}/${j.question ?? j.reason!.name}'
    '${j.wouldRaise ? ' raise' : ''} ${_place(j.place)}';

/// The whole result, summarised.
List<String> summarise(RunJudgement j) => [
  ...j.warnings.map(summary),
  ...j.notJudged.map(summaryNotJudged),
];

/// The title of the test of [row]: its number, its requirement when it is
/// one of milestone M3, and the sentence it quotes.
String rowTitle(RuleRow row) {
  final named = switch (row.requirement) {
    'M4' || 'MC' || 'none' => '',
    final id => ' $id',
  };
  return '${row.id}$named ${row.sentence}';
}

/// The body of the test of [row]: the sentence is quoted word for word, and
/// judgeRun gives the whole expected result, the same twice.
void runRow(RuleRow row) {
  ranRows.add(RanRow(row.id, row.requirement, row.line, row.expected));
  expectQuoted(row.sentence);
  final t = Trial();
  final r = Run();
  row.setup(t, r);
  final judgement = judgeRun(r.input(t));
  expect(summarise(judgement), row.expected);
  row.check?.call(judgement, t, r);
  expect(judgeRun(r.input(t)), judgement, reason: 'the same twice');
}

final List<String> _requirements = File('REQUIREMENTS.md').readAsLinesSync();

/// Fails unless [sentence], written `L<n>: "<quote>"`, quotes line n of
/// REQUIREMENTS.md word for word.
void expectQuoted(String sentence) {
  final m = RegExp(r'^L(\d+): "(.*)"$').firstMatch(sentence);
  expect(m, isNotNull, reason: 'not a quote of a line: $sentence');
  final line = int.parse(m!.group(1)!);
  expect(line, inInclusiveRange(1, _requirements.length));
  expect(
    _requirements[line - 1],
    contains(m.group(2)!),
    reason: 'REQUIREMENTS.md line $line does not hold the quote',
  );
}
