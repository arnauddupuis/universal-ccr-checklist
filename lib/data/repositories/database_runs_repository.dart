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

/// The one implementation of [RunsRepository] (decision D61 (d)), over the
/// layer, [RunStarter] and [RunCloser]: the start, the view of a run with
/// its judgement, the saves, the closing and the history of the runs.
///
/// What it decides, and where it comes from:
/// - **The judgement of a run in progress** is `judgeRun` on ONE snapshot of
///   the run (`LocalDatabase.runSnapshot`, one read transaction), with the
///   run's FROZEN copies, at the date of the RUN, through
///   `judgementInputOf`, the input the closing judges with: what the screen
///   shows is what the closing records (docs/step-7/rules.md, 2.2; decision
///   D63 (c)). What stops a completion and what a completion records as
///   skipped come from `checkCompletion` on the same snapshot.
/// - **The frozen copies** are decoded once per run and kept: they never
///   change while the run exists (the triggers of the schema keep its
///   copies), and a run whose identifier is taken again after a cancel is
///   told apart by its copies.
/// - **The record of a closed run** shows the warnings its closing RECORDED,
///   never a fresh judgement; the rules are run again on its own frozen
///   copies only to tell which recorded warning means "at least" its level
///   and what could not be judged (docs/step-7/rules.md, 2.4.4: "it tells
///   them apart by computing the judgement again from the run's own frozen
///   copies"). A value per cell is placed by the cell and the position
///   stored with the value.
///
/// Pure Dart: no Flutter import. It holds no limit, no level, no duration
/// and no text a diver reads: they come from the frozen copies, the rules
/// and the diver's entries. The one exception is the length of a foot and
/// the mass of a pound, the definitions of these units (see [_footInMetres]
/// and [_poundInKilograms]), which no file of the application gives.
library;

import 'dart:async' show Zone, runZoned;

import '../../core/log/app_log.dart';
import '../../rules/calendar.dart' show CalendarCount, addCount;
import '../../rules/cell_age.dart' show ageLimitDates, judgeCellAge;
import '../../rules/completion.dart';
import '../../rules/judge_run.dart' show judgeRun;
import '../../rules/judgement.dart';
import '../../rules/limits.dart' show hardwareApplies, hardwareQuestion;
import '../../rules/general_rules.dart' show RuleNotUsable, RuleUsable;
import '../../rules/redo_offer.dart'
    show
        PositiveCheckRow,
        positiveCheckRowsOf,
        readRedoOfferLargestHours,
        withDiversDelay;
import '../../rules/run_input.dart';
import '../../rules/timer_model.dart' show NoTimer, TimerRecord, rowTimerOf;
import '../../rules/worksheet_table.dart';
import '../db/local_database.dart' as db;
import '../format/format_model.dart';
import '../format/model_decoder.dart' show decodeModelFileText;
import '../seeding/frozen_copies.dart';
import '../seeding/shipped_content.dart';
import '../settings/redo_offer_setting.dart';
import 'catalogue_repository.dart' show showsDraftNoticeOf;
import 'run_closer.dart';
import 'run_starter.dart';
import 'runs_repository.dart';

/// One foot, in metres: 0.3048 m EXACTLY, the international foot
/// (NIST Handbook 44, Appendix C, "General Tables of Units of
/// Measurement": "1 foot = 0.3048 meter (exactly)";
/// https://www.nist.gov/pml/owm/nist-handbook-44-current-edition). A depth
/// typed in feet is stored in metres with it, and a depth stored in metres
/// is shown in feet with it (decision D61 (c): "A depth is stored in
/// metres with the exact conversion"; REQUIREMENTS.md, line 37: "the
/// Imperial setting only changes depths to feet and weights to pounds
/// (lb)"). A unit definition, not a value of a rebreather.
final ExactDecimal _footInMetres = ExactDecimal.parse('0.3048');

/// One pound, in kilograms: 0.45359237 kg EXACTLY, the avoirdupois pound
/// (NIST Handbook 44, Appendix C: "1 avoirdupois pound = 0.453 592 37
/// kilogram (exactly)"). A weight typed in pounds is stored in kilograms
/// with it, as a depth is stored in metres (decision D61 (c), followed for
/// the weight since Arnaud's yes to W9 (a)).
final ExactDecimal _poundInKilograms = ExactDecimal.parse('0.45359237');

/// The decimals of a depth or a weight shown in the other unit of the
/// setting when the exact quotient does not end (a depth typed in metres
/// read under the Imperial setting): a choice of presentation, rounded half
/// up. No limit, level or rule judges such a value (a limit on a value
/// whose unit follows the setting is refused by the decoder:
/// docs/step-7/checklist-format.md, "unitBySetting").
const int _shownDecimals = 2;

/// The marker of a unit that follows the Metric or Imperial setting while
/// the diver has not chosen the setting yet (REQUIREMENTS.md gives no
/// default: "Units: a setting, Metric or Imperial."): see
/// [unitsSettingNotChosen]. The key of the seam (decision D65 (f)).
const String unitsSettingQuestion = unitsSettingNotChosenKey;

/// The unit of a depth or a weight while the Metric or Imperial setting is
/// not chosen: never a default. A number typed there is kept as its text
/// with no number (judged as missing), so that no number is ever stored in
/// a unit nobody chose.
const RunUnitNotDecided unitsSettingNotChosen = RunUnitNotDecided(
  WaitsFor(unitsSettingQuestion),
);

/// The runs repository of the database.
class DatabaseRunsRepository implements RunsRepository {
  /// The runs of [database], started with the shipped [content] of this
  /// start. [judge] is `judgeRun` (a test gives one that throws), and
  /// [decode] is `decodeFrozenRun` (a test counts its calls).
  /// [redoOfferSetting] reads the delay of the offer to redo the positive
  /// check that the diver set, within the largest delay it is given
  /// (`SettingsRepository.redoOfferSetting`, which never throws; decision
  /// D117 (b)); by default nothing is set. [log] gets one warning when the
  /// largest delay of [content] cannot be read (none when null).
  DatabaseRunsRepository({
    required this._database,
    required this._content,
    this.judge = judgeRun,
    this.decode = decodeFrozenRun,
    Future<RedoOfferSetting> Function(int? largestHours)? redoOfferSetting,
    this._log,
  }) : _redoOfferSetting = redoOfferSetting ?? _nothingSet;

  static Future<RedoOfferSetting> _nothingSet(int? largestHours) async =>
      const RedoOfferNotSet();

  /// Reads the delay of the offer to redo the positive check that the diver
  /// set, at each read of a run in progress: a run uses the setting as it is
  /// when it is opened again (decision D117 (b)).
  final Future<RedoOfferSetting> Function(int? largestHours) _redoOfferSetting;

  /// Where the one warning on the largest delay goes, or null.
  final AppLog? _log;

  /// The largest delay a diver may set, in whole hours: the general rule
  /// GR14 of the SHIPPED cell types file of [_content]
  /// (`readRedoOfferLargestHours`), read once, when first needed; null when
  /// it cannot be read (absent, undecided or of another form), with one
  /// warning in the log that gives the reason of the reader: no number is
  /// guessed, a delay set is not applied, "off" still is.
  ///
  /// The shipped general rules ARE the general rules as they apply now:
  /// `CurrentCellTypes.asTheyApplyNow` (current_cell_types.dart) builds its
  /// file with `frozenCopiesOf`, which copies `generalRules:
  /// shipped.generalRules` from the shipped file unchanged
  /// (lib/data/seeding/frozen_copies.dart, frozenCopiesOf, line 333); only
  /// the levels take the diver's edits. THE DAY A GENERAL RULE CAN BE EDITED
  /// IN THE DATABASE, this must read the file as it applies now instead
  /// (test/data/repositories/runs_repository_redo_setting_test.dart holds
  /// the two equal). Never the frozen file of a run: a run started before
  /// GR14 was shipped holds none.
  late final int? _largestRedoHours = _readLargestRedoHours();

  int? _readLargestRedoHours() {
    switch (readRedoOfferLargestHours(_content.cellTypes)) {
      case RuleUsable(:final value):
        return value;
      case RuleNotUsable(:final why):
        _log?.log(
          LogLevel.warning,
          'The largest delay of the offer to redo the positive check cannot '
          'be read from the shipped content; a delay the diver set is not '
          'applied',
          fields: [
            switch (why) {
              Because(:final reason) => LogField.kind('reason', reason),
              WaitsFor() => LogField.flag('waitsForQuestion', true),
            },
          ],
        );
        return null;
    }
  }

  /// Where the runs are.
  final db.LocalDatabase _database;

  /// The shipped files of this start: what a run freezes when it starts.
  final ShippedContent _content;

