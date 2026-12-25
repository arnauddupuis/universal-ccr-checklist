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

// The parts of M6 behind the slot of the run screen (M6RunRowParts,
// lib/ui/run/parts/m6_run_row_parts.dart), and what the files of the parts
// hold: they import no timer model of their own and name none of the
// functions that build or settle a timer from a row (decision D64 (c): "no
// file of lib/ui imports lib/rules/timer_model.dart"); their texts are in the
// five languages and none of them speaks of the scrubber.
//
// Views from the shipped files (parts_fixtures.dart); the instants are
// INVENTED.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/run/parts/m6_run_row_parts.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../support/fake_runs_repository.dart';
import 'support/parts_fixtures.dart';

// FIELD-13, for the texts of the parts only (the run screen's own texts are
// task S's).
final field13 = quoteOf(
  'L93: "The application does not describe the pre-breathe as a test of the '
  'scrubber"',
);

void main() {
  final shipped = Shipped.read();

  test('the slot gives the timer part for a timed row and the worksheet part '
      'for a worksheet, each with what the run screen gives', () {
    final clock = FixtureClock(t0);
    final alerts = NoTimerAlerts();
    final parts = M6RunRowParts(now: clock.now, alerts: alerts);
    const r37 = 'sidewinder.R37';
    const r42 = 'sidewinder.R42';
    final timed = shipped.timedView(r37, TimerRecord.none);
    final sheet = shipped.sheetView(r42, 'sidewinder.W1');
    final view = shipped.runView([
      shipped.rowView(r37, timed: timed),
      shipped.rowView(r42, worksheets: [sheet]),
    ]);
    RunPartContext contextOf(RunRowView row) => RunPartContext(
      run: view,
      row: row,
      writes: RepositoryWrites(FakeRunsRepository()),
      numberField: FixtureNumberField().build,
      readOnly: false,
      keepGoing: RunKeepGoing(),
    );
    final timerPart = parts.timer(contextOf(view.rows.first), timed);
    expect(timerPart, isA<TimedStepPart>());
    timerPart as TimedStepPart;
    expect(timerPart.timed, same(timed));
    expect(timerPart.now(), t0);
    expect(timerPart.alerts, same(alerts));
    expect(timerPart.part.row.key, r37);

    final sheetPart = parts.worksheet(contextOf(view.rows.last), sheet);
    expect(sheetPart, isA<WorksheetPart>());
    expect((sheetPart! as WorksheetPart).sheet, same(sheet));

    // A timer that cannot run is drawn by the part too, with its question.
    // TEST FIXTURE, INVENTED: a question of no sheet.
    final notDecided = RunTimedView(
      timer: const TimerNotDecided(WaitsFor('invented.Q1')),
      record: TimerRecord.none,
    );
    expect(
      parts.timer(contextOf(view.rows.first), notDecided),
      isA<TimedStepPart>(),
    );
  });

  test('no file of the parts imports the timer model or names a function '
      'that builds or settles a timer from a row: the parts draw the timer '
      'that the view carries (decisions D63 (d), D64 (c))', () {
    final files = Directory('lib/ui/run/parts')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      final text = file.readAsStringSync();
      expect(
        RegExp(
          r"^(import|export) .*timer_model\.dart",
          multiLine: true,
        ).hasMatch(text),
        isFalse,
        reason: file.path,
      );
      for (final name in ['rowTimerOf', 'settleTimers', 'timersAtClosing']) {
        expect(text, isNot(contains('$name(')), reason: '${file.path} $name');
      }
      expect(text, isNot(contains('resolveDuration')), reason: file.path);
    }
  });

  final english = jsonDecode(
    File('lib/l10n/app_en.arb').readAsStringSync(),
  ) as Map<String, Object?>;
  final mine = [
    for (final key in english.keys)
      if ((key.startsWith('timer') && !key.startsWith('timerAlert')) ||
          key.startsWith('worksheet'))
        key,
  ];

  // The English texts are no longer all drafts: Arnaud's ok of 2026-12-25 on
  // the interface texts of docs/content/app-texts.md (decision D130 (b)).
  // Whether an English description carries the draft mark follows its block
  // of the sheet, and test/l10n/draft_mark_test.dart holds that for every
  // key; the four translations stay drafts until their own validation
  // (decision D115 (c) (5)), which is what is asserted here.
  test('the texts of the parts exist in the five languages, each '
      'translation a draft', () {
    expect(mine, isNotEmpty);
    for (final language in ['en', 'fr', 'de', 'es', 'pl']) {
      final arb = jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, Object?>;
      for (final key in mine) {
        expect(arb[key], isA<String>(), reason: '$language $key');
        final about = arb['@$key']! as Map<String, Object?>;
        expect(about['description'], isA<String>(), reason: '$language $key');
        if (language == 'en') continue;
        expect(
          about['description'] as String,
          startsWith('Draft, not validated by Arnaud'),
          reason: '$language $key',
        );
      }
    }
  });

  test('FIELD-13, "$field13": no text of the parts names the scrubber, its '
      'absorbent or a test of it, in English', () {
    for (final key in mine) {
      final text = (english[key]! as String).toLowerCase();
      for (final word in ['scrubber', 'absorbent', 'sorb', 'soda', 'co2']) {
        expect(text, isNot(contains(word)), reason: key);
      }
    }
  });
}
