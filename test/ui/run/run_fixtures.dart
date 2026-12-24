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

// Test fixtures of the run screen (task S of the trip build).
//
// [sidewinderShapedView] is an INVENTED view of a run that has every row
// kind of the Sidewinder list (docs/step-7/views/sidewinder.view.md) built
// from the view types, as the runs repository gives them: the header rows,
// the steps with a tick only, with a placeholder, with the ages of the
// cells, with a worksheet, with a value, a text, a battery, a duration in
// hours and minutes, a weight whose unit is not decided, the timed steps,
// the notes and the child notes, the reminders. Its texts, keys, numbers,
// questions, cells and judgements are INVENTED (the keys and the texts say
// "fixture"): no limit, level, duration or sentence of a sheet is typed
// here. A test that needs a value of a sheet reads it from the shipped file
// ([shippedSidewinderView]).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/screen_awake/screen_awake.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart' show LimitForm;
import 'package:universal_ccr_checklist/rules/timer_model.dart' show rowTimerOf;
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/run/run_places.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/app_fixtures.dart' show RecordingLog;
import '../../support/fake_runs_repository.dart';
import '../../timers/support/timer_fixtures.dart';

/// TEST FIXTURE: the number of the run of the tests.
const int fixtureRunId = 41;

/// TEST FIXTURE, INVENTED: the instant of the clock of the tests.
DateTime fixtureNow() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE, INVENTED: a text of the list.
Known<LocalizedText> fixtureText(String english) =>
    Known(LocalizedText.english(english));

/// TEST FIXTURE: a warning of [level] about [stepKey], raised by [cause],
/// by an INVENTED limit (its key says "fixture"; its number, when given, is
/// INVENTED).
JudgedWarning fixtureWarning(
  WarningLevel level, {
  String stepKey = 'fixture.R8',
  WarningCause cause = WarningCause.failedStep,
  LimitSide? side,
  ExactDecimal? number,
  bool? numberRaises,
  FormatUnit? unit,
}) => JudgedWarning(
  level: level,
  cause: cause,
  place: RunPlace(stepKey: stepKey),
  limit: AppliedLimitSpec(
    key: 'fixture.limit',
    form: number == null ? LimitForm.none : LimitForm.bound,
    side: side,
    number: number,
    numberRaises: numberRaises,
    unit: unit,
  ),
);

/// TEST FIXTURE: the head of the run [fixtureRunId].
RunHead fixtureHead({
  RunState state = RunState.inProgress,
  CalendarDate? date,
  ClockTime? time,
}) => RunHead(
  runId: fixtureRunId,
  unitId: 3,
  unitName: 'Fixture unit',
  state: state,
  date: date ?? CalendarDate(2026, 12, 6),
  time: time ?? ClockTime(8, 15),
  listTitle: fixtureText('Fixture list'),
  listLanguage: 'en',
  lastChangedAt: DateTime.utc(2026, 12, 6, 8, 20),
);

/// TEST FIXTURE: a number spec in [unit], required as [required].
RunNumberSpec fixtureSpec(
  RunUnit unit, {
  Decided<bool> required = const Known(true),
  int? maxDecimals,
}) => RunNumberSpec(unit: unit, required: required, maxDecimals: maxDecimals);

/// TEST FIXTURE: the slot of the INVENTED cell at [position] of the value
/// [valueKey] of the row [stepKey].
RunValueSlot fixtureCellSlot(
  String stepKey,
  String valueKey,
  int position, {
  RunEntry entry = const RunEntryEmpty(),
  bool blocksCompletion = false,
  List<RunJudgementView> judgements = const [],
}) => RunValueSlot(
  position: RunCellAtPosition(position, cellId: 100 + position),
  target: RunValueTarget(
    stepKey: stepKey,
    valueKey: valueKey,
    subject: AboutCell(100 + position),
  ),
  entry: entry,
  blocksCompletion: blocksCompletion,
  judgements: judgements,
);

/// TEST FIXTURE: the slot of a value about nothing.
RunValueSlot fixtureSlot(
  String stepKey,
  String valueKey, {
  RunEntry entry = const RunEntryEmpty(),
  bool blocksCompletion = false,
  List<RunJudgementView> judgements = const [],
  ValueSubject subject = const AboutNothing(),
}) => RunValueSlot(
  position: null,
  target: RunValueTarget(
    stepKey: stepKey,
    valueKey: valueKey,
    subject: subject,
  ),
  entry: entry,
  blocksCompletion: blocksCompletion,
  judgements: judgements,
);

