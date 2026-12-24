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

import '../../core/dates/app_day.dart';
import '../../core/time/clock.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../data/repositories/runs_repository.dart';
import '../../data/repositories/units_repository.dart';
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';
import '../common/write_outcome.dart';
import '../settings/start_system_choice.dart';

/// What the home screen shows: the units of the diver that are not
/// archived, the default unit first, then the others in the order they were
/// created (decision D44 (i)), each with its installed cells judged today;
/// what the installed application ships; and the checklist in progress, or,
/// when there is none, the lists that can be started on the default unit
/// (REQUIREMENTS.md, line 167: "process can be started for any units
/// defined, but uses the `default` one by default").
final class HomeView {
  /// The view of [units] and [models], with the run [running] in progress
  /// and the lists [startable] on the default unit.
  HomeView({
    required HomeUnits units,
    required List<CatalogueModel> models,
    this.running,
    List<StartableList> startable = const [],
  }) : defaultUnitId = units.defaultUnitId,
       units = List.unmodifiable([
         ...units.units.where((u) => u.unit.id == units.defaultUnitId),
         ...units.units.where((u) => u.unit.id != units.defaultUnitId),
       ]),
       models = List.unmodifiable(models),
       startable = List.unmodifiable(startable);

  /// The units that are not archived, in the order they are shown.
  final List<UnitToday> units;

  /// The default unit (decision D40 (c)), or null when there is none.
  final int? defaultUnitId;

  /// The shipped models, with their lists (decision D44 (b)).
  final List<CatalogueModel> models;

  /// The checklist in progress, as the runs repository gives it, or null
  /// (REQUIREMENTS.md, line 168: "there is never more than one checklist in
  /// progress").
  final RunHead? running;

  /// The lists that the runs repository says can be started on the default
  /// unit; empty while a checklist is in progress, when there is no default
  /// unit, or when none can be started on it.
  final List<StartableList> startable;
}

/// The view model of the home screen, read through the repositories of
/// [diver] and [data], never through the layer (decision D43 (ag)).
///
/// It is created above the navigator when the application starts, so that
/// the data is opened while the disclaimer is shown; the disclaimer never
/// waits for it (decision D9). It reads again when a unit, a cell, a level,
/// a setting of the diver or the shipped catalogue changes (the home screen
/// judges with the levels as they are now: decision D40 (h)), when a run is
/// started, closed or cancelled (`DataArea.runs`, NEVER `DataArea.runContent`:
/// a field saved in a run wakes nothing here, the plan of the trip build,
/// risk 5), and when the day changes: at midnight, or on a return to the
/// foreground on another day. It judges nothing (decision D44 (g)): the
/// repository gives the age of each cell on the day it is asked.
///
/// It starts a checklist on the default unit ([RunStartWrites]) and gives,
/// ONCE for the life of the process, the run in progress that its first
/// ready read found ([takeLaunchRun]), which the home screen opens at the
/// start of the process (map of M5, C.3 and F.1 (7)).
class HomeViewModel extends ReadingViewModel<HomeView> with RunStartWrites {
  /// The home screen of [diver] and [data] on [day]; a failure is logged to
  /// `log`. [now] gives the time of a start (the clock of the phone).
  HomeViewModel({
    required this.diver,
    required this.data,
    required super.day,
    required super.log,
    this.now = systemNow,
  });

  /// The diver's data: the units and their cells, the runs.
  @override
  final DiverData diver;

  /// The data of the application: what it ships.
  final ApplicationData data;

  /// The clock of the time of a start.
  @override
  final Now now;

  /// The areas of the database that the home screen shows, but the runs.
  static const Set<DataArea> areas = {
    DataArea.units,
    DataArea.cells,
    DataArea.levels,
    DataArea.settings,
    DataArea.catalogue,
  };

  bool _launchTaken = false;

  @override
  String get readFailure => 'The home screen could not be read';

  @override
  Future<Stream<DataChange>> changes() async =>
      unitsAndRunsChanges(await diver.units(), await diver.runs(), areas);

  @override
  bool concerns(DataChange change) {
    forgetSaidOn(change);
    return change.areas.any(areas.contains) ||
        change.areas.contains(DataArea.runs);
  }

  @override
  Future<HomeView> read(CalendarDate today) async {
    final units = await (await diver.units()).unitsToday(today);
    final models = await (await data.catalogue()).shippedModels();
    final runs = await diver.runs();
    final running = await runs.inProgress();
    final defaultUnit = units.defaultUnitId;
    final startable = running == null && defaultUnit != null
        ? await runs.startableLists(defaultUnit)
        : const <StartableList>[];
    return HomeView(
      units: units,
      models: models,
      running: running,
      startable: startable,
    );
  }

