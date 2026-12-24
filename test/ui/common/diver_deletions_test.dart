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

// The promise of the seam of the deletions (lib/ui/common/diver_deletions.dart;
// decisions D45 (o), D51 (k)): a call returns normally once the deletion is
// kept, whatever the phone then fails to do, so that a screen never says
// "The change could not be saved." for a deletion that was saved. The seam
// here is a FAKE of the one of wave 4: a deletion through a scheduler that
// deletes, then meets an error of the phone. Engineering of the frame; no
// requirement of REQUIREMENTS.md is proven here. Every value is a TEST
// FIXTURE.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show DiverRefusal, DiverRefusedException;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/diver_deletions.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';

import '../../support/app_fixtures.dart';

/// TEST FIXTURE: an error of the phone.
class _PhoneError implements Exception {
  const _PhoneError();
}

/// TEST FIXTURE: when the fake scheduler meets the error of the phone.
enum _Fails { never, before, after }

/// TEST FIXTURE: the seam of wave 4, faked: each deletion goes through a
/// "scheduler" that runs the deletion of the repository, then cancels, as
/// `CellReminderScheduler.deleteUnit(unitId, delete)` does.
class _ThroughScheduler implements DiverDeletions {
  _ThroughScheduler(this._diver, this._log, this.fails);

  final DiverData _diver;
  final AppLog _log;
  final _Fails fails;
  final List<String> cancelled = [];

  Future<void> _scheduler(String what, Future<void> Function() delete) async {
    if (fails == _Fails.before) throw const _PhoneError();
    await delete();
    if (fails == _Fails.after) throw const _PhoneError();
    cancelled.add(what);
  }

  @override
  Future<void> deleteUnit(int unitId) => runDeletion(
    through: (delete) => _scheduler('unit $unitId', delete),
    delete: () async => (await _diver.units()).deleteUnit(unitId),
    log: _log,
    afterKept: 'fixture: the reminders of a deleted unit were not cancelled',
  );

  @override
  Future<void> deleteCell(int cellId) => runDeletion(
    through: (delete) => _scheduler('cell $cellId', delete),
    delete: () async => (await _diver.units()).deleteCell(cellId),
    log: _log,
    afterKept: 'fixture: the reminders of a deleted cell were not cancelled',
  );
}

void main() {
  for (final (what, call) in <(String, Future<void> Function(DiverDeletions))>[
    ('a unit', (d) => d.deleteUnit(3)),
    ('a cell', (d) => d.deleteCell(9)),
  ]) {
    test('$what: an error of the phone AFTER the deletion was kept: the call '
        'returns normally, the screen gets "done", and the error is logged '
        'once by its type, as a warning', () async {
      final data = FixedApplicationData();
      final log = RecordingLog();
      final deletions = _ThroughScheduler(data, log, _Fails.after);
      final outcome = await runWrite<void>(
        () => call(deletions),
        log: log,
        failure: 'fixture: the deletion could not be saved',
      );
      expect(outcome, isA<WriteDone<void>>());
      expect(data.units_.calls, hasLength(1));
      expect(log.errors, isEmpty);
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.error, isA<_PhoneError>());
      expect(log.entries.single.message, startsWith('fixture: the reminders'));
    });

    test('$what: an error BEFORE the deletion: nothing is deleted, and the '
        'screen says that the change could not be saved', () async {
      final data = FixedApplicationData();
      final log = RecordingLog();
      final outcome = await runWrite<void>(
        () => call(_ThroughScheduler(data, log, _Fails.before)),
        log: log,
        failure: 'fixture: the deletion could not be saved',
      );
      expect(outcome, isA<WriteFailed<void>>());
      expect(data.units_.calls, isEmpty);
      expect(log.errors.single.error, isA<_PhoneError>());
    });

    test('$what: a refusal of the repository goes on as it is, and nothing '
        'is cancelled', () async {
      final data = FixedApplicationData();
      data.units_.writeFailure = const DiverRefusedException(
        DiverRefusal.recordedRuns,
      );
      final log = RecordingLog();
      final deletions = _ThroughScheduler(data, log, _Fails.never);
      final outcome = await runWrite<void>(
        () => call(deletions),
        log: log,
        failure: 'fixture: the deletion could not be saved',
      );
      expect(
        (outcome as WriteRefused<void>).refusal,
        DiverRefusal.recordedRuns,
      );
      expect(deletions.cancelled, isEmpty);
      expect(log.entries, isEmpty);
    });

    test('$what: with nothing failing, deleted then cancelled', () async {
      final data = FixedApplicationData();
      final log = RecordingLog();
      final deletions = _ThroughScheduler(data, log, _Fails.never);
      final outcome = await runWrite<void>(
        () => call(deletions),
        log: log,
        failure: 'fixture',
      );
      expect(outcome, isA<WriteDone<void>>());
      expect(deletions.cancelled, hasLength(1));
      expect(log.entries, isEmpty);
    });
  }
}