  /// The function of the rules that judges a run.
  final RunJudge judge;

  /// The one entry point that reads a run from its own row.
  final FrozenRun Function(db.RunRow run) decode;

  late final RunStarter _starter = RunStarter(
    database: _database,
    content: _content,
  );

  late final RunCloser _closer = RunCloser(
    database: _database,
    judge: _judgeTagged,
  );

  /// The frozen copies of each run, decoded once.
  final Map<int, _Frozen> _frozen = {};

  /// The cell types rows, by identifier: their key and their kind change
  /// only when the shipped content is written, before this repository is
  /// built.
  Map<int, db.CellTypeRow>? _types;

  /// [judge], whose failures are told apart from those of the database.
  RunJudgement _judgeTagged(RunJudgementInput input) {
    try {
      return judge(input);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_RulesFailed(error), stackTrace);
    }
  }

  // ------------------------------------------------------------- reads

  @override
  Stream<DataChange> changes() => _database.changes();

  @override
  Future<RunHead?> inProgress() async {
    final row = await _database.runInProgress();
    if (row == null) return null;
    return _headOf(row);
  }

  @override
  Future<List<StartableList>> startableLists(int unitId) async {
    final unit = await _database.unit(unitId);
    if (unit == null || unit.archived) return const [];
    final model = await _database.model(unit.modelId);
    if (model == null || model.retired) return const [];
    final found = <(int, StartableList)>[];
    for (final d in await _database.definitionsOf(model.id)) {
      if (d.retired || d.kind != db.DefinitionKind.checklist) continue;
      final file = decodeModelFileText(
        d.bodyJson,
        origin: _originOf(d.origin),
        cellTypes: _content.cellTypes,
        appTexts: _content.appTexts,
      ).file?.file;
      if (file == null) continue;
      final index = file.lists.indexWhere((l) => l.id == d.definitionKey);
      if (index.isNegative) continue;
      final list = file.lists[index];
      if (list.kind != const Known(ListKind.checklist)) continue;
      found.add((
        index,
        StartableList(
          definitionId: d.id,
          title: list.title,
          listLanguage: file.defaultLanguage,
        ),
      ));
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, list) in found) list];
  }

  @override
  Future<RunRead> run(int runId) async {
    final snapshot = await _database.runSnapshot(runId);
    if (snapshot == null) return const RunGone();
    final row = snapshot.run;
    final FrozenRun frozen;
    try {
      frozen = _frozenOf(row);
    } on FrozenRunException {
      return RunUnreadable(await _headWith(row, null));
    }
    final head = await _headWith(row, frozen);
    if (row.status != db.RunStatus.inProgress) {
      final record = await _record(
        snapshot.atClosing,
        snapshot.cellsAtRunDate,
        frozen,
        head,
      );
      return switch (record) {
        RecordOpened(:final record) => RunOpened(record.view),
        _ => RunUnreadable(head),
      };
    }
    final input = judgementInputOf(snapshot.atClosing, frozen);
    final RunJudgement judgement;
    final CompletionCheck completion;
    try {
      judgement = judge(input);
      completion = checkCompletion(
        completionInputOf(snapshot.atClosing, frozen),
      );
    } catch (_) {
      // Never a view without its judgement (RunsRepository.run).
      return RunUnreadable(head);
    }
    final settings = await _database.diverSettings();
    final largestRedoHours = _largestRedoHours;
    // Bounded again here: a delay above the largest one, or any delay when
    // the largest cannot be read, is never applied (R18 (a)).
    final redoOffer = (await _redoOfferSetting(largestRedoHours))
        .within(largestRedoHours);
    final view = _ViewBuilder(
      head: head,
      row: row,
      frozen: frozen,
      input: input,
      answers: snapshot.atClosing.answers,
      values: snapshot.atClosing.values,
      positions: _positionsInProgress(row, snapshot.cellsAtRunDate),
      cellsAtRunDate: snapshot.cellsAtRunDate,
      types: await _cellTypes(),
      system: settings.measurementSystem,
      warnings: judgement.warnings,
      notJudged: judgement.notJudged,
      completion: completion,
      allCells: snapshot.atClosing.cells,
      redoOffer: redoOffer,
    ).build();
    return RunOpened(view);
  }

  // ------------------------------------------------------------- start

  @override
  Future<StartOutcome> start({
    required int unitId,
    required int definitionId,
    required CalendarDate date,
    required ClockTime time,
  }) => _start(unitId, definitionId, date, time, null);

  @override
  Future<StartOutcome> startAt({
    required int unitId,
    required int definitionId,
    required DateTime startedAt,
  }) => _start(
    unitId,
    definitionId,
    // ONE instant: the date, the time and the moment of the start.
    CalendarDate.fromDateTime(startedAt),
    ClockTime.fromDateTime(startedAt),
    startedAt,
  );

  /// Starts the run dated [date] at [time]; [startedAt], when given, is the
  /// moment written as its start (`NewRun.startedAt`).
  Future<StartOutcome> _start(
    int unitId,
    int definitionId,
    CalendarDate date,
    ClockTime time,
    DateTime? startedAt,
  ) async {
    final running = await _database.runInProgress();
    if (running != null) {
      return StartRefusedRunInProgress(await _headOf(running));
    }
    final unit = await _database.unit(unitId);
    if (unit == null) return const RunGone();
    if (unit.archived) return const StartRefusedUnitArchived();
    final definition = await _database.definition(definitionId);
    if (definition == null) return const RunGone();
    if (definition.retired) return const StartRefusedListRetired();
    // Decision D61 (a): each position of the unit holds exactly one cell at
    // the date of the run.
    final refused = _refusedPositions(
      unit.cellCount,
      await _database.cellsInstalledAt(unitId, date),
      const [],
    );
    if (refused.isNotEmpty) return RefusedCellsAtDate(refused);
    final settings = await _database.diverSettings();
    try {
      final id = await _starter.start(
        unitId: unitId,
        definitionId: definitionId,
        date: date,
        time: time,
        origin: db.RunOrigin.app,
        diverName: settings.diverName,
        startedAt: startedAt,
      );
      return RunStarted(id);
    } on db.RunAlreadyInProgressException {
      final now = await _database.runInProgress();
      if (now == null) rethrow;
      return StartRefusedRunInProgress(await _headOf(now));
    } on db.RefusalException catch (e) {
      if (e.refusal == db.Refusal.archivedUnit) {
        return const StartRefusedUnitArchived();
      }
      rethrow;
    } on db.ConstraintViolationException catch (e) {
      if (e.kind == db.ConstraintKind.retired) {
        return const StartRefusedListRetired();
      }
      rethrow;
    } on StateError {
      if (await _database.unit(unitId) == null ||
          await _database.definition(definitionId) == null) {
        return const RunGone();
      }
      rethrow;
    }
  }

  // ------------------------------------------------------------- saves

  @override
  Future<SaveOutcome> saveRunText(int runId, RunText field, String text) =>
      _save(
        runId,
        () => _database.saveRunText(runId, switch (field) {
          RunText.diverName => db.RunTextField.diverName,
          RunText.location => db.RunTextField.location,
          RunText.buddy => db.RunTextField.buddy,
          RunText.notes => db.RunTextField.notes,
        }, text),
      );

  @override
  Future<SaveOutcome> saveDateTime(
    int runId,
    CalendarDate date,
    ClockTime? time,
  ) async {
    final row = await _database.run(runId);
    if (row == null) return const RunGone();
    if (row.status != db.RunStatus.inProgress) {
      return RunAlreadyClosed(_stateOf(row.status));
    }
    // Decision D61 (a): exactly one cell per position at the new date, and
    // the one every value of the run already points to (the cells of a unit
    // cannot change while a run is in progress on it, decision D40 (f)).
    final refused = _refusedPositions(
      row.unitCellCount,
      await _database.cellsInstalledAt(row.unitId, date),
      await _database.valuesOf(runId),
    );
    if (refused.isNotEmpty) return RefusedCellsAtDate(refused);
    return _save(runId, () => _database.saveRunDateTime(runId, date, time));
  }

  @override
  Future<SaveOutcome> saveStepState(
    int runId,
    String stepKey,
    AnswerState state,
  ) => _save(
    runId,
    () => _database.saveStepState(runId, stepKey, switch (state) {
      AnswerState.notAnswered => db.StepState.notAnswered,
      AnswerState.passed => db.StepState.passed,
      AnswerState.failed => db.StepState.failed,
      AnswerState.skipped => db.StepState.skipped,
    }),
  );

  @override
  Future<SaveOutcome> saveNumber(
    int runId,
    RunValueTarget target, {
    required ExactDecimal? number,
    required String? typedText,
    required RunUnit typedIn,
  }) {
    if (number != null && typedText != null) {
      throw ArgumentError.value(
        typedText,
        'typedText',
        'a number is saved with no text, a text being typed with no number',
      );
    }
    ExactDecimal? stored = number;
    var text = typedText;
    if (number != null) {
      switch (typedIn) {
        case RunUnitBySetting(:final quantity, :final system):
          stored = _toStored(number, quantity, system);
        case unitsSettingNotChosen:
          // No unit was chosen: the number is kept as the diver typed it,
          // as a text, and judged as missing; never stored in a unit nobody
          // chose.
          stored = null;
          text = '$number';
        case RunUnitNotDecided() || RunUnitOfFile() || RunNoUnit():
          break;
      }
    }
    return _saveValue(runId, target, number: stored, text: text);
  }

  @override
  Future<SaveOutcome> saveText(
    int runId,
    RunValueTarget target,
    String? text,
  ) => _saveValue(
    runId,
    target,
    number: null,
    text: text == null || text.isEmpty ? null : text,
  );

  @override
  Future<SaveOutcome> saveChoice(
    int runId,
    RunValueTarget target,
    String? optionId,
  ) => _saveValue(runId, target, number: null, text: optionId);

  @override
  Future<SaveOutcome> saveHoursAndMinutes(
    int runId,
    RunValueTarget target, {
    required int? minutes,
    required String? typedText,
  }) {
    if (minutes != null && typedText != null) {
      throw ArgumentError.value(
        typedText,
        'typedText',
        'a duration is saved with no text, a text being typed with no number',
      );
    }
    if (minutes != null && minutes < 0) {
      throw ArgumentError.value(minutes, 'minutes', 'is never negative');
    }
    if (typedText != null && !_ViewBuilder._isNotADurationYetText(typedText)) {
      throw ArgumentError.value(
        typedText,
        'typedText',
        'is the hours as typed, a colon and the minutes as typed, while the '
            'minutes are 60 or more',
      );
    }
    // Decision D91 (a): the whole number of minutes, at scale 0, no text;
    // (b): the text as typed, no number; (c): nothing.
    return _saveValue(
      runId,
      target,
      number: minutes == null ? null : ExactDecimal.fromInt(minutes),
      text: typedText,
    );
  }

  @override
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) {
    if (held != null && held.isNegative) {
      throw ArgumentError.value(held, 'held', 'a time held is never negative');
    }
    return _save(
      runId,
      () => _database.saveStepTimer(
        runId,
        stepKey,
        startedAt: startedAt,
        held: held,
      ),
    );
  }

  /// Saves a value of [target]. A battery value is saved under the
  /// identifier of the battery in the model file (`sidewinder.B1`), the
  /// subject the view gives, never a translated name (docs/HANDOFF.md,
  /// "Kept for later from M2": the series of a battery is found by it).
  Future<SaveOutcome> _saveValue(
    int runId,
    RunValueTarget target, {
    required ExactDecimal? number,
    required String? text,
  }) => _save(
    runId,
    () => _database.saveValue(
      runId,
      target.stepKey,
      target.valueKey,
      subject: switch (target.subject) {
        AboutCell(:final cellId) => db.CellSubject(cellId),
        AboutBattery(:final name) => db.BatterySubject(name),
        AboutNothing() => const db.NoSubject(),
      },
      number: number,
      text: text,
    ),
  );

  /// Runs [write], one transaction of the layer, and says how it ended.
  Future<SaveOutcome> _save(int runId, Future<Object?> Function() write) async {
    try {
      await write();
      return const Saved();
    } catch (error) {
      final row = await _database.run(runId);
      if (row == null) return const RunGone();
      if (row.status != db.RunStatus.inProgress) {
        return RunAlreadyClosed(_stateOf(row.status));
      }
      // A text with half of a character, a number with too many digits.
      if (error is ArgumentError) return const SaveRefusedNotStorable();
      rethrow;
    }
  }

  // ------------------------------------------------------------- closing

  @override
  Future<CompleteOutcome> complete(int runId) async {
    try {
      await _closer.complete(runId);
      _frozen.remove(runId);
      return const RunCompleted();
    } on CompletionRefusedException catch (e) {
      return CompletionRefused([for (final b in e.blockers) _blockerOf(b)]);
    } on FrozenRunException {
      return await _closedOr<CompleteOutcome>(runId) ??
          const CompletionNotJudged();
    } on _RulesFailed {
      return await _closedOr<CompleteOutcome>(runId) ??
          const CompletionNotJudged();
    } catch (_) {
      final closed = await _closedOr<CompleteOutcome>(runId);
      if (closed != null) return closed;
      rethrow;
    }
  }

  @override
  Future<AbortOutcome> abort(int runId, {String? reason}) async {
    final given = reason == null || reason.isEmpty ? null : reason;
    final stopped = _stoppedByAbortOf(runId);
    try {
      await _closer.abort(runId, reason: given, stoppedByAbort: stopped);
      return const RunAborted(reasonKept: true);
    } on AbortReasonRefusedException {
      // Never refused for its reason: aborted without it, and said so.
      try {
        await _closer.abort(runId, stoppedByAbort: stopped);
      } catch (_) {
        final closed = await _closedOr<AbortOutcome>(runId);
        if (closed != null) return closed;
        rethrow;
      }
      return const RunAborted(reasonKept: false);
    } catch (_) {
      final closed = await _closedOr<AbortOutcome>(runId);
      if (closed != null) return closed;
      rethrow;
    }
  }

  /// Runs [abort] with [stoppedByAbort] given to the closing as the steps
  /// whose timer the abort stopped (follow-up FU11). They travel in a value
  /// of the zone of this one call, keyed by the run, and are read by
  /// [abort] when it starts: [abort] keeps its signature, so that whatever
  /// stands in its place (a subclass that counts or fails the aborts) is
  /// still called, and nothing is kept once the call has ended.
  @override
  Future<AbortOutcome> abortWithStoppedTimers(
    int runId, {
    String? reason,
    required Set<String> stoppedByAbort,
  }) => runZoned(
    () => abort(runId, reason: reason),
    zoneValues: {
      _stoppedByAbortKey: (runId, Set<String>.unmodifiable(stoppedByAbort)),
    },
  );

  /// The key of the zone value of [abortWithStoppedTimers].
  static final Object _stoppedByAbortKey = Object();

  /// The steps that [abortWithStoppedTimers] gave for the run [runId] in
  /// the zone of this call; none outside it, or for another run.
  static Set<String> _stoppedByAbortOf(int runId) =>
      switch (Zone.current[_stoppedByAbortKey]) {
        (final int run, final Set<String> steps) when run == runId => steps,
        _ => const {},
      };

  @override
  Future<CancelOutcome> cancel(int runId) async {
    try {
      await _database.cancelRun(runId);
      _frozen.remove(runId);
      return const RunCancelled();
    } catch (_) {
      final closed = await _closedOr<CancelOutcome>(runId);
      if (closed != null) return closed;
      rethrow;
    }
  }

  /// [RunGone] when the run is not there, [RunAlreadyClosed] when it is
  /// closed, null while it is in progress.
  /// ([RunGone] and [RunAlreadyClosed] are outcomes of every closing.)
  Future<T?> _closedOr<T extends Object>(int runId) async {
    final row = await _database.run(runId);
    if (row == null) return const RunGone() as T;
    if (row.status != db.RunStatus.inProgress) {
      return RunAlreadyClosed(_stateOf(row.status)) as T;
    }
    return null;
  }

  // ------------------------------------------------------------- history

  @override
  Future<List<RunHistoryEntry>?> summaries(int unitId) async {
    final unit = await _database.unit(unitId);
    if (unit == null) return null;
    final entries = <RunHistoryEntry>[];
    for (final summary in await _database.runSummariesOf(unitId)) {
      // The light read gives no time of the last change and no reason of
      // an abort: the row is read for them, its frozen copies decoded once
      // for the title only (see the report of task R).
      final row = await _database.run(summary.id);
      if (row == null) continue;
      entries.add(
        RunHistoryEntry(
          head: await _headWith(row, _frozenOrNull(row), unitName: unit.name),
          recordedWarnings: {
            for (final level in db.WarningLevel.values)
              if (summary.countOf(level) > 0)
                _levelOf(level): summary.countOf(level),
          },
        ),
      );
    }
    return entries;
  }

  @override
  Future<RecordRead> record(int runId) async {
    final snapshot = await _database.runSnapshot(runId);
    if (snapshot == null) return const RunGone();
    final row = snapshot.run;
    if (row.status == db.RunStatus.inProgress) {
      return RecordInProgress(await _headOf(row));
    }
    final frozen = _frozenOrNull(row);
    final head = await _headWith(row, frozen);
    if (frozen == null) {
      return RecordUnreadable(
        head,
        recorded: [
          for (final w in await _database.warningsOf(runId))
            RunWarningAt(
              _warningOfRow(
                w,
                snapshot.atClosing.answers,
                snapshot.atClosing.values,
              ),
            ),
        ],
        hash: await _hashOf(runId),
      );
    }
    return _record(snapshot.atClosing, snapshot.cellsAtRunDate, frozen, head);
  }

  /// The record of the closed run of [atClosing], whose unit holds
  /// [cellsAtRunDate] at its date.
  Future<RecordRead> _record(
    db.RunAtClosing atClosing,
    List<db.CellRow> cellsAtRunDate,
    FrozenRun frozen,
    RunHead head,
  ) async {
    final row = atClosing.run;
    final answers = atClosing.answers;
    final values = atClosing.values;
    final recordedRows = await _database.warningsOf(row.id);
    final hash = await _hashOf(row.id);
    final input = judgementInputOf(atClosing, frozen);
    final RunJudgement again;
    try {
      // Only to tell "at least" and what could not be judged: never shown
      // as a warning (docs/step-7/rules.md, 2.4.4).
      again = judge(input);
    } catch (_) {
      return RecordUnreadable(
        head,
        recorded: [
          for (final w in recordedRows)
            RunWarningAt(_warningOfRow(w, answers, values)),
        ],
        hash: hash,
      );
    }
    final recorded = [
      for (final w in recordedRows)
        _recordedWarning(w, row.id, again.warnings, answers, values),
    ];
    final positions = _positionsOfRecord(row, values, cellsAtRunDate);
    final view = _ViewBuilder(
      head: head,
      row: row,
      frozen: frozen,
      input: input,
      answers: answers,
      values: values,
      positions: positions,
      cellsAtRunDate: cellsAtRunDate,
      types: await _cellTypes(),
      system: (await _database.diverSettings()).measurementSystem,
      warnings: recorded,
      notJudged: again.notJudged,
      completion: null,
      allCells: atClosing.cells,
    ).build();
    return RecordOpened(
      RunRecord(
        view: view,
        hash: hash,
        showsDraftNotice: showsDraftNoticeOf(
          frozen.model.file,
          frozen.cellTypes,
          frozen.appTexts,
        ),
      ),
    );
  }

  /// The check of the fingerprint of the closed run [runId].
  Future<RunHashCheck> _hashOf(int runId) async {
    final mismatch = await _database.verifyRunHash(runId);
    if (mismatch == null) return RunHashCheck.matches;
    return mismatch.computedHash == null
        ? RunHashCheck.cannotBeChecked
        : RunHashCheck.differs;
  }

  // ------------------------------------------------------------- private

  /// The frozen copies of [row], decoded once: a [FrozenRunException] when
  /// they cannot be read.
  FrozenRun _frozenOf(db.RunRow row) {
    final kept = _frozen[row.id];
    if (kept != null && kept.isOf(row)) return kept.frozen;
    final frozen = decode(row);
    _frozen[row.id] = _Frozen(row, frozen);
    return frozen;
  }

  FrozenRun? _frozenOrNull(db.RunRow row) {
    try {
      return _frozenOf(row);
    } on FrozenRunException {
      return null;
    }
  }

  Future<Map<int, db.CellTypeRow>> _cellTypes() async =>
      _types ??= {for (final t in await _database.cellTypes()) t.id: t};

  Future<RunHead> _headOf(db.RunRow row) => _headWith(row, _frozenOrNull(row));

  Future<RunHead> _headWith(
    db.RunRow row,
    FrozenRun? frozen, {
    String? unitName,
  }) async {
    final name = unitName ?? (await _database.unit(row.unitId))?.name;
    if (name == null) throw StateError('no unit ${row.unitId}');
    return RunHead(
      runId: row.id,
      unitId: row.unitId,
      unitName: name,
      state: switch (row.status) {
        db.RunStatus.inProgress => RunState.inProgress,
        db.RunStatus.completed => RunState.completed,
        db.RunStatus.aborted => RunState.aborted,
      },
      date: row.date,
      time: row.time,
      listTitle: frozen?.list.title,
      listLanguage: frozen?.model.file.defaultLanguage,
      lastChangedAt: row.lastChangedAt,
      abortReason: row.status == db.RunStatus.aborted ? row.abortReason : null,
      howEntered: switch (row.origin) {
        db.RunOrigin.app => HowEntered.inApplication,
        db.RunOrigin.typed => HowEntered.typedByHand,
        db.RunOrigin.scanned => HowEntered.scanned,
      },
    );
  }

  /// The positions 1 to [count] that do not hold exactly one cell of
  /// [cells] at the date asked, or hold another cell than the one a value of
  /// [values] points to (decision D61 (a)), in order.
  List<RunPosition> _refusedPositions(
    int count,
    List<db.CellRow> cells,
    List<db.AnswerValueRow> values,
  ) => [
    for (final position in _positionsUpTo(count))
      ?_refusal(
        position,
        [
          for (final c in cells)
            if (c.position == position) c.id,
        ],
        {
          for (final v in values)
            if (v.subject case db.CellSubject(:final cellId)
                when v.cellAtWriting?.position == position)
              cellId,
        },
      ),
  ];

  RunPosition? _refusal(int position, List<int> here, Set<int> pointed) {
    if (here.isEmpty) return RunNoCellAtPosition(position);
    if (here.length > 1) return RunCellsAtPosition(position, cellIds: here);
    if (pointed.any((id) => id != here.single)) {
      return RunCellAtPosition(position, cellId: here.single);
    }
    return null;
  }

  /// The cell at each position of a run in progress, at the date of the
  /// run: one, none or several, never guessed.
  Map<int, RunPosition> _positionsInProgress(
    db.RunRow row,
    List<db.CellRow> cellsAtRunDate,
  ) => {
    for (final position in _positionsUpTo(row.unitCellCount))
      position: _positionOf(position, [
        for (final c in cellsAtRunDate)
          if (c.position == position) c.id,
      ]),
  };

  /// The cell at each position of a closed run: the cell and the position
  /// STORED WITH ITS VALUES (RunRecord, "Values per cell"); a position that
  /// no value of the run is about shows the cells installed at the date of
  /// the run, since no value of it can move or hide.
  Map<int, RunPosition> _positionsOfRecord(
    db.RunRow row,
    List<db.AnswerValueRow> values,
    List<db.CellRow> cellsAtRunDate,
  ) {
    final stored = <int, List<int>>{};
    for (final v in values) {
      final at = v.cellAtWriting;
      if (v.subject case db.CellSubject(:final cellId) when at != null) {
        final ids = stored[at.position] ??= [];
        if (!ids.contains(cellId)) ids.add(cellId);
      }
    }
    return {
      for (final position in _positionsUpTo(row.unitCellCount))
        position: _positionOf(
          position,
          stored[position] ??
              [
                for (final c in cellsAtRunDate)
                  if (c.position == position) c.id,
              ],
        ),
    };
  }

  RunPosition _positionOf(int position, List<int> ids) => switch (ids) {
    [] => RunNoCellAtPosition(position),
    [final id] => RunCellAtPosition(position, cellId: id),
    _ => RunCellsAtPosition(position, cellIds: ids),
  };

  /// The warning that the closing recorded as [w]: the warning of the rules
  /// that it was written from when the judgement computed again gives it
  /// field for field, so that it reads as the screen showed it; otherwise
  /// the recorded fields as they are.
  JudgedWarning _recordedWarning(
    db.WarningRow w,
    int runId,
    List<JudgedWarning> again,
    List<db.AnswerRow> answers,
    List<db.AnswerValueRow> values,
  ) {
    final asStored = db.NewWarning(
      runId: w.runId,
      level: w.level,
      cause: w.cause,
      answerId: w.answerId,
      answerValueId: w.answerValueId,
      limit: w.limit,
    );
    for (final candidate in again) {
      if (newWarningOf(runId, candidate) == asStored) return candidate;
    }
    return _warningOfRow(w, answers, values);
  }
}