  /// The run in progress to open at the start of the process: what the
  /// latest ready read gives, the FIRST time it is asked once a read is
  /// ready; null on every later call, and while no read is ready (map of M5,
  /// C.3: "At the first read of each process start, open the run in
  /// progress once").
  RunHead? takeLaunchRun() {
    if (_launchTaken) return null;
    final shown = state;
    if (shown is! ScreenReady<HomeView>) return null;
    _launchTaken = true;
    return shown.data.running;
  }

  /// Whether [takeLaunchRun] has given its answer.
  bool get launchTaken => _launchTaken;
}

/// The change signal of a screen that shows units and runs: the changes of
/// [units] whose areas meet [unitAreas], and the changes of [runs] that
/// include [DataArea.runs] (a run started, completed, aborted or cancelled,
/// or its date changed). A change of [DataArea.runContent] alone, a field
/// saved in a run, passes neither (the plan of the trip build, risk 5; the
/// contract of `RunsRepository.changes`: "a screen that shows only lists of
/// runs listens to [DataArea.runs] only").
///
/// The two repositories of the application give the one signal of the
/// database: each side lets through its own areas only, so that a change is
/// seldom given twice. An error of either is given; when either closes, the
/// signal closes (the screen then says that it cannot be refreshed, and
/// "Try again" subscribes again).
Stream<DataChange> unitsAndRunsChanges(
  UnitsRepository units,
  RunsRepository runs,
  Set<DataArea> unitAreas,
) {
  late final StreamController<DataChange> out;
  final subscriptions = <StreamSubscription<DataChange>>[];
  void close() {
    if (!out.isClosed) unawaited(out.close());
  }

  out = StreamController<DataChange>(
    onListen: () {
      subscriptions
        ..add(
          units
              .changes()
              .where((c) => c.areas.any(unitAreas.contains))
              .listen(out.add, onError: out.addError, onDone: close),
        )
        ..add(
          runs
              .changes()
              .where((c) => c.areas.contains(DataArea.runs))
              .listen(out.add, onError: out.addError, onDone: close),
        );
    },
    onCancel: () async {
      final all = List.of(subscriptions);
      subscriptions.clear();
      for (final s in all) {
        await s.cancel();
      }
    },
  );
  return out.stream;
}

/// What a start said in place, under the control that caused it: a refusal
/// of the runs repository, or a write that could not be made.
sealed class RunStartSaid {
  const RunStartSaid(this.definitionId);

  /// The list whose "Start" caused it.
  final int definitionId;
}

/// The runs repository refused the start: [outcome] says why (another run
/// in progress, the cells of a position at [date], an archived unit, a
/// retired list, a unit or a list gone). Nothing was written.
final class RunStartRefused extends RunStartSaid {
  /// Refused for [outcome], for a run dated [date].
  const RunStartRefused(super.definitionId, this.outcome, this.date);

  /// The refusal: never `RunStarted`.
  final StartOutcome outcome;

  /// The date the run was asked for.
  final CalendarDate date;
}

/// The start, or the choice of Metric or Imperial before it, could not be
/// read or saved (logged): nothing started.
final class RunStartNotSaved extends RunStartSaid {
  /// Not saved.
  const RunStartNotSaved(super.definitionId);
}

/// The date and the time of a start, both from ONE reading of the clock,
/// [instant] (review of task E, "Should" 4: from two readings, a start one
/// second after midnight could be dated the day before at 00:00).
///
/// The date is the day of the application, [today] (`AppDay`, decision D43
/// (k)), when [instant] is on it. `AppDay` reads the day again only
/// [AppDay.afterMidnight] after midnight: when [instant] is on the next day
/// and within that margin of its midnight, the day has turned and `AppDay`
/// has not yet, so the date is the day of [instant]. Any other difference
/// (the clock of the application that a test gives `AppDay`, which the
/// clock of the start is not) keeps the day of the application, as before.
(CalendarDate, ClockTime) startMoment(DateTime instant, CalendarDate today) {
  final day = CalendarDate.fromDateTime(instant);
  final midnight = DateTime(instant.year, instant.month, instant.day);
  final turning =
      day != today &&
      CalendarDate.fromDateTime(midnight.subtract(const Duration(hours: 12))) ==
          today &&
      instant.difference(midnight) <= AppDay.afterMidnight;
  return (turning ? day : today, ClockTime.fromDateTime(instant));
}

