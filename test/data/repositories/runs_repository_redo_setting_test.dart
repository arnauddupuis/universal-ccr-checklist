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

// The delay of the offer to redo the positive check that the diver set, as
// the real runs repository gives it to the run screen (decision D117 (b);
// lib/data/repositories/database_runs_repository.dart, its reader of the
// setting), over the SHIPPED files, on a real database file, then asked to
// the rule of the offer (redoOfferAt) as the run screen asks it.
//
// REQUIREMENTS.md, line 169: "We can offer to redo the positive check (the
// negative one is going to be false, because the unit is still full of
// oxygen). The offer appears after 6 hours by default (or else we might bug
// the cave divers, who often have a long walk to their dive site), on every
// checklist that has a positive check." Arnaud's answer to R18
// (docs/step-7/questions-for-arnaud.md, line 41): "a) Yes (up to 24h). b)
// Yes (it's his/her responsibility)".
//
// The delay of the default is read from the shipped cell types file
// (general rule GR3), and the largest delay a diver may set from the same
// file (general rule GR14), never written here. TEST FIXTURES, INVENTED:
// the instants (the last change plus or minus a second), the setting handed
// to the repository, and the shipped files with GR14 taken out (the files
// of a version before GR14 was shipped).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart'
    show decodeFrozenRun;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/data/settings/redo_offer_setting.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';

import '../../rules/support/shipped.dart';
import '../../support/app_fixtures.dart' show RecordingLog;
import 'runs_repository_support.dart';

/// CHK-29, its sentence.
const String _chk29 =
    'CHK-29, REQUIREMENTS.md, line 169: "The offer appears after 6 hours by '
    'default"';

/// CHK-50, REQUIREMENTS.md line 169: the sentence of his "all yes" of
/// 2026-12-25 to W34, from his answer R18
/// (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md, W34),
/// written at the end of line 169 by round A.
const String _chk50 =
    'The delay is a setting: the diver can set it up to 24 hours, and can '
    'turn the offer off altogether (it is his or her responsibility).';

/// R18, his words.
const String _r18 =
    'R18: "a) Yes (up to 24h). b) Yes (it\'s his/her responsibility)"';

/// TEST FIXTURE: the shipped files with the general rule GR14 taken out of
/// the cell types file, as a version before GR14 was shipped had them.
List<ShippedFile> _filesWithoutLargest() => _filesWithLargest((rules, i) {
  rules.removeAt(i);
});

/// TEST FIXTURE: the shipped files with the general rule GR14 in minutes, a
/// form that the reader does not take.
List<ShippedFile> _filesWithLargestInMinutes() => _filesWithLargest((rules, i) {
  final rule = rules[i]! as Map<String, Object?>;
  (rule['value']! as Map<String, Object?>)['unit'] = 'min';
});

/// The shipped files with GR14 of the cell types file changed by [change]
/// (given the list of the general rules and the index of GR14).
List<ShippedFile> _filesWithLargest(
  void Function(List<Object?> rules, int index) change,
) => [
  for (final f in shippedFiles())
    if (f.name == 'cell-types.json')
      ShippedFile(f.name, utf8.encode(_changed(utf8.decode(f.bytes), change)))
    else
      f,
];

String _changed(
  String text,
  void Function(List<Object?> rules, int index) change,
) {
  final json = jsonDecode(text) as Map<String, Object?>;
  final rules = json['generalRules']! as List<Object?>;
  final i = rules.indexWhere(
    (r) => (r! as Map<String, Object?>)['id'] == redoOfferLargestDelayRule,
  );
  expect(i, isNonNegative, reason: 'the shipped file holds GR14');
  change(rules, i);
  return const JsonEncoder.withIndent('  ').convert(json);
}