/// A failure of the rules, told apart from a failure of the database.
final class _RulesFailed implements Exception {
  const _RulesFailed(this.cause);

  final Object cause;

  @override
  String toString() => '_RulesFailed($cause)';
}

/// The frozen copies of one run, with the texts they were decoded from.
final class _Frozen {
  _Frozen(db.RunRow row, this.frozen)
    : _definition = row.definitionJson,
      _cellTypes = row.cellTypesJson,
      _appTexts = row.appTextsJson;

  final FrozenRun frozen;
  final String _definition;
  final String _cellTypes;
  final String _appTexts;

  /// Whether [row] holds the copies these were decoded from: a run whose
  /// identifier is taken again after a cancel is another run.
  bool isOf(db.RunRow row) =>
      _same(_definition, row.definitionJson) &&
      _same(_cellTypes, row.cellTypesJson) &&
      _same(_appTexts, row.appTextsJson);

  static bool _same(String a, String b) => identical(a, b) || a == b;
}

// ------------------------------------------------------------- helpers

/// The positions 1 to [count], in order (the cells are counted from one:
/// "Its position, from 1, in the order of the dive computer").
Iterable<int> _positionsUpTo(int count) =>
    Iterable<int>.generate(count, (i) => i + 1);

RunState _stateOf(db.RunStatus status) => switch (status) {
  db.RunStatus.completed => RunState.completed,
  db.RunStatus.aborted => RunState.aborted,
  db.RunStatus.inProgress => throw StateError('the run is in progress'),
};