/// How a screen starts a checklist (REQUIREMENTS.md, line 167: "start a
/// checklist process [...], pre-fill user data (name, date, time)"): on the
/// unit and the list given, dated the day of the application (`AppDay`) at
/// the time of [now]; the runs repository pre-fills the name of the diver
/// from the settings.
///
/// While the setting Metric or Imperial is not chosen (REQUIREMENTS.md, line
/// 37, gives no default), the choice is asked first and saved through the
/// settings of the diver, as the settings screen does, THEN the run starts;
/// leaving the choice starts nothing (decision D65 (f)).
///
/// One start at a time: while one runs ([starting]), a second touch starts
/// nothing. A refusal is kept in [said] until the next start, or until a
/// run is started, closed or cancelled, a cell or a unit changes
/// ([forgetOn]). The screen never decides by itself
/// that a start would be refused: it says what the repository gives.
mixin RunStartWrites<T> on ReadingViewModel<T> {
  /// The diver's data.
  DiverData get diver;

  /// The clock of the time of a start.
  Now get now;

  int? _starting;
  bool _asking = false;
  RunStartSaid? _said;
  bool _startClosed = false;

  /// The list whose start runs, or null: also while the choice of Metric
  /// or Imperial is asked, when no start is taken either.
  int? get starting => _starting;

  /// Whether the choice of Metric or Imperial is asked: the button of the
  /// start is then drawn as it was, under the choice, not as running.
  bool get asking => _asking;

  /// What the last start said, or null.
  RunStartSaid? get said => _said;

  /// Forgets what the last start said (a run was started, closed or
  /// cancelled: what it said may no longer be true).
  void forgetSaid() => _said = null;

  /// The changes after which what a start said may no longer be true: a
  /// run started, closed or cancelled; a cell entered, corrected or
  /// removed, and a unit changed (a refusal for the cells outlived the cell
  /// that the diver entered: review of task E, "Should" 2).
  static const Set<DataArea> forgetOn = {
    DataArea.runs,
    DataArea.cells,
    DataArea.units,
  };

  /// Forgets what the last start said when [change] is one of [forgetOn].
  void forgetSaidOn(DataChange change) {
    if (change.areas.any(forgetOn.contains)) forgetSaid();
  }

  /// Starts the list [definitionId] on the unit [unitId]: asks [chooseSystem]
  /// first while Metric or Imperial is not chosen. Gives the new run to
  /// open, or null when nothing started ([said] then says why, or the choice
  /// was left). Never throws.
  Future<int?> startList({
    required int unitId,
    required int definitionId,
    required Future<StartSystemChoice?> Function() chooseSystem,
  }) async {
    if (_starting != null) return null;
    _starting = definitionId;
    _said = null;
    _notifyStart();
    try {
      final chosenBefore = await readStartSystemChosen(diver, log);
      if (chosenBefore is! WriteDone<bool>) {
        _said = RunStartNotSaved(definitionId);
        return null;
      }
      if (!chosenBefore.value) {
        _asking = true;
        _notifyStart();
        final StartSystemChoice? chosen;
        try {
          chosen = await chooseSystem();
        } finally {
          _asking = false;
          _notifyStart();
        }
        if (chosen == null || _startClosed) return null;
        final saved = await saveStartSystemChoice(diver, chosen, log);
        if (saved is! WriteDone<void>) {
          _said = RunStartNotSaved(definitionId);
          return null;
        }
      }
      final (date, time) = startMoment(now(), day.today);
      final outcome = await runWrite<StartOutcome>(
        () async => (await diver.runs()).start(
          unitId: unitId,
          definitionId: definitionId,
          date: date,
          time: time,
        ),
        log: log,
        failure: 'A checklist could not be started',
      );
      switch (outcome) {
        case WriteDone(value: RunStarted(:final runId)):
          return runId;
        case WriteDone(value: final refusal):
          _said = RunStartRefused(definitionId, refusal, date);
          return null;
        case WriteRefused() || WriteGone() || WriteFailed():
          _said = RunStartNotSaved(definitionId);
          return null;
      }
    } finally {
      _starting = null;
      _notifyStart();
    }
  }

  void _notifyStart() {
    if (!_startClosed) notifyListeners();
  }

  @override
  void dispose() {
    _startClosed = true;
    super.dispose();
  }
}