/// TEST FIXTURE: a step of the list.
RunRowView fixtureStep(
  String key,
  int number,
  String text, {
  Tick tick = Tick.mandatory,
  Decided<Tick>? decidedTick,
  AnswerState state = AnswerState.notAnswered,
  List<RunValueView> values = const [],
  RunTimedView? timed,
  List<RunWorksheetView> worksheets = const [],
  List<String> printedDurations = const [],
  List<RunJudgementView> judgements = const [],
}) => RunRowView(
  key: key,
  kind: const Known(RowKind.step),
  number: number,
  text: [fixtureText(text)],
  step: RunStepView(tick: decidedTick ?? Known(tick), state: state),
  values: values,
  timed: timed,
  worksheets: worksheets,
  printedDurations: printedDurations,
  judgements: judgements,
);

/// TEST FIXTURE: a row of [kind] with no tick.
RunRowView fixturePlain(
  String key,
  RowKind kind,
  String text, {
  int? number,
  String? parentKey,
}) => RunRowView(
  key: key,
  kind: Known(kind),
  number: number,
  parentKey: parentKey,
  text: [fixtureText(text)],
);

/// TEST FIXTURE: an INVENTED worksheet as the row [stepKey] sees it: the
/// typed column [typedHere] and the computed column [computedHere] are the
/// ones the row fills; [typedThere] and [computedThere] are filled at
/// another row. Three cells.
RunWorksheetView fixtureWorksheet({
  required String stepKey,
  required bool firstHalf,
  List<RunEntry> typed = const [],
  List<Computation> computed = const [],
  List<List<RunJudgementView>> judgements = const [],
}) {
  RunWorksheetColumn column(String id, String label, bool diver, bool here) =>
      RunWorksheetColumn(
        columnId: id,
        label: fixtureText(label),
        spec: fixtureSpec(const RunUnitOfFile(FormatUnit.millivolts)),
        filledByDiver: diver,
        filledHere: here,
      );
  return RunWorksheetView(
    worksheetId: 'fixture.W1',
    title: fixtureText('Fixture worksheet'),
    columns: [
      column('fixture.C1', 'Fixture typed one', true, firstHalf),
      column('fixture.C2', 'Fixture computed one', false, firstHalf),
      column('fixture.C3', 'Fixture typed two', true, !firstHalf),
      column('fixture.C4', 'Fixture computed two', false, !firstHalf),
    ],
    lines: [
      for (var p = 1; p <= 3; p++)
        RunWorksheetLine(
          position: RunCellAtPosition(p, cellId: 100 + p),
          cells: [
            RunWorksheetTyped(
              fixtureCellSlot(
                firstHalf ? stepKey : 'fixture.R11',
                'fixture.C1',
                p,
                entry: firstHalf && typed.length >= p
                    ? typed[p - 1]
                    : const RunEntryEmpty(),
                judgements: firstHalf && judgements.length >= p
                    ? judgements[p - 1]
                    : const [],
              ),
              atThisRow: firstHalf,
            ),
            RunWorksheetComputed(
              firstHalf && computed.length >= p
                  ? computed[p - 1]
                  : const ComputationMissing(),
            ),
            RunWorksheetTyped(
              fixtureCellSlot(
                firstHalf ? 'fixture.R42' : stepKey,
                'fixture.C3',
                p,
                entry: !firstHalf && typed.length >= p
                    ? typed[p - 1]
                    : const RunEntryEmpty(),
                judgements: !firstHalf && judgements.length >= p
                    ? judgements[p - 1]
                    : const [],
              ),
              atThisRow: !firstHalf,
            ),
            RunWorksheetComputed(
              !firstHalf && computed.length >= p
                  ? computed[p - 1]
                  : const ComputationMissing(),
            ),
          ],
        ),
    ],
    shows: [
      RunAppText(
        id: 'fixture.TX1',
        text: fixtureText('Fixture text of the worksheet'),
      ),
    ],
  );
}