ChecklistOrigin _originOf(db.Origin origin) => switch (origin) {
  db.Origin.shipped => ChecklistOrigin.shipped,
  db.Origin.created => ChecklistOrigin.created,
  db.Origin.imported => ChecklistOrigin.imported,
};

WarningLevel _levelOf(db.WarningLevel level) => switch (level) {
  db.WarningLevel.info => WarningLevel.info,
  db.WarningLevel.warning => WarningLevel.warning,
  db.WarningLevel.critical => WarningLevel.critical,
};

RunBlocker _blockerOf(CompletionBlocker b) => RunBlocker(
  kind: switch (b.kind) {
    CompletionBlockerKind.mandatoryStepUnanswered =>
      RunBlockerKind.stepNotAnswered,
    CompletionBlockerKind.mandatoryStepSkipped => RunBlockerKind.stepSkipped,
    CompletionBlockerKind.requiredValueMissing => RunBlockerKind.valueMissing,
    CompletionBlockerKind.notDecided => RunBlockerKind.notDecided,
    // The files do not say what the column holds: the value is missing,
    // and nothing says it may be (lib/rules/completion.dart).
    CompletionBlockerKind.notReadable => RunBlockerKind.valueMissing,
  },
  stepKey: b.stepKey,
  valueKey: b.valueKey,
  position: b.position,
  notDecided: b.question == null ? null : WaitsFor(b.question!),
);

