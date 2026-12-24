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

// How a write of a screen ends (lib/ui/common/write_outcome.dart), what a
// screen says of a refusal or of a row that is gone
// (lib/ui/common/refusal_texts.dart), and the one seam through which the
// screens delete a unit or a cell (lib/ui/common/diver_deletions.dart;
// decision D45 (o)). Engineering of the frame; no requirement of
// REQUIREMENTS.md is proven here. Every value is a TEST FIXTURE.
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show
        DiverRefusal,
        DiverRefusedException,
        DiverRowGoneException,
        DiverRowKind;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/diver_deletions.dart';
import 'package:universal_ccr_checklist/ui/common/refusal_texts.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';

import '../../support/app_fixtures.dart';

void main() {
  group('runWrite', () {
    test('a kept write gives what it returned', () async {
      final log = RecordingLog();
      final outcome = await runWrite(
        () async => 7,
        log: log,
        failure: 'fixture',
      );
      expect((outcome as WriteDone<int>).value, 7);
      expect(log.entries, isEmpty);
    });

    for (final refusal in DiverRefusal.values) {
      test(
        'the refusal ${refusal.name} is given as it is, and not logged',
        () async {
          final log = RecordingLog();
          final outcome = await runWrite<void>(
            () async => throw DiverRefusedException(refusal),
            log: log,
            failure: 'fixture',
          );
          expect((outcome as WriteRefused<void>).refusal, refusal);
          expect(log.entries, isEmpty);
        },
      );
    }

    test('a row that is gone is given with its kind and its number, and not '
        'logged', () async {
      final log = RecordingLog();
      final outcome = await runWrite<void>(
        () async => throw const DiverRowGoneException(DiverRowKind.cell, 12),
        log: log,
        failure: 'fixture',
      );
      outcome as WriteGone<void>;
      expect((outcome.kind, outcome.id), (DiverRowKind.cell, 12));
      expect(log.entries, isEmpty);
    });

    test('data that cannot be opened is a failure, logged where it happened '
        'and not again', () async {
      final log = RecordingLog();
      final outcome = await runWrite<void>(
        () async =>
            throw const ApplicationDataException(DataStage.database, 'fixture'),
        log: log,
        failure: 'fixture',
      );
      expect(outcome, isA<WriteFailed<void>>());
      expect(log.entries, isEmpty);
    });

    test('any other error is a failure, logged once with the fixed sentence '
        'and the error', () async {
      final log = RecordingLog();
      final outcome = await runWrite<void>(
        () async => throw StateError('fixture'),
        log: log,
        failure: 'fixture: the write failed',
      );
      expect(outcome, isA<WriteFailed<void>>());
      expect(log.errors.single.message, 'fixture: the write failed');
      expect(log.errors.single.error, isA<StateError>());
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    test('${locale.languageCode}: every refusal and every row that is gone '
        'has its own sentence, never empty', () {
      final texts = lookupAppLocalizations(locale);
      final refusals = [
        for (final r in DiverRefusal.values) refusalText(texts, r),
        refusalText(texts, DiverRefusal.valuesPointToCell, deletingACell: true),
      ];
      for (final t in refusals) {
        expect(t.trim(), isNotEmpty);
      }
      expect(refusals.toSet(), hasLength(refusals.length));
      final gone = [for (final k in DiverRowKind.values) goneText(texts, k)];
      expect(gone.toSet(), hasLength(DiverRowKind.values.length));
    });
  }

  test('the refusal of the deletion of a cell that values point to is not '
      'the refusal of its correction', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(
      refusalText(en, DiverRefusal.valuesPointToCell, deletingACell: true),
      en.refusalValuesPointToCellDelete,
    );
    expect(
      refusalText(en, DiverRefusal.valuesPointToCell),
      en.refusalValuesPointToCell,
    );
  });

  group('the seam of the deletions (decision D45 (o))', () {
    test('a unit and a cell are deleted through the repository of the '
        'units, once each', () async {
      final data = FixedApplicationData();
      final deletions = RepositoryDeletions(data);
      await deletions.deleteUnit(3);
      await deletions.deleteCell(9);
      expect(data.units_.calls, ['deleteUnit(3)', 'deleteCell(9)']);
    });

    test('a refusal of the repository goes on as it is, for the screen to '
        'say', () async {
      final data = FixedApplicationData();
      data.units_.writeFailure = const DiverRefusedException(
        DiverRefusal.recordedRuns,
      );
      final outcome = await runWrite<void>(
        () => RepositoryDeletions(data).deleteUnit(3),
        log: RecordingLog(),
        failure: 'fixture',
      );
      expect(
        (outcome as WriteRefused<void>).refusal,
        DiverRefusal.recordedRuns,
      );
    });

    test('data that cannot be opened goes on as it is', () async {
      final data = FixedApplicationData(
        failure: const ApplicationDataException(DataStage.database, 'fixture'),
      );
      await expectLater(
        RepositoryDeletions(data).deleteCell(9),
        throwsA(isA<ApplicationDataException>()),
      );
    });
  });
}