/// TEST FIXTURE, INVENTED: the timer of a row whose duration its sheet has
/// not decided.
RunTimedView fixtureTimerNotDecided({TimerRecord? record}) => RunTimedView(
  timer: const TimerNotDecided(WaitsFor('fixture.Q7')),
  record: record ?? TimerRecord.none,
);

/// TEST FIXTURE: an INVENTED view of a run with every row kind of the
/// Sidewinder list (see the head of this file). [states] gives the state of
/// a step by its key; [entries] the entry of a value by its key; [extra]
/// adds rows at the end of the section; [depthUnit] replaces the unit of the
/// depth of the header (by the Metric or Imperial setting, [system]).
RunView sidewinderShapedView({
  RunState state = RunState.inProgress,
  Map<String, AnswerState> states = const {},
  Map<String, RunEntry> entries = const {},
  Map<String, bool> blocks = const {},
  Map<String, List<RunJudgementView>> judged = const {},
  RunSystem system = RunSystem.metric,
  RunUnit? depthUnit,
  List<RunJudgementView> unplaced = const [],
  List<RunRowView> extra = const [],
  RunTimedView? r35Timer,
  String? notes,
  String? diverName = 'Fixture diver',
}) {
  AnswerState s(String key) => states[key] ?? AnswerState.notAnswered;
  RunEntry e(String key) => entries[key] ?? const RunEntryEmpty();
  bool b(String key) => blocks[key] ?? false;
  List<RunJudgementView> j(String key) => judged[key] ?? const [];
  RunValueView number(
    String step,
    String key,
    RunUnit unit, {
    Decided<bool> required = const Known(true),
    String? label,
    ValueSubject subject = const AboutNothing(),
  }) => RunValueView(
    valueKey: key,
    type: Known(subject is AboutBattery ? ValueType.battery : ValueType.number),
    spec: fixtureSpec(unit, required: required),
    label: label == null ? null : Known(LocalizedText.english(label)),
    slots: [
      fixtureSlot(
        step,
        key,
        entry: e(key),
        blocksCompletion: b(key),
        judgements: j(key),
        subject: subject,
      ),
    ],
  );
  RunValueView text(
    String step,
    String key, {
    Decided<bool> required = const Known(true),
    String? label,
  }) => RunValueView(
    valueKey: key,
    type: const Known(ValueType.text),
    spec: fixtureSpec(const RunNoUnit(), required: required),
    label: label == null ? null : Known(LocalizedText.english(label)),
    slots: [
      fixtureSlot(
        step,
        key,
        entry: e(key),
        blocksCompletion: b(key),
        judgements: j(key),
      ),
    ],
  );
  final head = fixtureHead(state: state);
  return RunView(
    head: head,
    diverName: diverName,
    location: null,
    buddy: null,
    notes: notes,
    unitCellCount: 3,
    appTextsLanguage: 'en',
    unplaced: unplaced,
    headers: [
      RunRowView(
        key: 'fixture.H1',
        kind: const Known(RowKind.header),
        field: HeaderField.diver,
        text: [fixtureText('Fixture diver:')],
      ),
      RunRowView(
        key: 'fixture.H2',
        kind: const Known(RowKind.header),
        field: HeaderField.date,
        text: [fixtureText('Fixture date:')],
      ),
      RunRowView(
        key: 'fixture.H3',
        kind: const Known(RowKind.header),
        field: HeaderField.location,
        text: [fixtureText('Fixture location:')],
      ),
      RunRowView(
        key: 'fixture.H4',
        kind: const Known(RowKind.header),
        field: HeaderField.other,
        text: [fixtureText('Fixture depth:')],
        values: [
          number(
            'fixture.H4',
            'fixture.V1',
            depthUnit ?? RunUnitBySetting(UnitBySetting.depth, system),
            required: const Known(false),
          ),
        ],
      ),
      RunRowView(
        key: 'fixture.H7',
        kind: const Known(RowKind.header),
        field: HeaderField.buddy,
        text: [fixtureText('Fixture buddy:')],
      ),
    ],
    sections: [
      RunSectionView(
        id: 'fixture.S1',
        title: const Known(null),
        rows: [
          fixtureStep(
            'fixture.R8',
            1,
            'Fixture step with a tick only',
            state: s('fixture.R8'),
            judgements: j('fixture.R8'),
          ),
          fixtureStep(
            'fixture.R9',
            2,
            'Fixture step at the depth of {fixture.V1}',
            state: s('fixture.R9'),
          ),
          fixtureStep(
            'fixture.R10',
            3,
            'Fixture step of the ages',
            state: s('fixture.R10'),
            values: [
              RunValueView(
                valueKey: 'fixture.V5',
                type: const Known(ValueType.cellAgeFromInstallation),
                spec: fixtureSpec(
                  const RunUnitOfFile(FormatUnit.months),
                  required: const Known(false),
                ),
                slots: [
                  for (var p = 1; p <= 3; p++)
                    RunValueSlot(
                      position: RunCellAtPosition(p, cellId: 100 + p),
                      entry: RunEntryCellAge(
                        installationDate: CalendarDate(2026, p, 1),
                        age: CalendarCount(BigInt.from(12 - p), years: false),
                        judged: CellAgeJudged(
                          warnings: [
                            if (p == 1)
                              ShownWarning(
                                fixtureWarning(
                                  WarningLevel.info,
                                  stepKey: 'fixture.R10',
                                  cause:
                                      WarningCause.cellInstallationDateMissing,
                                ),
                              ),
                          ],
                        ),
                        dates: const CellDatesNotRead(),
                      ),
                    ),
                ],
              ),
            ],
          ),
          fixtureStep(
            'fixture.R11',
            4,
            'Fixture step that fills the first half of the worksheet',
            state: s('fixture.R11'),
            worksheets: [
              fixtureWorksheet(
                stepKey: 'fixture.R11',
                firstHalf: true,
                typed: [for (var p = 1; p <= 3; p++) e('fixture.C1.$p')],
                computed: [
                  for (var p = 1; p <= 3; p++)
                    e('fixture.C1.$p') is RunEntryNumber
                        ? const ComputationNotDone(WaitsFor('fixture.Q3'))
                        : const ComputationMissing(),
                ],
                judgements: [for (var p = 1; p <= 3; p++) j('fixture.C1.$p')],
              ),
            ],
          ),
          fixturePlain(
            'fixture.R50',
            RowKind.note,
            'Fixture child note of the first half',
            parentKey: 'fixture.R11',
          ),
          fixtureStep(
            'fixture.R13',
            5,
            'Fixture step with a percent: {fixture.V8}%',
            state: s('fixture.R13'),
            values: [
              number(
                'fixture.R13',
                'fixture.V8',
                const RunUnitOfFile(FormatUnit.percent),
              ),
            ],
          ),
          fixtureStep(
            'fixture.R14',
            6,
            'Fixture step with a text: {fixture.V9}',
            state: s('fixture.R14'),
            values: [text('fixture.R14', 'fixture.V9')],
          ),
          fixtureStep(
            'fixture.R15',
            7,
            'Fixture optional step with a text',
            tick: Tick.optional,
            state: s('fixture.R15'),
            values: [
              text('fixture.R15', 'fixture.V20', label: 'Fixture label'),
            ],
          ),
          fixtureStep(
            'fixture.R18',
            8,
            'Fixture step with optional hours: {fixture.V12}',
            state: s('fixture.R18'),
            values: [
              number(
                'fixture.R18',
                'fixture.V12',
                const RunUnitOfFile(FormatUnit.hours),
                required: const Known(false),
              ),
            ],
          ),
          fixtureStep(
            'fixture.R20',
            9,
            'Fixture step with a battery',
            state: s('fixture.R20'),
            values: [
              number(
                'fixture.R20',
                'fixture.V14',
                const RunUnitOfFile(FormatUnit.volts),
                required: const Known(false),
                subject: const AboutBattery('fixture.B1'),
              ),
            ],
          ),
          fixtureStep(
            'fixture.R22',
            10,
            'Fixture optional step in hours and minutes: {fixture.V15}',
            tick: Tick.optional,
            state: s('fixture.R22'),
            values: [
              RunValueView(
                valueKey: 'fixture.V15',
                type: const Known(ValueType.hoursAndMinutes),
                spec: fixtureSpec(
                  const RunNoUnit(),
                  required: const Known(false),
                ),
                slots: [
                  fixtureSlot(
                    'fixture.R22',
                    'fixture.V15',
                    entry: e('fixture.V15'),
                    blocksCompletion: b('fixture.V15'),
                    judgements: j('fixture.V15'),
                  ),
                ],
              ),
            ],
          ),
          fixtureStep(
            'fixture.R24',
            11,
            'Fixture step with a weight: {fixture.V17}',
            state: s('fixture.R24'),
            values: [
              number(
                'fixture.R24',
                'fixture.V17',
                const RunUnitNotDecided(WaitsFor('fixture.Q9')),
              ),
            ],
          ),
          fixturePlain('fixture.R32', RowKind.note, 'Fixture note'),
          fixtureStep(
            'fixture.R35',
            12,
            'Fixture timed step',
            state: s('fixture.R35'),
            timed: r35Timer ?? fixtureTimerNotDecided(),
          ),
          fixturePlain(
            'fixture.R36',
            RowKind.note,
            'Fixture child note of the timed step',
            parentKey: 'fixture.R35',
          ),
          fixtureStep(
            'fixture.R42',
            13,
            'Fixture step that fills the second half of the worksheet',
            state: s('fixture.R42'),
            worksheets: [
              fixtureWorksheet(
                stepKey: 'fixture.R42',
                firstHalf: false,
                typed: [for (var p = 1; p <= 3; p++) e('fixture.C3.$p')],
                computed: [
                  for (var p = 1; p <= 3; p++)
                    switch (e('fixture.C3.$p')) {
                      RunEntryNumber(:final number) => ShownNumber(number),
                      _ => const ComputationMissing(),
                    },
                ],
                judgements: [for (var p = 1; p <= 3; p++) j('fixture.C3.$p')],
              ),
            ],
          ),
          fixtureStep(
            'fixture.R46',
            14,
            'Fixture optional timed step',
            tick: Tick.optional,
            state: s('fixture.R46'),
            printedDurations: const ['fixture printed duration'],
            timed: RunTimedView(
              timer: const TimerNotSupported(TimerUnsupported.tooLong),
              record: TimerRecord.none,
            ),
          ),
          fixturePlain(
            'fixture.R47',
            RowKind.reminder,
            'Fixture reminder',
            number: 15,
          ),
          fixturePlain('fixture.R49', RowKind.note, 'Fixture last note'),
          ...extra,
        ],
      ),
    ],
  );
}