/// [number], typed in the unit of [system] for [quantity], as it is
/// stored: a depth in metres, a weight in kilograms (decision D61 (c)).
ExactDecimal _toStored(
  ExactDecimal number,
  UnitBySetting quantity,
  RunSystem system,
) => switch (system) {
  RunSystem.metric => number,
  RunSystem.imperial => number * _factorOf(quantity),
};

/// [stored], a depth in metres or a weight in kilograms, in the unit of
/// [system]: exact when the quotient ends within the digits a typed number
/// can give, rounded half up at [_shownDecimals] otherwise.
ExactDecimal _toShown(
  ExactDecimal stored,
  UnitBySetting quantity,
  RunSystem system,
) {
  if (system == RunSystem.metric) return stored;
  final factor = _factorOf(quantity);
  for (var decimals = 0; decimals <= stored.scale; decimals++) {
    final q = stored.divideCut(factor, decimals);
    if (q * factor == stored) return q;
  }
  final cut = stored.divideCut(factor, _shownDecimals + 1);
  final half = ExactDecimal.fromScaledInt(
    stored.isNegative ? -5 : 5,
    _shownDecimals + 1,
  );
  return (cut + half).cut(_shownDecimals);
}

ExactDecimal _factorOf(UnitBySetting quantity) => switch (quantity) {
  UnitBySetting.depth => _footInMetres,
  UnitBySetting.weight => _poundInKilograms,
};

/// The whole count of months, or of years, from [from] to [to]: the
/// largest count whose date, on the calendar of the rules (`addCount`), is
/// not after [to]; null when [from] is after [to].
CalendarCount? _ageCount(CalendarDate from, CalendarDate to, bool years) {
  if (from.isAfter(to)) return null;
  const perYear = DateTime.monthsPerYear;
  final months = (to.year - from.year) * perYear + (to.month - from.month);
  var count = years ? months ~/ perYear : months;
  while (count > 0) {
    final reached = addCount(
      from,
      CalendarCount(BigInt.from(count), years: years),
    );
    if (reached != null && !reached.isAfter(to)) break;
    count--;
  }
  return CalendarCount(BigInt.from(count), years: years);
}

/// The warning recorded as [w], from its fields alone, placed as the rules
/// place it: on the value, with its row and its cell; on the answer, with
/// its row; on the run.
JudgedWarning _warningOfRow(
  db.WarningRow w,
  List<db.AnswerRow> answers,
  List<db.AnswerValueRow> values,
) {
  final value = values.where((v) => v.id == w.answerValueId).firstOrNull;
  final answer = answers.where((a) => a.id == w.answerId).firstOrNull;
  final RunPlace place;
  if (value != null) {
    place = _placeOfValue(value);
  } else if (answer != null) {
    place = RunPlace(answerId: answer.id, stepKey: answer.stepKey);
  } else {
    place = RunPlace(answerId: w.answerId, valueId: w.answerValueId);
  }
  final cause = WarningCause.values.firstWhere(
    (c) => c.wire == w.cause,
    orElse: () => throw StateError('unknown cause ${w.cause}'),
  );
  final limit = w.limit;
  final answersRule = cause == WarningCause.answersRule;
  return JudgedWarning(
    level: _levelOf(w.level),
    cause: cause,
    place: place,
    limit: AppliedLimitSpec(
      key: limit.limitKey ?? '',
      form: limit.distance != null
          ? (answersRule ? LimitForm.answerTolerance : LimitForm.tolerance)
          : limit.side != null
          ? (answersRule ? LimitForm.comparison : LimitForm.bound)
          : LimitForm.none,
      side: switch (limit.side) {
        null => null,
        db.LimitSide.low => LimitSide.low,
        db.LimitSide.high => LimitSide.high,
      },
      number: limit.value,
      numberRaises: limit.numberRaisesLevel,
      distance: limit.distance,
      distanceRaises: limit.distanceRaisesLevel,
      unit: FormatUnit.values.where((u) => u.wire == limit.unit).firstOrNull,
      source: SourceKind.values
          .where((s) => s.wire == limit.source)
          .firstOrNull,
      editedByUser: limit.editedByUser,
    ),
  );
}

/// The place the rules give a value (`judgeRun`).
RunPlace _placeOfValue(db.AnswerValueRow v) => RunPlace(
  answerId: v.answerId,
  valueId: v.id,
  stepKey: v.stepKey,
  valueKey: v.valueKey,
  cellId: switch (v.subject) {
    db.CellSubject(:final cellId) => cellId,
    _ => null,
  },
  batteryName: switch (v.subject) {
    db.BatterySubject(:final name) => name,
    _ => null,
  },
);

// ------------------------------------------------------------- the view

/// Where a judgement is drawn.
sealed class _Spot {
  const _Spot();
}

/// On the value [valueKey] of the row [stepKey] (or the column of a
/// worksheet that the row fills), about [cellId].
final class _ValueSpot extends _Spot {
  const _ValueSpot(this.stepKey, this.valueKey, this.cellId);

  final String stepKey;
  final String valueKey;
  final int? cellId;

  @override
  bool operator ==(Object other) =>
      other is _ValueSpot &&
      other.stepKey == stepKey &&
      other.valueKey == valueKey &&
      other.cellId == cellId;

  @override
  int get hashCode => Object.hash(stepKey, valueKey, cellId);
}

/// On the row [stepKey] itself, or on its timer.
final class _RowSpot extends _Spot {
  const _RowSpot(this.stepKey, {required this.timer});

  final String stepKey;
  final bool timer;

  @override
  bool operator ==(Object other) =>
      other is _RowSpot && other.stepKey == stepKey && other.timer == timer;

  @override
  int get hashCode => Object.hash(stepKey, timer);
}

/// Builds the view of one run.
final class _ViewBuilder {
  _ViewBuilder({
    required this.head,
    required this.row,
    required this.frozen,
    required this.input,
    required this.answers,
    required this.values,
    required this.positions,
    required this.cellsAtRunDate,
    required this.types,
    required this.system,
    required this.warnings,
    required this.notJudged,
    required this.completion,
    this.allCells = const [],
    this.redoOffer = const RedoOfferNotSet(),
  });

  /// The delay of the offer to redo the positive check that the diver set
  /// (decision D117 (b)), already bounded by the general rule GR14 of the
  /// cell types file as it applies now (nothing set when that rule cannot
  /// be read); nothing set for a record.
  final RedoOfferSetting redoOffer;

