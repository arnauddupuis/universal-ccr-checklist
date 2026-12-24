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

// The cases of the parts of milestone M6 (task P of the trip build), drawn
// alone: the timer of each timed step of the shipped Sidewinder list in a
// state that shows most of it, and the worksheet W1 at its two rows. The run
// screen that draws them is task S's; until the join (task G) the parts are
// shown here on a screen of the tests (RunPartsCaseScreen), which
// screens_test.dart runs in the four themes and at 200% in the five
// languages like every screen.
//
// The views are built from the shipped files as the runs repository builds
// them (test/ui/run/parts/support/parts_fixtures.dart). The readings, the
// instants and the cells are INVENTED fixtures.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/common/screen_bar.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/parts/support/parts_fixtures.dart';
import 'screen_case.dart';

/// TEST FIXTURE, INVENTED: a time held below every shipped duration.
const Duration _held = Duration(seconds: 41, milliseconds: 250);

/// A screen of the tests that draws the parts of [rows] of [view], as the
/// run screen will: each timer with its alerts, each worksheet of a row.
class RunPartsCaseScreen extends StatelessWidget {
  /// The parts of [rows].
  const RunPartsCaseScreen({
    super.key,
    required this.view,
    required this.alerts,
  });

  /// The run.
  final RunView view;

  /// The alerts of the phone, by step key.
  final Map<String, TimerAlerts> alerts;

  @override
  Widget build(BuildContext context) {
    final field = FixtureNumberField();
    final keepGoing = RunKeepGoing();
    final writes = RepositoryWrites(FakeRunsRepository());
    RunPartContext contextOf(RunRowView row) => RunPartContext(
      run: view,
      row: row,
      writes: writes,
      numberField: field.build,
      readOnly: false,
      keepGoing: keepGoing,
    );
    return Scaffold(
      appBar: const ScreenBar(title: 'Fixture: parts'),
      body: ListView(
        children: [
          for (final row in view.rows) ...[
            if (row.timed case final timed?)
              TimedStepPart(
                part: contextOf(row),
                timed: timed,
                now: () => t0.add(_held * 20),
                alerts: alerts[row.key] ?? NoTimerAlerts(),
              ),
            for (final sheet in row.worksheets)
              WorksheetPart(part: contextOf(row), sheet: sheet),
          ],
        ],
      ),
    );
  }
}

Future<void> _push(WidgetTester tester, Widget Function() screen) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => screen())));
  await tester.pumpAndSettle();
}

RunPartsCaseScreen _timers() {
  final shipped = Shipped.read();
  const r35 = 'sidewinder.R35';
  const r37 = 'sidewinder.R37';
  const r46 = 'sidewinder.R46';
  final r46Length = (shipped.timerOf(r46) as TimedRow).length;
  return RunPartsCaseScreen(
    view: shipped.runView([
      shipped.rowView(r35, timed: shipped.timedView(r35, TimerRecord.none)),
      shipped.rowView(
        r37,
        timed: shipped.timedView(r37, TimerRecord(startedAt: t0, held: _held)),
      ),
      shipped.rowView(
        r46,
        timed: shipped.timedView(
          r46,
          TimerRecord(startedAt: t0, held: r46Length),
        ),
      ),
    ]),
    alerts: {
      r35: NoTimerAlerts(),
      r37: FakeTimerAlerts(reach: TimerAlertReach.exactAlarmsRefused),
      r46: FakeTimerAlerts(reach: TimerAlertReach.notificationsRefused),
    },
  );
}

RunPartsCaseScreen _worksheets() {
  final shipped = Shipped.read();
  const r11 = 'sidewinder.R11';
  const r42 = 'sidewinder.R42';
  // TEST FIXTURE, INVENTED: the readings; the first cell reads 0 in air.
  final readings = {
    1: {
      'sidewinder.C1': ExactDecimal.parse('0'),
      'sidewinder.C3': ExactDecimal.parse('46.1'),
    },
    2: {
      'sidewinder.C1': ExactDecimal.parse('11.2'),
      'sidewinder.C3': ExactDecimal.parse('49.73'),
    },
  };
  return RunPartsCaseScreen(
    view: shipped.runView([
      shipped.rowView(
        r11,
        worksheets: [
          shipped.sheetView(r11, 'sidewinder.W1', readings: readings),
        ],
      ),
      shipped.rowView(
        r42,
        worksheets: [
          shipped.sheetView(
            r42,
            'sidewinder.W1',
            readings: readings,
            noCellAt: {shipped.cellCount},
          ),
        ],
      ),
    ]),
    alerts: const {},
  );
}

/// The parts of a run, drawn alone.
final List<ScreenCase> runPartsCases = [
  ScreenCase(
    name:
        'run parts, the three timers: ready, stopped with its warning, at '
        'its end with keep going, and the lines on the alerts',
    screen: RunPartsCaseScreen,
    data: FixedApplicationData.new,
    open: (tester) => _push(tester, _timers),
  ),
  ScreenCase(
    name:
        'run parts, the worksheet at its two rows: a dash and its line, an '
        'empty linearity, a reading of 0, a position with no cell',
    screen: RunPartsCaseScreen,
    data: FixedApplicationData.new,
    open: (tester) => _push(tester, _worksheets),
  ),
];
