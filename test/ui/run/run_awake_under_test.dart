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

// The screen of the phone kept on under what the run opens above its screen
// (task G of the trip build, second part; decision D65 (g)): a sheet, a date
// picker and a dialog leave the screen of a run in progress drawn under
// them, and the phone keeps it on; a page covers it, and the phone may
// sleep (decision D62 (e)). On the fake runs repository with the INVENTED
// view of run_fixtures.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/screen_awake/screen_awake.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/fake_runs_repository.dart';
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

BuildContext _screen(WidgetTester tester) =>
    tester.element(find.byType(RunScreen));

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

/// The screen of a run in progress, kept on.
Future<(FakeScreenAwake, FakeRunsRepository)> _shown(
  WidgetTester tester,
) async {
  final awake = FakeScreenAwake();
  final runs = fakeRunsWith(sidewinderShapedView());
  await pumpRunScreen(tester, runs, awake: awake);
  expect(awake.isOn, isTrue);
  return (awake, runs);
}

/// Opens an INVENTED dialog above the run screen.
Future<void> _dialog(WidgetTester tester) async {
  unawaited(
    showDialog<void>(
      context: _screen(tester),
      builder: (_) => const AlertDialog(content: Text('INVENTED dialog')),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text('INVENTED dialog'), findsOneWidget);
}

/// Pushes an INVENTED page above the run screen.
Future<void> _page(WidgetTester tester) async {
  unawaited(
    _navigator(tester).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('INVENTED page')),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.text('INVENTED page'), findsOneWidget);
}

void main() {
  group('PLAT-10, "keep the screen on while a checklist is running", under '
      'what the run opens (decision D65 (g))', () {
    testWidgets('the sheet of the other answers keeps the screen on, and it '
        'stays on when the sheet is closed', (tester) async {
      final (awake, runs) = await _shown(tester);
      final more = find.byKey(const ValueKey('runMore.fixture.R15'));
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(find.text(_en.runAnswerFailed), findsOneWidget);
      expect(awake.isOn, isTrue);
      _navigator(tester).pop();
      await tester.pumpAndSettle();
      expect(awake.isOn, isTrue);
      expect(awake.calls, ['keepOn']);
      expect(runs.calls, isEmpty);
    });

    testWidgets('the date picker of the date of the run keeps the screen on', (
      tester,
    ) async {
      final (awake, _) = await _shown(tester);
      final calendar = find.byTooltip(_en.runDateCalendar);
      await tester.ensureVisible(calendar);
      await tester.pumpAndSettle();
      await tester.tap(calendar);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(awake.isOn, isTrue);
      expect(awake.calls, ['keepOn']);
    });

    testWidgets('a dialog keeps the screen on', (tester) async {
      final (awake, _) = await _shown(tester);
      await _dialog(tester);
      expect(awake.isOn, isTrue);
      _navigator(tester).pop();
      await tester.pumpAndSettle();
      expect(awake.isOn, isTrue);
      expect(awake.calls, ['keepOn']);
    });

    testWidgets('a page put on top releases it (decision D62 (e)), and it is '
        'kept on again when the page is taken off', (tester) async {
      final (awake, _) = await _shown(tester);
      await _page(tester);
      expect(awake.isOn, isFalse);
      _navigator(tester).pop();
      await tester.pumpAndSettle();
      expect(awake.isOn, isTrue);
      expect(awake.calls, ['keepOn', 'release', 'keepOn']);
    });

    testWidgets('a page put on top of a dialog of the run releases it', (
      tester,
    ) async {
      final (awake, _) = await _shown(tester);
      await _dialog(tester);
      await _page(tester);
      expect(awake.isOn, isFalse);
    });

    testWidgets('under a dialog, it is still released when the application '
        'goes to the background, and asked again when it comes back', (
      tester,
    ) async {
      final (awake, _) = await _shown(tester);
      await _dialog(tester);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      expect(awake.isOn, isFalse);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      expect(awake.isOn, isTrue);
    });

    testWidgets('under a dialog, it is released when the run is closed, and '
        'when the screen is left', (tester) async {
      final (awake, runs) = await _shown(tester);
      await _dialog(tester);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(state: RunState.aborted),
      );
      expect(awake.isOn, isFalse);
      await showRead(tester, runs, sidewinderShapedView());
      expect(awake.isOn, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(awake.isOn, isFalse);
    });
  });
}