  /// The rows of the positive check that apply to the unit, with the delay
  /// of the offer to redo it: the diver's when set AND the general rule GR3
  /// of the run's own frozen cell types is usable (`withDiversDelay`; with a
  /// GR3 that is absent, undecided or of another form the rows stay as GR3
  /// makes them, so no offer), else the delay of that GR3 (decision
  /// D86 (b)); none when the diver turned the offer off (Arnaud's answer to
  /// R18 (b): the offer never appears).
  List<PositiveCheckRow> _positiveChecks() {
    final rows = positiveCheckRowsOf(
      frozen.list,
      row.unitHardwareOptions,
      frozen.cellTypes,
    );
    return switch (redoOffer) {
      RedoOfferNotSet() => rows,
      RedoOfferOff() => const [],
      RedoOfferAfterHours(:final hours) => withDiversDelay(
        rows,
        hours,
        frozen.cellTypes,
      ),
    };
  }

  final RunHead head;
  final db.RunRow row;
  final FrozenRun frozen;
  final RunJudgementInput input;
  final List<db.AnswerRow> answers;
  final List<db.AnswerValueRow> values;
  final Map<int, RunPosition> positions;
  final List<db.CellRow> cellsAtRunDate;
  final Map<int, db.CellTypeRow> types;
  final db.MeasurementSystem? system;

  /// The warnings: of the rules now (in progress), or recorded (a record).
  final List<JudgedWarning> warnings;

  /// What the rules could not judge.
  final List<NotJudged> notJudged;

  /// The completion check, null for a closed run.
  final CompletionCheck? completion;

  /// The cells of the unit, removed ones included (a record).
  final List<db.CellRow> allCells;

  bool get _closed => completion == null;

  late final List<ChecklistRow> _rows = rowsOfList(frozen.list);
  late final Map<String, ChecklistRow> _rowsById = rowsByIdOf(frozen.list);

  late final Map<String, db.AnswerRow> _answers = {
    for (final a in answers.reversed) a.stepKey: a,
  };

  late final Map<int, db.AnswerValueRow> _valuesById = {
    for (final v in values) v.id: v,
  };

  late final Map<int, db.AnswerRow> _answersById = {
    for (final a in answers) a.id: a,
  };

  late final Map<int, db.CellRow> _cellsById = {
    for (final c in [...allCells, ...cellsAtRunDate]) c.id: c,
  };

  late final List<RunBlocker> _blockers = [
    for (final b in completion?.blockers ?? const <CompletionBlocker>[])
      _blockerOf(b),
  ];

  /// The judgements by spot, in the order of the rules.
  late final Map<_Spot?, List<RunJudgementView>> _bySpot = _place();

  /// The spots drawn.
  final Set<_Spot?> _drawn = {};

  RunView build() {
    final headers = <RunRowView>[];
    for (final r in frozen.list.headers) {
      final view = _rowView(r);
      if (view != null) headers.add(view);
    }
    final sections = [
      for (final s in frozen.list.sections)
        (s, [for (final r in s.rows) ?_rowView(r)]),
    ];
    // What no drawn spot took goes to its row, or to the run: nothing is
    // dropped.
    final extra = <String, List<RunJudgementView>>{};
    final unplaced = <RunJudgementView>[];
    for (final MapEntry(key: spot, value: list) in _bySpot.entries) {
      if (_drawn.contains(spot)) continue;
      final step = switch (spot) {
        _ValueSpot(:final stepKey) || _RowSpot(:final stepKey) => stepKey,
        null => null,
      };
      final shown = step != null && _isShown(step);
      if (shown) {
        (extra[step] ??= []).addAll(list);
      } else {
        unplaced.addAll(list);
      }
    }
    RunRowView withExtra(RunRowView v) =>
        extra[v.key] == null ? v : _withMore(v, extra[v.key]!);
    return RunView(
      head: head,
      diverName: row.diverName,
      location: row.location,
      buddy: row.buddy,
      notes: row.notes,
      unitCellCount: row.unitCellCount,
      appTextsLanguage: frozen.appTexts.defaultLanguage,
      headers: [for (final h in headers) withExtra(h)],
      sections: [
        for (final (s, rows) in sections)
          RunSectionView(
            id: s.id,
            title: s.title,
            rows: [for (final r in rows) withExtra(r)],
          ),
      ],
      unplaced: unplaced,
      blockers: _blockers,
      skippedAtCompletion: _blockers.isEmpty
          ? completion?.skippedAtCompletion ?? const []
          : const [],
      // The rows of the positive check that apply to the unit, with the
      // delay of the offer to redo it (decisions D86 (b), D117 (b)).
      positiveChecks: _positiveChecks(),
    );
  }

  bool _isShown(String stepKey) {
    final r = _rowsById[stepKey];
    return r != null &&
        rowApplies(r, _rowsById, row.unitHardwareOptions) != false;
  }

  /// [v] with [more] judgements on the row itself.
  RunRowView _withMore(RunRowView v, List<RunJudgementView> more) => RunRowView(
    key: v.key,
    kind: v.kind,
    text: v.text,
    number: v.number,
    parentKey: v.parentKey,
    field: v.field,
    step: v.step,
    values: v.values,
    valuesNotDecided: v.valuesNotDecided,
    timed: v.timed,
    worksheets: v.worksheets,
    printedDurations: v.printedDurations,
    shows: v.shows,
    judgements: [...v.judgements, ...more],
    appliesNotDecided: v.appliesNotDecided,
  );

  List<RunJudgementView> _take(_Spot spot) {
    _drawn.add(spot);
    return _bySpot[spot] ?? const [];
  }

  // ------------------------------------------------ judgements, placed

  /// Every judgement, each with the spot it is drawn on. A warning reads
  /// "at least" its level when an entry not judged with `wouldRaise`, about
  /// the same thing judged, sits beside it (docs/step-7/rules.md, 2.4.4):
  /// the entry of the same key when there is one, else every warning of
  /// that place. Such an entry is said in the warning and not listed again;
  /// every other entry is drawn as "not judged".
  Map<_Spot?, List<RunJudgementView>> _place() {
    final paired = <NotJudged, List<JudgedWarning>>{};
    for (final entry in notJudged) {
      if (!entry.wouldRaise) continue;
      final here = [
        for (final w in warnings)
          if (w.place == entry.place) w,
      ];
      if (here.isEmpty) continue;
      final sameKey = [
        for (final w in here)
          if (w.limit.key == entry.what) w,
      ];
      paired[entry] = sameKey.isEmpty ? here : sameKey;
    }
    final result = <_Spot?, List<RunJudgementView>>{};
    void add(_Spot? spot, RunJudgementView view) =>
        (result[spot] ??= []).add(view);
    for (final w in warnings) {
      final mayBeHigher = [
        for (final MapEntry(key: entry, value: ws) in paired.entries)
          if (ws.contains(w)) entry.why,
      ];
      add(
        _spotOf(w.place, timer: w.cause == WarningCause.timedTestStopped),
        mayBeHigher.isEmpty
            ? RunWarningAt(w)
            : RunWarningAtLeast(w, mayBeHigher: mayBeHigher),
      );
    }
    for (final entry in notJudged) {
      if (paired.containsKey(entry)) continue;
      add(_spotOf(entry.place, timer: false), RunNotJudged(entry));
    }
    return result;
  }

  _Spot? _spotOf(RunPlace place, {required bool timer}) {
    var step = place.stepKey;
    var valueKey = place.valueKey;
    var cell = place.cellId;
    final value = place.valueId == null ? null : _valuesById[place.valueId];
    if (value != null) {
      step = value.stepKey;
      valueKey = value.valueKey;
      cell = switch (value.subject) {
        db.CellSubject(:final cellId) => cellId,
        _ => null,
      };
    }
    if (step == null && place.answerId != null) {
      step = _answersById[place.answerId]?.stepKey;
    }
    if (step == null) return null;
    if (valueKey != null) return _ValueSpot(step, valueKey, cell);
    return _RowSpot(step, timer: timer);
  }

  // ------------------------------------------------ rows

  /// The number of [r] among the rows of kind step and reminder of the
  /// frozen list, from 1, every row counted (RunRowView.number).
  late final Map<String, int> _numbers = () {
    final numbers = <String, int>{};
    for (final r in _rows) {
      final kind = r.kind.valueOrNull;
      if (kind == RowKind.step || kind == RowKind.reminder) {
        numbers[r.id] = numbers.length + 1;
      }
    }
    return numbers;
  }();

