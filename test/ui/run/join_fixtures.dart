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

// Test fixtures of the join of the run screen (task G of the trip build):
// the run screen with the parts of milestone M6 in its slot, on a clock and
// alerts of the phone that the test plays, over the fake runs repository.
//
// The views of the timed rows are those of the SHIPPED Sidewinder list
// (R35, R37, R46), built by the model's and the rules' own functions on the
// generated file (test/ui/run/parts/support/parts_fixtures.dart): every
// duration, kind and "keep going" comes from the file. TEST FIXTURES,
// INVENTED: the run, its number, the instants of the clock, the starts of
// the timers.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/core/dates/app_day.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/screen_awake/screen_awake.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/run/parts/m6_run_row_parts.dart';
import 'package:universal_ccr_checklist/ui/run/parts/part_texts.dart';
import 'package:universal_ccr_checklist/ui/run/run_write_queue.dart'
    show RunsSource;
import 'package:universal_ccr_checklist/ui/run/run_places.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/complete_button.dart';

import '../../support/app_fixtures.dart' show RecordingLog;
import 'parts/support/parts_fixtures.dart';

export 'parts/support/parts_fixtures.dart'
    show FakeTimerAlerts, FixtureClock, Shipped, en, fixtureRunId, t0;

/// The timed rows of the shipped Sidewinder list (identifiers of the sheet,
/// docs/step-7/views/sidewinder.view.md).
const String r35 = 'sidewinder.R35',
    r37 = 'sidewinder.R37',
    r46 = 'sidewinder.R46';

/// The timer of [rowId] in the shipped file, as the model builds it.
TimedRow timerOf(Shipped shipped, String rowId) =>
    shipped.timerOf(rowId) as TimedRow;

/// TEST FIXTURE: a run of the shipped Sidewinder list holding the three
/// timed rows, each with the record [records] gives (none: never run).
RunView timedRunView(
  Shipped shipped, {
  Map<String, TimerRecord> records = const {},
  RunState state = RunState.inProgress,
}) => shipped.runView([
  for (final key in [r35, r37, r46])
    shipped.rowView(
      key,
      timed: shipped.timedView(key, records[key] ?? TimerRecord.none),
    ),
], state: state);

/// The alert that the part of [rowId] and the join both give for the end
/// [endsAt]: the texts of the part (decision D65 (j)), in English, with the
/// number of the row in the shipped list.
TimerAlert expectedAlert(Shipped shipped, String rowId, DateTime endsAt) {
  final number = shipped.numberOf(rowId);
  final timer = timerOf(shipped, rowId);
  return TimerAlert(
    slot: number,
    endsAt: endsAt,
    title: en.timerEndTitle,
    body: en.timerEndBody(
      number,
      durationWords(en, timer.duration.number, timer.duration.unit, '.'),
    ),
  );
}

/// Pumps the run screen of [runId] over [runs] with the parts of M6
/// on [clock] and [alerts], as the route builds it; [frames] frames of a
/// tenth of a second follow (a running timer redraws for ever, so the
/// frames are never settled).
Future<void> pumpJoinedScreen(
  WidgetTester tester,
  RunsSource runs, {
  required FixtureClock clock,
  required TimerAlerts alerts,
  int runId = fixtureRunId,
  ScreenAwake? awake,
  RunPlaces? places,
  String? focusStepKey,
  int frames = 5,
}) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AppLog>.value(value: RecordingLog()),
        ChangeNotifierProvider<AppDay>(
          create: (_) => AppDay(now: clock.now)..start(),
        ),
      ],
      child: MaterialApp(
        theme: AppThemes.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: applicationLocalizationsDelegates,
        home: RunScreen(
          runId: runId,
          runs: runs,
          focusStepKey: focusStepKey,
          awake: awake ?? FakeScreenAwake(),
          places: places ?? MemoryRunPlaces(),
          alerts: alerts,
          now: clock.now,
          parts: M6RunRowParts(now: clock.now, alerts: alerts),
        ),
      ),
    ),
  );
  await frameFor(tester, frames: frames);
}

/// [frames] frames, a tenth of a second apart.
Future<void> frameFor(WidgetTester tester, {int frames = 5}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// What the run screen gives the closing (`BeforeClosing`), as the big
/// button holds it.
BeforeClosing beforeClosingOf(WidgetTester tester) =>
    tester.widget<CompleteButton>(find.byType(CompleteButton)).beforeClosing;

/// The application leaves the front (hidden, then paused).
Future<void> goAway(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
}

/// The application comes back to the front.
Future<void> comeBack(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
    await tester.pump();
  }
}

/// The saves of a timer that [calls] (the writes of the fake runs
/// repository) holds for the step [stepKey].
List<String> timerSavesOf(List<String> calls, String stepKey) => [
  for (final call in calls)
    if (call.startsWith('saveTimer($fixtureRunId, $stepKey,')) call,
];

/// The call of the fake runs repository that saves [record] for [stepKey].
String timerSave(String stepKey, TimerRecord record) =>
    'saveTimer($fixtureRunId, $stepKey, '
    '${record.startedAt!.toUtc().toIso8601String()}, '
    '${record.held?.inMicroseconds})';