/// TEST FIXTURE: the fake repository holding [view] as the run
/// [fixtureRunId].
FakeRunsRepository fakeRunsWith(RunView view) =>
    FakeRunsRepository()..runs[fixtureRunId] = RunOpened(view);

/// Pumps the screen of the run [fixtureRunId] over [runs], in [theme], with
/// the application in [locale] and the phone in [phone]; waits until the
/// first read is shown.
Future<void> pumpRunScreen(
  WidgetTester tester,
  FakeRunsRepository runs, {
  ScreenAwake? awake,
  RunPlaces? places,
  String? focusStepKey,
  ThemeData? theme,
  Locale locale = const Locale('en'),
  Locale? phone,
  AppLog? log,
  RunRowParts parts = const PlainRunRowParts(),
  NavigatorObserver? observer,
}) async {
  if (phone != null) {
    tester.platformDispatcher.localesTestValue = [phone];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppLog>.value(value: log ?? RecordingLog()),
        ChangeNotifierProvider<AppDay>(
          create: (_) => AppDay(now: fixtureNow)..start(),
        ),
      ],
      child: MaterialApp(
        theme: theme ?? AppThemes.light,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: applicationLocalizationsDelegates,
        navigatorObservers: [?observer],
        home: RunScreen(
          runId: fixtureRunId,
          runs: () async => runs,
          focusStepKey: focusStepKey,
          awake: awake ?? FakeScreenAwake(),
          places: places ?? MemoryRunPlaces(),
          parts: parts,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Gives the screen the run [view], as the database announces a write.
Future<void> showRead(
  WidgetTester tester,
  FakeRunsRepository runs,
  RunView view,
) async {
  runs.runs[fixtureRunId] = RunOpened(view);
  runs.emit(DataChange(const {DataArea.runContent}));
  await tester.pumpAndSettle();
}

/// The view of the REAL shipped Sidewinder list as the run screen gets it,
/// built here from the generated file decoded as shipped, WITHOUT the runs
/// repository (task R builds the real view; wave 3 joins them): every row
/// of the list with its kind, its texts, its tick, its values (their type,
/// unit, requirement and label; three INVENTED cells for a value per cell;
/// nothing typed), its timer as the timer model builds it, nothing judged.
/// What it does NOT build: the worksheets of the rows that fill one, and
/// the application texts shown with a row (both need the cell types and
/// the application texts mapped as the repository maps them).
///
/// [state] closes the run (task K2 of the trip build adds it; by default
/// the run is in progress, as before).
RunView shippedSidewinderView({RunState state = RunState.inProgress}) {
  final model = shippedSidewinder();
  final cellTypes = shippedCellTypes();
  final list = model.lists.firstWhere(
    (l) => l.kind == const Known(ListKind.checklist),
  );
  var number = 0;
  RunUnit unitOf(RowValue value) {
    final bySetting = value.unitBySetting;
    if (bySetting != null) return RunUnitBySetting(bySetting, RunSystem.metric);
    return switch (value.unit) {
      Known(value: final FormatUnit unit) => RunUnitOfFile(unit),
      Known() => const RunNoUnit(),
      Undecided(:final question) => RunUnitNotDecided(WaitsFor(question)),
    };
  }

  RunValueView valueOf(ChecklistRow row, RowValue value) {
    final spec = RunNumberSpec(
      unit: unitOf(value),
      required: value.required,
      maxDecimals: value.maxDecimals,
    );
    final age = value.type == const Known(ValueType.cellAgeFromInstallation);
    return RunValueView(
      valueKey: value.id,
      type: value.type,
      spec: spec,
      label: value.label,
      options: value.options,
      slots: value.perCell
          ? [
              for (var p = 1; p <= 3; p++)
                RunValueSlot(
                  position: RunCellAtPosition(p, cellId: 100 + p),
                  target: age
                      ? null
                      : RunValueTarget(
                          stepKey: row.id,
                          valueKey: value.id,
                          subject: AboutCell(100 + p),
                        ),
                  entry: age
                      ? const RunEntryCellAge(
                          installationDate: null,
                          age: null,
                          dates: CellDatesNotRead(),
                        )
                      : const RunEntryEmpty(),
                ),
            ]
          : [
              RunValueSlot(
                position: null,
                target: RunValueTarget(
                  stepKey: row.id,
                  valueKey: value.id,
                  subject: value.battery == null
                      ? const AboutNothing()
                      : AboutBattery(value.battery!),
                ),
                entry: const RunEntryEmpty(),
              ),
            ],
    );
  }

  RunRowView rowView(ChecklistRow row) {
    final kind = row.kind.valueOrNull;
    final counted = kind == RowKind.step || kind == RowKind.reminder;
    if (counted) number++;
    final timer = rowTimerOf(row, cellTypes);
    final tick = row.tick;
    return RunRowView(
      key: row.id,
      kind: row.kind,
      text: row.text,
      number: counted ? number : null,
      parentKey: row.parent,
      field: row.field,
      step: tick == null || tick == const Known(Tick.none)
          ? null
          : RunStepView(tick: tick, state: AnswerState.notAnswered),
      values: [
        for (final value in row.values?.valueOrNull ?? const <RowValue>[])
          valueOf(row, value),
      ],
      timed: timer is NoTimer
          ? null
          : RunTimedView(timer: timer, record: TimerRecord.none),
      printedDurations: row.printedDurations,
    );
  }

  return RunView(
    head: RunHead(
      runId: fixtureRunId,
      unitId: 3,
      unitName: 'Fixture unit',
      state: state,
      date: CalendarDate(2026, 12, 6),
      time: ClockTime(8, 15),
      listTitle: list.title,
      listLanguage: 'en',
      lastChangedAt: DateTime.utc(2026, 12, 6, 8, 20),
    ),
    diverName: 'Fixture diver',
    location: null,
    buddy: null,
    notes: null,
    unitCellCount: 3,
    appTextsLanguage: 'en',
    headers: [for (final row in list.headers) rowView(row)],
    sections: [
      for (final section in list.sections)
        RunSectionView(
          id: section.id,
          title: section.title,
          rows: [for (final row in section.rows) rowView(row)],
        ),
    ],
  );
}
