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
// (general rule GR3), never written here. TEST FIXTURES, INVENTED: the
// instants (the last change plus or minus a second), and the setting handed
// to the repository.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/settings/redo_offer_setting.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';

import '../../rules/support/shipped.dart';
import 'runs_repository_support.dart';

/// CHK-29, its sentence.
const String _chk29 =
    'CHK-29, REQUIREMENTS.md, line 169: "The offer appears after 6 hours by '
    'default"';

/// R18, his words.
const String _r18 =
    'R18: "a) Yes (up to 24h). b) Yes (it\'s his/her responsibility)"';

void main() {
  late RunsFixture fx;
  late int runId;
  RedoOfferSetting setting = const RedoOfferNotSet();

  setUp(() async {
    fx = await RunsFixture.open();
    runId = await fx.start();
    setting = const RedoOfferNotSet();
  });

  DatabaseRunsRepository repository() => DatabaseRunsRepository(
    database: fx.store,
    content: fx.content,
    redoOfferSetting: () async => setting,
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

  for (final hours in [redoOfferSmallestHours, 6, redoOfferLargestHours]) {
    test('$_r18: the diver set $hours h: no offer one second under it, the '
        'offer at it, with that delay in hours', () async {
      setting = RedoOfferAfterHours.ofHours(hours)!;
      final view = await read();
      final length = Duration(hours: hours);
      expect(offerAt(view, length - second), isNull);
      final offer = offerAt(view, length)!;
      expect(offer.delay.unit, RedoDelayUnit.hours);
      expect(offer.delay.length, length);
      expect(offer.stepKey, view.positiveChecks.first.stepKey);
    });
  }

  test('$_r18: off, the offer never appears, however long after the last '
      'change', () async {
    setting = const RedoOfferOff();
    final view = await read();
    expect(view.positiveChecks, isEmpty);
    expect(offerAt(view, const Duration(days: 400)), isNull);
  });

  test('a run uses the setting as it is when it is opened again', () async {
    setting = RedoOfferAfterHours.ofHours(redoOfferLargestHours)!;
    final repo = repository();
    final first = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(first, const Duration(hours: 2)), isNull);
    setting = RedoOfferAfterHours.ofHours(redoOfferSmallestHours)!;
    final again = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(again, const Duration(hours: 2)), isNotNull);
    setting = const RedoOfferOff();
    final off = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(off, const Duration(days: 2)), isNull);
  });

  test('a closed run (a record) never offers, whatever the setting', () async {
    setting = RedoOfferAfterHours.ofHours(redoOfferSmallestHours)!;
    final repo = repository();
    expect(await repo.abort(runId, reason: null), isA<RunAborted>());
    final closed = (await repo.run(runId) as RunOpened).view;
    expect(offerAt(closed, const Duration(days: 2)), isNull);
  });
}