  RunRowView? _rowView(ChecklistRow r) {
    final applies = rowApplies(r, _rowsById, row.unitHardwareOptions);
    if (applies == false) return null;
    final answer = _answers[r.id];
    final rowValues = r.values;
    final timer = rowTimerOf(r, frozen.cellTypes);
    final worksheetIds = <String>[];
    for (final fill in r.fills) {
      if (!worksheetIds.contains(fill.worksheet)) {
        worksheetIds.add(fill.worksheet);
      }
    }
    return RunRowView(
      key: r.id,
      kind: r.kind,
      text: r.text,
      number: _numbers[r.id],
      parentKey: r.parent,
      field: r.field,
      step: _hasTick(r)
          ? RunStepView(tick: _tickOf(r), state: _stateOf(answer?.state))
          : null,
      values: switch (rowValues) {
        Known<List<RowValue>>(:final value) => [
          for (final v in value)
            if (hardwareApplies(v.hardware, row.unitHardwareOptions) != false)
              _valueView(r, v),
        ],
        _ => const [],
      },
      valuesNotDecided: switch (rowValues) {
        Undecided<List<RowValue>>(:final question) => WaitsFor(question),
        _ => null,
      },
      timed: timer is NoTimer
          ? null
          : RunTimedView(
              timer: timer,
              record:
                  answer == null ||
                      (answer.timerStartedAt == null && answer.held == null)
                  ? TimerRecord.none
                  : TimerRecord(
                      startedAt: answer.timerStartedAt,
                      held: answer.held,
                    ),
              judgements: _take(_RowSpot(r.id, timer: true)),
            ),
      worksheets: [for (final id in worksheetIds) _worksheetView(r, id)],
      printedDurations: r.printedDurations,
      shows: [for (final id in r.shows) _appText(id)],
      judgements: _take(_RowSpot(r.id, timer: false)),
      appliesNotDecided: applies == null ? _hardwareWhy(r) : null,
    );
  }

  /// Why the hardware of [r], or of the parent it follows, is not decided.
  Why? _hardwareWhy(ChecklistRow r) {
    final seen = <String>{};
    ChecklistRow? current = r;
    while (current != null && seen.add(current.id)) {
      final question = hardwareQuestion(current.hardware);
      if (question != null) return WaitsFor(question);
      if (current.hardware != null) return null;
      current = _rowsById[current.parent];
    }
    return null;
  }

  /// Whether [r] holds a tick, as the completion reads it
  /// (lib/rules/completion.dart).
  static bool _hasTick(ChecklistRow r) {
    final kind = r.kind;
    if (kind is Known<RowKind> &&
        kind.value != RowKind.step &&
        kind.value != RowKind.subStep) {
      return false;
    }
    final tick = r.tick;
    return tick != null && tick != const Known(Tick.none);
  }

  /// The tick of [r] as the completion reads it: a row whose kind is not
  /// decided has a tick that is not decided either (decision D63 (b)).
  static Decided<Tick> _tickOf(ChecklistRow r) => switch (r.kind) {
    Undecided<RowKind>(:final question) => Undecided(question),
    _ => r.tick!,
  };

  static AnswerState _stateOf(db.StepState? state) => switch (state) {
    null || db.StepState.notAnswered => AnswerState.notAnswered,
    db.StepState.passed => AnswerState.passed,
    db.StepState.failed => AnswerState.failed,
    db.StepState.skipped => AnswerState.skipped,
  };

  RunAppText _appText(String id) {
    final text = frozen.appTexts.texts.where((t) => t.id == id).firstOrNull;
    if (text == null) throw StateError('no application text $id');
    return RunAppText(id: id, text: text.text);
  }

  // ------------------------------------------------ values

  RunUnit _unitOf(RowValue v) {
    final bySetting = v.unitBySetting;
    if (bySetting != null) {
      return switch (system) {
        null => unitsSettingNotChosen,
        db.MeasurementSystem.metric => RunUnitBySetting(
          bySetting,
          RunSystem.metric,
        ),
        db.MeasurementSystem.imperial => RunUnitBySetting(
          bySetting,
          RunSystem.imperial,
        ),
      };
    }
    return switch (v.unit) {
      Undecided<FormatUnit?>(:final question) => RunUnitNotDecided(
        WaitsFor(question),
      ),
      Known<FormatUnit?>(value: final unit?) => RunUnitOfFile(unit),
      _ => const RunNoUnit(),
    };
  }

  RunValueView _valueView(ChecklistRow r, RowValue v) {
    final spec = RunNumberSpec(
      unit: _unitOf(v),
      required: v.required,
      maxDecimals: v.maxDecimals,
    );
    final List<RunValueSlot> slots;
    if (v.type == const Known(ValueType.cellAgeFromInstallation)) {
      slots = [
        for (final at in positions.values)
          RunValueSlot(
            position: at,
            entry: _cellAgeEntry(v, at),
            judgements: at is RunCellAtPosition
                ? _take(_ValueSpot(r.id, v.id, at.cellId))
                : const [],
          ),
      ];
    } else if (v.perCell) {
      slots = [
        for (final MapEntry(key: position, value: at) in positions.entries)
          _cellSlot(r, v, spec, position, at),
      ];
    } else {
      final ValueSubject subject = v.battery != null
          ? AboutBattery(v.battery!)
          : const AboutNothing();
      final stored = _storedOf(r.id, v.id, subject);
      slots = [
        RunValueSlot(
          position: null,
          target: _closed
              ? null
              : RunValueTarget(stepKey: r.id, valueKey: v.id, subject: subject),
          entry: _entryOf(v, spec.unit, stored),
          blocksCompletion: _blocks(r.id, v.id, null),
          judgements: _take(_ValueSpot(r.id, v.id, null)),
        ),
      ];
    }
    return RunValueView(
      valueKey: v.id,
      type: v.type,
      spec: spec,
      slots: slots,
      label: v.label,
      options: v.options,
    );
  }

  RunValueSlot _cellSlot(
    ChecklistRow r,
    RowValue v,
    RunNumberSpec spec,
    int position,
    RunPosition at,
  ) {
    if (at is! RunCellAtPosition) {
      return RunValueSlot(
        position: at,
        entry: const RunEntryEmpty(),
        blocksCompletion: _blocks(r.id, v.id, position),
      );
    }
    final placed = _withTakesNoValue(at);
    return RunValueSlot(
      position: placed,
      target: _closed || placed.takesNoValue != null
          ? null
          : RunValueTarget(
              stepKey: r.id,
              valueKey: v.id,
              subject: AboutCell(at.cellId),
            ),
      entry: _entryOf(
        v,
        spec.unit,
        _storedOf(r.id, v.id, AboutCell(at.cellId)),
      ),
      blocksCompletion: _blocks(r.id, v.id, position),
      judgements: _take(_ValueSpot(r.id, v.id, at.cellId)),
    );
  }

  /// [at] with why the layer takes no value about its cell: a cell type
  /// whose kind the sheet has not decided (a run in progress only; a
  /// record shows what was stored).
  RunCellAtPosition _withTakesNoValue(RunCellAtPosition at) {
    if (_closed) return at;
    final cell = _cellsById[at.cellId];
    final type = cell == null ? null : types[cell.cellTypeId];
    if (type == null || type.technology != null) return at;
    final kind = frozen.cellTypes.cellTypes
        .where((t) => t.id == type.typeKey)
        .firstOrNull
        ?.kind;
    return RunCellAtPosition(
      at.position,
      cellId: at.cellId,
      takesNoValue: kind is Undecided<CellKind>
          ? WaitsFor(kind.question)
          : const Because(NotJudgedReason.cellTypeUnknown),
    );
  }

  bool _blocks(String stepKey, String valueKey, int? position) => _blockers.any(
    (b) =>
        b.stepKey == stepKey &&
        b.valueKey == valueKey &&
        b.position == position,
  );

  /// The value stored for [stepKey], [valueKey] and [subject].
  db.AnswerValueRow? _storedOf(
    String stepKey,
    String valueKey,
    ValueSubject subject,
  ) {
    for (final v in values.reversed) {
      if (v.stepKey != stepKey || v.valueKey != valueKey) continue;
      final same = switch ((v.subject, subject)) {
        (db.CellSubject(:final cellId), AboutCell(cellId: final other)) =>
          cellId == other,
        (db.BatterySubject(:final name), AboutBattery(name: final other)) =>
          name == other,
        (db.NoSubject(), AboutNothing()) => true,
        _ => false,
      };
      if (same) return v;
    }
    return null;
  }