void main() {
  late RunsFixture fx;
  late int runId;
  RedoOfferSetting setting = const RedoOfferNotSet();
  // What the reader of the setting was given, at its last call.
  int? givenLargest;
  // The largest delay of the shipped file, as the application reads it.
  final largest =
      (readRedoOfferLargestHours(shippedCellTypes()) as RuleUsable<int>).value;

  setUp(() async {
    fx = await RunsFixture.open();
    runId = await fx.start();
    setting = const RedoOfferNotSet();
    givenLargest = null;
  });

  Future<RedoOfferSetting> reader(int? largestHours) async {
    givenLargest = largestHours;
    return setting;
  }

  DatabaseRunsRepository repository({ShippedContent? content, AppLog? log}) =>
      DatabaseRunsRepository(
        database: fx.store,
        content: content ?? fx.content,
        redoOfferSetting: reader,
        log: log,
      );

  Future<RunView> read() async {
    final opened = await repository().run(runId);
    return (opened as RunOpened).view;
  }

  RedoOffer? offerAt(RunView view, Duration since) => redoOfferAt(
    inProgress: view.head.state == RunState.inProgress,
    lastChangedAt: view.head.lastChangedAt,
    checks: view.positiveChecks,
    now: view.head.lastChangedAt.add(since),
  );

  const second = Duration(seconds: 1);

  test('$_chk29: nothing set, the delay of the run\'s own cell types file, '
      'as before the setting, and the repository built without a reader '
      'gives the same', () async {
    final shipped =
        (readRedoOfferDelay(shippedCellTypes()) as RuleUsable<RedoDelay>).value;
    final view = await read();
    expect(offerAt(view, shipped.length - second), isNull);
    expect(offerAt(view, shipped.length)!.delay, shipped);
    final without = (await fx.runs.run(runId) as RunOpened).view;
    expect(without.positiveChecks, view.positiveChecks);
  });

  for (final hours in [redoOfferSmallestHours, 6, largest]) {
    test('CHK-50 "$_chk50" (the delay set, from the smallest to the largest '
        'of the shipped content); $_r18: the diver set $hours h: no offer one '
        'second under it, the offer at it, with that delay in hours', () async {
      expectQuoted(_chk50);
      setting = RedoOfferAfterHours.ofHours(hours, largestHours: largest)!;
      final view = await read();
      // The reader is given the largest delay of the shipped file.
      expect(givenLargest, largest);
      final length = Duration(hours: hours);
      expect(offerAt(view, length - second), isNull);
      final offer = offerAt(view, length)!;
      expect(offer.delay.unit, RedoDelayUnit.hours);
      expect(offer.delay.length, length);
      expect(offer.stepKey, view.positiveChecks.first.stepKey);
    });
  }

  test('CHK-50 "$_chk50" (the offer turned off); $_r18: off, the offer '
      'never appears, however long after the last change', () async {
    expectQuoted(_chk50);
    setting = const RedoOfferOff();
    final view = await read();
    expect(view.positiveChecks, isEmpty);
    expect(offerAt(view, const Duration(days: 400)), isNull);
  });

  test('a run uses the setting as it is when it is opened again', () async {
    setting = RedoOfferAfterHours.ofHours(largest, largestHours: largest)!;
    final repo = repository();
    final first = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(first, const Duration(hours: 2)), isNull);
    setting = RedoOfferAfterHours.ofHours(
      redoOfferSmallestHours,
      largestHours: largest,
    )!;
    final again = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(again, const Duration(hours: 2)), isNotNull);
    setting = const RedoOfferOff();
    final off = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(off, const Duration(days: 2)), isNull);
  });

  test('a closed run (a record) never offers, whatever the setting', () async {
    setting = RedoOfferAfterHours.ofHours(
      redoOfferSmallestHours,
      largestHours: largest,
    )!;
    final repo = repository();
    expect(await repo.abort(runId, reason: null), isA<RunAborted>());
    final closed = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(closed, const Duration(days: 2)), isNull);
  });

  group('$_r18: the largest delay comes from the cell types file AS IT '
      'APPLIES NOW, never from the frozen file of the run', () {
    test('a run started by a version before GR14 was shipped (its frozen '
        'cell types file holds no GR14), a delay kept, the shipped file '
        'with GR14: the rows carry the diver\'s delay as before', () async {
      final old = decodeShippedFiles(_filesWithoutLargest());
      expect(readRedoOfferLargestHours(old.cellTypes), isA<RuleNotUsable>());
      // The run of the setUp is closed; a run is started with the old files.
      expect(await fx.runs.abort(runId, reason: null), isA<RunAborted>());
      fx.runs = DatabaseRunsRepository(database: fx.store, content: old);
      final oldRun = await fx.start();
      final frozen = decodeFrozenRun((await fx.store.run(oldRun))!);
      expect(
        generalRuleById(frozen.cellTypes, redoOfferLargestDelayRule),
        isNull,
        reason: 'the frozen file of the run holds no GR14',
      );
      // TEST FIXTURE: a delay that is not the delay of GR3, so that the
      // diver's delay and the delay by default cannot be told for the same.
      const hours = 3;
      final byDefault =
          (readRedoOfferDelay(frozen.cellTypes) as RuleUsable<RedoDelay>).value;
      expect(byDefault.length, isNot(const Duration(hours: hours)));
      setting = RedoOfferAfterHours.ofHours(hours, largestHours: largest)!;
      // The repository of this version: the shipped files, with GR14.
      final view = (await repository().run(oldRun) as RunOpened).view;
      expect(givenLargest, largest);
      expect(view.positiveChecks, isNotEmpty);
      for (final row in view.positiveChecks) {
        final delay = (row.delay as RuleUsable<RedoDelay>).value;
        expect(delay.unit, RedoDelayUnit.hours);
        expect(delay.length, const Duration(hours: hours));
      }
      const length = Duration(hours: hours);
      expect(offerAt(view, length - second), isNull);
      expect(offerAt(view, length)!.delay.length, length);
    });

    test(
      'the shipped content of the repository without GR14, or with a '
      'GR14 of a form the reader does not take: the reader is given no '
      'largest delay, and a delay set is NOT applied: the rows carry the '
      'delay of GR3 of the run, as when nothing is set; "off" is still '
      'applied; the log says so ONCE, with the reason of the reader',
      () async {
        final nothingSet = (await read()).positiveChecks;
        for (final (files, reason) in [
          (_filesWithoutLargest(), NotJudgedReason.generalRuleMissing),
          (_filesWithLargestInMinutes(), NotJudgedReason.generalRuleForm),
        ]) {
          final content = decodeShippedFiles(files);
          final log = RecordingLog();
          final repo = repository(content: content, log: log);
          setting = RedoOfferAfterHours.ofHours(
            redoOfferSmallestHours,
            largestHours: largest,
          )!;
          final view = (await repo.run(runId) as RunOpened).view;
          expect(givenLargest, isNull);
          expect(view.positiveChecks, nothingSet);
          expect(offerAt(view, const Duration(hours: 2)), isNull);
          setting = const RedoOfferOff();
          final off = (await repo.run(runId) as RunOpened).view;
          expect(off.positiveChecks, isEmpty);
          // Read three times, written once.
          await repo.run(runId);
          expect(log.entries, hasLength(1), reason: '$reason');
          expect(log.entries.single.level, LogLevel.warning);
          expect(log.entries.single.fields.map((f) => (f.name, f.text)), [
            ('reason', reason.name),
          ]);
        }
      },
    );

    test(
      'with the shipped content, nothing is logged on the largest delay',
      () async {
        final log = RecordingLog();
        final repo = repository(log: log);
        setting = RedoOfferAfterHours.ofHours(largest, largestHours: largest)!;
        await repo.run(runId);
        await repo.run(runId);
        expect(givenLargest, largest);
        expect(log.entries, isEmpty);
      },
    );

    test('THE GUARD of the shipped read: the general rules of the cell types '
        'file as it applies now (CurrentCellTypes.asTheyApplyNow) are the '
        'shipped ones, GR14 included; the day '
        'a general rule can be edited in the database, this fails and the '
        'repository must read the file as it applies now', () async {
      final now = DatabaseCurrentCellTypes(
        database: fx.store,
        content: fx.content,
      );
      final applied = await now.asTheyApplyNow();
      expect(applied.generalRules, fx.content.cellTypes.generalRules);
      expect(
        readRedoOfferLargestHours(applied),
        readRedoOfferLargestHours(fx.content.cellTypes),
      );
      expect(readRedoOfferLargestHours(applied), isA<RuleUsable<int>>());
    });

    test('a delay above the largest delay as it applies now is not applied, '
        'even when the reader gives it', () async {
      final nothingSet = (await read()).positiveChecks;
      // TEST FIXTURE: a setting made under a bound one hour larger than the
      // shipped one.
      setting = RedoOfferAfterHours.ofHours(
        largest + 1,
        largestHours: largest + 1,
      )!;
      final view = await read();
      expect(givenLargest, largest);
      expect(view.positiveChecks, nothingSet);
    });
  });
}
