// The seams of the run screen (task Z of the trip build): the slot of the
// parts of M6 gives no part until they exist, the closing stubs draw
// nothing, the plain alerts say that the phone will not alert and do
// nothing, the clock gives the phone's time, and the route of a run is
// compared by what it holds. INVENTED values only; no test here proves a
// requirement: tasks S, P, A, C and G draw what these hold.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart'
    show applicationLocalizationsDelegates;
import 'package:universal_ccr_checklist/core/time/clock.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';
import 'package:universal_ccr_checklist/ui/run_closing/complete_button.dart';
import 'package:universal_ccr_checklist/ui/run_closing/run_closing_menu.dart';

import '../../data/repositories/run_view_fixtures.dart';

/// TEST FIXTURE: saves that record what they are asked.
final class _Writes implements RunRowWrites {
  final List<String> asked = [];

  @override
  Future<WriteOutcome<SaveOutcome>> saveTimer(
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) async {
    asked.add(stepKey);
    return const WriteDone(Saved());
  }
}

/// TEST FIXTURE: a number field that only shows that it was built.
Widget _numberField(BuildContext context, RunNumberFieldRequest request) =>
    Text(request.label);

/// Pumps [widget] alone and checks that it draws nothing: no size, no text,
/// nothing a screen reader reads, nothing to touch.
Future<void> _drawsNothing(WidgetTester tester, Widget widget) async {
  final semantics = tester.ensureSemantics();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: widget),
    ),
  );
  expect(tester.getSize(find.byWidget(widget)), Size.zero);
  expect(find.byType(Text), findsNothing);
  expect(find.byType(GestureDetector), findsNothing);
  expect(tester.getSemantics(find.byWidget(widget)), matchesSemantics());
  semantics.dispose();
}

void main() {
  final view = fixtureRunView();
  final row = view.sections.single.rows.first;
  final sheet = view.sections.single.rows.last.worksheets.single;
  final writes = _Writes();
  final part = RunPartContext(
    run: view,
    row: row,
    writes: writes,
    numberField: _numberField,
    readOnly: false,
    keepGoing: RunKeepGoing(),
  );

  test('the plain parts give no part: the run screen draws its fallback', () {
    const parts = PlainRunRowParts();
    expect(parts.timer(part, row.timed!), isNull);
    expect(parts.worksheet(part, sheet), isNull);
    expect(writes.asked, isEmpty);
    expect(part.keepGoing.byStep, isEmpty);
  });

  // Task P draws the two parts (their tests: test/ui/run/parts/); what the
  // seams still hold of them: drawn, they write nothing and choose nothing
  // by themselves.
  testWidgets('the timer and the worksheet parts, drawn, write nothing and '
      'choose nothing by themselves', (tester) async {
    for (final widget in [
      TimedStepPart(
        part: part,
        timed: row.timed!,
        now: systemNow,
        alerts: NoTimerAlerts(),
      ),
      WorksheetPart(part: part, sheet: sheet),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemes.light,
          localizationsDelegates: applicationLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ListView(children: [widget])),
        ),
      );
      await tester.pump();
    }
    expect(writes.asked, isEmpty);
    expect(part.keepGoing.byStep, isEmpty);
  });

  testWidgets('the closing stubs draw nothing and close nothing until task C '
      'draws them', (tester) async {
    var before = 0;
    Future<void> beforeClosing() async => before++;
    await _drawsNothing(
      tester,
      CompleteButton(runId: 7, beforeClosing: beforeClosing),
    );
    await _drawsNothing(
      tester,
      RunClosingMenu(runId: 7, beforeClosing: beforeClosing),
    );
    expect(before, 0);
  });

  test('the plain alerts say that the phone will not alert, and schedule, '
      'show and ask nothing', () async {
    final alerts = NoTimerAlerts();
    final alert = TimerAlert(
      slot: 3,
      endsAt: DateTime.utc(2026, 12, 7, 10),
      title: 'Fixture title',
      body: 'Fixture body',
    );
    expect(alerts.reach.value, TimerAlertReach.notAvailable);
    await alerts.refresh();
    await alerts.askNotifications();
    await alerts.openExactAlarmSettings();
    expect(alerts.reach.value, TimerAlertReach.notAvailable);
    expect(await alerts.scheduleEnd(alert), TimerAlertScheduled.notScheduled);
    expect(await alerts.showNow(alert), isFalse);
    await alerts.cancel(alert.slot);
    await alerts.cancelAll();
    expect(alerts.reach.value, TimerAlertReach.notAvailable);
  });

  test('an alert is compared by its slot, its instant and its texts', () {
    final utc = DateTime.utc(2026, 12, 7, 10);
    TimerAlert at(DateTime endsAt, {int slot = 3}) => TimerAlert(
      slot: slot,
      endsAt: endsAt,
      title: 'Fixture title',
      body: 'Fixture body',
    );
    expect(at(utc), at(utc.toLocal()));
    expect(at(utc).hashCode, at(utc.toLocal()).hashCode);
    expect(at(utc), isNot(at(utc, slot: 4)));
    expect(at(utc), isNot(at(utc.add(const Duration(microseconds: 1)))));
    expect('${at(utc)}', 'TimerAlert(3, 2026-12-07 10:00:00.000Z)');
  });

  test('the clock of the phone gives the time of the phone', () {
    final before = DateTime.now();
    final Now now = systemNow;
    final read = now();
    expect(read.isBefore(before), isFalse);
    expect(read.isAfter(DateTime.now()), isFalse);
  });

  test('the route of a run is compared by its run and its row', () {
    expect(const RunRoute(7), const RunRoute(7));
    expect(const RunRoute(7).hashCode, const RunRoute(7).hashCode);
    expect(const RunRoute(7), isNot(const RunRoute(8)));
    expect(
      const RunRoute(7, focusStepKey: 'fixture.R1'),
      isNot(const RunRoute(7)),
    );
    expect(
      '${const RunRoute(7, focusStepKey: 'fixture.R1')}',
      'RunRoute(7, fixture.R1)',
    );
  });
}