  /// What the slot of [v] holds, as the screen shows it.
  RunEntry _entryOf(RowValue v, RunUnit unit, db.AnswerValueRow? stored) {
    if (stored == null) return const RunEntryEmpty();
    final number = stored.number;
    final text = stored.text;
    switch (v.type.valueOrNull) {
      case ValueType.text || ValueType.date:
        return text == null ? const RunEntryEmpty() : RunEntryText(text);
      case ValueType.choice:
        return text == null ? const RunEntryEmpty() : RunEntryChoice(text);
      case ValueType.hoursAndMinutes:
        return _hoursAndMinutesOf(number, text);
      case null:
        if (number != null) return RunEntryNumber(number);
        return text == null ? const RunEntryEmpty() : RunEntryText(text);
      case _:
        if (number != null) {
          return RunEntryNumber(switch (unit) {
            RunUnitBySetting(:final quantity, :final system) => _toShown(
              number,
              quantity,
              system,
            ),
            _ => number,
          });
        }
        return text == null ? const RunEntryEmpty() : RunEntryTyping(text);
    }
  }

  /// Whether [text] is what the field of a value in hours and minutes saves
  /// while it is NOT A DURATION YET (decision D91 (b)): the form of
  /// [RunEntryHoursAndMinutes.typedOf] whose minutes, as typed, are a whole
  /// number of 60 or more. The field never saves another text ("1:30", "1:",
  /// ":", "000:5": those minutes make a duration, saved as its number), so a
  /// save of one is a programming error (decision D93 (2)).
  static bool _isNotADurationYetText(String text) {
    final typed = RunEntryHoursAndMinutes.typedOf(text);
    final minutes = typed == null ? null : int.tryParse(typed.$2);
    return minutes != null && minutes >= RunEntryHoursAndMinutes.minutesPerHour;
  }

  /// What a value in hours and minutes holds, read from its stored [number]
  /// and [text] (decision D91 (d)): a number at scale 0 that is 0 or more,
  /// with no text, is that many minutes; a text of the form of decision D91
  /// (b), with no number, is the two fields as typed; anything else cannot
  /// be read, and is never made into a duration.
  static RunEntry _hoursAndMinutesOf(ExactDecimal? number, String? text) =>
      switch ((number, text)) {
        (null, null) => const RunEntryEmpty(),
        (final ExactDecimal n, null)
            when n.scale == 0 && !n.isNegative && n.unscaled.isValidInt =>
          RunEntryHoursAndMinutes(n.unscaled.toInt()),
        (null, final String t)
            when RunEntryHoursAndMinutes.typedOf(t) != null =>
          RunEntryTyping(t),
        _ => const RunEntryUnreadable(),
      };

  /// The age of the cell at [at], at the date of the run (row R10), and in
  /// a run in progress its age judged with the FROZEN cell types at the
  /// DATE OF THE RUN, with the kind of its type read from the same frozen
  /// cell types; in a record, no fresh judgement and no kind
  /// (RunEntryCellAge).
  RunEntry _cellAgeEntry(RowValue v, RunPosition at) {
    if (at is! RunCellAtPosition) return const RunEntryEmpty();
    final cell = _cellsById[at.cellId];
    final typeKey = cell == null ? null : types[cell.cellTypeId]?.typeKey;
    if (cell == null || typeKey == null) return const RunEntryEmpty();
    final runCell = runCellOf(cell);
    final installed = cell.installationDate;
    final unit = v.unit.valueOrNull;
    return RunEntryCellAge(
      installationDate: installed,
      age:
          installed == null ||
              (unit != FormatUnit.months && unit != FormatUnit.years)
          ? null
          : _ageCount(installed, row.date, unit == FormatUnit.years),
      judged: _closed
          ? null
          : classifyCellAge(
              judgeCellAge(
                runCell,
                typeKey,
                frozen.cellTypes,
                row.date,
                hardwareOptions: row.unitHardwareOptions,
              ),
            ),
      kind: _closed
          ? null
          : frozen.cellTypes.cellTypes
                .where((t) => t.id == typeKey)
                .firstOrNull
                ?.kind,
      dates: CellDatesRead(
        ageLimitDates(
          runCell,
          typeKey,
          frozen.cellTypes,
          hardwareOptions: row.unitHardwareOptions,
        ),
      ),
    );
  }

  // ------------------------------------------------ worksheets

  RunWorksheetView _worksheetView(ChecklistRow r, String worksheetId) {
    final cells = <RunCell>[];
    for (final MapEntry(key: position, value: at) in positions.entries) {
      switch (at) {
        case RunCellAtPosition(:final cellId):
          cells.add(RunCell(cellId: cellId, position: position));
        case RunCellsAtPosition(:final cellIds):
          for (final id in cellIds) {
            cells.add(RunCell(cellId: id, position: position));
          }
        case RunNoCellAtPosition():
          break;
      }
    }
    final table = worksheetTable(
      input,
      worksheetId,
      positions: positions.keys,
      cells: cells,
    );
    final here = {
      for (final fill in r.fills)
        if (fill.worksheet == worksheetId) ...fill.columns,
    };
    final columns = [
      for (final c in table.columns)
        RunWorksheetColumn(
          columnId: c.id,
          label: c.column.label,
          spec: _columnSpec(c),
          filledByDiver: c.filled == const Known(FilledBy.diver),
          filledHere: here.contains(c.id),
        ),
    ];
    return RunWorksheetView(
      worksheetId: worksheetId,
      title: table.worksheet.title,
      columns: columns,
      lines: [
        for (final line in table.rows)
          RunWorksheetLine(
            position: positions[line.position]!,
            cells: [
              for (final (i, c) in table.columns.indexed)
                _worksheetCell(r, c, columns[i], line),
            ],
          ),
      ],
      shows: [for (final id in table.shows) _appText(id)],
    );
  }

  RunNumberSpec _columnSpec(WorksheetTableColumn c) {
    final holds = c.body?.holds;
    final h = holds?.valueOrNull;
    return RunNumberSpec(
      unit: switch (c.unit) {
        Undecided<FormatUnit?>(:final question) => RunUnitNotDecided(
          WaitsFor(question),
        ),
        Known<FormatUnit?>(value: final unit?) => RunUnitOfFile(unit),
        _ => const RunNoUnit(),
      },
      required: switch (holds) {
        Undecided<Holds>(:final question) => Undecided(question),
        _ =>
          c.filled == const Known(FilledBy.diver)
              // A column the diver fills that says nothing is required: the
              // completion refuses it missing (lib/rules/completion.dart).
              ? h?.required ?? const Known(true)
              : const Known(false),
      },
      maxDecimals: h?.maxDecimals,
    );
  }

  RunWorksheetCell _worksheetCell(
    ChecklistRow r,
    WorksheetTableColumn c,
    RunWorksheetColumn column,
    WorksheetTableRow line,
  ) {
    final entry = line.entries[c.id];
    if (column.filledByDiver) {
      return RunWorksheetTyped(
        _columnSlot(r, c, column, line),
        atThisRow: column.filledHere,
      );
    }
    return switch (entry) {
      EntryPrinted(:final content) => RunWorksheetPrinted(content),
      EntryComputed(:final shown) => RunWorksheetComputed(ShownNumber(shown)),
      EntryNotShown(:final why) => RunWorksheetComputed(
        ComputationNotDone(why),
      ),
      EntryEmpty() || EntryTyped() || null => switch (c.filled) {
        Known<FilledBy>(value: FilledBy.printed) => RunWorksheetPrinted(
          c.body?.content,
        ),
        _ => RunWorksheetComputed(const ComputationMissing()),
      },
    };
  }

  RunValueSlot _columnSlot(
    ChecklistRow r,
    WorksheetTableColumn c,
    RunWorksheetColumn column,
    WorksheetTableRow line,
  ) {
    final at = positions[line.position]!;
    // The row that fills the column: this one, else the first that does.
    final step = column.filledHere ? r.id : c.filledAt.firstOrNull;
    if (at is! RunCellAtPosition || step == null) {
      return RunValueSlot(
        position: at,
        entry: const RunEntryEmpty(),
        blocksCompletion: step != null && _blocks(step, c.id, line.position),
      );
    }
    final placed = _withTakesNoValue(at);
    db.AnswerValueRow? stored;
    for (final s in c.filledAt) {
      stored = _storedOf(s, c.id, AboutCell(at.cellId)) ?? stored;
    }
    return RunValueSlot(
      position: placed,
      target: _closed || placed.takesNoValue != null
          ? null
          : RunValueTarget(
              stepKey: step,
              valueKey: c.id,
              subject: AboutCell(at.cellId),
            ),
      entry: switch (stored) {
        null => const RunEntryEmpty(),
        db.AnswerValueRow(:final number?) => RunEntryNumber(number),
        db.AnswerValueRow(:final text?) => RunEntryTyping(text),
        _ => const RunEntryEmpty(),
      },
      blocksCompletion: _blocks(step, c.id, line.position),
      judgements: [
        for (final s in c.filledAt) ..._take(_ValueSpot(s, c.id, at.cellId)),
      ],
    );
  }
}
